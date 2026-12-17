extends RefCounted

const Art = preload("res://old_school.gd")
const Spark = preload("res://natural.gd")
const DARK := Color("20152f")
const GOLD := Color("ffc737")
const LIGHT := Color("fff290")
const MILK := Color("fff9e7")
const RED := Color("ff3557")
const PURPLE := Color("8340d3")
enum Act { NONE, DIG, COUNT, KNIGHT, GUARD, OFFER, BOW }
var time := 0.0
var tilt := 0.0
var speed := 0.0
var airborne := false
var dust := 0.0
var landing := Vector2.ZERO
var reaction := Act.NONE
var remaining := 0.0
var cooldown := 0.0
var side := 1.0
var stare := 0.0
var shake := false
var watched := 0
var catches := 0
var steady := 0.0

func tick(c,dt: float):
	time += dt
	cooldown = maxf(0,cooldown-dt)
	remaining = maxf(0,remaining-dt)
	stare = maxf(0,stare-dt)
	dust = maxf(0,dust-dt)
	steady = maxf(0,steady-dt)
	if airborne and c.visual_grounded():
		dust = 0.42
		landing = c.position
		speed += 4.2
		catches += 1
		if catches%3==1:
			steady = 0.42
	airborne = not c.visual_grounded()
	speed += (-c.velocity.x/1900.0-tilt)*160*dt
	speed *= exp(-9*dt)
	tilt = clampf(tilt+speed*dt,-0.38,0.38)
	if remaining>0 and reaction!=Act.BOW and not c.can_check_muscles():
		remaining = 0
	if remaining>0 and reaction==Act.BOW and (not c.item or c.item.kind!=c.item.Kind.NUGGET):
		remaining = 0
	if remaining<=0:
		reaction = Act.NONE
	if not ("players" in c.get_parent()) or remaining>0 or c.victory>0:
		return
	var shaker := 0
	var candidate = null
	var distance := 185.0
	for other in c.get_parent().players:
		if other==c or other.dead:
			continue
		var dir := 1.0 if other.position.x>=c.position.x else -1.0
		if other.item and other.item.kind==other.item.Kind.SHAKER:
			shaker = other.item.get_instance_id()
			if shaker!=watched:
				side = dir
				stare = 1.05
				shake = false
			break
		var dist: float = other.position.distance_to(c.position)
		if other.look==c.Gear.NATURAL and other.victory>0:
			stare = 0.8
			side = dir
			shake = false
			return
		if dist>320:
			continue
		if other.look==c.Gear.BULK and other.can_check_muscles() and other.idle_seconds>=4.03 and other.idle_seconds<5.25:
			side = dir
			stare = 0.55
			shake = true
			return
		if dist<distance and other.look in [c.Gear.RAT,c.Gear.CUT]:
			candidate = other
			distance = dist
	watched = shaker
	if candidate and cooldown<=0 and stare<=0 and c.can_check_muscles():
		side = 1 if candidate.position.x>=c.position.x else -1
		reaction = Act.OFFER if candidate.look==c.Gear.CUT else Act.GUARD
		remaining = 1.65
		cooldown = 12

static func scoop(c,p: Vector2,tip: Vector2,r: float):
	Art.line(c,[p,tip],DARK,r*0.68)
	Art.line(c,[p,tip],GOLD,r*0.44)
	c.draw_ellipse(tip,r+1,r*0.77+1,DARK,true,-1,true)
	c.draw_ellipse(tip,r,r*0.77,GOLD,true,-1,true)
	c.draw_ellipse(tip+Vector2.UP*r*0.24,r*0.75,r*0.37,LIGHT,true,-1,true)

# The points stay on the rear wall when the tub tips towards the viewer.
static func crown_back(c,depth: float):
	var base := -5.0-depth*2
	var tips := PackedVector2Array([Vector2(-13,base+2),Vector2(-14,-15),Vector2(-6,base-2),Vector2(0,-18),Vector2(6,base-2),Vector2(14,-15),Vector2(13,base+2)])
	c.draw_colored_polygon(tips,GOLD)
	for i in [1,3,5]:
		var apex := tips[i]
		var foot := Vector2(apex.x*0.79,base+1)
		c.draw_colored_polygon(PackedVector2Array([apex,foot,tips[i+1]]),Color("e88b22"))
		c.draw_colored_polygon(PackedVector2Array([tips[i-1],apex,foot]),LIGHT)
	tips.append(tips[0])
	c.draw_polyline(tips,DARK,1.25,true)
	var center := Vector2(0,-5)
	var radius := 1.4+depth*3.6
	c.draw_ellipse(center,14.4,radius+1,DARK,true,-1,true)
	c.draw_ellipse(center,13.4,radius,GOLD,true,-1,true)
	c.draw_ellipse(center,11.8,radius*0.80,Color("421961"),true,-1,true)
	c.draw_ellipse(center+Vector2.DOWN*radius*0.32,10,radius*0.50,Color("7134ad"),true,-1,true)

