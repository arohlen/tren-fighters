extends Node2D

# Actors share a local baseline. The shower upright hides the right entrance.
const INK := Color("583038")
const SUN := Color("ffd16c")
const IVORY := Color("fff0c9")
const BLUE := Color("266079")
const AQUA := Color("5ccac1")
const RED := Color("ca4733")
const TAN := Color("cf6941")
const PEACH := Color("ffaf68")
const DOG_START := 31.0
const PHOTO_START := 38.0
var time := 0.0

func seek(t: float):
	time = fposmod(t,48)
	queue_redraw()

func dot(p: Vector2,r: float,c: Color):
	draw_circle(p,r,c,true,-1,true)

func bar(a: Vector2,b: Vector2,r: float,c: Color):
	draw_line(a,b,c,2*r,true)
	dot(a,r,c)
	dot(b,r,c)

func limb(a: Vector2,b: Vector2,r: float,c: Color):
	bar(a,b,r+0.68,INK)
	bar(a,b,r,c)

func ground(x: float,y: float,size: float,span: float):
	draw_set_transform(Vector2(x,y),0,Vector2(size,size*0.12))
	dot(Vector2(-4,0),span,Color("71314559"))
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*size)

# Keep the boardwalk itself out of the actor contrast pass.
func _ready():
	var deck := Node2D.new()
	deck.show_behind_parent = true
	deck.draw.connect(draw_deck.bind(deck))
	add_child(deck)

func draw_deck(deck: Node2D):
	# Continue the promenade across the storefronts under the near lane.
	deck.draw_colored_polygon(PackedVector2Array([Vector2(0,480),Vector2(179,471),Vector2(344,460),Vector2(344,499),Vector2(0,499)]),Color("ffcca1"))
	for i in 4:
		deck.draw_line(Vector2(0,481+i*9),Vector2(344,460+i*10),Color("ad674369"),1.1,true)
	for i in 7:
		deck.draw_line(Vector2(12+i*52,480-3*i),Vector2(-12+i*54,499),Color("ad674342"),1,true)
	deck.draw_line(Vector2(0,480),Vector2(344,460),IVORY,1.3,true)
	deck.draw_line(Vector2(0,498),Vector2(344,498),Color("a96a4d"),2,true)

func _draw():
	var t := time
	if t<7:
		skater(t)
	if t>4.5 and t<10.5:
		cyclist(t-4.5)
	if t>=8.5 and t<15.5:
		surfer((t-8.5)*1.57)
	if t>=DOG_START and t<PHOTO_START:
		walk_dog(t-DOG_START)
	if t>=PHOTO_START:
		photos((t-PHOTO_START)*1.3)
	draw_set_transform(Vector2.ZERO)

func skater(t: float):
	var phase := 4.7*t
	var x := -34+60*t-2*sin(phase)
	ground(x,492-0.038*x,1.04-0.0007*x,19)
	var hip := Vector2(-1,-23+1.9*sin(2*phase))
	for side: int in [-1,1]:
		var stride := sin(phase)*side
		var knee := hip+Vector2(4+6*stride,10)
		var shoe := Vector2(13*stride-4,-4-6*maxf(0,-stride))
		limb(hip,knee,3.3,TAN)
		limb(knee,shoe,2.4,PEACH)
		bar(shoe,shoe.lerp(knee,0.54),2.6,IVORY)
		limb(shoe,shoe+Vector2(5,0),1.9,RED)
		for j in [0,5]:
			dot(shoe+Vector2(j,3),1.65,INK)
			dot(shoe+Vector2(j,3),0.95,SUN)
	var neck := hip+Vector2(5,-16)
	limb(hip,neck,4.7,RED)
	limb(hip+Vector2(-3,1),hip+Vector2(3,1),3.7,BLUE)
	bar(hip+Vector2(-4,-3),hip+Vector2(4,-3),0.9,SUN)
	var head := neck+Vector2(2,-6)
	for i in 7:
		dot(head+Vector2(-4-i*2.35,-3+0.75*i+2*sin(phase-i*0.7)),4-i*0.39,SUN)
	dot(head,6.6,INK)
	dot(head,5.9,PEACH)
	bar(head+Vector2(-3,-4),head+Vector2(3,-5),2.8,SUN)
	bar(head+Vector2(1,-1),head+Vector2(6,-1),1.4,INK)
	bar(head+Vector2(2,-1),head+Vector2(3,-2),0.65,AQUA)
	draw_arc(head+Vector2(3,1),2,0.2,1.6,6,IVORY,0.95,true)
	bar(head+Vector2(-5,-1),head+Vector2(-5,1),1.9,BLUE)
	dot(head-Vector2(5,0),1.1,AQUA)
	for side: int in [-1,1]:
		var elbow := neck+Vector2(9*side,7+2*sin(phase))
		limb(neck,elbow,2.2,TAN)
		limb(elbow,elbow+Vector2(8*side,-4+side*5*cos(phase)),1.8,PEACH)

