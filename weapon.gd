extends CharacterBody2D

enum Kind { PISTOL, SHOTGUN, MACHINE, SNIPER, ROCKET, GRENADE, SWORD, LASER, NUGGET }
const CAPACITY = [6,2,20,1,1,-1,-1,3,-1]
const DELAY = [0.19,0.48,0.095,0.6,0.6,0.5,0.38,0.28,0.55]
const PALETTE = ["ffd05a","ff874d","93da72","8bdfff","ff5157","bbeb68","ecf5ff","ef75ff","ffb633"]
# Local sprite coordinates, including the outline drawn by panel().
const TIPS = [
	Vector2(20.5,-2), Vector2(34.5,-2), Vector2(30.5,-1.5),
	Vector2(46.5,-1.5), Vector2(29.5,-1.5), Vector2.ZERO,
	Vector2.ZERO, Vector2(35,-2), Vector2.ZERO
]
var kind: Kind
var ammo: int
var timer := 0.0
var fuse := -1.0
var blink_off := false

func show_expiry(off: bool):
	blink_off = off
	modulate.a = 1.0-get_node("/root/Settings").flashes if off else 1.0

var idle := 0.0
var thrown := false
var bounced := false
var aim := Vector2.RIGHT

var holder
var previous_holder
var lock := 0.0

func _init(type: Kind):
	kind = type
	ammo = CAPACITY[kind]
	collision_layer = 0
	collision_mask = 1
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	shape.shape.radius = 6
	add_child(shape)

func take(fighter) -> bool:
	if holder or thrown or fighter.dead or fighter.stun > 0 or is_queued_for_deletion():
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
	get_parent().sfx.play(&"pickup",-3.0)
	sync_grip()
	return true

func sync_grip():
	global_position = holder.to_global(holder.grip_position())
	rotation = aim.angle()
	if kind == Kind.SWORD:
		rotation += (maxf(timer,0)/0.38*2.6-1.3)*(-1 if aim.x<0 else 1)
	queue_redraw()

func release(direction: float):
	previous_holder = holder
	lock = 0.5
	holder.item = null
	holder = null
	velocity = Vector2(-direction*90,-265)
	bounced = false
	queue_redraw()

func toss():
	if kind == Kind.GRENADE:
		fire()
		return
	get_parent().sfx.play(&"slash" if kind==Kind.SWORD else &"throw")
	release(holder.facing)
	thrown = true
	velocity = aim*740

func fire():
	if timer>0 or not holder or holder.stun>0:
		return
	if kind==Kind.ROCKET and not (holder.low and holder.is_on_floor()):
		return
	if kind==Kind.NUGGET and not holder.is_on_floor():
		return
	timer = DELAY[kind]
	if ammo == 0:
		get_parent().empty_click(position)
		return
	if ammo>0:
		ammo -= 1
	match kind:
		Kind.SHOTGUN: holder.apply_recoil(-aim*1150)
		Kind.SNIPER: holder.apply_recoil(-aim*980)
		Kind.ROCKET:
			holder.apply_recoil(-aim*1320)
			get_parent().rocket_launch(projectile_origin())
	get_parent().attack_with(self)
	if kind == Kind.GRENADE:
		holder.item = null
		holder = null
		hide()
		queue_free()

func advance(dt: float):
	if fuse > 0:
		fuse -= dt
		if fuse <= 0:
			if holder:
				holder.item = null
				holder = null
			queue_free()
			get_parent().explode(position)
			return
	lock -= dt
	timer -= dt
	if holder:
		return
	velocity.y += (670 if thrown else 1200)*dt
	var speed := velocity.y
	move_and_slide()
	if thrown and kind==Kind.SWORD:
		rotation = velocity.angle()
		var ray := PhysicsRayQueryParameters2D.create(position,to_global(Vector2(46,0)),3)
		ray.exclude = [previous_holder.get_rid()]
		ray.hit_from_inside = true
		var contact := get_world_2d().direct_space_state.intersect_ray(ray)
		if not contact.is_empty() or get_slide_collision_count():
			get_parent().sfx.play(&"clang")
			if contact.get("collider") is CharacterBody2D:
				get_parent().eliminate(contact.collider)
			thrown = false
			velocity = Vector2(0,-170)
	elif thrown:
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
		if not bounced and speed>110:
			bounced = true
			velocity = Vector2(velocity.x*0.35,-115)
		else:
			velocity.x = 0
			rotation = 0
			idle += dt
			show_expiry(idle>=13 and int(idle*8)%2!=0)
			if idle>=15:
				queue_free()
	elif not thrown or kind!=Kind.SWORD:
		rotation += 10*dt
	if position.y>750:
		queue_free()

