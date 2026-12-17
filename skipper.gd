extends RefCounted

const Art = preload("res://old_school.gd")
const DARK := Color("18162a")
const CAP := Color("272637")
const EDGE := Color("514f67")
const GOLD := Color("ffcb41")
const Star = preload("res://natural.gd")
enum Pose { CALVES, CURLS, WIN, COMPARE }

var clock := 0.0
var sway := 0.0
var bounce := 0.0
var flight := false
var check := 0.0
var bar_id := 0
var compare := 0.0
var cooldown := 0.0
var rival := 1.0

func tick(c,dt: float):
	clock += dt
	sway = lerpf(sway,clampf(-c.velocity.x/95,-4,4),1-exp(-8*dt))
	bounce = 0.44 if flight and c.visual_grounded() else maxf(0,bounce-dt)
	flight = not c.visual_grounded()
	var bar: int = c.item.get_instance_id() if c.item and c.item.kind==c.item.Kind.BARBELL else 0
	check = 1.05 if bar and bar!=bar_id else maxf(0,check-dt)
	bar_id = bar
	cooldown = maxf(0,cooldown-dt)
	compare = maxf(0,compare-dt)
	if not c.can_check_muscles():
		compare = 0
		return
	if cooldown>0 or not ("players" in c.get_parent()):
		return
	for p in c.get_parent().players:
		if p.look==c.Gear.CUT and not p.dead and p.position.distance_to(c.position)<190:
			rival = 1.0 if p.position.x>=c.position.x else -1.0
			compare = 1.65
			cooldown = 11
			return

static func face(c,ink: Color,t: float,worry := 0.0,joy := 0.0):
	c.draw_circle(Vector2.ZERO,11.5,ink,true,-1,true)
	var jaw := PackedVector2Array([Vector2(-7,4),Vector2(-2,10),Vector2(7,11),Vector2(11,5)])
	c.draw_colored_polygon(jaw,ink)
	c.draw_polyline(jaw,ink.darkened(0.35),1.2,true)
	for d in [-1,1]:
		var eye := Vector2(3.6+3.6*d,0)
		var h := 1.65+worry*1.35
		c.draw_ellipse(eye,2.95,h+0.4,DARK,true,-1,true)
		c.draw_ellipse(eye,2.55,h,Color.WHITE,true,-1,true)
		var pupil := eye+Vector2(0.85,0.2+worry*0.68)
		c.draw_circle(pupil,1.34,DARK,true,-1,true)
		c.draw_circle(pupil+Vector2(0.36,-0.5),0.5,Color.WHITE,true,-1,true)
		var brow := eye+Vector2(0,-2.35-worry-joy*0.6)
		var angle: float = d*(0.78-1.6*worry)
		Art.line(c,[brow+Vector2(-2.6,angle),brow+Vector2(2.4,-angle)],DARK,1.35)
	var grin := [Vector2(0,5),Vector2(4,5.7-1.8*worry),Vector2(8,3.8+2.6*worry)]
	Art.line(c,grin,DARK,1.4+joy*2)
	if joy>0.01:
		c.draw_polyline(PackedVector2Array(grin),Color.WHITE,joy*1.8,true)
	if worry>0.02:
		var drop := Vector2(-8,1+fmod(t*9,4))
		c.draw_ellipse(drop,1.25*worry,2*worry,Color("98e6ff"),true,-1,true)
	# Low crown and short brim leave room above the shoulders.
	Art.line(c,[Vector2(-9,-7),Vector2(-17,-5)],DARK,4)
	c.draw_line(Vector2(-17,-5.7),Vector2(-10,-7.3),EDGE,0.9,true)
	c.draw_arc(Vector2(0,-6),6,PI,TAU,32,DARK,13,true)
	c.draw_arc(Vector2(0,-6),5.6,PI,TAU,32,CAP,11,true)
	c.draw_arc(Vector2(5,-6),3.7,PI,TAU,14,ink,2.4,true)
	c.draw_line(Vector2(-12,-6),Vector2(12,-6),DARK,2.4,true)
	c.draw_arc(Vector2(-8,-5),10,4.87,5.8,12,EDGE,1.1,true)
	c.draw_arc(Vector2(8,-5),15,3.54,4.14,16,DARK,1.0,true)
	c.draw_circle(Vector2(0,-18),1.5,EDGE,true,-1,true)
	for i in 3:
		c.draw_circle(Vector2(3+i*2,-6),0.56,GOLD)

static func chest(c,hip: Vector2,neck: Vector2,ink: Color,pump: float):
	var across := hip.direction_to(neck).orthogonal()
	var width := 14+pump*4
	var pts := PackedVector2Array([hip-across*4,neck-across*width,neck+across*width,hip+across*4])
	c.draw_colored_polygon(pts,ink)
	for d in [-1,1]:
		var pec: Vector2 = neck.lerp(hip,0.27)+across*width*0.4*d
		c.draw_circle(pec,7+2*pump,ink,true,-1,true)
		var start := neck.lerp(hip,0.56)
		c.draw_line(start,start+across*width*0.54*d+hip.direction_to(neck)*1.5,ink.darkened(0.24),1.15,true)