func cyclist(t: float):
	var x := 393-77*t
	ground(x,489-0.052*x,0.82,34)
	var axle := Vector2(0,-11)
	for side: int in [-1,1]:
		var hub := axle+Vector2(19*side,0)
		draw_arc(hub,12,0,TAU,32,INK,2.6,true)
		draw_arc(hub,10,0,TAU,32,IVORY,1,true)
		for i in 4:
			draw_line(hub,hub+Vector2.from_angle(i*PI/2-t*7.8)*10,Color("77473699"),1,true)
		bar(hub,Vector2(side*11,-27),1.6,BLUE)
		bar(hub,axle,1.4,BLUE)
	bar(axle,Vector2(-11,-27),1.6,BLUE)
	bar(Vector2(-11,-27),Vector2(11,-27),1.6,AQUA)
	bar(Vector2(-14,-32),Vector2(-19,-32),1.7,INK)
	bar(Vector2(5,-28),Vector2(15,-28),1.6,INK)
	draw_arc(axle,5,0,TAU,16,IVORY,1,true)
	limb(Vector2(9,-30),Vector2(-6,-45),5.5,SUN)
	limb(Vector2(-7,-44),Vector2(-16,-32),2,TAN)
	dot(Vector2(-10,-51),6.5,INK)
	dot(Vector2(-11,-50),5.2,PEACH)
	bar(Vector2(-15,-55),Vector2(-6,-56),2.9,RED)
	bar(Vector2(-16,-51),Vector2(-10,-51),1.4,INK)
	dot(Vector2(-13,-51),0.8,AQUA)
	bar(Vector2(-18,-54),Vector2(-12,-54),0.95,RED)
	bar(Vector2(-6,-39),Vector2(1,-32),1.1,IVORY)
	for side: int in [-1,1]:
		var foot := axle+Vector2.from_angle(-t*7.8)*6*side
		var knee := (foot+Vector2(9,-30))*0.5+Vector2(-9,side*sin(t*7.8)*3)
		limb(Vector2(9,-30),knee,3.1,BLUE)
		limb(knee,foot,2.2,TAN)
		bar(foot,foot-Vector2(4,0),1.8,IVORY)

func legs(hip: Vector2,phase: float,r: float,shoe: Color):
	for side: int in [-1,1]:
		var foot := Vector2(side*9*cos(phase),-3-minf(1,absf(phase))*maxf(0,side*sin(phase))*5)
		var knee := hip.lerp(foot,0.53)+Vector2(-2,0)
		limb(hip,knee,r,TAN)
		limb(knee,foot,r*0.66,PEACH)
		limb(foot,foot+Vector2(-4,0),1.9,shoe)

func surfer(t: float):
	var x := 448-52*t
	ground(x,490-0.048*x,0.93,24)
	var hip := Vector2(0,-25+absf(sin(t*6))*2)
	legs(hip,t*6,3.6,BLUE)
	limb(hip,Vector2(-2,-41),6.2,TAN)
	dot(Vector2(-3,-49),7.4,INK)
	dot(Vector2(-4,-48),5.7,PEACH)
	bar(Vector2(-9,-49),Vector2(-2,-49),1.6,INK)
	for i in 5:
		dot(Vector2(i*3-9,-54+sin(i)*2),3.5,SUN)
	var tilt := 0.09*sin(t*3)
	var center := Vector2(x,469-0.048*x+sin(t*6))
	draw_set_transform(center,tilt,Vector2(1,0.127))
	dot(Vector2.ZERO,87,INK)
	dot(Vector2.ZERO,83,AQUA)
	draw_set_transform(center,tilt)
	draw_arc(Vector2(50,0),6,0,TAU,20,IVORY,1,true)
	bar(Vector2(-76,0),Vector2(76,0),1.5,IVORY)
	for i in 3:
		draw_line(Vector2(36+i*6,-10),Vector2(31+i*6,10),SUN,3,true)
	limb(Vector2(3,-15),Vector2(1,-1),3.1,TAN)
	dot(Vector2(-1,0),3.6,PEACH)

# Both animals travel left in local space. Each planted paw cancels the
# body's forward travel until toe-off, with a shorter stance in a gallop.
func step_at(distance: float,stride: float,offset: float,stance: float,rise: float) -> Vector2:
	var phase := fposmod(distance/stride+offset,1)
	var span := stride*stance
	if phase<stance:
		return Vector2((phase-stance*0.5)*stride,0)
	var u := (phase-stance)/(1-stance)
	return Vector2(span*(0.5-smoothstep(0,1,u)),-rise*sin(PI*u))

