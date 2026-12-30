extends Node2D

const DARK := Color("191628")
const RED := Color("ff3749")
const STEEL := Color("9eb1ce")
const CHALK := Color("fff9ee")
const Art = preload("res://old_school.gd")

static func beard(c,p: Vector2,sway: float):
	var tip := p+Vector2(2+sway,10)
	var shape := PackedVector2Array([p+Vector2(-11,-6),p+Vector2(-6,-1),p+Vector2(5,-2),p+Vector2(11,-1),p+Vector2(10,6),tip+Vector2(5,1),tip+Vector2(3,-1),tip+Vector2(0,2),tip+Vector2(-2,0),tip+Vector2(-6,1),tip+Vector2(-7,-2),p+Vector2(-10,5)])
	c.draw_colored_polygon(shape,DARK)
	shape.append(shape[0])
	c.draw_polyline(shape,DARK,0.8,true)
	for d in [-1,1]:
		var root := p+Vector2(4+4*d,3)
		Art.line(c,[root,root+Vector2(sway*0.4-d,2),tip+Vector2(2+d*2,-2)],Color("373044"),1)
	Art.line(c,[p+Vector2(-7,1),tip+Vector2(-5,-4),tip+Vector2(-2,-3)],Color("43394b"),1.5)
	c.draw_line(p+Vector2(2,1),p+Vector2(7,1),Color("995445"),1.3,true)

static func face(c,p: Vector2,ink: Color,sway: float,strain: float,pull := false,glance := 0.0):
	c.draw_circle(p,11.5,ink.lerp(Color("9e43ac") if pull else RED,strain),true,-1,true)
	for x in [1,7]:
		var eye := p+Vector2(x+glance,-1+1.5*glance)
		var opening := maxf(0.4,1.9-strain-0.8*glance)
		c.draw_ellipse(eye,2.0,opening,CHALK,true,-1,true)
		var pupil := eye+Vector2(0.55,0.42*glance)
		c.draw_ellipse(pupil,1.05,opening*0.72,DARK,true,-1,true)
		if opening>1.3:
			c.draw_circle(pupil+Vector2(-0.32,-0.42),0.38,CHALK)
		var arch := (1.0 if x==1 else -1.0)*(0.65*glance+0.5*strain)
		c.draw_line(p+Vector2(x-2,-4-arch),p+Vector2(x+2,-4+arch),DARK,1.25,true)
	var v := p+Vector2(-6,-6)
	for i in 3:
		var ray := Vector2.RIGHT.rotated(i*TAU/3)
		Art.line(c,[v+ray,v+ray*(1.6+strain*2),v+ray*(1.7+strain*2)+ray.orthogonal()],Color("ac2846"),0.7+strain)
	beard(c,p+Vector2(0,5),sway)
	if glance>0:
		c.draw_arc(p+Vector2(5,8),2.3,PI,TAU,10,Color("d6937d"),glance*1.25,true)

static func wrist_wrap(c,hand: Vector2,arm: Vector2,trail: Vector2,s := 1.0):
	var wrist := hand+hand.direction_to(arm)*5*s
	var cross := hand.direction_to(arm).orthogonal()*3.5*s
	Art.line(c,[wrist,wrist+trail*0.7+Vector2(1,2)*s,wrist+trail*1.37],DARK,2.4*s)
	Art.line(c,[wrist-cross,wrist+cross],DARK,5*s)
	c.draw_line(wrist-cross,wrist+cross,RED,1.6*s,true)
	c.draw_circle(hand,4*s,CHALK,true,-1,true)
	for i in 5:
		var dust := wrist+cross*sin(i*4.3)+arm.direction_to(hand)*s*(i-1)
		c.draw_circle(dust,(0.45+0.12*(i%3))*s,Color(CHALK,0.72),true,-1,true)

static func powder(c,p: Vector2,u: float,r: float):
	if u<0 or u>=1:
		return
	for i in 24:
		var dir := Vector2.RIGHT.rotated(i*2.4)
		var center := p+dir*r*(0.25+0.75*sqrt(u))*(0.4+i%5*0.15)-Vector2.DOWN*r*u*0.65
		c.draw_circle(center,(1-u)*(r*0.24+i%5),Color(CHALK,0.8*(1-u)),true,-1,true)

static func lights(c,p: Vector2,t: float,passed: bool):
	if t<0:
		return
	Art.line(c,[p+Vector2.LEFT*12,p+Vector2.RIGHT*12],DARK,12)
	for i in 3:
		var at := p+Vector2((i-1)*11,0)
		var col := CHALK if passed else RED
		c.draw_circle(at,4.2,col if t>=(0.065 if passed else 0.17)*i else Color("484258"),true,-1,true)

