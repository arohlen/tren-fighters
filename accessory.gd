extends RigidBody2D

var style := 0
const BRO := 1
const GOBLIN := 2
const SARM := 3
const EGO := 4
const ADDICT := 5
const INFLUENCER := 6
const OLD_SCHOOL := 7
const POWER := 8
const Power = preload("res://powerlifter.gd")
const Old = preload("res://old_school.gd")
const Creator = preload("res://influencer.gd")
var phone := false
var shutter := 0.0
const Addict = preload("res://pre_addict.gd")
const Ego = preload("res://ego.gd")
var ego_piece := 0
var unravel := 0.0

func _process(dt):
	if shutter>0:
		shutter = maxf(0,shutter-dt)
		queue_redraw()
	if style==EGO and ego_piece==1 and unravel<1:
		unravel = minf(1,unravel+dt*3)
		queue_redraw()
const SARM_CENTERS := [Vector2(0,-13),Vector2(-10,3)]
const CURLS := [Vector2(-10,-9),Vector2(-7,-15),Vector2(-1,-17),Vector2(6,-16),Vector2(11,-11),Vector2(-3,-10),Vector2(4,-10)]
var earbud := false
var bounces := 0

func _ready():
	if style==INFLUENCER and phone:
		contact_monitor = true
		max_contacts_reported = 2
		body_entered.connect(func(_body): shutter = 0.17,CONNECT_ONE_SHOT)
	if style != SARM:
		return
	var material := PhysicsMaterial.new()
	material.bounce = 0.45 if earbud else 0.68
	physics_material_override = material
	if not earbud:
		contact_monitor = true
		max_contacts_reported = 4
		body_entered.connect(func(_body):
			bounces += 1
			if bounces == 2:
				material.set_deferred("bounce",0.0))
const GoblinArt = preload("res://goblin.gd")

enum Piece { CAP, PHONES, CHAIN }
const CENTERS := [Vector2(-4,-11),Vector2(-6,-6),Vector2(0,18)]
var piece := Piece.CAP
var face := 1.0
const NATURAL := 9
const Natural = preload("res://natural.gd")
const RAT := 10
const Rat = preload("res://gym_rat.gd")
const BULK := 11
const Bulk = preload("res://bulk.gd")
const CUT := 12
const Cut = preload("res://cutting.gd")
const SKIP := 13
const Skip = preload("res://skipper.gd")
const KING := 14
const King = preload("res://protein_king.gd")
const RASTA_TAM := 15

func _init():
	collision_layer = 0
	collision_mask = 1
	var hit := CollisionShape2D.new()
	hit.shape = CircleShape2D.new()
	hit.shape.radius = 6
	add_child(hit)

func _draw():
	if style==INFLUENCER:
		if phone:
			Creator.phone(self,Vector2.ZERO,shutter/0.17)
		else:
			draw_set_transform(Vector2(0,12),0,Vector2(face,1))
			Creator.cap(self)
		return
	if style==EGO:
		if ego_piece==1:
			Ego.strap(self,unravel)
		elif ego_piece==2:
			Ego.buckle(self,Vector2.ZERO,1.0)
		else:
			draw_set_transform(Vector2(0,7))
			Ego.band(self,1.0,0.0)
		return
	if style == SARM:
		var mirror := Vector2(face,1)
		draw_set_transform(-SARM_CENTERS[int(earbud)]*mirror,0,mirror)
		draw_sarm(self,1.0,earbud)
		return
	if style == GOBLIN:
		draw_set_transform(Vector2(0,11))
		GoblinArt.prop(self,1.0,0.0)
		return
	if style == BRO:
		var mirror := Vector2(face,1)
		draw_set_transform(-CENTERS[piece]*mirror,0,mirror)
		if piece == Piece.CHAIN:
			draw_set_transform(Vector2(0,-11))
			draw_chain(self,1.0,Vector2.ZERO)
		else:
			draw_piece(self,piece,1.0)
		return
	draw_set_transform(Vector2(0,9))
	paint(self,style)

