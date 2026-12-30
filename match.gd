extends Node2D

const ARENA = preload("res://arena.tscn")
const Stage = preload("res://arena.gd")
enum Phase { COUNTDOWN, PLAY, SURVIVAL, RESULT, FINISHED, PRACTICE }
@export_range(1,10) var survival_seconds := 3
@export_range(1,10) var target := 5
@export_range(5,300) var duration := 60
@export_range(2,4) var seats := 2
@export var launch_menu := false
var phase := Phase.COUNTDOWN
var scores := []
var bag := []
var last := -1
var number := 0
var remaining := 0
var winner := -1
var timeout := false
var arena
var overlay := preload("res://scoreboard.gd").new()
var rate := Engine.physics_ticks_per_second
var lan := preload("res://lan.gd").new()
var maps := range(Stage.MAPS.size())
var closing := false

func connect_exit():
	if not OS.has_feature("web") and get_tree().current_scene==self:
		get_tree().auto_accept_quit = false
		get_window().close_requested.connect(request_exit)

func request_exit():
	if closing: return
	closing = true
	var tree := get_tree()
	# Release playing audio while the mixer is still running. Leave the tree
	# alive briefly so its final audio buffers can retire before engine exit.
	tree.create_timer(0.2,true,false,true).timeout.connect(tree.quit)
	queue_free()

func _ready():
	lan.name = "LAN"
	add_child(lan)
	add_child(overlay)
	if launch_menu:
		connect_exit.call_deferred()
		lan.main_menu()
		lan.open_invite()
	else:
		start_match()

func start_match():
	scores.resize(seats)
	scores.fill(0)
	number = 0
	bag.clear()
	next_round()

func next_map() -> int:
	if bag.is_empty():
		bag = maps.duplicate()
		bag.shuffle()
		if bag.back()==last and bag.size()>1:
			bag.push_front(bag.pop_back())
	last = bag.pop_back()
	return last

func replace_stage(practice: bool, selected := -1):
	if arena:
		remove_child(arena)
		arena.queue_free()
	arena = ARENA.instantiate()
	arena.practice = practice
	arena.hazards = lan.hazards if lan.online else lan.local_hazards
	arena.layout = selected if selected>=0 else (0 if practice else next_map())
	arena.seats = 2 if practice else seats
	add_child(arena)
	if arena.background.weather:
		arena.background.weather.load_animation_cache()
	arena.set_physics_process(practice)
	if lan.online:
		lan.configure_stage()
	elif not practice:
		arena.enabled = lan.local_pool
		lan.dress(lan.local_players)
	if practice:
		phase = Phase.PRACTICE
		overlay.hide()
		return
	arena.conversion.recruited.connect(award_conversions)
	# Establish floor contacts before accepting the first jump.
	for p in arena.players:
		p.step(1.0/rate,0,false,false)

func next_round():
	if lan.online:
		lan.commit_roster()
	number += 1
	winner = -1
	timeout = false
	replace_stage(false)
	phase = Phase.COUNTDOWN
	remaining = 3*rate + int(0.35*rate)
	arena.sfx.play(&"count")
	overlay.show()
	overlay.queue_redraw()

func _physics_process(dt):
	if lan.intercept(dt):
		return
	match phase:
		Phase.COUNTDOWN:
			remaining -= 1
			var before_fight := remaining-int(0.35*rate)
			if before_fight==0:
				arena.sfx.play(&"fight")
			elif before_fight>0 and before_fight%rate==0:
				arena.sfx.play(&"count")
			if remaining==0:
				phase = Phase.PLAY
				remaining = duration*rate
				overlay.hide()
		Phase.PLAY, Phase.SURVIVAL:
			if not lan.online and arena.hit_stop>0:
				arena.hit_stop -= dt
				return
			arena._physics_process(dt)
			finish_tick()
		Phase.RESULT:
			remaining -= 1
			if remaining<=0:
				next_round()
	if overlay.visible:
		overlay.queue_redraw()
	if lan.online:
		lan.publish()

func award_conversions(player: int, count: int):
	if phase == Phase.PLAY:
		scores[player] += count
		if scores[player] >= target and winner < 0:
			winner = player

func finish_tick():
	remaining -= 1
	var alive := []
	var living_convert := false
	for i in seats:
		var team: int = arena.conversion.teams[i]
		if arena.players[i].dead:
			continue
		if team != i:
			living_convert = true
		if team not in alive:
			alive.append(team)
	if alive.size()==1 and living_convert:
		scores[alive[0]] += 1
		if winner < 0:
			winner = alive[0]
		results()
	elif winner >= 0 or alive.is_empty():
		results()
	elif phase==Phase.SURVIVAL:
		if remaining<=0:
			winner = alive[0]
			scores[winner] += 1
			results()
	elif alive.size()==1:
		phase = Phase.SURVIVAL
		remaining = survival_seconds*rate
	elif remaining<=0:
		timeout = true
		results()
	elif remaining<=5*rate and remaining%rate==0:
		arena.sfx.play(&"warning")

func results():
	if winner>=0:
		arena.players[winner].victory = 1.8
	phase = Phase.FINISHED if winner>=0 and scores[winner]>=target else Phase.RESULT
	remaining = 2*rate
	arena.sfx.play(&"timeout" if timeout else (&"victory" if winner>=0 else &"draw"))
	overlay.show()
	overlay.queue_redraw()

func _unhandled_key_input(event):
	if not event.pressed or event.echo or get_node("/root/Settings").visible:
		return
	if lan.handle_key(event.keycode):
		return
	if event.keycode==KEY_P:
		if phase==Phase.PRACTICE:
			start_match()
		else:
			replace_stage(true)
	elif phase==Phase.PRACTICE:
		if event.keycode==KEY_M:
			start_match()
		elif event.keycode==KEY_R:
			replace_stage(true)
	elif phase==Phase.FINISHED and event.keycode in [KEY_R,KEY_ENTER,KEY_SPACE]:
		start_match()
	elif phase==Phase.COUNTDOWN and number==1 and event.keycode in [KEY_2,KEY_3,KEY_4]:
		var requested: int = event.keycode-KEY_0
		if requested==2 or Input.get_connected_joypads().size()>=requested-1:
			seats = requested
			start_match()
