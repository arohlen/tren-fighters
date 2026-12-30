extends Node2D
const Bench = preload("res://bench_press.gd")
var actor := Bench.new()
const ZOOM := 8.5
const SURFACE := 490.0
var riders := []
var boat := false
var bookmarks := []
var toggle := Button.new()
const ROW := [["Stroke",0.85],["Park",2.5],["Flex",3.55],["Sink",5.95],["Regrip",6.43],["Escape",7.35]]
var clock := 0.0
var playing := true
var onion := false
var joints := true
var ghosts := []
var overlay := Node2D.new()
var slider := HSlider.new()
var readout := Label.new()

func _ready():
	get_window().title = "Tren Fighters   /   Equipment Lab"
	for offset in [-0.10,0.10,0.0]:
		var sample := actor if offset==0 else Bench.new()
		sample.position = Vector2(235,640)
		sample.scale = Vector2.ONE*5.12
		add_child(sample)
		if offset:
			sample.modulate = Color(0.35,0.8,1,0.23)
			ghosts.append(sample)
	add_child(overlay)
	overlay.draw.connect(mark.bind(overlay))
	add_child(readout)
	readout.position = Vector2(24,18)
	readout.add_theme_color_override("font_color",Bench.SUN)
	var x := 24
	for item in [["Seated",0],["Unrack",3.55],["Pinned",4.4],["Filming",7.7],["Rescue",9.75],["Recovery",12.35],["Onion  O",-1],["Joints  J",-2],["Studio",-3]]:
		var b := Button.new()
		b.text = item[0]
		b.position = Vector2(x,56)
		x += 138
		b.size = Vector2(128,36)
		b.focus_mode = Control.FOCUS_NONE
		add_child(b)
		if bookmarks.size()<6: bookmarks.append([b,item])
		if item[1]>=0: b.pressed.connect(jump.bind(bookmarks.size()-1))
		else: b.pressed.connect(action.bind(item[1]))
	toggle.position = Vector2(1085,10)
	toggle.size = Vector2(170,36)
	toggle.text = "Rower   R"
	toggle.focus_mode = Control.FOCUS_NONE
	toggle.pressed.connect(switch_actor)
	add_child(toggle)
	for i in 3:
		var rider := preload("res://flamingo.gd").new()
		add_child(rider)
		move_child(rider,0 if i<2 else 2)
		rider.scale = Vector2.ONE*ZOOM
		rider.visible = false
		if i<2: rider.self_modulate = Color(0.35,0.8,1,0.23)
		riders.append(rider)
	add_child(slider)
	slider.position = Vector2(24,670)
	slider.size = Vector2(1230,30)
	slider.max_value = 48
	slider.step = 1.0/120
	slider.focus_mode = Control.FOCUS_NONE
	slider.value_changed.connect(action)
	queue_redraw()

func _draw():
	draw_rect(Rect2(0,0,1280,720),Color("171925"))
	draw_rect(Rect2(0,106,1280,548),Color("615367"))

func jump(i: int):
	action(ROW[i][1] if boat else bookmarks[i][1][1])

func switch_actor():
	boat = not boat
	toggle.text = "Bench   R" if boat else "Rower   R"
	slider.max_value = 10 if boat else 48
	for i in 6:
		bookmarks[i][0].text = ROW[i][0] if boat else bookmarks[i][1][0]
	actor.visible = not boat
	for ghost in ghosts: ghost.visible = false
	for rider in riders: rider.visible = false
	jump(0)

func action(value: float):
	if value==-3: get_tree().change_scene_to_file("res://tests/character_studio.tscn")
	elif value==-2: joints = not joints
	elif value==-1: onion = not onion
	else:
		playing = false
		clock = fposmod(value,slider.max_value)

func _unhandled_key_input(event):
	if not event.pressed: return
	match event.keycode:
		KEY_SPACE: playing = not playing
		KEY_R: switch_actor()
		KEY_J: action(-2)
		KEY_O: action(-1)
		KEY_LEFT: action(clock-1.0/60)
		KEY_RIGHT: action(clock+1.0/60)

func _process(delta):
	if playing: clock = fposmod(clock+delta,slider.max_value)
	slider.set_value_no_signal(clock)
	overlay.queue_redraw()
	if boat:
		for i in 3:
			var r = riders[i]
			r.pose(clock+[-0.1,0.1,0][i])
			r.position = Vector2(640-r.sample(r.age).base.x*ZOOM,SURFACE)
			r.visible = r.visible and (i==2 or onion)
		readout.text = "EQUIPMENT LAB    /    ROWER     %05.2f s     •     Space   play/pause      ← →   step      •      %s"%[clock,paddle_status(riders[2].sample(clock))]
		return
	actor.seek(clock)
	for i in 2:
		ghosts[i].visible = onion
		if onion: ghosts[i].seek(clock+(-0.1 if i==0 else 0.1))
	var status := check(actor)
	readout.text = "EQUIPMENT LAB    /    BENCH     %05.2f s     •     Space   play/pause      ← →   step      •      Onion ±100 ms      •      %s"%[clock,status]

static func check(sample) -> String:
	var p: Dictionary = sample.pose()
	var bar: Vector2 = sample.bar_position()
	if p.press[0][1].x>p.press[1][1].x and sample.t>=3 and sample.t<=9.68: return "Crossed elbows"
	if bar.y>sample.CATCH.y: return "Below catch"
	for i in 2:
		if sample.t>=3 and sample.t<=9.68 and p.press[i][2].distance_to(sample.grip(bar,2*i-1))>0.1: return "Bar slip"
		if i==1 or p.rescue==0:
			var local: Vector2 = (p.assist[i][2]-p.phone).rotated(-p.angle).abs()
			if local.x>7 or local.y>11 or (local.x<4 and local.y<8): return "Phone slip"
		elif p.rescue==1 and p.assist[i][2].distance_to(bar+Vector2(36,-4))>0.1: return "Rescue slip"
	return "Contacts OK"

static func paddle_status(p: Dictionary) -> String:
	if absf(p.handle.distance_to(p.blade)-31)>0.01: return "Shaft length"
	if p.flex>0 and not p.handle.is_equal_approx(Vector2(-14,-6.8)): return "Early stroke"
	if p.flex>0: return "Hands free" if p.flex==1 else "Transfer"
	for i in 2:
		var palm: Vector2 = p.arms[i][2]
		if palm.distance_to(p.handle.lerp(p.blade,(3.0+12*i)/31))>0.01: return "Paddle slip"
	return "Contacts OK"

func mark(canvas: Node2D):
	if not joints: return
	var chains: Array
	var projection := actor.transform
	if boat:
		var q: Dictionary = riders[2].sample(clock)
		chains = q.arms
		projection = Transform2D(q.tilt,Vector2.ONE*ZOOM,0,Vector2(640,SURFACE+q.base.y*ZOOM))
		canvas.draw_line(Vector2(155,SURFACE),Vector2(1125,SURFACE),Color.SKY_BLUE,2,true)
		canvas.draw_line(projection*q.handle,projection*q.blade,Bench.SUN,2,true)
	else:
		var p := actor.pose()
		chains = p.press+p.assist
	for chain in chains:
		var points: PackedVector2Array = projection*chain
		canvas.draw_polyline(points,Color.CYAN,2,true)
		for point in points: canvas.draw_circle(point,4,Color.CYAN)
		canvas.draw_arc(points[2],16,0,TAU,32,Bench.SUN,2,true)
