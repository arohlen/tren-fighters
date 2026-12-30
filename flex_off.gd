extends "res://beach_actor.gd"

const START := 16.0
const DURATION := 15.0
const CENTER := 171.0
var enabled := true

func seek(seconds: float):
	t = fposmod(seconds,48.0)-START
	visible = enabled and t>=0 and t<DURATION
	if visible:
		queue_redraw()

func _draw():
	for i in 8:
		spectator(i)
	for side: int in [-1,1]:
		rival(side)
	draw_set_transform(Vector2.ZERO)

func rival(side: int):
	var offset := 0.13 if side==1 else 0.0
	var arrive := ramp(offset,1.73+offset)
	var leave := ramp(13.13+offset,14.81+offset)
	var space := ramp(6.32,7.53)
	var x := CENTER+side*(223-157*arrive+39*space+120*leave)
	var planted := beat(1.05,1.7,13.18,13.63)*(1-beat(6.44,6.81,7.23,7.56))
	var walk := (x-CENTER)*0.114
	var flex := beat(1.92 if side<0 else 2.94,2.38 if side<0 else 3.34,6.09,6.54)
	var tired := beat(6.07,6.59,9.43,9.79)
	var shock := beat(9.43+offset,9.67+offset,12.99,13.32)
	var exchange := beat(11.53+offset*2,11.86+offset*2,12.8,13.24)
	var blink := beat(11.43+offset,11.51+offset,11.56+offset,11.64+offset)
	var strain := beat(4.29,4.94,6.03,6.29)
	var arch := beat(3.69,4.22,4.72,5.23)
	var squeeze := beat(4.75,5.09,6.03,6.4)
	var huff := (1+sin(7*t+side))*tired
	var bob := absf(sin(walk))*2.2*(1-planted)+huff
	var tone := Color("c56542") if side<0 else Color("f39958")
	var shorts := RED if side<0 else TEAL
	var band := GOLD if side<0 else NAVY
	var hip := Vector2(0,-32+bob+4*tired+5*squeeze)
	var chest := hip+Vector2(-side*8*tired+side*7*arch+sin(t*39)*strain,-23+7*tired+2*huff-3*shock)
	var head := chest+Vector2(-side*(1+4*tired+5*exchange),-14+3*tired-3*shock+2*exchange)
	var pos := Vector2(x,491)
	shadow(pos,23)
	draw_set_transform(pos,0,Vector2.ONE*(1.02 if side<0 else 0.97))
	stance_legs(hip,walk,planted,tone,shorts)
	build(hip,chest,side,tone,shorts,band,flex,squeeze)
	line(chest+Vector2.UP*6,head,4.4,SHADE)
	for s: int in [-1,1]:
		var raise_arm := flex
		if side<0 and s<0:
			raise_arm *= ramp(3.62,4.03)
		var shoulder := chest+Vector2(s*(14 if side<0 else 12),0)
		var elbow := shoulder+Vector2(s*6,14)
		var fist := hip+Vector2(s*13,-2+sin(walk)*s*5*(1-planted))
		elbow = elbow.lerp(shoulder+Vector2(s*15,-2),raise_arm)
		fist = fist.lerp(chest+Vector2(s*21,-18),raise_arm)
		if side<0 and s<0:
			fist = fist.lerp(chest+Vector2(-40,-20),arch)
			elbow = elbow.lerp(chest+Vector2(-27,-11),arch)
		elif side<0:
			fist = fist.lerp(chest+Vector2(12,-5),arch)
			elbow = elbow.lerp(chest+Vector2(30,0),arch)
		elif side>0:
			fist = fist.lerp(head+Vector2(s*11,-7),arch)
			elbow = elbow.lerp(head+Vector2(s*23,2),arch)
		elbow = elbow.lerp(chest+Vector2(s*22,9),squeeze)
		fist = fist.lerp(chest+Vector2(s*4,14),squeeze)
		fist = fist.lerp(hip+Vector2(s*9-side*4,10),tired)
		fist += Vector2(s*7,4)*shock
		fist += Vector2(-s*7,4)*exchange
		rival_arm(shoulder,elbow,fist,s,raise_arm+0.38*squeeze,band,tone)
		if arch>0.8 and side<0 and s<0:
			limb(fist,fist+Vector2(-6,-4),1.2,tone)
	var jaw := 7.7 if side<0 else 6.35
	var chin := head+Vector2(-side*exchange,4)
	var flush := tone.lerp(RED,0.28*strain)
	form(head+Vector2.UP,chin,10.1,jaw+1,INK)
	form(head+Vector2.UP,chin,9.12,jaw,SHADE)
	form(head+Vector2(0,-2),chin+Vector2.UP,8.35,jaw-0.8,flush)
	for s: int in [-1,1]:
		var ear := head+Vector2(s*9,1)
		dot(ear,2.4,INK)
		dot(ear,1.56,flush)
	if side<0:
		line(head+Vector2(-6,-8),head+Vector2(6,-8),4.3,INK)
		line(head+Vector2(-6,-10),head+Vector2(4,-10),0.73,Color("824036"))
		line(head+Vector2(-9,-5.7),head+Vector2(9,-5.7),1.6,GOLD)
		for j in 5:
			dot(chin+Vector2(-4+2*j,4.7-absf(j-2)*0.43),0.49,INK)
	else:
		for j in 4:
			var lock := head+Vector2(-7+j*4.4,-7.2-2*sin(j))
			form(lock,lock+Vector2(4,-4),4.3,1.85,SHADE)
			form(lock,lock+Vector2(4,-4),3.7,1.1,GOLD)
			draw_arc(lock,2.65,3.8,4.96,6,MILK,1.1,true)
		line(head+Vector2(-9,-5.7),head+Vector2(9,-5.7),1.6,TEAL)
	var track := beat(9.34,9.63,11.45,11.74)
	var glance := -side*(1.1+0.9*exchange)
	for s: int in [-1,1]:
		var eye := head+Vector2(s*3.4-side*1.5*exchange,-0.9)
		if blink<0.6:
			dot(eye,2.2+shock*0.94,MILK)
			var pupil := eye+Vector2(glance,-track*0.8)
			dot(pupil,1.38,INK)
			dot(pupil+Vector2(-0.4,-0.52),0.43,MILK)
		else:
			draw_line(eye-Vector2(2,0),eye+Vector2(2,0),INK,1.3,true)
		draw_line(eye+Vector2(s*2,-3.3),eye+Vector2(-s*1.9,-1.7-2*shock),INK,1.05,true)
	line(head+Vector2(-side*exchange,1),head+Vector2(-side*(1+exchange),2),0.77,SHADE)
	if shock>0.15 or tired>0.2:
		var mouth := head+Vector2(-side*exchange,4.7)
		dot(mouth,1.65+1.6*shock-1.6*exchange,INK)
		dot(mouth+Vector2(0,1.15),0.85+shock-exchange,RED)
	else:
		if side<0:
			line(head+Vector2(-3,4),head+Vector2(3,4),1.95,INK)
			line(head+Vector2(-2.8,3.7),head+Vector2(2.8,3.7),1.08,MILK)
		else:
			draw_arc(head+Vector2(0,1.65),4.5,0.45,2.7,12,MILK,1.8,true)
	if tired>0:
		for i in 3:
			var u := fposmod(t*1.6+i*0.33,1)
			dot(head+Vector2(side*(10+u*5),-2+13*u),1.6*tired*(1-u),MILK)
	if exchange>0:
		var drop := head+Vector2(8*side,2+4*exchange)
		dot(drop,2.0*exchange,TEAL)
		dot(drop+Vector2(0,-0.7),0.77*exchange,MILK)

