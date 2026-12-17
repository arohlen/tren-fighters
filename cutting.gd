extends RefCounted

const Art = preload("res://old_school.gd")
const Food = preload("res://bulk.gd")
const DARK := Color("201932")
const PLUM := Color("765181")
const BLUE := Color("75e4ff")
const GOLD := Color("ffdb51")
const RANGE := 320.0

var time := 0.0
var sway := 0.0
var speed := 0.0
var land := 0.0
var in_air := false
var running := 0.0
var attention := 0.0
var side := 1.0

func notice(dir: float,duration: float):
	side = dir
	attention = maxf(attention,duration)

func tick(c,dt: float):
	time += dt
	attention = maxf(0,attention-dt)
	running = running+dt if absf(c.velocity.x)>180 else 0.0
	land = 0.42 if in_air and c.visual_grounded() else maxf(0,land-dt)
	in_air = not c.visual_grounded()
	var target := clampf(-c.velocity.x/34,-12,12)+sin(time*4)
	speed += (target-sway)*155*dt
	speed *= exp(-9*dt)
	sway = clampf(sway+speed*dt,-15,15)
	var nearest := RANGE*RANGE
	var arena = c.get_parent()
	if not ("players" in arena):
		return
	for other in arena.players:
		if other.look!=c.Gear.BULK or not other.can_check_muscles() or other.victory>0:
			continue
		if other.idle_seconds<4.03 or other.idle_seconds>=5.25:
			continue
		var distance: float = c.position.distance_squared_to(other.position)
		if distance<nearest:
			nearest = distance
			notice(1.0 if other.position.x>=c.position.x else -1.0,0.65)

static func drop(c,p: Vector2,r: float):
	if r<0.05:
		return
	c.draw_colored_polygon(PackedVector2Array([p+Vector2(-r,0),p+Vector2(0,-2*r),p+Vector2(r,0)]),BLUE)
	c.draw_circle(p,r,BLUE,true,-1,true)
	c.draw_circle(p-Vector2.ONE*r*0.35,r*0.35,Color.WHITE,true,-1,true)

static func face(c,ink: Color,t: float,want := 0.0,tear := 0.0,shake := 0.0,happy := false,chew := 0.0):
	# Keep the normal 23-unit head. Only the fine eye details change with zoom.
	c.draw_circle(Vector2.ZERO,11.5,ink,true,-1,true)
	var shadow := ink.darkened(0.32)
	for d in [-1,1]:
		var cheek := Vector2(3+7*d,5+shake*d)
		c.draw_colored_polygon(PackedVector2Array([cheek+Vector2(-2*d,-1),cheek+Vector2(d,-2),cheek+Vector2(-d,3)]),shadow)
		var eye := Vector2(3.2+d*4,-1)
		var h := 2.45+want*1.65
		if happy:
			c.draw_arc(eye,2.4,PI,TAU,16,DARK,1.3,true)
			continue
		c.draw_ellipse(eye+Vector2(0,1.5),3.7,h+0.45,PLUM,true,-1,true)
		# A slow, exhausted blink leaves the eye bags visible.
		var blink := 1-smoothstep(0.035,0.15,absf(fmod(t,4.7)-2.4))
		if blink>0 and want<=0 and tear<=0:
			h = lerpf(h,0.3,blink)
			if blink>0.85:
				c.draw_line(eye+Vector2(-3,0),eye+Vector2(3,0.5),DARK,1.4,true)
				continue
		c.draw_ellipse(eye,3.8,h+0.45,DARK,true,-1,true)
		c.draw_ellipse(eye,3.25,h,Color("ffe5e2"),true,-1,true)
		var pupil := eye+Vector2(0.4+want*0.35,0.45-want)
		c.draw_circle(pupil,minf(h,1.43+want*1.3),DARK,true,-1,true)
		c.draw_circle(pupil+Vector2(0.48,-0.63),0.52+want*0.45,Color.WHITE,true,-1,true)
		if absf(c.get_global_transform_with_canvas().get_scale().x)>1.4 and want<0.5:
			var corner := eye+Vector2(-2.95,0)
			c.draw_polyline(PackedVector2Array([corner,corner+Vector2(0.9,-0.35),corner+Vector2(1.4,0.4)]),Color("da4c68"),0.45,true)
		var brow := eye+Vector2(0,-h-0.8)
		c.draw_line(brow+Vector2(-3,0.55-d*want),brow+Vector2(3,0.55+d*want),DARK,1.2,true)
	for i in 4:
		var root := Vector2(-9+i*2,-6-i*1.25)
		var end := root+Vector2(-4+i,-4-i*0.5+sin(t*4+i))
		Art.line(c,[root,root+Vector2(-1,-4),end],DARK,1.35)
	Art.line(c,[Vector2(-10,-2),Vector2(-11,-7),Vector2(-9,-10)],DARK,2.4)
	c.draw_arc(Vector2(4,4 if happy else 9),3.5,0 if happy else PI,PI if happy else TAU,18,DARK,1.35,true)
	if chew>0:
		c.draw_ellipse(Vector2(5,6),3*chew,3.5*chew,DARK,true,-1,true)
	if want>0:
		for x in [-1,7]:
			c.draw_arc(Vector2(x,0),2.8,0.65,2.5,12,BLUE,want*1.4,true)
	if tear>0 and tear<1:
		drop(c,Vector2(-2,4+12*tear*tear),2*sin(PI*tear))

