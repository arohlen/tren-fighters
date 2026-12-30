extends RefCounted

const Art = preload("res://old_school.gd")
const DARK := Color("261930")
const GOLD := Color("ffb536")
const RED := Color("e73139")
const BUN := Color("ed8a38")
const GREEN := Color("74ce48")
const CREAM := Color("ffefbf")
const BURP := 3.28

var lag := Vector2.ZERO
var spring := Vector2.ZERO
var cheeks := 0.0
var hair_lag := 0.0
var ripple := 0.0
var fry := 0.0
var fry_at := Vector2.ZERO
var jumps := 0
var flying := false
var hungry := 0.0
var gaze := 1.0

func tick(c,dt: float):
	fry = maxf(0,fry-dt)
	hungry = maxf(0,hungry-dt)
	ripple = maxf(0,ripple-dt)
	if not flying and c.velocity.y < -400:
		jumps += 1
		if jumps%2==1:
			fry = 0.48
			fry_at = c.position+Vector2(-9*c.facing,-26)
	if flying and c.visual_grounded():
		ripple = 0.5
		spring.y += 84
	flying = not c.visual_grounded()
	var target: Vector2 = -c.velocity*Vector2(0.011,0.009)
	target.y += sin(c.phase*2)*c.stride*3
	spring += (target-lag)*170*dt
	spring *= exp(-8*dt)
	lag = (lag+spring*dt).limit_length(6)
	cheeks = lerpf(cheeks,lag.y*0.36+sin(c.phase*2+1)*c.stride,1-exp(-18*dt))
	hair_lag = lerpf(hair_lag,clampf(-spring.y*0.04,-2,2),1-exp(-15*dt))

static func stomach(c,p: Vector2,ink: Color,size: float,stretch: float):
	c.draw_ellipse(p,size+stretch,size-stretch,ink,true,-1,true)
	c.draw_ellipse(p+Vector2(size*0.6,2),1.25,1.8,ink.darkened(0.35),true,-1,true)
	c.draw_arc(p,size-stretch-2,1.05,2.18,16,ink.darkened(0.13),1.1,true)

static func face(c,ink: Color,wobble: float,disgust := false,bite := 0.0,love := 0.0,full := 0.0,bounce := 0.0,notice := false):
	c.draw_ellipse(Vector2(1,8),10,6,ink.darkened(0.14),true,-1,true)
	c.draw_circle(Vector2.ZERO,11.5,ink,true,-1,true)
	for d in [-1,1]:
		c.draw_circle(Vector2(2+d*(7+full*2),4+wobble*d+full),5.6+full*3,ink,true,-1,true)
		c.draw_ellipse(Vector2(2+d*(8+full*3),5+wobble*d+full),2.6,1.3,Color("ff897880"),true,-1,true)
		var eye := Vector2(4+d*4,-1)
		if notice:
			c.draw_circle(eye,2.1,Color.WHITE,true,-1,true)
			c.draw_circle(eye+Vector2(0.5,0.9),1.25,DARK,true,-1,true)
			c.draw_circle(eye+Vector2(0.85,0.28),0.48,Color.WHITE,true,-1,true)
		elif love>0:
			c.draw_circle(eye,1.7,DARK,true,-1,true)
			c.draw_circle(eye+Vector2(0.5,-0.5),0.7,Color.WHITE)
		else:
			c.draw_arc(eye,1.8,PI,TAU,10,DARK,1.3,true)
		if disgust:
			c.draw_line(eye+Vector2(-2,-4+d),eye+Vector2(2,-4-d),DARK,1.5,true)
	var hair := PackedVector2Array([Vector2(-11,1),Vector2(-14,-7),Vector2(-10,-6),Vector2(-15,-13),Vector2(-7,-12),Vector2(-9,-17),Vector2(-2,-14),Vector2(3,-18),Vector2(4,-14),Vector2(11,-15),Vector2(9,-11),Vector2(14,-7),Vector2(6,-8),Vector2(7,-5),Vector2(-1,-8),Vector2(-4,-4),Vector2(-6,-7)])
	var rounded := PackedVector2Array()
	for i in hair.size():
		var p := hair[i]
		if p.y< -11:
			p.y += bounce*(1.1+0.25*sin(i))
		rounded.append(p.lerp(hair[i-1],0.24))
		rounded.append(p.lerp(hair[(i+1)%hair.size()],0.24))
	hair = rounded
	c.draw_colored_polygon(hair,Color("492638"))
	hair.append(hair[0])
	c.draw_polyline(hair,DARK,1.5,true)
	Art.line(c,[Vector2(-8,-9),Vector2(-4,-11),Vector2(1,-10)],Color("794235"),1.5)
	Art.line(c,[Vector2(2,-11),Vector2(4,-12),Vector2(7,-12)],Color("905033"),1.1)
	c.draw_arc(Vector2(4,6 if disgust else 3),3.1,PI if disgust else 0.0,TAU if disgust else PI,12,DARK,1.4,true)
	if bite>0:
		c.draw_ellipse(Vector2(6,5),4*bite,5*bite,DARK,true,-1,true)
	Art.line(c,[Vector2(8,5),Vector2(10,6),Vector2(9,8)],RED,1.6)
	c.draw_circle(Vector2(10,6),0.64,Color("ffb480"),true,-1,true)
	if love>0:
		var u := 1-love
		Art.line(c,[Vector2(5,6),Vector2(5,7+8*sin(PI*u))],Color("97e6ff"),1.8)
		for i in 3:
			var v := clampf(u*1.5-i*0.21,0,1)
			var r := 3*sin(v*PI)
			if r>0:
				var p := Vector2(13+i*11,-11-23*v)
				for d in [-1,1]:
					c.draw_circle(p+Vector2(d*0.78,-0.5)*r,r*0.91,Color("ff4274"),true,-1,true)
				c.draw_colored_polygon(PackedVector2Array([p+Vector2(-1.6,0)*r,p+Vector2(1.6,0)*r,p+Vector2(0,1.8)*r]),Color("ff4274"))

