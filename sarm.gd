extends RefCounted

const Gear = preload("res://accessory.gd")
const DARK := Color("191529")

const DURATION := 6.0
const DROP := 3.64
const BEATS := 1.08
const LAUNCH := DROP+0.9
const EAR := Vector2(-10,0.3)

static func window(t: float,a: float,b: float,c: float,d: float) -> float:
	return smoothstep(a,b,t)*(1-smoothstep(c,d,t))

static func bass(t: float) -> float:
	return pow(sin(clampf((t-DROP)/BEATS,0,1)*PI*3),4)

const TAP_START := 2.13
const TAP_LENGTH := 0.58

static func taps(t: float) -> float:
	return pow(sin(clampf((t-TAP_START)/TAP_LENGTH,0,1)*TAU),4)

# Relative to the head. The hand tracks the stem until the launch.
static func bud_position(t: float,launch: bool) -> Vector2:
	if launch and t>=LAUNCH:
		var u := clampf((t-LAUNCH)/0.48,0,1)
		var arc := Vector2(-21*u,-22*sin(PI*u)+6*u)
		return EAR+arc*(1-smoothstep(5.59,5.84,t))
	var shake := window(t,1.02,1.15,1.52,1.66)
	var p := Vector2(-26,4+shake*sin(38*t)*(2+6*smoothstep(1.02,1.5,t)))
	p = p.lerp(Vector2(-20,5),window(t,1.58,1.75,2,2.14))
	p = p.lerp(Vector2(-19+6*taps(t),-5),window(t,1.98,2.15,2.71,2.88))
	return EAR.lerp(p,window(t,0.55,0.85,3.18,3.52))

const CHARGE_COLORS := [Color("ff3855"),Color("ff892a"),Color("ffdb38"),Color("55f480")]
const FULL := 2.86

static func charge(t: float) -> int:
	# The two peaks of taps() occur a quarter and three quarters through the cycle.
	if t>=FULL: return 4
	if t>=TAP_START+TAP_LENGTH*0.75: return 3
	if t>=TAP_START+TAP_LENGTH*0.25: return 2
	return 1

static func battery(c,t: float,side: float):
	if t<0.08 or t>3.61:
		return
	var count := charge(t)
	var u := clampf((t-FULL)/0.42,0,1)
	var p := Vector2(0,-4*sin(PI*u)*(1-u*0.65))
	# One continuous outline per layer avoids seams at the corners.
	c.draw_rect(Rect2(p+Vector2(12,-3),Vector2(4,6)),DARK)
	c.draw_rect(Rect2(p+Vector2(12,-2),Vector2(3,4)),Color.WHITE)
	for layer in 3:
		var col := Color.WHITE if layer==1 else DARK
		var outline := PackedVector2Array()
		for i in 4:
			var corner := Vector2(10 if i in [0,3] else -10,3 if i<2 else -3)
			for j in 5:
				outline.append(p+corner+Vector2.from_angle((i+j/4.0)*PI/2)*(4-layer*1.35))
		c.draw_colored_polygon(outline,col)
	var color: Color = CHARGE_COLORS[count-1]
	if count==1 and sin(t*15)<-0.2:
		color = Color("93263e")
	for i in 4:
		c.draw_rect(Rect2(p+Vector2(-9.5+i*5,-3),Vector2(4,6)),color if i<count else Color("423b55"))
	if count==4:
		var bolt := PackedVector2Array()
		for v in [Vector2(1,-8),Vector2(-5,1),Vector2(-1,1),Vector2(-3,8),Vector2(5,-2),Vector2(1,-2)]:
			bolt.append(p+Vector2(1-side*23,0)+v)
		c.draw_colored_polygon(bolt,Color("ffcf27"))
		bolt.append(bolt[0])
		c.draw_polyline(bolt,DARK,1.1,true)

