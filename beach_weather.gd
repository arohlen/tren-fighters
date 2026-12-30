extends Node2D

# Use a single local clock so a preview can seek without replaying physics.
var seconds := 0.0
var running := true
var ocean := true
var sky := true
var cameo := true
var cast := Node2D.new()
var cache
var water := Node2D.new()
var paint := ShaderMaterial.new()
var rower := preload("res://flamingo.gd").new()
var promenade := preload("res://boardwalk.gd").new()
var bench := preload("res://bench_press.gd").new()
var contest := preload("res://flex_off.gd").new()
var janitor := preload("res://beach_janitor.gd").new()
var caretaker := preload("res://beach_janitor.gd").new()
var cart := preload("res://trophy_cart.gd").new()

# Only these beach instances receive the treatment. Rig and Studio stay neutral.
var haze := ShaderMaterial.new()
var focus_enabled := true:
	set(value):
		focus_enabled = value
		for actor in [contest,janitor,promenade]:
			actor.material = haze if value else null

func _ready():
	paint.shader = preload("res://surf.gdshader")
	water.material = paint
	water.show_behind_parent = true
	add_child(water)
	water.draw.connect(draw_water)
	add_child(cast)
	var mask := Control.new()
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.position = Vector2(550,452)
	mask.size = Vector2(215,64)
	mask.clip_contents = true
	cast.add_child(mask)
	rower.position.y = mask.size.y
	mask.add_child(rower)
	var walkway := Control.new()
	walkway.position = Vector2(0,382)
	walkway.size = Vector2(344,117)
	walkway.mouse_filter = Control.MOUSE_FILTER_IGNORE
	walkway.clip_contents = true
	cast.add_child(walkway)
	promenade.position = -walkway.position
	promenade.modulate = Color("ffe6cecc")
	walkway.add_child(promenade)
	for actor in [contest,janitor]:
		actor.position = -walkway.position
		actor.modulate = Color("ffe9d6e0")
		walkway.add_child(actor)
	haze.shader = preload("res://beach_focus.gdshader")
	focus_enabled = true
	caretaker.at_bucket = true
	cast.add_child(cart)
	caretaker.modulate = Color("ffe9d6e0")
	cast.add_child(caretaker)
	bench.position = Vector2(1024,602)
	bench.modulate = Color("ffe7d7e8")
	cast.add_child(bench)

func load_animation_cache():
	if DisplayServer.get_name()=="headless" or "--live-art" in OS.get_cmdline_user_args(): return
	var candidate := preload("res://beach_cache.gd").new()
	if candidate.open():
		cache = candidate
		add_child(cache)
	else:
		candidate.free()

func draw_water():
	for area in [Rect2(550,453,215,80),Rect2(787,430,77,87),Rect2(893,432,87,46),Rect2(1011,431,269,74)]:
		water.draw_rect(area,Color.WHITE)

func _process(dt):
	if running:
		seconds += dt
	water.visible = ocean
	paint.set_shader_parameter("seconds",seconds)
	paint.set_shader_parameter("sparkle",get_node("/root/Settings").flashes)
	queue_redraw()
	if cache:
		var use: bool = running and cameo and focus_enabled and contest.enabled and bench.visible and promenade.visible
		if use and not cache.show_time(seconds):
			cache.queue_free()
			cache = null
			use = false
		cast.visible = not use
		if cache: cache.visible = use
		if use: return
	promenade.seek(seconds)
	contest.seek(seconds)
	janitor.seek(seconds)
	janitor.visible = janitor.visible and contest.enabled
	caretaker.seek(seconds if contest.enabled else 0.0)
	cart.seek(caretaker)
	bench.seek(maxf(0,seconds-bench.START))
	rower.pose(fposmod(seconds,48.0)-12.0 if cameo else -1.0)

func _draw():
	if sky:
		breeze()
	if ocean:
		boat(605+32*sin(seconds*0.16+1.6),476,0.61)
		boat(694+23*sin(seconds*0.19-1.6),483,0.76)
	draw_set_transform(Vector2.ZERO)

func boat(x: float,y: float,s: float):
	var phase := seconds*2.2+y
	draw_set_transform(Vector2(x,y+sin(phase)),0.055*sin(phase+1),Vector2.ONE*s)
	draw_line(Vector2(-19,3),Vector2(20,3),Color("fff6ceaa"),1.4,true)
	draw_colored_polygon(PackedVector2Array([Vector2(-16,-2),Vector2(16,-2),Vector2(11,2),Vector2(-11,2)]),Color("bd684b"))
	draw_line(Vector2(0,-35),Vector2.ZERO,Color("824b42"),1,true)
	draw_colored_polygon(PackedVector2Array([Vector2(-1,-33),Vector2(-2,-4),Vector2(-14,-4)]),Color("fff6cf"))
	draw_colored_polygon(PackedVector2Array([Vector2(1,-29),Vector2(3,-4),Vector2(12,-4)]),Color("ffe1a3"))

