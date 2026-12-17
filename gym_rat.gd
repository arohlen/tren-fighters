extends RefCounted

const Art = preload("res://old_school.gd")
const DARK := Color("231a33")
const FUR := Color("918da7")
const PINK := Color("ff90aa")
const GOLD := Color("ffbe26")
const TOP := Color("ffe67a")
const RIND := Color("e57a18")
const PIT := Color("bd5b15")

var time := 0.0
var sway := 0.0
var speed := 0.0
var lift := 0.0
var bounce := 0.0
var sniff := 0.0
var scent := 1.0
var crumb := 0.0
var crumb_at := Vector2.ZERO
var jumps := 0
var airborne := false
var flick := 0.0
var last_side := 0.0

func tick(c,dt: float):
	time += dt
	if last_side!=0 and last_side!=c.facing:
		flick = 0.38
	last_side = c.facing
	flick = maxf(0,flick-dt)
	sniff = maxf(0,sniff-dt)
	crumb = maxf(0,crumb-dt)
	if not airborne and c.velocity.y < -400:
		jumps += 1
		if jumps%3==1:
			crumb = 0.45
			crumb_at = c.position+Vector2(-12*c.facing,-20)
	if airborne and c.visual_grounded():
		bounce = 0.4
	airborne = not c.visual_grounded()
	bounce = maxf(0,bounce-dt)
	var target := clampf(-c.facing-c.velocity.x/950.0,-1.34,1.34)
	if sway==0 and speed==0:
		sway = target
	speed += (target-sway)*132*dt
	speed *= exp(-11*dt)
	sway = clampf(sway+speed*dt,-1.55,1.55)
	lift = lerpf(lift,clampf(c.velocity.y/24.0,-14,20),1-exp(-11*dt))

static func tail(c,hip: Vector2,dir: float,dy: float,t: float,floor_y: float,kick := 0.0,snack := 0.0):
	var wave := sin(t*5)
	var base := hip+Vector2(dir*27,6-kick*5)
	var low := Vector2(hip.x+dir*14,minf(floor_y-3,hip.y+27-dy))
	var curl := low+Vector2(dir*24,-8+wave*3-kick*8)
	var tip := curl+Vector2(-dir*6,-9+sin(t*6)*3-kick*9)
	var carry := smoothstep(0.32,1.08,snack)*(1-smoothstep(1.34,1.96,snack))
	if snack>0:
		base = base.lerp(hip+Vector2(-19,12),carry)
		low = low.lerp(hip+Vector2(-17,-2),carry)
		tip = tip.lerp(Vector2(12,-42),carry)
	var points := [hip]
	for i in range(1,25):
		var u := i/24.0
		var p := hip.bezier_interpolate(base,low-Vector2(dir*11,0).lerp(Vector2(1,11),carry),low,u*2) if i<=12 else low.bezier_interpolate((low+Vector2(dir*29,5)).lerp(Vector2(-16,-42),carry),(curl+Vector2(dir*8,-7)).lerp(Vector2(16,-23),carry),tip,u*2-1)
		p.y = minf(p.y,floor_y-1.6)
		points.append(p)
	for border in [true,false]:
		for i in range(1,25):
			var width := 5.2-i*0.165
			var color := DARK if border else PINK
			var w := width+(1.15 if border else 0.0)
			c.draw_line(points[i-1],points[i],color,w,true)
			c.draw_circle(points[i],w/2,color,true,-1,true)
	for i in range(3,24,4):
		var n: Vector2 = points[i-1].direction_to(points[i]).orthogonal()*(2.4-0.08*i)
		c.draw_line(points[i]-n,points[i]+n,Color("d97590"),0.7,true)

	if snack>0 and snack<1.26:
		var size := 0.38*smoothstep(0,0.2,snack)*(1-smoothstep(1.13,1.26,snack))
		if size>0:
			c.draw_set_transform((tip+Vector2(1,-4))*Vector2(c.facing,1),0,Vector2(c.facing,1)*size)
			wedge(c,0)
		c.draw_set_transform(Vector2.ZERO)

