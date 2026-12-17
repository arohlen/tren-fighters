extends Node2D

const Art = preload("res://old_school.gd")
const DARK := Color("24182a")
const GOLD := Color("ffdb58")
const CREAM := Color("fff7dc")
const HAIR := Color("75452e")
const GREEN := Color("92dc39")

static func star(c,p: Vector2,r: float):
	if r<=0:
		return
	for i in 4:
		var ray := Vector2.RIGHT.rotated(i*PI/2)
		c.draw_colored_polygon(PackedVector2Array([p+ray.orthogonal()*r*0.28,p+ray*r,p-ray.orthogonal()*r*0.28]),GOLD)
	c.draw_circle(p,r*0.27,Color.WHITE)

static func curl(c,start: Vector2,a: Vector2,b: Vector2,end: Vector2,color: Color):
	var points := PackedVector2Array()
	for i in 13:
		points.append(start.bezier_interpolate(a,b,end,i/12.0))
	c.draw_polyline(points,color,1.35,true)

static func hair(c,flow: float,clock := 0.0):
	var wave := Vector2(-flow,-flow*0.4+sin(clock*5)*0.55)
	var outline := PackedVector2Array([Vector2(-10,3),Vector2(-13,-1)+wave,Vector2(-12,-3)+wave,Vector2(-15,-5)+wave,Vector2(-14,-11)+wave,Vector2(-11,-15)+wave,Vector2(-6,-18)+wave,Vector2(1,-19),Vector2(8,-17),Vector2(13,-10),Vector2(11,-5),Vector2(6,-9),Vector2(2,-7),Vector2(-5,-9),Vector2(-8,-5),Vector2(-9,1),Vector2(-10,3)])
	var smooth := PackedVector2Array()
	for i in range(outline.size()-1):
		smooth.append(outline[i].lerp(outline[i+1],0.2))
		smooth.append(outline[i].lerp(outline[i+1],0.8))
	smooth.append(smooth[0])
	outline = smooth
	c.draw_colored_polygon(outline,HAIR)
	c.draw_polyline(outline,DARK,1.5,true)
	for i in 3:
		var p := Vector2(3-i*3.8,-9-i*0.35)
		var drift := wave+Vector2(0,sin(clock*6-i*1.1)*(0.5+flow*0.14))
		curl(c,p,p+Vector2(3,-9+i),p+Vector2(-5,-10+i*2)+drift,p+Vector2(-8,-4+i*2)+drift,Color("d4a36a") if i==0 else Color("ab7048"))
	curl(c,Vector2(4,-11),Vector2(6,-16),Vector2(10,-14),Vector2(11,-9),Color("e1b779"))

static func face(c,ink: Color,flow: float,gaze: float,smile: float,spark: float,clock: float):
	c.draw_circle(Vector2.ZERO,11.5,ink,true,-1,true)
	var jaw := PackedVector2Array([Vector2(-8,3),Vector2(-4,9),Vector2(2,13),Vector2(9,12),Vector2(11,5)])
	c.draw_colored_polygon(jaw,ink)
	c.draw_polyline(jaw,ink.darkened(0.42),1.4,true)
	hair(c,flow,clock)
	for x in [0,7]:
		var eye := Vector2(x,-1)
		c.draw_ellipse(eye,2.65,1.55,Color.WHITE,true,-1,true)
		var iris := eye+Vector2(gaze,0)
		c.draw_circle(iris,1.36,Color("176aa3"),true,-1,true)
		c.draw_circle(iris,0.76,DARK,true,-1,true)
		c.draw_circle(iris+Vector2(-0.45,-0.53),0.43,Color.WHITE)
		var up := 1.6*smile if x==0 else 0.0
		Art.line(c,[eye+Vector2(-2.6,-3.3-up),eye+Vector2(2.4,-2.5-up)],DARK,1.45)
	var grin := [Vector2(-1.6,4.6-smile),Vector2(1,5.5),Vector2(5,5.6+smile*0.45),Vector2(8.8,4.6-smile*1.45)]
	c.draw_polyline(PackedVector2Array(grin),DARK,2.4+1.55*smile,true)
	c.draw_polyline(PackedVector2Array(grin),Color.WHITE,0.45+smile*1.95,true)
	star(c,Vector2(8,5),spark*5)

static func duckling(c,p: Vector2,blink: float,look: float,grin: float):
	c.draw_circle(p,6.5,GOLD,true,-1,true)
	Art.line(c,[p+Vector2(0,-5),p+Vector2(2,-7)],GOLD,2.1)
	var eye := p+Vector2(-1.6,-1.7-look*1.45)
	c.draw_ellipse(eye,1.38,maxf(0.3,1.65*(1-blink)),DARK,true,-1,true)
	if blink<0.6:
		c.draw_circle(eye+Vector2(-0.4,-0.65),0.48,Color.WHITE)
	var bill := [p+Vector2(-10,1-look*2-grin),p+Vector2(-6,1.7-look+grin),p+Vector2(-2.6,1.35-grin)]
	Art.line(c,bill,Color("ee7628"),3.7)
	if grin>0:
		c.draw_polyline(PackedVector2Array(bill),Color.WHITE,1.8*grin,true)

