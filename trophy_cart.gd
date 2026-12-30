extends "res://beach_actor.gd"

var lift := 0.0
var raised := 0.0
const BASE := Vector2(1249,554)
const BEACH := preload("res://muscle_beach.png")

static func handle(up: float) -> Vector2:
	return BASE+Vector2(-25,38-up)

static func hem(open: float) -> Vector2:
	return BASE+Vector2(-18+5*open,37-37*open)

func seek(actor):
	t = actor.clock
	lift = actor.towel()
	raised = actor.elevation()
	queue_redraw()

func _draw():
	# Continue the adjacent fence and decking behind the movable prop.
	var clean := Rect2(1149,558,49,66)
	var ratio := BEACH.get_size()/Vector2(1280,720)
	draw_texture_rect_region(BEACH,Rect2(1231,558,49,66),Rect2(clean.position*ratio,clean.size*ratio))
	draw_ellipse(BASE+Vector2(1,63),25,2.4,Color("71314559"))
	draw_set_transform(BASE-Vector2(0,raised))
	var bucket := PackedVector2Array([Vector2(-16,29),Vector2(16,29),Vector2(13,54),Vector2(-13,54)])
	draw_colored_polygon(bucket,Color("f9b520"))
	draw_polyline(bucket,INK,1.8,true)
	draw_line(Vector2(-11,34),Vector2(-9,51),Color("ffe07b"),3,true)
	draw_line(Vector2(11,34),Vector2(9,53),Color("d77b1c"),4,true)
	limb(Vector2(-25,38),Vector2(-18,48),1.75,NAVY)
	limb(Vector2(-27,38),Vector2(-18,38),2.3,TEAL)
	for s in [-1,1]:
		var wheel := Vector2(s*16,60)
		dot(wheel,4,INK)
		dot(wheel,1.8,SILVER)
		limb(Vector2(s*19,31),wheel,1.55,NAVY)
	limb(Vector2(-21,55),Vector2(21,55),1.9,NAVY)
	limb(Vector2(-23,33),Vector2(23,33),2.1,TEAL)
	if lift>0:
		portrait()
	# The top seam stays pinned. The loose edge catches the breeze first.
	var hem := PackedVector2Array()
	for i in 23:
		var u := i/22.0
		var flutter := lift*sin(7*t+u*5)
		hem.append(Vector2(-22+44*u+5*lift,39-37*lift+flutter*2+sin(u*10)))
	var fabric := PackedVector2Array([Vector2(22,-6),Vector2(-22,-6)])
	fabric.append_array(hem)
	fabric.append(fabric[0])
	draw_colored_polygon(fabric,Color("f7dfb0"))
	draw_polyline(fabric,INK,1.4,true)
	for i in [3,10,17]:
		draw_line(Vector2(-22+i*2,-5),hem[i]-Vector2(0,1),Color("dfb68a"),2,true)
	for offset in [2,5]:
		var stripe := PackedVector2Array()
		for p in hem:
			stripe.append(p-Vector2(0,offset))
		draw_polyline(stripe,Color("bc5643"),1.45,true)

func portrait():
	draw_rect(Rect2(-20,-3,40,35),INK)
	draw_rect(Rect2(-18,-1,36,31),GOLD)
	draw_rect(Rect2(-17,0,34,29),Color("75404a"))
	var bronze := Color("ea9152")
	for s in [-1,1]:
		var elbow := Vector2(-4+10*s,17)
		var fist := Vector2(-4+9*s,10)
		limb(Vector2(-4,17),elbow,3.3,bronze)
		limb(elbow,fist,2.1,bronze)
		line(fist+Vector2(0,2),fist+Vector2(0,3),2.45,RED)
	limb(Vector2(-4,18),Vector2(-4,24),4.4,bronze)
	for s in [-1,1]:
		dot(Vector2(-4+3*s,18),4,SHADE)
		dot(Vector2(-4+3*s,17),3.7,bronze)
		dot(Vector2(-4+6*s,16),3.1,bronze)
		draw_line(Vector2(-4+s,23),Vector2(-4+s*3,22),SHADE,0.8)
	dot(Vector2(-4,10),5.4,INK)
	dot(Vector2(-4,11),4.5,bronze)
	for s in [-1,1]:
		dot(Vector2(-4+s*2,10),0.7,INK)
		line(Vector2(-4,12),Vector2(-4+3*s,13.6),1.15,MILK)
	line(Vector2(-9,27),Vector2(1,27),1.6,NAVY)
	dot(Vector2(-4,27),2,GOLD)
	draw_line(Vector2(-4,26),Vector2(-4,28),INK,0.75)
	# Trophy raised in the wrapped hand.
	for s in [-1,1]:
		draw_circle(Vector2(5+s*3,6),2,GOLD,false,0.9,true)
	line(Vector2(5,6),Vector2(5,10),0.9,GOLD)
	dot(Vector2(5,5),3.2,GOLD)
	line(Vector2(2,3),Vector2(8,3),0.8,MILK)
	line(Vector2(3,10),Vector2(7,10),0.75,GOLD)
