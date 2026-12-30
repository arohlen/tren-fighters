extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var a = preload("res://arena.tscn").instantiate()
	a.layout = a.BEACH
	a.seats = 4
	root.add_child(a)
	a.set_physics_process(false)
	a.fx.camera.enabled = false
	a.fx.set_process(false)
	for p in a.players: p.hide()
	var w = a.background.weather
	w.set_process(false)
	w.load_animation_cache()
	if not w.cache:
		push_error("Build the animation cache with tests/beach_bake.gd first")
		quit(1)
		return
	var worst := 0
	for i in [0,155,470,720,971,1360,1584,2030,2580,2879,2880,3089,3090]:
		var reference: Image
		w.seconds = i/60.0
		for mode in ["live","cache"]:
			w.running = mode=="cache"
			w._process(0)
			assert(w.cache and w.cache.visible==w.running)
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			assert(img.save_png("res://.godot/%s-%d.png"%[mode,i])==OK)
			if mode=="live":
				reference = img
			else:
				var src := reference.get_data()
				var dst := img.get_data()
				for j in src.size():
					worst = maxi(worst,absi(src[j]-dst[j]))
	print("Maximum channel error ",worst)
	if worst>3:
		push_error("Check live and cached frames under .godot")
		quit(1)
		return
	print("PASS cache and live captures")
	quit()
