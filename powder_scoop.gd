extends RigidBody2D

var elapsed := 0.0
var spills := 0

func _ready():
	collision_layer = 0
	collision_mask = 1
	var hit := CollisionShape2D.new()
	hit.shape = CircleShape2D.new()
	hit.shape.radius = 3
	add_child(hit)

func _physics_process(dt):
	elapsed += dt
	if spills<4 and elapsed>=spills*0.085:
		get_parent().fx.burst(position,"powder")
		spills += 1
	if elapsed>1.5:
		queue_free()

func _draw():
	draw_line(Vector2(-9,0),Vector2.ZERO,Color("20152c"),2,true)
	draw_rect(Rect2(-3,-2,9,5),Color("ec201b"))
