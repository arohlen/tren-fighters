extends Node2D

const Fighter = preload("res://fighter.gd")
const LEDGES = [Rect2(150,630,980,90),Rect2(0,0,24,630),Rect2(1256,0,24,630),
	Rect2(190,490,240,16),Rect2(850,490,240,16),Rect2(470,350,340,16),
	Rect2(40,215,230,16),Rect2(1010,215,230,16)]
var players := []
var conversion := preload("res://nugget/conversion.gd").new()
var previous := [0,0,0,0]
const COLORS = [Color("35f5cf"),Color("ff596f"),Color("ffd358"),Color("9fb5ff")]
const NAMES = ["MINT","CORAL","GOLD","IRIS"]
const BEACH = 5
const MAPS = ["ROOFTOPS","FACTORY","SKY HIGH","WAREHOUSE","VOLCANO","MUSCLE BEACH"]
var beach
const LOOKS = ["Classic","Gym Bro","Tren Goblin","SARM Goblin","Ego Lifter","Pre-Workout Addict","Influencer","Old School","Powerlifter","The Natural","Gym Rat","The Bulk","Cutting Phase","Leg Day Skipper","Protein King"]
var hazards := true
var terrain := preload("res://terrain.gd").new()
var practice := true
var seats := 2
var layout := 0
var ledges := LEDGES.duplicate()
var solid_count := 3
const Weapon = preload("res://weapon.gd")
const K = Weapon.Kind
var enabled := K.values()
var blocks := []
var weapons := []
var shots := []
var background := preload("res://backdrop.gd").new()
var fx := preload("res://effects.gd").new()
var hit_stop := 0.0
var sfx := preload("res://weapon_audio.gd").new()
@onready var settings = get_node("/root/Settings")