func breeze():
	for i in 3:
		var x := 855+fposmod(seconds*(3+i)+126*i,535)
		var a := smoothstep(855,970,x)*(1-smoothstep(1240,1390,x))
		draw_set_transform(Vector2(x,64+i*52),-0.09)
		var cloud := Color("ffe6a4",0.48*a)
		draw_colored_polygon(PackedVector2Array([Vector2(-98,0),Vector2(-33,-4),Vector2(-21,-8),Vector2(-4,-7),Vector2(9,-13),Vector2(36,-10),Vector2(54,-4),Vector2(85,-2)]),cloud)
		draw_line(Vector2(-49,4),Vector2(23,4),cloud,1.4,true)
	# Gusts pass through the crowns at different times. Leaf tips lag the stem.
	for crown in [Vector2(729,139),Vector2(623,18),Vector2(553,188)]:
		var s := 0.44 if crown.x<560 else 1.0
		draw_set_transform(crown,0,Vector2.ONE*s)
		for side in [-1,1]:
			frond(side,0.0,seconds-crown.x*0.005,s<1.0)
			frond(side,1.0,seconds-crown.x*0.005,s<1.0)
	# Vary the flight cycle and let the last bird dip below the flock.
	for i in 4:
		var t := fposmod(seconds+13,25)-i*0.62
		if t<0 or t>13:
			continue
		var glide := sin(1.47*t+i*1.7)
		var dip := 42.0*exp(-pow((t-4.9)*0.9,2)) if i==3 else 0.0
		var p := Vector2(1300-(44-i*1.35)*t,169+i*11+23*sin(0.58*t+i*0.91)-t*4+dip)
		var flap := sin(t*(6.9+i*0.42)+i*2)*smoothstep(-0.3,0.45,glide)
		var bank := 0.23*cos(t*0.67+i)+0.09*glide
		draw_set_transform(p,bank,Vector2.ONE*(1-i*0.095))
		var ink := Color("69332c",smoothstep(824,897,p.x)*0.87)
		draw_line(Vector2(-3,0),Vector2(3,0),ink,2,true)
		for side in [-1,1]:
			var wrist := Vector2(side*6,-4+flap*4)
			var tip := Vector2(side*(14-2*absf(flap)),-4+flap*9+side*bank*6)
			draw_colored_polygon(PackedVector2Array([Vector2(0,1),wrist+Vector2.UP,tip,wrist+Vector2.DOWN*1.6]),ink)
	draw_set_transform(Vector2.ZERO)

func frond(side: int, high: float,t: float,distant: bool):
	var last := Vector2.ZERO
	var strength := 0.72+0.28*sin(t*0.76)
	for i in range(1,11):
		var u := (i+0.18*sin(i*8.6+side+high)*float(i<10))/10.0
		var phase := t-0.52*u+0.3*side+high
		var gust := strength*(8*sin(1.74*phase)+3*sin(3.43*phase))
		var tip := Vector2(side*(87-19*high)*u+gust*u*u,71*u*u-(40+53*high)*u+side*gust*u)
		var variation := sin(i*24.1+high*5+side)
		var end := tip+Vector2(side*(8+gust*0.36+3*variation),6+18*sin(PI*u)+gust*0.52+variation*5)
		var shade := Color("58322a") if high==0 else Color("793e2a")
		if distant:
			shade = Color("9b6144")
		var mid := last.lerp(tip,0.42)
		var bend := mid.lerp(end,0.52)+Vector2(side*3,-2)
		draw_line(last,tip,shade,2,true)
		var inner := mid.lerp(end,0.45)+Vector2(-side*2,0)
		draw_primitive(PackedVector2Array([last,tip,inner]),PackedColorArray([shade]),PackedVector2Array())
		draw_primitive(PackedVector2Array([tip,bend,inner]),PackedColorArray([shade]),PackedVector2Array())
		draw_primitive(PackedVector2Array([inner,bend,end]),PackedColorArray([shade]),PackedVector2Array())
		if i%3==1:
			draw_line(tip,bend,Color("d67d29"),1.1,true)
		last = tip
