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
	var skipper: bool = fighter.look==fighter.Gear.SKIP
	if fighter.look == fighter.Gear.ADDICT:
		var twitch := torso.create_tween()
		for i in 6:
			twitch.tween_callback(torso.apply_torque_impulse.bind((1 if i%2 else -1)*(6-i)*18.0))
			twitch.tween_interval(0.085)
	var goblin: bool = fighter.look == fighter.Gear.GOBLIN
	if goblin:
		deflate(torso,17.0)
	var head := segment(shoulder,Vector2(0,-60),10,c,fighter.velocity)
	# Keep the expression above folded limbs, below detached costume pieces.
	head.z_index = 1
	if fighter.look == fighter.Gear.ADDICT:
		create_tween().tween_callback(last_puff.bind(head)).set_delay(0.52)
	if fighter.look == fighter.Gear.OLD_SCHOOL:
		peel(head,fighter.facing)
	if fighter.look == fighter.Gear.INFLUENCER:
		var bald := Node2D.new()
		bald.draw.connect(fighter.Gear.Creator.hairline.bind(bald))
		head.add_child(bald)
	else:
		var face := Node2D.new()
		if fighter.look == fighter.Gear.OLD_SCHOOL:
			face.position.y = -3
		face.draw.connect(draw_dizzy.bind(face))
		head.add_child(face)
	pin(torso,head,shoulder)
	for s in [-1,1]:
		var color := c.darkened(0.25) if s<0 else c
		for start in [hip,shoulder]:
			if skipper and start==hip:
				continue
			var mid: Vector2 = start + Vector2(10*s,11)
			var tip := mid+Vector2(4*s,12)
			var upper := segment(start,mid,3.6,color,fighter.velocity)
			if skipper:
				upper.get_node("Limb").width = 18
			if goblin and start == shoulder:
				deflate(upper,19.0)
			var lower := segment(mid,tip,3.6,color,fighter.velocity+Vector2(s*120,-90))
			if skipper:
				lower.get_node("Limb").width = 11
			pin(torso,upper,start)
			pin(upper,lower,mid)
	if skipper:
		for part in get_children():
			if part is RigidBody2D:
				part.linear_velocity.x += 145*fighter.facing
	if fighter.look == fighter.Gear.POWER:
		fighter.Gear.Power.new().setup(self,fighter,torso)

const Old = preload("res://old_school.gd")

func peel(head,side: float):
	var fuzz := Node2D.new()
	fuzz.position = Vector2(3*side,3)
	head.add_child(fuzz)
	fuzz.draw.connect(Old.moustache.bind(fuzz,Vector2.ZERO,0.0))
	var tween := fuzz.create_tween()
	tween.tween_interval(0.94)
	tween.tween_property(fuzz,"rotation",side*1.25,0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(fuzz,"position",Vector2(8*side,6),0.48)
	tween.tween_callback(func():
		var at := fuzz.to_global(Vector2(0,3))
		at.y = minf(at.y,head.global_position.y+3)
		var away := signf(at.x-head.global_position.x)
		Old.toss(self,Old.Part.STACHE,at,Vector2(85*away,-28),3*side,side,fuzz.global_rotation)
		fuzz.queue_free())

func last_puff(head):
	get_parent().fx.burst(head.global_position,"powder")

func draw_dizzy(face):
	for x in [-3,4]:
		for side in [-1,1]:
			face.draw_line(Vector2(x-2,-2*side),Vector2(x+2,2*side),Color("260e28"),1.65,true)

func deflate(body: RigidBody2D, width: float):
	var line: Line2D = body.get_node("Limb")
	var normal := line.width
	line.width = width
	var tween := line.create_tween()
	tween.tween_property(line,"width",width*1.12,0.14)
	tween.tween_property(line,"width",normal+3,0.78).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tween.tween_interval(0.13)
	tween.tween_property(line,"width",normal,0.17)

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
	line.antialiased = true
	line.name = "Limb"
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
