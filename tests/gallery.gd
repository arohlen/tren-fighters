extends SceneTree
# Run with Godot --path . --audio-driver Dummy --fixed-fps 20 --script tests/gallery.gd
const OUT := "res://.godot/roster/"
var failed := false

func _initialize():
	run.call_deferred()

func save(img: Image,name: String):
	if img.save_png(OUT+name+".png")!=OK:
		push_error(name)
		failed = true

func run():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var lineup := Image.create_empty(1800,810,false,Image.FORMAT_RGBA8)
	var sheets := []
	for i in 6:
		sheets.append(Image.create_empty(9*174,15*126,false,Image.FORMAT_RGBA8))
	var animate := "--animate" in OS.get_cmdline_user_args()
	for look in preload("res://arena.gd").LOOKS.size():
		var a = load("res://arena.tscn").instantiate()
		root.add_child(a)
		a.set_physics_process(false)
		a.fx.hide()
		a.fx.camera.enabled = false
		var p = a.players[0]
		p.look = look
		p.position = Vector2(510,630)
		p.facing = 1
		await physics_frame
		p.velocity.y = 120
		p.step(0.008,0,false,false)
		p.set_physics_process(false)
		root.canvas_transform = Transform2D(0.0,Vector2.ONE*2.35,0.0,Vector2(171,247)-p.position*2.35)
		var win_frame := 135 if look in [p.Gear.SARM,p.Gear.EGO] else 110
		for frame in (win_frame+38 if animate else 1):
			p.queue_redraw()
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image().get_region(Rect2i(0,0,360,270))
			if frame==0:
				lineup.blit_rect(img,Rect2i(0,0,360,270),Vector2i(look%5*360,floori(look/5.0)*270))
			if animate:
				save(img,"%02d-%03d"%[look,frame])
				if frame==0: p.idle_seconds = 2.85
				if frame==win_frame: p.victory = 1.8
				p._physics_process(0.05)
				if look==p.Gear.SARM:
					p.bud_launch = "--launch" in OS.get_cmdline_user_args()
				if look==p.Gear.EGO:
					p.belt_record = "--record" in OS.get_cmdline_user_args()
				p.age += 0.05
		p.idle_seconds = 0
		p.victory = 0
		root.canvas_transform = Transform2D(0.0,Vector2.ONE*1.22,0.0,Vector2(87,116)-p.position*1.22)
		for side in [1,-1]:
			for k in 9:
				p.facing = side
				p.stride = 0
				p.phase = 0
				p.velocity = Vector2.ZERO
				p.rage = 0
				p.boost = 0
				p.stun = 0
				p.scream = 0
				p.shield = false
				p.recoil_x = 0
				p.overswing = 0
				a.summon(p,k)
				for pose in 3:
					if pose==1:
						p.stride = 0.93
						p.phase = 1.5
						p.velocity.x = side*330
					if pose==2:
						p.stride = 0
						p.velocity.x = 0
						p.item.fire()
						for j in 35:
							if p.item: p.item.advance_action(0.008)
					if p.item: p.item.sync_grip()
					p.queue_redraw()
					await RenderingServer.frame_post_draw
					sheets[pose+(3 if side<0 else 0)].blit_rect(root.get_texture().get_image(),Rect2i(0,0,174,126),Vector2i(k*174,look*126))
				for shot in a.shots: shot.hide()
		a.queue_free()
		await process_frame
		print("Captured ",look)
	save(lineup,"lineup")
	for i in 6:
		save(sheets[i],["stand","run","attack"][i%3]+("-left" if i>=3 else "-right"))
		sheets[i].resize(936,1130)
		save(sheets[i],"review%d"%i)
	quit(int(failed))
