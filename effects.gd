extends Node2D

const CENTER := Vector2(640,360)
var camera := Camera2D.new()
var trauma := 0.0
var clock := 0.0
var particles := []
var stains := []
var rng := RandomNumberGenerator.new()
var motion := {}
@onready var prefs = get_node("/root/Settings")
@onready var arena = get_parent()

func _ready():
	z_index = 4
	camera.position = CENTER
	add_child(camera)

func burst(point: Vector2,kind: String):
	var red := kind=="splash"
	var dust := kind in ["dust","shake","powder"]
	if red and not prefs.blood:
		return
	if not dust:
		trauma = maxf(trauma,4.5 if kind=="blast" else 2.4)
	for i in (6 if dust else 16):
		var direction := Vector2.from_angle(rng.randf_range(-PI,0 if dust else PI))
		var speed := rng.randf_range(45,115) if dust else rng.randf_range(110,390)
		var life := rng.randf_range(0.17,0.36)
		var tint := Color("e6e1ff88") if dust else Color("ffcb58")
		if kind=="powder":
			tint = Color("ffffffe0")
		if kind=="shake":
			tint = Color("995333") if i%3 else Color("edc292")
		if red:
			tint = Color("e32854")
			life += 0.25
		particles.append({"p":point,"v":direction*speed,"life":life,"max":life,
			"kind":kind,"color":tint,"size":rng.randf_range(2,5)})

func _process(dt):
	clock += dt
	var focus := Vector2.ZERO
	var count := 0
	var left := 1280.0
	var right := 0.0
	for p in arena.players:
		if p.dead:
			continue
		focus += p.position
		left = minf(left,p.position.x)
		right = maxf(right,p.position.x)
		count += 1
		var previous: Vector2 = motion.get(p,p.velocity)
		if (previous.y>180 and absf(p.velocity.y)<5) or (previous.y>=0 and p.velocity.y < -600) or (absf(previous.x)<800 and absf(p.velocity.x)>850):
			burst(p.position,"dust")
		motion[p] = p.velocity
	var offset := Vector2.ZERO
	if count:
		offset = ((focus/count-CENTER)*0.018).clamp(Vector2(-5,-3),Vector2(5,3))
	var strength: float = prefs.shake
	var target := 1.0+(0.027-0.01*smoothstep(180,980,right-left))*strength
	var zoom := lerpf(camera.zoom.x,target,1-exp(-3*dt)) if strength>0 else 1.0
	camera.zoom = Vector2.ONE*zoom
	camera.position = camera.position.lerp(CENTER+offset*strength,1-exp(-4*dt))
	if strength==0:
		camera.position = CENTER
	camera.offset = Vector2(sin(clock*157),cos(clock*119))*trauma*strength
	arena.background.position = (camera.position-CENTER)*0.72
	trauma = maxf(0,trauma-29*dt)
	if not prefs.blood:
		stains.clear()
	for i in range(stains.size()-1,-1,-1):
		stains[i].life -= dt
		if stains[i].life<=0:
			stains.remove_at(i)
	for i in range(particles.size()-1,-1,-1):
		var part = particles[i]
		part.life -= dt
		if part.life<=0 or (part.kind=="splash" and not prefs.blood):
			particles.remove_at(i)
			continue
		var old: Vector2 = part.p
		part.v.y += (1150 if part.kind=="splash" else 220)*dt
		part.p += part.v*dt
		if part.kind=="splash" and part.v.y>0:
			for j in arena.ledges.size():
				var body = arena.terrain.bodies[j]
				var pos: Vector2 = body.position
				if body.collision_layer and old.y<=pos.y and part.p.y>=pos.y and part.p.x>=pos.x and part.p.x<=pos.x+arena.ledges[j].size.x:
					stains.append({"body":body,"x":part.p.x-pos.x,"life":3.0,"size":part.size})
					particles.remove_at(i)
					break
	queue_redraw()

func _draw():
	for stain in stains:
		if stain.body.collision_layer:
			draw_set_transform(stain.body.position+Vector2(stain.x,1),0,Vector2(2.4,0.65))
			draw_circle(Vector2.ZERO,stain.size,Color(0.82,0.06,0.2,minf(1,stain.life)))
	draw_set_transform(Vector2.ZERO)
	for part in particles:
		var ratio: float = part.life/part.max
		var tint: Color = part.color
		tint.a *= ratio
		if part.kind=="blast":
			tint.a *= prefs.flashes
			draw_line(part.p,part.p-part.v*0.04,tint,part.size,true)
		else:
			draw_circle(part.p,part.size*(2-ratio),tint,true,-1,true)
