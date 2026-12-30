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
const Gear = preload("res://accessory.gd")
var chain_motion := Vector2.ZERO
var chain_speed := Vector2.ZERO
var last_anchor := Vector2.INF
var anchor_speed := Vector2.ZERO
var heat := 0
var victory := 0.0
var goblin_time := 0.0
const SarmArt = preload("res://sarm.gd")
var music_time := 0.0
var bud_launch := false
var belt_record := false
var bud_rng := RandomNumberGenerator.new()
var bud_time := 0.0
var hit_latched := false
var hair_sway := 0.0

# Position deltas also follow interpolated LAN fighters.
var idle_seconds := 0.0
var jitters := 0.0
var sneeze := 0.0
var dust := 0.0
var takeoff := Vector2.ZERO
var rising := false

var old_item_id := 0
var disapproval := 0.0
var jaw_relax := 0.0

# Remote fighters interpolate snapshots without running move_and_slide.
var remote_grounded = null

func visual_grounded() -> bool:
	return is_on_floor() if remote_grounded==null else remote_grounded

func can_idle_pose() -> bool:
	return visual_grounded() and absf(velocity.x)<1 and not item and not low and stun<=0 and recovery<=0 and flex<=0 and emote.action==0 and victory<=0 and not dead

const ClassicPose = preload("res://classic_pose.gd")
const BroPose = preload("res://bro_pose.gd")

func signature_time() -> float:
	var duration := Gear.GoblinArt.IDLE_DURATION if look==Gear.GOBLIN else 3.0
	if look==Gear.SARM:
		duration = SarmArt.DURATION
	elif look==Gear.EGO:
		duration = Gear.Ego.DURATION
	if idle_seconds>=3 and idle_seconds<3+duration and can_check_muscles():
		return idle_seconds-3
	return -1.0

func belt_spectator():
	if can_check_muscles() and "players" in get_parent():
		for other in get_parent().players:
			if other.look==Gear.EGO and position.distance_squared_to(other.position)<180*180:
				var t: float = other.signature_time()
				if t>=0 and t<2.6:
					return other
	return null

func nearby_beat() -> float:
	if not can_check_muscles() or not ("players" in get_parent()):
		return -1
	for other in get_parent().players:
		if other.look==Gear.SARM and position.distance_squared_to(other.position)<180*180:
			var t: float = other.signature_time()
			if t>=SarmArt.DROP and t<SarmArt.DROP+SarmArt.BEATS:
				return t-SarmArt.DROP
	return -1

func can_check_muscles() -> bool:
	return can_idle_pose() and (anim==Strike.NONE or wind>=0.24) and attack==Strike.NONE and boost<=0 and rage<=0

var bulk := Gear.Bulk.new()
var cut := Gear.Cut.new()
var skipper := Gear.Skip.new()
var king := Gear.King.new()
signal burped
signal stomach_growled
var rat := Gear.Rat.new()
var breeze := 0.0
var double_take := 0.0
var beard_sway := 0.0
var belly := 0.0
var belly_speed := 0.0
var belly_lag := 0.0
var wrap_lag := Vector2.ZERO
var dumbbell_glance := 0.0
var strain := 0.0
var chair_time := 0.0
var chair_at := Vector2.ZERO
var landing_time := 0.0
var landing_at := Vector2.ZERO

# Muscle Beach flushes the latest pose once after all 120 Hz simulation steps.
var batch_pose_draw := false
var pose_pending := false

func request_pose_draw():
	if batch_pose_draw and Engine.is_in_physics_frame():
		pose_pending = true
	else:
		queue_redraw()