static func band(c,y: float,bend: float,width: float,col: Color):
	var points := PackedVector2Array()
	for i in 17:
		var x := (i-8)/8.0
		points.append(Vector2(13*x,y+bend*sqrt(1-x*x)))
	c.draw_polyline(points,col,width,true)

static func crown_front(c,depth: float):
	var bend := 1.35+3.3*depth
	var panel := PackedVector2Array()
	for i in 17:
		var x := (i-8)/8.0
		panel.append(Vector2(13*x,-5+bend*sqrt(1-x*x)))
	panel.append(Vector2(13,6))
	panel.append(Vector2(-13,6))
	c.draw_colored_polygon(panel,PURPLE)
	for d in [-1,1]:
		c.draw_line(Vector2(d*11.5,-4),Vector2(d*11.5,5),Color("55218e"),3)
		c.draw_line(Vector2(d*13,-5),Vector2(d*13,6),DARK,1.35,true)
	band(c,-5,bend,2.7,DARK)
	band(c,-5,bend,1.6,LIGHT)
	band(c,5.3,1.35,4,DARK)
	band(c,5.3,1.35,2.3,GOLD)
	band(c,4.8,1.35,0.75,LIGHT)
	var y := 0.9+depth*2
	for d in [-1,1]:
		var p := Vector2(9*d,y-0.5)
		var gem := PackedVector2Array([p+Vector2.UP*2.7,p+Vector2.RIGHT*2.3,p+Vector2.DOWN*2.7,p+Vector2.LEFT*2.3,p+Vector2.UP*2.7])
		c.draw_colored_polygon(gem.slice(0,4),RED)
		c.draw_polyline(gem,GOLD,0.85,true)
		c.draw_line(p+Vector2(-1,0),p+Vector2(0,-1.3),MILK,0.8,true)
	var h := 2.3-depth*0.8
	c.draw_colored_polygon(PackedVector2Array([
		Vector2(-5.9,y-h),Vector2(-3.7,y-h),Vector2(-2.6,y+0.28*h),
		Vector2(-0.9,y-h),Vector2(0.9,y-h),Vector2(2.6,y+0.28*h),
		Vector2(3.7,y-h),Vector2(5.9,y-h),Vector2(3.5,y+h),
		Vector2(1.7,y+h),Vector2(0,y-0.1*h),Vector2(-1.7,y+h),Vector2(-3.5,y+h)
	]),MILK)

static func crown(c):
	crown_back(c,0)
	crown_front(c,0)

static func eyes(c,p: Vector2,s: float,brow: float,flat := false,closed := false):
	for d in [-1,1]:
		var eye := p+Vector2(d*3.4,0)*s
		if closed:
			c.draw_arc(eye,1.8*s,0,PI,12,DARK,s,true)
		else:
			c.draw_ellipse(eye,2.77*s,2.5*s,DARK,true,-1,true)
			c.draw_ellipse(eye,2.4*s,2.1*s,Color.WHITE,true,-1,true)
			c.draw_circle(eye+Vector2.RIGHT*0.8*s,1.3*s,DARK,true,-1,true)
			c.draw_circle(eye+Vector2(0.36,-0.5)*s,0.5*s,Color.WHITE,true,-1,true)
		var b := eye+Vector2(0,-2.5-(brow*2 if d<0 else 0))*s
		var angle: float = 0 if flat else d*0.7
		Art.line(c,[b+Vector2(-2,angle)*s,b+Vector2(2,-angle)*s],DARK,1.3*s)

static func face(c,ink: Color,t: float,flat := false,disgust := false,closed := false):
	c.draw_circle(Vector2(0,0.85),11.5,ink.darkened(0.22),true,-1,true)
	c.draw_circle(Vector2.ZERO,11.5,ink,true,-1,true)
	eyes(c,Vector2(3,0),1.0,0 if flat else 1.0,flat,closed)
	Art.line(c,[Vector2(1,7),Vector2(6,7),Vector2(8,7 if flat else (9 if disgust else 5))],DARK,1.45)
	for d in [-1,1]:
		for i in 4:
			var p := Vector2(4+d*(1+i*2),3.7+sin(t*12+d+i)*0.42+i*0.23)
			c.draw_circle(p+Vector2.DOWN*0.58,2.5-i*0.28,Color("d4bd9e"),true,-1,true)
			c.draw_circle(p,2.5-i*0.28,MILK,true,-1,true)
			c.draw_circle(p-Vector2(0.6,1),0.73,Color.WHITE)
	c.draw_circle(Vector2(9,7),1.25,MILK)

