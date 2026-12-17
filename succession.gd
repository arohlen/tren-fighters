extends Node2D
const King = preload("res://protein_king.gd")
var age := 0.0
var life := 0.0
var start := Vector2.ZERO
var heir := Vector2.ZERO
var torso: RigidBody2D
var side := 1.0
var landed := false

func setup(doll,fighter):
	doll.add_child(self)
	z_index = 3
	start = fighter.neck_position()+Vector2.UP*20
	torso = doll.get_child(0)
	side = 1 if fighter.global_position.x<900 else -1
	for part in doll.get_children():
		if part is RigidBody2D:
			part.contact_monitor = true
			part.max_contacts_reported = 1
			part.body_entered.connect(land,CONNECT_ONE_SHOT)

func land(_body):
	if not landed:
		landed = true
		age = 0
		heir = torso.position+Vector2(35*side,6)

func _physics_process(dt):
	age += dt
	life += dt
	if landed and age>2.65:
		queue_free()
	else:
		queue_redraw()

func _draw():
	if life<0.4:
		preload("res://powerlifter.gd").powder(self,start+Vector2.DOWN*18,life/0.4,28)
	if not landed:
		draw_set_transform(start+Vector2.UP*minf(24,age*105),age*4)
		King.crown(self)
		return
	var u := clampf(age/0.94,0,1)
	var emerge := smoothstep(0.13,0.65,age)
	var walk := maxf(0,age-1.6)
	var p := torso.position.lerp(heir,emerge)+Vector2(side*walk*73,-absf(sin(walk*21))*5)
	var size := maxf(0.01,emerge)
	var brow := smoothstep(1.16,1.43,age)
	modulate.a = 1-smoothstep(2.33,2.65,age)
	if emerge>0:
		draw_set_transform(p,0,Vector2(side,1)*size)
		King.bird(self,Vector2.ZERO,age,0,brow)
	var end := p+Vector2(0,-29)
	var hat := (start+Vector2.UP*22).lerp(end,u)+Vector2.UP*(36*sin(PI*u)+5*sin(PI*smoothstep(0.94,1.14,age)))
	draw_set_transform(hat,TAU*u,Vector2.ONE*(1-0.31*u))
	King.crown(self)

