extends Node2D

const Fighter = preload("res://fighter.gd")
const LEDGES = [Rect2(150,630,980,90),Rect2(0,0,24,630),Rect2(1256,0,24,630),
	Rect2(190,490,240,16),Rect2(850,490,240,16),Rect2(470,350,340,16),
	Rect2(40,215,230,16),Rect2(1010,215,230,16)]
var players := []
var previous := [0,0,0,0]
const COLORS = [Color("35f5cf"),Color("ff596f"),Color("ffd358"),Color("9fb5ff")]
const NAMES = ["MINT","CORAL","GOLD","IRIS"]
const MAPS = ["ROOFTOPS","SPLIT LEVEL","HIGH WIRE"]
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
var sfx := preload("res://weapon_audio.gd").new()
var actions := [[KEY_Q,KEY_T],[KEY_I,KEY_O]]
var combat_keys := [[KEY_F,KEY_G,KEY_E],[KEY_J,KEY_K,KEY_L]]
var controls := [[KEY_A,KEY_D,KEY_S,KEY_SPACE,KEY_SHIFT],[KEY_LEFT,KEY_RIGHT,KEY_DOWN,KEY_UP,KEY_ENTER]]

func _ready():
	add_child(sfx)
	var points := [Vector2(310,510),Vector2(970,510),Vector2(640,370)]
	var spawns := [Vector2(355,630),Vector2(925,630),Vector2(225,490),Vector2(1055,490)]
	if layout==1:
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
		var body := StaticBody2D.new()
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
	for i in seats:
		var fighter := Fighter.new()
		fighter.position = spawns[i]-Vector2(0,10 if practice else 0)
		fighter.facing = 1 if fighter.position.x<640 else -1
		fighter.ink = COLORS[i]
		fighter.collision_layer = 2
		fighter.collision_mask = 3
		players.append(fighter)
		add_child(fighter)
		if i>=2:
			controls.append([KEY_NONE,KEY_NONE,KEY_NONE,KEY_NONE,KEY_NONE])
			combat_keys.append([KEY_NONE,KEY_NONE,KEY_NONE])
			actions.append([KEY_NONE,KEY_NONE])

const NEUTRAL = [0.0,0,Vector2.ZERO]
var network_inputs := []
var names := NAMES.duplicate()
var colors := COLORS.duplicate()
signal effect(point: Vector2, radius: float, color: Color)

func read_input(index: int, i: int, local_count: int) -> Array:
	var pads := Input.get_connected_joypads()
	var keys = controls[i]
	var axis := float(Input.is_key_pressed(keys[1]))-float(Input.is_key_pressed(keys[0]))
	var down := Input.is_key_pressed(keys[2])
	var jump := Input.is_key_pressed(keys[3])
	var dash := Input.is_key_pressed(keys[4])
	var punch := Input.is_key_pressed(combat_keys[i][0])
	var kick := Input.is_key_pressed(combat_keys[i][1])
	var pickup := Input.is_key_pressed(combat_keys[i][2])
	var fire := Input.is_key_pressed(actions[i][0])
	var toss := Input.is_key_pressed(actions[i][1])
	var aim := Vector2.ZERO
	var p = players[index]
	if i==0:
		fire = fire or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		toss = toss or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			aim = get_global_mouse_position()-p.position+Vector2(0,32)
	else:
		# Down braces the launcher without forcing Coral to aim at the floor.
		var brace: bool = p.item!=null and p.item.kind==K.ROCKET
		aim = Vector2(axis,float(down and not brace)-float(jump))
	var slot := local_count-1 if i==0 else i-1
	if pads.size() > slot:
		var pad := pads[slot]
		var stick := Input.get_joy_axis(pad,JOY_AXIS_LEFT_X)
		if absf(stick)>0.2:
			axis = stick
		down = down or Input.get_joy_axis(pad,JOY_AXIS_LEFT_Y)>0.5
		jump = jump or Input.is_joy_button_pressed(pad,JOY_BUTTON_A)
		dash = dash or Input.is_joy_button_pressed(pad,JOY_BUTTON_X)
		punch = punch or Input.is_joy_button_pressed(pad,JOY_BUTTON_RIGHT_SHOULDER)
		kick = kick or Input.is_joy_button_pressed(pad,JOY_BUTTON_B)
		pickup = pickup or Input.is_joy_button_pressed(pad,JOY_BUTTON_Y)
		fire = fire or Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_RIGHT)>0.4
		toss = toss or Input.is_joy_button_pressed(pad,JOY_BUTTON_LEFT_SHOULDER)
		var right := Vector2(Input.get_joy_axis(pad,JOY_AXIS_RIGHT_X),Input.get_joy_axis(pad,JOY_AXIS_RIGHT_Y))
		if right.length()>0.3:
			aim = right
	var buttons := int(jump)+2*int(dash)+4*int(punch)+8*int(kick)+16*int(pickup)+32*int(fire)+64*int(toss)+128*int(down)
	return [axis,buttons,aim.normalized()]

func move_player(i: int, dt: float, frame: Array) -> int:
	var buttons: int = frame[1]
	var pressed := buttons & ~int(previous[i])
	previous[i] = buttons
	players[i].step(dt,frame[0],bool(buttons&128),bool(pressed&1),bool(pressed&2))
	return pressed

func _physics_process(dt):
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
		if pressed&16:
			pickup_nearest(p)
		if p.item and p.stun<=0:
			var w = p.item
			w.aim = snap_aim(frame[2],p.facing)
			w.sync_grip()
			if pressed&64:
				w.toss()
			elif (pressed&32) or (w.kind==K.MACHINE and frame[1]&32):
				w.fire()
	resolve()

