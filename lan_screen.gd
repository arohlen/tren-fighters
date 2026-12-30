extends CanvasLayer

const MINT = Color("35f5cf")
const SOFT = Color("bdc7ee")
var lan
var first_button
var panel
var status
var addresses
var ip
var rows := []
var hazards
var maps
var pool
var goal
var seconds
@onready var prefs = get_node("/root/Settings")

func _ready():
	lan = get_parent()
	layer = 8
	hide()

func clear():
	for child in get_children():
		remove_child(child)
		child.queue_free()
	show()
	status = null

func box(rect: Rect2):
	var base := Panel.new()
	base.position = rect.position
	base.size = rect.size
	var style := StyleBoxFlat.new()
	style.bg_color = Color("101127f9")
	style.border_color = MINT
	style.border_width_top = 4
	style.set_corner_radius_all(10)
	base.add_theme_stylebox_override("panel",style)
	add_child(base)
	panel = base

func label(text,x,y,size:=18,tint:=Color.WHITE):
	var node := Label.new()
	node.position = Vector2(x,y)
	node.text = text
	node.add_theme_font_size_override("font_size",size)
	node.add_theme_color_override("font_color",tint)
	panel.add_child(node)
	return node

func button(title,x,y,width,action,primary:=false):
	var node := Button.new()
	node.text = title
	node.position = Vector2(x,y)
	node.custom_minimum_size = Vector2(width,42)
	node.focus_mode = Control.FOCUS_ALL
	if primary:
		var style := StyleBoxFlat.new()
		style.bg_color = MINT
		style.set_corner_radius_all(5)
		for state in ["normal","hover","pressed"]:
			node.add_theme_stylebox_override(state,style)
		for state in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
			node.add_theme_color_override(state,Color("111329"))
	prefs.bind_menu_sound(node,title in ["Back","Unready"])
	node.pressed.connect(action)
	panel.add_child(node)
	return node

func option(values,x,y,width) -> OptionButton:
	var menu := OptionButton.new()
	menu.position = Vector2(x,y)
	menu.custom_minimum_size = Vector2(width,38)
	for value in values:
		menu.add_item(str(value))
	panel.add_child(menu)
	prefs.bind_menu_sound(menu)
	return menu

func field(value,x,y,width,limit):
	var edit := LineEdit.new()
	edit.position = Vector2(x,y)
	edit.custom_minimum_size = Vector2(width,38)
	edit.max_length = limit
	edit.text = value
	panel.add_child(edit)
	return edit

func notice(text):
	if is_instance_valid(status):
		status.text = text

func waiting(text):
	clear()
	box(Rect2(290,280,700,110))
	label(text,28,37,22)

func title(note):
	clear()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("document.body.dataset.menu = 'title'; document.title = 'TREN FIGHTERS'",true)
	var art := preload("res://title.gd").new()
	add_child(art)
	panel = art
	var actions := [lan.setup.bind("local"),lan.setup.bind("host"),lan.setup.bind("join"),
		lan.setup.bind("custom"),get_node("/root/Settings").open_menu,lan.game.request_exit]
	var titles := ["Local Play","Host LAN Game","Join LAN Game","Customize","Settings","Quit"]
	if OS.has_feature("web"):
		titles = ["Local Play","Create Online Room","Join Online Room","Customize","Settings"]
	for i in titles.size():
		var item = button(titles[i],76,245+i*64,338,actions[i],i==0)
		item.custom_minimum_size.y = 51
		item.focus_mode = Control.FOCUS_ALL
		item.add_theme_font_size_override("font_size",19)
		if i==0:
			first_button = item
			item.grab_focus()
	if not note.is_empty():
		status = label(note,53,656,16,Color("ffd477"))

func save_looks():
	for i in rows.size():
		var row = rows[i]
		prefs.looks[i] = [row[0].text,row[1].selected,row[2].selected]
	if prefs.save_preferences()==OK:
		lan.main_menu()
	else:
		notice("Could not save your choices.")

