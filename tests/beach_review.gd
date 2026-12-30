extends SceneTree

# Staged gameplay captures. Use --fixed-fps 60 at 1280x720 with graphics.
const OUT := "res://.godot/beach-review/"
var game
var arena
var weather

func _initialize():
	run.call_deferred()

func capture(label: String):
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size()==Vector2i(1280,720))
	assert(image.save_png(OUT+label+".png")==OK)

func stage(points: Array,looks: Array):
	for i in 4:
		var actor = arena.players[i]
		actor.look = looks[i]
		actor.position = points[i]
		actor.facing = 1 if i%2==0 else -1
		actor.step(1.0/120,0,false,false)
		actor.queue_redraw()

func run():
	seed(731)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	game = preload("res://match.tscn").instantiate()
	game.maps = [game.Stage.BEACH]
	game.seats = 4
	game.get_node("Music").free() # Visual checks run without playback.
	root.add_child(game)
	game.set_physics_process(false)
	arena = game.arena
	arena.fx.rng.seed = 731
	if "--per-tick" in OS.get_cmdline_user_args():
		for p in arena.players: p.batch_pose_draw = false
	weather = arena.background.weather
	weather.running = false
	await physics_frame
	await capture("countdown")
	game.phase = game.Phase.PLAY
	game.overlay.hide()
	var spread := [Vector2(191,500),Vector2(440,311),Vector2(698,417),Vector2(1100,627)]
	stage(spread,[2,3,4,8])
	await process_frame
	if "--focus" in OS.get_cmdline_user_args():
		await focus_review()
		game.queue_free()
		await process_frame
		quit()
		return
	if "--bag" in OS.get_cmdline_user_args():
		await bag_replay()
		game.queue_free()
		await process_frame
		quit()
		return
	# Use --stress to rerun only the crowded and hazard cases.
	var quick := "--stress" in OS.get_cmdline_user_args() or "--ownership" in OS.get_cmdline_user_args()
	for i in (0 if quick else 384):
		weather.seconds = i/8.0
		await capture("loop-%03d"%i)
	if not quick: print("PASS 48 s at 8 samples/s")
	var cluster := [Vector2(172,500),Vector2(214,500),Vector2(1072,627),Vector2(1115,627)]
	stage(cluster,[9,9,9,9])
	weather.seconds = 26.4
	await capture("mirrors")
	weather.contest.enabled = false
	await capture("mirrors-clean")
	weather.contest.enabled = true
	weather.seconds = 11.2
	await capture("bench")
	for i in 4:
		var p = arena.players[i]
		var w = arena.spawn_weapon(i,p.position-Vector2(0,24))
		assert(w.take(p))
		w.sync_grip()
	var prefs = root.get_node("Settings")
	var saved_symbols = prefs.beach_symbols
	prefs.beach_symbols = false
	await capture("gear")
	prefs.beach_symbols = true
	await capture("symbols")
	assert(arena.beach.crowded.size()==4)
	for p in arena.players:
		p.facing *= -1
		p.item.aim.x = p.facing
		p.item.sync_grip()
		p.queue_redraw()
	await capture("symbols-mirror")
	if "--ownership" in OS.get_cmdline_user_args():
		await exercise_holds()
		prefs.beach_symbols = saved_symbols
		game.queue_free()
		await process_frame
		quit()
		return
	for p in arena.players:
		p.facing *= -1
		p.item.aim.x = p.facing
		p.item.sync_grip()
		p.queue_redraw()
	prefs.beach_symbols = false
	weather.seconds = 42.08
	arena.fx.set_process(false) # Lock the camera for matched comparisons.
	await capture("flash")
	assert(arena.beach.crowded.is_empty())
	var settings = root.get_node("Settings")
	var original = settings.flashes
	settings.flashes = 0.0
	await capture("quiet")
	settings.flashes = original
	stage([Vector2(670,627),Vector2(783,627),Vector2(850,627),Vector2(936,627)],[11,8,2,9])
	arena.network_inputs.resize(4)
	arena.network_inputs.fill(arena.NEUTRAL)
	weather.seconds = 16.0
	arena.hazards = false
	for w in arena.weapons: w.sync_grip()
	await capture("disabled")
	arena.hazards = true
	await capture("enabled")
	arena.beach.angle = 0.41
	arena.beach.returning = false
	arena.beach.speed = 2.5
	await capture("outbound")
	arena.beach.returning = true
	arena.beach.speed = -2.5
	await capture("inbound")
	arena.beach.angle = 0
	arena.fx.set_process(true)
	arena.beach.strike(arena.beach.HOOK+Vector2.DOWN*arena.beach.LENGTH,1)
	for tick in 160:
		await physics_frame
		weather.seconds = 16+tick/120.0
		arena.network_inputs[0] = [1.0 if tick>48 else 0.0,4 if tick==74 else 0,Vector2.ZERO]
		arena.network_inputs[2] = [-1.0,1 if tick==55 else 0,Vector2.ZERO]
		arena.network_inputs[3] = [-1.0,4 if tick==98 else 0,Vector2.ZERO]
		arena._physics_process(1.0/120)
		if tick%8==0: await capture("swing-%03d"%tick)
	arena.fx.set_process(false)
	weather.cameo = false
	await capture("clash-clean")
	weather.cameo = true
	await capture("clash")
	prefs.beach_symbols = true
	await capture("clash-symbols")
	for p in arena.beach.crowded:
		if p.position.y>600: assert(arena.beach.badge_position(p).y>p.position.y)
	prefs.beach_symbols = saved_symbols
	arena.fx.set_process(true)
	game.winner = 0
	game.scores[0] = 1
	game.results()
	game.remaining -= game.rate
	game.overlay.queue_redraw()
	await capture("result")
	print("PASS match captures")
	game.queue_free()
	await process_frame
	await process_frame
	quit()