static func tape(c,p: Vector2,end: Vector2):
	var mid := p.lerp(end,0.5)+Vector2(2,2)
	var pts := [p,mid,end]
	Art.line(c,pts,DARK,4)
	Art.line(c,pts,GOLD,2.8)
	for i in 7:
		var from: Vector2 = p if i<4 else mid
		var to: Vector2 = mid if i<4 else end
		var tick := from.lerp(to,(i%4)*0.25)
		c.draw_line(tick,tick+from.direction_to(to).orthogonal()*(1.3 if i%2 else 0.9),DARK,0.55,true)

static func torso(c,ink: Color,height: float,lag: float,pump := 0.0,measure := 0.0):
	var width := 4.7+pump*4
	var rows := 4 if pump>0.4 else 3
	var gap := height*0.7/rows
	c.draw_ellipse(Vector2(0,-height*0.51),width+0.6,height*0.51,ink,true,-1,true)
	for d in [-1,1]:
		for i in rows:
			var p := Vector2(d*width*0.48,-height*0.76+i*gap)
			c.draw_ellipse(p,width*0.52,gap*0.52,ink.darkened(0.29),true,-1,true)
			c.draw_ellipse(p+Vector2(0,-0.5),width*0.44,gap*0.44,ink.lightened(0.08),true,-1,true)
	var knot := Vector2(-5,-1)
	tape(c,knot,Vector2(-8+lag-12*measure,13-14*measure))
	c.draw_rect(Rect2(-6,-3,12,4),GOLD)
	for i in 5:
		c.draw_line(Vector2(i*2-4,-3),Vector2(i*2-4,-1),DARK,0.7,true)

static func readout(c,at: Vector2,s: float,label: String):
	c.draw_set_transform(at,0,Vector2.ONE*s*0.55)
	c.draw_rect(Rect2(-47,-17,94,23),DARK)
	c.draw_string(ThemeDB.fallback_font,Vector2(-47,1),label,HORIZONTAL_ALIGNMENT_CENTER,94,17,GOLD)

static func scale_art(c,p: Vector2):
	c.draw_rect(Rect2(p-Vector2(12,0),Vector2(24,7)),Color("466680"))
	Art.line(c,[p+Vector2(-12,0),p+Vector2(12,0)],Color("d4e4ee"),3)
	c.draw_rect(Rect2(p+Vector2(-5,2),Vector2(10,4)),DARK)
	c.draw_line(p+Vector2(-3,4),p+Vector2(3,4),BLUE,1.5)

