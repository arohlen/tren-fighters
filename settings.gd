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
var preference_path := "user://presentation.cfg"
var looks := [["",0,0],["",1,0],["",2,0],["",3,0]]
var volume := 1.0
var shake := 1.0
var flashes := 1.0
var blood := true
var beach_symbols := false
var axis_ready := {}
var menu_audio := preload("res://weapon_audio.gd").new()
var next_tick := 0

func _ready():
	var confirm := InputEventJoypadButton.new()
	confirm.device = -1
	confirm.button_index = JOY_BUTTON_A
	if not InputMap.action_has_event("ui_accept",confirm):
		InputMap.action_add_event("ui_accept",confirm)
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(menu_audio)
	layer = 50
	bindings.restore()
	restore_preferences()
	hide()

func restore_preferences():
	var config := ConfigFile.new()
	if config.load(preference_path)!=OK:
		return
	for key in ["volume","shake","flashes"]:
		var value = config.get_value("effects",key,1.0)
		if value is float or value is int:
			set(key,clampf(value,0,1))
	blood = config.get_value("effects","blood",true)==true
	beach_symbols = config.get_value("effects","beach_symbols",false)==true
	for i in 4:
		var row = config.get_value("players",str(i),[])
		if row is Array and row.size()==3 and row[0] is String and row[1] is int and row[2] is int:
			looks[i] = [row[0].left(10),clampi(row[1],0,3),clampi(row[2],0,preload("res://accessory.gd").KING)]

func save_preferences():
	var config := ConfigFile.new()
	for key in ["volume","shake","flashes","blood","beach_symbols"]:
		config.set_value("effects",key,get(key))
	for i in 4:
		config.set_value("players",str(i),looks[i])
	return config.save(preference_path)

func open_menu():
	game = get_tree().current_scene
	lan = game.get("lan") if game else null
	paused_local = not (lan and lan.opened)
	if paused_local:
		get_tree().paused = true
	show()
	main_page()

func close_menu():
	if lan and lan.page=="title":
		lan.screen.first_button.grab_focus()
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
		if child==menu_audio:
			continue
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

func menu_cue(cue: StringName):
	var now := Time.get_ticks_msec()
	if cue in [&"menu_tick",&"menu_adjust"] and now<next_tick:
		return
	next_tick = now+65
	menu_audio.play(cue)

func bind_menu_sound(control: Control,back := false):
	# Wait until the page has assigned initial focus.
	bind_navigation.call_deferred(control)
	if control is OptionButton or control is MenuButton:
		control.get_popup().id_pressed.connect(func(_id): menu_cue(&"menu_select"))
	elif control is CheckButton:
		control.toggled.connect(func(_on): menu_cue(&"menu_select"))
	elif control is BaseButton:
		control.pressed.connect(menu_cue.bind(&"menu_back" if back else &"menu_select"))

func bind_navigation(control):
	if not is_instance_valid(control) or not control.is_inside_tree():
		return
	control.mouse_entered.connect(menu_cue.bind(&"menu_tick"))
	control.focus_entered.connect(func():
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			menu_cue(&"menu_tick"))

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
	bind_menu_sound(node,title in ["Back","Cancel","Resume","Main menu","Leave LAN"])
	node.pressed.connect(action)
	panel.add_child(node)
	return node

