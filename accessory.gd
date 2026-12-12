extends RigidBody2D

# Selectable indices travel with seat profiles. The conversion tam is never selectable.
enum { CLASSIC, BRO, TREN, SARM, EGO, PRE, INFLUENCER, OLD_SCHOOL, POWER,
	NATURAL, RAT, BULK, CUT, SKIPPER, PROTEIN, SPOTTER, RASTA_TAM }
const NAMES = ["Classic", "Gym Bro", "Tren Goblin", "SARM Goblin", "Ego Lifter",
	"Pre-Workout Addict", "Influencer", "Old School", "Powerlifter", "The Natural",
	"Gym Rat", "The Bulk", "Cutting Phase", "Leg Day Skipper", "Protein King", "The Spotter"]
const DARK := Color("17132e")
const HAIR := Color("5b2b2a")
const GOLD := Color("ffc53b")
const RED := Color("ff345e")
const ICE := Color("6cf8ff")
const WHITE := Color("fff7e6")
const PINK := Color("ff90b8")
# Each physical prop has its own pivot, size and launch arc. Facial expressions
# and effects are never turned into separate objects.
enum Part { CAP, HEADSET, CHAIN, CURLS, BUD, BANDANA, BELT, PINK_SHADES, PHONE,
	SWEATBAND, AVIATORS, HALO, DRUMSTICK, STRIPES, TUB, TAM }
const LOOSE = {
	BRO: [Part.CAP, Part.HEADSET, Part.CHAIN],
	SARM: [Part.CURLS, Part.BUD],
	EGO: [Part.BANDANA, Part.BELT],
	INFLUENCER: [Part.PINK_SHADES, Part.PHONE],
	OLD_SCHOOL: [Part.SWEATBAND, Part.AVIATORS],
	NATURAL: [Part.HALO], BULK: [Part.DRUMSTICK], SKIPPER: [Part.STRIPES],
	PROTEIN: [Part.TUB], RASTA_TAM: [Part.TAM]
}
const PIVOTS = {
	Part.CAP: Vector2(-4,-10), Part.HEADSET: Vector2(-4,-7), Part.CHAIN: Vector2(0,14),
	Part.CURLS: Vector2(0,-12), Part.BUD: Vector2(-9,2), Part.BANDANA: Vector2(-4,-6),
	Part.BELT: Vector2.ZERO, Part.PINK_SHADES: Vector2(2,-1), Part.PHONE: Vector2(22,-3),
	Part.SWEATBAND: Vector2(-1,-8), Part.AVIATORS: Vector2(2,-1), Part.HALO: Vector2(0,-19),
	Part.DRUMSTICK: Vector2(13,7), Part.STRIPES: Vector2(0,-8),
	Part.TUB: Vector2(0,-14), Part.TAM: Vector2(-4,-14)
}
var part: Part
var facing := 1.0
var time := 0.0

func launch(fighter, piece: Part, index: int):
	part = piece
	facing = fighter.facing
	collision_layer = 0
	collision_mask = 1
	var hit := CollisionShape2D.new()
	hit.shape = CircleShape2D.new()
	hit.shape.radius = 3 if part == Part.BUD else (10 if part in [Part.TAM,Part.TUB] else 6)
	add_child(hit)
	var anchor: Vector2 = fighter.neck_position()+Vector2(0,-7)
	if part == Part.BELT:
		anchor = fighter.hip_position()+Vector2(0,-3)
	position = fighter.position+(anchor+PIVOTS[part]*Vector2(facing,1)).rotated(fighter.tumble)
	rotation = fighter.tumble
	var kick: Vector2 = [Vector2(-115,-315),Vector2(170,-215),Vector2(-205,-125)][index]
	linear_velocity = fighter.velocity.limit_length(420)*0.4+kick*Vector2(facing,1)
	angular_velocity = [6,-11,15][index]*facing
	if part == Part.BUD:
		physics_material_override = PhysicsMaterial.new()
		physics_material_override.bounce = 0.45

func _process(dt):
	time += dt
	if position.y > 960:
		queue_free()
	elif part == Part.TUB and time < 0.6:
		queue_redraw()

