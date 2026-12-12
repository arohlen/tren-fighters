extends CharacterBody2D

const SPEED = 360.0
const GRAVITY = 2000.0
const DASH = 0.15
var grace := 0.0
var buffer := 0.0
var cooldown := 0.0
var burst := 0.0
var recoil_x := 0.0

func apply_recoil(push: Vector2):
	burst = 0
	recoil_x = push.x
	velocity.y += push.y
	if is_on_floor():
		velocity.y = minf(velocity.y,-push.length()*0.32)

var facing := 1.0
var wall := 0.0
var used_wall := 0.0
var extra := true
var low := false
var dropped: PhysicsBody2D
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
var trail := PackedVector2Array()
enum Strike { NONE, PUNCH, KICK }
var attack := Strike.NONE
var wind := 0.0
var recovery := 0.0
var stun := 0.0
var protection := 0.0
var dead := false
var item: Node2D
var flash := 0.0
var tumble := 0.0

func strike(kind: Strike):
	if dead or stun > 0 or recovery > 0 or kind == Strike.NONE:
		return
	attack = kind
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
	recoil_x = 0
	flash = 0.14
	var kick := kind == Strike.KICK
	if kick and item:
		item.release(direction)
	stun = 0.25 if kick else 0.15
	protection = stun + 0.09
	velocity = Vector2(direction * (105 if kick else 840),-145)
	burst = 0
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

func step(dt: float, axis: float, down: bool, jump: bool, dash: bool):
	tumble = move_toward(tumble,0,dt*2)
	if dead:
		return
	if attack != Strike.NONE:
		anim = attack
	wind += dt
	flash -= dt
	recovery -= dt
	protection -= dt
	stun -= dt
	if stun > 0:
		cooldown -= dt
		velocity.y += GRAVITY*dt
		move_and_slide()
		pose(dt)
		return
	var ground := is_on_floor()
	var base := support()
	if dropped and position.y > dropped.position.y + 14:
		remove_collision_exception_with(dropped)
		dropped = null
	grace = 0.1 if ground else grace - dt
	buffer = 0.12 if jump else buffer - dt
	cooldown -= dt
	burst -= dt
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
	if axis and burst <= 0 and attack == Strike.NONE:
		facing = signf(axis)
	if dash and cooldown <= 0:
		burst = DASH
		cooldown = 0.6
	if burst > 0.00001:
		velocity = Vector2(facing * 920,0)
	else:
		var target := axis * SPEED * (0.32 if low else 1.0)
		velocity.x = move_toward(clampf(velocity.x,-SPEED,SPEED),target,dt*SPEED/(0.1 if axis else 0.08))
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
			buffer = 0
			grace = 0
	# Keep the short shove independent of steering acceleration.
	var steering := velocity.x
	velocity.x += recoil_x
	move_and_slide()
	if is_on_wall():
		recoil_x = 0
	else:
		velocity.x = steering
		recoil_x = move_toward(recoil_x,0,dt*6000)
	wall = get_wall_normal().x if is_on_wall() else 0.0
	if not ground and is_on_floor():
		squat = 12
	pose(dt)

func pose(dt: float):
	age += dt
	phase += velocity.x * dt / 19
	var blend := 1-exp(-20*dt)
	lean = lerpf(lean,clampf(velocity.x/360,-1,1)*10,blend)
	stride = lerpf(stride,minf(absf(velocity.x)/360,1) if is_on_floor() else 0.0,blend)
	squat = lerpf(squat,21.0 if low else 0.0,blend)
	air = lerpf(air,0.0 if is_on_floor() else 1.0,blend)
	slide = lerpf(slide,wall if velocity.y > 0 else 0.0,blend)
	if burst > 0:
		trail.append(position)
	if trail.size() > 10 or (burst <= 0 and trail.size()):
		trail.remove_at(0)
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
	if stun > 0:
		neck.x = signf(velocity.x)*12
	return neck

func shouldering() -> bool:
	return low and is_on_floor() and item != null and item.kind==item.Kind.ROCKET

func grip_position() -> Vector2:
	var side := facing
	if item and absf(item.aim.x)>0.1:
		side = signf(item.aim.x)
	var offset := Vector2(side*12,2) if shouldering() else Vector2(side*14,17)
	return (neck_position()+offset).rotated(tumble)