func _ready():
	add_child(sfx)
	background.z_index = -2
	add_child(background)
	add_child(fx)
	var points := [Vector2(310,510),Vector2(970,510),Vector2(640,370)]
	var spawns := [Vector2(355,630),Vector2(925,630),Vector2(225,490),Vector2(1055,490)]
	if layout==0 and not practice:
		ledges = [Rect2(100,630,435,90),Rect2(745,630,435,90),
			LEDGES[1],LEDGES[2],Rect2(65,480,330,16),Rect2(885,480,330,16),
			Rect2(480,430,320,16),Rect2(265,286,225,16),Rect2(790,286,225,16)]
		solid_count = 4
		points = [Vector2(270,500),Vector2(1010,500),Vector2(380,306),Vector2(900,306)]
		spawns = [Vector2(330,630),Vector2(950,630),Vector2(175,480),Vector2(1105,480)]
	elif layout==2:
		ledges = [LEDGES[1],LEDGES[2],Rect2(120,575,330,16),Rect2(830,575,330,16),
			Rect2(465,495,350,16),Rect2(205,395,235,16),Rect2(840,395,235,16),
			Rect2(495,265,290,16),Rect2(60,225,220,16),Rect2(1000,225,220,16)]
		solid_count = 2
		points = [Vector2(330,415),Vector2(950,415),Vector2(640,285)]
		spawns = [Vector2(260,575),Vector2(1020,575),Vector2(245,395),Vector2(1035,395)]
	elif layout==1:
		ledges[5] = Rect2(530,375,220,16)
		points = [Vector2(310,510),Vector2(970,510),Vector2(190,360),Vector2(1090,360)]
	elif layout==3:
		ledges = [LEDGES[0],LEDGES[1],LEDGES[2],
			Rect2(24,480,321,32),Rect2(935,480,321,32),Rect2(474,318,332,36),
			Rect2(24,188,280,32),Rect2(976,188,280,32),
			Rect2(510,488,260,16),Rect2(170,330,205,16),Rect2(905,330,205,16)]
		solid_count = 8
		spawns = [Vector2(365,630),Vector2(915,630),Vector2(155,480),Vector2(1125,480)]
		points = [Vector2(365,500),Vector2(915,500),Vector2(235,365),Vector2(1045,365)]
	elif layout==4:
		ledges = [Rect2(160,610,320,110),Rect2(800,610,320,110),LEDGES[1],LEDGES[2],
			Rect2(80,450,300,16),Rect2(900,450,300,16),Rect2(490,380,300,16),
			Rect2(230,235,240,16),Rect2(810,235,240,16),Rect2(535,125,210,16)]
		solid_count = 4
		points = [Vector2(295,485),Vector2(985,485),Vector2(340,270),Vector2(940,270)]
		spawns = [Vector2(370,610),Vector2(910,610),Vector2(165,450),Vector2(1115,450)]
	elif layout==BEACH:
		beach = preload("res://muscle_beach.gd").new()
		beach.z_index = -1
		add_child(beach)
		var ambience := preload("res://beach_audio.gd").new()
		ambience.name = "BeachAudio"
		add_child(ambience)
		ledges = beach.LEDGES.duplicate()
		points = [Vector2(190,363),Vector2(820,490),Vector2(460,490),Vector2(982,250)]
		spawns = [Vector2(368,627),Vector2(912,627),Vector2(282,500),Vector2(890,387)]
	if not practice:
		spawns = spawns.slice(0,seats)
		spawns.shuffle()
	for point in points:
		var block := preload("res://weapon_block.gd").new()
		block.position = point
		blocks.append(block)
		add_child(block)
	for i in ledges.size():
		var rect: Rect2 = ledges[i]
		var body: StaticBody2D
		if layout==1 and i==5:
			body = AnimatableBody2D.new()
			body.sync_to_physics = false
		else:
			body = StaticBody2D.new()
		terrain.bodies.append(body)
		body.position = rect.position
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		shape.shape.size = rect.size
		shape.position = rect.size/2
		if i >= solid_count:
			body.add_to_group("pass")
			shape.one_way_collision = true
		body.add_child(shape)
		add_child(body)
	add_child(terrain)
	move_child(terrain,0)
	terrain.sync()
	for i in seats:
		var fighter := Fighter.new()
		fighter.burped.connect(sfx.play_local.bind(&"burp",-5.0))
		fighter.stomach_growled.connect(sfx.play_local.bind(&"growl",-3.0))
		fighter.position = spawns[i]-Vector2(0,10 if practice else 0)
		fighter.facing = 1 if fighter.position.x<640 else -1
		fighter.ink = COLORS[i]
		fighter.collision_layer = 2
		fighter.collision_mask = 3
		players.append(fighter)
		add_child(fighter)
		if beach:
			beach.light_fighter(fighter)
	add_child(conversion)

const NEUTRAL = [0.0,0,Vector2.ZERO]
var network_inputs := []
var names := NAMES.duplicate()
var colors := COLORS.duplicate()
signal effect(point: Vector2, radius: float, color: Color)

func read_input(_index: int, i: int, local_count: int) -> Array:
	if settings.visible:
		return NEUTRAL
	var pads := Input.get_connected_joypads()
	var slot := local_count-1 if i==0 else i-1
	var pad := pads[slot] if pads.size()>slot else -1
	return settings.bindings.sample(i,pad)

func move_player(i: int, dt: float, frame: Array, predict := false) -> int:
	var buttons: int = frame[1]
	var pressed := buttons & ~int(previous[i])
	previous[i] = buttons
	if not predict and pressed >> 8 == players[i].emote.DANCE:
		players[i].emote.request()
	players[i].step(dt,frame[0],bool(buttons&128),bool(pressed&1))
	return pressed