# 30 fps close-up of both unmodified swings in the arena with flashes off.
func bag_replay():
	var prefs = root.get_node("Settings")
	var saved = prefs.flashes
	prefs.flashes = 0.0
	arena.fx.camera.enabled = false
	stage([Vector2(571,627),Vector2(905,627),Vector2(427,311),Vector2(941,387)],[11,8,2,9])
	var bag = arena.beach
	var out := FileAccess.open(OUT+"swing.rgb",FileAccess.WRITE)
	for i in 150:
		weather.seconds = 6+i/30.0
		arena.hazards = i>=21
		if i==36 or i==93:
			bag.strike(bag.HOOK+Vector2.DOWN.rotated(-bag.angle)*bag.LENGTH,1 if i==36 else -1)
		for step in 4:
			arena.terrain.advance(1.0/120)
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image().get_region(Rect2i(516,362,440,296))
		frame.convert(Image.FORMAT_RGB8)
		out.store_buffer(frame.get_data())
	out.close()
	prefs.flashes = saved
	print("PASS 150 bag frames with flashes off")

func exercise_holds():
	# Guard against changing physical grip points by toggling visual helpers.
	var prefs = root.get_node("Settings")
	var grips := []
	for p in arena.players: grips.append(p.grip_position())
	prefs.beach_symbols = false
	await process_frame
	await process_frame
	assert(arena.beach.crowded.is_empty())
	for i in 4: assert(grips[i]==arena.players[i].grip_position())
	prefs.beach_symbols = true
	arena.network_inputs.resize(4)
	arena.network_inputs.fill(arena.NEUTRAL)
	for p in arena.players: p.protection = 1.0
	for tick in 72:
		await physics_frame
		for i in 4:
			arena.network_inputs[i] = [0.0,32 if tick==0 else 0,Vector2.ZERO]
		arena._physics_process(1.0/120)
		if tick in [2,17,29,33,38,43,51,60]:
			await capture("hold-%02d"%tick)
	assert(arena.players[0].item==null and arena.players[1].item==null)
	assert(arena.players[2].item.spinning())
	stage([Vector2(185,500),Vector2(416,311),Vector2(664,417),Vector2(967,387)],[9,9,9,9])
	await process_frame
	await process_frame
	assert(arena.beach.crowded.is_empty())
	print("PASS grip stability, release, active holds and separation")

func focus_review():
	arena.fx.set_process(false)
	arena.fx.camera.enabled = false
	for p in arena.players: p.set_physics_process(false)
	var positions := [Vector2(172,500),Vector2(214,500),Vector2(1072,627),Vector2(1115,627)]
	stage(positions,[9,9,9,9])
	for pair in [["rivals",21.5],["peak",26.4],["exit",29.625],["board",11.2],["photo",43.3]]:
		weather.seconds = pair[1]
		weather.focus_enabled = false
		await capture(pair[0]+"-raw")
		weather.focus_enabled = true
		await capture(pair[0]+"-focus")
		assert(weather.janitor.material==weather.haze)
		assert(weather.caretaker.material==null and weather.bench.material==null)
	weather.seconds = 26.4
	arena.players[1].visible = false
	for x in [288,245,206,171,127,83]:
		arena.players[0].position.x = x
		await capture("cross-%d"%x)
	assert(weather.janitor.material==weather.haze)
	arena.players[0].visible = false
	await capture("empty-focus")
	weather.focus_enabled = false
	await capture("empty-raw")
	print("PASS focus captures")
