extends CharacterBody2D

enum Kind { DUMBBELL, PLATE, BARBELL, KETTLEBELL, SHAKER, PRE, SALTS, RAGE, NUGGET }
const TITLES = ["Dumbbell","Weight Plate","Barbell","Kettlebell","Protein Shaker","Forbidden Pre-Workout","Smelling Salts","Tren Rage","Chicken Nugget"]
const PALETTE = ["525874","ff394c","458aff","ff852b","995333","ed2037","ecffff","ff2347","ffb633"]
const TIERS = [0,0,0,0,1,1,1,2,2]
const WEIGHTS = [60,30,10]
const RARITY = ["Common","Rare","Legendary"]
const BRANDS = ["IRON HEX","REDLINE","REP CITY","SWING KING","WHEY TOO MUCH","FORBIDDEN SCOOP","WAKE UP!","TRENFINITY","100% ORGANIC"]
enum Phase { IDLE, WINDUP, ACTIVE, CONSUME, CHARGE, POUR }
var pour_duration := 0.0
const SPOUT := Vector2(0,-21)
var kind: Kind
var phase := Phase.IDLE
var timer := 0.0
var cooldown := 0.0
var deviation := 0.0
var struck := []
var blink_off := false

static func roll(pool: Array) -> int:
	var groups := [[],[],[]]
	var total := 0
	for k in pool:
		var tier: int = TIERS[k]
		if groups[tier].is_empty():
			total += WEIGHTS[tier]
		groups[tier].append(k)
	var draw := randi_range(1,total)
	for tier in groups.size():
		if not groups[tier].is_empty():
			draw -= WEIGHTS[tier]
			if draw<=0:
				return groups[tier].pick_random()
	return -1

func show_expiry(off: bool):
	blink_off = off
	modulate.a = 1.0-get_node("/root/Settings").flashes if off else 1.0

var idle := 0.0
var thrown := false
var awaiting_landing := false
var bounced := false
var aim := Vector2.RIGHT

var holder
var previous_holder
var lock := 0.0

func _init(type: Kind):
	kind = type
	collision_layer = 0
	collision_mask = 1
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	shape.shape.radius = 6
	add_child(shape)

func take(fighter) -> bool:
	if holder or awaiting_landing or fighter.dead or fighter.stun > 0 or is_queued_for_deletion():
		return false
	if fighter == previous_holder and lock > 0:
		return false
	if position.distance_to(fighter.position-Vector2(0,24)) > 60:
		return false
	if fighter.item:
		fighter.item.release(fighter.facing)
	holder = fighter
	aim = Vector2(holder.facing,0)
	idle = 0
	show_expiry(false)
	holder.item = self
	if kind==Kind.NUGGET:
		get_parent().nugget_taken(holder)
	get_parent().sfx.play(&"grip" if kind in [Kind.NUGGET,Kind.RAGE] else &"pickup",-3.0)
	sync_grip()
	return true

const BELL_SCALE := 0.76
const SYRINGE_SCALE := 0.78
const SYRINGE_GRIP := Vector2(-5,0)

func sync_grip():
	global_position = holder.to_global(holder.grip_position())
	rotation = holder.tumble if kind in [Kind.DUMBBELL,Kind.BARBELL,Kind.PRE] else aim.angle()
	if kind==Kind.KETTLEBELL:
		rotation = holder.tumble-aim.x*bell_angle()
		global_position += Vector2(0,13*BELL_SCALE).rotated(rotation)
	elif kind==Kind.RAGE:
		rotation = syringe_direction().angle()+holder.tumble
		global_position -= SYRINGE_GRIP.rotated(rotation)*SYRINGE_SCALE
	elif phase==Phase.CONSUME:
		global_position = holder.to_global(holder.neck_position()+Vector2(11*aim.x,-8))
		rotation -= aim.x*1.1
	elif kind==Kind.SHAKER:
		rotation = holder.tumble
		if phase==Phase.CHARGE:
			rotation += aim.x*(0.32+0.46*sin(shake_cycle()+0.6))
		elif phase==Phase.POUR:
			rotation = aim.angle()+PI/2+deviation
	position += holder.visual_offset
	queue_redraw()

func syringe_pose() -> float:
	if phase!=Phase.CONSUME:
		return 0.0
	return smoothstep(0,0.14,timer)*(1-smoothstep(0.48,0.6,timer))