static func burger(c,layers: int):
	Art.line(c,[Vector2(-11,0),Vector2(11,0)],BUN,6)
	for i in layers:
		var p := Vector2(0,-4-i*5)
		Art.line(c,[p+Vector2(-12,0),p+Vector2(12,0)],Color("642e22"),4.6)
		Art.line(c,[p+Vector2(-13,-2),p+Vector2(-6,-2),p+Vector2(-3,0),p+Vector2(1,-2),p+Vector2(13,-2)],Color("ffd238"),1.9)
	var y := -3-layers*5
	Art.line(c,[Vector2(-12,y),Vector2(12,y)],RED,2.6)
	Art.line(c,[Vector2(-14,y-2),Vector2(-9,y-3),Vector2(-4,y-1),Vector2(4,y-3),Vector2(13,y-2)],GREEN,3)
	c.draw_ellipse(Vector2(0,y-4),14,6,BUN,true,-1,true)
	for i in 6:
		c.draw_ellipse(Vector2(-9+i*3.6,y-6+i%2*2),1.1,0.55,CREAM,true,-1,true)

static func tray(c):
	c.draw_rect(Rect2(-15,-4,30,10),DARK)
	c.draw_rect(Rect2(-14,-3,28,8),Color("93abc0"))
	c.draw_ellipse(Vector2(-8,-4),6,4,CREAM,true,-1,true)
	Art.line(c,[Vector2(-1,-3),Vector2(3,-6)],BUN,5)
	for i in 3:
		c.draw_circle(Vector2(7+2*i,-5+i%2*2),3,GREEN,true,-1,true)

