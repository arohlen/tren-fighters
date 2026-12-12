extends RefCounted

const EDGE := Color("15162f")
const TRIM := Color("303352")

static func capsule(c: Node2D,a: Vector2,b: Vector2,width: float,tint: Color):
	c.draw_line(a,b,tint,width,true)
	c.draw_circle(a,width*0.5,tint,true,-1,true)
	c.draw_circle(b,width*0.5,tint,true,-1,true)

static func head(c: Node2D,center: Vector2,tint: Color,face: float):
	c.draw_circle(center,12.5,EDGE,true,-1,true)
	c.draw_circle(center,11.1,tint.darkened(0.27),true,-1,true)
	c.draw_circle(center+Vector2(0,-1.25),9.95,tint,true,-1,true)
	c.draw_arc(center+Vector2(0,-1),8.35,3.55,4.52,12,tint.lightened(0.46),1.35,true)
	for x in [1.5,7.0]:
		var eye := center+Vector2(x*face,-0.5)
		capsule(c,eye-Vector2(0,0.7),eye+Vector2(0,0.7),5.0,tint.darkened(0.54))
		capsule(c,eye-Vector2(0,0.9),eye+Vector2(0,0.55),3.7,Color.WHITE)

static func torso(c: Node2D,hip: Vector2,spine: Vector2,chest: Vector2,tint: Color):
	capsule(c,hip,spine,13,EDGE)
	capsule(c,spine,chest,15,EDGE)
	capsule(c,hip,spine,10.3,tint.darkened(0.21))
	capsule(c,spine,chest,12.3,tint.darkened(0.21))
	capsule(c,hip+Vector2(-1,0),spine+Vector2(-1,0),8,tint)
	capsule(c,spine+Vector2(-1,0),chest+Vector2(-1,0),10,tint)
	var across := (spine-hip).normalized().orthogonal()*4.6
	var belt := hip.lerp(spine,0.23)
	capsule(c,belt-across,belt+across,3.5,TRIM)
	c.draw_circle(belt,1.35,tint.lightened(0.65),true,-1,true)

static func limb(c: Node2D,root: Vector2,joint: Vector2,tip: Vector2,tint: Color,foot: Vector2):
	var leg := foot!=Vector2.ZERO
	var width := 7.6 if leg else 6.7
	var axis := (tip-joint).normalized()
	var cuff := tip-axis*minf(6.0,joint.distance_to(tip)*0.6)
	var end := tip+foot
	capsule(c,root,joint,width+2.6,EDGE)
	capsule(c,joint,tip,width+2.6,EDGE)
	capsule(c,tip,end,11,EDGE)
	capsule(c,root,joint,width,tint.darkened(0.12))
	capsule(c,joint,tip,width,tint)
	capsule(c,cuff-axis*0.8,cuff+axis*0.8,width+0.6,TRIM)
	capsule(c,tip,end,8.4,tint.darkened(0.28))
	capsule(c,tip+Vector2(0,-0.9),end+Vector2(0,-0.9),6.6,tint)
	c.draw_circle(end+Vector2(-1,-2),1.05,tint.lightened(0.52),true,-1,true)
