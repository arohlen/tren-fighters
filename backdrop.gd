extends Node2D

var weather

func _ready():
	if get_parent().layout==get_parent().BEACH:
		weather = preload("res://beach_weather.gd").new()
		add_child(weather)

func _draw():
	var layout: int = get_parent().layout
	if layout==get_parent().BEACH:
		draw_texture_rect(preload("res://muscle_beach.png"),Rect2(0,0,1280,720),false)
		return
	if layout!=0:
		preload("res://scenery.gd").paint(self,layout)
		return
	# Dusk skyline behind the training roof.
	for y in range(0,720,2):
		draw_rect(Rect2(0,y,1280,2),Color("101333").lerp(Color("ad5387"),y/720.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 73
	for i in 125:
		draw_circle(Vector2(rng.randf()*1280,rng.randf()*370),rng.randf()*1.5,Color("ffffff77"))
	for r in [158,134,112,93]:
		draw_circle(Vector2(640,210),r,Color("ffb68113") if r>93 else Color("ffbc88"))
	for layer in 3:
		for x in range(0,1280,54):
			var top := rng.randi_range(290,505)+layer*70
			var c := [Color("583463"),Color("342751"),Color("201d42")][layer] as Color
			draw_rect(Rect2(x,top,55,720-top),c)
			draw_line(Vector2(x+21,top),Vector2(x+21,top-34),c,3)
			for y in range(top+12,630,15):
				for j in 3:
					if rng.randf()<0.3:
						draw_rect(Rect2(x+8+j*14,y,7,4),Color("ffc69155"))