func _physics_process(dt):
	conversion.advance(dt)
	terrain.advance(dt)
	advance_weapons(dt)
	for i in seats:
		var p = players[i]
		if p.dead:
			continue
		var frame: Array = read_input(i,i,seats) if network_inputs.is_empty() else network_inputs[i]
		var pressed := move_player(i,dt,frame)
		for block in blocks:
			block.bump(p)
		if pressed&4:
			p.strike(Fighter.Strike.PUNCH)
		elif pressed&8:
			p.strike(Fighter.Strike.KICK)
		var throw_pressed := bool(pressed&64)
		if pressed&16 and p.item:
			throw_pressed = true
		elif pressed&16:
			pickup_nearest(p)
		if p.item and p.stun<=0:
			var w = p.item
			if w.phase not in [w.Phase.ACTIVE,w.Phase.POUR]:
				w.aim = Vector2(p.facing,0)
			w.sync_grip()
			if throw_pressed:
				w.toss()
			elif pressed&32 and p.attack==Fighter.Strike.NONE:
				w.fire()
			elif not (frame[1]&32):
				w.discharge()
	terrain.contacts()
	resolve()

func spawn_weapon(kind,point,speed=Vector2.ZERO):
	var w := Weapon.new(kind)
	weapons.append(w)
	w.position = point
	w.velocity = speed
	add_child(w)
	return w

func advance_weapons(dt):
	for block in blocks:
		block.advance(dt)
	for group in [weapons,shots]:
		for i in range(group.size()-1,-1,-1):
			if not is_instance_valid(group[i]) or group[i].is_queued_for_deletion():
				group.remove_at(i)
			else:
				group[i].advance(dt)

func pickup_nearest(p):
	var center: Vector2 = p.position-Vector2(0,24)
	weapons.sort_custom(func(a,b): return center.distance_squared_to(a.position)<center.distance_squared_to(b.position))
	for w in weapons:
		if w.take(p):
			return

func launch(w):
	var shot := preload("res://shot.gd").new()
	add_child(shot)
	shots.append(shot)
	shot.launch(w)

func weapon_hit(p):
	if p.shield and p.rage>0:
		p.shield = false
		p.flex = 0.45
		ring(p.position-Vector2(0,32),52,Color.CYAN)
		sfx.play(&"shatter")
		return
	hit_stop = 0.04
	eliminate(p)

func shockwave(user):
	user.velocity.y = -320
	user.scream = 0.5
	ring(user.position-Vector2(0,32),205,Color.AQUA)
	for p in players:
		var delta_pos: Vector2 = p.position-user.position
		if p==user or p.dead or delta_pos.length()>205:
			continue
		var side := 1 if delta_pos.x>=0 else -1
		p.receive(Fighter.Strike.KICK,side)
		p.velocity = Vector2(side*1150,-460)
		p.stun = 0.38

func fade(node):
	var tween: Tween = node.create_tween()
	tween.tween_property(node,"modulate:a",0.0,0.23)
	tween.tween_callback(node.queue_free)

func ring(point,radius,color):
	for block in blocks:
		if block.position==point:
			var flex: bool = radius==block.FLEX_RADIUS
			var rarity: int = 2 if flex else block.RING_SIZES.find(int(radius))
			if rarity>=0: block.reveal(rarity,flex)
	effect.emit(point,radius,color)
	if radius>=110:
		fx.burst(point,"blast")
	if settings.flashes<=0:
		return
	color.a *= settings.flashes
	var line := Line2D.new()
	line.position = point
	for i in 33:
		line.add_point(Vector2.from_angle(TAU*i/32)*radius)
	line.default_color = color
	line.width = radius*0.22
	line.scale = Vector2.ONE*0.2
	add_child(line)
	line.create_tween().tween_property(line,"scale",Vector2.ONE,0.14)
	fade(line)

func resolve():
	# Collect both contacts before applying stun so simultaneous hits trade.
	var hits := []
	for attacker in players:
		if attacker.dead:
			continue
		if attacker.position.y > 690:
			eliminate(attacker)
			continue
		var kind = attacker.impact()
		if kind == Fighter.Strike.NONE:
			continue
		var point: Vector2 = attacker.position + Vector2(0,-23 if attacker.low else -38)+Vector2(30*attacker.facing,0).rotated(attacker.overswing)
		if beach and hazards:
			beach.strike(point,attacker.facing)
		for target in players:
			if target == attacker or target.dead or target.protection > 0:
				continue
			var bounds := Rect2(target.position-Vector2(13,target.collider.shape.size.y),target.collider.shape.size)
			if kind==Fighter.Strike.PUNCH and target.item and target.item.spinning():
				continue
			if bounds.intersects(Rect2(point-Vector2(17,10),Vector2(34,20))):
				hits.append([target,kind,attacker.facing])
	for hit in hits:
		hit_stop = 0.04
		sfx.play(&"bonk" if hit[1]==Fighter.Strike.PUNCH else &"squeak")
		fx.trauma = 2.6
		hit[0].receive(hit[1],hit[2])