func syringe_jab() -> float:
	if phase!=Phase.CONSUME:
		return 0.0
	return smoothstep(0.14,0.21,timer)*(1-smoothstep(0.46,0.54,timer))

func syringe_direction() -> Vector2:
	var angle := PI/2+0.95*(1-syringe_pose())+0.28*syringe_jab()
	return Vector2(aim.x*cos(angle),sin(angle))

func syringe_grip() -> Vector2:
	var sway: float = sin(holder.phase)*holder.stride*4
	var ready: Vector2 = holder.hip_position()+Vector2(aim.x*12+holder.lean*0.55+sway,2)
	ready.y = minf(ready.y,-20)
	var raised: Vector2 = holder.neck_position()+Vector2(aim.x*17,-8)
	var thigh: Vector2 = holder.hip_position()+holder.raised_knee()*0.58
	var contact := thigh-syringe_direction()*(15-SYRINGE_GRIP.x)*SYRINGE_SCALE
	var hand := ready.lerp(raised,syringe_pose()).lerp(contact,syringe_jab())
	return hand.rotated(holder.tumble)

func shake_cycle() -> float:
	return TAU*(4.5*timer+0.9*timer*timer)

func shaker_grip() -> Vector2:
	var hand: Vector2 = holder.neck_position()+Vector2(aim.x*16,13)
	if phase==Phase.CHARGE:
		var stroke := sin(shake_cycle())*minf(1,timer*12)
		hand += Vector2(aim.x*(8+stroke*5),-6-stroke*11)
	elif phase==Phase.POUR:
		hand += Vector2(aim.x*14,-7)
	return hand.rotated(holder.tumble)

func bell_angle() -> float:
	if phase==Phase.WINDUP:
		return -0.5*smoothstep(0,0.13,timer)
	if phase==Phase.ACTIVE:
		var lift := smoothstep(0,0.15,timer)
		var settle := smoothstep(0.17,0.29,timer)
		return lerpf(-0.5,1.52+deviation,lift)*(1-settle)
	return 0.0

func bell_grip(carry: Vector2) -> Vector2:
	var angle := bell_angle()
	var arm := Vector2.DOWN.rotated(-aim.x*angle)*24
	var hand := carry.lerp(holder.neck_position()+arm,smoothstep(0,0.65,angle))
	hand.x += aim.x*minf(0,angle)*10
	# The bell hangs below the grip, so lift the hand just enough to clear the floor.
	hand.y = minf(hand.y,-2-BELL_SCALE*(15+19*cos(angle)))
	return hand

func spinning() -> bool:
	return phase==Phase.ACTIVE and kind==Kind.BARBELL

func turn() -> float:
	if phase==Phase.WINDUP:
		return -aim.x*0.55*sin(PI*timer/0.25)
	return aim.x*TAU*3*timer/0.8 if spinning() else 0.0

func bar_center() -> Vector2:
	var yaw := turn()
	var dip := 4*sin(PI*timer/0.25) if phase==Phase.WINDUP else 0.0
	var offset := Vector2(deviation*8,0) if spinning() else Vector2.ZERO
	return holder.neck_position()+Vector2(-sin(yaw)*12,7+dip+cos(yaw))+offset

# Draw in fighter space so the torso can occlude the bar on the back turn.
func paint_bar(p,neck: Vector2,body: Color):
	var yaw := turn()
	var axis := Vector2(cos(yaw),sin(yaw)*0.13)
	var center := bar_center()
	var blue := Color(PALETTE[kind])
	if spinning():
		p.draw_set_transform(neck+Vector2(0,5),0,Vector2(1,0.15))
		for start in [yaw,yaw+PI]:
			p.draw_arc(Vector2.ZERO,62,start-aim.x*1.9,start,28,Color(blue,0.55),12,true)
			p.draw_arc(Vector2.ZERO,68,start-aim.x*1.1,start,18,Color(BRIGHT,0.8),6,true)
		p.draw_set_transform(Vector2.ZERO)
	var far := -1 if sin(yaw)>0 else 1
	for side in [far,-far]:
		var hand: Vector2 = center+axis*side*13
		var shoulder: Vector2 = neck+axis*side*4+Vector2.DOWN*5
		var elbow: Vector2 = hand+Vector2.DOWN*10
		var color := body.darkened(0.24) if side==far else body
		if p.look!=p.Gear.SKIP:
			p.stroke(shoulder,elbow,hand,7,color,4)
	p.draw_line(center-axis*61,center+axis*61,INK,7,true)
	p.draw_line(center-axis*61,center+axis*61,BRIGHT,4,true)
	for side in [far,-far]:
		var hand: Vector2 = center+axis*side*13
		p.draw_circle(hand,5.5,INK,true,-1,true)
		p.draw_circle(hand,4.4,body,true,-1,true)
		var beach = p.get_parent().get("beach")
		if beach and absf(axis.x)>0.5:
			beach.grip(p,p,hand)
		for i in 2:
			var plate: Vector2 = center+axis*side*(48+i*7)
			var height := 34-i*8
			var width := 6+absf(sin(yaw))*10
			draw_panel(p,plate.x-width/2,plate.y-height/2.0,width,height,blue.darkened(i*0.28))