func spectator(i: int):
	var side := -1 if i%2==0 else 1
	var slot := floori(i/2.0)
	var u := t-2.37-i*0.42
	if u<=0:
		return
	var join := smoothstep(0,1.54,u)*(1-ramp(12.1+slot*0.3,14.1+slot*0.24))
	var x := CENTER+side*lerpf(211,151-slot*36,join)
	var delay := 0.07*((i*3)%7)
	var cheer := beat(4.95+delay,5.26+delay,6.13+delay,6.55+delay)+beat(9.68+delay,9.96+delay,11.05+delay,11.64+delay)
	var jump := absf(sin(t*6+i))*cheer*5
	var p := Vector2(x,482+sin(i*4)*3-0.045*x)
	shadow(p,9)
	p.y -= jump
	draw_set_transform(p,0,Vector2.ONE*(0.66+0.06*(i%3)))
	var shirt: Color = [TEAL,GOLD,RED,NAVY,MILK][i%5]
	for s: int in [-1,1]:
		var toe := Vector2(s*(5+4*sin(x*0.24)*(1-join)),-2)
		limb(Vector2(s*3,-20),toe,2.6,NAVY)
		line(toe,toe-Vector2(side*3,0),1.9,MILK)
		var palm := Vector2(s*(10+3*sin(i+t*7)*cheer),-20-(24+s*5)*cheer)
		limb(Vector2(s*4,-29),palm,2.3,SKIN)
		dot(palm,2.9,LIGHT)
	limb(Vector2(0,-18),Vector2(0,-32),6,shirt)
	dot(Vector2(0,-41),7.4,INK)
	dot(Vector2(0,-40),6,LIGHT)
	for s: int in [-1,1]:
		dot(Vector2(s*2.5,-41),1,INK)
	dot(Vector2(0,-37),1.0+cheer,INK)
	if i%2:
		line(Vector2(-8,-44),Vector2(8,-44),1.6,shirt)
		line(Vector2(-4,-47),Vector2(4,-47),2.4,shirt)
	else:
		line(Vector2(-4,-40),Vector2(4,-40),1.7,INK)
		for j in 3:
			dot(Vector2(-4+j*4,-46-sin(j)*2),3.3,INK if i%4==0 else GOLD)

