extends Node2D

const Rat = preload("res://gym_rat.gd")
var torso: RigidBody2D
var time := -1.0

func setup(doll,fighter):
	torso = doll.get_child(0)
	doll.add_child(self)
	z_index = 2
	for limb in doll.get_children():
		if limb is RigidBody2D:
			limb.contact_monitor = true
			limb.max_contacts_reported = 1
			limb.body_entered.connect(land,CONNECT_ONE_SHOT)
	for d in [-1,1]:
		var ear := RigidBody2D.new()
		ear.collision_layer = 0
		ear.collision_mask = 1
		ear.physics_material_override = PhysicsMaterial.new()
		ear.physics_material_override.bounce = 0.58
		var hit := CollisionShape2D.new()
		hit.shape = CircleShape2D.new()
		hit.shape.radius = 8
		ear.add_child(hit)
		ear.position = fighter.neck_position()+Vector2(d*10,-17)
		ear.linear_velocity = fighter.velocity*0.35+Vector2(d*115,-255+d*45)
		ear.angular_velocity = d*9
		ear.draw.connect(Rat.ear.bind(ear,Vector2.ZERO,7.5))
		doll.add_child(ear)

func land(_body):
	if time<0:
		time = 0

func _process(dt):
	if time>=0:
		time += dt
		if time>1.85:
			set_process(false)
	queue_redraw()

func _draw():
	var hip := torso.position
	Rat.tail(self,hip,-1,0,minf(time,1.8)*3,hip.y+6)
	if time<0.24 or time>1.85:
		return
	var prize := hip+Vector2(16,-4)
	if time<0.85:
		draw_set_transform(prize,0,Vector2.ONE*0.65)
		Rat.wedge(self,0)
	for i in 3:
		var d := -1 if i==0 else 1
		var emerge := smoothstep(0.39+i*0.08,0.81,time)
		var run := maxf(0,time-1.02-i*0.035)
		var struggle := i==2 and run<0.39
		var shake := sin(run*49)*smoothstep(0,0.08,run) if struggle else 0.0
		if i==2:
			run = minf(run,0.39)*0.12+maxf(0,run-0.39)*2.12
		var p := hip.lerp(prize+Vector2((i-1)*21,-10 if i==1 else 4),emerge)
		p += Vector2(d*run*(155+i*38),-absf(sin(run*18))*5-42*sin(PI*run) if i==1 else -absf(sin(run*18))*5)
		var size := emerge*(1-smoothstep(0.58,0.75,run))
		if size<=0:
			continue
		var facing := -d if time<0.96 else d
		draw_set_transform(p+Vector2(0,shake*1.6),shake*0.12,Vector2(facing,1)*size)
		draw_arc(Vector2(-11,1),6,PI*0.2,PI+sin(time*20)*0.45,12,Rat.PINK,1.5,true)
		draw_ellipse(Vector2.ZERO,8,5,Rat.FUR,true,-1,true)
		draw_circle(Vector2(5,-2),5,Rat.FUR,true,-1,true)
		Rat.ear(self,Vector2(3,-6),2.6)
		draw_circle(Vector2(7,-3),1.2,Rat.DARK)
		draw_circle(Vector2(10,-1),1.4,Rat.PINK)
		if time>=0.85:
			if struggle and time>1.12:
				draw_line(p+Vector2(0,-10),p+Vector2(-3,-14),Rat.TOP,1.3,true)
				draw_line(p+Vector2(4,-11),p+Vector2(5,-16),Rat.TOP,1.3,true)
			var big := i==2
			var offset := Vector2(19*facing,shake*2-2) if big else Vector2(12*facing,2)
			draw_set_transform(p+offset*size,shake*0.19,Vector2(facing,1)*size*(0.84 if big else 0.36))
			Rat.wedge(self,0)