func _draw():
	var mirror := Vector2(facing,1)
	draw_set_transform(-PIVOTS[part]*mirror,0,mirror)
	paint_piece(self,part)
	if part == Part.TUB:
		powder(self,time)

static func dot(c, x, y, radius, col):
	c.draw_circle(Vector2(x,y),radius,col,true,-1,true)

static func bar(c, x, y, u, v, width, col):
	c.draw_line(Vector2(x,y),Vector2(u,v),col,width,true)

static func path(c, points, width, col):
	c.draw_polyline(PackedVector2Array(points),col,width,true)

static func patch(c,coords,fill,edge:=DARK,width:=1.4):
	var points := PackedVector2Array()
	for i in range(0,coords.size(),2):
		points.append(Vector2(coords[i],coords[i+1]))
	c.draw_colored_polygon(points,fill)
	points.append(points[0])
	c.draw_polyline(points,edge,width,true)

# Lettering stays upright when the fighter turns and sharp when enlarged.
static func lettering(c, lines, width, color):
	var direction: float = c.facing
	for line in lines:
		var points := PackedVector2Array()
		for i in range(0,line.size(),2):
			points.append(Vector2(direction*line[i],line[i+1]))
		c.draw_polyline(points,color,width,true)

static func shades(c, rim):
	bar(c,-10,-3,12,-2,3.5,DARK)
	bar(c,-10,-3,12,-2,1.5,rim)
	for x in [-0.5,9]:
		patch(c,[x-4.9,-4,x+4.4,-4,x+3.6,1,x+1,3.3,x-2,3,x-4,1],Color("252445"),rim,1.4)
		bar(c,x-3,-0.6,x-0.8,-3,1.5,ICE)

static func belt(c, point):
	var y: float = point.y
	patch(c,[-12,y-6, -2,y-4, 12,y-5, 12,y+5, -2,y+6, -12,y+5],Color("863327"))
	bar(c,-11,y-4,-2,y-2.8,1.2,Color("ff9762"))
	bar(c,-10,y+3,-2,y+3.5,1.2,HAIR)
	for x in [-9,-5]:
		dot(c,x,y,1.6,GOLD)
		dot(c,x,y,0.85,DARK)
	patch(c,[-2,y-4, 0,y-6, 8,y-6, 11,y-3, 11,y+3, 8,y+6, 0,y+6, -2,y+4],GOLD)
	dot(c,4.5,y,4,DARK)
	bar(c,2,y,7,y,1.3,WHITE)
	for x in [2,7]:
		bar(c,x,y-2,x,y+2,1.6,GOLD)

static func tail_points(t: float) -> PackedVector2Array:
	var points := PackedVector2Array([Vector2.ZERO])
	for i in range(1,13):
		var a := i*0.25
		points.append(Vector2(-i*2.5,8*sin(a*1.6)+sin(t*6-a)*i*0.65))
	return points

static func powder(c,t: float):
	if t < 0 or t > 0.55:
		return
	for i in 12:
		var speed := Vector2.from_angle(PI+i*PI/11)*(28+i%4*17)
		var point := Vector2(0,-12)+speed*t+Vector2(0,175*t*t)
		c.draw_circle(point,1+i%3,Color(WHITE,1-t/0.55),true,-1,true)

