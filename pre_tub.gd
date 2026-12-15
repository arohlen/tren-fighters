extends RefCounted

const INK := Color("181528")
const RED := Color("ec201b")
const WHITE := Color("fffdfa")
static var font: SystemFont

# Local artwork is 120 units wide. The small pickup uses a larger wordmark.
static func lid(c):
	c.draw_rect(Rect2(-13,-3,26,6),INK)
	c.draw_rect(Rect2(-12,-2,24,4),WHITE)
	for x in range(-10,12,2):
		c.draw_line(Vector2(x,-2),Vector2(x,2),Color("aeacba"),0.6)

static func draw(c: Node2D,center: Vector2,width: float,opened:=false,with_scoop:=true):
	if not font:
		font = SystemFont.new()
		font.font_names = PackedStringArray(["Arial Black","DejaVu Sans","Arial"])
		font.font_weight = 900
	var k := width/(120.0*c.scale.x)
	var large := width>=36
	c.draw_set_transform(center,0,Vector2.ONE*k)
	c.draw_rect(Rect2(-60,-44,120,94),INK)
	c.draw_ellipse(Vector2(0,50),60,16,INK,true,-1,true)
	c.draw_rect(Rect2(-55,-42,110,92),WHITE)
	c.draw_ellipse(Vector2(0,50),55,11,WHITE,true,-1,true)
	for x in [-55,46]:
		c.draw_rect(Rect2(x,-44,9,97),Color("d9d5d6"))
	c.draw_rect(Rect2(-55,-30,110,7),RED)
	c.draw_rect(Rect2(-55,14,110,17),RED)
	c.draw_rect(Rect2(-55,47,110,7),RED)
	for x in [-55,46]:
		c.draw_rect(Rect2(x,14,9,17),Color("bd1816"))
	for x in [-54,40]:
		c.draw_rect(Rect2(x,-37,14,90),Color("251e4818"))
	if opened:
		c.draw_ellipse(Vector2(0,-44),60,13,INK,true,-1,true)
		c.draw_ellipse(Vector2(0,-44),53,9,WHITE,true,-1,true)
		if with_scoop:
			c.draw_line(Vector2(-18,-45),Vector2(-38,-81),RED,10,true)
			c.draw_circle(Vector2(-38,-81),6,RED,true,-1,true)
	else:
		c.draw_rect(Rect2(-61,-57,122,23),INK)
		c.draw_ellipse(Vector2(0,-57),61,10,INK,true,-1,true)
		c.draw_rect(Rect2(-56,-57,112,19),Color("e5e3e6"))
		for x in range(-52,55,6 if large else 12):
			c.draw_rect(Rect2(x,-53,2 if large else 4,12),Color("aeacba"))
		c.draw_ellipse(Vector2(0,-56),56,6,WHITE,true,-1,true)
	if large:
		c.draw_rect(Rect2(-46,-20,92,1.5),INK)
		c.draw_rect(Rect2(29,-17,17,9),INK)
		c.draw_string(font,Vector2(29,-10),"45",HORIZONTAL_ALIGNMENT_CENTER,17,8,WHITE)
		c.draw_string(font,Vector2(-45,-10),"TREN LABS",HORIZONTAL_ALIGNMENT_LEFT,65,8,INK)
		c.draw_string(font,Vector2(-51,27),"BRO STUDIED",HORIZONTAL_ALIGNMENT_CENTER,102,12,WHITE)
		for y in [34,38,42]:
			c.draw_rect(Rect2(-44,y,56 if y==42 else 63,2),INK)
		for x in range(24,46,3):
			c.draw_rect(Rect2(x,34,1+x%2,10),INK)
	else:
		c.draw_rect(Rect2(-37,35,74,6),Color("6d6774"))
	var word := "JACKED3D"
	var fit := (95.0 if large else 106.0)/font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,48).x
	c.draw_set_transform(center+Vector2(0,11*k),0,Vector2(fit,0.51 if large else 0.87)*k)
	c.draw_string(font,Vector2(-font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,48).x/2,0),word,HORIZONTAL_ALIGNMENT_LEFT,-1,48,INK)
	c.draw_set_transform(Vector2.ZERO)
