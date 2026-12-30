extends Node2D

# Shared drawing tools for the outdoor weight pen's small-scale performers.
const INK := Color("472537")
const MILK := Color("fff5d5")
const GOLD := Color("ffcd51")
const TEAL := Color("27b8b2")
const NAVY := Color("243d60")
const RED := Color("d33738")
const SKIN := Color("e57d47")
const LIGHT := Color("ffbd75")
const SHADE := Color("a94936")
const SILVER := Color("c2d2cf")
var t := 0.0

func ramp(a: float,b: float) -> float:
	return smoothstep(a,b,t)

func beat(a: float,b: float,c: float,d: float) -> float:
	return ramp(a,b)*(1.0-ramp(c,d))

func dot(at: Vector2,r: float,c: Color):
	draw_circle(at,r,c,true,-1,true)

func line(a: Vector2,b: Vector2,r: float,c: Color):
	draw_line(a,b,c,r*2,true)
	dot(a,r,c)
	dot(b,r,c)

func limb(a: Vector2,b: Vector2,r: float,c: Color):
	line(a,b,r+0.88,INK)
	line(a,b,r,c)

func shadow(p: Vector2,w: float):
	draw_set_transform(p,0,Vector2(1,0.12))
	dot(Vector2(-4,0),w,Color("71314563"))
	draw_set_transform(Vector2.ZERO)

func hand(at: Vector2,side: int,tone: Color):
	dot(at,4.35,INK)
	dot(at,3.55,tone)
	for k in [-1,0,1]:
		draw_line(at+Vector2(k*1.6,-2.5),at+Vector2(k*1.6,-0.5),SHADE,0.73,true)
	line(at+Vector2(-side*2.7,1),at+Vector2(0,1.3),1.2,LIGHT)

func arm(at: Vector2,elbow: Vector2,wrist: Vector2,side: int,size: float,band: Color,tone: Color):
	var bicep := at.lerp(elbow,0.57)+Vector2(0,-size*0.33)
	limb(at,elbow,size*0.7,tone)
	dot(at,size+0.6,INK)
	dot(at,size-0.4,tone)
	draw_arc(at,size-1.6,3.79,5.51,10,LIGHT,1.4,true)
	dot(bicep,size+0.9,INK)
	dot(bicep,size,tone)
	draw_arc(bicep,size-1,0.35,2.77,10,SHADE,1.7,true)
	draw_arc(bicep,size-1.5,3.96,5.5,10,LIGHT,1.45,true)
	limb(elbow,wrist,4.05,tone)
	line(elbow.lerp(wrist,0.17),elbow.lerp(wrist,0.42),4.4,tone)
	line(elbow.lerp(wrist,0.62),elbow.lerp(wrist,0.78),4.32,band)
	hand(wrist,side,tone)

func legs(hip: Vector2,walk: float,stance: float,tone: Color,shoes: Color):
	for side: int in [-1,1]:
		var foot := Vector2(side*lerpf(9*cos(walk),14,stance),-3.1-5*maxf(0,side*sin(walk))*(1-stance))
		var knee := hip.lerp(foot,0.5)+Vector2(3.2*side*stance,0)
		limb(hip+Vector2(side*4,0),knee,5.5,tone)
		limb(knee,foot,3.4,tone)
		line(knee.lerp(foot,0.48),foot,3.65,MILK)
		dot(knee.lerp(foot,0.53),3.7,shoes)
		var toe := foot+Vector2(side*5,0)
		limb(foot,toe,2.55,shoes)
		line(foot+Vector2(-side*2,2),toe+Vector2(side*1,2),0.72,MILK)
