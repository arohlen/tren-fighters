extends RefCounted

static func paint(canvas,theme):
	var top := Color(["","112139","254c93","17233b","200f35"][theme])
	var bottom := Color(["","ba6246","526ca1","497079","f56b36"][theme])
	for y in range(0,720,3):
		canvas.draw_rect(Rect2(0,y,1280,3),top.lerp(bottom,y/720.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 719
	for layer in 3:
		var tint := bottom.lerp(top,0.42+layer*0.18)
		for x in range(-80,1400,160):
			var y := rng.randi_range(160,380)+layer*130
			if theme==3:
				y = 240+layer*140+80*rng.randi_range(0,2)
			match theme:
				1:
					canvas.draw_rect(Rect2(x,y,135,720),tint)
					canvas.draw_rect(Rect2(x+35,y-135,32,135),tint)
					for h in range(y+15,720,45):
						canvas.draw_rect(Rect2(x+9,h,117,16),Color("ffb05033"))
					for h in range(y-135,y-60,27):
						canvas.draw_rect(Rect2(x+35,h,32,9),Color("ff855533"))
				2:
					for j in 5:
						canvas.draw_circle(Vector2(x+j*37,y+abs(j-2)*18),58-abs(j-2)*12,Color("fff8ef18"))
				3:
					canvas.draw_rect(Rect2(x,y,159,720),tint)
					for h in range(y,720,75):
						canvas.draw_rect(Rect2(x,h,160,75),top,false,4)
						canvas.draw_line(Vector2(x,h),Vector2(x+160,h+75),top,3)
				4:
					canvas.draw_colored_polygon(PackedVector2Array([Vector2(x-300,720),Vector2(x,y),Vector2(x+300,720)]),tint)
					canvas.draw_polyline(PackedVector2Array([Vector2(x,y),Vector2(x-18,y+58),Vector2(x+7,y+87),Vector2(x-23,y+177)]),Color("ff813858"),6)
	if theme in [1,3]:
		for x in range(140,1280,250):
			canvas.draw_line(Vector2(x,0),Vector2(x,84),top,5)
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(x,70),Vector2(x-110,520),Vector2(x+110,520)]),Color("fff9bd10"))
			canvas.draw_rect(Rect2(x-32,80,64,7),Color("fff4b8"))
