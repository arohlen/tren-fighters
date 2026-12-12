extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var controls = preload("res://bindings.gd").new()
	controls.path = "user://emote_test.cfg"
	for col in controls.slots:
		col.pop_back()
	controls.slots[0][0] = KEY_V
	assert(controls.save() == OK)
	controls.restore()
	assert(controls.slots[0][0] == KEY_V and controls.slots[0][14] == 0 and controls.slots[1][14] == KEY_H)
	print("PASS migration with conflicting key")
	var game = load("res://match.tscn").instantiate()
	root.add_child(game)
	var arena = game.arena
	var e = arena.players[0].emote
	var release := [0.0,0,Vector2.ZERO,false,Vector2.ZERO]
	e.input_frame([0.0,0,Vector2.ZERO,true,Vector2.ZERO],0.05)
	arena.move_player(0,0.008,e.input_frame(release,0.008))
	assert(e.action in [e.BUDDY,e.LIGHT] and e.voice.playing)
	e.request(e.DANCE)
	assert(e.serial == 1)
	print("PASS tap voice and cooldown")
	var replica = game.lan.replica
	var state = replica.capture(game)
	var other = load("res://match.tscn").instantiate()
	other.maps = [arena.layout]
	root.add_child(other)
	var seats := [{"peer":1},{"peer":2}]
	replica.apply(other,state,seats,2)
	var remote = other.arena.players[0].emote
	assert(remote.action == e.action and remote.voice.playing)
	remote.remaining = 1.0
	replica.apply(other,state,seats,2)
	assert(remote.remaining == 1.0)
	print("PASS snapshot playback without duplicates")
	for dir in [Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
		e._process(3.0)
		e.input_frame([0.0,0,Vector2.ZERO,true,dir],0.3)
		await process_frame
		var frame = e.input_frame(release,0.008)
		e.request(frame[1] >> 8)
		assert(e.action == (e.DANCE if dir.y else (e.BUDDY if dir.x < 0 else e.LIGHT)))
		await process_frame
	print("PASS wheel choices")
	game.queue_free()
	other.queue_free()
	await create_timer(0.25).timeout
	quit()
