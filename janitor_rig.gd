extends RefCounted

# Screen-space landmarks in gameplay pixels. Lengths are projected, not bone constraints.
var joints := {}
var targets := {}
var chains := []
var turn := 0.0
var rear := false
var tension := 0.0
var mop := []
var side_names := ["L","R"]
const ROUTINE := 7
const DURATION := 12.0
var beat := ""
var stoop := 0.0
var pinch := 0.0
var scratch_amount := 0.0
var glance := 0.0
var blink := false
var head_turn := 0.0
var head_back := false
var look_right := false
var cart_hand := false

func chain(names: Array,points: Array):
	chains.append(names)
	for i in names.size():
		joints[names[i]] = points[i]

func reset():
	joints.clear()
	targets.clear()
	chains.clear()
	mop.clear()
	turn = 0
	rear = false
	tension = 0
	beat = ""
	stoop = 0
	pinch = 0
	scratch_amount = 0
	glance = 0
	blink = false
	head_turn = 0
	head_back = false
	look_right = false
	cart_hand = false

func limbs(side: int,leg: Array,arm: Array):
	var s: String = side_names[int(side>0)]
	chain(["Hip",s+" hip",s+" knee",s+" ankle"],leg)
	chain(["Chest",s+" shoulder",s+" elbow",s+" wrist"],arm)

func reach(a: Vector2,c: Vector2,bend: float) -> Vector2:
	# Circle intersection of the upper arm and forearm around shoulder and grip.
	var axis := a.direction_to(c)
	var half_span := a.distance_to(c)*0.5
	return a.lerp(c,0.5)+axis.orthogonal()*bend*sqrt(maxf(0,15.5*15.5-half_span*half_span))

# Matching landmarks for the existing Natural.win cartoon, including its deliberate stretches.
func natural(t: float):
	reset()
	var u := smoothstep(0.04,0.64,t)
	var hip := Vector2(0,-27)
	var chest := Vector2(-5*u,-48-2*u)
	chain(["Hip","Chest","Head"],[hip,chest,chest+Vector2(1,-9)])
	for s in [-1,1]:
		var hand := (hip+Vector2(17,-2)).lerp(Vector2(28,-52),u)
		var arm := [chest,chest+Vector2(9,5),chest+Vector2(18,18),hand]
		if s<0:
			arm = [chest,chest,chest+Vector2(-18,10),(hip+Vector2(-14,-3)).lerp(hip+Vector2(-5,-3),u)]
		limbs(s,[hip,hip,Vector2(10*s,-17),Vector2(14*s,-4)],arm)
	targets["Egg"] = joints["R wrist"]+Vector2(0,-12)