# Round ends and a single tapered bridge share an outside contour.
func form(a: Vector2,b: Vector2,r: float,q: float,c: Color):
	var normal := a.direction_to(b).orthogonal()
	if a.distance_squared_to(b)>0.001:
		draw_colored_polygon(PackedVector2Array([a+normal*r,b+normal*q,b-normal*q,a-normal*r]),c)
	dot(a,r,c)
	dot(b,q,c)

func rival_arm(a: Vector2,b: Vector2,h: Vector2,s: int,power: float,band: Color,tone: Color):
	var peak := a.lerp(b,0.6)+Vector2(0,-power*2)
	var fore := b.lerp(h,0.29)
	var radius := 5.3+2.35*power
	var cap := 6.1+power
	var sun := Vector2(-0.45,-1.05)
	for edge: float in [0.94,0.0]:
		var color := INK if edge else SHADE
		form(a,peak,cap+edge,radius+edge,color)
		form(peak,b,radius+edge,3.8+edge,color)
	form(a+sun,peak+sun,cap-1.1,radius-1.08,tone)
	form(peak+sun,b+sun,radius-1.08,2.7,tone)
	draw_arc(a,cap-1.5,3.48,4.92,10,LIGHT,1.35,true)
	draw_arc(peak,radius-1.8,4.13,5.57,9,LIGHT,1.2,true)
	draw_arc(peak,radius-1.45,0.62,2.3,9,SHADE,0.8,true)
	form(b,fore,4.6,5.92,INK)
	form(fore,h,5.92,3.7,INK)
	form(b,fore,3.7,5,SHADE)
	form(fore,h,5,2.8,SHADE)
	form(b+sun,fore+sun,2.6,3.9,tone)
	form(fore+sun,h,3.9,2.55,tone)
	line(fore+sun*2,fore.lerp(h,0.5)+sun*2,0.76,LIGHT)
	var axis := h.direction_to(b)
	var n := axis.orthogonal()
	form(h+axis*4,h+axis*8,3.8,4.45,INK)
	form(h+axis*4,h+axis*8,3.2,3.8,band)
	draw_line(h+axis*6-n*3,h+axis*6+n*3,MILK,0.82,true)
	hand(h,s,tone)
	draw_arc(h,2.8,3.63,5.6,6,LIGHT,0.85,true)