func dog(p: Vector2,dir: int,distance: float,coat: Color,alert: float,run: float):
	var phase := TAU*distance/24
	var bounce := (1-alert)*absf(sin(phase))*1.15
	var rump := p+Vector2(-dir*5,-8-bounce)
	var breast := p+Vector2(dir*4,-9)
	var head := breast+Vector2(dir*3,-5-2*alert+run)
	var tip := rump+Vector2(-dir*(4+sin(phase)), -5+1.6*cos(phase))
	bar(p+Vector2(-6,0),p+Vector2(6,0),1.1,Color("71314559"))
	limb(rump,tip,1.05,coat)
	limb(tip,tip+Vector2(dir*2,-1),0.9,IVORY)
	for pair: int in [-1,1]:
		var root := breast if pair==1 else rump
		for leg: int in [-1,1]:
			var stride := step_at(distance,24,0.5 if leg==pair else 0,0.42,3.8)
			stride = stride.lerp(Vector2(leg*2.1-pair*0.65,0),alert)
			var paw := Vector2(root.x-dir*stride.x,p.y-1.05+stride.y)
			var joint := root.lerp(paw,0.48)+Vector2(dir*(1.9 if pair<0 else -1),0)
			var color := coat if leg>0 else TAN
			limb(root,joint,1.7 if pair<0 else 1.15,color)
			limb(joint,paw,0.85,color)
			limb(paw,paw+Vector2(dir*1.25,0),0.72,IVORY)
	limb(rump,breast,3.55,coat)
	bar(rump+Vector2(0,-1.7),breast+Vector2(0,-1.7),0.85,IVORY)
	limb(breast,head,3.15,coat)
	bar(breast+Vector2(-3,0),breast+Vector2(2,1.4),1.35,RED)
	dot(breast+Vector2(1,2.7),1.25,SUN)
	for s: int in [-1,1]:
		var ear := head+Vector2(s*7-dir*run*3,-10-1.5*alert+sin(phase+s))
		var a := head+Vector2(s*6.4,0)
		var inner := head-Vector2(s*1.6,0)
		draw_colored_polygon(PackedVector2Array([inner,ear,a]),INK)
		draw_colored_polygon(PackedVector2Array([head.lerp(a,0.12),a.lerp(ear,0.79),a.lerp(head,0.1)]),Color("ed8971"))
	dot(head,5.6,INK)
	dot(head,4.76,coat)
	var eye := head+Vector2(1.35*dir,-0.65)
	dot(eye,2.18,IVORY)
	dot(eye+Vector2(0.52*dir,0),1.68,INK)
	dot(eye+Vector2(-0.2,-0.7),0.56,IVORY)
	bar(eye+Vector2(-dir*1.5,-2.8),eye+Vector2(dir*1.55,-2.55+alert),0.53,INK)
	var muzzle := head+Vector2(dir*4,1.6)
	dot(muzzle,2.42,IVORY)
	dot(muzzle+Vector2(dir*1.68,-0.82),1.35,INK)
	if run>0.15:
		bar(muzzle+Vector2(0,2),muzzle+Vector2(-dir,2+run*2),0.97,Color("f06071"))

func form(a: Vector2,b: Vector2,r: float,q: float,c: Color):
	var n := a.direction_to(b).orthogonal()
	if a.distance_squared_to(b)>0.001:
		draw_colored_polygon(PackedVector2Array([a+n*r,b+n*q,b-n*q,a-n*r]),c)
	dot(a,r,c)
	dot(b,q,c)

func walker_arm(a: Vector2,e: Vector2,h: Vector2):
	var peak := a.lerp(e,0.48)+Vector2(0,-1)
	var fore := e.lerp(h,0.31)
	var sun := Vector2(-0.5,-1.25)
	for edge: float in [1.0,0.0]:
		var c := INK if edge else SHADE
		form(a,peak,8.35+edge,7.9+edge,c)
		form(peak,e,7.9+edge,4.3+edge,c)
		form(e,fore,4.3+edge,6.1+edge,c)
		form(fore,h,6.1+edge,3.55+edge,c)
	form(a+sun,peak+sun,7.1,6.6,TAN)
	form(peak+sun,e+sun,6.6,3,TAN)
	draw_arc(a,6.55,3.64,5.29,10,PEACH,1.73,true)
	draw_arc(peak,6.2,0.35,1.95,9,SHADE,0.95,true)
	form(e+sun,fore+sun,3,4.85,PEACH)
	form(fore+sun,h,4.85,3.2,PEACH)
	draw_arc(peak,6.6,4.24,5.48,8,PEACH,1.22,true)
	bar(fore+sun*2,fore.lerp(h,0.46)+sun*2,0.85,SUN)
	var axis := h.direction_to(e)
	bar(h+axis*4,h+axis*6.4,4.2,BLUE)
	bar(h+axis*4.3,h+axis*5.2,4,IVORY)
	dot(h,5.7,INK)
	dot(h,4.7,TAN)
	for j in 4:
		var at := h+Vector2(j*1.94-2.91,0)
		bar(at,at+Vector2(0,2),0.83,PEACH)
	bar(h+Vector2(-3,-1),h+Vector2(0,-1.7),1.25,PEACH)