func trail(c):
	tail(c,c.hip_position().rotated(c.tumble),sway,lift,time,0 if c.visual_grounded() else 70,sin(flick*PI/0.38))
	if crumb>0:
		var u := 0.45-crumb
		c.draw_circle(crumb_at-c.position+Vector2(12*u,96*u*u),1.6,GOLD)

static func ear(c,p: Vector2,r: float):
	c.draw_circle(p,r+1.2,DARK,true,-1,true)
	c.draw_circle(p,r,FUR,true,-1,true)
	c.draw_circle(p,r*0.68,PINK,true,-1,true)
	c.draw_arc(p+Vector2(0,1),r*0.46,3.3,5.6,10,Color("c75479"),1.2,true)

	c.draw_arc(p+Vector2(-0.4,1.6),r*0.31,3.8,5.4,9,Color("ffc1ce"),0.85,true)

static func face(c,ink: Color,t: float,wind: float,land: float,puff := 0.0,sniffing := 0.0,regret := 0.0):
	for d in [-1,1]:
		var twitch := maxf(0,1-absf(fmod(t+0.32*d,3.4)-1.4)*7)
		var spring := land*8*sin(land*24+d*0.6)-twitch*2.7
		ear(c,Vector2(d*10-3-wind*2,-10+spring+sin(t*5+d)*0.6),7.8 if d<0 else 6.7)
	c.draw_circle(Vector2.ZERO,11.5,ink,true,-1,true)
	for d in [-1,1]:
		c.draw_circle(Vector2(4+d*(7+puff*2),6+puff*2),4+puff*5.2,ink.lightened(0.28),true,-1,true)
		var eye := Vector2(4+d*4,-2-puff)
		if regret>0:
			c.draw_circle(eye,3.2*regret,Color.WHITE,true,-1,true)
		c.draw_circle(eye,2.25-regret,DARK,true,-1,true)
		c.draw_circle(eye+Vector2(0.6,-0.75),0.78,Color.WHITE,true,-1,true)
		if regret<0.4:
			c.draw_circle(eye+Vector2(-0.75,0.85),0.42,Color("b1aacb"),true,-1,true)
		if sniffing>0.3:
			c.draw_line(eye+Vector2(-2,-4-d),eye+Vector2(2,-4+d),DARK,1.4,true)
	var nose := Vector2(13+sniffing*2,3+sin(t*25)*(0.55+sniffing))
	c.draw_colored_polygon(PackedVector2Array([Vector2(6,0),nose,Vector2(7,8)]),ink.lightened(0.24))
	for i in 2:
		var tooth := Vector2(6+i*3.5,7)
		c.draw_line(tooth+Vector2.UP,tooth+Vector2.DOWN*4,DARK,4,true)
		c.draw_circle(tooth+Vector2.DOWN*4,2,DARK,true,-1,true)
		c.draw_line(tooth,tooth+Vector2.DOWN*4,Color.WHITE,2.35,true)
		c.draw_circle(tooth+Vector2.DOWN*4,1.175,Color.WHITE,true,-1,true)
	for i in [-1,0,1]:
		var root := Vector2(5,4+i*1.6)
		var end := root+Vector2(-14-wind*4,i*3-sin(t*(13+i*2)+i)-wind*3)
		var curve := PackedVector2Array()
		for j in 7:
			curve.append(root.bezier_interpolate(root+Vector2(-5,i*2-1),end+Vector2(4,-1.7),end,j/6.0))
		c.draw_polyline(curve,DARK,0.65,true)
	c.draw_ellipse(nose,3,2.45,DARK,true,-1,true)
	c.draw_ellipse(nose,2.3,1.8,PINK,true,-1,true)
	c.draw_circle(nose+Vector2(0.7,-0.7),0.6,Color.WHITE)

