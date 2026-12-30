extends Node2D

# Painted deck edges in the 1280 x 720 gameplay viewport. Only the top
# bleacher is marked with the same yellow stripe as the other landings.
const LEDGES = [
	Rect2(0,627,1280,93), Rect2(-20,-300,28,927), Rect2(1272,-300,28,927),
	Rect2(140,500,190,10), Rect2(364,311,134,10),
	Rect2(519,417,275,10), Rect2(853,387,169,10)
]
const HOOK := Vector2(737,444)
const LENGTH := 114.0
const SHOVE_SPEED := 1.9
const INK := Color("371b30")
const GOLD := Color("ffd25e")
const CREAM := Color("fff3cb")
# Direction is the sign of the swing and danger cues. Guests never simulate a shove.
enum Cue { READY, SWING, DANGER, LOCKED, TENSION }
var upcoming := 0
var replica_cue: Variant = null
var angle := 0.0
var speed := 0.0
var returning := false
var touched := {}
var sunlight := ShaderMaterial.new()
var style := StyleBoxFlat.new()
var contours := {}
var crowded := {}
var badges := Node2D.new()

func _init():
	style.set_corner_radius_all(8)
	style.set_border_width_all(2)
	style.border_color = Color("371b30")
	style.bg_color = Color("ac3028")

	sunlight.shader = preload("res://golden_hour.gdshader")
	badges.z_index = 3
	badges.draw.connect(draw_badges)
	add_child(badges)

func light_fighter(actor):
	actor.material = sunlight
	actor.batch_pose_draw = true
	# Independently composite the silhouettes, including their interior overlaps.
	# The arena remains the physics and roster parent.
	var silhouettes := CanvasGroup.new()
	silhouettes.material = ShaderMaterial.new()
	silhouettes.material.shader = preload("res://beach_outline.gdshader")
	add_child(silhouettes)
	contours[actor] = silhouettes.material
	RenderingServer.canvas_item_set_parent(actor.get_canvas_item(),silhouettes.get_canvas_item())

func strike(point: Vector2, facing: float):
	var local := (point-HOOK).rotated(angle)
	if absf(local.x)<34 and absf(local.y-LENGTH)<48:
		speed = facing*4.8
		upcoming = 0
		returning = false
		touched.clear()
		get_parent().sfx.play(&"bonk")

func fast_return() -> bool:
	return returning and absf(speed)>=SHOVE_SPEED

func cue() -> int:
	if not get_parent().hazards:
		return Cue.LOCKED
	if replica_cue!=null:
		return replica_cue
	if fast_return():
		return int(signf(speed))*Cue.DANGER
	if upcoming and (returning or absf(speed)<=0.25):
		return upcoming*Cue.TENSION
	if not returning and absf(speed)>0.25:
		return int(signf(speed))*Cue.SWING
	return Cue.READY

func next_shove(dt: float) -> int:
	# Look ahead 300 ms on the host. A weak final swing gets no false alarm.
	if absf(speed)>=SHOVE_SPEED or speed*speed+68*(1-cos(angle))<SHOVE_SPEED*SHOVE_SPEED:
		return 0
	var v := speed
	var a := angle
	for tick in range(36):
		v -= (34.0*sin(a)+1.55*v)*dt
		a += v*dt
		if absf(v)>=SHOVE_SPEED:
			return int(signf(v))
	return 0

func advance(dt: float):
	upcoming = 0
	if speed==0 and angle==0:
		return
	var before := speed
	if absf(speed)<0.01 and absf(angle)<0.002:
		speed = 0
		angle = 0
		return
	speed -= (34.0*sin(angle)+1.55*speed)*dt
	angle += speed*dt
	if absf(angle)>1.05:
		angle = clampf(angle,-1.05,1.05)
		speed *= -0.5
	if before*speed<=0:
		returning = true
		touched.clear()
	# The outward arc is the warning. Only a fast return can shove someone.
	if not fast_return():
		upcoming = next_shove(dt)
		return
	var center := HOOK+Vector2.DOWN.rotated(-angle)*LENGTH
	for p in get_parent().players:
		if p.dead or p.protection>0 or touched.has(p):
			continue
		var height: float = p.collider.shape.size.y
		var body := Rect2(p.position-Vector2(13,height),Vector2(26,height))
		if body.intersects(Rect2(center-Vector2(15,35),Vector2(30,70))):
			touched[p] = true
			p.recoil_x = signf(speed)*600
			p.velocity.y = -145