const SHADE := Color("9b4036")
const LEAD := 57.0

func chase(t: float) -> Dictionary:
	var stop := minf(t,3.25)
	var lunge := smoothstep(4.55,5.04,t)
	var drag := maxf(0,t-5.0)
	var pull := smoothstep(4.9,5.32,t)
	var x := 450-62*stop-110*drag*drag
	var plant := smoothstep(2.94,3.25,t)
	var gait := 62*stop
	var hip := Vector2(0,-29+1.55*absf(sin(gait*PI/21))*(1-plant)+3*lunge-6*pull)
	var shoulder := hip+Vector2(5*lunge-25*pull,-26+pull*11)
	var fist := shoulder+Vector2(-21-10*lunge,19-10*pull+2*sin(gait*TAU/42)*(1-plant))
	var alert := smoothstep(3,3.25,t)*(1-lunge)
	var drop := -9.0
	var reach := sqrt(LEAD*LEAD-pow(drop-fist.y,2))
	var collar := Vector2(lerpf(-60,fist.x-reach,lunge),drop)

	# Solve the hanging curve by arc length. With no slack the line is straight.
	var low := 0.0
	var high := 38.0
	for iteration in 10:
		var mid := (low+high)*0.5
		var length := 0.0
		for i in 12:
			length += ((collar-fist)/12+Vector2(0,mid*(11-2*i)/36)).length()
		if length<LEAD: low = mid
		else: high = mid
	var sag := low
	var leash := PackedVector2Array()
	for i in 13:
		var u := i/12.0
		leash.append(fist.lerp(collar,u)+Vector2(0,4*u*(1-u)*sag))
	return {x=x,hip=hip,shoulder=shoulder,fist=fist,collar=collar,leash=leash,
		plant=plant,gait=gait,lunge=lunge,pull=pull,drag=drag,alert=alert}