func browser(note):
	clear()
	rows.clear()
	var dim := ColorRect.new()
	dim.color = Color("090923b0")
	dim.size = Vector2(1280,720)
	add_child(dim)
	box(Rect2(94,57,1092,606))
	label("TREN FIGHTERS",34,25,17,MINT)
	var mode: String = lan.page
	var custom := mode=="custom"
	var headings := {"local":"Local Play","host":"Host LAN Game","join":"Join LAN Game","custom":"Customize"}
	if OS.has_feature("web"):
		headings.merge({"host":"Create Online Room","join":"Join Online Room"},true)
		JavaScriptBridge.eval("document.body.dataset.menu = "+JSON.stringify(mode),true)
	label(headings.get(mode,"Match setup"),34,49,38)
	button("Back",890,35,165,lan.cancel_setup)
	label("This computer",34,120,23)
	label("Choose a default name, color and accessory for each player." if custom else ("Two can share a keyboard. For 3–4 players, add a pad per extra seat." if mode=="local" else "Keyboard + mouse for one fighter. Add a controller per extra seat."),34,158,15,SOFT)
	var seats := option(["1 player","2 players","3 players","4 players"],35,195,150)
	seats.visible = not custom
	for i in 4:
		var y := 250+i*49
		var row := [field("",34,y,175,10),option(lan.Stage.NAMES,220,y,135),option(lan.Stage.LOOKS,366,y,180)]
		row[0].placeholder_text = "Player "+str(i+1)
		var saved = prefs.looks[i]
		row[0].text = saved[0]
		row[1].select(saved[1])
		row[2].select(saved[2])
		for node in row:
			node.visible = i==0
		rows.append(row)
	seats.item_selected.connect(show_rows)
	if custom:
		show_rows(3)
		for i in 4:
			var actor := preload("res://fighter.gd").new()
			actor.position = Vector2(665+i*106,363)
			actor.scale = Vector2.ONE*2.35
			actor.collision_layer = 0
			actor.collision_mask = 0
			panel.add_child(actor)
			var row = rows[i]
			var preview := func(_index):
				actor.ink = lan.Stage.COLORS[row[1].selected]
				actor.look = row[2].selected
				actor.queue_redraw()
			row[1].item_selected.connect(preview)
			row[2].item_selected.connect(preview)
			preview.call(0)
			label("P"+str(i+1),650+i*106,389,18,SOFT)
		button("Save",34,483,511,save_looks,true).grab_focus()
		status = label(note,34,550,16,Color("ffd477"))
		return
	if mode=="local":
		seats.select(1)
		show_rows(1)
	if mode in ["","join"]:
		join_form()
	if mode!="join":
		rules_form(312 if mode.is_empty() else 120)
		hazards = option(["Hazards on","Hazards off"],34 if mode.is_empty() else 575,483 if mode.is_empty() else 288,175)
	if mode in ["","local"]:
		var play = button("Local play",220 if mode.is_empty() else 575,483,286 if mode.is_empty() else 477,host_pressed.bind(true),true)
		if mode=="local":
			play.grab_focus()
	if mode in ["","host"]:
		button("Create room" if OS.has_feature("web") else "Host LAN game",575,483,477,host_pressed.bind(false),true)
	if mode in ["host","join"]:
		seats.grab_focus()
	status = label(note,34,550,16,Color("ffd477"))

func join_form():
	if OS.has_feature("web"):
		label("Room code",575,120,23)
		ip = field(lan.invite,575,165,300,12)
		button("Join",886,163,165,join_pressed,true)
		label("Choose your fighter, then join the room.",575,225,16,SOFT)
		return
	label("Find a match",575,120,23)
	addresses = option(["Searching the LAN…"],575,165,475)
	addresses.item_selected.connect(choose_server)
	label("Or enter the host's IP address",575,220,16,SOFT)
	ip = field("",575,248,300,45)
	ip.placeholder_text = "192.168.1.10"
	button("Join",886,246,165,join_pressed,true)

func rules_form(y):
	label("Match rules",575,y,23)
	label("Wins",575,y+38,14,SOFT)
	label("Seconds",671,y+38,14,SOFT)
	label("Maps",786,y+38,14,SOFT)
	goal = option(range(1,11),575,y+60,84)
	goal.select(4)
	seconds = option([30,45,60,90,120],671,y+60,101)
	seconds.select(2)
	maps = choices("All maps",lan.Stage.MAPS,786,y+60,266)
	pool = choices("All pickups",preload("res://weapon.gd").TITLES,575,y+114,477)

func choices(title,values,x,y,width):
	var menu := MenuButton.new()
	menu.text = title+"   ▾"
	menu.position = Vector2(x,y)
	menu.custom_minimum_size = Vector2(width,38)
	panel.add_child(menu)
	prefs.bind_menu_sound(menu)
	var popup := menu.get_popup()
	popup.hide_on_checkable_item_selection = false
	for i in values.size():
		var gear = preload("res://weapon.gd")
		if values==gear.TITLES and i in [0,4,7]:
			popup.add_separator(gear.RARITY[gear.TIERS[i]],100+i)
		popup.add_check_item(values[i],i)
		var index := popup.item_count-1
		popup.set_item_checked(index,true)
		if values==gear.TITLES:
			popup.set_item_tooltip(index,gear.BRANDS[i])
	popup.id_pressed.connect(func(i):
		var index := popup.get_item_index(i)
		popup.set_item_checked(index,not popup.is_item_checked(index))
		menu.text = "%d / %d %s   ▾" % [selected(popup).size(),values.size(),title.substr(4)])
	return popup

