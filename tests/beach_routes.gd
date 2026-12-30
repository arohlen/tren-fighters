extends SceneTree

const DT := 1.0/120
var failed := false

func _initialize():
	run.call_deferred()

func check(ok, label):
	print("PASS " if ok else "FAIL ",label)
	failed = failed or not ok

func arena_for(count):
	var a = load("res://arena.tscn").instantiate()
	a.layout = a.BEACH
	a.practice = false
	a.seats = count
	root.add_child(a)
	a.set_physics_process(false)
	a.network_inputs.resize(count)
	a.network_inputs.fill(a.NEUTRAL)
	return a

func opening(count):
	var a = arena_for(count)
	await physics_frame
	a._physics_process(DT)
	var targets := []
	var ticks := []
	for p in a.players:
		var best = a.blocks.filter(func(b): return b.position.y<p.position.y-85 and b.position.y>p.position.y-230)
		best.sort_custom(func(b,c): return absf(b.position.x-p.position.x)<absf(c.position.x-p.position.x))
		targets.append(best[0])
		ticks.append(-1)
	for t in 245:
		await physics_frame
		for i in count:
			var dx: float = targets[i].position.x-a.players[i].position.x
			if ticks[i]>=0:
				var direction = signf(640-targets[i].position.x) * (-1 if targets[i].position.y<400 else 1)
				var chase = dx+direction*90
				var buttons := 16 if t%2==0 and not a.players[i].item else 0
				if t==75 and targets[i].position.y<400:
					buttons = 129
				a.network_inputs[i] = [signf(chase) if absf(chase)>16 else 0.0,buttons,Vector2.ZERO]
				continue
			a.network_inputs[i] = [signf(dx) if absf(dx)>16 else 0.0,int(ticks[i]<0 and absf(dx)<26),Vector2.ZERO]
		a._physics_process(DT)
		for i in count:
			if ticks[i]<0 and targets[i].cooldown>0:
				ticks[i] = t

	check(ticks.min()>=0 and ticks.max()-ticks.min()<=3 and a.weapons.size()==count,"%d-player opening, first block ticks %s" % [count,ticks])
	check(a.players.all(func(p): return p.item!=null),"%d players collected equipment" % count)

	a.queue_free()
	await process_frame

# Start at the takeoff point, then steer with the same inputs as a player.
func route(start: Vector2, dest: Vector2, jumps: Array, label: String):
	var a = arena_for(2)
	var p = a.players[0]
	p.position = start
	a.players[1].position = Vector2(302,500)
	await physics_frame
	a._physics_process(DT)
	for t in (440 if jumps.is_empty() else 155):
		await physics_frame
		var dx: float = dest.x-p.position.x
		a.network_inputs[0] = [signf(dx) if absf(dx)>16 else 0.0,int(t in jumps),Vector2.ZERO]
		a._physics_process(DT)
	check(p.is_on_floor() and absf(p.position.y-dest.y)<1 and absf(p.position.x-dest.x)<20,label+" landed at "+str(p.position))
	a.queue_free()
	await process_frame

# Challenge a stationary defender from either side of the high platform.
func challenge(start: Vector2, axis: int, jumps: Array):
	var a = arena_for(2)
	var attacker = a.players[0]
	var defender = a.players[1]
	attacker.position = start
	defender.position = Vector2(430,311)
	await physics_frame
	a._physics_process(DT)
	var hit := false
	for t in 185:
		await physics_frame
		var distance: float = absf(attacker.position.x-defender.position.x)
		var punch: bool = distance<45 and absf(attacker.position.y-311)<8
		a.network_inputs[0] = [axis if distance>47 and (axis<0 or t>45) else 0,4 if punch else int(t in jumps),Vector2.ZERO]
		a._physics_process(DT)
		if defender.stun>0:
			hit = true
			break
	check(hit,"high ledge punch from "+str(start))
	a.queue_free()
	await process_frame

func run():
	for count in [2,4]:
		await opening(count)
	await route(Vector2(580,417),Vector2(429,311),[0],"rig to high ledge")
	await route(Vector2(435,311),Vector2(610,417),[],"run off high ledge to rig")
	await route(Vector2(730,417),Vector2(926,387),[0],"rig to squat rack")
	await route(Vector2(936,387),Vector2(745,417),[0],"squat rack to rig")
	await route(Vector2(935,627),Vector2(935,387),[0,44],"floor to squat rack")
	await route(Vector2(620,627),Vector2(620,417),[0,44],"floor to rig")
	await route(Vector2(251,627),Vector2(251,500),[0],"floor to bleachers")
	await route(Vector2(70,627),Vector2(1200,627),[],"full sprint right")
	await route(Vector2(1200,627),Vector2(70,627),[],"full sprint left")
	await challenge(Vector2(305,500),1,[0,44])
	await challenge(Vector2(580,417),-1,[0])
	quit(int(failed))