func _physics_process(dt):
	if look in [Gear.GOBLIN,Gear.SARM,Gear.EGO]:
		var before := idle_seconds
		idle_seconds = fmod(idle_seconds+dt,11.0) if can_check_muscles() else 0.0
		if look==Gear.SARM and before<3 and idle_seconds>=3:
			bud_launch = bud_rng.randi_range(1,5)==1
		if look==Gear.EGO and before<3 and idle_seconds>=3:
			belt_record = bud_rng.randi_range(1,100)<=15
	if look==Gear.KING and not dead:
		victory = maxf(0,victory-dt)
		king.tick(self,dt)
		idle_seconds = fmod(idle_seconds+dt,15.0) if can_check_muscles() and king.remaining<=0 and king.stare<=0 else 0.0
		request_pose_draw()
	if look==Gear.SKIP and not dead:
		victory = maxf(0,victory-dt)
		skipper.tick(self,dt)
		idle_seconds = fmod(idle_seconds+dt,14.0) if can_check_muscles() and skipper.compare<=0 else 0.0
		request_pose_draw()
	if look==Gear.CUT and not dead:
		if victory>0.62 and victory-dt<=0.62:
			stomach_growled.emit()
		victory = maxf(0,victory-dt)
		cut.tick(self,dt)
		idle_seconds = fmod(idle_seconds+dt,14.0) if can_check_muscles() else 0.0
		request_pose_draw()
	if look==Gear.BULK and not dead:
		victory = maxf(0,victory-dt)
		bulk.tick(self,dt)
		var before := idle_seconds
		idle_seconds = fmod(idle_seconds+dt,12.0) if can_check_muscles() and bulk.hungry<=0 else 0.0
		var spectator = belt_spectator()
		if spectator:
			idle_seconds = spectator.idle_seconds
		if before<Gear.Bulk.BURP+3 and idle_seconds>=Gear.Bulk.BURP+3:
			burped.emit()
		request_pose_draw()
	if look==Gear.RAT and not dead:
		victory = maxf(0,victory-dt)
		rat.tick(self,dt)
		idle_seconds = fmod(idle_seconds+dt,10.0) if can_check_muscles() and rat.sniff<=0 else 0.0
		request_pose_draw()
	if look==Gear.NATURAL and not dead:
		victory = maxf(0,victory-dt)
		idle_seconds = fmod(idle_seconds+dt,9.0) if can_check_muscles() else 0.0
		breeze = lerpf(breeze,stride*3+air*2+sin(age*4)*0.45,1-exp(-9*dt))
		if item and item.kind==item.Kind.RAGE and old_item_id!=item.get_instance_id():
			double_take = 1.18
		double_take = maxf(0,double_take-dt)
		old_item_id = item.get_instance_id() if item else 0
		request_pose_draw()
	if look in [0,Gear.BRO] and not dead:
		victory = maxf(0,victory-dt)
		idle_seconds = fmod(idle_seconds+dt,11.0) if can_check_muscles() else 0.0
		request_pose_draw()
	if look==Gear.POWER and not dead:
		victory = maxf(0,victory-dt)
		chair_time = maxf(0,chair_time-dt)
		landing_time = maxf(0,landing_time-dt)
		if can_idle_pose():
			idle_seconds += dt
			var spectator = belt_spectator()
			if spectator:
				idle_seconds = spectator.idle_seconds
		else:
			if idle_seconds>3.1 and victory<=0:
				chair_at = position
				chair_time = 0.38
			idle_seconds = 0
		var picked := item!=null and item.get_instance_id()!=old_item_id
		strain = 0.48 if picked else maxf(0,strain-dt)
		dumbbell_glance = 1.18 if picked and item.kind==item.Kind.DUMBBELL else maxf(0,dumbbell_glance-dt)
		old_item_id = item.get_instance_id() if item else 0
		beard_sway = lerpf(beard_sway,clampf(-velocity.x/90,-5,5),minf(1,dt*9))
		var target_belly := clampf(velocity.y/160,-3,3)+sin(phase*2)*stride*2+absf(velocity.x)*0.004
		belly_speed += (target_belly-belly)*240*dt
		belly_speed *= exp(-9*dt)
		belly = clampf(belly+belly_speed*dt,-3,3)
		belly_lag = lerpf(belly_lag,beard_sway*0.42,1-exp(-11*dt))
		wrap_lag = wrap_lag.lerp((-velocity/68).limit_length(7),1-exp(-14*dt))
		request_pose_draw()
	if look==Gear.OLD_SCHOOL and not dead:
		victory = maxf(0,victory-dt)
		idle_seconds = fmod(idle_seconds+dt,11.0) if can_idle_pose() else 0.0
		disapproval = maxf(0,disapproval-dt)
		if item and old_item_id!=item.get_instance_id() and item.kind in [item.Kind.SHAKER,item.Kind.PRE,item.Kind.SALTS,item.Kind.RAGE]:
			disapproval = 0.85
		old_item_id = item.get_instance_id() if item else 0
		request_pose_draw()
	if look==Gear.INFLUENCER and not dead:
		victory = maxf(0,victory-dt)
		idle_seconds = fmod(idle_seconds+dt,10.0) if can_idle_pose() else 0.0
		jaw_relax = 0.62 if flash>0 else maxf(0,jaw_relax-dt)
		request_pose_draw()
	if look==Gear.ADDICT and not dead:
		victory = maxf(0,victory-dt)
		idle_seconds = fmod(idle_seconds+dt,12.0) if can_idle_pose() and boost<=0 else 0.0
		jitters += dt
		dust = maxf(0,dust-dt)
		if velocity.y < -400 and not rising:
			dust = 0.32
			takeoff = position
		rising = velocity.y < -400
		sneeze = 0.36 if flash>0.1 else maxf(0,sneeze-dt)
		request_pose_draw()
	if look==Gear.EGO and not dead:
		victory = maxf(0,victory-dt)
		request_pose_draw()
	if look == Gear.SARM and not dead:
		music_time += dt
		if flash>0 and not hit_latched:
			bud_time = 0.38
		hit_latched = flash>0
		bud_time = maxf(0,bud_time-dt)
		hair_sway = lerpf(hair_sway,-lean*0.34,1-exp(-10*dt))
		victory = maxf(0,victory-dt)
		request_pose_draw()
	if look == Gear.GOBLIN and not dead:
		goblin_time += dt
		victory = maxf(0,victory-dt)
		request_pose_draw()
	if look != Gear.BRO or dead:
		last_anchor = Vector2.INF
		return
	var anchor := position+neck_position().rotated(tumble)
	if not last_anchor.is_finite() or anchor.distance_to(last_anchor)>40:
		chain_motion = Vector2.ZERO
		chain_speed = Vector2.ZERO
		anchor_speed = Vector2.ZERO
	else:
		var speed: Vector2 = (anchor-last_anchor)/dt
		chain_speed -= (speed-anchor_speed).limit_length(700)*Vector2(0.33,0.12)
		anchor_speed = speed
		var target := Vector2(-speed.x*0.009+stride*sin(phase)*2.5,-air*2.0)
		chain_speed += (target-chain_motion)*Vector2(185,330)*dt
		chain_speed *= exp(-8*dt)
		chain_motion = (chain_motion+chain_speed*dt).clamp(Vector2(-9,-5),Vector2(9,2))
	last_anchor = anchor
	request_pose_draw()

var classic_shape: bool:
	get: return look>=0 and look<=Gear.KING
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
	var heavy := look==Gear.POWER and velocity.y>410
	move_and_slide()
	if is_on_wall():
		recoil_x = 0
	else:
		velocity.x = steering
		recoil_x = move_toward(recoil_x,0,dt*3200)
	wall = get_wall_normal().x if is_on_wall() else 0.0
	if not ground and is_on_floor():
		squat = 12
		if heavy:
			landing_time = 0.37
			landing_at = position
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
	request_pose_draw()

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
	stroke(a,joint,b,6.6 if classic_shape else 7.0,c,4.6)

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

