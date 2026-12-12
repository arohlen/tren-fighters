extends Node2D

const K = preload("res://weapon.gd").Kind
const ROCKET_ACCELERATION := 3750.0
const ROCKET_TOP_SPEED := 1950.0
var source
var kind: int
var velocity: Vector2
var lifetime := 2.0
var rebounds := 0
var arena
var tint: Color
var trail_length := 0.0
var range_left := INF
var clear_of_thrower := false

func launch(weapon,direction: Vector2):
	arena = get_parent()
	source = weapon.holder
	kind = weapon.kind
	tint = Color(weapon.PALETTE[kind])
	global_position = weapon.projectile_origin()
	velocity = direction*[980,1000,1150,2100,450,470,0,1050][kind]
	rotation = direction.angle()
	match kind:
		K.PISTOL: range_left = 350.0
		K.MACHINE: range_left = 420.0
		K.SHOTGUN: lifetime = 0.26
		K.GRENADE:
			lifetime = weapon.fuse if weapon.fuse > 0 else 1.45
			velocity.y -= 200
	if kind!=K.GRENADE:
		# Don't skip a fighter or wall overlapping the sprite.
		var obstruction := trace(weapon.position,position)
		if not obstruction.is_empty():
			contact(obstruction)

func advance(dt: float):
	if is_queued_for_deletion():
		return
	lifetime -= dt
	if lifetime<=0:
		if kind==K.GRENADE or kind==K.ROCKET:
			arena.explode(position,kind==K.ROCKET)
		queue_free()
		return
	if kind==K.GRENADE:
		velocity.y += 820*dt
	elif kind==K.ROCKET:
		var speed := minf(ROCKET_TOP_SPEED,velocity.length()+ROCKET_ACCELERATION*dt)
		velocity = velocity.normalized()*speed
	var travel := velocity*dt
	var expires := travel.length()>=range_left
	if expires:
		travel = travel.limit_length(range_left)
	range_left -= travel.length()
	var end := position+travel
	var hit := trace(position,end)
	if hit.is_empty():
		trail_length = minf(18,trail_length+position.distance_to(end))
		position = end
		if expires:
			queue_free()
		queue_redraw()
	else:
		contact(hit)
	if kind == K.GRENADE:
		bounce_off_players()

func bounce_off_players():
	# At 120 Hz a grenade moves less than its radius per tick.
	for p in arena.players:
		if p.dead:
			continue
		var size: Vector2 = p.collider.shape.size
		var bounds := Rect2(p.position + p.collider.position - size/2, size).grow(10)
		if not bounds.has_point(position):
			if p == source:
				clear_of_thrower = true
			continue
		if p == source and not clear_of_thrower and not rebounds:
			continue
		var offset := position - bounds.get_center()
		var depth := bounds.size/2 - offset.abs()
		var normal := Vector2.RIGHT if offset.x >= 0 else Vector2.LEFT
		if depth.y < depth.x:
			normal = Vector2.DOWN if offset.y >= 0 else Vector2.UP
		position += normal * minf(depth.x, depth.y)
		if velocity.dot(normal) < 0:
			contact({"position":position, "normal":normal})
		return

func trace(start: Vector2,end: Vector2) -> Dictionary:
	var query := PhysicsRayQueryParameters2D.create(start,end,1 if kind==K.GRENADE else 3)
	query.hit_from_inside = true
	if not rebounds:
		query.exclude = [source.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(query)

func contact(hit: Dictionary):
	position = hit.position
	if kind==K.GRENADE or (kind==K.LASER and hit.collider is StaticBody2D and rebounds<4 and not hit.normal.is_zero_approx()):
		trail_length = 0
		rebounds += 1
		position += hit.normal*1.5
		velocity = velocity.bounce(hit.normal)
		if kind==K.GRENADE:
			if velocity.length()>100 and rebounds<=4:
				arena.sfx.play(&"bounce",-2.0*rebounds)
			velocity *= 0.68
		else:
			arena.sfx.play(&"ricochet",-2.0*rebounds)
		rotation = velocity.angle()
		return
	if kind==K.ROCKET:
		arena.explode(position,true)
	elif hit.collider is CharacterBody2D:
		if not hit.collider.dead:
			arena.sfx.play(&"hit")
		arena.eliminate(hit.collider)
	queue_free()

func _draw():
	if kind==K.ROCKET:
		var tail := minf(1,trail_length/18)
		draw_colored_polygon(PackedVector2Array([Vector2(-8,-5),Vector2(-8,5),Vector2(-12-tail*28,0)]),Color.ORANGE_RED)
		draw_line(Vector2(-9,0),Vector2(-10-tail*14,0),Color.GOLD,5,true)
		draw_rect(Rect2(-12,-5,13,10),Color("4a3552"))
		draw_rect(Rect2(-10,-4,8,3),Color.WHITE)
		draw_circle(Vector2.ZERO,5,tint)
	elif kind==K.LASER:
		var tail := Vector2(-trail_length,0)
		draw_line(tail,Vector2.ZERO,Color(tint,0.22),15,true)
		draw_line(tail,Vector2.ZERO,tint,7,true)
		draw_line(tail,Vector2.ZERO,Color.WHITE,2.5,true)
		draw_circle(Vector2.ZERO,5,Color("69faff"),true,-1,true)
		draw_circle(Vector2.ZERO,3,Color.WHITE,true,-1,true)
	elif kind==K.GRENADE:
		draw_circle(Vector2.ZERO,10,Color("100f26"),true,-1,true)
		draw_circle(Vector2.ZERO,8,tint,true,-1,true)
		draw_line(Vector2(-8,1),Vector2(8,1),Color("100f26"),2)
		draw_line(Vector2(1,-8),Vector2(1,8),Color("100f26"),2)
		draw_circle(Vector2(-3,-4),2,Color.WHITE)
		draw_circle(Vector2(0,-10),4,Color.ORANGE_RED)
		draw_circle(Vector2(0,-10),2,Color.YELLOW)
	else:
		var width := 10 if kind==K.ROCKET else 4
		if trail_length>0:
			draw_line(Vector2(-trail_length,0),Vector2.ZERO,tint,width,true)
		draw_circle(Vector2.ZERO,width*0.5,Color.WHITE)
