extends SceneTree

func _initialize():
	capture.call_deferred()

func capture():
	if "--polish" in OS.get_cmdline_user_args():
		change_scene_to_file("res://main.tscn")
		await scene_changed
		await save_frame("title")
		var menu := root.get_node("Settings")
		menu.open_menu()
		await save_frame("settings")
		menu.close_menu()
		for page in ["local","host","join","custom"]:
			current_scene.lan.main_menu()
			current_scene.lan.setup(page)
			await save_frame(page)
		quit()
		return
	if "--effects" in OS.get_cmdline_user_args():
		change_scene_to_file("res://match.tscn")
		await scene_changed
		current_scene.set_physics_process(false)
		current_scene.overlay.hide()
		current_scene.replace_stage(false,0)
		var stage = current_scene.arena
		stage.players[0].position = Vector2(525,430)
		stage.players[1].position = Vector2(785,430)
		stage.ring(Vector2(590,397),205,Color.AQUA)
		await create_timer(0.085).timeout
		await save_frame("effects")
		await create_timer(0.92).timeout
		await save_frame("stains")
		quit()
		return
	if "--maps" in OS.get_cmdline_user_args():
		var game = load("res://match.tscn").instantiate()
		root.add_child(game)
		game.set_physics_process(false)
		game.overlay.hide()
		game.seats = 4
		var count: int = game.arena.MAPS.size()+1
		var sheet := Image.create_empty(960,270*ceili(count/2.0),false,Image.FORMAT_RGB8)
		for i in count:
			if i>=game.arena.MAPS.size():
				game.lan.handle_key(KEY_L)
			else:
				game.replace_stage(false,i)
				game.arena.terrain.advance(7 if i==4 else 4)
				for j in 4:
					game.arena.players[j].look = (4*i+j)%game.arena.LOOKS.size()
					game.arena.players[j].queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var picture := root.get_texture().get_image()
			picture.resize(480,270)
			picture.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(picture,Rect2i(0,0,480,270),Vector2i(i%2*480,floori(i/2.0)*270))
		quit(sheet.save_png("user://maps.png"))
		return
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
			game.lan.host_game([["Andreas",0,1],["Player 2",1,0],["Player 3",2,1],["Player 4",3,0]])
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
	if "--rage" in OS.get_cmdline_user_args():
		arena.fx.camera.enabled = false
		root.canvas_transform = Transform2D(0,Vector2(4,4),0,Vector2(-1920,-2000))
		for p in arena.players:
			p.position = Vector2(640-p.facing*129,630)
			arena.summon(p,arena.K.RAGE)
		for i in 4:
			arena.spawn_weapon(arena.K.SHAKER+i,Vector2(580+40*i,610))
		for i in 145:
			await physics_frame
			if i==60:
				for p in arena.players:
					p.item.fire()
			arena._physics_process(1.0/120)
			if i in [55,77,98,141]:
				await save_frame("rage"+str(i))
		quit()
		return
	if "--pre" in OS.get_cmdline_user_args():
		arena.fx.camera.enabled = false
		root.canvas_transform = Transform2D(0,Vector2(5,5),0,Vector2(-2560,-2560))
		for p in arena.players:
			p.position = Vector2(640-p.facing*65,630)
			arena.summon(p,arena.K.PRE)
		arena.spawn_weapon(arena.K.PRE,Vector2(640,610))
		for i in 80:
			await physics_frame
			arena._physics_process(1.0/120)
		await save_frame()
		return
	if "--shaker" in OS.get_cmdline_user_args():
		arena.fx.camera.enabled = false
		root.canvas_transform = Transform2D(0,Vector2(3,3),0,Vector2(-1260,-1430))
		var user = arena.players[0]
		user.position = Vector2(510,630)
		arena.summon(user,arena.K.SHAKER)
		arena.network_inputs = [[0.0,32,Vector2.ZERO],arena.NEUTRAL]
		for i in 155:
			await physics_frame
			if i==126:
				arena.network_inputs[0] = arena.NEUTRAL
			arena._physics_process(1.0/120)
			if i in [51,61,136,150]:
				await save_frame("shake"+str(i))
		quit()
		return
	if "--kettlebell" in OS.get_cmdline_user_args():
		arena.fx.camera.enabled = false
		root.canvas_transform = Transform2D(0,Vector2(4,4),0,Vector2(-1920,-1880))
		for p in arena.players:
			p.position = Vector2(640-p.facing*76,630)
			arena.summon(p,arena.K.KETTLEBELL)
		for i in 66:
			await physics_frame
			for p in arena.players:
				if i==5:
					p.item.fire()
				p.item.advance(1.0/120)
				p.step(1.0/120,0,false,false)
				p.position.x = 640-p.facing*76
				p.item.sync_grip()
			if i in [3,20,30,39,50,62]:
				await save_frame("bell"+str(i))
		quit()
		return
	if "--barbell" in OS.get_cmdline_user_args():
		arena.fx.camera.enabled = false
		root.canvas_transform = Transform2D(0,Vector2(4,4),0,Vector2(-1920,-2000))
		for p in arena.players:
			p.position = Vector2(640-p.facing*78,630)
			arena.summon(p,arena.K.BARBELL)
		for i in 36:
			await physics_frame
			arena._physics_process(1.0/120)
		arena.players[1].item.fire()
		for i in 202:
			await physics_frame
			arena._physics_process(1.0/120)
			if i in [35,39,46,54,127,197,201]:
				await save_frame("bar"+str(i))
		quit()
		return
	if "--dumbbell" in OS.get_cmdline_user_args():
		arena.fx.camera.enabled = false
		root.canvas_transform = Transform2D(0,Vector2(5,5),0,Vector2(-2560,-2660))
		for p in arena.players:
			p.position = Vector2(640-p.facing*52,630)
			arena.summon(p,arena.K.DUMBBELL)
		for i in 36:
			await physics_frame
			arena._physics_process(1.0/120)
		await save_frame()
		return
	if "--plate" in OS.get_cmdline_user_args():
		for p in arena.players:
			arena.summon(p,arena.K.PLATE)
		for i in 36:
			await physics_frame
			for p in arena.players:
				p.step(1.0/120,0,p==arena.players[0],false)
		await save_frame()
		return
	if "--shots" in OS.get_cmdline_user_args():
		for p in arena.players:
			arena.spawn_weapon(arena.K.PLATE if p.facing>0 else arena.K.DUMBBELL,p.position).take(p)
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
		for i in 9:
			arena.spawn_weapon(i,Vector2(208+i*108,610))
		for p in arena.players:
			arena.spawn_weapon(arena.K.BARBELL if p.facing>0 else arena.K.SHAKER,p.position).take(p)
		arena.players[0].rage = 12
		arena.players[0].shield = true
		arena.players[1].boost = 8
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
				arena.spawn_weapon(arena.K.BARBELL,Vector2(640,610)).take(arena.players[1])
				arena.players[0].strike(arena.Fighter.Strike.KICK)
			arena._physics_process(1.0/120)
		await save_frame()
		return
	for i in 60:
		await physics_frame
		arena.players[0].step(1.0/120,1 if i>25 else 0,false,false)
		arena.players[1].step(1.0/120,-1 if i>32 else 0,false,i==23)
	await save_frame()

func save_frame(name := "preview"):
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	frame.resize(960,540)
	var status := frame.save_png("user://"+name+".png")
	if name=="preview":
		quit(status)