func carry_art_offset() -> Vector2:
	if not item:
		return Vector2.ZERO
	if look==Gear.SKIP:
		return Gear.Skip.offset(self)
	# Only move the illustration. Keep the projectile origin and melee reach unchanged.
	var wide := look in [Gear.GOBLIN,Gear.POWER,Gear.RAT,Gear.BULK]
	if item.kind==item.Kind.PRE and item.phase==item.Phase.CONSUME:
		return Vector2(facing*(14 if wide else 10),3)
	if item.kind==item.Kind.SHAKER and item.phase!=item.Phase.POUR:
		var reach := absf(item.shaker_grip().rotated(-tumble).x-neck_position().x)
		return Vector2(facing*maxf(0,(33 if wide else 27)-reach),4 if item.phase==item.Phase.IDLE else 0)
	if item.phase!=item.Phase.IDLE:
		return Vector2.ZERO
	match item.kind:
		item.Kind.PLATE: return Vector2(facing*(16 if wide else 10),2)
		item.Kind.NUGGET: return Vector2(facing*(17 if wide else 15),6)
		item.Kind.SALTS: return Vector2(facing*(16 if wide else 10),5)
		item.Kind.PRE:
			if wide: return Vector2(facing*16,6)
	return Vector2.ZERO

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
	if look==Gear.KING:
		if victory>0:
			Gear.King.routine(self,visual_offset,scale.x,ink,1.8-victory,facing,Gear.King.Act.KNIGHT)
			return
		if can_check_muscles():
			if king.reaction in [Gear.King.Act.GUARD,Gear.King.Act.OFFER]:
				Gear.King.routine(self,visual_offset,scale.x,ink,1.65-king.remaining,king.side,king.reaction)
				return
			if idle_seconds>=3 and idle_seconds<7.36:
				Gear.King.routine(self,visual_offset,scale.x,ink,idle_seconds-3,facing,Gear.King.Act.DIG)
				return
			if idle_seconds>=10 and idle_seconds<12.88:
				Gear.King.routine(self,visual_offset,scale.x,ink,idle_seconds-10,facing,Gear.King.Act.COUNT)
				return
		if king.dust>0:
			Gear.Power.powder(self,king.landing-position,1-king.dust/0.42,16)
	if look==Gear.SKIP:
		if victory>0:
			Gear.Skip.routine(self,visual_offset,scale.x,ink,1.8-victory,facing,Gear.Skip.Pose.WIN)
			return
		if can_check_muscles():
			if skipper.compare>0:
				Gear.Skip.routine(self,visual_offset,scale.x,ink,1.65-skipper.compare,skipper.rival,Gear.Skip.Pose.COMPARE)
				return
			if idle_seconds>=3 and idle_seconds<6.12:
				Gear.Skip.routine(self,visual_offset,scale.x,ink,idle_seconds-3,facing,Gear.Skip.Pose.CALVES)
				return
			if idle_seconds>=8 and idle_seconds<10.9:
				Gear.Skip.routine(self,visual_offset,scale.x,ink,idle_seconds-8,facing,Gear.Skip.Pose.CURLS)
				return
	if look==Gear.CUT:
		if victory>0:
			Gear.Cut.routine(self,visual_offset,scale.x,ink,1.8-victory,facing,true)
			return
		if can_check_muscles() and cut.attention<=0:
			var dream := idle_seconds>=8
			var elapsed := idle_seconds-(8 if dream else 3)
			if elapsed>=0 and elapsed<(3.4 if dream else 3.02):
				Gear.Cut.routine(self,visual_offset,scale.x,ink,elapsed,facing,false,dream)
				return
	if look==Gear.BULK:
		var spectator = belt_spectator()
		if spectator:
			Gear.Bulk.routine(self,visual_offset,scale.x,ink,spectator.signature_time(),1 if spectator.position.x>position.x else -1,false,true)
			return
		if victory>0 or (can_check_muscles() and idle_seconds>=3 and idle_seconds<8.4):
			Gear.Bulk.routine(self,visual_offset,scale.x,ink,1.8-victory if victory>0 else idle_seconds-3,facing,victory>0)
			return
		if bulk.fry>0:
			var u := 0.48-bulk.fry
			var at := bulk.fry_at-position+Vector2(-30*facing*u,260*u*u)
			draw_line(at,at+Vector2.UP.rotated(u*12)*10,Gear.Bulk.GOLD,3,true)
	var snack := look==Gear.RAT and can_check_muscles() and idle_seconds>=7.4 and idle_seconds<9.4
	if look==Gear.RAT:
		if victory>0 or (can_check_muscles() and idle_seconds>=3 and idle_seconds<5.85):
			Gear.Rat.routine(self,visual_offset,scale.x,ink,1.8-victory if victory>0 else idle_seconds-3,facing,victory>0)
			return
		if not snack:
			rat.trail(self)
	if look==Gear.NATURAL:
		if victory>0:
			Gear.Natural.win(self,visual_offset,scale.x,ink,1.8-victory,facing)
			return
		if can_check_muscles() and idle_seconds>=3 and idle_seconds<5.64:
			Gear.Natural.frog(self,ink,idle_seconds-3,facing)
			return
	if look==Gear.BRO:
		var beat_time := nearby_beat()
		if beat_time>=0:
			BroPose.routine(self,visual_offset,scale.x,ink,beat_time,facing,false,true)
			return
	if look in [0,Gear.BRO] and (victory>0 or (can_check_muscles() and idle_seconds>=3 and idle_seconds<5.4)):
		var pose_art = ClassicPose if look==0 else BroPose
		pose_art.routine(self,visual_offset,scale.x,ink,1.8-victory if victory>0 else idle_seconds-3,facing,victory>0)
		return
	if look==Gear.POWER:
		var spectator = belt_spectator()
		if spectator:
			Gear.Power.rest(self,spectator.signature_time(),1 if spectator.position.x>position.x else -1,ink,true)
			return
		if victory>0:
			Gear.Power.win(self,visual_offset,scale.x,ink,1.8-victory,facing)
			return
		if can_idle_pose() and idle_seconds>=3:
			Gear.Power.rest(self,idle_seconds-3,facing,ink)
			return
		if chair_time>0:
			var at := (chair_at-position)/scale.x
			if chair_time>0.17:
				Gear.Power.chair(self,at,smoothstep(0.17,0.38,chair_time))
			Gear.Power.powder(self,at,1-chair_time/0.38,21)
		if landing_time>0:
			Gear.Power.powder(self,(landing_at-position)/scale.x,1-landing_time/0.37,19)
	if look==Gear.OLD_SCHOOL and (victory>0 or (can_idle_pose() and idle_seconds>=3 and idle_seconds<5.68)):
		Gear.Old.routine(self,visual_offset,scale.x,ink,1.8-victory if victory>0 else idle_seconds-3,facing,victory>0)
		return
	if look==Gear.INFLUENCER and can_idle_pose() and idle_seconds>=7.5 and idle_seconds<8.4:
		Gear.Creator.routine(self,visual_offset,scale.x,ink,idle_seconds-7.5,facing,false,true)
		return
	if look==Gear.INFLUENCER and (victory>0 or (can_idle_pose() and idle_seconds>=3 and idle_seconds<5.32)):
		Gear.Creator.routine(self,visual_offset,scale.x,ink,1.8-victory if victory>0 else idle_seconds-3,facing,victory>0)
		return
	var addict := look==Gear.ADDICT
	var strength: float = get_node("/root/Settings").shake if addict else 0.0
	if addict and dust>0:
		Gear.Addict.cloud(self,takeoff-position,1.0,1-dust/0.32)
	if addict and (victory>0 or (can_idle_pose() and idle_seconds>=3 and idle_seconds<4.6)):
		Gear.Addict.routine(self,visual_offset,scale.x,ink,1.8-victory if victory>0 else idle_seconds-3,facing,victory>0,strength)
		return
	if look==Gear.EGO and signature_time()>=0:
		Gear.Ego.one_more(self,visual_offset,ink,signature_time(),facing,belt_record)
		return
	if look==Gear.EGO and victory>0:
		Gear.Ego.pose(self,visual_offset,scale.x,ink,1.8-victory,facing)
		return
	if look==Gear.SARM and victory>0:
		SarmArt.mirror(self,visual_offset,scale.x,ink,1.8-victory,facing)
		return
	if look==Gear.SARM and signature_time()>=0:
		SarmArt.repair(self,visual_offset,ink,signature_time(),facing,bud_launch)
		return
	if visual_grounded():
		draw_set_transform(visual_offset,0,Vector2(1,0.18))
		draw_circle(Vector2.ZERO,23,Color(0,0,0,0.32))
		draw_set_transform(visual_offset)
	# Keep antialiasing at display resolution on enlarged menu fighters.
	draw_set_transform(visual_offset,tumble,Vector2.ONE/scale.x)
	var hip := hip_position()
	var neck := neck_position()
	var dancing: bool = emote.action == emote.DANCE and visual_grounded() and absf(velocity.x)<15 and stun<=0 and anim==Strike.NONE and not low
	if dancing:
		var beat := emote.remaining*TAU*3
		hip += Vector2(-facing*(8+4*cos(beat)),7+5*sin(beat))
		neck += Vector2(facing*10,8+sin(beat))
	var reach := extension()
	var ground := (1-air)*(1-squat/21.0)*(1-reach)
	if stun>0:
		ground = 0.0
	var idle := ground*(1-stride)
	var story := signature_time() if look==Gear.GOBLIN else -1.0
	var show_arm := smoothstep(0,0.52,story)*(1-smoothstep(4.68,5.18,story))
	var sag := Gear.GoblinArt.sag(story)
	var wobble := Gear.GoblinArt.wobble(story)
	var bicep := Vector2(32+wobble*3-5*sag,1+13*sag+wobble*2)
	var poke_elbow := Vector2.ZERO
	var poke_rest := Vector2.ZERO
	var ego_idle := look==Gear.EGO and not item and not dancing and idle>0.85 and recovery<=0
	var cinch := 0.0
	if ego_idle:
		var beat := fmod(age,4.2)
		cinch = smoothstep(0.42,0.68,beat)*(1-smoothstep(0.83,1.05,beat))
	var run := ground*stride
	# Keep the visual weight shift independent of grip and collision positions.
	var breath := sin(age*2.15)
	var shift := sin(age*1.35)
	var settle := idle*Vector2(shift*1.6,0.6+breath*0.55-sin(age*3)*1.3)
	var compression := cos(phase)*cos(phase)
	settle.y += run*(3.2*compression-absf(cos(phase))*3-sin(age*3)*1.3-0.8)
	hip += settle
	neck += settle + idle*Vector2(-shift*0.6,breath*0.65)
	var goblin := look == Gear.GOBLIN
	var skip := look==Gear.SKIP
	var pulse := smoothstep(0.82,1.0,sin(skipper.clock*3))*idle if skip else 0.0
	if skip:
		neck.x += skipper.sway+2*stride*sin(phase)
	var power := minf(1,heat/3.0+float(rage>0))
	var inhale := sin(goblin_time*(5.6+power*2))
	var swell := smoothstep(0,0.42,1.8-victory)*smoothstep(0.8,1.32,victory)
	if goblin and not dancing:
		neck += Vector2(facing*(2.5+stride*3),2+inhale*1.65)*(1-air)
		var roll := clampf((fmod(goblin_time,4.6)-0.85)/0.55,0,1)*TAU
		neck += Vector2(facing*sin(roll),cos(roll)-1)*idle*1.8
		neck += Vector2(facing*2,2+1.6*cos(phase*2))*run
		if heat or rage>0:
			for i in 3:
				draw_circle(neck*scale.x,(18+i*5+power*6)*scale.x,Color(1,0.04,0.12,0.045+power*0.08),true,-1,true)
	if look==Gear.EGO:
		neck += Vector2(facing*(2+stride),-2+cinch*3)*ground
	if addict:
		neck += Vector2(sin(jitters*81),cos(jitters*64))*strength*(1.7 if boost>0 else 0.85)
		neck.x += facing*2
	var head := neck + Vector2(lean*0.3,-7)
	if look==Gear.KING:
		neck.x += facing*2*ground
		head.y -= 2*ground
	if look==Gear.CUT:
		neck += Vector2(3*facing,2)*ground
		head += Vector2(5*facing,3+stride*1.8*sin(phase*2))*ground
	var listening := look==Gear.SARM and not item and not dancing and stun<=0 and recovery<=0 and flex<=0 and idle>0.85
	var tap := 0.0
	if listening:
		var beat := fmod(music_time,4.8)
		tap = smoothstep(0.52,0.73,beat)*(1-smoothstep(0.99,1.22,beat))
		head += Vector2(sin(music_time*6),1.25*sin(music_time*12))
	if goblin:
		head += Vector2(facing*6,5.5)
		head += Vector2(facing*(sag*3-show_arm*2),sag*4-show_arm*3)
	var body := ink.lerp(Color("ff213c"),0.84) if rage>0 else ink
	if addict and run>0.5:
		var trail := Vector2(-facing*9,0)*scale.x
		draw_circle(head*scale.x+trail,11*scale.x,Color(ink,0.16),true,-1,true)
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
	if goblin:
		draw_set_transform(visual_offset+neck.rotated(tumble),tumble,Vector2(facing,1)/scale.x)
		Gear.GoblinArt.back(self,scale.x,body,goblin_time,stride,phase,(neck+Vector2(-14*facing,-8)).rotated(tumble),swell)
		draw_set_transform(visual_offset,tumble,Vector2.ONE/scale.x)
	var rise := clampf(-velocity.y/650,-1,1)
	for side in [-1,1]:
		var color := body.darkened(0.28) if side < 0 else body
		var leg_phase := phase*(1.75 if skip else 1.0)
		var swing: float = sin(leg_phase*(1.55 if addict else 1.0))*side*stride
		var foot := Vector2(side*10*(1-stride)+swing*19,-4-maxf(0,side*cos(phase))*15*stride)
		if classic_shape:
			foot.x += side*2*idle
		if addict:
			foot.y -= 3.5*maxf(0,sin(jitters*26))*idle if side==1 else 0.0
		# Lift the heel first, then drive the knee through before touchdown.
		var lift := maxf(0,side*cos(leg_phase))
		var forward: float = facing*side*sin(leg_phase)
		if skip:
			foot.y = -2-12*lift*stride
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
			stroke(hip,joint.lerp(hip+raised_knee(),lift_leg),foot,3.1 if skip else 7,color,2 if skip else 4.6)
		elif skip:
			stroke(hip,hip.lerp(foot,0.5)+knee+Vector2(bend+side*skipper.bounce*14,0),foot,3.1,color,2)
		else:
			limb(hip,foot,bend,color,knee)
		if pressing or (skip and item):
			continue
		if look==Gear.KING and ((not item and king.steady>0 and side==-facing) or (king.reaction==Gear.King.Act.BOW and side==1)):
			continue
		var relaxed := Vector2(side*10.5+sin(age*1.35-0.6)*1.2,21-breath*0.6)
		if classic_shape:
			relaxed += Vector2(side*3.5+facing*1.5,-2)
		var pump: float = -side*sin(phase-0.18*facing)*facing
		var running := Vector2(facing*(21*pump),17-11*pump*pump-4*pump)
		var hand := Vector2(side*(18 if look==Gear.POWER else 14)*(1-stride)-swing*21+facing*8*stride,17-absf(swing)*9)
		hand = neck+hand.lerp(relaxed.lerp(running,stride),ground)+Vector2.DOWN*air*(rise*12-8)
		if classic_shape:
			hand += Vector2(side*6,-7)*air
		hand = hand.lerp(neck+Vector2(-slide*13,side*10),absf(slide))
		var punch := reach if side == (-1 if carrying else 1) and anim == Strike.PUNCH else 0.0
		if goblin:
			hand += Vector2(side*5+facing*2,8-inhale)*idle
			hand += Vector2(side*4,9+6*side*sin(phase))*run
		if look==Gear.BULK and punch==0 and not dancing and not (item and side==-1):
			hand.x += side*10*idle
		if look==Gear.POWER and punch==0 and not dancing:
			hand += Vector2(side*5,-1)*idle
			if item and side==1:
				hand.x = neck.x-facing*18
		if goblin and item and side==1 and not carry_art_offset().is_zero_approx():
			hand.x = neck.x-facing*17
		if look==Gear.EGO:
			hand += Vector2(side*5,-3)*idle
			hand = hand.lerp(hip+Vector2(side*8,-3),cinch)
		if carrying:
			hand.x = neck.x+facing*(-18 if look==Gear.POWER else (-11 if item.kind==item.Kind.RAGE else 12))+sin(phase)*stride*16
		if dancing:
			hand = hip+Vector2(facing*12+side*7,4)
		hand = hand.lerp(neck+Vector2(facing*32,3).rotated(overswing),punch)
		if side == -1 and item and not carrying:
			hand = grip_position().rotated(-tumble)+carry_art_offset()
		if flex>0 or (goblin and victory>0):
			hand = neck+Vector2(side*23,-17)
		if tap>0 and side==-1:
			hand = hand.lerp(head+Vector2(-facing*12,3+sin(music_time*36)),tap)
		var elbow := idle*Vector2(facing*4,2)+run*Vector2(-facing*(3-4*pump),5+5*pump)
		if tap>0 and side==-1:
			elbow = elbow.lerp(Vector2(-facing*7,15),tap)
		if goblin and victory>0:
			hand = neck+Vector2(side*25,-20+inhale*2)
			elbow = Vector2(side*14+facing*6,13)
		if story>=0:
			if goblin and side==facing:
				hand = hand.lerp(neck+Vector2(facing*(37+4*wobble-11*sag),-22+49*sag+4*wobble),show_arm)
		if side == -1 and item:
			elbow = Vector2.ZERO
		if rage>0:
			var muscle := (neck+hand)*0.5+Vector2(side*6,0)
			draw_circle(muscle,11,color)
			draw_line(muscle-Vector2(4,4),muscle+Vector2(0,3),Color("a51043"),2)
			draw_circle(head+Vector2(side*14,-8-fmod(age*28,15)),4,Color("ffffff66"))
		if not carrying or side==-1:
			if skip:
				var shoulder := neck+Vector2(side*11,4)
				var joint := shoulder.lerp(hand,0.5)+Vector2(side*8,2)
				if not item and punch<=0 and not dancing:
					hand.x += side*5*idle
					hand.y -= 9*pulse
				draw_set_transform(visual_offset,tumble)
				Gear.Skip.arm(self,shoulder,joint,hand,color,pulse*0.52,skipper.bounce*6*sin(skipper.clock*32+side))
				draw_set_transform(visual_offset,tumble,Vector2.ONE/scale.x)
			elif not goblin:
				limb(neck,hand,-facing*6*(1-punch),color,elbow)
				if look==Gear.RAT:
					draw_circle(hand*scale.x,4*scale.x,Color.WHITE,true,-1,true)
				if look==Gear.POWER:
					Gear.Power.wrist_wrap(self,hand*scale.x,neck*scale.x,(wrap_lag+Vector2(side*4,7+sin(age*12)*2))*scale.x,scale.x)
				if look==Gear.EGO:
					Gear.Ego.wrist(self,hand*scale.x,((neck+hand)/2+elbow-Vector2(facing*6*(1-punch),2))*scale.x,scale.x,side*3.0-lean+sin(age*6)*2)
			if goblin:
				var muscle_center := neck.lerp(hand,0.42)+Vector2(side*6,-3)
				if victory>0:
					muscle_center = neck+Vector2(side*28,1)
				var radius := 8.5+swell*4.5
				if story>=0 and side==facing:
					muscle_center = muscle_center.lerp(neck+bicep*Vector2(facing,1),show_arm)
					radius += Gear.GoblinArt.pump_size(story)
				var poking: bool = side!=facing and Gear.GoblinArt.poke(story)>0
				if poking:
					poke_elbow = (muscle_center-neck)*Vector2(facing,1)
					poke_rest = (hand-neck)*Vector2(facing,1)
				var limp := sag if side==facing else 0.0
				draw_line(neck*scale.x,muscle_center*scale.x,color,(13-9*limp)*scale.x,true)
				draw_circle(muscle_center*scale.x,radius*scale.x,color,true,-1,true)
				if not poking:
					draw_line(muscle_center*scale.x,hand*scale.x,color,(9-5.8*limp)*scale.x,true)
				draw_arc(muscle_center*scale.x,(radius-1)*scale.x,0.35,2.4,12,color.darkened(0.32),1.2*scale.x,true)
				Gear.GoblinArt.vein(self,muscle_center*scale.x,scale.x*radius/(8.5+swell*4.5),goblin_time)
				if poking:
					continue
				draw_circle(hand*scale.x,(6-1.6*limp)*scale.x,color,true,-1,true)
				for k in [-1,1]:
					draw_line((hand+Vector2(k*1.6,-4))*scale.x,(hand+Vector2(k*1.6,-1))*scale.x,color.darkened(0.38),scale.x,true)
	stroke(hip,(hip+neck)/2-Vector2(2*facing,0),neck,18 if rage>0 else 9,body,4.5)
	if skip:
		draw_set_transform(visual_offset,tumble)
		Gear.Skip.chest(self,hip,neck,body,pulse*0.4)
		if item:
			Gear.Skip.carry(self,neck,body,yaw,reach if anim==Strike.PUNCH else 0.0,overswing)
		draw_set_transform(visual_offset,tumble,Vector2.ONE/scale.x)
	if look==Gear.CUT:
		draw_set_transform(visual_offset+hip.rotated(tumble),tumble+hip.direction_to(neck).angle()+PI/2,Vector2(facing,1))
		Gear.Cut.torso(self,body,hip.distance_to(neck),cut.sway*facing)
		draw_set_transform(visual_offset,tumble,Vector2.ONE/scale.x)
	if look==Gear.BULK:
		var center := hip.lerp(neck,0.28)+Vector2(facing*4,0)+bulk.lag
		draw_set_transform(visual_offset+center.rotated(tumble),tumble,Vector2(facing,1))
		Gear.Bulk.stomach(self,Vector2.ZERO,body,17,bulk.ripple*7*sin(bulk.ripple*27)+bulk.lag.y*0.24)
		draw_set_transform(visual_offset,tumble,Vector2.ONE/scale.x)
	if look==Gear.NATURAL:
		draw_set_transform(visual_offset+neck.rotated(tumble),tumble,Vector2(facing,1))
		Gear.Natural.chest(self,Vector2.ZERO,body)
		draw_set_transform(visual_offset,tumble,Vector2.ONE/scale.x)
	if look==Gear.POWER:
		Gear.Power.Art.line(self,[hip*scale.x,neck*scale.x],body,15*scale.x)
		draw_circle(hip.lerp(neck,0.64)*scale.x,9*scale.x,body,true,-1,true)
		draw_circle((hip.lerp(neck,0.42)+Vector2(3.5*facing+belly_lag,belly))*scale.x,11*scale.x,body,true,-1,true)
	if look==Gear.OLD_SCHOOL:
		draw_set_transform(visual_offset+(neck+Vector2(3*facing,5)).rotated(tumble),tumble,Vector2(facing,1))
		Gear.Old.chest(self,Vector2.ZERO,body)
		draw_set_transform(visual_offset,tumble,Vector2.ONE/scale.x)
	if carrying and not skip and item.kind==item.Kind.RAGE:
		var grip := grip_position().rotated(-tumble)
		var relaxed := (neck+grip)*0.5+Vector2(-facing*3,1)
		var elbow := relaxed.lerp(neck+Vector2(facing*8,4+8*item.syringe_jab()),item.syringe_pose())
		stroke(neck,elbow,grip,7,body.lightened(0.13),4.6)
	elif carrying and not skip:
		limb(neck,grip_position().rotated(-tumble),-facing*4,body.lightened(0.13))
	if carrying and look==Gear.POWER:
		Gear.Power.wrist_wrap(self,grip_position().rotated(-tumble)*scale.x,neck*scale.x,(wrap_lag+Vector2(-4*facing,8))*scale.x,scale.x)
	if pressing and cos(yaw)>=0:
		item.paint_bar(self,neck,body)
	if look == Gear.BRO:
		draw_set_transform(visual_offset+neck.rotated(tumble),tumble,Vector2.ONE/scale.x)
		Gear.draw_chain(self,scale.x,chain_motion.rotated(-tumble))
		draw_set_transform(visual_offset,tumble,Vector2.ONE/scale.x)
	if look==Gear.EGO:
		var spine := hip.lerp(neck,0.5)-Vector2(2*facing,0)
		var tilt := clampf(hip.direction_to(spine).angle()+PI/2,-0.65,0.65)
		draw_set_transform(visual_offset+hip.lerp(spine,0.34).rotated(tumble),tumble+tilt,Vector2(facing,1)/scale.x)
		Gear.Ego.belt(self,Vector2.ZERO,scale.x,cinch,clampf(flash*8,0,1),false,facing)
		draw_set_transform(visual_offset,tumble,Vector2.ONE/scale.x)
	draw_circle(head*scale.x,(11.5 if classic_shape else 11.0)*scale.x,body,true,-1,true)
	for x in [2,7]:
		if goblin or addict or skip or look in [Gear.INFLUENCER,Gear.OLD_SCHOOL,Gear.POWER,Gear.NATURAL,Gear.RAT,Gear.BULK,Gear.CUT,Gear.KING]:
			break
		var eye_x: float = x*facing
		if spinning:
			var eye_angle := yaw+(-0.33 if x==2 else 0.33)
			if cos(eye_angle)<0:
				continue
			eye_x = -9*sin(eye_angle)
		var eye := (head+Vector2(eye_x,-1))*scale.x
		if look==Gear.EGO and boost<=0:
			if ego_idle:
				eye.x -= facing*6*scale.x*smoothstep(0.94,1.11,cinch+0.12)
			draw_ellipse(eye,1.9*scale.x,1.45*scale.x,Color.WHITE,true,-1,true)
			continue
		if classic_shape and boost<=0:
			draw_ellipse(eye,1.75*scale.x,2.7*scale.x,Color.WHITE,true,-1,true)
		else:
			draw_circle(eye,(3 if boost>0 else 1.85)*scale.x,Color.GREEN_YELLOW if boost>0 else Color.WHITE,true,-1,true)
	if look in [Gear.BRO,Gear.SARM,Gear.EGO] and not spinning and boost<=0 and scream<=0 and crash<=0:
		draw_set_transform(visual_offset+head.rotated(tumble),tumble,Vector2(facing,1))
		Gear.expression(self,look,cinch if ego_idle else 0.0)
	draw_set_transform(visual_offset,tumble)
	if scream>0 or crash>0:
		draw_circle(head+Vector2(4*facing,5),6 if scream>0 else 3,Color("291430"))
	if foam>0:
		for i in 12:
			draw_circle(head+Vector2(sin(i*7)*9,i*2.1),3,Color("995333") if i%3 else Color("edc292"))
	if look == Gear.BRO:
		var side := (-1.0 if sin(yaw)>0 else 1.0) if spinning else facing
		draw_set_transform(visual_offset+head.rotated(tumble),tumble,Vector2(side,1)/scale.x)
		for part in [Gear.Piece.CAP,Gear.Piece.PHONES]:
			Gear.draw_piece(self,part,scale.x)
		draw_set_transform(visual_offset,tumble)
	elif look==Gear.KING:
		var bow := sin(PI*king.remaining/1.15) if king.reaction==Gear.King.Act.BOW else 0.0
		var side := king.side if king.stare>0 else facing
		var disapprove := king.stare>0 and king.shake
		var nod := 0.52*bow+(0.22*sin(king.time*19) if disapprove else -0.07)
		var center := head+Vector2(side*bow*3,4*bow)
		draw_set_transform(visual_offset+center.rotated(tumble),tumble+side*nod,Vector2(side,1))
		Gear.King.face(self,body,king.time,bow>0,disapprove)
		var hat := head+Vector2(-side*24*bow,-13-8*bow)
		if (not item and king.steady>0) or bow>0:
			var catch_up := sin(PI*king.steady/0.42) if bow<=0 else smoothstep(0,0.46,bow)
			if bow<=0:
				hat.x -= side*4*catch_up
			draw_set_transform(visual_offset,tumble)
			var grip := (neck+Vector2(-side*14,18)).lerp(hat+Vector2(-side*9,1).rotated(king.tilt-0.3*side*bow),catch_up)
			Gear.Old.line(self,[neck,neck+Vector2(-side*21,5),grip],body,7)
		draw_set_transform(visual_offset+hat.rotated(tumble),tumble+king.tilt-0.3*side*bow,Vector2(side,1))
		Gear.King.crown(self)
		draw_set_transform(visual_offset,tumble)
	elif skip:
		var side := -facing if skipper.check>0.38 and skipper.check<0.82 else facing
		draw_set_transform(visual_offset+head.rotated(tumble),tumble,Vector2(side,1))
		Gear.Skip.face(self,body,skipper.clock,smoothstep(0,0.3,skipper.check),pulse)
		draw_set_transform(visual_offset,tumble)
	elif look==Gear.CUT:
		var side := cut.side if cut.attention>0 else facing
		draw_set_transform(visual_offset+head.rotated(tumble),tumble+side*0.12,Vector2(side,1))
		Gear.Cut.face(self,body,cut.time,smoothstep(0,0.28,cut.attention),0,cut.land*4*sin(cut.land*33))
		if cut.running>0.85:
			var u := fmod(cut.running,0.56)/0.56
			Gear.Cut.drop(self,Vector2(-10-u*9,-4+u*12),1.8*sin(u*PI))
		draw_set_transform(visual_offset,tumble)
	elif look==Gear.BULK:
		var side := bulk.gaze if bulk.hungry>0 else facing
		draw_set_transform(visual_offset+head.rotated(tumble),tumble,Vector2(side,1))
		Gear.Bulk.face(self,body,bulk.cheeks,false,0,bulk.hungry/1.35,0,bulk.hair_lag)
		draw_set_transform(visual_offset,tumble)
	elif look==Gear.RAT:
		var side := rat.scent if rat.sniff>0.15 else facing
		draw_set_transform(visual_offset+head.rotated(tumble),tumble,Vector2(side,1))
		Gear.Rat.face(self,body,rat.time,stride,rat.bounce,0,smoothstep(0,0.25,rat.sniff))
		if snack:
			draw_set_transform(visual_offset,0,Vector2(facing,1))
			Gear.Rat.tail(self,hip*Vector2(facing,1),-1,0,rat.time,0,0,idle_seconds-7.4)
			draw_set_transform(visual_offset,0,Vector2(facing,1))
			Gear.Rat.crumbs(self,Vector2(11,-45),idle_seconds-8.6)
		draw_set_transform(visual_offset,tumble)
	elif look==Gear.NATURAL:
		var nervous := double_take>0.45
		var side := -facing if double_take>0.86 else facing
		draw_set_transform(visual_offset+head.rotated(tumble),tumble,Vector2(side,1))
		var spark := maxf(0,1-absf(fmod(age,3.8)-1.4)*7)
		Gear.Natural.face(self,body,breeze,1 if nervous else 0.5,0 if nervous else 1,spark,age)
		draw_set_transform(visual_offset,tumble)
	elif look==Gear.POWER:
		var glance := smoothstep(0,0.24,dumbbell_glance)*(1-smoothstep(0.68,0.98,dumbbell_glance)) if item and item.kind==item.Kind.DUMBBELL else 0.0
		var gaze := facing
		if glance>0 and (grip_position().rotated(-tumble).x-head.x)*facing<0:
			gaze *= -1 if glance>0.45 else 1
		draw_set_transform(visual_offset+head.rotated(tumble),tumble+glance*gaze*0.32,Vector2(gaze,1))
		Gear.Power.face(self,Vector2.ZERO,body,(beard_sway*0.66+belly_lag)*facing+belly*0.35,smoothstep(0,0.4,strain),false,glance)
		draw_set_transform(visual_offset,tumble)
	elif look==Gear.OLD_SCHOOL:
		var side := (-1.0 if sin(yaw)>0 else 1.0) if spinning else facing
		var glance := smoothstep(0,0.2,disapproval) if item else 0.0
		draw_set_transform(visual_offset+head.rotated(tumble),tumble+side*glance*0.18,Vector2(side,1))
		Gear.Old.face(self,age,stride*(4+sin(phase)),air*3*sin(age*24)+stride*sin(phase),minf(1,squat/10),glance,boost>0)
		draw_set_transform(visual_offset,tumble)
	elif look==Gear.INFLUENCER:
		var side := (-1.0 if sin(yaw)>0 else 1.0) if spinning else facing
		draw_set_transform(visual_offset+head.rotated(tumble),tumble,Vector2(side,1))
		var bounce := stride*sin(2*phase)-air*1.9+minf(1.3,squat*0.12)
		Gear.Creator.face(self,body,1-smoothstep(0,0.42,jaw_relax),bounce,0,false,boost>0)
		draw_set_transform(visual_offset,tumble)
	elif addict:
		draw_set_transform(visual_offset+head.rotated(tumble),tumble,Vector2(facing,1)/scale.x)
		Gear.Addict.face(self,Vector2.ZERO,scale.x,jitters,reach*1.6,fmod(jitters,1.14)<0.075,sneeze>0,boost>0)
		if sneeze>0:
			Gear.Addict.cloud(self,Vector2(8,6)*scale.x,scale.x,1-sneeze/0.36)
		draw_set_transform(visual_offset,tumble)
	elif look==Gear.EGO:
		draw_set_transform(visual_offset+head.rotated(tumble),tumble,Vector2(facing,1)/scale.x)
		Gear.Ego.band(self,scale.x,age)
		draw_set_transform(visual_offset,tumble)
	elif look == Gear.SARM:
		var side := (-1.0 if sin(yaw)>0 else 1.0) if spinning else facing
		draw_set_transform(visual_offset+head.rotated(tumble),tumble,Vector2(side,1)/scale.x)
		var bounce := 1.5*stride*sin(phase*2)-air*1.7+minf(1.5,squat*0.12)
		var sway := side*hair_sway+stride*sin(phase)*0.8
		Gear.draw_sarm(self,scale.x,false,music_time,bounce,sway,bud_time/0.38)
		if listening:
			SarmArt.notes(self,scale.x,music_time)
		if bud_time>0:
			var u := 1-bud_time/0.38
			var loose := Vector2(-10*sin(PI*u),-5*sin(TAU*u))
			draw_set_transform(visual_offset+(head+Vector2(side*loose.x,loose.y)).rotated(tumble),tumble,Vector2(side,1)/scale.x)
		Gear.draw_sarm(self,scale.x,true)
		draw_set_transform(visual_offset,tumble)
	elif goblin:
		var tilt := 0.19*sag-0.09*show_arm+0.12*Gear.GoblinArt.poke(story)
		draw_set_transform(visual_offset+head.rotated(tumble),tumble+facing*tilt,Vector2(facing,1)/scale.x)
		var flare := 1.0-smoothstep(0.04,0.24,wind) if anim!=Strike.NONE or attack!=Strike.NONE else 0.0
		Gear.GoblinArt.face(self,body,scale.x,goblin_time,power,flare,victory,get_node("/root/Settings").flashes,story)
		if story>=0:
			draw_set_transform(visual_offset+neck.rotated(tumble),tumble,Vector2(facing,1))
			Gear.GoblinArt.repair(self,bicep,poke_elbow,poke_rest,body.darkened(0.28) if facing>0 else body,story)
		draw_set_transform(visual_offset,tumble)
	elif look:
		draw_set_transform(visual_offset+head.rotated(tumble),tumble,Vector2((-1 if sin(yaw)>0 else 1) if spinning else facing,1))
		preload("res://accessory.gd").paint(self,look)
		draw_set_transform(visual_offset,tumble)
	if flash > 0 and get_node("/root/Settings").flashes>0:
		var center := neck-Vector2(signf(velocity.x)*12,-6)
		for i in 9:
			var ray := Vector2.RIGHT.rotated(i*TAU/9)
			var edge := center+ray*(34-140*flash)
			draw_line(edge,edge+ray*flash*(120 if i%2 else 75),Color(Color("fff3a2"),get_node("/root/Settings").flashes),3,true)
	draw_set_transform(visual_offset)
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