static func reaction(c,t: float,ink: Color,launch: bool):
	var panic := window(t,0.08,0.19,0.5,0.84)
	var blow := window(t,1.61,1.73,1.99,2.1)
	var enjoy := window(t,2.98,3.14,4.53 if launch else 5.37,4.61 if launch else 5.81)
	var caught := launch and t>=LAUNCH and t<5.68
	var gaze := 4.4-8.6*window(t,0.34,0.62,3.27,3.6)
	if caught:
		gaze = -4+8*window(t,5.07,5.16,5.39,5.49)
	var surprise := maxf(panic,window(t,2.69,2.8,2.94,3.08))
	if caught: surprise = 0.9
	for d in [-1,1]:
		var eye := Vector2(gaze+d*2.9,-0.6)
		if (t>DROP and enjoy>0.6) or taps(t)>0.42:
			c.draw_arc(eye,1.9,0,PI,10,DARK,1.25,true)
		else:
			c.draw_ellipse(eye,2.35+0.56*surprise,2.5+surprise,Color.WHITE,true,-1,true)
			var pupil := eye+Vector2(gaze*0.17,-1 if caught and t<4.96 else 0.35)
			c.draw_circle(pupil,1.32-0.55*surprise,DARK,true,-1,true)
			c.draw_circle(pupil+Vector2(-0.3,-0.36),0.34,Color.WHITE)
			var brow := eye+Vector2(0,-2.8-surprise)
			c.draw_line(brow+Vector2(-2,0.52*d),brow+Vector2(2,-0.52*d),DARK,1.25,true)
	if panic>0:
		var sweat := Vector2(-6,-3+12*t)
		c.draw_ellipse(sweat,2.2*panic,3*panic,DARK,true,-1,true)
		c.draw_ellipse(sweat,1.7*panic,2.5*panic,Color("98e6ff"),true,-1,true)
		c.draw_circle(sweat+Vector2(-0.45,0.6),0.64*panic,Color.WHITE,true,-1,true)
	if blow>0:
		c.draw_circle(Vector2(1,4),4*blow,ink.lightened(0.23),true,-1,true)
		c.draw_circle(Vector2(-8,5),2.1*blow,DARK,true,-1,true)
		for i in 3:
			var start := Vector2(-10,5)+Vector2.LEFT*fmod(t*32+i,3)
			c.draw_line(start,start+Vector2(-4,(i-1)*2)*blow,Color.WHITE,1,true)
	elif caught and t>5.09:
		c.draw_line(Vector2(gaze-2,5),Vector2(gaze+2,5),DARK,1.4,true)
	elif surprise>0.6:
		c.draw_ellipse(Vector2(gaze,5),1.6,2.1,DARK,true,-1,true)
	else:
		var mouth := Vector2(gaze,5)
		var smile := PackedVector2Array()
		for i in 9:
			var u := i/8.0
			smile.append(mouth+Vector2(-2.6+5.6*u,1.8*enjoy*sin(PI*u)-u*(0.5+enjoy)))
		c.draw_polyline(smile,DARK,1.45,true)

static func repair(c,origin: Vector2,ink: Color,t: float,side: float,launch: bool):
	var zoom := Vector2(side,1)
	var shade := ink.darkened(0.26)
	var beat := bass(t)
	var tap := taps(t)
	var lean := -4*window(t,0.44,0.91,2.04,2.3)+beat*4
	var hip := Vector2(0,-27+beat*2)
	var neck := hip+Vector2(lean,-21+beat*2)
	var head := neck+Vector2(2*tap,-8+beat*2)
	var bud := bud_position(t,launch)
	var hand := neck+Vector2(-14,18)
	hand = hand.lerp(head+bud+Vector2(0,7),window(t,0.3,0.55,3.52,3.76))
	if launch and t>=LAUNCH:
		var grip := Vector2(-31,13).lerp(bud+Vector2(0,7),smoothstep(4.99,5.02,t))
		hand = hand.lerp(head+grip,window(t,4.67,5.02,5.84,6))
	c.draw_set_transform(origin,0,zoom)
	c.draw_ellipse(Vector2.ZERO,23,4,Color(0,0,0,0.3))
	for d in [-1,1]:
		arm(c,hip,Vector2(d*7+3,-16),Vector2(d*12,-4),shade if d<0 else ink,1)
	arm(c,neck,neck.lerp(hand,0.5)+Vector2(-7,6),hand,shade,1)
	c.draw_line(hip,neck,ink,9,true)
	c.draw_circle(hip,4.5,ink,true,-1,true)
	arm(c,neck,neck+Vector2(13,9),neck+Vector2(16+beat*5,18-beat*12),ink,1)
	c.draw_circle(head,11.5,ink,true,-1,true)
	c.draw_set_transform(origin+head*zoom,0,zoom)
	Gear.draw_sarm(c,1,false,t,2.8*bass(t-0.08)-3*beat,beat*2,tap*0.65)
	reaction(c,t,ink,launch)
	c.draw_set_transform(origin+(head+Vector2(-33,-25))*zoom,0,Vector2.ONE)
	battery(c,t,side)
	c.draw_set_transform(origin+head*zoom,0,zoom)
	if t>=DROP and (not launch or t<LAUNCH):
		notes(c,1,t-DROP)
	if tap>0.35:
		for i in 3:
			var ray := Vector2.LEFT.rotated((i-1)*0.63)
			c.draw_line(bud+ray*6,bud+ray*(6+5*tap),Color("ffdc52"),1.4,true)
	var rotation := TAU*clampf((t-LAUNCH)/0.48,0,1) if launch else 0.0
	c.draw_set_transform(origin+(head+bud-EAR.rotated(rotation))*zoom,side*rotation,zoom)
	Gear.draw_sarm(c,1,true)
	c.draw_set_transform(Vector2.ZERO)

