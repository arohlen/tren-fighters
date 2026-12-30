extends Node2D

# Coordinates are relative to the feet of the bench. Only scenery time drives this routine.
const PERIOD := 48.0
const START := 3.5
const INK := Color("472839")
const SUN := Color("ffce79")
const WHITE := Color("fff3d4")
const TAN := Color("d66a42")
const SKIN := Color("ffac67")
const BRONZE := Color("a64735")
const TURQ := Color("37bcb6")
const BLUE := Color("274862")
const STEEL := Color("acb4b1")
const RED := Color("de4333")
const ORANGE := Color("ff883d")
const REST := Vector2(77,-78)
const CATCH := Vector2(60,-53)
var t := 0.0

func seek(seconds: float):
	t = fposmod(seconds,PERIOD)
	queue_redraw()

func recording() -> bool:
	return t>=7.44 and t<8.76

func progress_at(a: float,b: float) -> float:
	return smoothstep(a,b,t)

func beat(a: float,b: float,c: float,d: float) -> float:
	return progress_at(a,b)*(1-progress_at(c,d))

func dot(p: Vector2,r: float,c: Color):
	draw_circle(p,r,c,true,-1,true)

func stroke(a: Vector2,b: Vector2,r: float,c: Color):
	draw_line(a,b,c,2*r,true)
	dot(a,r,c)
	dot(b,r,c)

func limb(a: Vector2,b: Vector2,r: float,c: Color):
	stroke(a,b,r+0.9,INK)
	stroke(a,b,r,c)

func bar_position() -> Vector2:
	var lift := progress_at(3.12,3.54)
	var drop := clampf((t-4.02)/0.31,0,1)
	var center := REST.lerp(Vector2(63,-84),lift)
	center.y += 1.35*sin(44*t)*beat(3.35,3.65,4.0,4.24)
	center = center.lerp(CATCH,drop*drop)
	var bounce := maxf(t-4.33,0)
	center.y -= 4.2*absf(sin(29*bounce))*exp(-7*bounce)
	for effort: float in [5.08,5.83,7.95]:
		center.y -= 3.0*beat(effort,effort+0.18,effort+0.19,effort+0.27)
	center = center.lerp(Vector2(64,-86),progress_at(9.50,9.97))
	return center.lerp(REST,progress_at(9.97,10.31))

func _draw():
	var center := bar_position()
	draw_set_transform(Vector2(80,0),0,Vector2(1,0.07))
	dot(Vector2.ZERO,69,Color("71354568"))
	draw_set_transform(Vector2.ZERO)
	for x in [32,94]:
		limb(Vector2(x,-25),Vector2(x+3,0),2.6,BLUE)
		limb(Vector2(x-5,0),Vector2(x+9,0),1.6,INK)
	for x in [50,104]:
		limb(Vector2(x,-2),Vector2(x,-82),2.1,STEEL)
		draw_line(Vector2(x+1,-4),Vector2(x+1,-80),BLUE,1.3,true)
		for j in 8:
			dot(Vector2(x,-35-j*5),0.83,INK)
		limb(Vector2(x,-75),Vector2(x-6,-75),1.5,BLUE)
		limb(Vector2(x,-50),Vector2(x-20,-50),1.8,BLUE)
		stroke(Vector2(x,-52),Vector2(x-20,-52),0.7,SUN)
	limb(Vector2(27,-26),Vector2(102,-26),4.6,INK)
	stroke(Vector2(27,-27),Vector2(102,-27),3.7,RED)
	stroke(Vector2(28,-29),Vector2(101,-29),0.84,ORANGE)
	var p := pose()
	spotter(p)
	plates(center+Vector2(28,-3),1)
	lifter(p)
	limb(center+Vector2(-37,4),center+Vector2(37,-4),1.7,STEEL)
	draw_line(center+Vector2(-36,3),center+Vector2(36,-5),WHITE,0.8,true)
	for side: int in [-1,1]:
		if t>=3 and t<9.68: fingers(p.press[(side+1)>>1][2],SKIN,LIGHT)
	if p.rescue>0.85: fingers(p.assist[0][2],TAN,SKIN)
	plates(center+Vector2(-28,3),-1)
	var small := tiny_plate(center)
	dot(small,4.5,INK)
	dot(small,3.6,SUN)
	dot(small,1.6,INK)
	if (t>=11.98 and t<12.86) or (t>=44.94 and t<45.55):
		stroke(small+Vector2(-3,2),small+Vector2(-1,3),1.25,SKIN)
	if t>4.33 and t<4.59:
		for side: int in [-1,1]:
			for i in 3:
				var ray := Vector2.from_angle(-1.1+i*0.8)
				ray.x *= side
				var at := center+Vector2(side*32,0)
				draw_line(at+ray*9,at+ray*(11+7*progress_at(4.33,4.59)),WHITE,1.5,true)