func walk_dog(t: float):
	var p := chase(t)
	var x: float = p.x
	var pull: float = p.pull
	var drag: float = p.drag
	var hip: Vector2 = p.hip
	var shoulder: Vector2 = p.shoulder
	var fist: Vector2 = p.fist
	var head := shoulder+Vector2(-2-5*pull,-14+2*p.lunge)
	var pup := Vector2(p.collar.x+4,0)
	ground(x,492,1,29)
	draw_polyline(p.leash,INK,2.1,true)
	draw_polyline(p.leash,RED,0.87,true)
	dog(pup,-1,450-x-pup.x,SUN,p.alert,p.lunge)
	if t>3.9 and t<4.6:
		for i in 3:
			var ray := Vector2.from_angle(3.2+i*0.4)
			draw_line(pup+Vector2(-7,-12)+ray*8,pup+Vector2(-7,-12)+ray*12,IVORY,1.5,true)
	dot(p.collar,1.55,INK)
	dot(p.collar,0.94,SUN)
	for side: int in [-1,1]:
		var stride := step_at(p.gait,42,0.5 if side<0 else 0,0.5,6)
		var foot := stride.lerp(Vector2(side*13,0),p.plant)+Vector2(0,-4)
		var knee := hip.lerp(foot,0.54)+Vector2(-3,0)
		knee = knee.lerp(hip+Vector2(13,side*7+4*sin(18*t)),pull)
		var heel := foot.lerp(knee+Vector2(10,-11+side*5*cos(t*16)),pull)
		var root := hip+Vector2(side*5,1)
		var calf := knee.lerp(heel,0.32)
		form(root,knee,8.3,5.25,INK)
		form(root,knee,7.36,4.4,TAN)
		form(knee,calf,5.25,5.95,INK)
		form(calf,heel,5.95,3.8,INK)
		form(knee,calf,4.32,5,TAN)
		form(calf,heel,5,3,TAN)
		bar(knee+Vector2(-1,-1),calf+Vector2(-1,0),2.5,PEACH)
		form(knee.lerp(heel,0.56),heel,4,3.2,IVORY)
		var toe := heel+Vector2(-8.8,0).rotated(-2.1*pull)
		limb(heel,toe,3.55,IVORY)
		var sole := (heel-toe).normalized().orthogonal()*-2.85
		bar(heel+sole,toe+sole,0.97,BLUE)
		for lace in [0.35,0.58]:
			var lace_at := heel.lerp(toe,lace)
			draw_line(lace_at-sole*0.85,lace_at+sole*0.12,RED,1.15,true)
		var hem := root.lerp(knee,0.45)
		form(root,hem,8.44,7.7,INK)
		form(root,hem,7.53,6.85,RED)
		bar(hem+Vector2(-4,3),hem+Vector2(3,4),0.8,SUN)
	form(hip,shoulder,10.6,15,INK)
	form(hip,shoulder,9.6,14,BLUE)
	var axis := hip.direction_to(shoulder)
	var across := -axis.orthogonal()
	bar(hip-across*5-axis*3,hip+across*5-axis*3,6.6,RED)
	bar(hip-across*9,hip+across*9,3.3,RED)
	bar(hip-across*9+axis*2,hip+across*9+axis*2,1.35,SUN)
	for side: int in [-1,1]:
		var pec := shoulder+across*side*6-axis*2
		form(pec,pec+across*side*2,6.25,5.4,AQUA)
		draw_arc(pec,4.8,3.58,5.1,8,IVORY,0.95,true)
	bar(shoulder-axis*11-across*5,shoulder-axis*11+across*5,1.36,SUN)
	limb(shoulder,head,5.6,SHADE)
	var near := shoulder+Vector2(-13,1)
	var far := shoulder+Vector2(13,0)
	var elbow := near.lerp(fist,0.5)+Vector2(-5+5*pull,4-4*pull)
	walker_arm(near,elbow,fist)
	var free := far+Vector2(7+7*pull,14-10*pull)
	walker_arm(far,free,free+Vector2(-9,11).rotated(2.85*pull))
	var shock := smoothstep(4.65,4.95,t)
	form(head+Vector2.UP,head+Vector2(0,4),10.4,8.05,INK)
	form(head+Vector2.UP,head+Vector2(0,4),9.35,7,TAN)
	form(head+Vector2(-1,-2),head+Vector2(-1,3),8.36,5.79,PEACH)
	dot(head+Vector2(9,1),2.1,TAN)
	limb(head+Vector2(-6,-8),head+Vector2(6,-8),4.4,RED)
	bar(head+Vector2(-12,-5),head+Vector2(4,-5),1.33,SUN)
	dot(head+Vector2(-3,-8.6),1.65,IVORY)
	for side: int in [-1,1]:
		var eye := head+Vector2(side*3.4-1.6,-0.75)
		dot(eye,2.05+shock,IVORY)
		dot(eye+Vector2(-1.06,0.53),1.16,INK)
		bar(eye+Vector2(side*2,-3.65),eye+Vector2(-side*1.35,-2.62-shock*1.55),0.81,INK)
	bar(head+Vector2(-2,1),head+Vector2(-3,2),0.87,TAN)
	if shock<0.25:
		draw_arc(head+Vector2(-2,1),4.3,0.48,2.67,10,IVORY,1.75,true)
	else:
		dot(head+Vector2(-2,5),0.76+shock*2.7,INK)
		dot(head+Vector2(-2,6.45),1.35*shock,RED)
	for i in 5:
		dot(head+Vector2(-5+2*i,8.35-0.45*absf(2-i)),0.54,SHADE)
	if shock>0:
		for i in (3 if t<5.4 else 0):
			var ray := Vector2.from_angle(3.55+i*0.49)
			draw_line(head+ray*13,head+ray*(13+5*shock),IVORY,1.6,true)
	if t>3 and t<5.61:
		draw_set_transform(Vector2.ZERO)
		var other_x := -16+91*smoothstep(3,4,t)-130*smoothstep(4.72,5.61,t)
		dog(Vector2(other_x,489),1 if t<4.72 else -1,absf(other_x-75),IVORY,0,1)
	if drag>0 and drag<1.5:
		draw_set_transform(Vector2(x,492))
		for i in 6:
			var u := fposmod(drag*2+i*0.17,1)
			dot(Vector2(14+u*52,-3-u*12),5*(1-u),Color("ffdda88f"))