static func notes(c,s: float,t: float):
	for i in 2:
		var u := fmod(t+0.38*i,2.4)
		if u>=1:
			continue
		var col := Color("70f5f0" if i==0 else "ffcf55")
		col.a = sin(PI*u)
		var base := Vector2(-17-10*u+sin(u*6)*2,1-u*23)*s
		c.draw_ellipse(base,2.2*s,1.65*s,col,true,-1,true)
		var top := base+Vector2(1.6,-7)*s
		c.draw_polyline(PackedVector2Array([base+Vector2.RIGHT*s,top,top+Vector2(3,1.5)*s]),col,1.5*s,true)

static func arm(c,a,b,d,col,s):
	c.draw_line(a*s,b*s,col,6.6*s,true)
	c.draw_line(b*s,d*s,col,6.6*s,true)
	c.draw_circle(b*s,3.3*s,col,true,-1,true)
	c.draw_circle(d*s,4.6*s,col,true,-1,true)

# Pose coordinates are relative to the feet. A separate pose keeps the
# celebration independent of held items, knockback and the last input.
static func mirror(c,origin: Vector2,s: float,ink: Color,t: float,side: float):
	var shade := ink.darkened(0.28)
	var reach := smoothstep(0,0.17,t)*(1-smoothstep(1.63,1.8,t))
	var pull := smoothstep(0.17,0.37,t)*(1-smoothstep(1.40,1.63,t))
	var fluff := smoothstep(0.17,0.42,t)*(1-smoothstep(0.52,0.73,t))
	var flex := smoothstep(0.52,0.78,t)*(1-smoothstep(1.36,1.63,t))
	var pump := smoothstep(0.8,0.96,t)*(1-smoothstep(1.27,1.39,t))
	var unit: float = s/c.scale.x
	var head := Vector2(3*flex,-55+2*flex)
	var neck := Vector2(0,-47)
	var hip := Vector2(0,-27)
	var ear := head+Vector2(-10,1)
	var bud := ear+Vector2(-13,15)*pull
	var hand := Vector2(-14,-28).lerp(bud+Vector2(-2,3),reach)
	var elbow := neck+Vector2(18+20*flex,11-2*flex-23*fluff)
	var fist := Vector2(14,-28).lerp(Vector2(32,-62),flex)
	fist = fist.lerp(head+Vector2(6-15*smoothstep(0.35,0.56,t),-19),fluff)
	c.draw_set_transform(origin,0,Vector2(side,1)/c.scale.x)
	arm(c,hip,Vector2(-6,-15),Vector2(-13,-4),shade,s)
	arm(c,hip,Vector2(10,-16),Vector2(14,-4),ink,s)
	arm(c,neck,Vector2(-18,-31-9*reach),hand,shade,s)
	c.draw_line(hip*s,neck*s,ink,9*s,true)
	c.draw_circle(hip*s,4.5*s,ink,true,-1,true)
	c.draw_circle(head*s,11.5*s,ink,true,-1,true)
	c.draw_set_transform(origin+Vector2(head.x*side,head.y)*unit,0,Vector2(side,1)/c.scale.x)
	Gear.draw_sarm(c,s,false,t,-5*fluff,fluff*3*sin(t*16))
	c.draw_set_transform(origin,0,Vector2(side,1)/c.scale.x)
	arm(c,neck,elbow,fist,ink,s)
	for x in [2,7]:
		c.draw_ellipse((head+Vector2(x+flex,-1+flex*3))*s,1.75*s,2.7*s,Color.WHITE,true,-1,true)
	c.draw_set_transform(origin+Vector2(head.x*side,head.y)*unit,0,Vector2(side,1)/c.scale.x)
	Gear.expression(c,Gear.SARM,0,Vector2(flex,flex*3),s)
	c.draw_set_transform(origin,0,Vector2(side,1)/c.scale.x)
	var muscle := neck.lerp(elbow,0.69)+Vector2(0,-pump*5)
	c.draw_circle(muscle*s,(3.4+9*pump)*s,ink,true,-1,true)
	if pump>0.15:
		c.draw_arc(muscle*s,(2+8*pump)*s,3.6,5.3,14,shade,1.4*s,true)
	if t>1.3 and t<1.53:
		for i in 4:
			var v := Vector2.from_angle(PI*i/4-PI*0.55)
			c.draw_line((muscle+v*10)*s,(muscle+v*15)*s,Color("ffcf55"),1.7*s,true)
	var offset := bud-Vector2(-10,0.3)
	c.draw_set_transform(origin+Vector2(offset.x*side,offset.y)*unit,0,Vector2(side,1)/c.scale.x)
	Gear.draw_sarm(c,s,true)
	c.draw_set_transform(Vector2.ZERO)