func tiny_plate(center: Vector2) -> Vector2:
	var off := beat(11.98,12.54,44.95,45.55)
	var p := center+Vector2(-36,4)
	return p.lerp(Vector2(22,-37),off)+Vector2(-10*sin(PI*off),0)

func plates(at: Vector2,side: int):
	for j in 3:
		var x := at.x+side*(j-1)*4.3
		var r := 12.5-j*0.8
		limb(Vector2(x,at.y-r),Vector2(x,at.y+r),2.65,BLUE)
		stroke(Vector2(x+0.6,at.y-r),Vector2(x+0.6,at.y-r+6),1,STEEL)
		if j==1:
			draw_line(Vector2(x,at.y-r+9),Vector2(x,at.y+6),TURQ,1.6,true)
	dot(at+Vector2(side*6,0),3,INK)
	dot(at+Vector2(side*6,0),1.7,STEEL)

# Projected two-link arm. Foreshorten both links together for close grips.
func arm(root: Vector2, target: Vector2, side: int, length: float) -> PackedVector2Array:
	var delta := target-root
	var bend := minf(delta.length()*0.72,sqrt(maxf(0,length*length-delta.length_squared()*0.25)))
	var pole := delta.normalized().orthogonal()*side
	if length>20:
		# Lifter turns from seated to supine. Keep elbows outside the rib cage.
		pole = Vector2(side*absf(pole.x),absf(pole.y))
		bend = minf(bend,9.0)
	var joint := root+delta*0.5+pole*bend
	return PackedVector2Array([root,joint,target])

func grip(center: Vector2, side: int) -> Vector2:
	return center+Vector2(side*13,-side*1.4)