static func chair(c,p: Vector2,open: float):
	var back := p+Vector2(-15,-18*open-2)
	var front := p+Vector2(10,-18*open-2)
	for d in [-1,1]:
		Art.line(c,[back if d<0 else front,p+Vector2(-d*11,-2)],STEEL,2.5)
	Art.line(c,[back,back+Vector2(-6,-22*open)],STEEL,3)
	Art.line(c,[back+Vector2(-5,-14*open),back+Vector2(-6,-22*open)],RED,5)
	Art.line(c,[back,front],RED,4)

static func rest(c,t: float,side: float,ink: Color,watch_ego := false):
	var zoom := Vector2(side,1)
	c.draw_set_transform(Vector2.ZERO,0,zoom)
	var sit := smoothstep(0.08,0.48,t)
	var cycle := fmod(t,5)
	var tap := 1-smoothstep(0,0.086,minf(absf(cycle-0.85),absf(cycle-1.08)))
	var check := smoothstep(1.25,1.57,cycle)*(1-smoothstep(2.12,2.46,cycle))
	var sigh := smoothstep(2.03,2.23,cycle)*(1-smoothstep(2.42,2.88,cycle))
	var hip := Vector2(-4*sit,-27+4*sit)
	var neck := hip+Vector2(-3*sit+3*sigh,-21+3*sigh)
	var far := ink.darkened(0.24)
	chair(c,Vector2.ZERO,smoothstep(0,0.22,t))
	for d in [-1,1]:
		var foot := Vector2(12*d+sit*(13-6*d),-4)
		Art.line(c,[hip,hip.lerp(foot,0.5).lerp(foot+Vector2(-2,-17),sit),foot],far if d<0 else ink,8)
	var phone := neck+Vector2(29,1+14*check)
	Art.line(c,[neck,neck+Vector2(15,13),phone],far,8)
	Art.line(c,[phone+Vector2.UP*9,phone],DARK,8)
	c.draw_rect(Rect2(phone-Vector2(3,10),Vector2(6,11)),STEEL)
	c.draw_line(phone+Vector2(-2,-8),phone+Vector2(-2,0),Color.WHITE,1.4)
	wrist_wrap(c,phone,neck+Vector2(15,13),Vector2(1,8))
	Art.line(c,[hip,neck],ink,14)
	c.draw_circle(hip+Vector2(5,-8),11,ink,true,-1,true)
	var shake := 0.0
	if watch_ego:
		var u := clampf((t-0.7)/0.82,0,1)
		shake = 4*sin(TAU*u)*sin(PI*u)
	face(c,neck+Vector2(2+shake+sin(t*22)*check*2,-8+check*2),ink,check*sin(t*22)*2-shake,0,false,check)
	var elbow := neck+Vector2(-6,15)
	if sigh>0:
		for i in 3:
			var puff := neck+Vector2(13+(cycle-2)*15,2+i*3)
			c.draw_line(puff,puff+Vector2(5,1),Color(CHALK,sigh*0.7),1.3,true)
	var hand := phone+Vector2(-9+6*tap,-4+2*sin(t*10))
	hand = hand.lerp(neck+Vector2(13,6),check)
	Art.line(c,[neck+Vector2(-4,7),elbow,hand],ink.lightened(0.12),7)
	wrist_wrap(c,hand,elbow,Vector2(-3,9))
	var watch := hand+hand.direction_to(elbow)*7
	c.draw_circle(watch,3.8,DARK,true,-1,true)
	c.draw_circle(watch,2.5,CHALK,true,-1,true)
	c.draw_line(watch,watch+Vector2(1,-2),DARK,1)
	if t>0.45:
		var seconds := maxi(0,899-int(t-0.45))
		c.draw_set_transform(Vector2(0,-77),0,Vector2.ONE*0.5)
		c.draw_rect(Rect2(-60,-16,120,23),DARK)
		c.draw_string(ThemeDB.fallback_font,Vector2(-60,1),"REST: %02d:%02d" %[floori(seconds/60.0),seconds%60],HORIZONTAL_ALIGNMENT_CENTER,120,16,CHALK)
	c.draw_set_transform(Vector2.ZERO)