static func chest(c,p: Vector2,ink: Color):
	for d in [-1,1]:
		c.draw_ellipse(p+Vector2(d*7,4),6.5,5.3,ink,true,-1,true)
	c.draw_colored_polygon(PackedVector2Array([p+Vector2(-11,1),p+Vector2(11,1),p+Vector2(4,17),p+Vector2(-4,17)]),ink)
	for d in [-1,1]:
		Art.line(c,[p+Vector2(d*2,8),p+Vector2(d*5,9),p+Vector2(d*8,8)],ink.darkened(0.18),0.85)

static func win(c,origin: Vector2,s: float,ink: Color,t: float,side: float):
	var zoom: Vector2 = Vector2(side,1)*s/c.scale.x
	c.draw_set_transform(origin,0,zoom)
	var far := ink.darkened(0.25)
	var pose: float = smoothstep(0.04,0.64,t)
	var hip := Vector2(0,-27)
	var neck := Vector2(-5*pose,-48-2*pose)
	var head := neck+Vector2(1,-9)
	for d in [-1,1]:
		Art.line(c,[hip,Vector2(10*d,-17),Vector2(14*d,-4)],ink if d>0 else far,8)
	var back := hip+Vector2(-14,-3)
	Art.line(c,[neck,neck+Vector2(-18,10),back.lerp(hip+Vector2(-5,-3),pose)],far,8)
	Art.line(c,[hip,neck],ink,10)
	chest(c,neck,ink)
	var tilt := -0.22*pose+0.12*pose*sin(3*t)
	c.draw_set_transform(origin+head*zoom,tilt*side,zoom)
	face(c,ink,pose*(3+sin(t*7)),0.85-pose,pose,maxf(0,1-absf(t-0.98)*6),t)
	c.draw_set_transform(origin,0,zoom)
	var hand := hip+Vector2(17,-2)
	hand = hand.lerp(Vector2(28,-52),pose)
	Art.line(c,[neck+Vector2(9,5),neck+Vector2(18,18),hand],ink.lightened(0.08),8)
	var egg := hand+Vector2(0,-12)
	var hatch := smoothstep(1.02,1.24,t)
	for i in 9:
		var ray := Vector2.RIGHT.rotated(i*TAU/9+t)
		c.draw_line(egg+ray*11,egg+ray*(11+7*pose),GOLD,1.4,true)
	if hatch<=0:
		c.draw_ellipse(egg,8,10.5,CREAM,true,-1,true)
	if hatch>0:
		var duck := egg+Vector2(-2,4-12*hatch)
		c.draw_ellipse(egg,6,5,GOLD,true,-1,true)
		var grin := smoothstep(1.46,1.59,t)
		duckling(c,duck,1-smoothstep(0.03,0.085,absf(t-1.29)),smoothstep(1.31,1.44,t),grin)
		star(c,duck+Vector2(-10,-2),3.7*maxf(0,1-absf(t-1.65)*10))
		var cap := egg+Vector2(7*hatch,-3-21*hatch)
		c.draw_ellipse(cap,7,7-hatch*3,Color(CREAM,1-hatch),true,-1,true)
		var shell := PackedVector2Array()
		for i in 7:
			shell.append(egg+Vector2(-8+i*16.0/6,1+2*(i%2)))
		for i in range(1,12):
			shell.append(egg+Vector2(8*cos(PI*i/12),1+9*sin(PI*i/12)))
		c.draw_colored_polygon(shell,CREAM)
	if t>0.85 and hatch<=0:
		for i in 3:
			c.draw_line(egg+Vector2(-7+i*5,1),egg+Vector2(-4+i*5,-2),Color("bf995a"),1.1,true)
	if t>1.27:
		var unit: float = s/c.scale.x
		c.draw_set_transform(origin+Vector2(0,-88)*unit,0,Vector2.ONE*unit*0.55)
		c.draw_rect(Rect2(-78,-17,156,24),DARK)
		c.draw_string(ThemeDB.fallback_font,Vector2(-78,1),"100% NATURAL",HORIZONTAL_ALIGNMENT_CENTER,156,17,GREEN)
	c.draw_set_transform(Vector2.ZERO)