func pose() -> Dictionary:
	var center := bar_position()
	var lying := beat(1.75,2.52,10.48,11.19)
	var strain := beat(4.24,4.41,9.48,9.76)
	var hope := beat(6.23,6.59,7.64,7.97)
	var kick := strain*(1-hope)*(1-progress_at(8.47,8.85))
	var slap := beat(0.35,0.46,0.5,0.74)+beat(0.86,0.96,1.0,1.23)
	var hip := Vector2(32+8*lying,-39)
	var shoulder := hip+Vector2(27,0).rotated(lerpf(-1.65,-0.15,lying))
	shoulder.y += (0.65*sin(PI*t)+slap)*(1-lying)-strain
	var reach := beat(2.56,3.0,9.68,10.16)
	var notice := beat(5.86,6.31,8.75,9.19)
	var raise := beat(6.38,6.91,8.8,9.25)
	var rotate := beat(7.04,7.44,8.83,9.14)
	var rescue := beat(9.12,9.5,10.31,10.67)
	var chest := Vector2(139-3*notice-13*rescue,-69+0.7*sin(t*TAU/2)+5*rescue)
	var phone := Vector2(121,-54).lerp(Vector2(117,-70),raise)+Vector2(5,6)*rescue
	var angle := rotate*PI/2-0.1*(1-rotate)
	var press := []
	var assist := []
	for side: int in [-1,1]:
		var at := shoulder+Vector2(9*side,1).lerp(Vector2(side*3,-side*3),lying)
		var hand := at+Vector2(side*2,22).lerp(Vector2(-16+side*4,4+side*2),lying)
		if side<0:
			hand += Vector2(-9,-16)*(beat(0.02,0.31,0.36,0.47)+beat(0.52,0.8,0.87,0.96))
			hand = hand.lerp(shoulder+Vector2(2,5),slap)
			hand = hand.lerp(tiny_plate(center)+Vector2(-2,2),beat(11.64,11.98,12.86,13.17)+beat(44.61,44.94,45.55,45.9))
		hand = hand.lerp(grip(center,side),reach)+Vector2(-7,-8)*sin(PI*reach)
		press.append(arm(at,hand,side,23.5))
		var edge := Vector2(side*6,lerpf(4,-side*10,minf(1,rotate*2)))
		edge.x = lerpf(edge.x,3,maxf(0,rotate*2-1))
		var palm := phone+edge.rotated(angle)
		if side<0: palm = palm.lerp(center+Vector2(36,-4),rescue)
		assist.append(arm(chest+Vector2(side*8,1),palm,1,18.5))
	return {hip=hip,shoulder=shoulder,lying=lying,strain=strain,hope=hope,kick=kick,slap=slap,
		press=press,assist=assist,chest=chest,phone=phone,angle=angle,notice=notice,rescue=rescue}

const SHADE := Color("913b38")
const HAIR := Color("642935")
const NAVY := Color("212e4b")
const LIGHT := Color("ffe0a2")

# Tangent contours let the deltoid taper into the elbow without a ring at the joint.
func taper(a: Vector2,b: Vector2,r: float,s: float,c: Color):
	var n := (b-a).normalized().orthogonal()
	draw_colored_polygon(PackedVector2Array([a+n*r,b+n*s,b-n*s,a-n*r]),c)
	dot(a,r,c)
	dot(b,s,c)

func muscle(chain: PackedVector2Array, bulk: float, base: Color, light: Color, wrap: bool):
	var a := chain[0]
	var b := chain[1]
	var h := chain[2]
	var peak := a.lerp(b,0.44)+Vector2(0,-0.7)
	var fore := b.lerp(h,0.26)
	for edge: float in [0.95,0.0]:
		var c := INK if edge else SHADE
		taper(a,peak,bulk+edge,bulk*0.92+edge,c)
		taper(peak,b,bulk*0.92+edge,3.65+edge,c)
		taper(b,fore,3.65+edge,bulk*0.76+edge,c)
		taper(fore,h,bulk*0.76+edge,2.65+edge,c)
	var sun := Vector2(-0.45,-0.88)
	taper(a+sun,peak+sun,bulk-1,bulk*0.92-1,base)
	taper(peak+sun,b+sun,bulk*0.92-1,2.6,base)
	draw_arc(a,bulk-1.6,3.6,5.25,9,light,1.35,true)
	draw_arc(peak,bulk*0.76,0.45,1.55,7,SHADE,0.65,true)
	taper(b+sun,fore+sun,2.7,bulk*0.76-1,base)
	taper(fore+sun,h,bulk*0.76-1,2.35,base)
	stroke(fore+sun*2,fore.lerp(h,0.55)+sun*2,0.8,light)
	if wrap:
		var dir := (b-h).normalized()
		stroke(h+dir*4.4,h+dir*6.6,3.25,BLUE)
		stroke(h+dir*4.6,h+dir*5.6,3.18,TURQ)
		dot(h+dir*5+sun*1.5,0.86,WHITE)
	dot(h,4.2,INK)
	dot(h,3.45,base)

