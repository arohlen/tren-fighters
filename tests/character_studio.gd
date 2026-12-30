extends Control

const GOLD := Color("ffbf55")
const TEXT := Color("f5f2ea")
const MUTED := Color("a4afbe")
const BG := Color("10141d")
const PANEL := Color("1b2230")
const Rig = preload("res://janitor_rig.gd")
const CLIPS := ["Front","Profile","Back","Sweep","Scratch","Flex","Button","Full routine"]
const SHEETS := ["01-Turnaround","02-Anatomy","03-Expressions","04-Uniform","05-Poses","06-Champion"]
const OUT := "res://.godot/studio/"
const RATE := 60.0
const FRAME_NAMES := ["Front","Profile","Back","Sweep","Scratch","Flex • transition","Flex • peak","Button"]
var actor := preload("res://tests/studio_actor.gd").new()
var live := preload("res://beach_janitor.gd").new()
var field := ColorRect.new()
var reference := TextureRect.new()
var rig_panel := Control.new()
var overlays := []
var pose_buttons := []
var adjusters := []
var face: OptionButton
var select: OptionButton
var reference_select: OptionButton
var transport: Button
var scrub: HSlider
var time_label: Label
var metric: Label
var zoom_label: Label
var message: Label
var caption: Label
var moustache: Button
var playing := false
var clock := 0.0
var speed := 1.0
var zoom := 5.2
var pan := Vector2.ZERO
var clip := 0
var duration := 2.0
var busy := false
var model := 0
var sheet_index := 0
var references := {}
var notice := 0.0

func place(parent: Node,item: Control,x,y,w,h):
	parent.add_child(item)
	item.position = Vector2(x,y)
	item.size = Vector2(w,h)
	item.focus_mode = Control.FOCUS_NONE

func block(x,y,w,h,color: Color):
	var tile := ColorRect.new()
	tile.color = color
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(self,tile,x,y,w,h)

func label_at(title: String,x,y,w,size_px := 14,color := TEXT,parent: Node = self) -> Label:
	var l := Label.new()
	l.text = title
	l.add_theme_font_size_override("font_size",size_px)
	l.add_theme_color_override("font_color",color)
	place(parent,l,x,y,w,23)
	return l

func style(c: Color) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = c
	st.set_corner_radius_all(5)
	return st

func decorate(b: Button):
	for state in ["normal","hover","pressed","hover_pressed","disabled"]:
		var color := Color("2a3446")
		if "hover" in state: color = Color("404d63")
		if "pressed" in state: color = GOLD
		b.add_theme_stylebox_override(state,style(color))
		b.add_theme_color_override("font_"+state+"_color",BG if "pressed" in state else TEXT)
	b.add_theme_font_size_override("font_size",14)

func button(title: String,x,y,w,callback: Callable,parent: Node = self,toggle := false) -> Button:
	var b := Button.new()
	decorate(b)
	b.text = title
	b.toggle_mode = toggle
	b.pressed.connect(callback)
	place(parent,b,x,y,w,33)
	return b

func menu(values: Array,x,y,w,callback: Callable,parent: Node = self) -> OptionButton:
	var m := OptionButton.new()
	for v in values: m.add_item(v)
	decorate(m)
	m.item_selected.connect(callback)
	place(parent,m,x,y,w,33)
	return m

func slider(x,y,w,lo,hi,step_size,value,callback: Callable,parent: Node = self) -> HSlider:
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step_size
	s.value = value
	s.value_changed.connect(callback)
	place(parent,s,x,y,w,20)
	return s