static func arm(c,shoulder: Vector2,elbow: Vector2,fist: Vector2,col: Color,pump: float,jiggle: float):
	Art.line(c,[shoulder,elbow,fist],col,10)
	c.draw_circle(shoulder,8+2*pump,col,true,-1,true)
	var muscle := shoulder.lerp(elbow,0.62)+Vector2(0,-1.7+jiggle)
	var r := 8.7+4*pump
	c.draw_circle(muscle,r,col,true,-1,true)
	c.draw_arc(muscle,r-1,0.55,2.12,18,col.darkened(0.25),1.2,true)
	c.draw_arc(muscle,r-2,3.9,5.2,12,col.lightened(0.29),1.35,true)
	var vein := col.darkened(0.43)
	var p := muscle+Vector2(-3,1)
	Art.line(c,[p+Vector2(-1,-4),p,p+Vector2(4,-2),p+Vector2(6,1)],vein,1.05+pump*0.45)
	c.draw_line(p,p+Vector2(1,3),vein,0.9,true)
	c.draw_circle(elbow.lerp(fist,0.42),6.2,col,true,-1,true)
	c.draw_circle(fist,5.1,col,true,-1,true)

static func offset(c) -> Vector2:
	var w = c.item
	match w.kind:
		w.Kind.PLATE: return Vector2(c.facing*23,2)
		w.Kind.NUGGET: return Vector2(c.facing*21,2)
		w.Kind.SALTS: return Vector2(c.facing*18,1)
		w.Kind.PRE: return Vector2(c.facing*17,2) if w.phase==w.Phase.IDLE else Vector2(c.facing*11,3)
		w.Kind.SHAKER:
			if w.phase==w.Phase.POUR:
				return Vector2.ZERO
			var local: Vector2 = w.shaker_grip().rotated(-c.tumble)
			return Vector2(c.facing*maxf(0,34-absf(local.x-c.neck_position().x)),0)
	return Vector2.ZERO

static func carry(c,neck: Vector2,ink: Color,yaw: float,punch: float,swing: float):
	var w = c.item
	var bar: bool = w.kind==w.Kind.BARBELL
	var low: bool = w.kind in [w.Kind.DUMBBELL,w.Kind.KETTLEBELL]
	var f: float = c.facing
	var shift := offset(c)
	var grip: Vector2 = c.grip_position().rotated(-c.tumble)+shift
	if w.kind==w.Kind.SHAKER:
		var zoom: float = 1+w.timer*0.09 if w.phase==w.Phase.CHARGE else 1.0
		grip += Vector2(-7*f,3).rotated(w.rotation-c.tumble)*zoom
	elif not shift.is_zero_approx():
		grip += grip_edge(c)
	for d in [-1,1]:
		var shoulder := neck+Vector2(f*d*13,4)
		var col := ink if d>0 else ink.darkened(0.22)
		var fist := grip
		var elbow := neck+Vector2(f*d*24,15)
		if bar:
			var axis := Vector2(cos(yaw),sin(yaw)*0.13)
			fist = w.bar_center()+axis*13*f*d*signf(axis.x)
			elbow += Vector2(f*d*4,7)
		elif d<0:
			fist = neck+Vector2(-f*(20+4*sin(c.phase)*c.stride),23)
			fist = fist.lerp(neck+Vector2(f*32,3).rotated(swing),punch)
			elbow = elbow.lerp(neck+Vector2(-f*4,11),punch)
		elif low:
			elbow = neck+Vector2(f*19,18)
		else:
			elbow.y = maxf(elbow.y,grip.y+4)
		var jiggle: float = c.skipper.bounce*6*sin(c.skipper.clock*32+d)
		arm(c,shoulder,elbow,fist,col,0.23 if bar else 0.12,jiggle)

static func grip_edge(c) -> Vector2:
	var w = c.item
	if w.kind==w.Kind.PRE and w.phase==w.Phase.CONSUME:
		return Vector2(-4*c.facing,9)
	return Vector2(-c.facing*(14 if w.kind==w.Kind.PLATE else 9),3)

static func weight(c,p: Vector2):
	Art.line(c,[p+Vector2.LEFT*11,p+Vector2.RIGHT*11],Color("c2d1ed"),3.6)
	for d in [-1,1]:
		var end := p+Vector2(d*9,0)
		Art.line(c,[end+Vector2.UP*6,end+Vector2.DOWN*6],DARK,8)
		Art.line(c,[end+Vector2.UP*5,end+Vector2.DOWN*5],EDGE,5)
		c.draw_line(end+Vector2.UP*5,end+Vector2.DOWN*5,GOLD,1.4,true)

