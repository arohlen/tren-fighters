extends RefCounted

const DARK := Color("211931")
const ICE := Color("bddef5")
const PINK := Color("ff3265")
const WHITE := Color("fffdf7")

static func path(c,points: Array,color: Color,w: float):
	for i in range(1,points.size()):
		c.draw_line(points[i-1],points[i],color,w,true)
	for p in points:
		c.draw_circle(p,w/2,color,true,-1,true)

static func cap(c,y := 0.0,turn := 0.0):
	var brim := Vector2(lerpf(-11,11,turn),-7+y)
	var tip := brim+Vector2(lerpf(-10,10,turn),-2)
	path(c,[brim,tip],DARK,5)
	path(c,[brim,tip],WHITE,2.4)
	var center := Vector2(0,-7+y)
	c.draw_circle(center+Vector2(0,-11),2,DARK,true,-1,true)
	c.draw_arc(center,6,PI,TAU,32,DARK,14,true)
	c.draw_arc(center,6,PI,TAU,32,WHITE,11,true)
	c.draw_arc(center,6,PI,PI*1.45,16,ICE,10,true)
	c.draw_line(center+Vector2(-12,0),center+Vector2(12,0),DARK,2,true)
	var strap := center+Vector2(6-15*turn,0)
	c.draw_arc(strap,3,PI,TAU,14,DARK,3,true)
	for i in 3:
		c.draw_circle(strap+Vector2(i*2-2,-0.5),0.55,ICE)
	c.draw_line(center+Vector2(-4,-10),center+Vector2(-6,-2),Color("99afca"),0.85,true)
	for d in [-1,1]:
		c.draw_circle(center+Vector2(d*7,-5.7),0.85,Color("748aab"),true,-1,true)
	c.draw_circle(center+Vector2(0,-11.8),1.15,ICE,true,-1,true)

static func face(c,ink: Color,jaw: float,bounce: float,turn := 0.0,kiss := false,boost := false):
	var chin := Vector2(8+2*jaw,7+5*jaw)
	var outline := [Vector2(-6,4),Vector2(-2,8),chin,Vector2(11,2)]
	if jaw>0:
		c.draw_colored_polygon(PackedVector2Array(outline),ink)
		path(c,outline,Color(DARK,jaw),1.35)
	for x in [2,8]:
		var y := -1.0 if x==2 else -1.6
		c.draw_ellipse(Vector2(x,y+1),2.1,2.6-jaw*1.3,Color.GREEN_YELLOW if boost else WHITE,true,-1,true)
		var pupil := Vector2(x+0.65,y+1.15+0.75*(1-jaw))
		c.draw_ellipse(pupil,1.13,1.45-0.55*jaw,DARK,true,-1,true)
		c.draw_circle(pupil+Vector2(-0.32,-0.31),0.39,WHITE)
		c.draw_line(Vector2(x-2.2,y-1),Vector2(x+2,y-1.6 if x==8 else y),DARK,1.35,true)
	if kiss:
		c.draw_circle(Vector2(10,5),2,PINK)
	else:
		path(c,[Vector2(3,5),Vector2(7,5),Vector2(9,4-jaw)],DARK,1.35)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-12,-9),Vector2(-10,0),Vector2(-7,-5),Vector2(-5,-2),Vector2(-4,-10)]),DARK)
	cap(c,bounce,turn)
	c.draw_circle(Vector2(-9,2),3,DARK,true,-1,true)
	c.draw_circle(Vector2(-9,2),2,ICE,true,-1,true)
	c.draw_line(Vector2(-9,-1),Vector2(-9,5),WHITE,1.2,true)
	c.draw_line(Vector2(-12,2),Vector2(-6,2),WHITE,1.2,true)

static func hairline(c):
	for side in [-1,1]:
		var ear := Vector2(8*side,-2)
		path(c,[ear,ear+Vector2(-side,-4),ear+Vector2(-3*side,-6)],DARK,3)
		for d in [-1,1]:
			c.draw_line(Vector2(side*4-1.6,d*1.6),Vector2(side*4+1.6,-d*1.6),DARK,1.35,true)
	for i in 3:
		c.draw_line(Vector2(i-1,-9),Vector2(i-4,-12+i),DARK,1,true)

static func phone(c,p: Vector2,light := 0.0):
	path(c,[p+Vector2.UP*4,p+Vector2.DOWN*4],DARK,10)
	c.draw_rect(Rect2(p-Vector2(4,7),Vector2(8,14)),Color("978bf0"))
	for offset in [Vector2(-2,-5),Vector2(1,-3.5),Vector2(-2,-2)]:
		c.draw_circle(p+offset,1.5,DARK,true,-1,true)
		c.draw_circle(p+offset-Vector2.ONE*0.4,0.55,ICE)
	c.draw_circle(p+Vector2(0,2),1.2,WHITE)
	if light>0:
		var a: float = light*c.get_node("/root/Settings").flashes
		var lens := p+Vector2(2,-5)
		c.draw_circle(lens,14,Color(WHITE,a*0.32))
		for i in 8:
			c.draw_line(lens,lens+Vector2.RIGHT.rotated(i*PI/4)*(16 if i%2==0 else 9),Color(WHITE,a),2,true)

