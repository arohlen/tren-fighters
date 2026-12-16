extends CharacterBody2D

const SPEED = 360.0
const GRAVITY = 2000.0
var grace := 0.0
var buffer := 0.0
var recoil_x := 0.0

var rage := 0.0
var shield := false
var boost := 0.0
var crash := 0.0
var foam := 0.0
var flex := 0.0
var scream := 0.0

func tempo() -> float:
	return 1.5 if boost>0 else 1.0

func tick_buffs(dt: float):
	flex = maxf(0,flex-dt)
	scream = maxf(0,scream-dt)
	foam = maxf(0,foam-dt)
	rage = maxf(0,rage-dt)
	if rage<=0:
		shield = false
	if boost>0:
		boost = maxf(0,boost-dt)
		if boost<=0:
			crash = 2
	else:
		crash = maxf(0,crash-dt)

var facing := 1.0
var wall := 0.0
var used_wall := 0.0
var extra := true
var low := false
var dropped: PhysicsBody2D
var visual_offset := Vector2.ZERO
# Godot's contact flags describe the most recent move_and_slide. After a
# rewind the first step needs the contacts from the restored tick instead.
var restored_contact := false
var restored_floor := false
var restored_support: PhysicsBody2D
var collider := CollisionShape2D.new()
var ink: Color
var emote := preload("res://emotes/emote.gd").new()
var look := 0
var phase := 0.0
var age := 0.0
var lean := 0.0
var squat := 0.0
var stride := 0.0
var air := 0.0
var slide := 0.0
enum Strike { NONE, PUNCH, KICK }
var attack := Strike.NONE
var overswing := 0.0
var wind := 0.0
var recovery := 0.0
var stun := 0.0
var protection := 0.0
var dead := false
var item: Node2D
var flash := 0.0
var spin_recovery := false
var tumble := 0.0

func strike(kind: Strike):
	if dead or stun > 0 or recovery > 0 or kind == Strike.NONE:
		return
	if item and item.phase!=item.Phase.IDLE:
		return
	attack = kind
	overswing = randf_range(-0.698,0.698) if rage>0 else 0.0
	wind = 0.0
	recovery = 0.34 if kind == Strike.PUNCH else 0.46

func impact() -> Strike:
	var delay := 0.058 if attack == Strike.PUNCH else 0.083
	if attack == Strike.NONE or wind < delay:
		return Strike.NONE
	var result := attack
	attack = Strike.NONE
	return result

func receive(kind: Strike, direction: float):
	spin_recovery = false
	recoil_x = 0
	flash = 0.14
	var kick := kind == Strike.KICK
	if item:
		item.cancel()
	if kick and item:
		item.release(direction)
	stun = 0.25 if kick else 0.15
	protection = stun + 0.09
	velocity = Vector2(direction * (105 if kick else 840),-145)
	buffer = 0
	attack = Strike.NONE
	recovery = 0
	anim = Strike.NONE
	if item:
		item.sync_grip()

var anim := Strike.NONE

func _init():
	collider.shape = RectangleShape2D.new()
	collider.shape.size = Vector2(26,64)
	collider.position.y = -32
	add_child(collider)
	add_child(emote)
	floor_snap_length = 3
	platform_floor_layers = 1

func support() -> PhysicsBody2D:
	for i in get_slide_collision_count():
		var hit := get_slide_collision(i)
		if hit.get_normal().y < -0.8:
			return hit.get_collider()
	return null