# All coordinates here are boardwalk-local. The photo clock runs at 1.3x.
func photo_pose(t: float) -> Dictionary:
	var x := 397-130*smoothstep(0,2.1,t)+146*smoothstep(9.7,12.7,t)
	var flex := smoothstep(3.9,4.6,t)*(1-smoothstep(8.15,8.85,t))
	var point := smoothstep(5.58,6.51,t)*(1-smoothstep(7.84,8.49,t))
	var plant := smoothstep(1.63,2.1,t)*(1-smoothstep(9.7,10.15,t))
	var stride := (397-x)/0.93
	var hip := Vector2(0,-29+1.6*absf(sin(stride*PI/21))*(1-plant))
	var chest := hip+Vector2(-3.7*point,-23-2*flex+0.55*sin(t*4))
	var nod := smoothstep(8.97,9.23,t)*(1-smoothstep(9.23,9.56,t))
	var head := chest+Vector2(-1.5+3*point-1.6*nod,-14+2.6*nod)
	var origin := Vector2(x,474)
	var target := origin+chest*0.93
	var tourists := []
	for i in 2:
		var enter := smoothstep(i*0.5,2.5+i*0.5,t)
		var leave := smoothstep(10-i,13-i,t)
		var at := -36+enter*(206-43*i)-226*leave
		var place := Vector2(at,493-i*16+maxf(0,100-at)*0.043*i)
		var lift := smoothstep(2+i,2.6+i,t)*(1-smoothstep(8.2+i,8.8+i,t))
		var peek := smoothstep(5.54,5.94,t)*(1-smoothstep(6.39,6.68,t)) if not i else 0.0
		var lens := Vector2(12,-32-19*lift+11*peek)
		var aim := (target-place-lens*0.89).angle()
		var angle := lerpf(0.35,lerpf(-0.49,aim,smoothstep(2.64,3.8,t)),lift)+peek*0.32
		var flash := maxf(0,1-absf(t-5.3-i*1.6)*5)
		tourists.append({peek=peek,place=place,lens=lens,angle=angle,lift=lift,flash=flash,
			plant=smoothstep(0.93,1,enter)*(1-smoothstep(0,0.07,leave))})
	return {origin=origin,hip=hip,chest=chest,head=head,target=target,flex=flex,point=point,
		plant=plant,stride=stride,tourists=tourists}

func champion_arm(a: Vector2,e: Vector2,h: Vector2,side: int,flex: float,point: float):
	var peak := a.lerp(e,0.55)+Vector2(0,-2.35*flex)
	var fore := e.lerp(h,0.31)
	var r := 6.25+1.72*flex
	var sun := Vector2(-0.5,-1)
	for edge: float in [0.94,0.0]:
		var color := INK if edge else SHADE
		form(a,peak,7.15+edge,r+edge,color)
		form(peak,e,r+edge,4+edge,color)
	form(a+sun,peak+sun,6,r-1.08,TAN)
	form(peak+sun,e+sun,r-1.08,3,TAN)
	draw_arc(a,5.55,3.58,5.07,10,PEACH,1.52,true)
	draw_arc(peak,r-1.45,3.98,5.57,9,PEACH,1.43,true)
	draw_arc(peak,r-1.5,0.45,2.47,9,SHADE,0.94,true)
	form(e,fore,4.7,5.87,INK)
	form(fore,h,5.87,3.66,INK)
	form(e,fore,3.8,5,TAN)
	form(fore,h,5,2.72,TAN)
	form(fore+sun,h,3.7,2.2,PEACH)
	var axis := h.direction_to(e)
	form(h+axis*4,h+axis*8,3.86,4.35,INK)
	form(h+axis*4,h+axis*8,3.24,3.68,RED)
	var n := axis.orthogonal()
	draw_line(h+axis*6-n*3.3,h+axis*6+n*3.3,SUN,0.88,true)
	if side>0 and point>0.1:
		limb(h,h+Vector2(8,-5)*point,1.46,PEACH)
	dot(h,4.58,INK)
	dot(h,3.71,TAN)
	for i in 4:
		var k := h+Vector2((i-1.5)*1.48,-1.7)
		bar(k,k+Vector2(0,1.7),0.72,PEACH)
	bar(h+Vector2(-side*2,1.45),h+Vector2(0,1.9),1,PEACH)