func janitor(clip: int,t: float,width: float,height: float):
	reset()
	if clip==ROUTINE:
		performance(fposmod(t,DURATION),width,height)
		return
	var sweep := clip==3
	var scratch := clip==4
	var flex := clip==5
	var adjust := clip==6
	var wave := sin(t*TAU/(3.0 if flex else 2.0))
	turn = 1.0 if clip==1 else (0.53 if sweep else (0.34 if scratch else 0.0))
	rear = clip==2 or flex or scratch
	head_turn = turn
	head_back = rear
	stoop = float(sweep)
	scratch_amount = float(scratch)
	pinch = float(adjust)
	if flex:
		tension = smoothstep(0.1,0.75,t)*(1-smoothstep(2.15,2.95,t))
	var lean := -12.0+1.5*wave if sweep else -turn*4
	var hip := Vector2(0,-39*height+(3 if sweep else 0))
	var chest := hip+Vector2(lean,-(20+3*tension)*height+0.45*wave+(5 if sweep else 0))
	var head := chest+Vector2(-turn*6,-10.9+(3 if sweep or adjust else 0))
	chain(["Hip","Chest","Head"],[hip,chest,head])
	if sweep:
		mop = [Vector2(-38+7*wave,-2),Vector2(5+3*wave,-58)]
	for s: int in [-1,1]:
		var sign_x := s*(1-0.8*turn)
		var pelvis := hip+Vector2(sign_x*5,0)
		var foot := Vector2(s*(10-6*turn),-4)
		var knee := pelvis.lerp(foot,0.5)+Vector2(sign_x*1.1-4*turn,0)
		var shoulder := chest+Vector2(sign_x*(11+8*tension)*width,2.7-s*turn*3)
		var wrist := shoulder+Vector2(s*3.2-5*turn,26*height)
		var elbow := shoulder+Vector2(s*2.7,13*height)
		var key := "L grip" if s<0 else "R grip"
		if sweep:
			wrist = mop[0].lerp(mop[1],0.39 if s<0 else 0.7)
			targets[key] = wrist
			elbow = reach(shoulder,wrist,s)
		if scratch and s>0:
			wrist = chest+Vector2(-1,4+2*sin(4*PI*t))
			elbow = shoulder+Vector2(7,-12)
		if flex:
			elbow = shoulder+Vector2(s*2.7,13*height).rotated(-s*1.51*tension)*(1+0.18*tension)
			wrist = elbow+Vector2(0.5*s,14*height).rotated(-s*PI*1.085*tension)
		if adjust:
			var amount := smoothstep(0,0.55,t)*(1-smoothstep(1.3,1.95,t))
			var button := chest+Vector2(0,9)
			targets["Washer"] = button
			wrist = wrist.lerp(button+Vector2(6*s,2 if s<0 else 7),amount)
			elbow = elbow.lerp(shoulder+Vector2(s*6,12),amount)
		limbs(s,[hip,pelvis,knee,foot],[chest,shoulder,elbow,wrist])

func measure(s: String) -> String:
	return "%s   %4.1f  /  %4.1f" % [s,joints[s+" shoulder"].distance_to(joints[s+" elbow"]),joints[s+" elbow"].distance_to(joints[s+" wrist"])]

# Every channel is a function of one clock. Seeking, reverse stepping and
# exports therefore take the same path as uninterrupted playback.
func hold(t: float,a: float,b: float,c: float,d: float) -> float:
	return smoothstep(a,b,t)*(1-smoothstep(c,d,t))