static func routine(c,origin: Vector2,s: float,ink: Color,t: float,side: float,win: bool,watch := false):
	var zoom: Vector2 = Vector2(side,1)*s/c.scale.x
	c.draw_set_transform(origin,0,zoom)
	var far := ink.darkened(0.24)
	var toss := smoothstep(0.66,0.95,t) if not win else 0.0
	var feed := smoothstep(1.03,1.39,t)*(1-smoothstep(2.36,2.6,t)) if not win else 0.0
	var bites := clampi(floori((t-1.11)/0.38),0,3) if not win else 0
	var growth := 0.0
	var bite := 0.0
	if not win:
		for i in 3:
			var u := t-1.49-i*0.38
			growth += smoothstep(0,0.12,u)*(1-smoothstep(4.76,5.4,t))
			bite = maxf(bite,1-smoothstep(0,0.16,absf(u)))
	var burp := 1-smoothstep(0.04,0.19,absf(t-BURP-0.07))
	var notice := smoothstep(3.55,3.78,t)*(1-smoothstep(4.12,4.4,t))
	var pickup := smoothstep(4.03,4.47,t)
	var full := growth/3*(1-smoothstep(2.95,3.34,t))
	bite = maxf(maxf(bite,burp*0.78),1-smoothstep(0,0.14,absf(t-4.48)))
	var step := smoothstep(0,0.22,t) if win else 0.0
	var jump := sin(PI*smoothstep(0.98,1.39,t)) if win else 0.0
	var squash := sin(PI*smoothstep(1.38,1.6,t)) if win else 0.0
	var thumb := smoothstep(1.43,1.65,t) if win else 0.0
	var base := Vector2(-17*(1-step) if win else 0,-24*jump-(7*step if win and t<1 else 0))
	var hip := base+Vector2(0,-27+5*squash)
	var settle := smoothstep(4.85,5.4,t)
	var neck := hip+Vector2(-4-4*feed,-21-2*growth).lerp(Vector2(0,-21),settle)
	var head := neck+Vector2(3,-8-3*bite)
	if win:
		scale_gag(c,origin,zoom,t)
	for d in [-1,1]:
		var foot := base+Vector2(d*12,-4-4*jump)
		if win and t<0.22:
			foot.y -= 9*sin(PI*smoothstep(0,0.22,t)) if d>0 else 0
		Art.line(c,[hip,hip.lerp(foot,0.5)+Vector2(5,0),foot],ink if d>0 else far,8)
	Art.line(c,[neck,neck+Vector2(-16,9),hip+Vector2(-18-4*settle,-1)],far,8)
	stomach(c,hip+Vector2(4,-5),ink,17+growth*3.35,squash*4-2*jump+bite*1.5+burp*1.8)
	var tilt := 0.34 if (win and t<1.53) or (not win and t<0.7) else -0.08
	if watch:
		tilt += 0.48*smoothstep(0.7,0.91,t)*(1-smoothstep(1.03,1.18,t))
		notice = maxf(notice,smoothstep(0.7,0.8,t)*(1-smoothstep(1.27,1.4,t)))
	c.draw_set_transform(origin+head*zoom,side*(tilt-0.18*bite+0.5*notice),zoom)
	face(c,ink,1.5*bite,not win and t<0.72,bite,0,full,2*bite-2*squash+jump,notice>0.3)
	c.draw_set_transform(origin,0,zoom)
	var hand := hip+Vector2(23,-2)
	if win:
		hand = hand.lerp(neck+Vector2(34,-3),thumb)
		if thumb>0:
			Art.line(c,[hand,hand+Vector2(-2,-10*thumb)],ink.lightened(0.12),5)
			for i in 3:
				var ray := Vector2.RIGHT.rotated(-1.2+i*0.65)
				c.draw_line(hand+ray*10,hand+ray*(10+thumb*5),GOLD,1.4,true)
	else:
		var meal := Vector2(30,-39).lerp(head+Vector2(-9,-20),toss)
		hand = hand.lerp(meal,1-smoothstep(0.9,1.14,t))
		if t<1.45 and not watch:
			var flight := maxf(0,t-0.92)
			meal += Vector2(-140*flight,350*flight*flight-48*flight)
			c.draw_set_transform(origin+meal*zoom,-side*flight*13,zoom)
			tray(c)
		var food := Vector2(31,-18).lerp(head+Vector2(32-bite*13,23-4*bites),feed)
		if watch:
			food = Vector2(30,-18).lerp(food,smoothstep(1.25,1.49,t))
			hand = food+Vector2(1,4)
		hand = hand.lerp(food+Vector2(1,4),feed)
		if (watch or t>1.03) and bites<3:
			var size := smoothstep(0,0.25,t) if watch else smoothstep(1.03,1.25,t)
			c.draw_set_transform(origin+food*zoom,0,zoom*maxf(0.01,size))
			burger(c,3-bites)
		c.draw_set_transform(origin,0,zoom)
		for i in 3:
			preload("res://gym_rat.gd").crumbs(c,head+Vector2(10,4),t-1.49-i*0.38)
		if t>BURP and t<BURP+0.4:
			var u := (t-BURP)/0.4
			for i in 3:
				var puff := head+Vector2(14+21*u+i*3,5-9*u-i*3)
				c.draw_circle(puff,(2+i)*sin(PI*u),Color(CREAM,0.72*(1-u)),true,-1,true)
		var rub := smoothstep(2.35,2.65,t)*(1-smoothstep(3.62,4.03,t))
		hand = hand.lerp(hip+Vector2(5+8*cos(t*10),-3+5*sin(t*10)),rub)
		var stuck := Vector2(23,-36)
		var pinch := stuck.lerp(head+Vector2(13,9),pickup)+Vector2(8*sin(PI*pickup),0)
		hand = hand.lerp(pinch+Vector2(2,5),smoothstep(3.64,4.03,t)*(1-smoothstep(4.54,4.91,t)))
		if t>=2.23 and t<4.53:
			var drop := smoothstep(2.23,2.58,t)
			var center := Vector2(14,-53).lerp(pinch,drop)+Vector2(5,-4)*sin(PI*drop)
			var end := Vector2.UP.rotated(0.85+drop*PI*2-pickup*1.75)*5.5*(1-smoothstep(4.41,4.53,t))
			var edge := end.orthogonal().normalized()
			c.draw_line(center-end,center+end,BUN,4.5,true)
			c.draw_line(center-end,center+end,GOLD,3.3,true)
			c.draw_line(center-end+edge,center+end+edge,CREAM,0.75,true)
		preload("res://gym_rat.gd").crumbs(c,head+Vector2(9,4),t-4.49)
	var elbow := hip+Vector2(3,6)
	if not win:
		elbow += Vector2(-13,-3)*smoothstep(2.38,2.65,t)*(1-smoothstep(3.68,4.1,t))
		elbow += Vector2(2,-11)*smoothstep(4.06,4.46,t)*(1-smoothstep(4.52,4.92,t))
		elbow = elbow.lerp(hip+Vector2(14,-10),settle)
	var arm := [neck+Vector2(-2+13*settle,9),elbow,hand]
	Art.line(c,arm,ink.darkened(0.16),9.2)
	Art.line(c,arm,ink.lightened(0.12),8)
	c.draw_circle(hand,5,ink.lightened(0.12),true,-1,true)
	c.draw_set_transform(Vector2.ZERO)