func champion(t: float,p: Dictionary):
	var hip: Vector2 = p.hip
	var chest: Vector2 = p.chest
	var head: Vector2 = p.head
	var flex: float = p.flex
	var point: float = p.point
	ground(p.origin.x,p.origin.y,0.93,24)
	for s: int in [-1,1]:
		var foot := step_at(p.stride,42,0.5 if s<0 else 0,0.5,6)
		foot = foot.lerp(Vector2(s*13,0),p.plant)+Vector2(0,-3.6)
		var root := hip+Vector2(s*5,1)
		var knee := root.lerp(foot,0.53)+Vector2(2.3*s*p.plant,0)
		var calf := knee.lerp(foot,0.32)
		form(root,knee,8.05,5,INK)
		form(root,knee,7.1,4.13,TAN)
		form(knee,calf,4.9,5.42,INK)
		form(calf,foot,5.42,3.4,INK)
		form(knee,calf,4,4.48,TAN)
		form(calf,foot,4.48,2.65,TAN)
		bar(knee+Vector2(-1,-1),calf+Vector2(-1,0),2.1,PEACH)
		form(knee.lerp(foot,0.56),foot,3.64,3.02,IVORY)
		var toe := foot+Vector2(s*6,0)
		limb(foot,toe,3.03,BLUE)
		bar(foot+Vector2(-2*s,2.4),toe+Vector2(s,2.4),0.85,IVORY)
		draw_line(foot+Vector2(s,-2),toe,SUN,1.22,true)
		var hem := root.lerp(knee,0.42)
		form(root,hem,8,7.1,INK)
		form(root,hem,7.1,6.2,BLUE)
		bar(hem+Vector2(4*s,-2),hem+Vector2(5*s,2),1.0,AQUA)
	form(hip,chest,9.3,14.9,INK)
	form(hip,chest,8.4,14,TAN)
	form(hip,chest+Vector2(0,4),8,12,IVORY)
	for s: int in [-1,1]:
		var pec := chest+Vector2(s*6.2,1.1)
		bar(pec+Vector2(s*2,-6),pec+Vector2(s*3,2),2.35,IVORY)
		draw_arc(pec,5.8,0.34,2.73,9,Color("d69362"),0.96,true)
	bar(hip-Vector2(5,-3),hip+Vector2(5,3),6.48,BLUE)
	bar(hip-Vector2(9,3),hip+Vector2(9,-3),1.2,SUN)
	var medal: Vector2 = chest+Vector2(1.5*sin(t*6)*(1-p.plant)+point*2,10.5+0.5*sin(t*5))
	draw_polyline(PackedVector2Array([chest+Vector2(-6,-4),medal,chest+Vector2(6,-4)]),RED,1.84,true)
	dot(medal,4.32,INK)
	dot(medal,3.48,SUN)
	draw_arc(medal,2.62,3.42,5.28,7,IVORY,0.92,true)
	bar(medal+Vector2(0,-1.35),medal+Vector2(0,1.35),0.66,SHADE)
	limb(chest+Vector2.UP*3,head,5.54,TAN)
	for s: int in [-1,1]:
		var a := chest+Vector2(s*13,0)
		var e := a+Vector2(s*(5+10*flex),13-15*flex)
		var h: Vector2 = a+Vector2(s*1,23+4*s*sin(p.stride*TAU/42)*(1-p.plant))
		h = h.lerp(chest+Vector2(s*19,-17),flex)
		# Swing through an arc to keep the wraps outside his face.
		h.x += s*1.6*sin(flex*PI)
		if s>0:
			e = e.lerp(chest+Vector2(27,-8),point)
			h = h.lerp(chest+Vector2(40,-17),point)
		else:
			e = e.lerp(chest+Vector2(-27,4),point)
			h = h.lerp(chest+Vector2(-14,-6),point)
		champion_arm(a,e,h,s,flex,point)
	champion_face(head,t,point)

func champion_face(head: Vector2,t: float,point: float):
	var turn := -1.6+3*point
	var chin := head+Vector2(turn,4)
	form(head+Vector2.UP,chin,10.32,7.88,INK)
	form(head+Vector2.UP,chin,9.42,6.98,TAN)
	form(head+Vector2(-0.5,-2),chin+Vector2.UP,8.35,5.78,PEACH)
	for s: int in [-1,1]:
		dot(head+Vector2(s*9,0),2.25,TAN)
		bar(head+Vector2(s*8,-5),head+Vector2(s*8,-1),1.78,IVORY)
		var eye := head+Vector2(turn+s*3.23,-1)
		var blink := absf(t-5.62)<0.06 or absf(t-7.25)<0.06
		if blink:
			bar(eye-Vector2(1.6,0),eye+Vector2(1.6,0),0.7,INK)
		else:
			dot(eye,2.13,IVORY)
			dot(eye+Vector2(-0.91,0.2),1.28,INK)
		bar(eye+Vector2(s*2.35,-3.35),eye+Vector2(-s*1.35,-2.36),1.04,INK)
	for i in 5:
		var lock := head+Vector2(-7+i*3.44,-7.8-1.6*sin(i*0.83))
		form(lock,lock+Vector2(3.2,-2.7),3.37,1.66,IVORY)
		draw_arc(lock,2.67,1,2.61,6,Color("d59362"),0.84,true)
	draw_arc(chin+Vector2.UP,3.8,0.45,2.66,10,IVORY,1.83,true)
	for s: int in [-1,1]:
		form(chin+Vector2(s,-1.34),chin+Vector2(s*6.66,0.69),2.14,1.22,INK)
	bar(chin+Vector2(0,-3.2),chin+Vector2(turn*0.6,-2.25),1.08,TAN)