const INK = Color("100f26")
const STEEL = Color("596885")
const BRIGHT = Color("dceaff")

func panel(x,y,w,h,tint):
	draw_rect(Rect2(x-1.5,y-1.5,w+3,h+3),INK)
	draw_rect(Rect2(x,y,w,h),tint)
	draw_rect(Rect2(x,y,w,1.5),tint.lightened(0.52))
	draw_rect(Rect2(x,y+h-2,w,2),tint.darkened(0.34))

func stripe(x,y,length,tint):
	draw_line(Vector2(x,y),Vector2(x-3,y+length),tint,2,true)

func sprite_scale() -> Vector2:
	return Vector2(1,-1) if holder and aim.x<0 else Vector2.ONE

func projectile_origin() -> Vector2:
	return to_global(TIPS[kind]*sprite_scale())

func _draw():
	draw_set_transform(Vector2.ZERO,0,sprite_scale())
	var c := Color(PALETTE[kind])
	if holder and kind==Kind.SNIPER and ammo:
		draw_line(TIPS[kind],TIPS[kind]+Vector2(1400,0),Color("ff5454aa"),1.5)
	if not holder and not thrown:
		draw_circle(Vector2(6,-2),19,Color(c,0.10),true,-1,true)
	if kind not in [Kind.SWORD,Kind.GRENADE,Kind.NUGGET]:
		draw_line(Vector2(1,0),Vector2(-2,8),INK,9,true)
		draw_line(Vector2(1,0),Vector2(-2,7),STEEL,5,true)
	match kind:
		Kind.PISTOL:
			panel(10,-5,9,6,STEEL)
			panel(-6,-7,21,8,c)
			panel(-3,-10,5,4,BRIGHT)
			for x in [0,4]:
				stripe(x,-5,4,INK)
		Kind.SHOTGUN:
			panel(-16,-4,13,8,Color("be572e"))
			panel(-6,-6,38,7,STEEL)
			panel(27,-7,6,10,BRIGHT)
			panel(8,0,15,5,c)
			panel(-7,-6,13,9,c)
			for x in [12,16,20]:
				stripe(x,0,4,INK)
		Kind.MACHINE:
			panel(-13,-5,10,7,STEEL)
			panel(14,-4,15,5,BRIGHT)
			draw_line(Vector2(9,1),Vector2(14,11),INK,10,true)
			draw_line(Vector2(9,1),Vector2(13,10),STEEL,6,true)
			panel(-6,-7,26,10,c)
			panel(0,-11,9,4,STEEL)
			for x in [8,12,16]:
				draw_rect(Rect2(x,-5,2,4),INK)
		Kind.SNIPER:
			panel(-16,-4,14,8,STEEL)
			panel(8,-3,34,4,BRIGHT)
			panel(37,-5,8,7,STEEL)
			panel(-7,-6,26,8,c)
			panel(0,-13,15,5,STEEL)
			panel(12,-15,6,9,c)
			draw_circle(Vector2(15,-12),1.8,Color.WHITE)
		Kind.ROCKET:
			panel(-15,-8,42,13,STEEL)
			panel(-17,-10,6,17,BRIGHT)
			panel(-5,-8,19,13,c)
			for x in [3,9]:
				stripe(x,-6,8,BRIGHT)
			panel(19,-10,9,17,c)
			draw_circle(Vector2(23,-2),3,Color("ffcd77"))
		Kind.GRENADE:
			draw_arc(Vector2(6,-11),4,0,TAU,16,BRIGHT,2,true)
			panel(-4,-12,8,5,STEEL)
			draw_circle(Vector2.ZERO,10,INK,true,-1,true)
			draw_circle(Vector2.ZERO,8,c.darkened(0.45),true,-1,true)
			draw_circle(Vector2(-1,-2),6,c,true,-1,true)
			draw_line(Vector2(-8,1),Vector2(8,1),INK,2)
			draw_line(Vector2(1,-8),Vector2(1,8),INK,2)
			draw_circle(Vector2(-3,-4),2,Color.WHITE)
			if fuse > 0:
				draw_circle(Vector2(0,-10),4,Color.ORANGE_RED)
		Kind.SWORD:
			var blade := PackedVector2Array([Vector2(4,-5),Vector2(34,-5),Vector2(46,0),Vector2(34,5),Vector2(4,5)])
			draw_colored_polygon(blade,Color("72caff"))
			draw_colored_polygon(PackedVector2Array([blade[0],blade[1],blade[2],Vector2(4,0)]),c)
			draw_polyline(blade,INK,2,true)
			panel(-10,-3,13,6,Color("964cac"))
			panel(1,-10,5,20,Color.GOLD)
			draw_circle(Vector2(4,0),3,Color("ff5388"))
		Kind.LASER:
			var ice := Color("58faff") if ammo else STEEL
			var lens := Vector2(32,-2)
			var core := Vector2(1,-2)
			draw_circle(core,17,Color(c,0.17),true,-1,true)
			panel(-10,-8,24,12,Color("6634b3"))
			panel(10,-5,21,6,INK)
			draw_line(Vector2(9,-2),lens,ice,4,true)
			draw_line(Vector2(9,-2),lens,BRIGHT,1.3,true)
			for side in [-1,1]:
				var rail := PackedVector2Array([Vector2(6,-2+side*7),Vector2(17,-2+side*9),Vector2(30,-2+side*5)])
				draw_polyline(rail,INK,7,true)
				draw_polyline(rail,c,4,true)
				draw_polyline(rail,BRIGHT,1,true)
			for i in 3:
				draw_rect(Rect2(12+i*5,-4,3,4),ice if i<ammo else INK)
			draw_circle(core,9,INK,true,-1,true)
			draw_arc(core,7,0,TAU,24,c,2,true)
			draw_circle(core,4.5,ice,true,-1,true)
			draw_circle(core-Vector2.ONE,2,Color.WHITE,true,-1,true)
			draw_circle(lens,10,Color(ice,0.2),true,-1,true)
			draw_circle(lens,4,ice,true,-1,true)
			draw_circle(lens,2,BRIGHT,true,-1,true)
		Kind.NUGGET:
			var crust := PackedVector2Array([Vector2(-14,-3),Vector2(-9,-11),Vector2(-2,-12),Vector2(4,-8),Vector2(11,-8),Vector2(15,-2),Vector2(12,6),Vector2(4,10),Vector2(-8,9),Vector2(-14,4),Vector2(-14,-3)])
			draw_circle(Vector2.ZERO,21,Color(c,0.16),true,-1,true)
			draw_colored_polygon(crust,Color("b75617"))
			draw_polyline(crust,INK,3,true)
			draw_set_transform(Vector2(0,-2),0,sprite_scale()*0.85)
			draw_colored_polygon(crust,c)
			for crumb in [Vector2(-7,-6),Vector2(-4,3),Vector2(8,-3),Vector2(5,5)]:
				draw_circle(crumb,2,Color("ffea92"),true,-1,true)
				draw_circle(crumb+Vector2(2,2),1.3,Color("d87716"))
			draw_set_transform(Vector2(0,-16).rotated(-rotation),-rotation,Vector2(1,0.38))
			draw_arc(Vector2.ZERO,9,0,TAU,24,Color("fff699"),3,true)