static func heart(c,p: Vector2,size: float):
	for d in [-1,1]:
		c.draw_circle(p+Vector2(d,-0.6)*size*0.74,size*0.86,PINK,true,-1,true)
	c.draw_colored_polygon(PackedVector2Array([p+Vector2(-1.5,0)*size,p+Vector2(1.5,0)*size,p+Vector2(0,1.65)*size]),PINK)

static func routine(c,origin: Vector2,s: float,ink: Color,t: float,side: float,win: bool,glance := false):
	var zoom: Vector2 = Vector2(side,1)*s/c.scale.x
	if not win:
		c.draw_ellipse(origin,23*absf(zoom.x),4*zoom.y,Color(0,0,0,0.32))
	c.draw_set_transform(origin,0,zoom)
	var lift := smoothstep(0.06,0.43,t)*(1-smoothstep(1.48,1.92,t))
	var flex := smoothstep(0.46,0.78,t)*(1-smoothstep(1.38,1.54,t))
	var slump := smoothstep(1.37,1.58,t)*(1-smoothstep(1.92,2.32,t))
	var adjust := smoothstep(0,0.2,t)*(1-smoothstep(0.32,0.49,t))
	var kiss := smoothstep(0.84,0.99,t)*(1-smoothstep(1.04,1.22,t)) if win else 0.0
	if glance:
		lift = 0.76*smoothstep(0,0.25,t)*(1-smoothstep(0.6,0.86,t))
		flex = 0
		adjust = 0
	var step := 10*smoothstep(0.2,0.55,t) if win else 0.0
	var hip := Vector2(-step,-27+slump*3)
	var neck := hip+Vector2(-3*flex+7*slump,-21+5*slump)
	var head := neck+Vector2(1,-8)
	var far := ink.darkened(0.25)
	for d in [-1,1]:
		var foot := Vector2(d*12-step,-4)
		path(c,[hip,hip.lerp(foot,0.5)+Vector2(3,0),foot],far if d<0 else ink,8)
	var hand := (hip+Vector2(-13,-3)).lerp(head+Vector2(-13,-9),adjust).lerp(neck+Vector2(-17,-10),flex)
	var elbow := neck.lerp(hand,0.5)+Vector2(-7-5*flex,7)
	path(c,[neck,elbow,hand],far,7.5)
	c.draw_circle(elbow.lerp(neck,0.45)+Vector2.UP*2,4+3*flex,far,true,-1,true)
	path(c,[hip,hip.lerp(neck,0.45)+Vector2(5*slump-2*flex,0),neck],ink,10)
	c.draw_circle(hip.lerp(neck,0.42)+Vector2(4*slump,0),4+5*slump,ink,true,-1,true)
	c.draw_circle(head,11.5,ink,true,-1,true)
	c.draw_set_transform(origin+head*zoom,0,zoom)
	face(c,ink,1-slump,-adjust*3,smoothstep(0.11,0.32,t) if win else 0.0,kiss>0.6)
	c.draw_set_transform(origin,0,zoom)
	var grip := hip+Vector2(17,0)
	if win:
		var tilt := smoothstep(1.24,1.68,t)*1.53
		var base := Vector2(26,-2-9*sin(tilt))
		c.draw_set_transform(origin+base*zoom,side*tilt,zoom)
		var ring := Vector2(0,-43*smoothstep(0,0.31,t))
		path(c,[Vector2(-9,0),Vector2(0,-14),Vector2(9,0)],ICE,2)
		path(c,[Vector2.ZERO,ring],DARK,4)
		path(c,[Vector2.ZERO,ring],ICE,1.3)
		c.draw_arc(ring,12,0,TAU,40,DARK,5,true)
		c.draw_arc(ring,12,0,TAU,40,WHITE,2.6,true)
		phone(c,ring)
		c.draw_set_transform(origin,0,zoom)
		grip = Vector2(24,-19).lerp(neck+Vector2(19,-6),flex).lerp(head+Vector2(15,7),kiss)
		for i in 4:
			var u := (t-1.02-i*0.12)/0.67
			if u>0 and u<1:
				heart(c,head+Vector2(17+17*u+sin(i*4+u*3)*6,4-32*u),2.7*sin(PI*u))
	else:
		grip = grip.lerp(head+Vector2(29,3+3*sin(t*5)),lift)
		var reveal := smoothstep(0,0.18,t)*(1-smoothstep(1.9,2.18,t))
		if glance:
			reveal = smoothstep(0,0.15,t)*(1-smoothstep(0.72,0.9,t))
		c.draw_set_transform(origin+(grip+Vector2(3,-5))*zoom,side*0.16*sin(t*5),zoom*maxf(0.001,reveal))
		phone(c,Vector2.ZERO,1-smoothstep(0,0.13,absf(t-1.28)))
		c.draw_set_transform(origin,0,zoom)
	path(c,[neck+Vector2.DOWN*4,neck.lerp(grip,0.5)+Vector2(2,9),grip],ink,7.5)
	c.draw_set_transform(Vector2.ZERO)
