extends Node2D

const Bulk = preload("res://bulk.gd")
var torso: RigidBody2D
var ink: Color
var elapsed := -1.0
var count := 0
const TIMES := [0.08,0.19,0.31,0.42,0.5,0.57,1.62]

func setup(doll,fighter):
	torso = doll.get_child(0)
	ink = fighter.ink
	doll.add_child(self)
	for limb in doll.get_children():
		if limb is RigidBody2D:
			limb.contact_monitor = true
			limb.max_contacts_reported = 1
			limb.body_entered.connect(land,CONNECT_ONE_SHOT)

func land(_body):
	if elapsed<0:
		elapsed = 0

func _physics_process(dt):
	if elapsed>=0:
		elapsed += dt
		while count<TIMES.size() and elapsed>=TIMES[count]:
			spill(count)
			count += 1
		if count==TIMES.size():
			set_physics_process(false)
	queue_redraw()

func _draw():
	if elapsed<0.92:
		var shrink := 1-smoothstep(0.06,0.92,elapsed)
		Bulk.stomach(self,torso.position,ink,5+12*shrink,3*sin(maxf(0,elapsed)*21)*shrink)

func spill(i: int):
	var prop := RigidBody2D.new()
	prop.position = torso.position+Vector2.UP*9
	prop.collision_layer = 0
	prop.collision_mask = 1
	prop.linear_velocity = Vector2([-124,145,86,-190,175,-78,36][i],-295+i%3*29)
	prop.angular_velocity = 9 if i%2 else -7
	prop.physics_material_override = PhysicsMaterial.new()
	prop.physics_material_override.bounce = 0.45
	var hit := CollisionShape2D.new()
	hit.shape = CircleShape2D.new()
	hit.shape.radius = 3 if i in [3,4,5] else 7
	prop.add_child(hit)
	prop.draw.connect(draw_food.bind(prop,i))
	add_child(prop)

func draw_food(c,i: int):
	match i:
		0:
			c.draw_set_transform(Vector2(0,4),0,Vector2.ONE*0.52)
			Bulk.burger(c,2)
		1:
			c.draw_colored_polygon(PackedVector2Array([Vector2(-9,-7),Vector2(9,-7),Vector2(0,10)]),Bulk.GOLD)
			Bulk.Art.line(c,[Vector2(-9,-7),Vector2(9,-7)],Bulk.BUN,4)
			for p in [Vector2(-3,-3),Vector2(3,-2),Vector2(0,3)]:
				c.draw_circle(p,1.9,Bulk.RED)
		2:
			c.draw_arc(Vector2.ZERO,5,0,TAU,24,Bulk.BUN,7,true)
			c.draw_arc(Vector2.UP,5,0,TAU,24,Color("ff87bc"),5,true)
			for j in 6:
				c.draw_circle(Vector2.RIGHT.rotated(j)*5,0.85,Bulk.CREAM)
		6:
			Bulk.Art.line(c,[Vector2(-3,0),Vector2(2,-1)],Bulk.BUN,10)
			Bulk.Art.line(c,[Vector2(-4,-2),Vector2(1,-4)],Bulk.GOLD,2)
		_:
			Bulk.Art.line(c,[Vector2(0,-6),Vector2(0,6)],Bulk.GOLD,3)

