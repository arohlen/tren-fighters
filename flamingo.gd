extends Node2D

# Position is relative to the waterline. The parent clips submerged parts.
var age := 0.0
const INK := Color("51253a")
const SKIN := Color("e78249")
const LIGHT := Color("ffbf64")
const PINK := Color("ff5498")
const FOAM := Color("fff7da")
const SHADE := Color("a94536")
const RIM := Color("ffce79")

func pose(t: float):
	visible = t>=0 and t<10
	if not visible:
		return
	age = t
	modulate.a = smoothstep(0,0.42,t)*(1-smoothstep(9.5,10,t))
	queue_redraw()

func limb(a: Vector2,b: Vector2,r: float,c: Color):
	draw_line(a,b,c,2*r,true)
	draw_circle(a,r,c,true,-1,true)
	draw_circle(b,r,c,true,-1,true)

func sample(t: float) -> Dictionary:
	var notice := smoothstep(1.95,2.4,t)
	var flex := smoothstep(2.85,3.34,t)*(1-smoothstep(6.14,6.43,t))
	var panic := smoothstep(5.55,5.78,t)*(1-smoothstep(7.5,8.35,t))
	var retreat := smoothstep(6.32,7.23,t)
	var sink := smoothstep(3.75,6.08,t)*(1-retreat)
	var rowing := 1-notice+smoothstep(6.24,6.53,t)
	var stroke := TAU*(0.89*minf(2.4,t)+2.05*maxf(0,t-6.24)-1.12*maxf(0,t-8.35))
	var x := 24+67*(1-pow(1-minf(t/3.0,1.0),1.5))+92*pow(maxf(0,t-6.35)/3.65,1.25)
	x -= 1.55*sin(stroke)*rowing
	var bounce := maxf(0,t-7.15)
	var y := 0.9*sin(3.1*t)+16*sink-4.5*sin(11*bounce)*exp(-3.2*bounce)
	var base := Vector2(x,y)
	var tilt := 0.05*cos(stroke)*rowing+0.07*panic*sin(14*t)
	var crouch := smoothstep(2.44,2.77,t)*(1-smoothstep(2.8,3.05,t))
	var shoulders := Vector2(2.6*sin(stroke)*rowing,-19-3*flex+2*sin(19*t)*panic+3*crouch)
	var glance := 2.8*(1-notice)-1.4*crouch+2.5*retreat
	var head := shoulders+Vector2(glance,-9.6+2*smoothstep(5.2,5.55,t)*(1-retreat)-3*panic)
	# Park the rigid paddle before releasing either hand.
	var pull := 1-notice+smoothstep(6.43,6.69,t)
	var axis := Vector2.from_angle((0.58+0.32*sin(stroke))*pull)
	var handle := Vector2(-14,-6.8).lerp(Vector2(-9+4.4*cos(stroke),-17+1.6*sin(stroke)),pull)
	var blade := handle+axis*31
	var arms := []
	for side: int in [-1,1]:
		var shoulder := shoulders+Vector2(side*(9.25+1.35*flex),1)
		var elbow := shoulders+Vector2(side*(15+8*flex),7-7*flex)
		var target := handle+axis*(3 if side<0 else 15)
		var fist := target.lerp(shoulders+Vector2(side*16,-13),flex)
		fist += Vector2(side*3,-1)*sin(PI*flex)
		# Follow the pull with the elbow so the forearm clears the chest.
		elbow += Vector2(0.25*(target.x-shoulder.x),side*1.6*sin(stroke))*pull
		elbow.x = side*maxf(elbow.x*side,fist.x*side+5.25)
		arms.append(PackedVector2Array([shoulder,elbow,fist]))
	return {base=base,tilt=tilt,shoulders=shoulders,head=head,glance=glance,flex=flex,
		panic=panic,rowing=rowing,handle=handle,blade=blade,arms=arms}

func form(a: Vector2,b: Vector2,r: float,q: float,c: Color):
	var n := a.direction_to(b).orthogonal()
	if a.distance_squared_to(b)>0.001:
		draw_colored_polygon(PackedVector2Array([a+n*r,b+n*q,b-n*q,a-n*r]),c)
	draw_circle(a,r,c,true,-1,true)
	draw_circle(b,q,c,true,-1,true)

