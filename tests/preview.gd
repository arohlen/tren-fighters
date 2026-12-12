extends SceneTree

func _initialize():
	capture.call_deferred()

func capture():
	if "--controls" in OS.get_cmdline_user_args():
		change_scene_to_file("res://match.tscn")
		await scene_changed
		var menu := root.get_node("Settings")
		menu.open_menu()
		await save_frame("menu")
		menu.controls_page()
		await save_frame()
		return
	if "--lan" in OS.get_cmdline_user_args() or "--lobby" in OS.get_cmdline_user_args():
		var game = load("res://match.tscn").instantiate()
		root.add_child(game)
		game.lan.loopback_only = true
		game.lan.handle_key(KEY_L)
		if "--lobby" in OS.get_cmdline_user_args():
			game.lan.host_game([["Andreas",0,true],["Player 2",1,false],["Player 3",2,true],["Player 4",3,false]])
			game.lan.toggle_ready()
		for i in 45:
			await physics_frame
		await save_frame()
		return
	if "--round" in OS.get_cmdline_user_args():
		var game = load("res://match.tscn").instantiate()
		root.add_child(game)
		await physics_frame
		await save_frame("countdown")
		game.scores = [3,2]
		game.winner = 0
		game.results()
		for i in 105:
			await physics_frame
		await save_frame()
		return
	var arena = load("res://arena.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	if "--launcher" in OS.get_cmdline_user_args():
		for p in arena.players:
			arena.summon(p,arena.K.ROCKET)
		for i in 36:
			await physics_frame
			for p in arena.players:
				p.step(1.0/120,0,p==arena.players[0],false,false)
		await save_frame()
		return
	if "--shots" in OS.get_cmdline_user_args():
		for p in arena.players:
			arena.spawn_weapon(arena.K.SNIPER if p.facing>0 else arena.K.PISTOL,p.position).take(p)
		for i in 30:
			await physics_frame
			arena._physics_process(1.0/120)
		for p in arena.players:
			p.item.fire()
		arena.advance_weapons(1.0/120)
		await save_frame()
		return
	if "--weapons" in OS.get_cmdline_user_args():
		arena.players[0].position = Vector2(310,485)
		arena.players[1].position = Vector2(970,485)
		for i in 8:
			arena.spawn_weapon(i,Vector2(220+i*116,610))
		for p in arena.players:
			arena.spawn_weapon(arena.K.SNIPER if p.facing>0 else arena.K.ROCKET,p.position).take(p)
		for i in 80:
			await physics_frame
			arena._physics_process(1.0/120)
		await save_frame()
		return
	if "--combat" in OS.get_cmdline_user_args():
		arena.players[0].position.x = 598
		arena.players[1].position.x = 640
		for i in 35:
			await physics_frame
			if i==21:
				arena.spawn_weapon(arena.K.LASER,Vector2(640,610)).take(arena.players[1])
				arena.players[0].strike(arena.Fighter.Strike.KICK)
			arena._physics_process(1.0/120)
		await save_frame()
		return
	for i in 60:
		await physics_frame
		arena.players[0].step(1.0/120,1 if i>25 else 0,false,false,false)
		arena.players[1].step(1.0/120,-1 if i>32 else 0,false,i==23,false)
	await save_frame()

func save_frame(name := "preview"):
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	frame.resize(960,540)
	var status := frame.save_png("user://"+name+".png")
	if name=="preview":
		quit(status)