static func expression(c,id: int,cinch := 0.0,glance := Vector2.ZERO,s := 1.0,blink := false):
	const INK := Color("201830")
	var shift := 6*smoothstep(0.94,1.11,cinch+0.12) if id==EGO else 0.0
	for x in [2,7]:
		var eye := Vector2(x-shift,-1)+glance
		if not blink:
			var pupil := eye+Vector2(0.48-0.15*shift+minf(0,glance.x)*0.1,0.28)
			c.draw_circle(pupil*s,(0.89 if id==EGO else 1.15)*s,INK,true,-1,true)
			c.draw_circle((pupil-Vector2(0.28,0.38))*s,0.36*s,Color.WHITE,true,-1,true)
		var angle := (1.0 if x==2 else -1.0)*(0.94 if id==EGO else 0.46)
		var brow := eye+Vector2(0,-2.1 if id==EGO else -3.2)
		if id==SARM:
			brow.y += 0.8
		c.draw_line((brow-Vector2(2,angle))*s,(brow+Vector2(2,angle))*s,INK,1.3*s,true)
	if id==EGO:
		c.draw_ellipse(Vector2(4,4)*s,3.8*s,2.1*s,INK,true,-1,true)
		c.draw_line(Vector2(1.4,3.8)*s,Vector2(6.6,3.8)*s,Color.WHITE,1.55*s,true)
	elif id==BRO:
		c.draw_arc(Vector2(4,2)*s,4*s,0.32,2.28,12,INK,1.5*s,true)
	else:
		var turn := minf(0,glance.x)*0.8
		c.draw_line(Vector2(3+turn,5)*s,Vector2(7+turn,4.4)*s,INK,1.55*s,true)

static func draw_sarm(c,s: float,bud: bool,t := 0.0,bounce := 0.0,sway := 0.0,shock := 0.0):
	const DARK := Color("191529")
	if bud:
		var ear := Vector2(-10,0.3)*s
		var tip := Vector2(-10.7,6.6)*s
		var stem := PackedVector2Array([ear,ear+Vector2(-1.6,2.4)*s,tip])
		for outline in [true,false]:
			var col := DARK if outline else Color.WHITE
			c.draw_polyline(stem,col,(4.5 if outline else 2.6)*s,true)
			c.draw_circle(tip,(2.25 if outline else 1.3)*s,col,true,-1,true)
			c.draw_ellipse(ear,(4.1 if outline else 3.1)*s,(3.55 if outline else 2.6)*s,col,true,-1,true)
		c.draw_ellipse(ear+Vector2(1.25,0)*s,0.82*s,1.52*s,DARK,true,-1,true)
		c.draw_circle(ear-Vector2(1.2,0.8)*s,0.55*s,DARK,true,-1,true)
		c.draw_line(tip-Vector2(1,0)*s,tip+Vector2(1,0)*s,Color("d59832"),s,true)
		c.draw_arc(ear,2.4*s,1.3,2.9,8,Color("9fbadc"),s,true)
		return
	var centers := PackedVector2Array()
	for curl in CURLS:
		var weight: float = -curl.y/17.0
		var drift := Vector2(sway*weight,bounce*weight+0.52*sin(t*4+curl.x*0.2))
		drift += Vector2.from_angle(t*46+curl.x*2)*shock*2.7
		var p: Vector2 = (curl+drift)*s
		centers.append(p)
		c.draw_circle(p,6*s,DARK,true,-1,true)
	for p in centers:
		c.draw_circle(p,4.8*s,Color("603129"),true,-1,true)
		c.draw_arc(p,3.1*s,3.1,5.25,10,Color("c4703b"),1.55*s,true)
		c.draw_arc(p,4*s,0.4,2.9,10,Color("3b2030"),1.5*s,true)

