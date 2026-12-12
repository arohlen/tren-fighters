extends Node2D

enum { NONE, BUDDY, LIGHT, DANCE, RANDOM }
const CLIPS = [null, preload("res://emotes/yeah_buddy.mp3"), preload("res://emotes/lightweight_baby.mp3")]
const WORDS = ["", "YEAH BUDDY!", "LIGHTWEIGHT BABY!", "TWERK", "RANDOM"]
const HOLD := 0.25
var held := 0.0
var choice := RANDOM
var serial := 0
var action := NONE
var remaining := 0.0
var voice := AudioStreamPlayer.new()
var rng := RandomNumberGenerator.new()

func _ready():
	z_index = 20
	add_child(voice)

func cancel():
	held = 0
	choice = RANDOM
	queue_redraw()

func input_frame(frame: Array, dt: float) -> Array:
	var result := frame.slice(0,3)
	if frame[3]:
		held += dt
		if held >= HOLD:
			var dir: Vector2 = frame[4]
			if dir.length() > 0.45:
				if dir.y > absf(dir.x):
					choice = DANCE
				else:
					choice = LIGHT if dir.x > 0 else BUDDY
			result = [0.0,0,Vector2.ZERO]
			queue_redraw()
	elif held > 0:
		result[1] |= choice << 8
		cancel()
	return result

func request(code: int):
	if remaining > 0 or code < BUDDY or code > RANDOM:
		return
	perform(rng.randi_range(BUDDY,LIGHT) if code == RANDOM else code, serial+1)

func perform(code: int, sequence: int):
	if sequence <= serial:
		return
	serial = sequence
	action = code
	remaining = 2.4
	if action != DANCE:
		voice.stream = CLIPS[action]
		voice.volume_db = -6 + linear_to_db(maxf(0.00001,get_node("/root/Settings").volume))
		voice.play(0.35 if action == BUDDY else 0.55)
	queue_redraw()

func _process(dt):
	if remaining > 0:
		remaining = maxf(0,remaining-dt)
		if remaining == 0:
			action = NONE
			voice.stop()
		get_parent().queue_redraw()
		queue_redraw()

func badge(center: Vector2, text: String, selected: bool):
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x + 20
	var box := Rect2(center-Vector2(width/2,14),Vector2(width,28))
	var dark := Color("111329")
	var accent: Color = get_parent().ink
	draw_rect(box,accent if selected else dark)
	draw_rect(box,accent,false,2)
	draw_string(font,box.position+Vector2(0,19),text,HORIZONTAL_ALIGNMENT_CENTER,width,14,dark if selected else Color.WHITE)

func _draw():
	var center := Vector2(clampf(global_position.x,155,1125)-global_position.x, -155 if global_position.y>230 else 80)
	if held >= HOLD:
		draw_circle(center,66,Color("111329ed"),true,-1,true)
		draw_arc(center,64,0,TAU,64,get_parent().ink,2,true)
		badge(center+Vector2(-78,0),"← BUDDY",choice==BUDDY)
		badge(center+Vector2(78,0),"LIGHT →",choice==LIGHT)
		badge(center+Vector2(0,45),"↓ TWERK",choice==DANCE)
		badge(center-Vector2(0,44),"RANDOM",choice==RANDOM)
		draw_circle(center,5,get_parent().ink)
	elif action in [BUDDY,LIGHT] and remaining > 0.55:
		badge(Vector2(center.x,-99 if global_position.y>116 else 28),WORDS[action],true)