func _process(_dt):
	var players = get_parent().players
	var show_symbols: bool = get_node("/root/Settings").beach_symbols
	for p in players:
		if p.pose_pending:
			p.pose_pending = false
			p.queue_redraw()
		var strength := 0.0
		if p.visible and not p.dead:
			for other in players:
				if p==other or other.dead or not other.visible: continue
				var offset: Vector2 = (p.position-other.position)*Vector2(1,0.82)
				strength = maxf(strength,1-smoothstep(48,85,offset.length()))
		if contours.has(p) and contours[p].get_shader_parameter("separation")!=strength:
			contours[p].set_shader_parameter("separation",strength)
		var mark := show_symbols and strength>(0.12 if crowded.has(p) else 0.38)
		if mark!=crowded.has(p):
			if mark: crowded[p] = players.find(p)
			else: crowded.erase(p)
			p.queue_redraw()
			if p.item: p.item.queue_redraw()
	badges.visible = not crowded.is_empty()
	if badges.visible: badges.queue_redraw()
	queue_redraw()

func badge_position(p) -> Vector2:
	var feet: Vector2 = p.position+p.visual_offset
	var above := feet-Vector2(0,p.collider.shape.size.y+18)
	# Keep the suspension and the return arrows unobstructed. Use the same
	# lane throughout the swing, including the instant it changes direction.
	var pos := above
	if feet.y>574 or above.y<18:
		pos = feet+Vector2(0,17)
	elif absf(above.x-HOOK.x)<122 and above.y>HOOK.y+12:
		pos.y = HOOK.y-4
	return pos.clamp(Vector2(22,20),Vector2(1258,686))

func space_badges(centers: Array[Vector2]):
	# Sorted by x. Pack inward at the right edge, then fix left overflow.
	# Keep each mark in its original lane, clear of the bag and the HUD.
	for i in range(centers.size()-2,-1,-1):
		for j in range(i+1,centers.size()):
			if absf(centers[i].y-centers[j].y)<20:
				centers[i].x = minf(centers[i].x,centers[j].x-21)
	for i in centers.size():
		centers[i].x = maxf(22,centers[i].x)
		for j in i:
			if absf(centers[i].y-centers[j].y)<20:
				centers[i].x = maxf(centers[i].x,centers[j].x+21)

func draw_badges():
	var actors := crowded.keys()
	actors.sort_custom(func(a,b): return badge_position(a).x<badge_position(b).x)
	var centers: Array[Vector2] = []
	for actor in actors: centers.append(badge_position(actor))
	space_badges(centers)
	for i in actors.size():
		var p = actors[i]
		var center := centers[i]
		badges.draw_circle(center,10,INK,true,-1,true)
		badges.draw_circle(center,8.5,p.ink,true,-1,true)
		badges.draw_circle(center,6.6,INK,true,-1,true)
		symbol(badges,center,crowded[p],4.6)

func symbol(canvas: CanvasItem,center: Vector2,seat: int,r: float):
	match seat:
		0: canvas.draw_circle(center,r*0.88,CREAM,true,-1,true)
		1: canvas.draw_colored_polygon(PackedVector2Array([center+Vector2(0,-r),center+Vector2(r,r*0.8),center+Vector2(-r,r*0.8)]),CREAM)
		2: canvas.draw_rect(Rect2(center-Vector2.ONE*r*0.8,Vector2.ONE*r*1.6),CREAM)
		3:
			for axis in [Vector2.RIGHT,Vector2.DOWN]:
				canvas.draw_line(center-axis*r,center+axis*r,CREAM,r*0.65,true)

func grip(canvas: CanvasItem,p,at: Vector2):
	# A dark edge and narrow cuff keep the player's color visible against steel.
	canvas.draw_circle(at,6.7,INK,true,-1,true)
	canvas.draw_circle(at,5.55,p.ink,true,-1,true)
	if crowded.has(p):
		canvas.draw_circle(at,4.6,INK,true,-1,true)
		symbol(canvas,at,crowded[p],3.75)
	else:
		canvas.draw_arc(at,4.25,3.55,5.43,8,CREAM,1.3,true)
		for j in [-1,0,1]:
			canvas.draw_line(at+Vector2(j*2.1,0),at+Vector2(j*2.1,2.4),INK,0.72,true)

