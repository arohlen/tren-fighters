extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var studio = load("res://tests/character_studio.tscn").instantiate()
	root.add_child(studio)
	await process_frame
	for i in 8:
		studio.compare(i)
		assert(studio.sheet_index==i)
	studio.compare(0)
	for i in studio.CLIPS.size():
		studio.choose_clip(i)
		for frame in 61:
			studio.seek(frame/60.0*studio.duration)
			for p in studio.actor.rig.joints.values(): assert(p.is_finite())
		var end = studio.actor.rig.joints.duplicate()
		studio.seek(0)
		studio.seek(studio.duration)
		assert(studio.actor.rig.joints==end)
	studio.choose_clip(3)
	studio.step_frame(1)
	assert(is_equal_approx(studio.clock,1.0/60))
	assert(studio.actor.rig.targets["L grip"]==studio.actor.rig.joints["L wrist"])
	studio.adjusters[0].value=115
	assert(is_equal_approx(studio.actor.width,1.15))
	studio.reset_edits()
	assert(studio.actor.width==1.0)
	print("PASS reference images, 8 pose tracks, seek, step, grip and reset")
	check_loop(studio)
	if DisplayServer.get_name()=="headless":
		quit()
		return
	if "--janitor" in OS.get_cmdline_user_args():
		await review_janitor(studio)
		quit()
		return
	if "--performance" in OS.get_cmdline_user_args():
		await capture_loop(studio)
		quit()
		return
	for i in 5:
		studio.choose([0,0,0,1,2][i])
		studio.compare(1 if i==1 else 0)
		studio.choose_clip([0,0,3,0,0][i])
		studio.actor.bones = i==2
		studio.actor.grips = i==2
		studio.seek(1)
		await process_frame
		await RenderingServer.frame_post_draw
		var img = root.get_texture().get_image()
		img.save_png("res://.godot/studio/test%d.png"%i)
		assert(studio.capture().get_width()==studio.field.size.x)
		if i<2:
			studio.pan = Vector2(5,-3)
			var initial_zoom = studio.zoom
			studio.toggle_play()
			await studio.export_sheet()
			assert(studio.clock==1 and not studio.busy and studio.playing)
			assert(studio.pan==Vector2(5,-3) and studio.zoom==initial_zoom)
			studio.toggle_play()
			await studio.export_frame()
	print("PASS rendering, comparison, exports and restore")
	quit()

func review_janitor(studio):
	var actor = studio.actor
	var lineup := Image.create_empty(3*480,480,false,Image.FORMAT_RGBA8)
	var small := Image.create_empty(7*112,106,false,Image.FORMAT_RGBA8)
	var clips := [3,5,6]
	for i in 7:
		studio.choose_clip(i)
		studio.fit(1.0)
		await RenderingServer.frame_post_draw
		small.blit_rect(studio.capture(),Rect2i(350,203,112,106),Vector2i(i*112,0))
	for i in 3:
		studio.choose_clip(clips[i])
		studio.fit(5.15)
		await RenderingServer.frame_post_draw
		lineup.blit_rect(studio.capture(),Rect2i(166,16,480,480),Vector2i(i*480,0))
	lineup.save_png("res://.godot/studio/d2-poses.png")
	small.save_png("res://.godot/studio/d2-scale.png")
	var frames := FileAccess.open("res://.godot/studio/d2.rgb",FileAccess.WRITE)
	for i in clips:
		studio.choose_clip(i)
		studio.fit(4.92)
		for f in int(studio.duration*20):
			studio.seek(f/20.0)
			await RenderingServer.frame_post_draw
			var frame: Image = studio.capture().get_region(Rect2i(126,16,560,480))
			frame.convert(Image.FORMAT_RGB8)
			frames.store_buffer(frame.get_data())
	frames.close()
	for factor in [0.85,1.0,1.15]:
		actor.width = factor
		actor.mass = factor
		actor.height = factor
		for i in 7:
			studio.choose_clip(i)
			for j in 25:
				actor.expression = j%5
				studio.seek(studio.duration*j/24)
				if i==3:
					for s in ["L","R"]:
						var joint = actor.rig.joints[s+" wrist"]
						var distance = Geometry2D.get_closest_point_to_segment(joint,actor.rig.mop[0],actor.rig.mop[1]).distance_to(joint)
						assert(distance<0.001)
				await RenderingServer.frame_post_draw
	print("PASS 525 janitor renders, both grip contacts and gameplay scale")

func check_loop(studio):
	studio.choose_clip(studio.Rig.ROUTINE)
	var rig = studio.actor.rig
	var longest := 0.0
	var fastest := 0.0
	for build in [0.85,1.0,1.15]:
		for slider in studio.adjusters: slider.value = roundi(build*100)
		studio.seek(0)
		var first = rig.joints.duplicate()
		var start = rig.mop.duplicate()
		var prev = first
		for i in 721:
			studio.seek(i/60.0)
			for key in rig.joints:
				var delta = prev[key].distance_to(rig.joints[key])
				fastest = maxf(fastest,delta)
			for side in ["L","R"]:
				var hand = rig.joints[side+" wrist"]
				var span = rig.joints[side+" elbow"].distance_to(hand)
				assert(span>6 and span<19)
				longest=maxf(longest,span)
				if rig.targets.has(side+" grip"):
					assert(hand.distance_to(Geometry2D.get_closest_point_to_segment(hand,rig.mop[0],rig.mop[1]))<0.001)
			assert(absf(rig.mop[0].distance_to(rig.mop[1])-70)<0.001)
			prev = rig.joints.duplicate()
		assert(first==rig.joints and start==rig.mop)
	assert(fastest<4)
	print("PASS loop seam, grips and continuity. Max step / forearm ",fastest," / ",longest)
	studio.reset_edits()
	assert(studio.actor.height==1.0 and studio.actor.width==1.0)
	studio.choose_clip(0)

func capture_loop(studio):
	studio.choose_clip(studio.Rig.ROUTINE)
	studio.fit(4.6)
	var out := FileAccess.open("res://.godot/studio/routine.rgb",FileAccess.WRITE)
	for i in 360:
		studio.seek(i/30.0)
		await RenderingServer.frame_post_draw
		var img: Image = studio.capture().get_region(Rect2i(74,16,624,480))
		assert(img.get_used_rect().size==Vector2i(624,480))
		img.convert(Image.FORMAT_RGB8)
		out.store_buffer(img.get_data())
	out.close()
	await studio.export_sheet()
	print("PASS 360 frames and performance sheet")