func cancel():
	if phase==Phase.POUR:
		spend()
		return
	phase = Phase.IDLE
	timer = 0
	struck.clear()

func release(direction: float):
	if kind==Kind.SHAKER and phase!=Phase.POUR:
		get_parent().shaker_dropped(position)
	if kind==Kind.PRE:
		get_parent().fx.burst(position,"powder")
	if phase==Phase.POUR:
		spend()
		return
	cancel()
	previous_holder = holder
	lock = 0.5
	holder.item = null
	holder = null
	velocity = Vector2(-direction*90,-265)
	bounced = false
	queue_redraw()

func toss():
	if phase in [Phase.ACTIVE,Phase.POUR]:
		return
	get_parent().sfx.play(&"throw")
	release(holder.facing)
	thrown = true
	awaiting_landing = true
	velocity = aim*740

func spend():
	holder.item = null
	holder = null
	hide()
	queue_free()

func fire():
	if phase!=Phase.IDLE or cooldown>0 or not holder or holder.stun>0:
		return
	var arena := get_parent()
	timer = 0
	deviation = randf_range(-0.698,0.698) if holder.rage>0 else 0.0
	if kind!=Kind.NUGGET:
		arena.sfx.play(arena.sfx.FIRE[kind])
	match kind:
		Kind.NUGGET:
			cooldown = 0.55
			arena.conversion.pulse(holder)
		Kind.BARBELL,Kind.KETTLEBELL:
			phase = Phase.WINDUP
			struck.clear()
			if kind==Kind.KETTLEBELL:
				cooldown = 0.8
		Kind.SHAKER:
			phase = Phase.CHARGE
		Kind.PRE,Kind.RAGE:
			phase = Phase.CONSUME
		Kind.SALTS:
			arena.shockwave(holder)
			spend()
		_:
			arena.launch(self)
			spend()

func discharge():
	if phase==Phase.CHARGE:
		phase = Phase.POUR
		pour_duration = 0.12+0.12*minf(1,timer)
		sync_grip()
		get_parent().sfx.play(&"spray")
		get_parent().launch(self)
		timer = 0

func advance_action(dt):
	var arena := get_parent()
	if phase==Phase.POUR:
		timer += dt
		if timer>=pour_duration or holder.stun>0:
			spend()
		return
	if holder.stun>0:
		cancel()
		return
	var old := timer
	if phase!=Phase.CONSUME:
		dt *= holder.tempo()
	cooldown -= dt
	if phase==Phase.IDLE:
		return
	timer += dt
	match phase:
		Phase.CONSUME:
			if timer >= (0.4 if kind==Kind.PRE else 0.6):
				if kind==Kind.PRE:
					holder.boost = 8
					holder.crash = 0
					arena.sfx.play(&"heartbeat")
				else:
					holder.rage = 12
					holder.shield = true
					arena.sfx.play(&"roar")
				arena.ring(position,56,Color(PALETTE[kind]))
				spend()
		Phase.CHARGE:
			if old<1 and timer>=1:
				arena.sfx.play(&"whistle")
			if timer>=1.55:
				arena.ring(position,70,Color(PALETTE[kind]))
				arena.sfx.play(&"pop")
				holder.receive(holder.Strike.PUNCH,-holder.facing)
				holder.velocity.x *= 0.23
				holder.stun = 0.65
				holder.tumble = 1.3
				holder.foam = 1.6
				spend()
		Phase.WINDUP:
			if timer >= (0.25 if kind==Kind.BARBELL else 0.13):
				phase = Phase.ACTIVE
				timer = 0
				if kind==Kind.KETTLEBELL:
					holder.recoil_x = aim.x*1160
					holder.velocity.y = -360
				arena.sfx.play(&"swing")
		Phase.ACTIVE:
			var spin := kind==Kind.BARBELL
			if timer >= (0.8 if spin else 0.29):
				if spin:
					holder.stun = 0.6
					holder.spin_recovery = true
					holder.tumble = 0
					holder.lean = 0
				cancel()
				return
			if spin and int(old*5)!=int(timer*5):
				arena.sfx.play(&"swing")
			for p in arena.players:
				if p==holder or p.dead or p in struck:
					continue
				var offset: Vector2 = p.position-holder.position
				var direction := aim.rotated(deviation*signf(aim.x))
				if spin:
					if (offset-aim.rotated(deviation)*deviation*42).length()>74:
						continue
				elif offset.length()>87 or offset.normalized().dot(direction)<0.25:
					continue
				struck.append(p)
				arena.weapon_hit(p)