static func bird(c,p: Vector2,t: float,pump: float,brow: float,kneel := 0.0):
	var y := 4*kneel
	var head := p+Vector2(0,-20+y)
	for d in [-1,1]:
		var foot := p+Vector2(d*5,-1)
		Art.line(c,[foot,foot+Vector2(d*2,-6+y)],Color("ff8520"),2.4)
		Art.line(c,[foot,foot+Vector2(-3,0)],Color("ff8520"),2.4)
	c.draw_ellipse(p+Vector2(0,-10+y),8+4*pump,7,GOLD,true,-1,true)
	for d in [-1,1]:
		var joint := p+Vector2(d*(8+10*pump),-9-5*pump+y)
		var fist := joint+Vector2(-d*3,3-14*pump)
		Art.line(c,[p+Vector2(0,-11+y),joint,fist],GOLD,4+3*pump)
		var bicep := joint+Vector2(-d*4,-2)
		c.draw_circle(bicep,3+4.4*pump,GOLD,true,-1,true)
		if pump>0.3:
			c.draw_arc(bicep,5,0.5,2.3,12,Color("d47818"),1.1,true)
			Art.line(c,[bicep+Vector2(-2,-2),bicep,bicep+Vector2(2,-1)],Color("be581c"),1.2)
	c.draw_circle(head,8,GOLD,true,-1,true)
	Art.line(c,[head+Vector2(0,-7),head+Vector2(2,-9)],RED,3)
	eyes(c,head+Vector2(-1,0),0.88,brow,brow<0.2,t>0.996 and t<1.12)
	Art.line(c,[head+Vector2(-6,3),head+Vector2(-1,4),head+Vector2(3,3-brow)],Color("e36215"),2.8)
	if brow>0.8:
		Spark.star(c,head+Vector2(6,-2),2+sin(t*14))

static func label(c,at: Vector2,s: float,value: String):
	c.draw_set_transform(at,0,Vector2.ONE*s*0.55)
	c.draw_rect(Rect2(-62,-17,124,23),DARK)
	c.draw_string(ThemeDB.fallback_font,Vector2(-62,1),value,HORIZONTAL_ALIGNMENT_CENTER,124,16,GOLD)