static func routine(c,origin: Vector2,s: float,ink: Color,t: float,side: float,pose: Pose):
	var zoom: Vector2 = Vector2(side,1)*s/c.scale.x
	c.draw_set_transform(origin,0,zoom)
	var win := pose==Pose.WIN
	var inspect := smoothstep(0.18,0.8,t)*(1-smoothstep(1.36,1.85,t)) if pose==Pose.CALVES else 0.0
	var calf := smoothstep(1.41,1.72,t)*(1-smoothstep(2.17,2.29,t)) if pose==Pose.CALVES else 0.0
	var curls := smoothstep(0,0.28,t)*(1-smoothstep(2.48,2.9,t)) if pose==Pose.CURLS else 0.0
	var compare_arm := smoothstep(0.1,0.46,t)*(1-smoothstep(1.21,1.6,t)) if pose==Pose.COMPARE else 0.0
	var flex := smoothstep(0,0.25,t)*(1-smoothstep(0.72,1.02,t)) if win else 0.0
	var fall := smoothstep(0.75,1.08,t) if win else 0.0
	var walk := smoothstep(1.06,1.25,t) if win else 0.0
	var step := (t-1.09)*23
	var shake := curls*smoothstep(1.45,2.28,t) if not win else smoothstep(0.41,0.77,t)*(1-fall)
	var pump := flex+compare_arm*0.8+curls*smoothstep(0.35,2.17,t)
	var slide := 24*smoothstep(1.08,1.8,t)*walk
	var hip := Vector2(-5*inspect-13*fall+slide,-27+4*inspect-12*fall+shake*3)
	var neck := hip+Vector2(6*inspect+21*fall,-21+6*inspect+37*fall+2*walk*sin(step*2))
	var head := neck+Vector2(1+8*inspect+12*fall,-9+5*inspect)
	for d in [-1,1]:
		var foot := Vector2(d*(10+5*inspect),-2).lerp(hip+Vector2(-17+sin(step+d)*4,-11+d*6+cos(step)*4*d),fall)
		var knee := hip.lerp(foot,0.5)+Vector2(d*(3+shake*4*sin(t*56)+3*inspect),fall*6)
		Art.line(c,[hip,knee,foot],ink if d>0 else ink.darkened(0.25),3.1)
		if calf>0.08:
			c.draw_ellipse(knee.lerp(foot,0.55),3.1*calf,4.3*calf,ink,true,-1,true)
			Star.star(c,foot+Vector2(6*d,-8),3*calf)
	chest(c,hip,neck,ink,pump)
	for d in [-1,1]:
		var show := flex+(compare_arm if d>0 else 0.0)
		var shoulder := neck+Vector2(12*d,4)
		var elbow := neck+Vector2((22+4*inspect)*d,12)
		var fist := hip+Vector2(17*d,1)
		elbow = elbow.lerp(neck+Vector2(31*d,2),show)
		fist = fist.lerp(neck+Vector2(23*d,-15),show)
		fist = fist.lerp(Vector2(19*d,-11+4*sin(24*t)),inspect)
		var curl: float = 0.5+0.5*d*sin(t*13)
		fist = fist.lerp(neck+Vector2(30*d,25-33*curl),curls)
		shoulder = shoulder.lerp(neck+Vector2(6*d,2),fall)
		elbow = elbow.lerp(neck+Vector2(d*13,10),fall)
		fist = fist.lerp(Vector2(neck.x+14*d-5*cos(step)*d,-5-7*maxf(0,d*sin(step))*walk),fall)
		var col := ink if d>0 else ink.darkened(0.19)
		arm(c,shoulder,elbow,fist,col,pump,sin(t*16+d)*pump*0.8)
		if walk>0.1:
			Art.line(c,[fist+Vector2(-2,2),fist+Vector2(7*walk,2)],col,5)
			for j in 3:
				var mark := fist+Vector2(3+j*1.6,2)
				c.draw_line(mark,mark+Vector2(0,2),col.darkened(0.35),0.7,true)
		if curls>0:
			c.draw_set_transform(origin+fist*zoom,0,zoom*curls)
			weight(c,Vector2.ZERO)
			c.draw_set_transform(origin,0,zoom)
		if flex>0.08:
			Star.star(c,elbow+Vector2(8*d,-12),flex*(4+2*sin(t*21+d)))
	var worry := maxf(inspect,shake)
	if pose==Pose.CALVES:
		worry = maxf(worry,smoothstep(2.2,2.39,t)*(1-smoothstep(2.78,3.12,t)))
	c.draw_set_transform(origin+head*zoom,side*(0.62*inspect+0.36*fall),zoom)
	face(c,ink,t,worry,maxf(calf,flex+walk))
	c.draw_set_transform(Vector2.ZERO)
