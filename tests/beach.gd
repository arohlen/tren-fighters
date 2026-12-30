extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://match.tscn").instantiate()
	game.get_node("Music").free()
	game.maps = [game.Stage.BEACH]
	game.seats = 4
	root.add_child(game)
	game.set_physics_process(false)
	game.overlay.hide()
	var a = game.arena
	for anchor in [Vector2(22,20),Vector2(730,644),Vector2(1258,686)]:
		var marks: Array[Vector2] = [anchor,anchor,anchor,anchor]
		a.beach.space_badges(marks)
		for i in marks.size():
			assert(marks[i].y==anchor.y and marks[i].x>=22 and marks[i].x<=1258)
			if i: assert(marks[i].x-marks[i-1].x>=20)
	print("PASS four overlapping badges at both bounds and below bag")
	var dt := 1.0/120
	await physics_frame
	for i in 4:
		var actor = a.players[i]
		actor.look = [2,3,4,8][i]
		actor.position = [Vector2(171,500),Vector2(561,627),Vector2(700,417),Vector2(944,387)][i]
		actor.step(dt,0,false,false)
		actor.queue_redraw()
	if "--capture" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://docs/maps/muscle-beach/concepts/Playable.png")==OK)
	var p = a.players[0]
	p.position = Vector2(305,500)
	for i in 135:
		await physics_frame
		p.step(dt,1 if p.position.x<400 else 0,false,i==1 or i==45)
	assert(absf(p.position.y-311)<1,"double jump from bleachers to high ledge")
	print("PASS upper route")
	for i in 95:
		await physics_frame
		p.step(dt,0,true,i==0)
	assert(absf(p.position.y-627)<1,"drop through high ledge")
	print("PASS drop through")
	p.position = Vector2(704,627)
	p.facing = 1
	for enabled in [false,true]:
		a.hazards = enabled
		p.attack = p.Strike.PUNCH
		p.wind = 0.1
		a.resolve()
		assert((a.beach.speed>0)==enabled)
		for tick in 14:
			a.terrain.advance(dt)
		assert(p.recoil_x==0)
	var guest = load("res://match.tscn").instantiate()
	guest.get_node("Music").free()
	guest.maps = game.maps
	guest.seats = 4
	root.add_child(guest)
	guest.set_physics_process(false)
	var replica = guest.lan.replica
	replica.apply(guest,replica.capture(game),[{"peer":1},{"peer":2},{"peer":3},{"peer":4}],5)
	assert(guest.arena.beach.angle==a.beach.angle and a.beach.angle>0)
	print("PASS guest bag angle")
	for tick in 60:
		a.terrain.advance(dt)
	assert(p.recoil_x<0 and not p.dead,"return swing nudges fighter")
	print("PASS hazard toggle and return swing")
	var bag = a.beach
	var seats := [{"peer":1},{"peer":2},{"peer":3},{"peer":4}]
	var remote = guest.arena.beach
	# Snapshots must carry the host decision even at the exact speed threshold.
	for direction in [-1,1]:
		for sample in [[false,0.0,bag.Cue.READY],[false,4.8,bag.Cue.SWING],
				[true,1.899,bag.Cue.READY],[true,1.9,bag.Cue.DANGER],[true,3.8,bag.Cue.DANGER]]:
			bag.returning = sample[0]
			bag.speed = direction*sample[1]
			assert(bag.cue()==direction*sample[2])
			var state = bytes_to_var(var_to_bytes(replica.capture(game)))
			replica.apply(guest,state,seats,5)
			assert(remote.cue()==bag.cue() and remote.speed==0)
	a.hazards = false
	replica.apply(guest,replica.capture(game),seats,5)
	assert(remote.cue()==bag.Cue.LOCKED)
	a.hazards = true
	var legacy: Array = replica.capture(game)
	legacy.pop_back()
	replica.apply(guest,legacy,seats,5)
	assert(remote.cue()==bag.Cue.READY)
	print("PASS mirrored warning states, threshold and legacy guest fallback")
	for direction in [-1,1]:
		bag.angle = 0
		bag.strike(bag.HOOK+Vector2.DOWN*bag.LENGTH,direction)
		var warned := false
		for tick in 240:
			a.terrain.advance(dt)
			var step := tick+1
			if step in [30,43,44,83,100,118,119,138]:
				var expected: int = bag.Cue.READY
				if step in [30,43]: expected = -direction*bag.Cue.TENSION
				if step==44: expected = -direction*bag.Cue.DANGER
				if step in [83,100,118]: expected = direction*bag.Cue.TENSION
				if step==119: expected = direction*bag.Cue.DANGER
				assert(bag.cue()==expected)
				replica.apply(guest,bytes_to_var(var_to_bytes(replica.capture(game))),seats,5)
				assert(remote.cue()==expected and remote.speed==0)
			if step>=138: assert(bag.cue()==bag.Cue.READY)
			var dangerous: bool = bag.returning and absf(bag.speed)>=1.9
			assert((absi(bag.cue())==bag.Cue.DANGER)==dangerous)
			if dangerous:
				warned = true
				assert(signi(bag.cue())==signf(bag.speed))
		assert(warned and bag.cue()==bag.Cue.READY)
	print("PASS mirrored tension, 36-tick rebound lead, guest direction and quiet decay")
	bag.angle = 0
	bag.speed = -3
	bag.returning = true
	bag.touched.clear()
	p.position = Vector2(737,627)
	p.recoil_x = 0
	p.protection = 1
	a.terrain.advance(dt)
	assert(p.recoil_x==0)
	p.protection = 0
	a.terrain.advance(dt)
	assert(p.recoil_x<0)
	p.recoil_x = 0
	a.terrain.advance(dt)
	assert(p.recoil_x==0)
	print("PASS both physical swings, protected player and repeat-contact exclusion")
	guest.queue_free()
	game.queue_free()
	await process_frame
	await process_frame
	quit()