func step(dt: float, axis: float, down: bool, jump: bool):
	var ground := restored_floor if restored_contact else is_on_floor()
	var base := restored_support if restored_contact else support()
	restored_contact = false
	tumble = move_toward(tumble,0,dt*2)
	if dead:
		return
	if attack != Strike.NONE:
		anim = attack
	tick_buffs(dt)
	wind += dt*tempo()
	flash -= dt
	recovery -= dt*tempo()
	protection -= dt
	stun -= dt
	if stun<=0:
		spin_recovery = false
	if stun > 0:
		# Allow braking during barbell recovery without damping hit knockback.
		if spin_recovery and axis*velocity.x<=0:
			velocity.x = move_toward(velocity.x,0.0,dt*SPEED/0.08)
		velocity.y += GRAVITY*dt
		move_and_slide()
		pose(dt)
		return
	if dropped and position.y > dropped.position.y + 14:
		remove_collision_exception_with(dropped)
		dropped = null
	grace = 0.1 if ground else grace - dt
	buffer = 0.12 if jump else buffer - dt
	if ground:
		extra = true
		used_wall = 0
	low = ground and down
	collider.shape.size.y = 42 if low else 64
	collider.position.y = -collider.shape.size.y / 2
	if low and jump and base and base.is_in_group("pass"):
		dropped = base
		add_collision_exception_with(base)
		position.y += 5
		grace = 0
		buffer = 0
	var lunging: bool = recoil_x!=0 or (item and item.kind==item.Kind.KETTLEBELL and item.phase!=item.Phase.IDLE)
	if axis and attack == Strike.NONE and not lunging:
		facing = signf(axis)
	var speed := SPEED*(1.8 if boost>0 else 0.36 if crash>0 else 1.0)
	if item and (item.spinning() or item.phase==item.Phase.CONSUME):
		speed *= 0.4
	var target := axis * speed * (0.32 if low else 1.0)
	velocity.x = move_toward(clampf(velocity.x,-speed,speed),target,dt*speed/(0.1 if axis else 0.08))
	velocity.y = minf(950,velocity.y + dt*GRAVITY)
	if wall and axis * wall < 0:
		velocity.y = minf(velocity.y,155)
	if buffer > 0 and (grace > 0 or (wall and wall != used_wall) or extra):
		if grace > 0:
			velocity.y = -800
		elif wall and wall != used_wall:
			used_wall = wall
			velocity = Vector2(wall*SPEED,-800)
			facing = wall
		elif extra:
			extra = false
			velocity.y = -sqrt(2*GRAVITY*128)
		if boost>0:
			velocity.y *= sqrt(1.3)
		buffer = 0
		grace = 0
	# Keep the short shove independent of steering acceleration.
	var steering := 0.0 if lunging else velocity.x
	velocity.x = steering
	velocity.x += recoil_x
	move_and_slide()
	if is_on_wall():
		recoil_x = 0
	else:
		velocity.x = steering
		recoil_x = move_toward(recoil_x,0,dt*3200)
	wall = get_wall_normal().x if is_on_wall() else 0.0
	if not ground and is_on_floor():
		squat = 12
	pose(dt)

func pose(dt: float):
	age += dt
	phase += velocity.x * dt / 19
	var blend := 1-exp(-20*dt)
	lean = 0.0 if spin_recovery else lerpf(lean,clampf(velocity.x/360,-1,1)*10,blend)
	stride = lerpf(stride,minf(absf(velocity.x)/360,1) if is_on_floor() else 0.0,blend)
	squat = lerpf(squat,21.0 if low else 0.0,blend)
	air = lerpf(air,0.0 if is_on_floor() else 1.0,blend)
	slide = lerpf(slide,wall if velocity.y > 0 else 0.0,blend)
	if item:
		item.sync_grip()
	queue_redraw()

func stroke(a: Vector2,joint: Vector2,b: Vector2,w: float,c: Color,tip_radius: float):
	# Cover both square ends and the outside of the bend with the same fill.
	var s := scale.x
	draw_line(a*s,joint*s,c,w*s,true)
	draw_line(joint*s,b*s,c,w*s,true)
	draw_circle(a*s,w*s/2,c,true,-1,true)
	draw_circle(joint*s,w*s/2,c,true,-1,true)
	draw_circle(b*s,tip_radius*s,c,true,-1,true)

func limb(a: Vector2,b: Vector2,bend: float,c: Color,offset := Vector2.ZERO):
	var joint := (a+b)/2 + Vector2(bend, -absf(bend)*0.32) + offset
	stroke(a,joint,b,7,c,4.6)