func _draw():
	for p in get_parent().players:
		if p.dead or not p.visible or not p.visual_grounded():
			continue
		# Follow the same interpolated feet as the contact shadow on guests.
		draw_set_transform(p.position+p.visual_offset,0,Vector2(1,0.22))
		draw_circle(Vector2(-7,0),25,Color("471f4640"),true,-1,true)
		draw_circle(Vector2.ZERO,16,Color("26172d91"),true,-1,true)
	draw_set_transform(HOOK,-angle)
	var dark := INK
	var state := cue()
	var direction := signi(state)
	var danger := absi(state)==Cue.DANGER
	if danger or absi(state)==Cue.SWING:
		draw_wake(direction,danger)
	for x in [-12,12]:
		draw_line(Vector2(0,43),Vector2(x,79),dark,3,true)
		draw_line(Vector2(0,43),Vector2(x,79),Color("eac19d"),1,true)
	for i in 7:
		draw_arc(Vector2(0,i*7),4,0,TAU,12,dark,3,true)
		draw_arc(Vector2(0,i*7),4,-2,0,8,Color("ffe0a2"),1.4,true)
	if danger:
		var border := PackedVector2Array([Vector2(-18,145),Vector2(-18,82),Vector2(-13,75),Vector2(13,75),Vector2(18,82),Vector2(18,145),Vector2(13,153),Vector2(-13,153),Vector2(-18,145)])
		draw_polyline(border,INK,5,true)
		draw_polyline(border,GOLD,2.7,true)
	draw_style_box(style,Rect2(-17,76,34,76))
	draw_rect(Rect2(-14,83,6,61),Color("721c27"))
	draw_rect(Rect2(7,81,6,63),Color("eb5731"))
	draw_line(Vector2(13,84),Vector2(13,141),Color("ffbb63"),2)
	draw_circle(Vector2(0,111),10,dark,true,-1,true)
	draw_arc(Vector2(0,111),9,0,TAU,24,Color("ffcf74"),1.2,true)
	draw_line(Vector2(-6,111),Vector2(6,111),Color("ffcf74"),2)
	for x in [-4,4]:
		draw_line(Vector2(x,107),Vector2(x,115),Color("ffcf74"),2)
	for y in [84,140]:
		draw_rect(Rect2(-16,y,32,5),dark)
		draw_line(Vector2(-14,y),Vector2(14,y),Color("f7ad56"),1)
	if state==Cue.LOCKED:
		draw_lock()
	elif danger:
		draw_return(direction)
	elif absi(state)==Cue.TENSION:
		draw_tension(direction)

func draw_tension(direction: int):
	# Light the taut straps and show the future direction above head height.
	for side in [-1,1]:
		draw_line(Vector2(0,43),Vector2(side*12,78),CREAM,2.4,true)
	draw_set_transform(HOOK+Vector2(0,54).rotated(-angle))
	var arrow := PackedVector2Array([Vector2(-6*direction,-10),Vector2(5*direction,0),Vector2(-6*direction,10)])
	draw_polyline(arrow,INK,12,true)
	draw_polyline(arrow,CREAM,6,true)

func draw_wake(direction: int,danger: bool):
	# Short strokes trail the bag along the tangent, behind the fighters.
	for i in (3 if danger else 2):
		var y := 96+i*13
		var length := (28 if danger else 16)-i*4
		var a := Vector2(-direction*22,y)
		var b := a-Vector2(direction*length,0)
		draw_line(a,b,INK,4 if danger else 2.8,true)
		draw_line(a,b,GOLD if danger else CREAM,2 if danger else 1.3,true)

func draw_lock():
	# Crossed canvas straps with a steel lock over the gym insignia.
	draw_rect(Rect2(-16,81,32,63),Color("22273a99"))
	for side in [-1,1]:
		var a := Vector2(side*14,84)
		var b := Vector2(-side*14,140)
		draw_line(a,b,INK,10,true)
		draw_line(a,b,Color("486077"),7,true)
		draw_line(a,b,Color("9fb1b4"),1.4,true)
	for width in [7,3]:
		draw_arc(Vector2(0,106),6,PI,TAU,16,INK if width==7 else CREAM,width,true)
	draw_rect(Rect2(-12,105,24,19),INK)
	draw_rect(Rect2(-9,108,18,13),Color("bcd0ce"))
	draw_line(Vector2(-9,109),Vector2(9,109),CREAM,2)
	draw_circle(Vector2(0,113),2.6,INK,true,-1,true)
	draw_line(Vector2(0,113),Vector2(0,119),INK,2.4)

func draw_return(direction: int):
	# Keep the marker on the exposed suspension even when the bag is occluded.
	for i in 2:
		var x := direction*(25+i*9)
		var chevron := PackedVector2Array([Vector2(x,89),Vector2(x+direction*7,97),Vector2(x,105)])
		draw_polyline(chevron,INK,7,true)
		draw_polyline(chevron,GOLD,3.8,true)
	draw_set_transform(HOOK+Vector2(0,55).rotated(-angle))
	var badge := PackedVector2Array([Vector2(0,-15),Vector2(15,11),Vector2(-15,11),Vector2(0,-15)])
	draw_colored_polygon(badge,GOLD)
	draw_polyline(badge,INK,3.2,true)
	draw_line(Vector2(0,-5),Vector2(0,2),INK,3.6,true)
	draw_circle(Vector2(0,6),1.9,INK,true,-1,true)
