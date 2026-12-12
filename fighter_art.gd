extends RefCounted

const Gear = preload("res://accessory.gd")
const EDGE := Color("100f26")
# Enlarged previews draw in screen pixels so the antialias fringe stays one pixel.
var actor: Node2D
var zoom: float
var facing: float
var jiggle_time: float

func _init(fighter):
	actor = fighter
	zoom = fighter.scale.x
	facing = fighter.facing
	jiggle_time = fighter.jiggle_time

func draw_circle(center: Vector2, radius: float, color: Color, filled:=true, width:=-1.0, aa:=true):
	actor.draw_circle(center*zoom,radius*zoom,color,filled,-1.0 if filled else width*zoom,aa)

func draw_arc(center: Vector2, radius: float, start: float, end: float, steps: int, color: Color, width: float, aa: bool):
	actor.draw_arc(center*zoom,radius*zoom,start,end,steps*2,color,width*zoom,aa)

func draw_line(a: Vector2, b: Vector2, color: Color, width: float, aa: bool):
	actor.draw_line(a*zoom,b*zoom,color,width*zoom,aa)

func draw_rect(rect: Rect2, color: Color):
	actor.draw_rect(Rect2(rect.position*zoom,rect.size*zoom),color)

func draw_polyline(points: PackedVector2Array, color: Color, width: float, aa: bool):
	actor.draw_polyline(Transform2D.IDENTITY.scaled(Vector2.ONE*zoom)*points,color,width*zoom,aa)

func draw_colored_polygon(points: PackedVector2Array, color: Color):
	actor.draw_colored_polygon(Transform2D.IDENTITY.scaled(Vector2.ONE*zoom)*points,color)

static func capsule(c,a: Vector2,b: Vector2,width: float,tint: Color):
	c.draw_line(a,b,tint,width,true)
	c.draw_circle(a,width/2,tint,true,-1,true)
	c.draw_circle(b,width/2,tint,true,-1,true)

static func head(c,center: Vector2,tint: Color,face: float):
	c.draw_circle(center,12,EDGE,true,-1,true)
	c.draw_circle(center,11,tint,true,-1,true)
	for x in [1.5,7.0]:
		var eye := center+Vector2(x*face,-0.5)
		capsule(c,eye-Vector2(0,0.65),eye+Vector2(0,0.75),4.8,tint.darkened(0.42))
		capsule(c,eye-Vector2(0,0.8),eye+Vector2(0,0.55),3.7,Color.WHITE)

static func torso(c,hip: Vector2,neck: Vector2,tint: Color,look: int):
	var spine := hip.lerp(neck,0.48)-Vector2(2*c.facing,0)
	var chest := spine.lerp(neck,0.65)
	var wide := look in [Gear.NATURAL,Gear.SKIPPER]
	var width := 17.0 if wide else 10.5
	capsule(c,hip,spine,11.5,EDGE)
	capsule(c,spine,neck,width+2,EDGE)
	capsule(c,hip,spine,9.5,tint)
	capsule(c,spine,neck,width,tint)
	if wide:
		var reach := 12.0 if look==Gear.SKIPPER else 10.0
		for side in [-1,1]:
			var shoulder := chest+Vector2(side*reach,2)
			c.draw_circle(shoulder,9,EDGE,true,-1,true)
			c.draw_circle(shoulder,8,tint,true,-1,true)
		capsule(c,chest+Vector2(-reach,2),chest+Vector2(reach,2),12,tint)
		for side in [-1,1]:
			var pec := chest+Vector2(side*5,4)
			c.draw_circle(pec,6,tint,true,-1,true)
			c.draw_arc(pec,5.6,0.42,2.72,12,tint.darkened(0.32),1.25,true)
	elif look==Gear.BULK:
		var belly := hip+Vector2(5*c.facing,-5+c.jiggle_time*8*sin(c.jiggle_time*32))
		c.draw_circle(belly,13,EDGE,true,-1,true)
		c.draw_circle(belly,12,tint,true,-1,true)
		c.draw_circle(belly+Vector2(c.facing*7,1),1.5,tint.darkened(0.45),true,-1,true)

static func limb(c,a: Vector2,joint: Vector2,b: Vector2,tint: Color,leg: bool,look: int):
	var width := 7.0
	if look==Gear.SKIPPER:
		width = 3.2 if leg else 11.0
	elif not leg and look in [Gear.NATURAL,Gear.POWER]:
		width = 9
	var radius := 4.1 if leg else 4.6
	capsule(c,a,joint,width+1.8,EDGE)
	capsule(c,joint,b,width+1.8,EDGE)
	c.draw_circle(b,radius+0.9,EDGE,true,-1,true)
	capsule(c,a,joint,width,tint)
	capsule(c,joint,b,width,tint)
	c.draw_circle(b,radius,tint,true,-1,true)
	if not leg and look in [Gear.NATURAL,Gear.SKIPPER,Gear.POWER]:
		c.draw_circle(a.lerp(joint,0.58),6.8,tint,true,-1,true)