func _draw():
	for i in trail.size():
		var p := trail[i]-position
		draw_line(p+Vector2(0,-44),p+Vector2(0,-16),Color(ink,i*0.026),12)
	if is_on_floor():
		draw_set_transform(Vector2.ZERO,0,Vector2(1,0.18))
		draw_circle(Vector2.ZERO,23,Color(0,0,0,0.32))
		draw_set_transform(Vector2.ZERO)
	# Keep antialiasing at display resolution on enlarged menu fighters.
	draw_set_transform(Vector2.ZERO,tumble,Vector2.ONE/scale.x)
	var hip := hip_position()
	var neck := neck_position()
	var dancing: bool = emote.action == emote.DANCE and is_on_floor() and absf(velocity.x)<15 and stun<=0 and anim==Strike.NONE and not low
	if dancing:
		var beat := emote.remaining*TAU*3
		hip += Vector2(-facing*(8+4*cos(beat)),7+5*sin(beat))
		neck += Vector2(facing*10,8+sin(beat))
	var reach := extension()
	var ground := (1-air)*(1-squat/21.0)*(1-reach)
	if burst>0 or stun>0:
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
	if shouldering():
		head += Vector2(-facing*4,-5)
	var rise := clampf(-velocity.y/650,-1,1)
	for side in [-1,1]:
		var color := ink.darkened(0.28) if side < 0 else ink
		var swing: float = sin(phase)*side*stride
		var foot := Vector2(side*10*(1-stride)+swing*19,-4-maxf(0,side*cos(phase))*15*stride)
		# Lift the heel first, then drive the knee through before touchdown.
		var lift := maxf(0,side*cos(phase))
		var forward: float = facing*side*sin(phase)
		foot.x -= facing*run*lift*lift*5
		foot.y -= run*lift*(2-6*forward)
		foot = foot.lerp(Vector2(side*13-lean,-11-side*rise*7),air)
		var kick := reach if side == 1 and anim == Strike.KICK else 0.0
		foot = foot.lerp(hip+Vector2(facing*45,-6),kick)
		var knee := Vector2(facing*(6*lift*run-1.6*idle),-run*lift*(3+4*forward))
		limb(hip,foot,facing*(4+squat*0.46+air*5)*(1-kick),color,knee)
		var relaxed := Vector2(side*10.5+sin(age*1.35-0.6)*1.2,21-breath*0.6)
		var pump: float = -side*sin(phase-0.18*facing)*facing
		var running := Vector2(facing*(21*pump),17-11*pump*pump-4*pump)
		var hand := Vector2(side*14*(1-stride)-swing*21+facing*8*stride,17-absf(swing)*9)
		hand = neck+hand.lerp(relaxed.lerp(running,stride),ground)+Vector2.DOWN*air*(rise*12-8)
		hand = hand.lerp(neck+Vector2(-slide*13,side*10),absf(slide))
		var punch := reach if side == 1 and anim == Strike.PUNCH else 0.0
		if dancing:
			hand = hip+Vector2(facing*12+side*7,4)
		hand = hand.lerp(neck+Vector2(facing*32,3),punch)
		if side == -1 and item:
			hand = grip_position().rotated(-tumble)
		if shouldering() and punch==0:
			hand = grip_position().rotated(-tumble)+item.aim*float(12 if side==1 else 0)+Vector2(0,7)
		var elbow := idle*Vector2(facing*4,2)+run*Vector2(-facing*(3-4*pump),5+5*pump)
		if side == -1 and item:
			elbow = Vector2.ZERO
		limb(neck,hand,-facing*6*(1-punch),color,elbow)
	stroke(hip,(hip+neck)/2-Vector2(2*facing,0),neck,9,ink,4.5)
	draw_circle(head*scale.x,11*scale.x,ink,true,-1,true)
	for x in [2,7]:
		draw_circle((head+Vector2(x*facing,-1))*scale.x,1.85*scale.x,Color.WHITE,true,-1,true)
	draw_set_transform(Vector2.ZERO,tumble)
	if look:
		draw_set_transform(head.rotated(tumble),tumble,Vector2(facing,1))
		preload("res://accessory.gd").paint(self,look)
		draw_set_transform(Vector2.ZERO,tumble)
	if flash > 0 and get_node("/root/Settings").flashes>0:
		var center := neck-Vector2(signf(velocity.x)*12,-6)
		for i in 9:
			var ray := Vector2.RIGHT.rotated(i*TAU/9)
			var edge := center+ray*(34-140*flash)
			draw_line(edge,edge+ray*flash*(120 if i%2 else 75),Color(Color("fff3a2"),get_node("/root/Settings").flashes),3,true)