static func routine(c,origin: Vector2,s: float,ink: Color,t: float,side_dir: float,win: bool,dream := false):
	var unit: float = s/c.scale.x
	var zoom := Vector2(side_dir,1)*unit
	c.draw_set_transform(origin,0,zoom)
	var far := ink.darkened(0.25)
	var pump := smoothstep(0.51,0.78,t)*(1-smoothstep(1.21,1.42,t)) if win else 0.0
	var collapse := smoothstep(1.32,1.69,t) if win else 0.0
	var reach := smoothstep(0.5,1.76,t)*(1-smoothstep(1.89,2.4,t)) if dream else 0.0
	var slump := smoothstep(1.82,2.34,t)*(1-smoothstep(2.89,3.4,t)) if dream else 0.0
	var hip := Vector2(0,-27+21*collapse)
	var neck := hip+Vector2(3+8*reach-5*pump+7*slump+14*collapse,-20-6*pump+6*slump+14*collapse)
	if win:
		var cramp := sin(PI*smoothstep(1.17,1.47,t))
		neck += Vector2(4,6)*cramp
	var head := neck+Vector2(3,-9+slump*3+collapse*5)
	var measure := smoothstep(0,0.24,t)*(1-smoothstep(0.46,0.63,t)) if win else 0.0
	if pump>0:
		for i in 14:
			var ray := Vector2.RIGHT.rotated(TAU*i/14+t*0.8)
			c.draw_line(neck+ray*20,neck+ray*(20+21*pump),Color(GOLD,pump),2.2,true)
	for d in [-1,1]:
		var foot := Vector2(12*d,-4).lerp(Vector2(-17,d*2-6),collapse)
		Art.line(c,[hip,hip.lerp(foot,0.5)+Vector2(3,0),foot],far if d<0 else ink,6.6)
	Art.line(c,[hip,neck],ink,9)
	c.draw_set_transform(origin+hip*zoom,side_dir*(hip.direction_to(neck).angle()+PI/2),zoom)
	torso(c,ink,hip.distance_to(neck),sin(t*4),pump,measure)
	c.draw_set_transform(origin,0,zoom)
	var hand := neck+Vector2(15,18)
	var rice := Vector2.ZERO
	var back := neck+Vector2(-16,18)
	var chew := 0.0
	if win:
		back = back.lerp(hip+Vector2(-20,-2),measure).lerp(neck+Vector2(-19,-16),pump)
		hand = hand.lerp(hip+Vector2(6,-2),measure).lerp(neck+Vector2(19,-16),pump)
		back = back.lerp(hip+Vector2(-7,-3),collapse)
		hand = hand.lerp(hip+Vector2(22,2),collapse)
		if t>0.23 and t<1.24:
			readout(c,origin+Vector2(0,-88)*unit,unit,"−0.1 cm")
			c.draw_set_transform(origin,0,zoom)
		if t>1.17 and t<1.47:
			for i in 3:
				c.draw_arc(hip+Vector2(0,-7),10+i*4,-0.6,0.6,9,GOLD,1.6,true)
	elif dream:
		var appear := smoothstep(0.03,0.44,t)*(1-smoothstep(1.71,1.85,t))
		var food := Vector2(48,-45+3*sin(t*4))
		if appear>0:
			c.draw_set_transform(origin+food*zoom,0,zoom*appear*0.8)
			Food.burger(c,3)
			for i in 5:
				preload("res://natural.gd").star(c,Vector2(0,-10)+Vector2.RIGHT.rotated(t+i*TAU/5)*22,3+sin(t*7+i))
			c.draw_set_transform(origin,0,zoom)
		hand = hand.lerp(food+Vector2(-16,-5),reach)
		back = back.lerp(neck+Vector2(-22,13),reach)
	else:
		var scale_pos := Vector2(29,-35)
		var show := smoothstep(0,0.31,t)*(1-smoothstep(2.67,3.02,t))
		var grain := scale_pos+Vector2(0,-3)
		var eat := smoothstep(2,2.45,t)
		var pinch := smoothstep(0.92,1.18,t)*(1-smoothstep(1.22,1.54,t))
		hand = hand.lerp(scale_pos+Vector2(0,7),show)
		hand += Vector2(sin(t*48),cos(t*35))*show*0.85
		back = back.lerp(grain+Vector2(0,-3),smoothstep(0,0.3,t)*(1-smoothstep(0.31,0.57,t))+pinch+smoothstep(1.78,2,t)*(1-smoothstep(2.46,2.78,t)))
		back = back.lerp(head+Vector2(8,6),eat*(1-smoothstep(2.47,2.79,t)))
		back += Vector2(cos(t*44),sin(t*39))*show
		chew = 1-smoothstep(0,0.16,absf(t-2.44))
		if show>0:
			c.draw_set_transform(origin+scale_pos*zoom,0,zoom*show)
			scale_art(c,Vector2.ZERO)
			c.draw_set_transform(origin,0,zoom)
			rice = grain.lerp(head+Vector2(8,6),eat)
			if t>0.33 and t<2.13:
				readout(c,origin+Vector2(30*side_dir,-80)*unit,unit,"1 g" if t<1.2 else "0.5 g")
				c.draw_set_transform(origin,0,zoom)
	for d in [-1,1]:
		var fist := back if d<0 else hand
		var elbow := neck.lerp(fist,0.5)+Vector2(d*(6+10*pump),8-5*collapse)
		var col := far if d<0 else ink
		Art.line(c,[neck,elbow,fist],col,6.5)
		c.draw_circle(elbow.lerp(neck,0.42),3.3+5*pump,col,true,-1,true)
	if not win and not dream:
		if t>0.1 and t<2.45:
			c.draw_ellipse(rice,3.5 if t<1.2 else 1.8,1.4,Color.WHITE,true,-1,true)
		if t>=1.2 and t<1.7:
			var u := t-1.2
			c.draw_ellipse(rice+Vector2(4+47*u,127*u*u-46*u),1.8,1.35,Color.WHITE,true,-1,true)
	var nod := 0.26*sin(PI*smoothstep(1.38,1.78,t)) if not dream and not win else 0.0
	c.draw_set_transform(origin+head*zoom,side_dir*(0.2+nod+slump*0.35-0.23*pump+collapse*0.88),zoom)
	face(c,ink,t,reach,clampf(t-2.16,0,1) if dream else 0.0,0,false,chew)
	c.draw_set_transform(Vector2.ZERO)
