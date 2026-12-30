extends "res://beach_actor.gd"

const Natural = preload("res://natural.gd")
var artist := preload("res://janitor_illustration.gd").new()
var rig := preload("res://janitor_rig.gd").new()
var expression := 0
var mass := 1.0
var width := 1.0
var height := 1.0
var bones := false
var grips := false
var moustache := true
var fighter := false
var clip := 0

func sample(index: int,seconds: float):
	clip = index
	t = seconds
	if fighter:
		rig.natural(t)
	else:
		rig.janitor(index,t,width,height)
	queue_redraw()

func _draw():
	if fighter:
		Natural.win(self,Vector2.ZERO,scale.x,Color("65bde3"),t,1)
		draw_set_transform(Vector2.ZERO)
	else:
		artist.paint(self)
	if bones:
		for chain in rig.chains:
			for i in range(1,chain.size()):
				var a: Vector2 = rig.joints[chain[i-1]]
				var b: Vector2 = rig.joints[chain[i]]
				if a!=b:
					draw_line(a,b,Color("16334c"),1.15,true)
					draw_line(a,b,Color("65fff1"),0.54,true)
		for p in rig.joints.values():
			dot(p,1.1,INK)
			dot(p,0.72,Color("65fff1"))
	if grips:
		for p in rig.targets.values():
			draw_circle(p,3.8,INK,false,1.4,true)
			draw_circle(p,3.8,GOLD,false,0.65,true)
			draw_line(p-Vector2(5,0),p+Vector2(5,0),GOLD,0.55,true)
			draw_line(p-Vector2(0,5),p+Vector2(0,5),GOLD,0.55,true)



