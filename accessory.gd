extends RigidBody2D

var style := 0
const RASTA_TAM := 9

func _init():
	collision_layer = 0
	collision_mask = 1
	var hit := CollisionShape2D.new()
	hit.shape = CircleShape2D.new()
	hit.shape.radius = 6
	add_child(hit)

func _draw():
	draw_set_transform(Vector2(0,9))
	paint(self,style)

static func paint(c,id):
	var dark := Color("191529")
	var red := Color("ff345e")
	match id:
		RASTA_TAM:
			# Slouch the crown toward the back, leaving both eyes clear.
			var crown := Vector2(-4,-15)
			c.draw_circle(crown,13,dark,true,-1,true)
			c.draw_circle(crown,11,Color("eb3843"),true,-1,true)
			for i in 2:
				var y := -16+i*4
				var band := PackedVector2Array([Vector2(-15,y+2),Vector2(-9,y),Vector2(-1,y-1),Vector2(7+i,y+2)])
				c.draw_polyline(band,Color("ffd74b") if i==0 else Color("19ba61"),5,true)
			c.draw_line(Vector2(-13,-6),Vector2(11,-7),dark,5,true)
			for x in range(-11,11,4):
				c.draw_line(Vector2(x,-8),Vector2(x-1,-5),Color("454055"),1,true)
		1:
			c.draw_line(Vector2(-11,-5),Vector2(11,-5),Color.WHITE,4)
			c.draw_line(Vector2(-8,-5),Vector2(-19,-10),Color.WHITE,3)
		2:
			c.draw_line(Vector2(-10,-2),Vector2(12,-2),dark,3)
			for x in [1,9]:
				c.draw_circle(Vector2(x,-1),4,dark)
				c.draw_line(Vector2(x-2,-1),Vector2(x,-3),Color.SKY_BLUE,1)
		3,5:
			var shade := dark if id==5 else Color("b46233")
			c.draw_rect(Rect2(-9,-24 if id==5 else -18,18,17 if id==5 else 11),shade)
			c.draw_rect(Rect2(-9,-12,18,4),red if id==5 else dark)
			c.draw_line(Vector2(-15,-7),Vector2(15,-7),shade,4)
			if id==3:
				for s in [-1,1]:
					c.draw_line(Vector2(14*s,-7),Vector2(18*s,-11),shade,4)
		4:
			c.draw_arc(Vector2(0,-5),7,PI,TAU,18,Color.SLATE_GRAY,10)
			for s in [-1,1]:
				c.draw_colored_polygon(PackedVector2Array([Vector2(8*s,-13),Vector2(15*s,-12),Vector2(18*s,-20),Vector2(19*s,-7),Vector2(9*s,-6)]),Color.IVORY)
			c.draw_rect(Rect2(-12,-7,24,3),Color.GOLD)
		6,8:
			for x in [-8,0,8]:
				c.draw_colored_polygon(PackedVector2Array([Vector2(x-5,-7),Vector2(x-4 if id==8 else x,-22+abs(x)*0.45),Vector2(x+5,-7)]),red if id==8 else Color.GOLD)
			if id==6:
				c.draw_rect(Rect2(-11,-10,22,4),Color.GOLD)
				c.draw_circle(Vector2(0,-10),2,red)
		7:
			c.draw_arc(Vector2(0,-5),6,PI,TAU,18,red,11)
			c.draw_circle(Vector2(-3,-19),4,Color.WHITE)
			c.draw_rect(Rect2(-12,-9,24,5),Color("8b2549"))
