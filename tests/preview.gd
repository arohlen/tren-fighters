extends SceneTree

func _initialize():
	capture.call_deferred()

func capture():
	if "--locker" in OS.get_cmdline_user_args():
		change_scene_to_file("res://main.tscn")
		await scene_changed
		await locker_frame("title")
		var lan = current_scene.lan
		lan.setup("custom")
		var ui = lan.screen
		for i in 4:
			var choice = ui.rows[i][2]
			choice.select([1,5,10,13][i])
			choice.item_selected.emit(choice.selected)
		await locker_frame("locker")
		lan.main_menu()
		lan.setup("local")
		ui.rows[0][2].select(5)
		await locker_frame("local")
		lan.main_menu()
		ui.hide()
		var backdrop := ColorRect.new()
		backdrop.size = Vector2(1280,720)
		backdrop.color = Color("101127")
		root.add_child(backdrop)
		var roster := []
		for i in lan.Stage.LOOKS.size():
			var actor = lan.Stage.Fighter.new()
			roster.append(actor)
			actor.preview = true
			actor.ink = lan.Stage.COLORS[(i+i/4)%4]
			actor.look = i
			actor.position = Vector2(160+320*(i%4),141+180*(i/4))
			actor.scale = Vector2.ONE*1.52
			actor.collision_layer = 0
			actor.collision_mask = 0
			backdrop.add_child(actor)
			var caption := Label.new()
			caption.position = actor.position+Vector2(-150,6)
			caption.size.x = 300
			caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			caption.text = lan.Stage.LOOKS[i]
			caption.add_theme_font_size_override("font_size",18)
			backdrop.add_child(caption)
		await locker_frame("roster")
		const Gear = preload("res://accessory.gd")
		roster[Gear.PROTEIN].flash = 0.1
		roster[Gear.BULK].was_falling = true
		roster[Gear.TREN].heat = 3
		roster[Gear.INFLUENCER].celebrate()
		roster[Gear.NATURAL].strike(lan.Stage.Fighter.Strike.PUNCH)
		await create_timer(0.16).timeout
		await locker_frame("reactions")
		for i in roster.size():
			var actor = roster[i]
			actor.scale = Vector2.ONE
			actor.facing = -1
			actor.stride = 0.9
			actor.phase = 0.9+i*0.35
			actor.lean = -6
			actor.queue_redraw()
		await locker_frame("game-size")
		backdrop.queue_free()
		var game = current_scene
		game.set_physics_process(false)
		game.replace_stage(true,0)
		var arena = game.arena
		arena.set_physics_process(false)
		arena.fx.camera.enabled = false
		root.get_node("Settings").blood = false
		root.canvas_transform = Transform2D(0.0,Vector2(2,2),0.0,Vector2(-640,-670))
		for i in 2:
			var p = arena.players[i]
			p.position = Vector2(510+i*260,590)
			p.look = [Gear.SARM,Gear.BRO][i]
			p.queue_redraw()
		await locker_frame("before-drop")
		for p in arena.players:
			arena.eliminate(p)
		await create_timer(0.24).timeout
		await locker_frame("after-drop")
		current_scene.queue_free()
		await create_timer(0.3).timeout
		quit()
		return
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
		stage.explode(Vector2(590,397),true)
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
		var sheet := Image.create_empty(960,810,false,Image.FORMAT_RGB8)
		for i in 6:
			if i==5:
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
	if "--launcher" in OS.get_cmdline_user_args():
		for p in arena.players:
			arena.summon(p,arena.K.ROCKET)
		for i in 36:
			await physics_frame
			for p in arena.players:
				p.step(1.0/120,0,p==arena.players[0],false)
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
		arena.players[0].step(1.0/120,1 if i>25 else 0,false,false)
		arena.players[1].step(1.0/120,-1 if i>32 else 0,false,i==23)
	await save_frame()

func locker_frame(name):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+name+".png")

func save_frame(name := "preview"):
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	frame.resize(960,540)
	var status := frame.save_png("user://"+name+".png")
	if name=="preview":
		quit(status)