static func scale_gag(c,origin: Vector2,zoom: Vector2,t: float):
	if t<1:
		c.draw_rect(Rect2(-23,-8,46,9),DARK)
		c.draw_rect(Rect2(-22,-7,44,6),Color("b9cada"))
		for d in [-1,1]:
			c.draw_rect(Rect2(13*d-6,-7,12,3),Color("586582"))
		c.draw_circle(Vector2(0,-7),6,DARK,true,-1,true)
		c.draw_circle(Vector2(0,-7),4.8,CREAM,true,-1,true)
		var angle := 2.8*t-1.4+TAU*3*smoothstep(0.32,0.8,t)
		c.draw_line(Vector2(0,-7),Vector2(0,-7)+Vector2.UP.rotated(angle)*4,RED,1.6,true)
		if t>0.72:
			for d in [-1,1]:
				c.draw_polyline(PackedVector2Array([Vector2(7*d,-7),Vector2(11*d,-4),Vector2(9*d,-3),Vector2(13*d,0)]),DARK,1.2,true)
		c.draw_set_transform(origin+Vector2(0,-86)*zoom,0,Vector2.ONE*absf(zoom.x)*0.63)
		var label: String = ["120 KG","180 KG","250 KG","ERROR"][mini(3,int(t*4))]
		c.draw_rect(Rect2(-47,-18,94,25),DARK)
		c.draw_string(ThemeDB.fallback_font,Vector2(-47,1),label,HORIZONTAL_ALIGNMENT_CENTER,94,18,RED if t>=0.75 else GREEN)
		c.draw_set_transform(origin,0,zoom)
	else:
		var u := t-1
		c.draw_arc(Vector2.ZERO,2+u*100,PI,TAU,32,Color(GOLD,1-smoothstep(0,0.35,u)),2,true)
		for i in 12:
			var p := Vector2((i-5.5)*22*u,180*u*u-(65+i%5*21)*u)
			c.draw_rect(Rect2(p,Vector2(5,3)),GOLD if i%2 else Color("b9cada"))