func fingers(h: Vector2, base: Color, light: Color, angle := -0.1):
	var axis := Vector2.from_angle(angle)
	var up := axis.orthogonal()
	stroke(h-axis*2.35,h+axis*2.35,3.0,INK)
	for j in 4:
		var p := h+axis*(j-1.5)*1.48
		stroke(p+up*1.8,p-up*0.55,0.86,base)
		dot(p+up*1.65,0.62,light)
	stroke(h-up*2-axis*1.9,h-up*1.4,1.07,base)

func shoe(p: Vector2, angle: float, c: Color):
	draw_set_transform(p,angle)
	limb(Vector2(-7,1),Vector2.ZERO,3.1,c)
	dot(Vector2(-2,-1),2.6,c)
	stroke(Vector2(-9,2.45),Vector2(2,2.45),0.93,WHITE)
	for i in 2:
		draw_line(Vector2(-6+i*2,-0.4),Vector2(-4+i*2,-2.0),WHITE if c==TURQ else BLUE,0.9,true)
	draw_set_transform(Vector2.ZERO)

func legs(hip: Vector2, lying: float, kick: float, seated: bool):
	for side: int in [-1,1]:
		var swing := sin(13*t)*side
		var knee := Vector2(136+side*8,-22)
		var foot := Vector2(137+side*11,-4)
		if seated:
			knee = Vector2(26+side*9,-34).lerp(Vector2(13+side*5,-39),lying)
			knee += Vector2(2*swing,-9-5*swing)*kick
			foot = Vector2(25+side*11,-4).lerp(Vector2(12+side*8,-4),lying)
			foot = foot.lerp(knee+Vector2(-30,0).rotated(-1.1+0.92*swing),kick)
		var origin := hip+Vector2(side*4,0)
		var calf := knee.lerp(foot,0.32)
		var sock := knee.lerp(foot,0.61)
		taper(origin,knee,8,6,INK)
		taper(origin,knee,7,5,BRONZE)
		taper(origin+Vector2.UP,knee+Vector2.UP,5.6,4,SKIN if seated else TAN)
		taper(knee,calf,5.3,5.6,INK)
		taper(calf,foot,5.6,3.7,INK)
		taper(knee,calf,4.25,4.6,TAN)
		taper(calf,foot,4.6,2.7,TAN)
		stroke(knee+Vector2(-1,-1),calf+Vector2(-1,0),2,SKIN)
		taper(sock,foot,3.7,2.8,WHITE)
		var across := (foot-knee).normalized().orthogonal()*3.25
		draw_line(sock-across,sock+across,RED if seated else TURQ,1.9,true)
		var cuff := origin.lerp(knee,0.47)
		taper(origin,cuff,7.9,7.1,NAVY)
		taper(origin+Vector2.UP,cuff+Vector2.UP,6.6,5.6,BLUE)
		stroke(cuff+Vector2(-4,1),cuff+Vector2(2,3),0.78,TURQ)
		shoe(foot,kick*swing*0.65,TURQ if seated else WHITE)