func eliminate(fighter):
	if fighter.dead:
		return
	if fighter.look==Fighter.Gear.ADDICT and fighter.idle_seconds>=3 and fighter.idle_seconds<3.56:
		var scoop := preload("res://powder_scoop.gd").new()
		var lift := smoothstep(3.1,3.4,fighter.idle_seconds)
		scoop.position = fighter.position+Vector2(fighter.facing*(29-24*lift),-26-22*lift)
		scoop.linear_velocity = Vector2(fighter.facing*145,-230)
		scoop.angular_velocity = fighter.facing*17
		add_child(scoop)
	if fighter.item:
		fighter.item.release(fighter.facing)
	if fighter.position.y<690:
		fx.burst(fighter.position-Vector2(0,34),"splash")
		if multiplayer.is_server():
			sfx.play(&"impact")
			if fighter.look == Fighter.Gear.GOBLIN:
				sfx.play(&"deflate")
	fighter.dead = true
	for survivor in players:
		if not survivor.dead and survivor.look == Fighter.Gear.GOBLIN:
			survivor.heat = mini(3,survivor.heat+1)
	fighter.hide()
	fighter.collision_layer = 0
	fighter.collision_mask = 0
	var doll := preload("res://ragdoll.gd").new()
	doll.position = fighter.position
	add_child(doll)
	doll.build(fighter)
	if fighter.look in [Fighter.Gear.BRO,Fighter.Gear.SARM]:
		var sarm: bool = fighter.look == Fighter.Gear.SARM
		var centers = Fighter.Gear.SARM_CENTERS if sarm else Fighter.Gear.CENTERS
		for part in centers.size():
			var prop := Fighter.Gear.new()
			prop.style = fighter.look
			if sarm:
				prop.earbud = part==1
				if prop.earbud:
					prop.get_child(0).shape.radius = 3
			else:
				prop.piece = part
			prop.face = fighter.facing
			var offset: Vector2 = centers[part]*Vector2(prop.face,1)
			prop.position = fighter.position+(fighter.neck_position()+Vector2(0,-7)+offset).rotated(fighter.tumble)
			var kick: Vector2 = [Vector2(-120,-325),Vector2(160,-240),Vector2(-205,-125)][part]
			prop.linear_velocity = fighter.velocity*0.4+kick*Vector2(prop.face,1)
			prop.angular_velocity = [6,-11,15][part]*prop.face
			add_child(prop)
	elif fighter.look == Fighter.Gear.OLD_SCHOOL:
		var side: float = fighter.facing
		var at: Vector2 = fighter.global_position+(fighter.neck_position()+Vector2.UP*16).rotated(fighter.tumble)
		Fighter.Gear.Old.toss(doll,Fighter.Gear.Old.Part.HAIR,at,fighter.velocity*0.4+Vector2(-125*side,-300),-6*side,side)
		Fighter.Gear.Old.toss(doll,Fighter.Gear.Old.Part.BAND,at,fighter.velocity*0.4+Vector2(152*side,-205),11*side,side)
	elif fighter.look == Fighter.Gear.INFLUENCER:
		for phone in [false,true]:
			var prop := Fighter.Gear.new()
			prop.style = fighter.look
			prop.face = fighter.facing
			prop.phone = phone
			var offset := Vector2(18*prop.face,-34) if phone else Vector2(0,-67)
			prop.position = fighter.position+offset.rotated(fighter.tumble)
			prop.linear_velocity = fighter.velocity*0.4+Vector2(prop.face*(80 if phone else -115),-230 if phone else -310)
			prop.angular_velocity = (13 if phone else -8)*prop.face
			add_child(prop)
	elif fighter.look == Fighter.Gear.KING:
		preload("res://succession.gd").new().setup(doll,fighter)
	elif fighter.look == Fighter.Gear.SKIP:
		preload("res://skipper_legs.gd").new().setup(doll,fighter)
	elif fighter.look == Fighter.Gear.CUT:
		preload("res://cut_ghost.gd").new().setup(doll,fighter)
	elif fighter.look == Fighter.Gear.BULK:
		preload("res://bulk_spill.gd").new().setup(doll,fighter)
	elif fighter.look == Fighter.Gear.RAT:
		preload("res://rat_pack.gd").new().setup(doll,fighter)
	elif fighter.look == Fighter.Gear.NATURAL:
		var halo := Fighter.Gear.Natural.new()
		halo.position = fighter.neck_position()+Vector2.UP*8
		halo.z_index = 2
		halo.torso = doll.get_child(0)
		doll.add_child(halo)
	elif fighter.look == Fighter.Gear.EGO:
		for i in 3:
			var prop := Fighter.Gear.new()
			prop.style = fighter.look
			prop.ego_piece = i
			prop.position = fighter.position+(fighter.hip_position() if i else fighter.neck_position()+Vector2.UP*14)
			prop.linear_velocity = fighter.velocity*0.4+[Vector2(-145,-315),Vector2(105,-190),Vector2(210,-300)][i]
			prop.angular_velocity = [-8,10,-16][i]
			add_child(prop)
	elif fighter.look and fighter.look not in [Fighter.Gear.ADDICT,Fighter.Gear.POWER]:
		var hat := preload("res://accessory.gd").new()
		hat.style = fighter.look
		hat.position = fighter.position-Vector2(0,65)
		if fighter.look == Fighter.Gear.GOBLIN:
			hat.position = fighter.position+fighter.neck_position()+Vector2(-23*fighter.facing,-18)
		hat.linear_velocity = fighter.velocity*0.4+Vector2(-150*fighter.facing,-310)
		hat.angular_velocity = 9*fighter.facing
		add_child(hat)

