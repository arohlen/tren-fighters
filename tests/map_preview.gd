extends Node2D

var arena
var weather
var hud := CanvasLayer.new()
var info := Label.new()
var edges := false
var overlay := Node2D.new()
var lineup := false
var playing := false
var drop_mode := 0
const DROP_LABELS := ["Normal", "Nugget", "Rage"]
var capture_pending := false

func _ready():
	playing = "--combat" in OS.get_cmdline_user_args()
	add_child(hud)
	hud.layer = 20
	var bar := ColorRect.new()
	bar.color = Color("101127f5")
	bar.position.y = 654
	bar.size = Vector2(1280,66)
	hud.add_child(bar)
	info.position = Vector2(20,661)
	info.add_theme_font_size_override("font_size",15)
	info.add_theme_color_override("font_color",Color("ffde98"))
	hud.add_child(info)
	add_child(overlay)
	overlay.z_index = 9
	overlay.draw.connect(draw_edges)
	load_map(preload("res://arena.gd").BEACH)

func load_map(index):
	if arena:
		remove_child(arena)
		arena.queue_free()
	arena = preload("res://arena.tscn").instantiate()
	arena.layout = index
	arena.seats = 4
	arena.practice = false
	update_drops()
	add_child(arena)
	arena.set_physics_process(playing)
	arena.fx.camera.enabled = false
	weather = arena.background.weather
	if weather: weather.load_animation_cache()
	for i in 4:
		var p = arena.players[i]
		p.look = [2,3,4,8][i]
		p.set_physics_process(playing)
		p.step(1.0/120,0,false,false)
		p.queue_redraw()
	show_cast()

func update_drops():
	const K = preload("res://weapon.gd").Kind
	arena.enabled = [K.values(), [K.NUGGET], [K.RAGE]][drop_mode]

func show_cast():
	for p in arena.players:
		p.visible = lineup or playing
	for b in arena.blocks:
		b.visible = lineup or playing
	arena.fx.visible = playing

func draw_edges():
	if edges:
		for i in arena.ledges.size():
			var r = Rect2(arena.terrain.bodies[i].position,arena.ledges[i].size)
			overlay.draw_rect(r,Color("65ffe1") if i>=arena.solid_count else Color("ff6078"),false,2)

func _process(_dt):
	if edges:
		overlay.queue_redraw()
	if hud.visible:
		var status := "LIVE" if playing else "STUDY"
		if weather:
			status += "   %05.2f s   %s" % [weather.seconds,"RUN" if weather.running else "HOLD"]
		if playing:
			status += "   [F6] Drops: "+DROP_LABELS[drop_mode]
		elif weather:
			status += "    [F5] Bag "+flag(arena.hazards)+"    [Shift+5] Left"
		info.text = "%s     /     %s     /     %d FPS       [F1] Map    [F2] Fighters    [F3] Edges    [F4] Play/reset    [F8] Hide    [F9] PNG" % [arena.MAPS[arena.layout],status,Engine.get_frames_per_second()]
		if weather and not playing:
			info.text += "\n[1/2/3] Surf/Sky/Rower  [4] Rower  [5] Hit  [6] Pause  [7/8] ±1s  [9] Walk  [0] Dog  [P] Photo  [B/V] Bench  [F] Flex  [J] Pose  [H] History  [T] Trolley  [X] %s" % flag(weather.contest.enabled)

func flag(on):
	return "ON" if on else "OFF"

func _input(event):
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_F1: load_map((arena.layout+1)%arena.MAPS.size())
		KEY_F2:
			if not playing:
				lineup = not lineup
				show_cast()
		KEY_F3:
			edges = not edges
			overlay.queue_redraw()
		KEY_F4:
			playing = not playing
			load_map(arena.layout)
		KEY_F6:
			if playing:
				drop_mode = (drop_mode+1)%DROP_LABELS.size()
				update_drops()
		KEY_F8: hud.visible = not hud.visible
		KEY_F9: save_frame()
		_:
			if not weather or playing:
				return
			match event.keycode:
				KEY_1: weather.ocean = not weather.ocean
				KEY_2: weather.sky = not weather.sky
				KEY_3: weather.cameo = not weather.cameo
				KEY_4:
					weather.cameo = true
					weather.running = true
					weather.seconds = 12.0
				KEY_F5:
					arena.hazards = not arena.hazards
					arena.beach.angle = 0.0
					arena.beach.speed = 0.0
					arena.beach.returning = false
					arena.beach.upcoming = 0
				KEY_5:
					if arena.hazards:
						var bag = arena.beach
						bag.strike(bag.HOOK+Vector2.DOWN.rotated(-bag.angle)*bag.LENGTH,-1 if event.shift_pressed else 1)
				KEY_6: weather.running = not weather.running
				KEY_9: weather.promenade.visible = not weather.promenade.visible
				KEY_X: weather.contest.enabled = not weather.contest.enabled
				KEY_H,KEY_T:
					weather.contest.enabled = true
					weather.running = true
					weather.seconds = weather.caretaker.HISTORY if event.keycode==KEY_H else weather.caretaker.LIFT
				KEY_F,KEY_J:
					weather.contest.enabled = true
					weather.promenade.show()
					weather.running = true
					weather.seconds = weather.contest.START+(7.65 if event.keycode==KEY_J else 0.0)
				KEY_V: weather.bench.visible = not weather.bench.visible
				KEY_B:
					weather.bench.show()
					weather.running = true
					weather.seconds = weather.bench.START
				KEY_0,KEY_P,KEY_R:
					weather.promenade.show()
					weather.running = true
					weather.seconds = {KEY_0:weather.promenade.DOG_START,KEY_P:weather.promenade.PHOTO_START,KEY_R:0.0}[event.keycode]
				KEY_7,KEY_8:
					weather.running = false
					weather.seconds = maxf(0,weather.seconds+(-1 if event.keycode==KEY_7 else 1))
				_: return
	get_viewport().set_input_as_handled()

func _physics_process(dt):
	if weather and not playing and weather.running:
		arena.beach.advance(dt)

func save_frame():
	if capture_pending:
		return
	capture_pending = true
	var restore := hud.visible
	hud.hide()
	await RenderingServer.frame_post_draw
	var path := "user://map-%d.png" % Time.get_ticks_msec()
	var err := get_viewport().get_texture().get_image().save_png(path)
	print(ProjectSettings.globalize_path(path)," ",error_string(err))
	hud.visible = restore
	capture_pending = false