static func pit(c,p: Vector2,r: float,h := 1.0):
	c.draw_ellipse(p+Vector2.DOWN*0.65,r,r*h,TOP,true,-1,true)
	c.draw_ellipse(p,r,r*h,PIT,true,-1,true)
	c.draw_ellipse(p+Vector2(0.2,0.45),r*0.75,r*h*0.68,RIND,true,-1,true)

static func wedge(c,bites: int):
	var cut := -14.0+bites*4.5
	var top := Vector2(cut,-4-bites)
	var bottom := Vector2(cut,8)
	var edge := PackedVector2Array([top,Vector2(10,-10),Vector2(14,-6),Vector2(14,6),Vector2(10,9),bottom])
	if bites:
		for i in range(1,10):
			edge.append(bottom.lerp(top,i/10.0)+Vector2(2.3*absf(sin(i*PI/5)),0))
	edge.append(top)
	c.draw_colored_polygon(edge,GOLD)
	c.draw_colored_polygon(PackedVector2Array([top,Vector2(10,-10),Vector2(14,-6),Vector2(10,-2),top+Vector2(2,1.6)]),TOP)
	c.draw_colored_polygon(PackedVector2Array([Vector2(10,-2),Vector2(14,-6),Vector2(14,6),Vector2(10,9)]),RIND)
	for p in [Vector2(-9,2),Vector2(-2,5),Vector2(5,2)]:
		if p.x>cut+4:
			pit(c,p,2.6 if p.x==5 else 1.7)
	if bites<4:
		pit(c,Vector2(6,-6),2.1,0.55)
	if bites<2:
		pit(c,Vector2(-2,-4.5),1.5,0.5)
	c.draw_polyline(edge,DARK,1.4,true)

static func wheel(c,p: Vector2,bitten: bool):
	var edge := PackedVector2Array()
	for i in range(5 if bitten else 0,48):
		edge.append(p+Vector2.LEFT.rotated(-TAU*i/48)*14)
	if bitten:
		for q in [Vector2(-11,-4),Vector2(-8,-3),Vector2(-6,1),Vector2(-7,4),Vector2(-5,6),Vector2(-6,9)]:
			edge.append(p+q)
	c.draw_colored_polygon(edge,GOLD)
	edge.append(edge[0])
	c.draw_polyline(edge,RIND,3,true)
	c.draw_polyline(edge,DARK,1.1,true)
	c.draw_arc(p,11.8,3.65,5.83,20,TOP,1.5,true)
	for q in [Vector2(-6,-7),Vector2(4,-8),Vector2(8,3),Vector2(1,9),Vector2(-8,4)]:
		if bitten and q.x<0 and q.y>0:
			continue
		pit(c,p+q,2.4 if q.x in [-6,8] else 1.75)
	c.draw_circle(p,4,DARK,true,-1,true)
	c.draw_circle(p,2.6,Color("b6b9d1"),true,-1,true)

static func crumbs(c,p: Vector2,t: float):
	if t<0 or t>0.45:
		return
	for i in 7:
		var at := p+Vector2((i+1)*9*t,175*t*t-(i%4+1)*14*t)
		c.draw_circle(at,1.55*(1-t/0.46),TOP if i%2 else GOLD)