func _ready():
	get_window().title = "Tren Fighters   /   Character Studio 1.0"
	size = Vector2(1280,720)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	block(0,0,1280,720,BG)
	block(0,0,1280,67,PANEL)
	block(0,65,1280,2,GOLD)
	label_at("TF",20,13,51,28,GOLD)
	label_at("CHARACTER STUDIO",78,18,310,21)
	label_at("1.0    /    DEVELOPMENT",313,22,260,12,MUTED)
	button("Equipment Lab",548,16,162,func(): get_tree().change_scene_to_file("res://tests/equipment_lab.tscn"))
	button("Map preview",721,16,134,open_map)
	button("Folder",865,16,90,func(): OS.shell_open(ProjectSettings.globalize_path(OUT)))
	button("Export PNG",965,16,135,export_frame)
	button("Export sheet",1110,16,150,export_sheet)
	label_at("CHARACTER",20,88,175,12,GOLD)
	select = menu(["Janitor • Rig","Janitor • Live","The Natural"],20,118,173,choose)
	label_at("POSE  /  CLIP",20,175,170,12,GOLD)
	for i in CLIPS.size():
		var b := button(CLIPS[i],20,205+i*37,173,choose_clip.bind(i),self,true)
		pose_buttons.append(b)
	label_at("CANVAS",20,510,175,12,GOLD)
	menu(["Warm paper","Slate","Sky blue","White"],20,539,173,func(i): field.color = [Color("f7e6cc"),Color("47566f"),Color("95c8da"),Color.WHITE][i])
	field.color = Color("f7e6cc")
	field.clip_contents = true
	place(self,field,210,86,812,512)
	field.gui_input.connect(canvas_input)
	field.add_child(actor)
	field.add_child(live)
	live.at_bucket = true
	reference.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	reference.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	reference.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(self,reference,616,86,406,512)
	caption = label_at("",220,598,820,12,MUTED)
	block(1040,85,220,514,PANEL)
	label_at("INSPECTOR",1055,96,185,12,GOLD)
	place(self,rig_panel,1055,127,190,258)
	for i in 3:
		var key: String = ["width","mass","height"][i]
		var name_label := label_at("",0,i*49,190,13,TEXT,rig_panel)
		var title: String = ["Shoulders","Arm mass","Height"][i]
		var bar := slider(0,23+i*49,188,85,115,1,100,func(v):
			actor.set(key,v/100.0)
			name_label.text = title+"    "+str(int(v))+"%"
			refresh(),rig_panel)
		name_label.text = title+"    100%"
		adjusters.append(bar)
	face = menu(["At rest","Focused","Silent judgment","Disappointed","Surprised"],0,151,190,func(i): actor.expression=i; refresh(),rig_panel)
	moustache = button("Moustache",0,194,190,toggle_hair,rig_panel,true)
	moustache.button_pressed = true
	overlays.append(button("Skeleton",1055,373,92,func(): actor.bones = not actor.bones; refresh(),self,true))
	overlays.append(button("Targets",1153,373,92,func(): actor.grips = not actor.grips; refresh(),self,true))
	metric = label_at("",1055,415,195,12,MUTED)
	label_at("REFERENCE",1055,489,180,12,GOLD)
	reference_select = menu(["Off","Front detail","Turnaround","Construction","Expressions","Workwear","Poses","Champion"],1055,515,190,compare)
	button("Reset edits",1055,556,190,reset_edits)
	block(0,627,1280,93,PANEL)
	transport = button("Play",20,643,85,toggle_play)
	button("- 1f",113,643,54,step_frame.bind(-1))
	button("+ 1f",175,643,54,step_frame.bind(1))
	menu(["0.1×","0.25×","0.5×","1×","2×","4×"],239,643,82,func(i): speed = [0.1,0.25,0.5,1.0,2.0,4.0][i]).select(3)
	scrub = slider(342,650,499,0,2,1.0/RATE,0,seek)
	time_label = label_at("",855,646,155,14)
	button("1×",1003,643,58,fit.bind(1.0))
	button("Fit",1069,643,58,fit.bind(0.0))
	zoom_label = label_at("",1142,646,110,14,GOLD)
	message = label_at("",20,684,1240,13,MUTED)
	choose(0)
	if "--routine" in OS.get_cmdline_user_args(): choose_clip(Rig.ROUTINE)
	hint()

