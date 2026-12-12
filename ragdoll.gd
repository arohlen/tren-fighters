extends Node2D

func _physics_process(_dt):
	if get_child(0).global_position.y > 950:
		queue_free()

# Pins join independent physics bodies. Only arena geometry stops them.
func build(fighter):
	var c: Color = fighter.ink
	var hip := Vector2(0,-27)
	var shoulder := Vector2(0,-48)
	var torso := segment(hip,shoulder,5,c,fighter.velocity)
	var head := segment(shoulder,Vector2(0,-60),10,c,fighter.velocity)
	pin(torso,head,shoulder)
	for s in [-1,1]:
		var color := c.darkened(0.25) if s<0 else c
		for start in [hip,shoulder]:
			var mid: Vector2 = start + Vector2(10*s,11)
			var tip := mid+Vector2(4*s,12)
			var upper := segment(start,mid,3.6,color,fighter.velocity)
			var lower := segment(mid,tip,3.6,color,fighter.velocity+Vector2(s*120,-90))
			pin(torso,upper,start)
			pin(upper,lower,mid)

func segment(a: Vector2,b: Vector2,r: float,c: Color,v: Vector2) -> RigidBody2D:
	var body := RigidBody2D.new()
	body.position = (a+b)/2
	body.collision_layer = 0
	body.collision_mask = 1
	body.linear_velocity = v.limit_length(420)
	body.angular_velocity = 6
	var hit := CollisionShape2D.new()
	hit.shape = CircleShape2D.new()
	hit.shape.radius = r
	body.add_child(hit)
	var line := Line2D.new()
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