static func paint(c,id,tint: Color,t: float,halo := 1.0,flash := 0.0):
	paint_attached(c,id,tint,t)
	for piece in LOOSE.get(id,[]):
		if piece != Part.BELT:
			paint_piece(c,piece,t,halo,flash)
	match id:
		EGO:
			path(c,[Vector2(-1,-4),Vector2(5,-2.8),Vector2(11,-4)],1.8,DARK)
		SKIPPER:
			patch(c,[-13,-3,-10,3,-11,6,-14,7,-16,4],ICE)
			dot(c,-14,4,1,WHITE)
			bar(c,2,5,8,4,1.7,DARK)
		RAT:
			c.draw_rect(Rect2(6,5,5,5),WHITE)
			bar(c,8.5,7,8.5,10,0.8,DARK)
			dot(c,5,4,3.4,tint.lightened(0.65))
			dot(c,10,4,3.3,tint.lightened(0.65))
			dot(c,11,2.5,3.3,DARK)
			dot(c,11,2.5,2.4,PINK)
			for y in [-1,1]:
				bar(c,4,4,-8,5+y*3,1.1,DARK)
				bar(c,14,4,20,4+y*3,1.2,DARK)
		PRE:
			for x in [1,9]:
				dot(c,x,-1,5.1,DARK)
				dot(c,x,-1,4,WHITE)
				dot(c,x+sin(t*39+x),-1,1.75,DARK)
			for i in 7:
				dot(c,i*1.8-2,5+i%2,2.5,WHITE)
			bar(c,1,5,8,5,2,DARK)
			dot(c,5,9,1.6,WHITE)
			dot(c,-5,3,1.1,WHITE)
			patch(c,[-15,-16,-8,-16,-11,-11,-7,-11,-15,-3,-13,-9,-17,-9],Color("e1ff4f"))
			bar(c,7,-9,9,-15,2,GOLD)
			bar(c,10,-7,15,-11,2,GOLD)
		CUT:
			for x in [1,8]:
				c.draw_arc(Vector2(x,-1),3,0,PI,12,Color("52275e"),3,true)
				bar(c,x-2,-3,x+2,-4,1.8,DARK)
			path(c,[Vector2(-8,0),Vector2(-4,4),Vector2(-6,7)],2,tint.darkened(0.55))
			c.draw_arc(Vector2(4,9),3,PI,TAU,8,DARK,1.8,true)
			var tear := 5+fmod(t*4,6)
			dot(c,10,tear,2.7,Color("358cfa"))
			dot(c,10,tear-0.7,2,ICE)
			dot(c,9.5,tear-1,0.9,WHITE)
			lettering(c,[[-7,-14,-2,-14,-7,-10,-2,-10]],1.7,WHITE)
			lettering(c,[[-1,-22,6,-22,-1,-16,6,-16]],1.8,ICE)
		TREN:
			var pulse := 0.6+0.4*sin(t*7)
			for s in [-1,1]:
				patch(c,[s*6,-9,s*13,-16,s*12,-6,s*9,-3],Color("ab1b40"))
				bar(c,s*9,-9,s*12,-13,1.8,Color("ff835c"))
			for x in [2,8]:
				dot(c,x,-1,7,Color(RED,0.28+pulse*0.18))
				dot(c,x,-1,4.4,Color("ae0a38"))
				dot(c,x,-1,3.1,Color("ff4a26"))
				dot(c,x,-1,1.8,Color("fff6a4"))
			path(c,[Vector2(-2,-6),Vector2(5,-3),Vector2(12,-6)],2.8,DARK)
			path(c,[Vector2(-10,-2),Vector2(-6,-5),Vector2(-7,-9),Vector2(-3,-12)],1.5+pulse,RED)
			bar(c,-7,-5,-3,-3,1.8,RED)
			patch(c,[0,5,10,4,8,7,3,8],WHITE)