func snap_aim(input: Vector2, facing: float) -> Vector2:
	if input.is_zero_approx():
		return Vector2(facing,0)
	return Vector2.from_angle(snappedf(input.angle(),PI/4))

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

func attack_with(w):
	sfx.play(sfx.FIRE[w.kind])
	if w.kind==K.SWORD:
		for p in players:
			var offset: Vector2 = p.position-w.holder.position
			if p!=w.holder and offset.length()<68 and offset.normalized().dot(w.aim)>0.2:
				sfx.play(&"clang")
				eliminate(p)
		return
	var spread := [0.0]
	if w.kind==K.SHOTGUN:
		spread = [-0.32,-0.16,0,0.16,0.32]
	elif w.kind==K.MACHINE:
		spread = [randf_range(-0.10,0.10)]
	for angle in spread:
		var shot := preload("res://shot.gd").new()
		add_child(shot)
		shots.append(shot)
		shot.launch(w,w.aim.rotated(angle))

func fade(node):
	var tween: Tween = node.create_tween()
	tween.tween_property(node,"modulate:a",0.0,0.23)
	tween.tween_callback(node.queue_free)

func ring(point,radius,color):
	effect.emit(point,radius,color)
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

func rocket_launch(point):
	ring(point,32,Color("ffcc64"))

func explode(point,rocket:=false):
	sfx.play(&"boom" if rocket else &"blast")
	var radius := 155 if rocket else 115
	ring(point,radius,Color.ORANGE_RED)
	ring(point,radius*0.73,Color.GOLD)
	if rocket:
		ring(point,65,Color("fff5bf"))
		for i in 16:
			var spark := Line2D.new()
			var ray := Vector2.from_angle(i*TAU/16)
			spark.points = PackedVector2Array([Vector2.ZERO,ray*(16+i%4*6)])
			spark.width = 3+i%3
			spark.default_color = Color("ffcb58") if i%2 else Color("fff4db")
			spark.position = point
			add_child(spark)
			spark.create_tween().tween_property(spark,"position",point+ray*(100+i%3*26),0.21).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			fade(spark)
	for p in players:
		var delta_pos: Vector2 = p.position-Vector2(0,32)-point
		if not p.dead and delta_pos.length()<=radius:
			if rocket:
				p.velocity = delta_pos.normalized()*480+Vector2.UP*300
			eliminate(p)

func empty_click(point):
	ring(point,14,Color.LIGHT_GRAY)
	sfx.play(&"empty")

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
		var point: Vector2 = attacker.position + Vector2(30*attacker.facing,-23 if attacker.low else -38)
		for target in players:
			if target == attacker or target.dead or target.protection > 0:
				continue
			var bounds := Rect2(target.position-Vector2(13,target.collider.shape.size.y),target.collider.shape.size)
			if bounds.intersects(Rect2(point-Vector2(17,10),Vector2(34,20))):
				hits.append([target,kind,attacker.facing])
	for hit in hits:
		hit[0].receive(hit[1],hit[2])

func eliminate(fighter):
	if fighter.dead:
		return
	if fighter.item:
		fighter.item.release(fighter.facing)
	fighter.dead = true
	fighter.hide()
	fighter.collision_layer = 0
	fighter.collision_mask = 0
	var doll := preload("res://ragdoll.gd").new()
	doll.position = fighter.position
	add_child(doll)
	doll.build(fighter)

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
		if event.keycode>=KEY_1 and event.keycode<=KEY_8:
			summon(players[1 if Input.is_key_pressed(KEY_Y) else 0],event.keycode-KEY_1)
		match event.keycode:
			KEY_P,KEY_M:
				if self==get_tree().current_scene:
					get_viewport().set_input_as_handled()
					get_tree().change_scene_to_file("res://match.tscn")
			KEY_R:
				if self==get_tree().current_scene:
					get_tree().reload_current_scene()
			KEY_9: eliminate(players[0])
			KEY_0: eliminate(players[1])

func _draw():
	# Dusk skyline behind the training roof.
	for y in range(0,720,2):
		draw_rect(Rect2(0,y,1280,2),Color("101333").lerp(Color("ad5387"),y/720.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 73
	for i in 125:
		draw_circle(Vector2(rng.randf()*1280,rng.randf()*370),rng.randf()*1.5,Color("ffffff77"))
	for r in [158,134,112,93]:
		draw_circle(Vector2(640,210),r,Color("ffb68113") if r>93 else Color("ffbc88"))
	for layer in 3:
		for x in range(0,1280,54):
			var top := rng.randi_range(290,505)+layer*70
			var c := [Color("583463"),Color("342751"),Color("201d42")][layer] as Color
			draw_rect(Rect2(x,top,55,720-top),c)
			draw_line(Vector2(x+21,top),Vector2(x+21,top-34),c,3)
			for y in range(top+12,630,15):
				for j in 3:
					if rng.randf()<0.3:
						draw_rect(Rect2(x+8+j*14,y,7,4),Color("ffc69155"))
	for rect in ledges:
		draw_rect(rect,Color("101228"))
		if rect.size.x>30:
			draw_rect(Rect2(rect.position,Vector2(rect.size.x,4)),Color("a7bffc") if rect.size.y==16 else Color("efe2ff"))
			for x in range(rect.position.x+9,rect.end.x-5,24):
				draw_line(Vector2(x,rect.position.y+7),Vector2(x-4,rect.position.y+12),Color("504876"),3)