func advance(dt: float):
	lock -= dt
	if holder:
		advance_action(dt)
		return
	cooldown -= dt
	velocity.y += (670 if thrown else 1200)*dt
	var speed := velocity.y
	move_and_slide()
	if thrown:
		for p in get_parent().players:
			if p!=previous_holder and not p.dead and Rect2(p.position-Vector2(19,p.collider.shape.size.y+6),p.collider.shape.size+Vector2(12,12)).has_point(position):
				get_parent().sfx.play(&"hit")
				p.receive(p.Strike.PUNCH,signf(velocity.x))
				p.velocity.x *= 0.23
				p.stun = 0.5
				p.protection = 0.59
				p.tumble = 0.95 * (1 if velocity.x>=0 else -1)
				velocity = Vector2(0,-170)
				thrown = false
				break
		if get_slide_collision_count():
			thrown = false
	if is_on_floor():
		awaiting_landing = false
		if not bounced and speed>110:
			bounced = true
			velocity = Vector2(velocity.x*0.35,-115)
		else:
			velocity.x = 0
			rotation = 0
			if idle==0:
				queue_redraw()
			idle += dt
			show_expiry(idle>=13 and int(idle*8)%2!=0)
			if idle>=15:
				queue_free()
	else:
		rotation += 10*dt
	if position.y>750:
		queue_free()

const INK = Color("100f26")
const STEEL = Color("596885")
const BRIGHT = Color("dceaff")

func panel(x,y,w,h,tint):
	draw_panel(self,x,y,w,h,tint)

func draw_panel(canvas,x,y,w,h,tint):
	canvas.draw_rect(Rect2(x-1.5,y-1.5,w+3,h+3),INK)
	canvas.draw_rect(Rect2(x,y,w,h),tint)
	canvas.draw_rect(Rect2(x,y,w,1.5),tint.lightened(0.52))
	canvas.draw_rect(Rect2(x,y+h-2,w,2),tint.darkened(0.34))

func sprite_scale() -> Vector2:
	return Vector2(1,-1) if holder and aim.x<0 and kind not in [Kind.KETTLEBELL,Kind.SHAKER,Kind.PRE] else Vector2.ONE

func _draw():
	draw_item()
	if holder and kind!=Kind.SHAKER and not holder.carry_art_offset().is_zero_approx():
		var offset: Vector2 = holder.carry_art_offset()
		var edge := 14 if kind==Kind.PLATE else 9
		offset += holder.Gear.Skip.grip_edge(holder) if holder.look==holder.Gear.SKIP else Vector2(-holder.facing*edge,3)
		draw_set_transform(offset.rotated(holder.tumble-rotation),holder.tumble-rotation)
		draw_circle(Vector2.ZERO,5,INK,true,-1,true)
		draw_circle(Vector2.ZERO,4,holder.ink,true,-1,true)
		if kind==Kind.PLATE: beach_grip(Vector2.ZERO)

func beach_grip(at: Vector2):
	var beach = holder.get_parent().get("beach")
	if beach: beach.grip(self,holder,at)

