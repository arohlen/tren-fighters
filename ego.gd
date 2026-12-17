extends RefCounted

const DARK := Color("20152c")
const GOLD := Color("ffbf30")
const RED := Color("fa3151")

static func band(c,s: float,t: float):
	var wave := sin(t*10)*2
	for side in [-1,1]:
		var start := Vector2(-10,-7)*s
		var end := Vector2(-26,-6+side*5+wave)*s
		var mid := start.lerp(end,0.51)+Vector2(0,side*sin(t*10+1.4)*1.3)*s
		var tie := PackedVector2Array([start,mid,end])
		c.draw_polyline(tie,DARK,5*s,true)
		c.draw_polyline(tie,RED,3*s,true)
	c.draw_circle(Vector2(-12,-7)*s,3.8*s,DARK,true,-1,true)
	c.draw_circle(Vector2(-12,-7)*s,2.6*s,RED,true,-1,true)
	c.draw_rect(Rect2(Vector2(-12,-11)*s,Vector2(24,7)*s),DARK)
	c.draw_rect(Rect2(Vector2(-11,-10)*s,Vector2(22,5)*s),RED)
	c.draw_line(Vector2(-11,-6)*s,Vector2(11,-6)*s,Color("be1846"),1.2*s,true)
	for x in [-5,0,5]:
		c.draw_line(Vector2(x,-6)*s,Vector2(x+2,-9)*s,Color.WHITE,1.8*s,true)

static func pop_offset(t: float) -> Vector2:
	var u := clampf((t-0.7)/0.64,0,1)
	var pull := smoothstep(1.84,2.34,t)
	return Vector2(26*u+9*sin(PI*u),-8*u-26*sin(PI*u))*(1-pull)

static func belt(c,p: Vector2,s: float,pull := 0.0,open := 0.0,pop := Vector2.ZERO):
	var half := 8.5-pull*1.6
	c.draw_rect(Rect2(p-Vector2(half,6)*s,Vector2(half*2,12)*s),DARK)
	c.draw_rect(Rect2(p-Vector2(half-1,4.5)*s,Vector2(half*2-2,9)*s),Color("8e3932"))
	for y in [-3,3]:
		c.draw_line(p+Vector2(-half+2,y)*s,p+Vector2(half-2,y)*s,Color("d87c48"),s,true)
	for x in [-6,-3]:
		c.draw_circle(p+Vector2(x+pull*3,0)*s,1.2*s,DARK,true,-1,true)
	if pop.length()>2:
		c.draw_circle(p+Vector2.RIGHT*3*s,2*s,DARK,true,-1,true)
		c.draw_line(p+Vector2(4,0)*s,p+Vector2(9,-2)*s,GOLD,1.6*s,true)
	buckle(c,p+(Vector2(3+open*6,open*3)+pop)*s,s)

static func buckle(c,buckle: Vector2,s: float):
	c.draw_circle(buckle,6*s,DARK,true,-1,true)
	c.draw_circle(buckle,5*s,GOLD,true,-1,true)
	c.draw_arc(buckle,4.1*s,0,TAU,24,Color("bf681b"),s,true)
	c.draw_polyline(PackedVector2Array([buckle+Vector2(-1.6,-1)*s,buckle+Vector2(0,-2.5)*s]),DARK,1.15*s,true)
	c.draw_line(buckle+Vector2(0,-2.6)*s,buckle+Vector2(0,2.4)*s,DARK,1.35*s,true)
	c.draw_line(buckle+Vector2(-1.7,2.4)*s,buckle+Vector2(1.7,2.4)*s,DARK,1.2*s,true)

static func wrist(c,hand: Vector2,elbow: Vector2,s: float,trail := 0.0):
	var axis := hand.direction_to(elbow)
	var wrist := hand+axis*6*s
	c.draw_line(wrist,wrist+Vector2(trail,11)*s,RED,2.4*s,true)
	for width in [6,4]:
		c.draw_line(wrist-axis.orthogonal()*4*s,wrist+axis.orthogonal()*4*s,DARK if width==6 else RED,width*s,true)

static func bar(c,s: float,t: float,bend: float):
	var y := -15.0-54*(1-smoothstep(0,0.22,t))
	var steel := Color("bdc9da")
	var points := PackedVector2Array()
	for i in range(-10,11):
		points.append(Vector2(i*5,y-bend*maxf(0,1.0-i*i/49.0))*s)
	c.draw_polyline(points,DARK,5*s,true)
	c.draw_polyline(points,steel,2.7*s,true)
	for side in [-1,1]:
		for i in 4:
			var height := 15.0-maxi(0,i-1)*2
			var x: int = side*(29+5*i)
			c.draw_rect(Rect2(Vector2(x-3,y-height)*s,Vector2(6,height*2)*s),DARK)
			c.draw_rect(Rect2(Vector2(x-2,y-height+1)*s,Vector2(4,height*2-2)*s),[RED,RED,Color("3788ff"),GOLD][i])