func arm(chain: PackedVector2Array,flex: float):
	var a := chain[0]
	var b := chain[1]
	var h := chain[2]
	var peak := a.lerp(b,0.56)+Vector2(0,-2.6*flex)
	var r := 4.4+1.8*flex
	var light := Vector2(-0.3,-0.75)
	for edge: float in [0.85,0.0]:
		var c := INK if edge else SHADE
		form(a,peak,4.7+edge,r+edge,c)
		form(peak,b,r+edge,3.05+edge,c)
	form(a+light,peak+light,3.85,r-0.8,SKIN)
	form(peak+light,b+light,r-0.8,2.25,SKIN)
	draw_arc(peak,r-1.42,0.65,2.4,8,SHADE,0.8,true)
	draw_arc(peak,r-1.34,3.84,5.51,9,LIGHT,1.22,true)
	draw_arc(a,3.38,3.9,5.1,8,RIM,1,true)
	var fore := b.lerp(h,0.3)
	form(b,fore,3.85,4.55,INK)
	form(fore,h,4.55,2.9,INK)
	form(b,fore,3,3.78,SHADE)
	form(fore,h,3.78,2.1,SHADE)
	form(b+light,fore+light,2.2,2.93,SKIN)
	form(fore+light,h,2.93,1.88,SKIN)
	limb(fore+light*2,fore.lerp(h,0.5)+light*2,0.68,LIGHT)
	var d := h.direction_to(b)
	limb(h+d*3.6,h+d*5.2,2.88,INK)
	limb(h+d*3.7,h+d*4.9,2.52,LIGHT)
	draw_line(h+d*4.4-d.orthogonal()*2,h+d*4.4+d.orthogonal()*2,FOAM,0.75,true)

func hand(h: Vector2,axis: Vector2,side: int):
	var n := axis.orthogonal()
	limb(h-axis*1.45,h+axis*1.45,2.75,INK)
	for i in 4:
		var p := h+axis*(i-1.5)*1.23
		limb(p+n*1.36,p-n*0.42,0.68,SKIN)
		draw_circle(p+n*1.3,0.52,LIGHT)
	limb(h-axis*side*1.8-n*1.25,h-n*1.55,0.9,SKIN)

func raft(t: float,panic: float):
	var seam := Color("a82a62")
	var shine := Color("ffbdd3")
	limb(Vector2(-13,-4),Vector2(12,-4),5.2,seam)
	limb(Vector2(-13,-5),Vector2(12,-5),3.7,PINK)
	limb(Vector2(-13,-6.6),Vector2(-7,-6.6),0.84,shine)
	for i in 3:
		draw_arc(Vector2(-10+3*i,-5),2,0.16,2.52,8,seam,0.76,true)
	var bill := Vector2(19+sin(t*3),-16+2*sin(8*t)*panic)
	var bend := Vector2(14,-10+sin(7*t)*panic)
	for edge: float in [0.88,0.0]:
		var c := seam if edge else PINK
		form(Vector2(11,-5),bend,3.5+edge,2.36+edge,c)
		form(bend,bill,2.36+edge,2+edge,c)
		draw_circle(bill,4.45+edge,c,true,-1,true)
	draw_arc(bill,3.48,3.65,5.18,9,shine,1.15,true)
	var eye := bill+Vector2(1,-0.65)
	draw_circle(eye,1.94,FOAM,true,-1,true)
	draw_circle(eye+Vector2(-0.7*panic,0),1.12,INK,true,-1,true)
	draw_circle(eye+Vector2(-0.5,-0.5),0.38,FOAM)
	limb(bill+Vector2(3,1),bill+Vector2(5,1.6),1.8,FOAM)
	limb(bill+Vector2(5,1.6),bill+Vector2(6.6,3.5),1.45,INK)