# Hair, beards and ears that stay with the ragdoll's head.
static func paint_attached(c,id,tint: Color,t: float):
	match id:
		INFLUENCER:
			for s in [-1,1]:
				patch(c,[0,-6,0,-13,s*5,-17,s*12,-16,s*15,-8,s*11,-2,s*8,-8,s*4,-11],Color("ffb530"))
				path(c,[Vector2(s*2,-12),Vector2(s*6,-15),Vector2(s*11,-14),Vector2(s*12,-9)],2.2,Color("fff1a1"))
		OLD_SCHOOL:
			patch(c,[-9,15,-14,12,-19,14,-17,7,-20,8,-16,-1,-15,-11,-10,-18,-4,-17,1,-21,4,-17,10,-17,14,-12,11,-7,-8,-4],HAIR)
			path(c,[Vector2(-14,9),Vector2(-11,1),Vector2(-12,-10),Vector2(-7,-15),Vector2(-1,-14),Vector2(3,-16)],2.3,Color("ac5631"))
			bar(c,-15,5,-12,-3,1.4,Color("d98042"))
			path(c,[Vector2(-3,8),Vector2(0,6),Vector2(4,5),Vector2(9,6),Vector2(11,8)],3.5,HAIR)
		NATURAL:
			for s in [-1,1]:
				patch(c,[s*10,8,s*20,3,s*18,9,s*15,10,s*17,12,s*11,14],WHITE,Color("b38432"),1.1)
		POWER:
			patch(c,[-11,-3,-5,3,12,2,11,14,8,13,6,20,3,17,0,20,-7,14,-10,7],HAIR)
			for x in [-6,-2,2,6]:
				bar(c,x,8,x+2,13+cos(x)*2,1.6,Color("a45636"))
			bar(c,1,7,8,7,2.4,DARK)
			path(c,[Vector2(-3,6),Vector2(3,4),Vector2(7,4),Vector2(11,6)],2.2,Color("d47a40"))
		RAT:
			for x in [-9,7]:
				dot(c,x,-10,7.7,DARK)
				dot(c,x,-10,6,tint)
				dot(c,x,-10,4.3,Color("ae4881"))
				dot(c,x,-9,3.4,PINK)
		SPOTTER:
			for s in [-1,1]:
				var y := -22+2*sin(5*t)
				for w in [9,6]:
					var col: Color = DARK if w==9 else tint.darkened(0.22)
					path(c,[Vector2(s*4,-8),Vector2(s*19,-10),Vector2(s*16,y)],w,col)
					dot(c,s*19,-10,w*0.5,col)
					dot(c,s*10,-12,w*0.65,col)
					dot(c,s*16,y,w*0.56,col)
				dot(c,s*10,-12,4.5,tint)
				dot(c,s*16,y-0.4,3.7,tint)
				bar(c,s*13,y+4,s*21,y+4,2,DARK)
				bar(c,s*13,y+5,s*21,y+5,1.5,ICE)

