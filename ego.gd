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

const DURATION := 6.0
const POP := 2.12
const HIT := 3.08
const CATCH := 3.61
const Art = preload("res://old_school.gd")

static func belt(c,p: Vector2,s: float,pull := 0.0,open := 0.0,detached := false,side := 1.0):
	var half := 8.5-pull*2.35
	c.draw_rect(Rect2(p-Vector2(half,6)*s,Vector2(half*2,12)*s),DARK)
	c.draw_rect(Rect2(p-Vector2(half-1,4.7)*s,Vector2(half*2-2,9.4)*s),Color("8e3932"))
	c.draw_rect(Rect2(p-Vector2(half-1,-1)*s,Vector2(half*2-2,3.7)*s),Color("642633"))
	for y in [-3.4,3.4]:
		for i in 5:
			var start := p+Vector2((half-1.6)*(i*0.4-1),y)*s
			c.draw_line(start,start+Vector2.RIGHT*1.35*s,Color("ffb363"),0.7*s,true)
	for x in [-5,-2,1]:
		c.draw_circle(p+Vector2(x+pull*2,0)*s,1.05*s,DARK,true,-1,true)
	if detached:
		c.draw_line(p,p+Vector2(6,-1)*s,GOLD,1.4*s,true)
	else:
		buckle(c,p+Vector2(3+open*6,open*3)*s,s,side)

static func hold(t: float,a: float,b: float,d: float,e: float) -> float:
	return smoothstep(a,b,t)*(1-smoothstep(d,e,t))

static func flight(t: float) -> Vector2:
	# Two connected arcs, landing on the headband and then in the palm.
	if t<HIT:
		var u := clampf((t-POP)/(HIT-POP),0,1)
		return Vector2(3,-30).lerp(Vector2(4,-66),u)+Vector2(24,-46)*sin(PI*u)
	var u := clampf((t-HIT)/(CATCH-HIT),0,1)
	return Vector2(4,-66).lerp(Vector2(25,-39),u)+Vector2(5,-9)*sin(PI*u)

static func record_banner(c,origin: Vector2,t: float):
	var show := hold(t,POP,2.32,3.02,3.26)
	if show<=0: return
	c.draw_set_transform(origin+Vector2(0,-83-4*sin(PI*show)),0,Vector2.ONE*show)
	c.draw_rect(Rect2(-18,-10,36,19),DARK)
	c.draw_rect(Rect2(-17,-9,34,17),GOLD,false,1)
	for x in [-12,-2]:
		c.draw_polyline(PackedVector2Array([Vector2(x,5),Vector2(x,-6),Vector2(x+5,-6),Vector2(x+6,-5),Vector2(x+6,-1),Vector2(x,0)]),GOLD,2,true)
	c.draw_line(Vector2(0,0),Vector2(5,5),GOLD,2,true)
	c.draw_line(Vector2(11,-6),Vector2(11,1),GOLD,2.5,true)
	c.draw_circle(Vector2(11,4),1.4,GOLD,true,-1,true)
	for i in 18:
		var u := clampf((t-POP-i%3*0.04)/1.1,0,1)
		var p := Vector2((-1 if i%2 else 1)*(19+u*(10+i)),u*u*62-26*u+i%7*2)
		c.draw_line(p,p+Vector2.from_angle(i+t*9)*3,[GOLD,RED,Color.CYAN][i%3],1.7,true)