static func draw_piece(c,part,s: float):
	const EDGE := Color("181332")
	const CYAN := Color("51efff")
	var zoom := Transform2D.IDENTITY.scaled(Vector2.ONE*s)
	match part:
		Piece.CAP:
			var crown := PackedVector2Array([Vector2(-13,-6),Vector2(-13,-13),Vector2(-8,-18),Vector2(1,-19),Vector2(9,-16),Vector2(13,-9),Vector2(13,-6),Vector2(-13,-6)])
			c.draw_colored_polygon(zoom*crown,Color("fb365b"))
			c.draw_polyline(zoom*crown,EDGE,1.6*s,true)
			var seam := PackedVector2Array([Vector2(-6,-7),Vector2(-5,-12),Vector2(-1,-18)])
			c.draw_polyline(zoom*seam,Color("b51e49"),1.15*s,true)
			for x in [-7,4]:
				c.draw_circle(Vector2(x,-12)*s,0.82*s,EDGE,true,-1,true)
			var brim := PackedVector2Array([Vector2(-12,-10),Vector2(-25,-8),Vector2(-27,-5),Vector2(-10,-5),Vector2(-12,-10)])
			c.draw_colored_polygon(zoom*brim,Color("ff4262"))
			c.draw_polyline(zoom*brim,EDGE,1.6*s,true)
			c.draw_line(Vector2(3,-7)*s,Vector2(13,-7)*s,EDGE,3*s,true)
			for x in [6,9]:
				c.draw_circle(Vector2(x,-7)*s,0.7*s,Color.WHITE,true,-1,true)
		Piece.PHONES:
			var band := Vector2(-1,-6)*s
			c.draw_arc(band,13*s,PI,TAU-0.58,32,EDGE,5*s,true)
			c.draw_arc(band,13*s,PI,TAU-0.58,32,CYAN,1.7*s,true)
			c.draw_line(Vector2(-14,-7)*s,Vector2(-11,1)*s,EDGE,5*s,true)
			var cup := Vector2(-10,0)*s
			c.draw_circle(cup,8*s,EDGE,true,-1,true)
			c.draw_circle(cup,5.7*s,CYAN,true,-1,true)
			c.draw_circle(cup,4*s,EDGE,true,-1,true)
			var bolt := PackedVector2Array([Vector2(1,-2.8),Vector2(-1,0),Vector2(1,0),Vector2(-1,2.8)])
			c.draw_polyline(Transform2D(0.0,cup)*(zoom*bolt),CYAN,1.2*s,true)

static func draw_chain(c,s: float,motion: Vector2):
	const EDGE := Color("181332")
	const GOLD := Color("ffbf24")
	var angle := -motion.x*0.058
	var clasp := Vector2(motion.x*0.72,12+motion.y-motion.x*motion.x*0.047)
	var plate := (clasp+Vector2.DOWN.rotated(angle)*6)*s
	for side in [-1,1]:
		var start := Vector2(side*6,-1)
		# The inside strand hangs slack while the outside strand pulls straight.
		var slack := clampf(16-start.distance_to(clasp),0,9)
		var bend := start.lerp(clasp,0.5)+Vector2(side*slack*0.68,slack*0.65)
		var links := PackedVector2Array()
		for i in 7:
			var t := i/6.0
			links.append(start.lerp(bend,t).lerp(bend.lerp(clasp,t),t)*s)
		c.draw_polyline(links,EDGE,4*s,true)
		c.draw_polyline(links,Color("be7815"),2*s,true)
		for i in 6:
			c.draw_circle(links[i],1.55*s,GOLD if i%2==0 else Color("ffe28a"),true,-1,true)
	c.draw_circle(plate,6.6*s,EDGE,true,-1,true)
	c.draw_circle(plate,5.5*s,GOLD,true,-1,true)
	c.draw_circle(plate,1.65*s,EDGE,true,-1,true)
	for i in 3:
		var a := i*TAU/3+angle
		c.draw_arc(plate,3.8*s,a,a+1.15,10,Color("995018"),1.3*s,true)
	c.draw_circle(clasp*s,1.8*s,Color("ffe28a"),true,-1,true)

static func paint(c,id):
	var dark := Color("191529")

	match id:
		RASTA_TAM:
			# Slouch the crown toward the back, leaving both eyes clear.
			var crown := Vector2(-4,-15)
			c.draw_circle(crown,13,dark,true,-1,true)
			c.draw_circle(crown,11,Color("eb3843"),true,-1,true)
			for i in 2:
				var y := -16+i*4
				var band := PackedVector2Array([Vector2(-15,y+2),Vector2(-9,y),Vector2(-1,y-1),Vector2(7+i,y+2)])
				c.draw_polyline(band,Color("ffd74b") if i==0 else Color("19ba61"),5,true)
			c.draw_line(Vector2(-13,-6),Vector2(11,-7),dark,5,true)
			for x in range(-11,11,4):
				c.draw_line(Vector2(x,-8),Vector2(x-1,-5),Color("454055"),1,true)