static func pose(c,origin: Vector2,s: float,ink: Color,t: float,face: float):
	var pull := smoothstep(0.06,0.24,t)*(1-smoothstep(0.27,0.42,t))
	var fold := smoothstep(0.28,0.53,t)*(1-smoothstep(1.14,1.35,t))
	var strain := smoothstep(0.54,0.83,t)*(1-smoothstep(1.12,1.18,t))
	var cheer := smoothstep(1.17,1.43,t)
	var shake := sin(t*67)*strain
	var flip := Vector2(face,1)
	var unit: float = s/c.scale.x
	var hip := Vector2(-10*fold,-27+pull*3-fold*2)
	var neck := Vector2(9*fold+shake,-47+fold*13-strain*3-cheer*3)
	var head := neck+Vector2(6*fold,-8+fold*4)
	c.draw_set_transform(origin,0,flip/c.scale.x)
	for side in [-1,1]:
		var color := ink if side>0 else ink.darkened(0.25)
		var knee := Vector2(side*11+fold*5+shake*2,-14)
		var foot := Vector2(side*14,-4)
		c.draw_line(hip*s,knee*s,color,7*s,true)
		c.draw_line(knee*s,foot*s,color,7*s,true)
		c.draw_circle(knee*s,3.5*s,color,true,-1,true)
		c.draw_circle(foot*s,4.5*s,color,true,-1,true)
	var spine := hip.lerp(neck,0.5)+Vector2(-6,-9)*fold
	c.draw_line(hip*s,spine*s,ink,10*s,true)
	c.draw_line(spine*s,neck*s,ink,10*s,true)
	c.draw_circle(spine*s,5*s,ink,true,-1,true)
	c.draw_circle(hip*s,5*s,ink,true,-1,true)
	var angle := hip.direction_to(spine).angle()+PI/2
	c.draw_set_transform(origin+hip.lerp(spine,0.33)*flip*unit,angle*face,flip/c.scale.x)
	belt(c,Vector2.ZERO,s,pull)
	c.draw_set_transform(origin,0,flip/c.scale.x)
	var bend := strain*(5+shake)
	for side in [-1,1]:
		var color := ink if side>0 else ink.darkened(0.25)
		var grip := Vector2(side*13,-15-bend*0.86)
		var hand := Vector2(side*(16-9*pull),-29).lerp(grip,fold)
		hand = hand.lerp(Vector2(side*25,-73+sin(t*22)*2),cheer)
		var elbow := neck.lerp(hand,0.52)+Vector2(side*7,4)*(1-fold)
		c.draw_line(neck*s,elbow*s,color,7*s,true)
		c.draw_line(elbow*s,hand*s,color,7*s,true)
		c.draw_circle(elbow*s,3.5*s,color,true,-1,true)
		wrist(c,hand*s,elbow*s,s,side*3.0)
		c.draw_circle(hand*s,4.6*s,color,true,-1,true)
	c.draw_circle(head*s,11.5*s,ink.lerp(RED,strain*0.88),true,-1,true)
	for x in [2,7]:
		var eye := head+Vector2(x,-1+fold*3)
		c.draw_ellipse(eye*s,1.7*s,2.6*s,Color.WHITE,true,-1,true)
		c.draw_circle((eye+Vector2(0.45,0.6*fold))*s,(1.05-strain*0.55)*s,DARK,true,-1,true)
	if strain>0.3:
		c.draw_ellipse((head+Vector2(4,6))*s,3.8*s,1.75*s,DARK,true,-1,true)
		c.draw_line((head+Vector2(1.5,6))*s,(head+Vector2(6.5,6))*s,Color.WHITE,1.3*s,true)
	if strain>0.1:
		c.draw_polyline(PackedVector2Array([(head+Vector2(-9,-4))*s,(head+Vector2(-5,-1))*s,(head+Vector2(-6,4))*s]),DARK,1.6*s,true)
		c.draw_line((head+Vector2(-5,-1))*s,(head+Vector2(-1,-3))*s,DARK,1.6*s,true)
	if cheer>0.6:
		c.draw_arc((head+Vector2(4,3))*s,4*s,0,PI,12,DARK,1.5*s,true)
		for side in [-1,1]:
			for i in 3:
				var p := Vector2(side*(24+i*6),-50-i*5)
				c.draw_line(p*s,(p+Vector2(side*3,-5))*s,GOLD,2*s,true)
	c.draw_set_transform(origin+head*flip*unit,0,flip/c.scale.x)
	band(c,s,t)
	c.draw_set_transform(origin,0,flip/c.scale.x)
	bar(c,s,t,bend)
	if fold>0.95:
		for side in [-1,1]:
			var grip := Vector2(side*13,-15-bend*0.86)*s
			c.draw_circle(grip,4.8*s,DARK,true,-1,true)
			c.draw_circle(grip,3.8*s,ink if side>0 else ink.darkened(0.26),true,-1,true)
	c.draw_set_transform(Vector2.ZERO)

static func strap(c,t: float):
	var points := PackedVector2Array()
	for i in range(-8,9):
		var angle := i*0.36
		points.append(Vector2(6*sin(angle),6*cos(angle)).lerp(Vector2(i*2,2*sin(angle)),t))
	c.draw_polyline(points,DARK,8,true)
	c.draw_polyline(points,Color("8e3932"),5,true)