func nugget_taken(holder):
	if holder.look==Fighter.Gear.KING:
		holder.king.reaction = Fighter.Gear.King.Act.BOW
		holder.king.remaining = 1.15
	for p in players:
		if p.look==Fighter.Gear.CUT and not p.dead:
			p.cut.notice(p.facing if holder==p else (1.0 if holder.position.x>=p.position.x else -1.0),1.35)
		if p.look==Fighter.Gear.BULK and not p.dead:
			p.bulk.hungry = 1.35
			p.bulk.gaze = p.facing if holder==p else (1.0 if holder.position.x>=p.position.x else -1.0)

func shaker_dropped(at: Vector2):
	for p in players:
		if p.look==Fighter.Gear.RAT and not p.dead:
			p.rat.sniff = 0.72
			p.rat.scent = 1.0 if at.x>=p.position.x else -1.0

func summon(p,kind):
	if p.dead or p.stun>0:
		return
	if p.item:
		p.item.hide()
		p.item.queue_free()
		p.item = null
	spawn_weapon(kind,p.position-Vector2(0,24)).take(p)

func _unhandled_key_input(event):
	if not practice:
		return
	if event.pressed and not event.echo:
		if event.keycode>=KEY_1 and event.keycode<=KEY_9:
			summon(players[1 if Input.is_key_pressed(KEY_Y) else 0],event.keycode-KEY_1)
		match event.keycode:
			KEY_P,KEY_M:
				if self==get_tree().current_scene:
					get_viewport().set_input_as_handled()
					get_tree().change_scene_to_file("res://match.tscn")
			KEY_R:
				if self==get_tree().current_scene:
					get_tree().reload_current_scene()
