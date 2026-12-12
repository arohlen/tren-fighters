extends CanvasLayer

const Layout = preload("res://bindings.gd")
const GREEN = Color("35f5cf")
const SOFT = Color("bac4e7")
var bindings := Layout.new()
var draft := Layout.new()
var panel: Panel
var cells := []
var listening := Vector2i(-1,-1)
var note: Label
var paused_local := false
var editing := false
var game
var lan
var axis_ready := {}

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	bindings.restore()
	hide()

func open_menu():
	game = get_tree().current_scene
	lan = game.get("lan") if game else null
	paused_local = not (lan and lan.opened)
	if paused_local:
		get_tree().paused = true
	show()
	main_page()

func close_menu():
	listening = Vector2i(-1,-1)
	editing = false
	hide()
	if paused_local:
		get_tree().paused = false
	paused_local = false
	if panel:
		panel.queue_free()
		panel = null

func page(x,y,w,h):
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var shade := ColorRect.new()
	shade.size = Vector2(1280,720)
	shade.color = Color("06071acb")
	add_child(shade)
	panel = Panel.new()
	panel.position = Vector2(x,y)
	panel.size = Vector2(w,h)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("12152d")
	style.border_color = GREEN
	style.border_width_top = 4
	style.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel",style)
	add_child(panel)

func label(text,x,y,size:=18,tint:=Color.WHITE) -> Label:
	var node := Label.new()
	node.position = Vector2(x,y)
	node.text = text
	node.add_theme_font_size_override("font_size",size)
	node.add_theme_color_override("font_color",tint)
	panel.add_child(node)
	return node

func button(title,x,y,w,h,action,primary:=false) -> Button:
	var node := Button.new()
	node.text = title
	node.position = Vector2(x,y)
	node.size = Vector2(w,h)
	for state in ["normal","hover","pressed","focus"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(6)
		style.bg_color = GREEN if primary else Color("262d4b")
		if state=="focus":
			style.draw_center = false
			style.set_border_width_all(2)
			style.border_color = Color("ffcd69")
		elif state!="normal":
			style.bg_color = style.bg_color.lightened(0.16)
		node.add_theme_stylebox_override(state,style)
		if primary:
			node.add_theme_color_override("font_"+("color" if state=="normal" else state+"_color"),Color("101326"))
	node.pressed.connect(action)
	panel.add_child(node)
	return node

func main_page():
	editing = false
	page(415,151,450,418)
	label("TREN FIGHTERS",37,33,16,GREEN)
	label("Game menu",35,57,36)
	var live: bool = lan!=null and lan.online
	label("LAN play continues while this menu is open." if live else "Start or Esc to resume",37,115,16,SOFT)
	button("Resume",36,165,378,48,close_menu,true).grab_focus()
	button("Controls",36,224,378,48,controls_page)
	if lan:
		var action := "Leave LAN" if lan.opened else "LAN play"
		button(action,36,283,378,48,toggle_lan)
		if not lan.opened:
			var title := "Start match" if game.phase==game.Phase.PRACTICE else "Practice"
			if game.phase==game.Phase.FINISHED:
				title = "Rematch"
			button(title,36,342,378,48,toggle_practice)
		elif live and lan.host and game.phase==game.Phase.FINISHED:
			button("Rematch",36,342,378,48,rematch)

func toggle_lan():
	close_menu()
	if lan.opened:
		lan.back()
	else:
		lan.handle_key(KEY_L)

func rematch():
	close_menu()
	lan.begin()

func toggle_practice():
	close_menu()
	if game.phase in [game.Phase.PRACTICE,game.Phase.FINISHED]:
		game.start_match()
	else:
		game.replace_stage(true)

func controls_page():
	editing = true
	draft.slots = bindings.slots.duplicate(true)
	page(85,22,1110,676)
	label("Controls",32,18,32)
	label("Select a binding, then press the new input. Duplicates swap places.",225,34,17,SOFT)
	cells.clear()
	for i in Layout.ACTIONS.size():
		label(Layout.ACTIONS[i],35,106+33*i,17)
	for col in 4:
		var x := 204+col*220
		label(Layout.TITLES[col],x+5,73,17,GREEN if col!=1 else Color("ff8594"))
		var column := []
		for row in Layout.ACTIONS.size():
			column.append(button("",x,103+33*row,209,29,capture.bind(col,row)))
		cells.append(column)
	note = label("",35,572,16,SOFT)
	button("Restore defaults",34,610,204,44,reset_defaults)
	button("Cancel",732,610,150,44,main_page)
	button("Save controls",895,610,178,44,apply_changes,true)
	refresh()
	cells[0][0].grab_focus()

func refresh():
	listening = Vector2i(-1,-1)
	for col in 4:
		for row in Layout.ACTIONS.size():
			cells[col][row].text = draft.title(col,row)
	note.text = "Backspace or Back clears a binding. Esc or Start cancels. Controller bindings apply to every pad."

func reset_defaults():
	draft.slots = Layout.DEFAULTS.duplicate(true)
	refresh()
	note.text = "Defaults restored. Save to apply."

func apply_changes():
	draft.path = bindings.path
	if draft.save()!=OK:
		note.text = "Could not save your controls. Changes have not been applied."
		return
	bindings.slots = draft.slots.duplicate(true)
	main_page()

func capture(col,row):
	listening = Vector2i(col,row)
	cells[col][row].text = "Press input…"
	axis_ready.clear()
	for pad in Input.get_connected_joypads():
		for axis in 6:
			axis_ready[Vector2i(pad,axis)] = absf(Input.get_joy_axis(pad,axis))<0.45
	note.text = "Waiting for "+Layout.TITLES[col]+"   ·   "+Layout.ACTIONS[row]+"     /     Esc or Start to cancel"

func listen(event):
	var col := listening.x
	var code := -1
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_BACKSPACE,KEY_DELETE]:
			code = 0
		elif col<2:
			code = event.keycode
	elif event is InputEventMouseButton and event.pressed and col==Layout.MOUSE:
		code = event.button_index
	elif event is InputEventJoypadButton and event.pressed:
		if event.button_index==JOY_BUTTON_BACK:
			code = 0
		elif col==Layout.PAD:
			code = event.button_index+1
	elif event is InputEventJoypadMotion and col==Layout.PAD:
		var key := Vector2i(event.device,event.axis)
		if absf(event.axis_value)<0.4:
			axis_ready[key] = true
		if axis_ready.get(key,true) and absf(event.axis_value)>0.75:
			code = 100+event.axis*2+int(event.axis_value>0)
	if code<0:
		return
	if draft.change(col,listening.y,code):
		refresh()
	else:
		note.text = "Reserved shortcut or unsupported input. Try another, or press Esc to cancel."

func _input(event):
	var escape: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE
	var start: bool = event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_START
	if escape or start:
		get_viewport().set_input_as_handled()
		if not visible:
			open_menu()
		elif listening.x>=0:
			refresh()
		elif editing:
			main_page()
		else:
			close_menu()
	elif visible and listening.x>=0:
		get_viewport().set_input_as_handled()
		listen(event)
	elif visible and event is InputEventJoypadButton and event.button_index==JOY_BUTTON_A:
		get_viewport().set_input_as_handled()
		var focus := get_viewport().gui_get_focus_owner()
		if event.pressed and focus is Button and panel.is_ancestor_of(focus):
			focus.pressed.emit()

func _unhandled_input(_event):
	if visible:
		get_viewport().set_input_as_handled()
