extends Node2D

var bodies := []
var elapsed := 0.0
var collapse := -1.0
var gone := false
@onready var arena = get_parent()

func advance(dt):
	if arena.practice or not arena.hazards:
		return
	elapsed += dt
	if arena.beach:
		arena.beach.advance(dt)
	if collapse>=0:
		collapse += dt
		gone = collapse>=0.85
	sync()

func sync():
	if arena.layout==1:
		var t := elapsed if arena.hazards else 0.0
		bodies[5].position.y = 375+78*sin(t*1.6)
		bodies[0].constant_linear_velocity.x = 85*sin(t*1.25)
	elif arena.layout in [2,3]:
		bodies[4 if arena.layout==2 else 8].collision_layer = 0 if gone else 1
	queue_redraw()

func blast(point: Vector2,radius: float):
	if arena.layout==3 and arena.hazards:
		var rect: Rect2 = arena.ledges[8]
		if point.distance_to(point.clamp(rect.position,rect.end))<=radius:
			gone = true
			sync()

func lava() -> float:
	var t := fmod(elapsed,18)
	return 720-400*smoothstep(4,13,t)*(1-smoothstep(14,18,t))

func press() -> float:
	var t := fmod(elapsed,7)
	return 78+552*smoothstep(5,5.55,t)*(1-smoothstep(6,7,t))

func contacts():
	if not arena.hazards or arena.practice:
		return
	for p in arena.players:
		if p.dead:
			continue
		match arena.layout:
			1:
				if absf(p.position.x-640)<88 and p.position.y-p.collider.shape.size.y<press():
					arena.eliminate(p)
			2:
				if collapse<0 and p.is_on_floor():
					for i in p.get_slide_collision_count():
						if p.get_slide_collision(i).get_collider()==bodies[4]:
							collapse = 0
			4:
				if p.position.y>=lava():
					arena.eliminate(p)

func _draw():
	if arena.beach:
		return
	var accent := Color(["ff72cc","ffb349","88faff","93ed91","ff8851"][arena.layout])
	for i in bodies.size():
		var special: bool = arena.hazards and ((arena.layout==2 and i==4) or (arena.layout==3 and i==8))
		if special and gone:
			continue
		var r := Rect2(bodies[i].position,arena.ledges[i].size)
		draw_rect(r,Color("101228"))
		if r.size.x<30:
			continue
		var rim := accent if i>=arena.solid_count else Color("efedff")
		if special:
			rim = Color("ff514d") if collapse>=0 else Color.GOLD
		draw_line(r.position,r.position+Vector2(r.size.x,0),rim,5)
		for x in range(r.position.x+10,r.end.x-7,24):
			var a := Vector2(x,r.position.y+7)
			if special:
				draw_polyline(PackedVector2Array([a,a+Vector2(-4,4),a+Vector2(3,8)]),rim,2)
			elif arena.layout==1 and i==0 and arena.hazards:
				a.x += fmod(68*(1-cos(elapsed*1.25)),24)-8
				draw_line(a,a+Vector2(0,10),accent,5)
			else:
				draw_line(a,a+Vector2(-4,5),accent.darkened(0.5),3)
	if not arena.hazards:
		return
	if arena.layout==1:
		var depth := press()
		if fmod(elapsed,7)>=3.5:
			draw_rect(Rect2(565,0,150,630),Color(1,0.12,0.08,0.18+0.08*arena.settings.flashes*sin(18*elapsed)))
			for x in [565,715]:
				draw_dashed_line(Vector2(x,0),Vector2(x,630),Color.SALMON,3,12)
		draw_rect(Rect2(595,0,90,depth),Color("393547"))
		draw_rect(Rect2(565,depth-48,150,48),Color("171728"))
		for x in range(575,715,21):
			draw_line(Vector2(x,depth-39),Vector2(x-8,depth-10),accent,10)
		draw_line(Vector2(565,depth),Vector2(715,depth),Color.RED,6)
	if arena.layout==4:
		var y := lava()
		draw_rect(Rect2(0,y,1280,720-y),Color("f13716"))
		for x in range(0,1290,16):
			draw_circle(Vector2(x,y+9+3*sin(x+elapsed*5)),12,Color("ffcd49"))
		if fmod(elapsed,18)<13:
			for x in range(25,1280,51):
				var h := fmod(x+elapsed*70,95)
				draw_circle(Vector2(x,y-h),3,Color(1,0.6,0.2,1-h/95))
