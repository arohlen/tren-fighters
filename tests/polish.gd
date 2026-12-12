extends SceneTree

var failed := false

func check(ok,label):
	failed = failed or not ok
	print("PASS " if ok else "FAIL ",label)

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var game = current_scene
	var lan = game.lan
	var ui = lan.screen
	var prefs = root.get_node("Settings")
	prefs.preference_path = "user://test-presentation-%d.cfg" % OS.get_process_id()
	check(lan.page=="title" and game.arena==null,"static main menu")
	var cues := []
	prefs.menu_audio.triggered.connect(func(cue): cues.append(cue))
	await process_frame
	var hover := InputEventMouseMotion.new()
	hover.position = ui.first_button.get_global_rect().get_center()
	root.push_input(hover,true)
	check(cues.has(&"menu_tick"),"title hover audio")
	ui.first_button.pressed.emit()
	check(cues.back()==&"menu_select","menu selection audio")
	lan.main_menu()
	lan.setup("custom")
	const Gear = preload("res://accessory.gd")
	check(ui.rows.size()==4 and ui.rows[0][2].item_count==16 and Gear.RASTA_TAM==16,"full gym roster without the conversion tam")
	var row = ui.rows[0]
	var arrows = ui.panel.get_children().filter(func(node): return node is Button and node.text in ["‹","›"])
	row[2].select(0)
	arrows[0].pressed.emit()
	check(row[2].selected==Gear.SPOTTER,"Locker Room wraps to the last personality")
	arrows[1].pressed.emit()
	check(row[2].selected==Gear.CLASSIC,"Locker Room wraps to Classic")
	row[0].text = "Nova"
	row[1].select(2)
	row[2].select(Gear.SPOTTER)
	ui.save_looks()
	prefs.open_menu()
	prefs.next_tick = 0
	for node in prefs.panel.get_children():
		if node is HSlider:
			node.value = 5
			node.value = 0
		if node is CheckButton:
			node.button_pressed = true
			node.button_pressed = false
	check(cues.has(&"menu_adjust"),"slider audio")
	prefs.close_menu()
	prefs.looks[0] = ["",0,0]
	prefs.blood = true
	prefs.volume = 1
	prefs.shake = 1
	prefs.flashes = 1
	prefs.restore_preferences()
	check(not prefs.blood and prefs.volume==0 and prefs.shake==0 and prefs.flashes==0,"preferences reload")
	lan.setup("local")
	ui.host_pressed(true)
	var a = game.arena
	check(a.names[0]=="Nova" and a.players[0].look==Gear.SPOTTER and a.colors[0]==a.COLORS[2],"custom appearance reaches local match")
	var fx = a.fx
	var before = a.get_child_count()
	a.ring(Vector2(640,350),120,Color.WHITE)
	fx.burst(Vector2(640,350),"splash")
	fx._process(0.01)
	check(a.get_child_count()==before and fx.camera.offset==Vector2.ZERO and fx.particles.all(func(p): return p.kind!="splash"),"reduced effects")
	prefs.blood = true
	prefs.shake = 1
	prefs.flashes = 1
	fx.burst(Vector2(640,350),"splash")
	fx._process(0.01)
	check(fx.camera.offset!=Vector2.ZERO and fx.particles.any(func(p): return p.kind=="splash"),"impact particles and camera impulse")
	fx.stains.append({"life":1.0,"body":a.terrain.bodies[0],"x":30,"size":4})
	prefs.blood = false
	fx._process(0.01)
	check(fx.stains.is_empty() and fx.particles.all(func(p): return p.kind!="splash"),"existing stains and droplets clear")
	prefs.open_menu()
	prefs.return_home()
	await process_frame
	check(not paused and game.arena==null and lan.page=="title","return home")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(prefs.preference_path))
	quit(int(failed))