static func frog(c,ink: Color,t: float,side: float):
	var zoom := Vector2(side,1)
	c.draw_set_transform(Vector2.ZERO,0,zoom)
	var down := smoothstep(0,0.38,t)*(1-smoothstep(2.22,2.63,t))
	var rep := down*(0.5-0.5*cos((t-0.38)*TAU/0.92))
	var span := 17+19*rep
	var hip := Vector2(-13*down,-27-8*down+17*rep)
	var neck := Vector2(17*down,-48+24*down+5*rep)
	var far := ink.darkened(0.24)
	var base := Vector2(0,-8*down)
	if down>0:
		Art.line(c,[base-Vector2(span,0),base+Vector2(span,0)],DARK,5)
		c.draw_line(base-Vector2(span,0),base+Vector2(span,0),GREEN,2)
		c.draw_rect(Rect2(-11,base.y-4,22,8),GREEN)
		c.draw_set_transform(base*zoom,0,Vector2.ONE*0.36)
		c.draw_string(ThemeDB.fallback_font,Vector2(-30,6),"FROG",HORIZONTAL_ALIGNMENT_CENTER,60,17,DARK)
		c.draw_set_transform(Vector2.ZERO,0,zoom)
	for d in [-1,1]:
		var col := far if d<0 else ink
		var knee := Vector2(12*d,-15).lerp(Vector2(-4-19*rep+4*d,-16+3*d),down)
		var foot := Vector2(13*d,-4).lerp(Vector2(-span,-9),down)
		Art.line(c,[hip,knee,foot],col,7)
		Art.line(c,[neck,neck+Vector2(14*d,13).lerp(Vector2(6*rep+3*d,8),down),Vector2(15*d,-30).lerp(Vector2(span,-9),down)],col,7)
	Art.line(c,[hip,neck],ink,10)
	for d in [-1,1]:
		var wheel := base+Vector2(d*span,0)
		if down>0:
			c.draw_circle(wheel,8*down,DARK,true,-1,true)
			c.draw_circle(wheel,5*down,GREEN,true,-1,true)
			for spoke in 4:
				c.draw_line(wheel,wheel+Vector2.RIGHT.rotated(d*rep*4+spoke*PI/2)*4*down,DARK,1.25,true)
	c.draw_set_transform((neck+Vector2(7*down,-8))*zoom,0,zoom)
	face(c,ink,rep*2,0,1,maxf(0,1-absf(t-1.76)*6),t)
	c.draw_set_transform(Vector2.ZERO)

var elapsed := 0.0
var torso: RigidBody2D
var foot := Vector2.ZERO
var duck_side := 1.0

func _physics_process(_dt):
	if elapsed<0.2 or not is_instance_valid(torso):
		return
	duck_side = 1.0 if torso.global_position.x<1210 else -1.0
	foot = torso.global_position+Vector2(duck_side*42,6)
	var query := PhysicsRayQueryParameters2D.create(foot+Vector2.UP*22,foot+Vector2.DOWN*32,1)
	var floor_hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not floor_hit.is_empty():
		foot.y = floor_hit.position.y

func mourn():
	var zoom := smoothstep(0.28,0.47,elapsed)
	draw_set_transform(to_local(foot),0,Vector2(duck_side,1)*zoom)
	for d in [-1,1]:
		Art.line(self,[Vector2(d*4,-1),Vector2(d*4-3,-1)],Color("ff8635"),2)
	draw_ellipse(Vector2(0,-7),9,6,GOLD,true,-1,true)
	draw_ellipse(Vector2(2,-7),5,3,Color("edac28"),true,-1,true)
	var up := smoothstep(0.5,0.85,elapsed)
	var head := Vector2(-4,-13-up*2)
	duckling(self,head,1-smoothstep(0.02,0.075,absf(elapsed-0.58)),up,0)
	var u := clampf((elapsed-0.85)/0.56,0,1)
	if u>0 and u<1:
		var drop := head+Vector2(-1+1.6*sin(u*PI),-1+16*u*u)
		var r := 2.45*smoothstep(0,0.28,u)*(1-smoothstep(0.89,1,u))
		draw_colored_polygon(PackedVector2Array([drop+Vector2(-r,0),drop+Vector2(0,-r*2),drop+Vector2(r,0)]),Color("46caff"))
		draw_circle(drop,r,Color("46caff"),true,-1,true)
		draw_circle(drop+Vector2(-0.4,-0.4)*r,r*0.34,Color.WHITE)

func _process(dt):
	elapsed += dt
	position.y -= (16+42*elapsed)*dt
	position.x += sin(elapsed*6)*dt*18
	queue_redraw()
	if elapsed>1.7:
		queue_free()

func _draw():
	modulate.a = 1-smoothstep(1.23,1.7,elapsed)
	for d in [-1,1]:
		for i in 3:
			var tip := Vector2(d*(25-4*i),-7+i*3+sin(elapsed*17)*7)
			Art.line(self,[Vector2(8*d,-6),tip],CREAM,4)
	hair(self,0,elapsed)
	draw_ellipse(Vector2(0,-24),11,3,GOLD,false,1.5,true)
	for i in 5:
		star(self,Vector2(16*sin(i*7),fmod(elapsed*60+i*13,57)),3)
	if elapsed>0.28 and is_instance_valid(torso):
		mourn()