func open_map():
	get_window().title = "Tren Fighters   /   Map Preview"
	get_tree().change_scene_to_file("res://tests/map_preview.tscn")

func hint():
	message.text = "SPACE   Play / pause       ←  →   Step 60 Hz       Scroll   Zoom       Drag   Pan       F   Fit       R   Reset edits"

func notify_user(value: String):
	message.text = value
	notice = 4

func toggle_hair():
	actor.moustache = moustache.button_pressed
	if not actor.moustache:
		notify_user("Historical accuracy warning    /    The championship committee has requested his moustache back.")
	refresh()

func reset_edits():
	for bar in adjusters: bar.value = 100
	face.select(0)
	actor.expression = 0
	moustache.button_pressed = true
	actor.moustache = true
	fit(0)

func choose(i: int):
	model = i
	select.select(i)
	rig_panel.visible = i==0
	actor.visible = i!=1
	live.visible = i==1
	actor.fighter = i==2
	for b in overlays: b.disabled = i==1
	for k in CLIPS.size():
		pose_buttons[k].visible = i==0 or k==0
	pose_buttons[0].text = ["Front","Sweep • beach","Victory"][i]
	choose_clip(0)
	fit(0)

func choose_clip(i: int):
	clip = i
	for k in pose_buttons.size(): pose_buttons[k].set_pressed_no_signal(k==i)
	duration = [2.0,2.0,2.0,2.0,2.0,3.0,2.0,Rig.DURATION][i] if model==0 else (1.6 if model==1 else 1.8)
	scrub.max_value = duration
	seek(1.0 if i in [5,6] else 0.0)
	if i==Rig.ROUTINE:
		fit(0)
		toggle_play()

func fit(value: float):
	var framing := 4.65 if model==2 else (4.9 if model==0 else 5.2)
	if clip==Rig.ROUTINE: framing = minf(4.65/maxf(1,actor.height),field.size.x/134.0)
	zoom = value if value>0 else (minf(4.0,framing) if sheet_index else framing)
	pan = Vector2.ZERO
	refresh()

func compare(i: int):
	sheet_index = i
	reference_select.select(i)
	reference.visible = i!=0
	field.size.x = 406 if i else 812
	if i:
		var file: String = SHEETS[maxi(0,i-2)]
		if not references.has(file):
			var path := "res://docs/characters/references/janitor/sheets/"+file+".png"
			var img := Image.load_from_file(ProjectSettings.globalize_path(path))
			if not img:
				notify_user("Reference missing   /   "+file)
				compare(0)
				return
			references[file] = ImageTexture.create_from_image(img)
		reference.texture = references[file]
		if i==1:
			var crop := AtlasTexture.new()
			crop.atlas = reference.texture
			crop.region = Rect2(10,94,418,857)
			reference.texture = crop
	fit(0)

func canvas_input(e):
	if busy: return
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		pan += e.relative
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		var next := clampf(zoom*(1.15 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1/1.15),0.75,28)
		var offset: Vector2 = e.position-field.size*0.5
		pan = offset+(pan-offset)*next/zoom
		zoom = next
	else: return
	refresh()

func _unhandled_key_input(e):
	if busy or not e.pressed or e.echo: return
	match e.keycode:
		KEY_SPACE: toggle_play()
		KEY_LEFT: step_frame(-1)
		KEY_RIGHT: step_frame(1)
		KEY_F: fit(0)
		KEY_R: reset_edits()

func toggle_play():
	playing = not playing
	transport.text = "Pause" if playing else "Play"

func step_frame(d: int):
	seek(clampf((round(clock*RATE)+d)/RATE,0,duration))

func seek(seconds: float):
	if playing: toggle_play()
	clock = clampf(seconds,0,duration)
	refresh()

func _process(dt):
	if notice>0:
		notice -= dt
		if notice<=0: hint()
	if playing:
		clock = fposmod(clock+dt*speed,duration)
		refresh()

