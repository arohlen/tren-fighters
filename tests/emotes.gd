extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var controls = preload("res://bindings.gd").new()
	controls.path = "user://emote_test.cfg"
	for col in controls.slots:
		col.pop_back()
		col.insert(4,0)
		col.append_array([0,0,0,0])
	controls.slots[0][0] = KEY_V
	assert(controls.save() == OK)
	controls.restore()
	assert(controls.slots[0][0] == KEY_V and controls.slots[0][9] == 0 and controls.slots[1][9] == KEY_H)
	print("PASS migration with conflicting key")
	var game = load("res://match.tscn").instantiate()
	root.add_child(game)
	var arena = game.arena
	var e = arena.players[0].emote
	var key := InputEventKey.new()
	key.keycode = KEY_V
	key.pressed = true
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	var frame = preload("res://bindings.gd").new().sample(0,-1)
	key = key.duplicate()
	key.pressed = false
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	arena.move_player(0,0.008,frame)
	assert(e.action == e.DANCE and e.get_child_count() == 0)
	e.request()
	assert(e.serial == 1)
	print("PASS silent twerk and cooldown")
	var replica = game.lan.replica
	var state = replica.capture(game)
	var other = load("res://match.tscn").instantiate()
	other.maps = [arena.layout]
	root.add_child(other)
	var seats := [{"peer":1},{"peer":2}]
	replica.apply(other,state,seats,2)
	var remote = other.arena.players[0].emote
	assert(remote.action == e.DANCE and remote.get_child_count() == 0)
	remote.remaining = 1.0
	replica.apply(other,state,seats,2)
	assert(remote.remaining == 1.0)
	print("PASS snapshot playback without duplicates")
	e._process(3.0)
	arena.move_player(0,0.008,frame)
	assert(e.action == 0 and e.serial == 1)
	arena.move_player(0,0.008,arena.NEUTRAL)
	arena.move_player(0,0.008,frame)
	assert(e.action == e.DANCE and e.serial == 2)
	print("PASS holding does not repeat and pressing again restarts")
	game.queue_free()
	other.queue_free()
	await create_timer(0.25).timeout
	quit()