static func paint_piece(c,piece,t := 0.0,halo := 1.0,flash := 0.0):
	match piece:
		Part.TAM:
			# Slouch the crown toward the back, leaving both eyes clear.
			var crown := Vector2(-4,-15)
			c.draw_circle(crown,13,DARK,true,-1,true)
			c.draw_circle(crown,11,Color("eb3843"),true,-1,true)
			for i in 2:
				var y := -16+i*4
				var band := PackedVector2Array([Vector2(-15,y+2),Vector2(-9,y),Vector2(-1,y-1),Vector2(7+i,y+2)])
				c.draw_polyline(band,Color("ffd74b") if i==0 else Color("19ba61"),5,true)
			c.draw_line(Vector2(-13,-6),Vector2(11,-7),DARK,5,true)
			for x in range(-11,11,4):
				c.draw_line(Vector2(x,-8),Vector2(x-1,-5),Color("454055"),1,true)
			bar(c,-15,-9,10,-10,1.3,Color("86ea71"))
		Part.CAP:
			patch(c,[-12,-5,-11,-13,-6,-17,2,-18,9,-14,12,-6],Color("5232b4"))
			patch(c,[-21,-8, -8,-10, 11,-9, 12,-5, -12,-5, -21,-6],RED)
		Part.HEADSET:
			c.draw_arc(Vector2(-1,-6),11,PI,TAU-0.64,24,DARK,5,true)
			c.draw_arc(Vector2(-1,-6),11,PI,TAU-0.64,24,ICE,2.1,true)
			dot(c,-9,0,7.5,DARK)
			dot(c,-9,0,5.6,Color("434273"))
			dot(c,-9,0,4.2,ICE)
			dot(c,-9,0,2.8,DARK)
		Part.CHAIN:
			for i in 9:
				var y := 8+6*sin(i*PI/8)
				dot(c,i*2-8,y,1.75,Color("aa530e"))
				dot(c,i*2-8,y-0.6,1.4,GOLD)
			patch(c,[-4,16,0,13,4,16,0,21],GOLD)
			dot(c,0,16.5,1.6,WHITE)
		Part.CURLS:
			var curls := [Vector2(-10,-9),Vector2(-7,-15),Vector2(-1,-17),Vector2(6,-16),Vector2(11,-11),Vector2(-3,-10),Vector2(4,-10)]
			for curl in curls:
				c.draw_circle(curl,6,DARK,true,-1,true)
			for curl in curls:
				c.draw_circle(curl,4.6,HAIR,true,-1,true)
				c.draw_arc(curl,3.1,3.1,5.25,10,Color("c4703b"),1.6,true)
				c.draw_arc(curl,4,0.4,2.9,10,Color("3b2030"),1.6,true)
		Part.BUD:
			dot(c,-9,0,4,DARK)
			dot(c,-9,0,2.9,WHITE)
			bar(c,-10,0,-10,7,3,WHITE)
			dot(c,-8,-0.5,1,DARK)
		Part.BANDANA:
			patch(c,[-11,-6,-19,-10,-16,-4,-22,2,-12,0,-8,-3],RED)
			patch(c,[-12,-11,11,-10,12,-4,-12,-5],Color("b71942"))
			bar(c,-11,-9,10,-8,2,RED)
			for x in [-5,-1,3]:
				bar(c,x,-6,x+2,-9,1.6,WHITE)
		Part.BELT:
			belt(c,Vector2.ZERO)
		Part.PINK_SHADES:
			shades(c,PINK)
		Part.PHONE:
			bar(c,10,19,26,-6,4,DARK)
			bar(c,10,19,26,-6,1.7,WHITE)
			bar(c,10,19,14,13,3,PINK)
			patch(c,[20,-14,22,-17,30,-17,32,-15,32,1,30,3,22,3,20,1],Color("da419f"))
			c.draw_rect(Rect2(21.3,-15,8.5,15),PINK)
			dot(c,24,-12,2.6,DARK)
			dot(c,23.5,-12.5,1,ICE)
			dot(c,28.5,-13,1,WHITE)
			dot(c,26,-5,2.2,WHITE)
			if flash > 0:
				dot(c,26,-10,21,Color(WHITE,0.32*flash))
				for i in 8:
					var v := Vector2.from_angle(i*PI/4)*flash*18
					c.draw_line(Vector2(26,-10),Vector2(26,-10)+v,WHITE,2*flash,true)
		Part.SWEATBAND:
			patch(c,[-14,-11,12,-10,12,-5,-14,-5],RED)
			bar(c,-12,-8,11,-7.5,1.65,WHITE)
		Part.AVIATORS:
			shades(c,GOLD)
		Part.HALO:
			var ring := PackedVector2Array()
			for i in 33:
				ring.append(Vector2(13*cos(i*TAU/32),-19+sin(t*3)*1.5+4*sin(i*TAU/32)))
			c.draw_polyline(ring,Color(GOLD,0.26*halo),9,true)
			c.draw_polyline(ring,Color(GOLD,halo),4,true)
			c.draw_polyline(ring,Color(WHITE,halo),1.6,true)
		Part.DRUMSTICK:
			bar(c,6,5,23,11,5,DARK)
			bar(c,6,5,23,11,3,WHITE)
			dot(c,23,10,2.6,WHITE)
			dot(c,22,13,2.6,WHITE)
			patch(c,[4,4,7,0,13,0,18,6,18,11,13,15,7,13,4,10],Color("a7461d"))
			dot(c,11,6,5.6,Color("e17422"))
			c.draw_arc(Vector2(11,6),4,3.1,5.2,9,GOLD,2,true)
			for x in [10,14]:
				dot(c,x,x-5,1.1,Color("9d3918"))
		Part.STRIPES:
			patch(c,[-12,-12,9,-11,12,-9,11,-4,-12,-5],DARK)
			for x in [-8,-3,2]:
				bar(c,x,-6,x+3,-10,2.5,Color("ffed45"))
		Part.TUB:
			patch(c,[-14,-21,-11,-25,11,-25,14,-21,14,-8,10,-4,-10,-4,-14,-8],Color("462088"))
			c.draw_rect(Rect2(-10,-22,18,15),Color("7e40d5"))
			bar(c,-15,-6,15,-6,6,DARK)
			bar(c,-14,-6,14,-6,2,ICE)
			for x in [-11,-7,7,11]:
				bar(c,x,-8,x,-4,1.2,Color("6d78ac"))
			c.draw_rect(Rect2(-13,-19,26,10),Color("2d1959"))
			lettering(c,[
				[-11,-17,-10,-11,-8,-14,-7,-11,-6,-17],
				[-4,-17,-4,-11],[-4,-14,0,-14],[0,-17,0,-11],
				[6,-17,2,-17,2,-11,6,-11],[2,-14,5,-14],
				[7,-17,9,-14,11,-17],[9,-14,9,-11]
			],1.35,WHITE)