func hip_position() -> Vector2:
	var bob := sin(age*3)*1.3 + absf(cos(phase))*stride*3
	return Vector2(0,-27+squat*0.58+bob)

func extension() -> float:
	return smoothstep(0,0.07,wind)*(1-smoothstep(0.11,0.24,wind))

func neck_position() -> Vector2:
	var neck := hip_position() + Vector2(lean,-21+squat*0.42)
	if anim != Strike.NONE:
		neck.x += facing*extension()*(12 if anim == Strike.PUNCH else -10)
	if stun > 0 and not spin_recovery:
		neck.x = signf(velocity.x)*12
	if crash>0:
		neck += Vector2(facing*12,9+sin(age*16)*2)
	if boost>0:
		neck.x += sin(age*90)*1.7
	return neck

func near_hand_carry() -> bool:
	return item!=null and item.kind in [item.Kind.DUMBBELL,item.Kind.KETTLEBELL,item.Kind.RAGE]

func raised_knee() -> Vector2:
	return Vector2(facing*15,5-squat*0.2)

func grip_position() -> Vector2:
	if item and item.kind==item.Kind.RAGE:
		return item.syringe_grip()
	if item and item.kind==item.Kind.SHAKER:
		return item.shaker_grip()
	if item and item.kind==item.Kind.BARBELL:
		return item.bar_center().rotated(tumble)
	if near_hand_carry():
		var sway := sin(phase)*stride*4
		var hand := hip_position()+Vector2(lean*0.55-facing*6+sway,7)
		if item.kind==item.Kind.KETTLEBELL:
			return item.bell_grip(hand).rotated(tumble)
		hand.y = minf(hand.y,-14)
		return hand.rotated(tumble)
	var side := facing
	if item and absf(item.aim.x)>0.1:
		side = signf(item.aim.x)
	var offset := Vector2(side*14,17)
	if item and item.phase==item.Phase.CONSUME:
		offset = Vector2(side*11,-5)
	return (neck_position()+offset).rotated(tumble)

