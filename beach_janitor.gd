extends Node2D

const Contest = preload("res://flex_off.gd")
const Rig = preload("res://janitor_rig.gd")
const Cart = preload("res://trophy_cart.gd")
const HISTORY := 39.0
const LIFT := 0.0
const HOME := Vector2(1210,617)
# Local contest seconds paired with the Studio clock. Keep the peak aligned
# with the existing shock, cheers and exchange of looks.
const CUES := [Vector2(5.6,0),Vector2(7.43,1.42),Vector2(8.44,3.64),
	Vector2(9.24,5.03),Vector2(9.66,5.72),Vector2(10.98,6.52),
	Vector2(12.34,8.96),Vector2(13.12,11.38),Vector2(14.86,12.0)]
var artist := preload("res://janitor_illustration.gd").new()
var rig := Rig.new()
var at_bucket := false
var clock := 0.0
var t := 0.0
var origin := Vector2.ZERO
var clip := Rig.ROUTINE
var expression := 0
var mass := 1.0
var width := 1.0
var moustache := true

func interval(a: float,b: float,c: float,d: float) -> float:
	return rig.hold(clock,a,b,c,d)

func towel() -> float:
	return interval(39.6,40.38,42.86,43.56)

func elevation() -> float:
	return 23*interval(1.05,1.86,4.14,4.88)

func reveal() -> float:
	return rig.tension

func seek(seconds: float):
	clock = fposmod(seconds,48.0)
	var u := clock-Contest.START
	visible = (u<5.4 or u>=14.9) if at_bucket else (u>=CUES[0].x and u<CUES[-1].x)
	if not visible: return
	if at_bucket:
		home_pose()
	else:
		boardwalk_pose(u)
	queue_redraw()

func boardwalk_pose(u: float):
	for i in range(1,CUES.size()):
		var end: Vector2 = CUES[i]
		if u<=end.x:
			var start: Vector2 = CUES[i-1]
			t = remap(u,start.x,end.x,start.y,end.y)
			break
	rig.janitor(clip,t,width,1.0)
	var x := 418-251*smoothstep(5.6,7.53,u)-240*smoothstep(13.0,14.86,u)
	origin = Vector2(x,494)
	stride(x,1-rig.hold(u,7.08,7.55,13.0,13.45))

func stride(x: float,amount: float):
	if amount<=0: return
	var phase := x*0.102
	for s in [-1,1]:
		var prefix := "L" if s<0 else "R"
		var step := Vector2(7*s*cos(phase),-6*maxf(0,s*sin(phase)))*amount
		rig.joints[prefix+" ankle"] += step
		rig.joints[prefix+" knee"] += step*0.55

func home_pose():
	t = clock
	var travel := interval(19.76,21.4,30.9,32.62)
	var brace := interval(0.18,0.93,4.92,5.67)
	origin = HOME+Vector2(133*travel-12*brace,0)
	var grab := interval(0.48,1.05,4.88,5.36)
	var look := interval(41.14,41.76,44.34,44.92)
	var pull := interval(42.15,42.86,43.92,44.33)
	var under := interval(1.82,2.56,3.65,4.14)
	var wave := sin(PI*clock)
	var tilt := grab+look
	var action := grab+pull
	rig.reset()
	rig.turn = 0.23*(1-tilt)
	rig.head_turn = absf(0.48-tilt)
	rig.look_right = tilt>0.48
	rig.stoop = 0.38+0.38*tilt
	rig.cart_hand = action>0.5
	rig.blink = interval(4.84,4.88,4.97,5.02)>0 or interval(41.34,41.38,41.45,41.5)>0
	var hip := Vector2(0,-38)
	var chest := hip+Vector2(-4+7*tilt,-17+0.4*wave+pull*(1-towel())*4)
	var head := chest+Vector2(-3+6*tilt,-10+2*pull*(1-towel()))
	rig.chain(["Hip","Chest","Head"],[hip,chest,head])
	var sweep := -24+7*wave
	var floor_tip := Vector2(lerpf(sweep,52+12*sin((clock-2.56)*TAU),under),-2)
	var pivot := Vector2(-9+17*under,-32+under*4)
	var shaft := floor_tip.direction_to(pivot)
	rig.mop = [floor_tip,floor_tip+shaft*68]
	for s: int in [-1,1]:
		var seat := hip+Vector2(5*s,0)
		var step_out := interval(0.18 if s<0 else 0.53,0.55 if s<0 else 0.93,
			5.28 if s<0 else 4.92,5.67 if s<0 else 5.3)
		var shoe := Vector2(9*s+12*(brace-step_out),-4-3*sin(step_out*PI))
		var knee := seat.lerp(shoe,0.5)+Vector2(-2,0)
		var shoulder := chest+Vector2(10*s,2)
		var wrist := pivot
		var key := "L grip" if s<0 else "R grip"
		if s>0:
			wrist = pivot+shaft*13
			var contact := Cart.handle(elevation())-origin
			if pull>0:
				contact = Cart.hem(towel())-HOME
			wrist = wrist.lerp(contact,action)+Vector2(0,-5)*sin(action*PI)
		if s<0 or action==0: rig.targets[key] = wrist
		var elbow := rig.reach(shoulder,wrist,s)
		if s>0 and action>0:
			# Keep the elbow below the grip when the handle passes shoulder height.
			var bent := shoulder+Vector2(8,13)
			if pull>0:
				bent = shoulder+Vector2(14,9-9*towel())
			elbow = rig.reach(shoulder,pivot+shaft*13,s).lerp(bent,action)
		rig.limbs(s,[hip,seat,knee,shoe],[chest,shoulder,elbow,wrist])
	stride(origin.x,sin(PI*travel))

func _draw():
	if not rig.joints.is_empty(): artist.paint(self,origin)
