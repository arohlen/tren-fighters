extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var lab := preload("res://tests/equipment_lab.tscn").instantiate()
	root.add_child(lab)
	await process_frame
	lab.action(-1)
	for second in [0,3.55,4.4,7.7,9.75,12.35]:
		lab.action(second)
		await process_frame
		await process_frame
		assert(lab.actor.t==second and lab.ghosts[0].visible)
		assert("Contacts OK" in lab.readout.text)
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://.godot/equipment-%s.png"%second)
	print("PASS Equipment Lab bookmarks, diagnostics and onion skins")
	lab.switch_actor()
	var previous := []
	for frame in 1200:
		var p: Dictionary = lab.riders[2].sample(frame/120.0)
		assert(lab.paddle_status(p) in ["Contacts OK","Hands free","Transfer"])
		for i in 2:
			if not previous.is_empty():
				assert(previous[i][2].distance_to(p.arms[i][2])<2.1,str(frame))
		previous = p.arms
	for i in 6:
		lab.jump(i)
		await process_frame
		await process_frame
		assert(lab.riders[2].age==lab.ROW[i][1] and lab.riders[0].visible)
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://.godot/row-%s.png"%i)
	lab.switch_actor()
	await process_frame
	assert(lab.actor.visible and not lab.riders[2].visible)
	print("PASS rower switch, six poses, 1200 paddle and hand samples")
	quit()