func stance_legs(hip: Vector2,walk: float,stance: float,tone: Color,kit: Color):
	for s: int in [-1,1]:
		var ankle := Vector2(s*lerpf(9*cos(walk),14,stance),-3.6-5*maxf(0,s*sin(walk))*(1-stance))
		var knee := hip.lerp(ankle,0.56)+Vector2(3.35*s*stance,0)
		var root := hip+Vector2(5*s,0)
		var calf := knee.lerp(ankle,0.32)
		form(root,knee,7.3,4.45,INK)
		form(root,knee,6.45,3.6,SHADE)
		form(root+Vector2.UP,knee+Vector2.UP,5.1,2.85,tone)
		form(knee,calf,4.15,4.9,INK)
		form(calf,ankle,4.9,3.45,INK)
		form(knee,calf,3.22,4,tone)
		form(calf,ankle,4,2.5,SHADE)
		draw_arc(knee,2.9,3.68,5.44,6,LIGHT,1.1,true)
		form(knee.lerp(ankle,0.54),ankle,3.55,3,MILK)
		line(knee.lerp(ankle,0.61)+Vector2(-3,0),knee.lerp(ankle,0.61)+Vector2(3,0),0.72,kit)
		var toe := ankle+Vector2(6*s,0.5)
		limb(ankle,toe,3,kit)
		line(ankle+Vector2(-2*s,2.5),toe+Vector2(s,2),0.85,MILK)
		for j in 2:
			draw_line(ankle+Vector2((1+2*j)*s,-2),ankle+Vector2((2+2*j)*s,0),MILK,0.82,true)

func build(hip: Vector2,chest: Vector2,side: int,tone: Color,kit: Color,band: Color,flex: float,squeeze: float):
	var broad := side<0
	var spread := (12.9 if broad else 11.6)+flex
	var waist := 8.7 if broad else 7.3
	form(hip,chest,waist+1,spread+1,INK)
	form(hip,chest,waist,spread,SHADE)
	form(hip+Vector2.UP,chest+Vector2.UP,waist-1.2,spread-1.4,tone)
	for s: int in [-1,1]:
		var delay := (0.0 if s==side else 0.23)+(0.0 if broad else 0.42)
		var twitch := beat(3.02+delay,3.1+delay,3.14+delay,3.32+delay)
		var pec := chest+Vector2(s*(5.2-0.65*squeeze),1.75-3.1*twitch)
		var r := 5.65+0.9*flex+0.64*twitch
		form(pec,pec+Vector2(s*3,-1),r,r-0.8,SHADE)
		draw_arc(pec,r-0.22,0.65,2.52,10,Color("893638"),0.84,true)
		form(pec+Vector2.UP,pec+Vector2(s*3,-2),r-0.75,r-1.55,tone.lightened(0.055+0.07*twitch))
		draw_arc(pec,r-2.15,3.7,5.55,9,LIGHT,1.28,true)
		for j in 2:
			draw_arc(chest.lerp(hip,0.46+j*0.16)+Vector2(s*3,0),2.6,0.55,2.6,7,SHADE,0.85,true)
		var hem := hip+Vector2(7*s,4)
		form(hip+Vector2(s*5,0),hem,7,6.8,INK)
		form(hip+Vector2(s*5,0),hem,6.1,5.9,kit)
		line(hem+Vector2(s*4,-3),hem+Vector2(s*5,1.6),0.85,band)
	line(hip+Vector2(-6,0),hip+Vector2(6,0),5,kit)
	line(hip+Vector2(-9,-4),hip+Vector2(9,-4),1.48,band)
	dot(hip+Vector2(0,-3),2.3,INK)
	dot(hip+Vector2(0,-3),1.55,GOLD)