static func routine(c,origin: Vector2,s: float,ink: Color,t: float,dir: float,act: Act):
	var unit: float = s/c.scale.x
	var zoom := Vector2(dir,1)*unit
	c.draw_set_transform(origin,0,zoom)
	var knight := act==Act.KNIGHT
	var pump := smoothstep(1.03,1.31,t) if knight else 0.0
	var tap := pow(sin(clampf((t-0.31)/0.7,0,1)*TAU),2) if knight else 0.0
	var dig := act==Act.DIG
	var search := smoothstep(0,0.44,t)*(1-smoothstep(3.92,4.36,t)) if dig else 0.0
	var guard := smoothstep(0,0.33,t)*(1-smoothstep(1.22,1.65,t)) if act==Act.GUARD else 0.0
	var panic := 1-smoothstep(0.04,0.25,absf(t-1.08)) if act==Act.COUNT else 0.0
	var hip := Vector2(-14 if knight else 0,-27)
	var neck := hip+Vector2(search*6+tap*4-4*guard,-23+4*search+panic*3)
	var head := neck+Vector2(1,-10)
	var far := ink.darkened(0.22)
	var hand := neck+Vector2(16,19)
	var back := neck+Vector2(-15,18)
	var prop := Vector2.ZERO
	var lift := 0.0
	var hat := head+Vector2(0,-13)
	for d in [-1,1]:
		var foot := hip+Vector2(d*12,23)
		Art.line(c,[hip,hip.lerp(foot,0.5)+Vector2(3,0),foot],ink if d>0 else far,8)
	Art.line(c,[hip,neck],ink,10)

	if knight:
		var arrival := smoothstep(0,0.32,t)
		var chick := Vector2(32+21*(1-arrival),-4*absf(sin(t*29))*(1-arrival))
		bird(c,chick,t,pump,pump,arrival*(1-pump))
		hand = Vector2(10,-47+tap*10).lerp(neck+Vector2(18,-12),pump)
		back = back.lerp(neck+Vector2(-18,-12),pump)
		var bowl := Vector2(21+22*smoothstep(0.52,0.75,t),-44+tap*27)
		if pump<0.99:
			scoop(c,hand,bowl,6*(1-pump))
		if tap>0.65:
			Spark.star(c,bowl+Vector2.UP*6,5)
		for i in 12:
			var ray := Vector2.RIGHT.rotated(TAU*i/12)
			var at := chick+Vector2.UP*14
			if pump>0.1 and ray.y<0.35:
				c.draw_line(at+ray*25,at+ray*(25+9*pump),GOLD,1.6,true)
	elif dig:
		hat = hat.lerp(Vector2(26,-29),search)+Vector2(13,-9)*sin(PI*search)
		back = back.lerp(hat+Vector2(0,8),search)
		hand = hand.lerp(hat+Vector2(0,-3),search)
		var beat := clampf((t-0.54)/0.7,0,3)
		var u := fmod(beat,1.0)
		lift = sin(PI*u)
		prop = hat+Vector2(10*lift-2*sin(TAU*u),1-34*lift)
		var grip := 2.0 if beat<1 else (6.0 if beat<2 else 10.0)
		hand = hand.lerp(prop+Vector2(0,grip*lift),search)
		if t>2.65:
			hand = hand.lerp(Vector2(24,-64),smoothstep(2.65,2.98,t)*(1-smoothstep(3.28,3.54,t)))
	elif act==Act.COUNT:
		var eat := 1-smoothstep(0.05,0.39,absf(t-1.85))
		hand = Vector2(26,-33).lerp(head+Vector2(9,6),eat)
		back = Vector2(12,-33+sin(t*37))
		label(c,origin+Vector2(0,-96)*unit,unit,"198g / 200g" if t<1.9 else "204g / 200g")
		c.draw_set_transform(origin,0,zoom)
	elif act==Act.OFFER:
		var offer := smoothstep(0,0.54,t)*(1-smoothstep(0.96,1.18,t))
		hand = neck+Vector2(12+20*offer,15-9*offer)
		scoop(c,hand,hand+Vector2(14,0),5)
	elif guard>0:
		hand = hand.lerp(hat+Vector2(13,4),guard)
		back = back.lerp(hat+Vector2(-13,4),guard)
	for d in [-1,1]:
		var fist := back if d<0 else hand
		var elbow := neck.lerp(fist,0.5)+Vector2(d*(8+10*pump),8)
		var col := far if d<0 else ink
		Art.line(c,[neck,elbow,fist],col,7.5)
		c.draw_circle(elbow.lerp(neck,0.55),4+5*pump,col,true,-1,true)
	c.draw_set_transform(origin+head*zoom,dir*(0.21*search+0.12*panic),zoom)
	face(c,ink,t,(dig and t>3.47) or panic>0.2,false,act==Act.COUNT and t>1.92)
	c.draw_set_transform(origin+hat*zoom,0,zoom)
	crown_back(c,search)
	c.draw_set_transform(origin,0,zoom)
	if act==Act.COUNT:
		c.draw_rect(Rect2(5,-44,14,18),DARK)
		c.draw_rect(Rect2(7,-42,10,5),Color("91ebcf"))
		for i in 6:
			c.draw_circle(Vector2(8+i%3*4,-34+4*floori(i/3.0)),1.2,GOLD if i==5 else MILK)
		if t<1.31:
			Art.line(c,[hand,Vector2(13+3*sin(t*24),-32+sin(t*37)*3)],ink.lightened(0.18),3)
		elif t<1.9:
			c.draw_ellipse(hand+Vector2(2,-5),5,7,MILK,true,-1,true)
	if dig and t>0.54 and t<2.64:
		var i := floori((t-0.54)/0.7)
		var u := fmod(t-0.54,0.7)/0.7
		c.draw_set_transform(origin+prop*zoom,dir*0.28*sin(TAU*u),zoom*(0.46+0.54*smoothstep(0,0.64,lift)))
		var p := Vector2.ZERO
		if i==0:
			preload("res://skipper.gd").weight(c,p)
			c.draw_circle(Vector2(0,1),3.7,ink,true,-1,true)
		elif i==1:
			c.draw_ellipse(p,9,6,GOLD,true,-1,true)
			c.draw_circle(p+Vector2(-4,-6),5,GOLD,true,-1,true)
			c.draw_circle(p+Vector2(-5,-7),1.1,DARK)
			Art.line(c,[Vector2(-8,-5),Vector2(-12,-5)],Color("ff7820"),2.6)
			c.draw_ellipse(Vector2(2,0),4,2.4,Color("f49b20"),true,-1,true)
		else:
			bird(c,p+Vector2.DOWN*10,t,0,0)
	if dig and t>=2.65 and t<3.49:
		var bowl := hand+Vector2(6,-9)*smoothstep(2.65,2.89,t)*(1-smoothstep(3.28,3.49,t))
		scoop(c,hand,bowl,5)
		if t>2.95 and t<3.32: Spark.star(c,bowl+Vector2(6,-5),4)
	c.draw_set_transform(origin+hat*zoom,0,zoom)
	crown_front(c,search)
	c.draw_set_transform(Vector2.ZERO)