static func win(c,origin: Vector2,s: float,ink: Color,t: float,side: float):
	c.draw_set_transform(origin,0,Vector2(side,1)*s/c.scale.x)
	var bend := smoothstep(0.36,0.65,t)*(1-smoothstep(1.23,1.45,t))
	var pull := smoothstep(0.68,1.12,t)*(1-smoothstep(1.21,1.32,t))
	var cheer := smoothstep(1.29,1.52,t)
	var hip := Vector2(0,-27+10*bend-3*pull)
	var neck := hip+Vector2(0,-21+8*bend-3*pull)
	var bar := -12-2*pull
	var middle := bar-13*pull
	for d in [-1,1]:
		Art.line(c,[hip,Vector2(24*d,-16),Vector2(30*d,-4)],ink,8)
	Art.line(c,[hip,neck],ink,15)
	c.draw_circle(hip+Vector2.UP*7,11,ink,true,-1,true)
	face(c,neck+Vector2(0,-9),ink,sin(t*97)*pull*2,pull,true)
	Art.line(c,[Vector2(-47,bar),Vector2(-30,bar),Vector2(-20,bar-9*pull),Vector2(-9,middle),Vector2(9,middle),Vector2(20,bar-9*pull),Vector2(30,bar),Vector2(47,bar)],STEEL,3)
	for d in [-1,1]:
		for i in 5:
			var p := Vector2(d*(31+i*4),bar)
			var h := Vector2.UP*(10-0.6*i)
			Art.line(c,[p-h,p+h],DARK,5.2)
			Art.line(c,[p-h,p+h],RED if i<4 else STEEL,3)
		var grip := Vector2(d*(13-10*smoothstep(0,0.23,t)),-30)
		grip = grip.lerp(Vector2(d*9,middle),smoothstep(0.28,0.64,t)).lerp(Vector2(d*21,-65),cheer)
		var shoulder := neck+Vector2(d*8,6)
		var elbow := shoulder.lerp(grip,0.5)+Vector2(d*(9-6*bend),3)
		Art.line(c,[shoulder,elbow,grip],ink.lightened(0.12),7)
		wrist_wrap(c,grip,elbow,Vector2(d*5,7))
	powder(c,Vector2(0,-36),(t-0.21)/0.49,46)
	lights(c,Vector2(0,-81),t-1.18,true)
	if t>1.33:
		var pop := smoothstep(1.33,1.51,t)
		var unit: float = s/c.scale.x
		c.draw_set_transform(origin+Vector2(0,-89-4*pop)*unit,0,Vector2.ONE*unit*0.52)
		c.draw_string(ThemeDB.fallback_font,Vector2(-62,0),"+2.5 KG PR",HORIZONTAL_ALIGNMENT_CENTER,124,16,Color("ffdc6b"))
	c.draw_set_transform(Vector2.ZERO)

var torso: RigidBody2D
var impact := -1.0

func setup(doll,fighter,body):
	torso = body
	doll.add_child(self)
	z_index = 3
	for limb in doll.get_children():
		if limb is RigidBody2D:
			limb.contact_monitor = true
			limb.max_contacts_reported = 1
			limb.body_entered.connect(on_landing,CONNECT_ONE_SHOT)
	for d in [-1,0,1]:
		var prop := RigidBody2D.new()
		prop.collision_layer = 0
		prop.collision_mask = 1
		prop.position = Vector2(d*16,-31 if d else -48)
		prop.linear_velocity = fighter.velocity*0.35+Vector2(d*150 if d else fighter.facing*80,-210 if d else -290)
		prop.angular_velocity = 10*d if d else 6
		var hit := CollisionShape2D.new()
		hit.shape = CircleShape2D.new()
		hit.shape.radius = 4 if d else 9
		prop.add_child(hit)
		doll.add_child(prop)
		prop.draw.connect(draw_prop.bind(prop,d))
		prop.queue_redraw()
		if d:
			var tween := prop.create_tween()
			tween.tween_method(unroll.bind(prop),0.0,1.0,0.36)

func on_landing(_body):
	if impact<0:
		impact = 0.0

func unroll(u: float,prop):
	prop.set_meta("length",u)
	prop.queue_redraw()

func draw_prop(prop,d: int):
	if not d:
		beard(prop,Vector2(0,-3),0)
		return
	var u: float = prop.get_meta("length",0.0)
	var points := [Vector2.ZERO,Vector2(6,4)*u,Vector2(13,-3)*u,Vector2(20,1)*u]
	Art.line(prop,points,DARK,6)
	Art.line(prop,points,RED,2)

func _process(dt):
	if impact>=0 and impact<1.94:
		impact += dt
		queue_redraw()

func _draw():
	if impact<0 or impact>=1.94:
		return
	powder(self,torso.position,impact/0.55,49)
	lights(self,torso.position+Vector2.UP*37,impact-0.54,false)
	if impact>1.14:
		draw_set_transform(torso.position+Vector2.UP*23,0,Vector2.ONE*0.5)
		draw_string(ThemeDB.fallback_font,Vector2(-45,0),"NO LIFT",HORIZONTAL_ALIGNMENT_CENTER,90,16,CHALK)