func _draw():
	if is_on_floor():
		draw_set_transform(Vector2.ZERO,0,Vector2(1,0.18))
		draw_circle(Vector2.ZERO,23,Color(0,0,0,0.32))
		draw_set_transform(Vector2.ZERO)
	# Keep antialiasing at display resolution on enlarged menu fighters.
	draw_set_transform(visual_offset,tumble,Vector2.ONE/scale.x)
	var hip := hip_position()
	var neck := neck_position()
	var dancing: bool = emote.action == emote.DANCE and is_on_floor() and absf(velocity.x)<15 and stun<=0 and anim==Strike.NONE and not low
	if dancing:
		var beat := emote.remaining*TAU*3
		hip += Vector2(-facing*(8+4*cos(beat)),7+5*sin(beat))
		neck += Vector2(facing*10,8+sin(beat))
	var reach := extension()
	var ground := (1-air)*(1-squat/21.0)*(1-reach)
	if stun>0:
		ground = 0.0
	var idle := ground*(1-stride)
	var run := ground*stride
	# Keep the visual weight shift independent of grip and collision positions.
	var breath := sin(age*2.15)
	var shift := sin(age*1.35)
	var settle := idle*Vector2(shift*1.6,0.6+breath*0.55-sin(age*3)*1.3)
	var compression := cos(phase)*cos(phase)
	settle.y += run*(3.2*compression-absf(cos(phase))*3-sin(age*3)*1.3-0.8)
	hip += settle
	neck += settle + idle*Vector2(-shift*0.6,breath*0.65)
	var head := neck + Vector2(lean*0.3,-7)
	var body := ink.lerp(Color("ff213c"),0.84) if rage>0 else ink
	if boost>0:
		for i in [3,2,1]:
			var ghost := Vector2(-velocity.x*0.024*i,0)
			var tint := Color(Color.from_hsv(i*0.27,0.8,1),0.38/i)
			draw_line(hip+ghost,neck+ghost,tint,10,true)
			draw_circle(head+ghost,11,tint)
	var carrying := near_hand_carry()
	var pressing: bool = item and item.kind==item.Kind.BARBELL
	var yaw: float = item.turn() if pressing else 0.0
	var spinning: bool = pressing and item.spinning()
	if spinning:
		hip.x += 3*sin(yaw)
		neck.x -= 4*sin(yaw)
		head.x -= 5*sin(yaw)
	if pressing and cos(yaw)<0:
		item.paint_bar(self,neck,body)
	var rise := clampf(-velocity.y/650,-1,1)
	for side in [-1,1]:
		var color := body.darkened(0.28) if side < 0 else body
		var swing: float = sin(phase)*side*stride
		var foot := Vector2(side*10*(1-stride)+swing*19,-4-maxf(0,side*cos(phase))*15*stride)
		# Lift the heel first, then drive the knee through before touchdown.
		var lift := maxf(0,side*cos(phase))
		var forward: float = facing*side*sin(phase)
		foot.x -= facing*run*lift*lift*5
		foot.y -= run*lift*(2-6*forward)
		foot = foot.lerp(Vector2(side*13-lean,-11-side*rise*7),air)
		var kick := reach if side == 1 and anim == Strike.KICK else 0.0
		foot = foot.lerp(hip+Vector2(facing*45,-6).rotated(overswing),kick)
		var knee := Vector2(facing*(6*lift*run-1.6*idle),-run*lift*(3+4*forward))
		if spinning:
			foot = Vector2(side*13*cos(yaw),-4-9*maxf(0,side*sin(yaw))-air*6)
			knee = Vector2(-sin(yaw)*10,-3)
		var bend := facing*(4+squat*0.46+air*5)*(1-kick)
		if side==1 and item and item.kind==item.Kind.RAGE:
			var lift_leg: float = item.syringe_pose()
			var joint := (hip+foot)/2+Vector2(bend,-absf(bend)*0.32)+knee
			foot = foot.lerp(hip+Vector2(facing*12,18-squat*0.4),lift_leg)
			stroke(hip,joint.lerp(hip+raised_knee(),lift_leg),foot,7,color,4.6)
		else:
			limb(hip,foot,bend,color,knee)
		if pressing:
			continue
		var relaxed := Vector2(side*10.5+sin(age*1.35-0.6)*1.2,21-breath*0.6)
		var pump: float = -side*sin(phase-0.18*facing)*facing
		var running := Vector2(facing*(21*pump),17-11*pump*pump-4*pump)
		var hand := Vector2(side*14*(1-stride)-swing*21+facing*8*stride,17-absf(swing)*9)
		hand = neck+hand.lerp(relaxed.lerp(running,stride),ground)+Vector2.DOWN*air*(rise*12-8)
		hand = hand.lerp(neck+Vector2(-slide*13,side*10),absf(slide))
		var punch := reach if side == (-1 if carrying else 1) and anim == Strike.PUNCH else 0.0
		if carrying:
			hand.x = neck.x+facing*(-11 if item.kind==item.Kind.RAGE else 12)+sin(phase)*stride*16
		if dancing:
			hand = hip+Vector2(facing*12+side*7,4)
		hand = hand.lerp(neck+Vector2(facing*32,3).rotated(overswing),punch)
		if side == -1 and item and not carrying:
			hand = grip_position().rotated(-tumble)
		if flex>0:
			hand = neck+Vector2(side*23,-17)
		var elbow := idle*Vector2(facing*4,2)+run*Vector2(-facing*(3-4*pump),5+5*pump)
		if side == -1 and item:
			elbow = Vector2.ZERO
		if rage>0:
			var muscle := (neck+hand)*0.5+Vector2(side*6,0)
			draw_circle(muscle,11,color)
			draw_line(muscle-Vector2(4,4),muscle+Vector2(0,3),Color("a51043"),2)
			draw_circle(head+Vector2(side*14,-8-fmod(age*28,15)),4,Color("ffffff66"))
		if not carrying or side==-1:
			limb(neck,hand,-facing*6*(1-punch),color,elbow)
	stroke(hip,(hip+neck)/2-Vector2(2*facing,0),neck,18 if rage>0 else 9,body,4.5)
	if carrying and item.kind==item.Kind.RAGE:
		var grip := grip_position().rotated(-tumble)
		var relaxed := (neck+grip)*0.5+Vector2(-facing*3,1)
		var elbow := relaxed.lerp(neck+Vector2(facing*8,4+8*item.syringe_jab()),item.syringe_pose())
		stroke(neck,elbow,grip,7,body.lightened(0.13),4.6)
	elif carrying:
		limb(neck,grip_position().rotated(-tumble),-facing*4,body.lightened(0.13))
	if pressing and cos(yaw)>=0:
		item.paint_bar(self,neck,body)
	draw_circle(head*scale.x,11*scale.x,body,true,-1,true)
	for x in [2,7]:
		var eye_x: float = x*facing
		if spinning:
			var eye_angle := yaw+(-0.33 if x==2 else 0.33)
			if cos(eye_angle)<0:
				continue
			eye_x = -9*sin(eye_angle)
		draw_circle((head+Vector2(eye_x,-1))*scale.x,(3 if boost>0 else 1.85)*scale.x,Color.GREEN_YELLOW if boost>0 else Color.WHITE,true,-1,true)
	draw_set_transform(visual_offset,tumble)
	if scream>0 or crash>0:
		draw_circle(head+Vector2(4*facing,5),6 if scream>0 else 3,Color("291430"))
	if foam>0:
		for i in 12:
			draw_circle(head+Vector2(sin(i*7)*9,i*2.1),3,Color("995333") if i%3 else Color("edc292"))
	if look:
		draw_set_transform(visual_offset+head.rotated(tumble),tumble,Vector2((-1 if sin(yaw)>0 else 1) if spinning else facing,1))
		preload("res://accessory.gd").paint(self,look)
		draw_set_transform(visual_offset,tumble)
	if flash > 0 and get_node("/root/Settings").flashes>0:
		var center := neck-Vector2(signf(velocity.x)*12,-6)
		for i in 9:
			var ray := Vector2.RIGHT.rotated(i*TAU/9)
			var edge := center+ray*(34-140*flash)
			draw_line(edge,edge+ray*flash*(120 if i%2 else 75),Color(Color("fff3a2"),get_node("/root/Settings").flashes),3,true)
	draw_set_transform(Vector2.ZERO)
	if flex>0:
		for i in 6:
			var shard := Vector2.from_angle(i*TAU/6.0)
			var start := Vector2(-12,-79)+shard*35*(0.45-flex)
			draw_line(start,start+shard*7,Color(Color.CYAN,flex*2),3,true)
	if rage>0:
		meter(Vector2(-12,-79),rage/12,Color("ff425b"),"◆" if shield else "R")
	if boost>0 or crash>0:
		meter(Vector2(12,-79),boost/8 if boost>0 else crash/2,Color.GREEN_YELLOW if boost>0 else Color.ORANGE,"+" if boost>0 else "Z")

func meter(at: Vector2, fraction: float, color: Color, label: String):
	draw_circle(at,10,Color("19142c"))
	draw_arc(at,9,-PI/2,-PI/2+fraction*TAU,32,color,2.5,true)
	if label=="◆":
		draw_colored_polygon(PackedVector2Array([at+Vector2(-5,-4),at+Vector2(5,-4),at+Vector2(4,2),at+Vector2(0,6),at+Vector2(-4,2)]),Color.CYAN)
	else:
		draw_string(ThemeDB.fallback_font,at+Vector2(-7,4),label,HORIZONTAL_ALIGNMENT_CENTER,14,12,color)