func face(head: Vector2, man: bool, strain: float, attention: float, hope: float, glare: float):
	var base := SKIN.lerp(RED,strain*0.68) if man else TAN
	var hair := HAIR if man else INK
	var offset := 1.65*attention if man else -1.6
	var eye_y := -0.8-strain if man else 0.6-1.6*attention
	var blink := beat(8.81,8.87,8.98,9.04)+beat(11.31,11.36,11.43,11.48) if man else beat(5.7,5.78,5.84,5.92)
	if t>16: blink = maxf(0,1-absf(fposmod(t,4.0)-(1.5 if man else 2.4))*12)
	taper(head+Vector2.UP,head+Vector2(0,4),9.9,6.9,INK)
	taper(head+Vector2.UP,head+Vector2(0,4),8.9,5.95,BRONZE)
	taper(head+Vector2(-0.65,-2),head+Vector2(offset,3),8.15,5.75,base)
	for side: int in [-1,1]:
		var ear := head+Vector2(side*8.6,1)
		dot(ear,2.4,INK)
		dot(ear,1.65,base)
		var eye := head+Vector2(offset+3.18*side,eye_y)
		var r := 2+0.58*strain if man else 1.95+0.45*attention
		if blink<0.5:
			dot(eye,r+0.35,BRONZE)
			dot(eye,r,WHITE)
			var pupil := eye+Vector2(attention*1.35-0.18,-strain*0.57) if man else eye+Vector2(-0.62,0.72-attention*1.1)
			dot(pupil,1.2,INK)
			dot(pupil+Vector2(-0.34,-0.5),0.38,WHITE)
		else: stroke(eye-Vector2(1.7,0),eye+Vector2(1.7,0),0.57,INK)
		stroke(eye+Vector2(side*2,-3),eye+Vector2(-side*1.6,-2.5+glare*1.4-strain-attention*0.45),0.86,INK)
	var mouth := head+Vector2(offset,4)
	if not man:
		taper(head+Vector2(-5,5),head+Vector2(4,5),3.7,5.1,INK)
		stroke(head+Vector2(6,4),head+Vector2(7,-3),1.85,INK)
		stroke(mouth-Vector2(2,0),mouth+Vector2(1,0.65),0.76,SKIN)
	elif recording():
		dot(mouth,2.4,INK)
		stroke(mouth+Vector2(-1,-1),mouth+Vector2(1,-1),0.56,WHITE)
		var drop := head+Vector2(8,lerpf(-2,5,progress_at(7.44,8.35)))
		dot(drop,1.42,TURQ)
		dot(drop+Vector2(-0.3,-0.5),0.68,WHITE)
	elif hope>0.65:
		draw_arc(mouth-Vector2(0,2),3.6,0.4,2.75,10,WHITE,1.75,true)
	elif strain>0.4 and attention<0.7:
		dot(mouth,3,INK)
		dot(mouth+Vector2.DOWN,1.45,RED)
		for j in 3:
			var u := fposmod(t*2.7+j*0.34,1)
			dot(head+Vector2(9+6*u,-5-10*u),1.5*(1-u),WHITE)
	else:
		stroke(mouth-Vector2(2.6,-glare),mouth+Vector2(2.6,attention),1.2,INK)
		stroke(mouth-Vector2(2,0),mouth+Vector2(1.6,attention),0.5,WHITE)
	stroke(head+Vector2(offset,0.7),head+Vector2(offset*1.45,1.55),0.87,BRONZE)
	for j in 5:
		var lock := head+Vector2(-7+3.45*j,-7-1.95*sin(j*0.83))
		dot(lock,3.8,hair)
		draw_arc(lock,2.9,3.7,5.1,7,BRONZE if man else HAIR,0.95,true)
	if man:
		stroke(head+Vector2(-8,-5.7),head+Vector2(8,-5.7),1.65,SUN)
		stroke(head+Vector2(-7,-6.5),head+Vector2(6,-6.5),0.43,LIGHT)

func torso(hip: Vector2, chest: Vector2, man: bool):
	var axis := (chest-hip).normalized()
	var n := axis.orthogonal()
	var width := 11.6 if man else 12.6
	var mid := chest-axis*6
	taper(hip,mid,8.7,width+1,INK)
	taper(mid,chest,width+1,width-1,INK)
	taper(hip,mid,7.7,width,BRONZE if man else WHITE)
	taper(mid,chest,width,width-2,RED if man else WHITE)
	taper(hip+Vector2.UP*2,mid+Vector2.UP*2,5.4,width-2,RED if man else WHITE)
	stroke(mid+n*6,chest+n*5,1.55,ORANGE if man else LIGHT)
	draw_arc(mid,6.8,0.64,2.45,9,BRONZE if man else STEEL,0.77,true)
	if not man:
		for j in 2:
			stroke(mid+Vector2(-6,4+j*3),mid+Vector2(5,2+j*3),1.05,RED if j==0 else TURQ)
	taper(hip,hip-axis*3,8.5,7.7,NAVY)
	stroke(hip-n*7,hip+n*7,3,NAVY)
	stroke(hip-n*7+axis*2,hip+n*7+axis*2,1.2,TURQ)