func refresh():
	var center_y := 42.0*actor.height if clip==Rig.ROUTINE else 39.0
	var origin := field.size*0.5+pan+Vector2(0,center_y*zoom)
	actor.position = origin
	actor.scale = Vector2.ONE*zoom
	if model==1:
		live.position = origin-Vector2(1210,617)*zoom
		live.scale = actor.scale
		live.seek(6.0+clock)
		metric.text = "Live renderer\nRig overlays unavailable"
	else:
		actor.sample(clip,clock)
		metric.text = "Projected arm lengths · px\n"+actor.rig.measure("L")+"\n"+actor.rig.measure("R")
	scrub.set_value_no_signal(clock)
	time_label.text = "%05.2f / %.2f s" % [clock,duration]
	zoom_label.text = "%.2f×" % zoom
	caption.text = ["NPC-001    /    Rig prototype","NPC-001    /    Muscle Beach","The Natural    /    Game renderer"][model]+"     •     "+pose_buttons[clip].text
	if clip==Rig.ROUTINE: caption.text += "     /     "+actor.rig.beat

func capture() -> Image:
	var img := get_viewport().get_texture().get_image()
	var box := get_viewport().get_final_transform()*Rect2(field.position,field.size)
	return img.get_region(Rect2i(box))

func save_output(img: Image,tag: String):
	var path := OUT+"%s-%s-%d-%d.png" % [["rig","beach","natural"][model],tag,int(Time.get_unix_time_from_system()),Time.get_ticks_msec()]
	if img.save_png(path)==OK: notify_user("Saved    /    "+path)
	else: notify_user("Could not save "+path)

func export_frame():
	if busy: return
	busy = true
	var tag := "%s-f%03d"%[[CLIPS[clip],"Sweep","Victory"][model],roundi(clock*RATE)]
	await RenderingServer.frame_post_draw
	save_output(capture(),tag)
	busy = false

func export_sheet():
	if busy: return
	busy = true
	var shield := Control.new()
	place(self,shield,0,0,1280,720)
	var previous := [clip,clock,playing,zoom,pan]
	var sheet := Image.create_empty(4*406,2*300,false,Image.FORMAT_RGBA8)
	sheet.fill(BG)
	var strip := ColorRect.new()
	strip.color = PANEL
	place(self,strip,0,622,812,88)
	var title := label_at("",24,18,744,29,GOLD,strip)
	for i in 8:
		if clip==Rig.ROUTINE:
			seek([0.55,2.52,3.33,4.58,5.92,7.85,8.77,10.05][i])
		elif model==0:
			choose_clip([0,1,2,3,4,5,5,6][i])
			seek([0,0,0,0.5,0.25,0.48,1.0,1.0][i])
		else: seek(i*duration/8)
		var sheet_zoom := 2.22 if sheet_index else 4.44
		fit(sheet_zoom/maxf(1,actor.height) if clip==Rig.ROUTINE else sheet_zoom)
		var pose_name: String = FRAME_NAMES[i] if model==0 else pose_buttons[0].text
		if clip==Rig.ROUTINE: pose_name = actor.rig.beat
		title.text = "%02d    %s    /    %.2f s" % [i+1,pose_name,clock]
		await RenderingServer.frame_post_draw
		var cell := capture()
		cell.resize(406,256 if sheet_index==0 else 512)
		var origin := Vector2i((i%4)*406,floori(i/4.0)*300)
		sheet.blit_rect(cell,Rect2i(0,128 if sheet_index else 0,406,256),origin)
		var region := Rect2i(get_viewport().get_final_transform()*Rect2(strip.position,strip.size))
		var banner := get_viewport().get_texture().get_image().get_region(region)
		banner.resize(406,44,Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(banner,Rect2i(0,0,406,44),origin+Vector2i(0,256))
	strip.queue_free()
	choose_clip(previous[0])
	zoom = previous[3]
	pan = previous[4]
	seek(previous[1])
	if previous[2]: toggle_play()
	shield.queue_free()
	busy = false
	save_output(sheet,"sheet")