func tourist(p: Dictionary,i: int,t: float):
	ground(p.place.x,p.place.y,0.89,14)
	var hip := Vector2(0,-25)
	var shirt := RED if i else AQUA
	var tilt: float = p.peek
	var head := Vector2(1-2*tilt,-50-2*tilt)
	for s: int in [-1,1]:
		var step := step_at(-p.place.x/0.89,33,0.5 if s>0 else 0,0.5,4.2)
		var foot := step.lerp(Vector2(s*7,0),p.plant)+Vector2(0,-2.56)
		var knee := hip.lerp(foot,0.53)+Vector2(1,0)
		limb(hip+Vector2(s*3,0),knee,3.36,TAN)
		limb(knee,foot,2.52,PEACH)
		limb(foot,foot+Vector2(4,0),2.03,shirt)
		bar(foot+Vector2(-1,1.7),foot+Vector2(5,1.7),0.65,IVORY)
	limb(hip,Vector2(0,-41),6.85,shirt)
	bar(hip-Vector2(3,-1),hip+Vector2(3,1),6.2,BLUE)
	for j in 3:
		if i: bar(Vector2(-5,-31-j*3),Vector2(4,-31-j*3),0.64,IVORY)
		else: dot(Vector2(-4,-31-j*4),1.17,IVORY)
	limb(head,head+Vector2(0,2),6.1,PEACH)
	bar(head+Vector2(-5,-2),head+Vector2(-4,3),2.5,INK)
	dot(head+Vector2(4,-0.5),1.92,IVORY)
	dot(head+Vector2(4.76,-0.7),1.17,INK)
	dot(head+Vector2(6,1),1.41,PEACH)
	draw_arc(head+Vector2(3,2),2.51,0.3,1.6,6,INK,0.92,true)
	if i:
		dot(head+Vector2(-5,-6),4.6,INK)
		bar(head+Vector2(-5,-4),head+Vector2(7,-4),1.17,AQUA)
	else:
		limb(head+Vector2(-4,-6),head+Vector2(3,-6),3.73,SUN)
		bar(head+Vector2(-8,-4),head+Vector2(10,-4),1.28,INK)
	var cam: Vector2 = p.lens
	var axis := Vector2.from_angle(p.angle)
	var grip := cam-axis*4-2*axis.orthogonal()
	var support := cam+axis*4-3*axis.orthogonal()
	var shoulder := Vector2(-2,-41)
	var elbow := shoulder.lerp(grip,0.5)+Vector2(1,7)
	limb(Vector2(4,-41),Vector2(10,-32-5*p.lift),2.38,TAN)
	limb(Vector2(10,-32-5*p.lift),support,2.1,TAN)
	draw_polyline(PackedVector2Array([head+Vector2(-2,6),Vector2(5,-30),grip]),INK,1.03,true)
	limb(shoulder,elbow,2.88,TAN)
	limb(elbow,grip,2.34,PEACH)
	var origin: Vector2 = p.place+cam*0.89
	draw_set_transform(origin,p.angle,Vector2.ONE*0.89)
	draw_rect(Rect2(-6,-4,11,8),INK)
	draw_rect(Rect2(-3,-6,5,2),BLUE)
	draw_rect(Rect2(-4,-3,7,3),BLUE)
	dot(Vector2(-3,-2),0.92,RED)
	limb(Vector2(4,0),Vector2(7,0),2.83,INK)
	bar(Vector2(7,-1.7),Vector2(7,1.7),0.84,AQUA)
	dot(Vector2(7,-1.15),0.63,IVORY)
	dot(Vector2(-4,2),2.25,PEACH)
	bar(Vector2(3,3),Vector2(5,3),1.16,PEACH)
	if p.flash>0 and get_node("/root/Settings").flashes:
		var bulb := Vector2(1,-5)
		for ray in 6:
			draw_line(bulb,bulb+Vector2.from_angle(ray*TAU/6)*10*p.flash,IVORY,1.5,true)

func photos(t: float):
	var p := photo_pose(t)
	champion(t,p)
	for i in [1,0]:
		tourist(p.tourists[i],i,t)