func lifter(p: Dictionary):
	var shoulder: Vector2 = p.shoulder
	var glare := beat(12.81,13.07,15.55,15.95)
	var gaze := beat(1.12,1.33,1.56,1.78)+beat(6.32,6.61,9.35,9.49)+beat(11.23,11.41,11.73,11.96)+glare
	var head: Vector2 = shoulder+Vector2(-2,-14).rotated(p.lying*1.67)+Vector2(5,2)*p.lying
	head += Vector2(1.8*glare,0.7*p.slap+0.8*p.kick*sin(30*t))
	legs(p.hip,p.lying,p.kick,true)
	# The far deltoid rolls behind the chest on the way down.
	var supine: bool = p.lying>0.72
	if supine:
		muscle(p.press[1],5.35,TAN,SKIN,true)
	torso(p.hip,shoulder,true)
	limb(shoulder,head,5.8,TAN)
	face(head,true,p.strain,gaze,p.hope,glare)
	for i in 2:
		var chain: PackedVector2Array = p.press[i]
		if supine and i==1: continue
		muscle(chain,5.95,SKIN,LIGHT,true)
		if t<3 or t>=9.68: fingers(chain[2],SKIN,LIGHT,0.25)
	if p.slap>0.8:
		for i in 3:
			var ray := Vector2.from_angle(2.6+0.65*i)
			draw_line(shoulder+ray*9,shoulder+ray*14,SUN,1.2,true)

func spotter(p: Dictionary):
	var hip := Vector2(137,-40)
	var chest: Vector2 = p.chest
	var head: Vector2 = chest+Vector2(-3,-15-2*p.notice)
	legs(hip,0,0,false)
	muscle(p.assist[0],6.35,TAN,SKIN,false)
	torso(hip,chest,false)
	draw_arc(chest+Vector2(-3,-2),6.4,0.12,2.95,14,BLUE,1.8,true)
	limb(chest+Vector2(-3,0),head,5,TAN)
	face(head,false,0,p.notice,0,0)
	muscle(p.assist[1],6.8,TAN,SKIN,false)
	var phone: Vector2 = p.phone
	var rotate := beat(7.04,7.44,8.83,9.14)
	draw_set_transform(phone,p.angle)
	draw_rect(Rect2(-6,-10,12,20),INK)
	draw_rect(Rect2(-4.6,-8.6,9.2,17.2),Color("6ddfd8"))
	if rotate>0.85:
		draw_rect(Rect2(-4,-8,8,16),BLUE)
		dot(Vector2(-2,6),1.65,RED)
		draw_rect(Rect2(-2,-2,4,5),WHITE,false,0.8)
	else:
		for i in 3:
			var scroll := -6+fposmod(i*4.5-4.5*smoothstep(0.15,0.46,fposmod(t,1.5)),13.5)
			draw_line(Vector2(-3,scroll),Vector2(2,scroll),WHITE,1.25,true)
	draw_set_transform(Vector2.ZERO)
	for i in 2:
		if i==0 and p.rescue>0.85: continue
		var palm: Vector2 = p.assist[i][2]
		fingers(palm,TAN,SKIN,PI*0.48)
	if rotate<0.25:
		stroke(p.assist[1][2],phone+Vector2(3,3+2*sin(6*t)),1.6,TAN)
	if recording():
		draw_rect(Rect2(phone+Vector2(-21,-22),Vector2(24,10)),INK)
		dot(phone+Vector2(-17,-17),1.95,RED)
		draw_string(ThemeDB.fallback_font,phone+Vector2(-14,-14),"REC",HORIZONTAL_ALIGNMENT_LEFT,17,7,WHITE)