func selected(popup):
	return range(popup.item_count).filter(func(i): return popup.is_item_checked(i)).map(func(i): return popup.get_item_id(i))

func show_rows(index):
	for i in rows.size():
		for node in rows[i]:
			node.visible = i<=index

func profiles(local := false) -> Array:
	var result := []
	for row in rows:
		if row[0].visible:
			result.append([row[0].text,row[1].selected,row[2].selected])
	if result.size()>maxi(2 if local else 1,Input.get_connected_joypads().size()+1):
		notice("Connect a controller for each extra player.")
		return []
	return result

func refresh_servers():
	addresses.clear()
	addresses.add_item("Select a host…" if lan.found.size() else "Searching the LAN…")
	for address in lan.found:
		addresses.add_item(lan.found[address][0]+"     "+address)
		addresses.set_item_metadata(addresses.item_count-1,address)

func choose_server(index):
	if index>0:
		ip.text = addresses.get_item_metadata(index)

func host_pressed(local := false):
	var entries := profiles(local)
	if local and entries.size()==1:
		notice("Choose at least two players for local play.")
		return
	if entries.is_empty():
		return
	if selected(maps).is_empty() or selected(pool).is_empty():
		notice("Select at least one map and weapon.")
		return
	lan.game.target = goal.selected+1
	lan.game.duration = int(seconds.text)
	lan.game.maps = selected(maps)
	if local:
		lan.local_players = lan.make_players(1,entries,[])
		lan.local_pool = selected(pool)
		lan.local_hazards = hazards.selected==0
		lan.local_defaults = [entries.size(),lan.game.target,lan.game.duration,lan.game.maps]
		lan.back()
		return
	lan.hazards = hazards.selected==0
	lan.allowed = selected(pool)
	lan.host_game(entries)

func join_pressed():
	var entries := profiles()
	if not entries.is_empty():
		lan.join_game(ip.text.strip_edges(),entries)

func room():
	clear()
	if lan.web_room:
		JavaScriptBridge.eval("delete document.body.dataset.menu",true)
		if lan.lobby:
			JavaScriptBridge.eval("document.title = 'Lobby (%d/4) | TREN FIGHTERS'" % lan.roster.size(),true)
		else:
			JavaScriptBridge.eval("document.title = 'Match | TREN FIGHTERS'",true)
	var id := multiplayer.get_unique_id()
	if not lan.lobby:
		if not lan.active.any(func(r): return r.peer==id):
			box(Rect2(398,20,484,56))
			label("Spectating   •   You join next round",52,14,19)
		else:
			hide()
		return
	box(Rect2(36,18,1208,190))
	label("ONLINE" if lan.web_room else "LAN LOBBY",24,14,23,MINT)
	label("First to %d    /    %ds    /    Esc or Start for menu" % [lan.game.target,lan.game.duration],208,19,17,SOFT)
	for i in lan.roster.size():
		var r = lan.roster[i]
		var x: int = 24+i*288
		label(r.nick+("   (you)" if r.peer==id else ""),x,58,21,lan.Stage.COLORS[r.color])
		label("READY" if lan.ready_peers[r.peer] else "Waiting",x,90,15,SOFT)
	button("Unready" if lan.ready_peers[id] else "Ready",1040,125,140,lan.toggle_ready,true)
	if lan.host:
		var start = button("Start match",870,125,152,lan.begin)
		start.disabled = not lan.can_start()
	if lan.web_room:
		label("Room  "+lan.web_room.code,24,135,18,MINT)
		var link = field(lan.web_room.link,242,126,399,0)
		link.editable = false
		button("Copy invite link",652,125,185,func():
			link.select_all()
			link.grab_focus()
			DisplayServer.clipboard_set(link.text))
		return
	var ips := Array(IP.get_local_addresses()).filter(func(a): return a.contains(".") and not a.contains(":") and not a.begins_with("127."))
	var location := "Host IP   "+", ".join(ips).left(52) if lan.host else "Practice movement while you wait for the host."
	status = label(location,24,139,16,SOFT)
