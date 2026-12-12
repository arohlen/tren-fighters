extends Node2D

const Gear = preload("res://accessory.gd")
var tail: Line2D
var tail_time := 0.0

func _physics_process(dt):
	if tail:
		tail_time += dt
		tail.points = Gear.tail_points(tail_time*2.7)
	if get_child(0).global_position.y > 950:
		queue_free()

# Pins join independent physics bodies. Only arena geometry stops them.
func build(fighter):
	var c: Color = fighter.ink
	var hip: Vector2 = fighter.hip_position()
	var shoulder: Vector2 = fighter.neck_position()
	var spin: float = -fighter.facing*4.0
	var torso := segment(hip,shoulder,5,c,fighter.velocity)
	torso.angular_velocity = spin
	if fighter.look == Gear.RAT:
		tail = Line2D.new()
		tail.position = hip-torso.position
		tail.scale.x = fighter.facing
		tail.width = 3
		tail.default_color = Gear.PINK
		tail.antialiased = true
		torso.add_child(tail)
	var head := segment(shoulder,shoulder+Vector2(0,-14),11,c,fighter.velocity)
	head.angular_velocity = spin
	head.z_index = 1
	var details := Node2D.new()
	details.scale.x = fighter.facing
	details.draw.connect(draw_head.bind(details,fighter.look,c))
	head.add_child(details)
	pin(torso,head,shoulder)
	for s in [-1,1]:
		var color := c.darkened(0.25) if s<0 else c
		for leg in [true,false]:
			var start := hip if leg else shoulder
			var mid := start + Vector2((6 if leg else 11)*s,11)
			var tip := mid+Vector2(4*s,12)
			var radius := 3.6
			if fighter.look == Gear.SKIPPER:
				radius = 1.8 if leg else 5.5
			var spread := Vector2(s*45,25) if leg else Vector2(s*85,-80)
			var upper := segment(start,mid,radius,color,fighter.velocity)
			var lower := segment(mid,tip,radius,color,fighter.velocity+spread)
			upper.angular_velocity = spin+s*2
			lower.angular_velocity = spin-s*4
			pin(torso,upper,start)
			pin(upper,lower,mid)

func draw_head(canvas,look,color):
	for x in [1,7]:
		Gear.bar(canvas,x-1.6,-2.6,x+1.6,0.6,1.4,Gear.DARK)
		Gear.bar(canvas,x-1.6,0.6,x+1.6,-2.6,1.4,Gear.DARK)
	Gear.paint_attached(canvas,look,color,0.0)

func segment(a: Vector2,b: Vector2,r: float,c: Color,v: Vector2) -> RigidBody2D:
	var body := RigidBody2D.new()
	body.position = (a+b)/2
	body.collision_layer = 0
	body.collision_mask = 1
	body.linear_velocity = v.limit_length(420)
	var hit := CollisionShape2D.new()
	hit.shape = CircleShape2D.new()
	hit.shape.radius = r
	body.add_child(hit)
	var line := Line2D.new()
	line.antialiased = true
	line.points = PackedVector2Array([a-body.position,b-body.position] if r<10 else [Vector2.ZERO,Vector2(0,1)])
	line.width = 2*r
	line.default_color = c
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	body.add_child(line)
	add_child(body)
	return body

func pin(a,b,point):
	var joint := PinJoint2D.new()
	joint.position = point
	add_child(joint)
	joint.node_a = joint.get_path_to(a)
	joint.node_b = joint.get_path_to(b)