func main_page():
	editing = false
	page(155,113,970,494)
	var on_title: bool = lan!=null and lan.page=="title"
	label("Sound & effects",498,57,32)
	label("Saved on this computer",500,115,16,SOFT)
	var warning := label("",500,457,16,Color.SALMON)
	for key in ["volume","shake","flashes"]:
		var y := 162+["volume","shake","flashes"].find(key)*68
		label({"volume":"Effects volume","shake":"Screen shake","flashes":"Flash intensity"}[key],500,y,17)
		var value := label("%d%%" % roundi(get(key)*100),856,y,17,GREEN)
		var slider := HSlider.new()
		slider.position = Vector2(500,y+28)
		slider.size = Vector2(410,22)
		slider.step = 5
		slider.value = get(key)*100
		panel.add_child(slider)
		bind_menu_sound(slider)
		slider.value_changed.connect(func(amount):
			set(key,amount/100.0)
			menu_cue(&"menu_adjust")
			value.text = "%d%%" % amount
			if save_preferences()!=OK:
				warning.text = "Could not save settings.")
	var toggle := CheckButton.new()
	toggle.position = Vector2(495,364)
	toggle.size = Vector2(420,45)
	toggle.text = "Cartoon blood and stains"
	toggle.button_pressed = blood
	panel.add_child(toggle)
	bind_menu_sound(toggle)
	toggle.toggled.connect(func(enabled):
		blood = enabled
		if save_preferences()!=OK:
			warning.text = "Could not save settings.")
	var symbols := CheckButton.new()
	symbols.position = Vector2(495,410)
	symbols.size = Vector2(420,42)
	symbols.text = "Muscle Beach · Overlap symbols"
	symbols.button_pressed = beach_symbols
	panel.add_child(symbols)
	bind_menu_sound(symbols)
	symbols.toggled.connect(func(enabled):
		beach_symbols = enabled
		if save_preferences()!=OK:
			warning.text = "Could not save settings.")
	label("TREN FIGHTERS",37,33,16,GREEN)
	label("Settings" if on_title else "Game menu",35,57,36)
	var live: bool = lan!=null and lan.online
	label("Play continues while this menu is open." if live else ("Start or Esc to go back" if on_title else "Start or Esc to resume"),37,115,16,SOFT)
	button("Back" if on_title else "Resume",36,165,378,48,close_menu,true).grab_focus()
	button("Controls",36,224,378,48,controls_page)
	if lan and not on_title:
		button("Main menu",36,401,378,48,return_home)
		var action := "Leave LAN" if lan.opened else "LAN play"
		if not OS.has_feature("web"):
			button(action,36,283,378,48,toggle_lan)
		if not lan.opened:
			var title := "Start match" if game.phase==game.Phase.PRACTICE else "Practice"
			if game.phase==game.Phase.FINISHED:
				title = "Rematch"
			button(title,36,342,378,48,toggle_practice)
		elif live and lan.host and game.phase==game.Phase.FINISHED:
			button("Rematch",36,342,378,48,rematch)

func return_home():
	close_menu()
	lan.main_menu()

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
	label("Select a binding to change it. Tap Emote for a voice line or hold for the wheel.",225,34,17,SOFT)
	cells.clear()
	for i in Layout.ACTIONS.size():
		label(Layout.ACTIONS[i],35,106+31*i,17)
	for col in 4:
		var x := 204+col*220
		label(Layout.TITLES[col],x+5,73,17,GREEN if col!=1 else Color("ff8594"))
		var column := []
		for row in Layout.ACTIONS.size():
			column.append(button("",x,103+31*row,209,29,capture.bind(col,row)))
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
		menu_cue(&"menu_select")
		refresh()
	else:
		note.text = "Reserved shortcut or unsupported input. Try another, or press Esc to cancel."

func _input(event):
	var escape: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE
	var start: bool = event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_START
	var east: bool = event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_B
	if east and not visible:
		var scene = get_tree().current_scene
		var browser = scene.get("lan") if scene else null
		if browser and browser.opened and browser.page!="title" and not browser.online and not browser.connecting:
			get_viewport().set_input_as_handled()
			menu_cue(&"menu_back")
			browser.cancel_setup()
		return
	if escape or start or (east and listening.x<0):
		get_viewport().set_input_as_handled()
		if visible:
			menu_cue(&"menu_back")
		if not visible:
			var current = get_tree().current_scene
			var session = current.get("lan") if current else null
			if session and session.page in ["local","host","join","custom"]:
				menu_cue(&"menu_back")
				session.main_menu()
			else:
				menu_cue(&"menu_select")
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
			if focus.toggle_mode:
				focus.button_pressed = not focus.button_pressed
			else:
				focus.pressed.emit()

func _unhandled_input(_event):
	if visible:
		get_viewport().set_input_as_handled()
