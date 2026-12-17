extends CharacterBody2D

var ink: Color
var age := -1.0
var side := 1.0

func setup(doll,fighter):
	ink = fighter.ink
	side = -fighter.facing
	collision_layer = 0
	collision_mask = 1
	var hit := CollisionShape2D.new()
	hit.shape = RectangleShape2D.new()
	hit.shape.size = Vector2(12,5)
	hit.position.y = -2.5
	add_child(hit)
	doll.add_child(self)
	z_index = 2

func _physics_process(dt):
	if age>=0:
		age += dt
	velocity.x = side*68 if age>0.42 and age<1.17 else 0
	velocity.y += 1500*dt
	move_and_slide()
	if is_on_floor() and age<0:
		age = 0
	queue_redraw()
	if age>1.8 or global_position.y>950:
		queue_free()

func _draw():
	var walking := smoothstep(0.39,0.5,age)*(1-smoothstep(1.09,1.19,age))
	var fall := smoothstep(1.17,1.48,age)
	var hip := Vector2(2*sin(age*26)+side*19*fall,-26+24*fall)
	draw_circle(hip,2.4,ink,true,-1,true)
	for d in [-1,1]:
		var step: float = d*walking
		var foot := Vector2(d*(9-6*walking)+step*10*cos(age*17),-2-8*maxf(0,step*sin(age*17)))
		var knee := hip.lerp(foot,0.5)+Vector2(side*3,-5*fall)
		preload("res://old_school.gd").line(self,[hip,knee,foot],ink if d>0 else ink.darkened(0.24),3.1)
	modulate.a = 1-smoothstep(1.55,1.8,age)
