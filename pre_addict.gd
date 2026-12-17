extends RefCounted

const DARK := Color("20152c")
const LIME := Color("caff31")

static func face(c,p: Vector2,s: float,t: float,bulge: float,blink: bool,open: bool,boosted:=false):
	var twitch := exp(-48*pow(fmod(t,2.73)-1.4,2))*sin(t*60)
	for x in [0,9]:
		var eye := p+Vector2(x,-1+(twitch*1.6 if x==0 else 0.0))*s
		if blink:
			c.draw_line(eye-Vector2.RIGHT*4*s,eye+Vector2.RIGHT*4*s,DARK,2*s,true)
		else:
			c.draw_circle(eye,(5.3+bulge)*s,DARK,true,-1,true)
			c.draw_circle(eye,(4.2+bulge)*s,Color.WHITE,true,-1,true)
			var edge := -1.0 if x==0 else 1.0
			var vessel := eye+Vector2(edge*(4+bulge),0)*s
			c.draw_polyline(PackedVector2Array([vessel,vessel+Vector2(-edge,-0.65)*s,vessel+Vector2(-1.6*edge,0.2)*s]),Color("ff6982"),0.48*s,true)
			if not boosted:
				var pupil := eye+Vector2(sin(t*43+x),cos(t*51))*s
				c.draw_circle(pupil,(1.5-bulge*0.35)*s,DARK,true,-1,true)
				c.draw_circle(pupil+Vector2(-0.38,-0.43)*s,0.43*s,Color.WHITE)
	for i in 7:
		c.draw_circle(p+Vector2(i*1.9-2,6+sin(i*4))*s,(2.3+0.65*cos(i*3))*s,Color.WHITE,true,-1,true)
	for i in 3:
		var u := fmod(t*1.2+i*0.6,2.0)
		if u<1:
			c.draw_circle(p+Vector2(i*5-2+sin(u*5),7+13*u*u)*s,(1.15-u)*s,Color.WHITE,true,-1,true)
	c.draw_ellipse(p+Vector2(4,6)*s,4*s,(3.5 if open else 1.3)*s,DARK,true,-1,true)
	if open:
		c.draw_ellipse(p+Vector2(4,7.8)*s,2.45*s,1.1*s,Color("ec5777"),true,-1,true)
	if not open and fmod(t,3.8)>2.95:
		for i in 4:
			c.draw_rect(Rect2(p+Vector2(0.7+i*1.75+sin(t*34)*0.45,5)*s,Vector2(1.35,2)*s),Color.WHITE)
	if boosted:
		c.draw_polyline(PackedVector2Array([p+Vector2(-6,-5)*s,p+Vector2(-3,-8)*s,p+Vector2(1,-10)*s]),Color("ff385b"),2*s,true)
	c.draw_polyline(PackedVector2Array([p+Vector2(-9,-2)*s,p+Vector2(-6,-5)*s,p+Vector2(-8,-9)*s]),Color("ff385b"),1.4*s,true)
	if fmod(t,1.3)<0.24:
		for side in [-1,1]:
			var q := p+Vector2(side*13,-11)*s
			c.draw_polyline(PackedVector2Array([q,q+Vector2(side*4,-5)*s,q+Vector2(side*1,-5)*s,q+Vector2(side*5,-10)*s]),LIME,2*s,true)

static func cloud(c,p: Vector2,s: float,t: float,burst:=false):
	if t<0 or t>1:
		return
	for i in 16:
		var dir := Vector2.from_angle(i*2.4 if burst else sin(i*8)*0.55)
		var dist: float = (1-pow(1-t,3))*(12+i%6*5)
		var point := p+(dir*dist+Vector2.DOWN*10*t*t)*s
		c.draw_circle(point,(2+i%4+t*4)*(2 if burst else 1)*s,Color(1,1,1,0.84*(1-t)),true,-1,true)

static func limb(c,a,b,col,s):
	c.draw_line(a*s,b*s,col,7*s,true)
	c.draw_circle(b*s,4.6*s,col,true,-1,true)