func performance(t: float,width: float,height: float):
	var wave := sin(PI*t)
	var park := hold(t,1.42,2.52,10.05,11.38)
	var free := hold(t,2.56,3.54,9.24,10.05)
	var upright := hold(t,2.66,3.8,9.02,9.96)
	var rotate := hold(t,2.79,4.0,6.92,8.0)
	var nod := hold(t,8.08,8.38,9.03,9.45)
	var back_angle := hold(t,2.67,3.9,6.79,7.88)
	stoop = 1-upright
	turn = lerpf(0.53,0.0,upright)+0.96*sin(rotate*PI)*upright
	turn = clampf(turn,0,1)
	rear = rotate>0.5
	head_turn = clampf(0.53*stoop+sin(back_angle*PI),0,1)
	head_back = back_angle>0.5
	blink = hold(t,1.25,1.29,1.34,1.39)>0.5 or hold(t,7.89,7.94,8.01,8.06)>0.5
	glance = hold(t,7.36,7.61,8.02,8.21)
	scratch_amount = hold(t,3.64,4.34,4.96,5.65)
	tension = hold(t,5.03,5.72,6.52,7.16)
	pinch = hold(t,8.18,8.58,8.96,9.31)
	var recoil := hold(t,5.48,5.7,5.71,5.98)
	var itch := scratch_amount*sin(5*PI*(t-4.12))
	var tug := pinch*sin((t-8.6)*TAU*3)
	beat = "Sweep"
	for cue in [[1.42,"Plant"],[2.62,"Turn"],[3.74,"Scratch"],[5.06,"Flex"],[6.63,"Recover"],[7.56,"Look"],[8.17,"Button"],[9.29,"Regrip"],[11.39,"Sweep"]]:
		if t>=cue[0]: beat = cue[1]
	var origin := Vector2(-38+7*wave,-2).lerp(Vector2(-47,-2),park)
	var angle := lerpf(0.65-0.085*wave,-0.035,park)
	mop = [origin,origin+Vector2.UP.rotated(angle)*70]
	var shift := -13*park+17*free
	var hip := Vector2(shift,-39*height+3*stoop+0.7*sin(PI*free))
	var chest := hip+Vector2((-12+1.5*wave)*stoop-4*turn*upright,
		-(20+3*tension)*height+0.45*wave+5*stoop-0.8*recoil+0.52*itch)
	var head := chest+Vector2(-head_turn*6,-10.9+2.7*stoop+2.6*nod+itch*0.42)
	chain(["Hip","Chest","Head"],[hip,chest,head])
	var button := chest+Vector2(0,9)
	if pinch>0: targets["Washer"] = button
	for s: int in [-1,1]:
		var sign_x := s*(1-0.8*turn)
		var pelvis := hip+Vector2(sign_x*5,0)
		# Transfer the weight one foot at a time.
		var step_out := hold(t,1.48 if s<0 else 1.94,1.96 if s<0 else 2.46,
			10.7 if s<0 else 10.1,11.29 if s<0 else 10.66)
		var pivot := hold(t,2.64 if s>0 else 3.13,3.19 if s>0 else 3.73,
			9.15 if s>0 else 8.82,9.89 if s>0 else 9.24)
		var foot := Vector2(s*7-13*step_out+(17+s*3)*pivot,-4-3*sin(PI*step_out)-3*sin(PI*pivot))
		var knee := pelvis.lerp(foot,0.5)+Vector2(sign_x*1.1-4*turn,0)
		var shoulder := chest+Vector2(sign_x*(11+8*tension+recoil)*width,2.7-s*turn*3)
		var release := hold(t,2.52 if s<0 else 1.64,3.24 if s<0 else 2.32,
			9.46 if s<0 else 10.48,10.02 if s<0 else 11.24)
		var grasp: Vector2 = mop[0].lerp(mop[1],0.39 if s<0 else 0.7)
		var elbow := shoulder+Vector2(s*2.7,13*height).rotated(-s*1.51*tension)*(1+0.18*tension)
		var wrist := elbow+Vector2(0.5*s,14*height).rotated(-s*PI*1.085*tension)
		if s>0 and scratch_amount>0:
			# Raise the elbow on an arc, then unwrap the forearm into the flex.
			var lifting := smoothstep(3.64,4.34,t)
			var raised := shoulder+Vector2(2.7,13*height).rotated(-2.95*lifting)
			var contact := chest+Vector2(3.2,2+1.6*itch)
			var curling := lerp_angle(0,(contact-raised).angle()-PI/2,lifting)
			var opening := 1-smoothstep(4.96,5.65,t)
			var arc := lerp_angle((elbow-shoulder).angle(),(raised-shoulder).angle(),opening)
			elbow = shoulder+Vector2.from_angle(arc)*lerpf(elbow.distance_to(shoulder),raised.distance_to(shoulder),opening)
			var length := lerpf(14*height,clampf(raised.distance_to(contact),13,16),lifting*opening)
			# Uncurl on one arc, independent of the opposite arm's wind-up.
			var peak_angle := Vector2(0.5,14*height).angle()-PI/2-PI*1.085
			var angle_out := lerpf(peak_angle,curling,opening)
			wrist = elbow+Vector2(0,length).rotated(angle_out)
		if pinch>0:
			var target := button+Vector2(6*s+tug*0.6,2+tug*0.7 if s<0 else 7-tug*0.25)
			var bent := shoulder+Vector2(s*6,12)
			var bend := lerp_angle((wrist-elbow).angle(),(target-bent).angle(),pinch)
			var reach_length := lerpf(wrist.distance_to(elbow),target.distance_to(bent),pinch)
			elbow = elbow.lerp(bent,pinch)
			wrist = elbow+Vector2.from_angle(bend)*reach_length
		if release<1:
			var arc := sin(release*PI)
			wrist = grasp.lerp(wrist,release)+Vector2(2*s,-5)*arc
			elbow = reach(shoulder,wrist,s).lerp(elbow,release)+Vector2(3*s,0)*arc
			if release==0.0: targets["L grip" if s<0 else "R grip"] = grasp
		limbs(s,[hip,pelvis,knee,foot],[chest,shoulder,elbow,wrist])