func draw_item():
	if holder and kind==Kind.BARBELL:
		return
	var c := Color(PALETTE[kind])
	var zoom := 1.0+timer*0.09 if phase==Phase.CHARGE else 1.0
	var origin := Vector2(0,-11).rotated(-rotation) if not holder and not thrown else Vector2.ZERO
	if holder:
		origin = holder.carry_art_offset().rotated(holder.tumble-rotation)
	draw_set_transform(origin,0,sprite_scale()*zoom)
	if not holder and not thrown:
		draw_circle(Vector2.ZERO,22,Color(c,0.19))
		draw_arc(Vector2.ZERO,21,0,TAU,36,Color(c,0.55),1.5,true)
	match kind:
		Kind.DUMBBELL,Kind.BARBELL:
			if holder and kind==Kind.DUMBBELL:
				# Look along the handle past the near hexagonal weight.
				var face := PackedVector2Array()
				for i in 6:
					face.append(Vector2.from_angle(i*TAU/6.0)*11)
				draw_set_transform(Vector2(6*holder.facing,-2))
				draw_colored_polygon(face,INK)
				draw_set_transform(Vector2.ZERO)
				draw_circle(Vector2.ZERO,5,holder.ink if holder.rage<=0 else Color("ff213c"))
				draw_set_transform(Vector2(-6*holder.facing,1))
				draw_colored_polygon(face,INK)
				draw_set_transform(Vector2(-6*holder.facing,1),0,Vector2.ONE*0.84)
				draw_colored_polygon(face,c)
				draw_line(face[4],face[5],BRIGHT,1.5,true)
				draw_circle(Vector2.ZERO,7,INK)
				draw_string(ThemeDB.fallback_font,Vector2(-8,3),"20",HORIZONTAL_ALIGNMENT_CENTER,16,9,BRIGHT)
				draw_set_transform(Vector2.ZERO)
				beach_grip(Vector2(6*holder.facing,-1))
				return
			var span := 34 if kind==Kind.BARBELL else 22
			panel(-span,-2,span*2,5,BRIGHT)
			for side in [-1,1]:
				for i in 2:
					var height := (34 if kind==Kind.BARBELL else 22)-8*i
					panel(side*(span-10+i*7)-3,-height/2.0,6,height,c.darkened(i*0.28))
		Kind.PLATE:
			for ring in [[17,INK],[15,c],[12,c.darkened(0.35)],[9,c],[6,BRIGHT],[4,INK]]:
				draw_circle(Vector2.ZERO,ring[0],ring[1],true,-1,true)
			for i in 3:
				draw_arc(Vector2.ZERO,12,i*TAU/3.0,i*TAU/3.0+0.9,10,INK,3,true)
		Kind.KETTLEBELL:
			if holder:
				draw_set_transform(Vector2.ZERO,0,Vector2.ONE*BELL_SCALE)
			var handle := PackedVector2Array([Vector2(-6,0),Vector2(-10,-8),Vector2(-9,-12),Vector2(-6,-13),Vector2(6,-13),Vector2(9,-12),Vector2(10,-8),Vector2(6,0)])
			draw_polyline(handle,INK,7,true)
			draw_polyline(handle,STEEL,4,true)
			draw_line(Vector2(-6,-14),Vector2(6,-14),BRIGHT,1.5,true)
			if holder:
				draw_circle(Vector2(0,-13),4.4,holder.ink if holder.rage<=0 else Color("ff213c"),true,-1,true)
				beach_grip(Vector2(0,-13))
			var center := Vector2(0,6)
			draw_circle(center,14,INK,true,-1,true)
			draw_circle(center,12.5,c.darkened(0.42),true,-1,true)
			draw_circle(center-Vector2(0,1.5),11.5,c,true,-1,true)
			draw_arc(center,10,3.45,4.8,16,Color("ffda91"),2,true)
			draw_line(Vector2(-7,18),Vector2(7,18),INK,3,true)
			var size := BELL_SCALE if holder else 1.0
			draw_set_transform(origin+center*size,-rotation,Vector2.ONE*size)
			draw_circle(Vector2.ZERO,8.5,INK,true,-1,true)
			draw_string(ThemeDB.fallback_font,Vector2(-8,3.5),"32",HORIZONTAL_ALIGNMENT_CENTER,16,10,Color("fff0ce"))
		Kind.SHAKER:
			panel(-9,-12,18,28,Color("bcd1dd"))
			var slosh := sin(shake_cycle()-0.7)*3.2 if phase==Phase.CHARGE else 0.0
			var top := -5.0
			var bottom := 14.0
			if phase==Phase.POUR:
				top = -11
				bottom = lerpf(10,-10,clampf(timer/pour_duration,0,1))
			var left := Vector2(-8,top+slosh)
			var right := Vector2(8,top-slosh)
			draw_colored_polygon(PackedVector2Array([left,right,Vector2(8,bottom),Vector2(-8,bottom)]),c)
			draw_line(left,right,Color("edc292"),3,true)
			draw_line(Vector2(-6,-9),Vector2(-6,12),Color("ffffff60"),2,true)
			panel(-11,-16,22,5,Color("384257"))
			panel(-4,-21,8,5,Color("f6ae48"))
			for i in 4:
				draw_line(Vector2(3,i*4),Vector2(7,i*4),BRIGHT,1)
			if holder:
				if holder.look==holder.Gear.POWER:
					holder.Gear.Power.wrist_wrap(self,Vector2(-7*holder.facing,3),Vector2(-17*holder.facing,5),Vector2(-4*holder.facing,7))
				else:
					draw_circle(Vector2(-7*holder.facing,3),4.5,holder.ink,true,-1,true)
			if phase==Phase.CHARGE:
				draw_arc(Vector2.ZERO,24,-PI/2,-PI/2+TAU*minf(1,timer),36,Color("ffb563") if timer<1 else Color.YELLOW,2,true)
		Kind.PRE:
			preload("res://pre_tub.gd").draw(self,origin,22.0,phase==Phase.CONSUME)
			if holder and holder.carry_art_offset().is_zero_approx():
				var hand := origin+Vector2(-10*holder.facing,7)
				draw_circle(hand,4.7,INK,true,-1,true)
				draw_circle(hand,3.8,holder.ink,true,-1,true)
		Kind.SALTS:
			panel(-8,-7,16,19,c)
			panel(-5,-12,10,5,STEEL)
			panel(-8,-3,16,8,Color.CORNFLOWER_BLUE)
			for i in 3:
				draw_circle(Vector2(i*5-4,-16-4*i),3+i,Color(c,0.65))
		Kind.RAGE:
			if holder:
				draw_set_transform(Vector2.ZERO,0,sprite_scale()*SYRINGE_SCALE)
			var push := smoothstep(0.22,0.47,timer) if phase==Phase.CONSUME else 0.0
			var piston := -8+push*13
			draw_circle(Vector2.ZERO,18,Color(c,0.14))
			draw_line(Vector2(9,0),Vector2(17,0),INK,3,true)
			draw_line(Vector2(9,0),Vector2(17,0),BRIGHT,1.4,true)
			panel(7,-2,4,4,Color("ffb64f"))
			panel(-9,-5,17,10,Color("cbe4f3"))
			draw_rect(Rect2(piston,-3.5,7-piston,7),c)
			draw_line(Vector2(piston,-2),Vector2(7,-2),Color("ff9c98"),1.4,true)
			for x in [-4,0,4]:
				draw_line(Vector2(x,2),Vector2(x,4),INK,1)
			draw_line(Vector2(piston-8,0),Vector2(piston,0),STEEL,3,true)
			draw_line(Vector2(piston,-4),Vector2(piston,4),INK,2,true)
			panel(-11,-7,2,14,BRIGHT)
			panel(piston-10,-4,3,8,c)
			if holder:
				draw_circle(SYRINGE_GRIP,6,holder.ink if holder.rage<=0 else Color("ff213c"),true,-1,true)
		Kind.NUGGET:
			var crust := PackedVector2Array([Vector2(-14,-3),Vector2(-9,-11),Vector2(-2,-12),Vector2(4,-8),Vector2(11,-8),Vector2(15,-2),Vector2(12,6),Vector2(4,10),Vector2(-8,9),Vector2(-14,4),Vector2(-14,-3)])
			draw_circle(Vector2.ZERO,21,Color(c,0.16),true,-1,true)
			draw_colored_polygon(crust,Color("b75617"))
			draw_polyline(crust,INK,3,true)
			draw_set_transform(origin+Vector2(0,-2),0,sprite_scale()*0.85)
			draw_colored_polygon(crust,c)
			for crumb in [Vector2(-7,-6),Vector2(-4,3),Vector2(8,-3),Vector2(5,5)]:
				draw_circle(crumb,2,Color("ffea92"),true,-1,true)
				draw_circle(crumb+Vector2(2,2),1.3,Color("d87716"))
			draw_set_transform(origin+Vector2(0,-16).rotated(-rotation),-rotation,Vector2(1,0.38))
			draw_arc(Vector2.ZERO,9,0,TAU,24,Color("fff699"),3,true)