static func routine(c,origin: Vector2,s: float,ink: Color,t: float,side: float,win: bool,shake: float):
	c.draw_set_transform(origin,0,Vector2(side,1)/c.scale.x)
	var lift := smoothstep(0.1,0.4,t)*(1-smoothstep(0.56,0.73,t))
	var cough := 0.0 if win else smoothstep(0.76,0.87,t)*(1-smoothstep(0.89,1.24,t))
	var panic := smoothstep(0.64,0.98,t)*(1-smoothstep(1.0,1.12,t)) if win else 0.0
	var thumb := smoothstep(1.36,1.54,t) if win else 0.0
	var jitter := Vector2(sin(t*90),cos(t*72))*(panic*6+thumb)*shake
	var hip := Vector2(0,-27)
	var neck := Vector2(-4*lift+13*cough,-48+10*cough)+jitter
	var head := neck+Vector2(2*cough,-7)
	var hand := Vector2(19,-28).lerp(head+Vector2(20,5),lift).lerp(Vector2(24,-48),thumb)+jitter
	var visible_body := not win or t<1.01 or t>1.36
	if visible_body:
		for sign_x in [-1,1]:
			limb(c,hip,Vector2(12*sign_x,-4),ink if sign_x>0 else ink.darkened(0.25),s)
		limb(c,neck,Vector2(-13-6*cough,-29),ink.darkened(0.25),s)
		c.draw_line(hip*s,neck*s,ink,9*s,true)
		c.draw_circle(hip*s,5*s,ink,true,-1,true)
		c.draw_circle(head*s,11.5*s,ink,true,-1,true)
		face(c,head*s,s,0.5 if t>0.4 and t<0.7 else t,panic*1.7,cough>0.5,lift>0.7 or cough>0.2)
		if win and t<0.56:
			var center: Vector2 = origin+Vector2(-23*side,-27)*s/c.scale.x
			preload("res://pre_tub.gd").draw(c,center,26*s,t>0.08,false)
			c.draw_set_transform(origin,0,Vector2(side,1)/c.scale.x)
			c.draw_circle(Vector2(-10,-19)*s,4.2*s,DARK,true,-1,true)
			c.draw_circle(Vector2(-10,-19)*s,3.4*s,ink.darkened(0.25),true,-1,true)
		var elbow := neck.lerp(hand,0.5)+Vector2(6,7)
		limb(c,neck+Vector2.DOWN*5,elbow,ink,s)
		limb(c,elbow,hand,ink,s)
		if thumb>0:
			var tip := hand+Vector2(-2,-9*thumb)
			c.draw_line(hand*s,tip*s,ink,4*s,true)
			c.draw_circle(tip*s,2*s,ink,true,-1,true)
		if t<0.56:
			var cup := hand+Vector2(10-22*lift,2)
			c.draw_line(hand*s,cup*s,DARK,2*s,true)
			c.draw_circle((cup+Vector2.UP*2)*s,3.0*s,Color.WHITE,true,-1,true)
			c.draw_rect(Rect2((cup-Vector2(5,1))*s,Vector2(10,5)*s),Color("ec201b"))
	if win:
		if t>0.08 and t<0.92:
			var u := t-0.08
			var lid := Vector2(-23-44*u,-38-158*u+242*u*u)
			c.draw_set_transform(origin+lid*Vector2(side,1)*s/c.scale.x,side*u*10,Vector2.ONE*s/c.scale.x)
			preload("res://pre_tub.gd").lid(c)
			c.draw_set_transform(origin,0,Vector2(side,1)/c.scale.x)
		cloud(c,Vector2(0,-40)*s,s,(t-1.0)*2.1,true)
		if not visible_body:
			for x in [-5,5]:
				c.draw_circle(Vector2(x,-53)*s,4.5*s,Color.WHITE,true,-1,true)
				c.draw_circle(Vector2(x,-53)*s,s,DARK,true,-1,true)
	else:
		cloud(c,(head+Vector2(9,6))*s,s,(t-0.8)*1.6)
	c.draw_set_transform(Vector2.ZERO)
