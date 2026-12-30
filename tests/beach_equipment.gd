extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var arena = load("res://arena.tscn")
	for layout in 6:
		var a = arena.instantiate()
		a.layout = layout
		root.add_child(a)
		a.set_physics_process(false)
		a.fx.set_process(false)
		a.fx.camera.enabled = false
		for p in a.players: p.set_physics_process(false)
		for i in a.blocks.size():
			var b = a.blocks[i]
			print(layout," block ",b.position)
			b.cooldown = [0.0,3.5,0.0,0.7][i%4]
			b.queue_redraw()
		await snap("map%d"%layout)
		if a.beach:
			var case = a.blocks[3]
			for i in 4:
				case.cooldown = 5
				case.reveal(mini(i,2),i==3)
				case.set_process(false)
				case.impact_age = 0.17 if i==3 else 0.08
				await snap("burst%d"%i)
			case.impact_age = 1
			case.cooldown = 0
			case.set_process(false)
			case.latch_age = 0.16
			case.queue_redraw()
			await snap("latched")
			case.set_process(true)
			var sample := PackedByteArray()
			for key in [&"legend",&"grip",&"latch"]:
				sample.append_array(a.sfx.clips[key].data)
				sample.resize(sample.size()+14400)
			var wav := AudioStreamWAV.new()
			wav.format = AudioStreamWAV.FORMAT_16_BITS
			wav.mix_rate = a.sfx.RATE
			wav.data = sample
			assert(wav.save_to_wav("res://.godot/equipment-demo.wav")==OK)
			var bag = a.beach
			for b in a.blocks:
				b.cooldown = 0
				b.queue_redraw()
			a.hazards = true
			bag.strike(bag.HOOK+Vector2.DOWN*bag.LENGTH,1)
			for i in range(1,151):
				bag.advance(1.0/120)
				if i in [35,55,96,119,150]:
					await snap("bag%d"%i)
		a.queue_free()
		await process_frame
	print("PASS map captures")
	quit()

func snap(label):
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var prefix := "" if img.get_width()==1280 else "%dx%d-"%[img.get_width(),img.get_height()]
	assert(img.save_png("res://.godot/p6-"+prefix+label+".png")==OK)