static func routine(c,origin: Vector2,s: float,ink: Color,t: float,side: float,win: bool):
	var zoom: Vector2 = Vector2(side,1)*s/c.scale.x
	c.draw_set_transform(origin,0,zoom)
	var sniffing := smoothstep(0,0.2,t)*(1-smoothstep(0.52,0.75,t)) if not win else 0.0
	var feed := smoothstep(0.58,0.98,t)*(1-smoothstep(1.95,2.28,t)) if not win else 0.0
	var bites := clampi(floori((t-0.98)/0.18),0,5) if not win else 0
	var puff := bites*0.2*(1-smoothstep(2.42,2.58,t))
	var chew := feed*absf(sin((t-0.98)*PI/0.18))
	var lift := smoothstep(0.07,0.51,t) if win else 0.0
	var chomp := smoothstep(0.76,1.04,t)*(1-smoothstep(1.14,1.34,t)) if win else 0.0
	var regret := smoothstep(1.08,1.16,t)*(1-smoothstep(1.37,1.51,t)) if win else 0.0
	var tip := smoothstep(1.36,1.72,t) if win else 0.0
	var recoil := 0.0
	if bites>0:
		var since := t-0.98-bites*0.18
		recoil = smoothstep(0,0.04,since)*(1-smoothstep(0.04,0.16,since))
	var hip := Vector2(-4*tip,-27)
	var neck := Vector2(10*chomp-14*tip,-48+6*tip+4*sniffing-3*lift)
	var head := neck+Vector2(-3,-2)*recoil+Vector2(3+4*sniffing+5*chomp,-8+2*chew-4*sin(PI*smoothstep(2.41,2.7,t)))
	var far := ink.darkened(0.25)
	tail(c,hip,-1+tip*0.25,tip*9,t,0)
	for d in [-1,1]:
		var foot := Vector2(13*d,-4)
		if d>0:
			foot += Vector2(7,-14)*tip
		Art.line(c,[hip,hip.lerp(foot,0.5)+Vector2(3,0),foot],far if d<0 else ink,8)
	Art.line(c,[hip,neck],ink,9)
	if not win:
		c.draw_set_transform(origin+head*zoom,side*sniffing*0.24*sin(13*t),zoom*Vector2(-1 if t>0.18 and t<0.44 else 1,1))
		face(c,ink,t,0,0,puff,sniffing)
		c.draw_set_transform(origin,0,zoom)
	if win:
		var center := Vector2(8*chomp-12*tip,-24-60*lift+16*chomp+14*tip)
		var wobble := sin(27*t)*0.115*sin(PI*smoothstep(0.08,0.76,t))
		var bar := Vector2(37,0).rotated(0.43*chomp-0.53*tip+wobble)
		Art.line(c,[center-bar,center+bar],Color("9496ae"),4)
		for d in [-1,1]:
			var fist: Vector2 = center+bar*d*0.53
			Art.line(c,[neck+Vector2(d*5,5),neck.lerp(fist,0.5)+Vector2(d*14,5),fist],ink if d>0 else far,7)
			c.draw_circle(fist,4,Color.WHITE,true,-1,true)
			wheel(c,center+bar*d,d==1 and t>=1.07)
		c.draw_set_transform(origin+head*zoom,side*(chomp*0.21-tip*0.44),zoom)
		face(c,ink,t,0,0,0.4*tip,0,regret)
		c.draw_set_transform(origin,0,zoom)
		crumbs(c,Vector2(26,-49),t-1.07)
	else:
		var food := head+Vector2(3,2)*recoil+Vector2(23-4*bites+chew,12+2*chew+bites*0.9)
		food = (hip+Vector2(20,0)).lerp(food,feed)
		if t>0.58 and bites<5:
			c.draw_set_transform(origin+food*zoom,0,zoom*maxf(0.01,smoothstep(0.58,0.78,t)))
			wedge(c,bites)
			c.draw_set_transform(origin,0,zoom)
		for d in [-1,1]:
			var fist := (hip+Vector2(15*d,-3)).lerp(food+Vector2(d*9,10),feed)
			var elbow := neck.lerp(fist,0.5)+Vector2(7*d,9)
			Art.line(c,[neck+Vector2.DOWN*5,elbow,fist],far if d<0 else ink,7)
			c.draw_circle(fist,4,Color.WHITE,true,-1,true)
		for i in range(1,6):
			crumbs(c,head+Vector2(12,9),t-0.98-i*0.18)
	c.draw_set_transform(Vector2.ZERO)