func _draw():
	var t := age
	var p := sample(t)
	var shoulders: Vector2 = p.shoulders
	var head: Vector2 = p.head
	var glance: float = p.glance
	var flex: float = p.flex
	var panic: float = p.panic
	var rowing: float = p.rowing
	var x: float = p.base.x
	draw_set_transform(p.base,p.tilt)
	# Bent knees straddle the back rim. The near rim covers the shins.
	limb(Vector2(-13,-7),Vector2(12,-7),3.2,Color("ae336b"))
	for side: int in [-1,1]:
		var knee := Vector2(side*11,-8.6)
		form(Vector2(side*4,-6),knee,5,4,INK)
		form(Vector2(side*4,-6),knee,4.15,3.25,SKIN)
		draw_arc(knee,2.55,3.9,5.62,6,LIGHT,1,true)
		limb(Vector2(side*3,-6),Vector2(side*7,-7),3.6,Color("154968"))
	limb(shoulders,head,4,SHADE)
	# Torso, tiny shades and a disappearing grin.
	var waist := Vector2(0,-6)
	var torso := PackedVector2Array([waist+Vector2(-6,0),shoulders+Vector2(-12,0),
		shoulders+Vector2(-7,-3),shoulders+Vector2(7,-3),shoulders+Vector2(12,0),
		waist+Vector2(6,0),waist+Vector2(-6,0)])
	draw_colored_polygon(torso,SKIN)
	draw_polyline(torso,INK,1.4,true)
	for side in [-1,1]:
		var delay: float = 0.18 if side>0 else 0
		var pop := smoothstep(3.42,3.54,t-delay)*(1-smoothstep(3.59,3.77,t-delay))
		var pec := shoulders+Vector2(4.3*side,2-2*pop)
		limb(pec+Vector2(0,1.1),pec+Vector2(1.7*side,0),4.2,SHADE)
		limb(pec,pec+Vector2(1.7*side,-1),4.1,SKIN)
		draw_arc(pec,3.5,3.68,5.1,9,RIM,1.02,true)
		draw_arc(pec,4.14,0.64,2.52,10,SHADE,0.86,true)
		draw_arc(shoulders+Vector2(side*2.7,7),2.1,0.5,2.4,8,SHADE,0.9,true)
	draw_line(shoulders+Vector2(0,5),waist,SHADE,0.75,true)
	# Chain hangs clear of the grin when he turns to the camera.
	var pendant := shoulders+Vector2(0.9*sin(t*4)-0.58*shoulders.x,7.8+0.44*sin(9*t))
	for side in [-1,1]:
		draw_line(shoulders+Vector2(side*6,-1),pendant,LIGHT,0.85,true)
	draw_circle(pendant,1.4,INK,true,-1,true)
	draw_circle(pendant,1.05,LIGHT,true,-1,true)
	form(head+Vector2.UP,head+Vector2(0,2.4),6.55,5.25,INK)
	form(head+Vector2.UP,head+Vector2(0,2.4),5.75,4.45,SHADE)
	form(head+Vector2.UP,head+Vector2(0,1.85),5.62,4.16,SKIN)
	for side in [-1,1]:
		draw_circle(head+Vector2(side*5.7,0),1.25,SKIN)
	for i in 4:
		draw_circle(head+Vector2(-4+i*2.65,-5.2-i*0.36),2.15,INK,true,-1,true)
		draw_line(head+Vector2(i*2.65-4,-6),head+Vector2(i*2.65-3,-7),SHADE,0.9,true)
	for i in 2:
		var knot := head+Vector2(-5,-4)
		var tail := knot+Vector2(-7-i*2,-2+i*4+1.6*sin(6*t+i))
		draw_colored_polygon(PackedVector2Array([knot+Vector2.UP,knot+Vector2.DOWN,tail]),LIGHT)
	limb(head+Vector2(-5,-4),head+Vector2(5,-4),1.2,LIGHT)
	var bridge := head+Vector2(0.39*glance,-0.7-3*panic)
	limb(bridge+Vector2(-5,-1),bridge+Vector2(5,-1),0.83,INK)
	for side in [-1,1]:
		var lens_center := bridge+Vector2(side*2.7,0)
		limb(lens_center-Vector2(0.6,0),lens_center+Vector2(0.6,0),1.84,INK)
		draw_line(lens_center+Vector2(-1,0.3),lens_center+Vector2(0.3,-1),Color("83dace"),0.85,true)
	var gleam := maxf(0,1-absf(t-2.42)*6)
	if gleam>0:
		var lens := head+Vector2(2,-1)
		draw_line(lens-Vector2(0,4)*gleam,lens+Vector2(0,4)*gleam,FOAM,1.3,true)
		draw_line(lens-Vector2(3,0)*gleam,lens+Vector2(3,0)*gleam,FOAM,1.3,true)
	if panic>0.4:
		for side in [-1,1]:
			draw_circle(head+Vector2(side*2,0),1.45,FOAM,true,-1,true)
			draw_circle(head+Vector2(side*2,0.5),0.81,INK)
			draw_line(head+Vector2(side*8,-3),head+Vector2(side*11,-7),FOAM,1.5,true)
		draw_circle(head+Vector2(0,3),1.4,INK)
	elif flex>0.5:
		draw_arc(head+Vector2(0,0.5),3.3,0.55,2.59,12,INK,2.1,true)
		draw_arc(head+Vector2(0,0.5),3.2,0.63,2.51,12,FOAM,1.25,true)
	else:
		draw_line(head+Vector2(0,3),head+Vector2(3,2.6),INK,0.9,true)
	for chain in p.arms:
		arm(chain,flex)
	raft(t,panic)
	var axis: Vector2 = p.handle.direction_to(p.blade)
	limb(p.handle,p.blade,1.15,INK)
	limb(p.handle,p.blade,0.52,RIM)
	form(p.blade-axis*7,p.blade,1.72,2.68,INK)
	form(p.blade-axis*7,p.blade,0.9,1.88,LIGHT)
	draw_line(p.blade-axis*5,p.blade,FOAM,0.76,true)
	for i in 2:
		hand(p.arms[i][2],Vector2.from_angle(axis.angle()*(1-flex)),2*i-1)
	draw_set_transform(Vector2(x,0))
	for side in [-1,1]:
		for i in 3:
			var rise: float = (t-5.06-0.31*i-0.1*side)/0.67
			if rise>0 and rise<1:
				var bubble := Vector2(side*(16+3*i+sin(rise*6)),-1-9*rise)
				draw_arc(bubble,sin(rise*PI)*2,0,TAU,10,FOAM,1,true)
		var length := 9+4*sin(5*t+side)
		draw_line(Vector2(side*8,-1),Vector2(side*(12+length),-1.6),FOAM,1.4,true)
		for i in 5:
			var u := fposmod(t*2.05+i*0.21,1)
			var strength := maxf(0.0,panic*rowing+0.22*rowing-0.18)
			var drop := Vector2(side*(13+u*(9+i*2)),-1-4*u*(1-u)*(5+i*2)*strength)
			draw_circle(drop,1.6*(1-u)*strength,FOAM,true,-1,true)
