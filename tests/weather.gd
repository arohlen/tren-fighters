extends SceneTree

func _initialize():
	run.call_deferred()

func key(scene,code):
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = code
	scene._input(e)

func run():
	var scene = load("res://tests/map_preview.tscn").instantiate()
	root.add_child(scene)
	await physics_frame
	for i in scene.arena.MAPS.size():
		key(scene,KEY_F1)
		await physics_frame
	key(scene,KEY_F2)
	key(scene,KEY_F3)
	key(scene,KEY_F4)
	await physics_frame
	key(scene,KEY_F4)
	key(scene,KEY_F3)
	for code in [KEY_1,KEY_2,KEY_3,KEY_5]:
		key(scene,code)
	await physics_frame
	assert(not scene.weather.ocean and not scene.weather.sky and not scene.weather.cameo)
	assert(scene.arena.beach.speed>0)
	key(scene,KEY_F5)
	assert(scene.arena.beach.cue()==scene.arena.beach.Cue.LOCKED)
	key(scene,KEY_5)
	assert(scene.arena.beach.speed==0)
	key(scene,KEY_F5)
	assert(scene.arena.beach.cue()==scene.arena.beach.Cue.READY)
	var left := InputEventKey.new()
	left.pressed = true
	left.keycode = KEY_5
	left.shift_pressed = true
	scene._input(left)
	assert(scene.arena.beach.speed<0)
	key(scene,KEY_4)
	key(scene,KEY_6)
	key(scene,KEY_8)
	assert(scene.weather.seconds==13 and not scene.weather.running)
	key(scene,KEY_7)
	assert(scene.weather.seconds==12)
	print("PASS map cycling, play/reset, layer toggles, bag and cameo, seek")
	key(scene,KEY_9)
	assert(not scene.weather.promenade.visible)
	for pair in [[KEY_0,31],[KEY_P,38],[KEY_R,0]]:
		key(scene,pair[0])
		assert(scene.weather.promenade.visible and scene.weather.seconds==pair[1])
	scene.weather.running = false
	print("PASS boardwalk, chase, photo and restart")
	key(scene,KEY_X)
	assert(not scene.weather.contest.enabled)
	key(scene,KEY_F)
	assert(scene.weather.contest.enabled and scene.weather.seconds==16.0)
	key(scene,KEY_J)
	assert(is_equal_approx(scene.weather.seconds,23.65))
	print("PASS flex-off and janitor replay")
	key(scene,KEY_H)
	assert(scene.weather.seconds==39 and scene.weather.running)
	for pair in [[39,0],[41,1],[44,0]]:
		scene.weather.caretaker.seek(pair[0])
		assert(scene.weather.caretaker.towel()==pair[1])
	print("PASS trophy reveal and cover")
	key(scene,KEY_T)
	assert(scene.weather.seconds==0 and scene.weather.running)
	var worker = scene.weather.caretaker
	var passes := 0
	var last_side := false
	for tick in 361:
		worker.seek(tick/60.0)
		assert(worker.rig.joints["L wrist"].distance_to(Geometry2D.get_closest_point_to_segment(worker.rig.joints["L wrist"],worker.rig.mop[0],worker.rig.mop[1]))<0.01)
		if worker.elevation()>0:
			assert((worker.origin+worker.rig.joints["R wrist"]).distance_to(worker.Cart.handle(worker.elevation()))<0.01)
		var tip: Vector2 = worker.origin+worker.rig.mop[0]
		if tip.x>=worker.Cart.BASE.x:
			assert(worker.elevation()>15 and tip.y==615)
			if not last_side: passes += 1
		last_side = tip.x>=worker.Cart.BASE.x
	assert(passes>=2)
	assert(worker.elevation()==0)
	worker.seek(3.0)
	assert(worker.elevation()==23 and worker.origin.x+worker.rig.mop[0].x>1230)
	print("PASS trolley grip, lift and set-down")
	key(scene,KEY_V)
	assert(not scene.weather.bench.visible)
	key(scene,KEY_B)
	assert(scene.weather.bench.visible and scene.weather.running and scene.weather.seconds==scene.weather.bench.START)
	key(scene,KEY_6)
	var bench = scene.weather.bench
	var previous := []
	for frame in 5760:
		bench.seek(frame/120.0)
		var lab := preload("res://tests/equipment_lab.gd")
		assert(lab.check(bench)=="Contacts OK",str(frame))
		var sample: Dictionary = bench.pose()
		var chains: Array = sample.press+sample.assist
		if not previous.is_empty():
			for i in 4:
				assert(chains[i][1].distance_to(previous[i][1])<7.0,str([frame,i]))
		previous = chains
	print("PASS Equipment Lab grip and elbow checks at 120 Hz")
	for tick in 281:
		bench.seek(tick/20.0)
		assert(bench.bar_position().y<=bench.CATCH.y)
	bench.seek(7.6)
	assert(bench.recording() and bench.bar_position().is_equal_approx(bench.CATCH))
	bench.seek(10.5)
	assert(not bench.recording() and bench.bar_position()==bench.REST)
	print("PASS bench replay, safety stops and rerack")
	if "--history" in OS.get_cmdline_user_args() or "--lift" in OS.get_cmdline_user_args():
		var lifting := "--lift" in OS.get_cmdline_user_args()
		key(scene,KEY_F2)
		key(scene,KEY_F8)
		var out := FileAccess.open("res://.godot/lift.rgb" if lifting else "res://.godot/history.rgb",FileAccess.WRITE)
		root.canvas_transform = Transform2D(0.0,Vector2.ONE*5,0.0,Vector2(-1128,-506)*5)
		for i in 144:
			scene.weather.seconds = (0 if lifting else scene.weather.caretaker.HISTORY)+i/20.0
			await process_frame
			await RenderingServer.frame_post_draw
			var image = root.get_texture().get_image().get_region(Rect2i(0,0,760,600))
			image.convert(Image.FORMAT_RGB8)
			out.store_buffer(image.get_data())
		out.close()
		if lifting:
			key(scene,KEY_F2)
			root.canvas_transform = Transform2D.IDENTITY
			scene.weather.seconds = 2.85
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://.godot/lift-game.png")
		print("PASS trolley capture")
		quit()
		return
	if "--flex" in OS.get_cmdline_user_args():
		key(scene,KEY_F2)
		key(scene,KEY_F8)
		var out := FileAccess.open("res://.godot/flex.rgb",FileAccess.WRITE)
		root.canvas_transform = Transform2D(0.0,Vector2.ONE*3,0.0,Vector2(0,-382)*3)
		for i in 300:
			scene.weather.seconds = scene.weather.contest.START+i/20.0
			await process_frame
			await RenderingServer.frame_post_draw
			var image = root.get_texture().get_image().get_region(Rect2i(0,0,1032,351))
			image.convert(Image.FORMAT_RGB8)
			out.store_buffer(image.get_data())
		out.close()
		key(scene,KEY_F2)
		root.canvas_transform = Transform2D.IDENTITY
		scene.weather.seconds = scene.weather.contest.START+10.2
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/flex-game.png")
		print("PASS flex capture")
	if "--bench" in OS.get_cmdline_user_args():
		key(scene,KEY_F2)
		key(scene,KEY_F8)
		var out := FileAccess.open("res://.godot/bench.rgb",FileAccess.WRITE)
		for i in 280:
			root.canvas_transform = Transform2D(0.0,Vector2.ONE*4,0.0,Vector2(-986,-493)*4)
			scene.weather.seconds = bench.START+i/20.0
			await process_frame
			await RenderingServer.frame_post_draw
			var image = root.get_texture().get_image().get_region(Rect2i(0,0,864,464))
			image.convert(Image.FORMAT_RGB8)
			out.store_buffer(image.get_data())
		out.close()
		key(scene,KEY_F2)
		root.canvas_transform = Transform2D.IDENTITY
		scene.weather.seconds = bench.START+7.7
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/bench-game.png")
		print("PASS bench capture")
	if "--cycle" in OS.get_cmdline_user_args():
		# Sample the complete scenery loop and both sides of the cameo cut.
		var w = scene.weather
		for i in range(601):
			var t := i/12.0
			w.seconds = t
			await process_frame
			await process_frame
			assert(w.rower.visible == (t>=12 and t<22))
			assert(w.contest.visible == (t>=16 and t<31))
			assert(not (w.janitor.visible and w.caretaker.visible))
			assert(w.cart.raised==w.caretaker.elevation() and w.cart.lift==w.caretaker.towel())
			if t>=28.17 and t<28.34:
				assert(w.janitor.rig.pinch>0.95)
			if t>=40.5 and t<42.8: assert(w.cart.lift==1 and w.caretaker.visible)
			if t>=26 and t<26.9:
				assert(w.janitor.visible and w.janitor.reveal()==1)
		key(scene,KEY_4)
		key(scene,KEY_6)
		key(scene,KEY_3)
		await process_frame
		await process_frame
		assert(not w.rower.visible)
		key(scene,KEY_3)
		print("PASS scenery loop, cameo window and hidden replay")
	var board = scene.weather.promenade
	for frame in 840:
		var sec := frame/120.0
		var pair: Dictionary = board.chase(sec)
		var cord: PackedVector2Array = pair.leash
		assert(cord[0]==pair.fist and cord[-1].is_equal_approx(pair.collar))
		var length := 0.0
		for i in 12:
			length += cord[i].distance_to(cord[i+1])
			assert(cord[i].y<=0,str([sec,cord[i]]))
		assert(absf(length-board.LEAD)<0.12,str([sec,length]))
		if sec>=5.04: assert(pair.fist.distance_to(pair.collar)>board.LEAD-0.01)
		if sec>=3.25 and sec<=4.55: assert(pair.alert==1 and pair.plant==1)
	print("PASS 840 chase samples, leash length, clearance and tension")
	var bursts := [0,0]
	for frame in 1200:
		var photo_pose: Dictionary = board.photo_pose(frame*1.3/120)
		for i in 2:
			var tourist: Dictionary = photo_pose.tourists[i]
			if tourist.flash<=0: continue
			bursts[i] += 1
			var camera_origin: Vector2 = tourist.place+tourist.lens*0.89
			var ray := Vector2.from_angle(tourist.angle)
			var direction: Vector2 = photo_pose.target-camera_origin
			assert(ray.dot(direction.normalized())>0.9999)
			assert(photo_pose.flex==1 and tourist.lift==1 and tourist.plant==1)
			if i==1:
				var front: Vector2 = photo_pose.tourists[0].place
				var crossing := camera_origin.y+(front.x-camera_origin.x)*ray.y/ray.x
				assert(crossing<front.y-56)
				assert(photo_pose.point==1)
	assert(bursts[0]>0 and bursts[1]>0)
	print("PASS photo sightlines, pose holds and both shutter windows")
	var photo := "--photo" in OS.get_cmdline_user_args()
	if photo or "--dog" in OS.get_cmdline_user_args():
		key(scene,KEY_F2)
		key(scene,KEY_F8)
		var out := FileAccess.open("res://.godot/photo.rgb" if photo else "res://.godot/dog.rgb",FileAccess.WRITE)
		root.canvas_transform = Transform2D(0.0,Vector2.ONE*3,0.0,Vector2(0,-382)*3)
		for i in (240 if photo else 168):
			scene.weather.seconds = (38 if photo else 31)+i/24.0
			await process_frame
			await RenderingServer.frame_post_draw
			var image = root.get_texture().get_image().get_region(Rect2i(0,0,1032,351))
			image.convert(Image.FORMAT_RGB8)
			out.store_buffer(image.get_data())
		out.close()
		key(scene,KEY_F2)
		root.canvas_transform = Transform2D.IDENTITY
		scene.weather.seconds = 43.31 if photo else 36.44
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/photo-game.png" if photo else "res://.godot/dog-game.png")
		print("PASS photo capture" if photo else "PASS dog capture")
	var detail := "--rider" in OS.get_cmdline_user_args()
	if "--study" in OS.get_cmdline_user_args() or "--walk" in OS.get_cmdline_user_args() or detail:
		key(scene,KEY_F2)
		key(scene,KEY_F8)
		var review := "--study" in OS.get_cmdline_user_args()
		var samples := [3.3,7.6,15.7,26.5,27.75,28.46,29.03,40.28,41.85,14.4,15.7,17.92,19.65]
		var frames := samples.size() if review else (200 if detail else 768)
		var path := "res://.godot/rider.rgb" if detail else "res://.godot/walk.rgb"
		var file := FileAccess.open(path,FileAccess.WRITE) if not review else null
		for i in frames:
			var sea := detail or (review and i>=9)
			var zoom := 5 if sea else 2
			var origin := Vector2(548,451) if sea else Vector2(0,382)
			root.canvas_transform = Transform2D(0.0,Vector2.ONE*zoom,0.0,-origin*zoom)
			scene.weather.seconds = samples[i] if review else (12.0+i/20.0 if detail else i/16.0)
			await process_frame
			await RenderingServer.frame_post_draw
			var size := Vector2i(1080,330) if sea else Vector2i(688,234)
			var img = root.get_texture().get_image().get_region(Rect2i(Vector2i.ZERO,size))
			if review:
				img.save_png("res://.godot/study-%02d.png"%i)
			else:
				img.convert(Image.FORMAT_RGB8)
				file.store_buffer(img.get_data())
		if file:
			file.close()
		if detail:
			key(scene,KEY_F2)
			root.canvas_transform = Transform2D.IDENTITY
			scene.weather.seconds = 15.65
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://.godot/rider-game.png")
		print("PASS boardwalk render")
	elif "--frames" in OS.get_cmdline_user_args():
		key(scene,KEY_F4)
		key(scene,KEY_F4)
		scene.weather.running = false
		scene.weather.seconds = 16.0
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/map-tools.png")
		key(scene,KEY_F2)
		key(scene,KEY_F8)
		var file := FileAccess.open("res://.godot/coast.rgb",FileAccess.WRITE)
		for frame in 150:
			scene.weather.seconds = 11.5+frame/12.5
			await process_frame
			await RenderingServer.frame_post_draw
			var img = root.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			file.store_buffer(img.get_data())
			if frame==70:
				img.save_png("res://.godot/coast-review.png")
		file.close()
		print("PASS capture")
	quit()
