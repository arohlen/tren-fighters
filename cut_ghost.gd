extends Node2D

const Cut = preload("res://cutting.gd")
var torso: RigidBody2D
var side := 1.0
var age := -1.0
var anchor := Vector2.ZERO

func setup(doll,fighter):
	torso = doll.get_child(0)
	side = fighter.facing
	doll.add_child(self)
	z_index = 2
	for body in doll.get_children():
		if body is RigidBody2D:
			body.contact_monitor = true
			body.max_contacts_reported = 1
			body.body_entered.connect(land,CONNECT_ONE_SHOT)
	for d in [-1,1]:
		var prop := RigidBody2D.new()
		prop.collision_mask = 1
		prop.collision_layer = 0
		prop.position = Vector2(0,-29)
		prop.linear_velocity = Vector2(d*78,-220)
		prop.angular_velocity = d*7
		var hit := CollisionShape2D.new()
		hit.shape = CircleShape2D.new()
		hit.shape.radius = 6
		prop.add_child(hit)
		doll.add_child(prop)
		if d>0:
			prop.draw.connect(Cut.scale_art.bind(prop,Vector2(0,-3)))
		else:
			prop.draw.connect(loose.bind(prop))
			prop.create_tween().tween_method(unwind.bind(prop),0.0,1.0,0.42)

func unwind(u: float,prop):
	prop.set_meta("stretch",u)
	prop.queue_redraw()

func loose(prop):
	var length: float = prop.get_meta("stretch",0.0)*26+4
	Cut.tape(prop,Vector2(-length/2,0),Vector2(length/2,0))

func land(_body):
	if age<0:
		anchor = torso.position
		age = 0

func _process(dt):
	if age<0:
		return
	age += dt
	if age>2.65:
		queue_free()
	else:
		queue_redraw()

func _draw():
	if age<0.14:
		return
	modulate.a = 0.88*smoothstep(0.14,0.52,age)*(1-smoothstep(2.15,2.65,age))
	var ink := Color("bbf6ff")
	var p := anchor+Vector2(6*sin(age*4),-39*smoothstep(0.14,0.86,age)-92*smoothstep(1.71,2.68,age))
	var mirror := Vector2(side,1)
	draw_set_transform(p,0,mirror)
	var hem := PackedVector2Array([Vector2(-10,0),Vector2(10,0)])
	for i in 21:
		hem.append(Vector2(10-i,24+sin(i*0.52+age*7)*2))
	draw_colored_polygon(hem,ink)
	var full := smoothstep(1.28,1.54,age)
	draw_ellipse(Vector2(6,14),4+5*full,6+full,ink,true,-1,true)
	if full>0:
		draw_arc(Vector2(6,14),4+4*full,0.1,1.5,14,ink.darkened(0.22),full,true)
	var eat := smoothstep(0.85,1.25,age)*(1-smoothstep(1.31,1.65,age))
	var bun := Vector2(23,13).lerp(Vector2(13,9),eat)
	Cut.Art.line(self,[Vector2(-6,6),Vector2(-14,12),Vector2(-16,4)],ink,5)
	Cut.Art.line(self,[Vector2(5,9),bun],ink,5)
	Cut.face(self,ink,age,1-smoothstep(0.86,1.25,age),0,0,age>1.46,eat*(1-smoothstep(1.31,1.46,age)))
	draw_ellipse(Vector2(0,-23),10,2.6,Cut.GOLD,false,1.45,true)
	draw_set_transform(p+bun*mirror,0,mirror*0.58)
	Cut.Food.burger(self,2 if age<1.24 else 1)
	draw_set_transform(p,0,mirror)
	if age>1.5:
		for i in 3:
			preload("res://natural.gd").star(self,Vector2(-18+i*19,-14-i%2*13),3*absf(sin(age*6+i)))
