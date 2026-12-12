extends Node2D

const Gear = preload("res://weapon.gd")
const K = Gear.Kind
enum Mode { ARC, DISC, ROLL, DIVE, SPRAY }
var kind: int
var mode: int
var source
var velocity := Vector2.ZERO
var lifetime := 4.0
var rebounds := 0
var struck := []
var power := 0.0
var trail_length := 0.0
var tint: Color
var art
var bottle
var drops := PackedVector2Array()
var speeds := PackedVector2Array()
var radii := PackedFloat32Array()
var emission := 0.0
var spray_rng := RandomNumberGenerator.new()

func setup():
	tint = Color(Gear.PALETTE[kind])
	if mode!=Mode.SPRAY:
		art = Gear.new(kind)
		art.collision_mask = 0
		art.thrown = true
		add_child(art)
		if mode==Mode.DISC:
			art.scale.y = 0.32

func launch(w):
	source = w.holder
	kind = w.kind
	position = w.position
	var aim: Vector2 = w.aim
	if kind==K.DUMBBELL:
		mode = Mode.ARC
		velocity = aim*560+Vector2.UP*315
	elif kind==K.SHAKER:
		mode = Mode.SPRAY
		power = minf(1,w.timer)
		bottle = w
		position = w.to_global(Gear.SPOUT)
		velocity = aim*1100
		lifetime = w.pour_duration+0.16+power*0.52
	elif not source.is_on_floor():
		mode = Mode.DIVE
		velocity = aim*600+Vector2.DOWN*600
	elif source.low:
		mode = Mode.ROLL
		position.y = source.position.y-16
		velocity = aim*550
	else:
		mode = Mode.DISC
		velocity = aim*940
	velocity = velocity.rotated(w.deviation)
	rotation = velocity.angle()
	setup()
	if mode==Mode.SPRAY:
		emit_drop(Vector2.ZERO,true)

func emit_drop(at: Vector2, core: bool):
	var spread := 0.028 if core else 0.13+power*0.12
	var speed := spray_rng.randf_range(0.91,1.0) if core else spray_rng.randf_range(0.54,0.94)
	var flow := Vector2.RIGHT.rotated(spray_rng.randf_range(-spread,spread))*speed*1100
	drops.append(at)
	speeds.append(flow)
	radii.append(2.2+power*0.8 if core else spray_rng.randf_range(0.65,2.1))

func advance_spray(dt: float):
	var arena := get_parent()
	var space := get_world_2d().direct_space_state
	if is_instance_valid(bottle) and bottle.holder and bottle.phase==Gear.Phase.POUR:
		var nozzle: Vector2 = to_local(bottle.to_global(Gear.SPOUT))
		emission += dt*(220+power*165)
		while emission>=1:
			emit_drop(nozzle,drops.size()%3==0)
			emission -= 1
	var gravity := Vector2.DOWN.rotated(-rotation)*560
	var query := PhysicsRayQueryParameters2D.new()
	query.collision_mask = 1
	for i in range(drops.size()-1,-1,-1):
		var start := drops[i]
		speeds[i] += gravity*dt
		var end := start+speeds[i]*dt
		query.from = to_global(start)
		query.to = to_global(end)
		var hit := space.intersect_ray(query)
		if hit or end.x>175+power*570:
			if hit and radii[i]>2.1:
				arena.fx.burst(hit.position,"shake")
			drops.remove_at(i)
			speeds.remove_at(i)
			radii.remove_at(i)
			continue
		drops[i] = end
		for p in arena.players:
			if p==source or p.dead or p in struck:
				continue
			var size: Vector2 = p.collider.shape.size
			var bounds := Rect2(p.position-Vector2(size.x/2,size.y),size).grow(radii[i])
			if bounds.has_point(query.to):
				struck.append(p)
				arena.fx.burst(query.to,"shake")
				arena.weapon_hit(p)
	queue_redraw()

func advance(dt: float):
	lifetime -= dt
	if lifetime<=0 or position.y>760:
		queue_free()
		return
	if mode==Mode.SPRAY:
		advance_spray(dt)
		return
	var arena := get_parent()
	if mode in [Mode.ARC,Mode.ROLL,Mode.DIVE]:
		velocity.y += 1500*dt
	var next := position+velocity*dt
	var radius := 16.0 if mode==Mode.ROLL else 7.0
	var probe := Vector2.DOWN*radius if mode==Mode.ROLL else velocity.normalized()*radius
	var ray := PhysicsRayQueryParameters2D.create(position,next+probe,1)
	var hit := get_world_2d().direct_space_state.intersect_ray(ray)
	if hit:
		var normal: Vector2 = hit.normal
		next = hit.position+normal*radius
		if mode==Mode.ROLL and normal.y < -0.8:
			velocity.y = 0
		else:
			arena.sfx.play(&"clang")
			arena.ring(next,22,tint)
			arena.fx.burst(next,"dust")
			if mode==Mode.ARC:
				arena.terrain.blast(hit.position,28)
			var limit := 2 if mode==Mode.ROLL else 1
			if mode==Mode.DISC or rebounds>=limit:
				queue_free()
				return
			rebounds += 1
			velocity = velocity.bounce(normal)
			if normal.y < -0.8:
				velocity.y = -360
	position = next
	rotation = velocity.angle() if mode!=Mode.ROLL else rotation+velocity.x*dt/16
	trail_length = minf(trail_length+velocity.length()*dt,38+power*135)
	queue_redraw()
	for p in arena.players:
		if p.dead or p in struck or (p==source and rebounds==0):
			continue
		var size: Vector2 = p.collider.shape.size
		var bounds := Rect2(p.position-Vector2(size.x/2,size.y),size).grow(9+power*10)
		if not bounds.has_point(position):
			continue
		struck.append(p)
		arena.weapon_hit(p)
		if mode==Mode.ARC:
			queue_free()
			return

func _draw():
	if mode==Mode.ROLL:
		return
	if mode!=Mode.SPRAY:
		draw_line(Vector2.LEFT*trail_length,Vector2.ZERO,Color(tint,0.42),6,true)
		return
	for i in drops.size():
		var r := radii[i]
		var point := drops[i]
		var tail := point-speeds[i]*(0.014 if r>2.1 else 0.004)
		var shade := tint.lightened(0.25 if r<1.6 else 0.08)
		draw_line(tail,point,shade,2*r,true)
		draw_circle(point,r,shade,true,-1,true)
		draw_circle(tail,r,shade,true,-1,true)
		var glint := Vector2.UP.rotated(-rotation)*r*0.48
		draw_line(tail+glint,point+glint,Color("ffdbabbb"),r*0.45,true)
		if r<1.6:
			for j in 3:
				var mist := Vector2(sin(i*20+j*3),cos(i*13+j))*minf(13,point.length()*0.1)
				draw_circle(point+mist,0.8,Color("edb684cc"),true,-1,true)