static func one_more(c,origin: Vector2,ink: Color,t: float,side: float,record: bool):
	var zoom := Vector2(side,1)
	var suck := hold(t,0.54,1.1,POP,2.36)
	var strain := hold(t,1.04,2.06,POP,2.36)
	var tremor := sin(t*62)*strain
	var celebrate := hold(t,POP,2.45,3.03,3.31) if record else 0.0
	var faint := hold(t,3.05,3.31,3.81,4.35) if record else 0.0
	var loose := hold(t,POP,2.26,4.26,4.74) if not record else 0.0
	var hit := hold(t,HIT,HIT+0.07,3.21,3.52) if not record else 0.0
	var flex := hold(t,4.82,5.13,5.64,5.98)
	var proud := maxf(celebrate,flex)
	var hip := Vector2(0,-27+13*faint)
	var neck := hip+Vector2(tremor-4*hit+13*faint,-22-suck*4+strain*4+hit*3+18*faint)
	var head := neck+Vector2(1+7*faint,-9+9*faint)
	var waist := hip.lerp(neck,0.19)
	var far := ink.darkened(0.24)
	var caught := hold(t,3.25,CATCH,4.64,4.87) if not record else 0.0
	var attached := waist+Vector2(3,0)
	var medal := flight(t-0.09*hold(t,HIT,HIT+0.12,3.32,CATCH)).lerp(attached,smoothstep(4.18,4.65,t))
	var detached := not record and t>POP and t<4.65
	c.draw_set_transform(origin,0,zoom)
	c.draw_ellipse(Vector2.ZERO,23,4,Color(0,0,0,0.3))
	for d in [-1,1]:
		var foot := Vector2(13*d,-4)
		Art.line(c,[hip,hip.lerp(foot,0.5)+Vector2(3+d*faint*8,0),foot],far if d<0 else ink,8)
	Art.line(c,[hip,neck],ink,10-5*suck)
	c.draw_ellipse(neck.lerp(hip,0.26),6+4*suck,6,ink,true,-1,true)
	if loose>0:
		c.draw_ellipse(waist+Vector2(6,-2),5+7*loose,9,ink,true,-1,true)
		c.draw_arc(waist+Vector2(8,-2),8,0.2,1.35,12,ink.darkened(0.24),1.15,true)
		var strap_points := PackedVector2Array()
		for i in 12:
			strap_points.append(waist+Vector2(-6-i*2.9*loose,loose*(sin(t*16-i*0.67)*i*0.55-i*0.6)))
		c.draw_polyline(strap_points,DARK,7,true)
		c.draw_polyline(strap_points,Color("9d4634"),4.6,true)
	var grab := hold(t,0.68,1.02,POP,2.38)
	for d in [-1,1]:
		var hand := neck+Vector2(16*d,19)
		hand = hand.lerp(waist+Vector2(d*(9-strain*2),tremor*2),grab)
		hand = hand.lerp(neck+Vector2(d*22,-18),celebrate)
		hand = hand.lerp(neck+Vector2(d*21,-12),flex)
		hand = hand.lerp(Vector2(16*d,-6),faint)
		if d>0: hand = hand.lerp(medal+Vector2(0,5),caught)
		var elbow := neck.lerp(hand,0.5)+Vector2(d*(6+grab*7+proud*9),5+proud*7-7*faint)
		var col := far if d<0 else ink
		Art.line(c,[neck,elbow,hand],col,7.5)
		c.draw_circle(elbow.lerp(neck,0.36),4+4*flex,col,true,-1,true)
		wrist(c,hand,elbow,1,d*2+2*tremor)
	belt(c,waist,1,suck-0.65*hold(t,4.4,4.72,5.5,6),0,detached,side)
	c.draw_set_transform(origin+head*zoom,side*(faint*1.4-hit*0.34),zoom)
	c.draw_circle(Vector2.ZERO,11.5,ink.lerp(RED,0.8*strain),true,-1,true)
	band(c,1,t+tremor*0.19)
	var scan := hold(t,0.05,0.15,0.32,0.53)+hold(t,3.71,3.86,4.06,4.21)
	var gaze := Vector2(4-8*scan,0)
	if detached and t<CATCH:
		gaze = Vector2(3.2,0)+(medal-head).normalized()*1.7
	for d in [-1,1]:
		var eye := gaze+Vector2(3*d,tremor*0.85 if d<0 else 0)
		if faint>0.4 or hit>0.45:
			for k in [-1,1]:
				c.draw_line(eye+Vector2(-1.6,1.6*k),eye+Vector2(1.6,1.6*k),DARK,1.2,true)
		else:
			c.draw_ellipse(eye,2.45,2.3-0.85*strain,Color.WHITE,true,-1,true)
			c.draw_circle(eye+Vector2(0.48-scan,0),1.2-0.46*strain,DARK,true,-1,true)
			c.draw_line(eye+Vector2(-2,-2.5+d*strain),eye+Vector2(2,-2.5-d*strain),DARK,1.3,true)
	if strain>0.12:
		c.draw_polyline(PackedVector2Array([Vector2(-10,1),Vector2(-7,-1),Vector2(-8,-4),Vector2(-5,-3)]),Color("9f1132"),1.8*strain,true)
	if proud>0.3:
		c.draw_arc(Vector2(4,3),4,0.24,2.69,15,DARK,1.7,true)
	else:
		c.draw_ellipse(Vector2(gaze.x,5),3.7,1.9+faint,DARK,true,-1,true)
		if strain>0 or t<0.6: c.draw_line(Vector2(gaze.x-2.6,5),Vector2(gaze.x+2.6,5),Color.WHITE,1.6,true)
	if detached:
		if t>HIT:
			for i in 3:
				var a := (t-HIT)*8+i*TAU/3
				preload("res://natural.gd").star(c,Vector2(16*cos(a),-17+3*sin(a)),3*(1-smoothstep(3.55,3.79,t)))
		var spin := TAU*(2*clampf((t-POP)/(HIT-POP),0,1)+clampf((t-HIT)/(CATCH-HIT),0,1))
		c.draw_set_transform(origin+medal*zoom,side*spin)
		buckle(c,Vector2.ZERO,1)
	if record: record_banner(c,origin,t)
	c.draw_set_transform(Vector2.ZERO)

static func buckle(c,buckle: Vector2,s: float,side := 1.0):
	c.draw_circle(buckle,6*s,DARK,true,-1,true)
	c.draw_circle(buckle,5*s,GOLD,true,-1,true)
	c.draw_arc(buckle,4.1*s,0,TAU,24,Color("bf681b"),s,true)
	c.draw_line(buckle+Vector2(1.7,-2.6)*s,buckle+Vector2(2.6,-1.7)*s,Color("fff59b"),0.85*s,true)
	c.draw_line(buckle+Vector2(-1.6*side,-1)*s,buckle+Vector2(0,-2.5)*s,DARK,1.15*s,true)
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
	belt(c,Vector2.ZERO,s,pull,0,false,face)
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
