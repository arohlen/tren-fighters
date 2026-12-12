extends SceneTree

const HAT = preload("res://accessory.gd").RASTA_TAM
var failures := 0

func _initialize():
	run.call_deferred()

func check(ok,label):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures += 1

func run():
	var game = load("res://match.tscn").instantiate()
	game.maps = [0]
	root.add_child(game)
	game.set_physics_process(false)
	game.overlay.hide()
	game.phase = game.Phase.PLAY
	var a = game.arena
	var c = a.conversion
	var p = a.players[0]
	var q = a.players[1]
	var dt := 1.0/120
	p.position = Vector2(310,630)
	q.position = Vector2(390,630)
	a.practice = true
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_9
	a._unhandled_key_input(key)
	check(not p.dead and p.item != null and p.item.kind == a.K.NUGGET,"practice 9 equips nugget safely")
	key.keycode = KEY_0
	a._unhandled_key_input(key)
	check(not q.dead,"practice 0 leaves opponent alive")
	a.practice = false
	a.summon(q,a.K.BARBELL)
	for n in 4:
		await physics_frame
		a._physics_process(dt)
	p.position.y -= 50
	q.position = p.position+Vector2(155,0)
	p.step(dt,0,false,false)
	q.step(dt,0,false,false)
	p.item.fire()
	check(not p.is_on_floor() and not q.is_on_floor() and q.stun==0.35,"airborne pulse at extended range")
	c.advance(2.9)
	check(c.marks[1]==1 and q.stun>0 and c.voice.stream==c.PULSE,"first pulse and short clip")
	c.advance(0.11)
	check(c.marks[1]==0,"partial conversion expires")
	for hit in 2:
		for n in 68:
			await physics_frame
			a._physics_process(dt)
		var previous = c.voice.get_stream_playback()
		p.item.fire()
		check(c.voice.playing and c.voice.get_stream_playback()!=previous,"pulse restarts playback")
		if hit < 1:
			check(c.marks[1]==hit+1 and q.look!=HAT,"progress before conversion")
	check(c.teams==[0,0] and q.look==HAT and not q.dead,"converted fighter wears the tam")
	check(c.voice.stream==c.PULSE and c.voice.playing,"short clip on conversion")
	if "--preview" in OS.get_cmdline_user_args():
		await create_timer(0.55).timeout
		p.facing = 1
		q.facing = -1
		p.item.aim = Vector2.RIGHT
		q.item.aim = Vector2.LEFT
		p.item.sync_grip()
		q.item.sync_grip()
		p.queue_redraw()
		q.queue_redraw()
		c.queue_redraw()
		a.fx.camera.enabled = false
		root.canvas_transform = Transform2D(0.0,Vector2(4,4),0.0,Vector2(-760,-1940))
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/nugget.png")
	var other = load("res://match.tscn").instantiate()
	other.maps = [0]
	root.add_child(other)
	other.set_physics_process(false)
	var r = game.lan.replica
	var peers := [{"peer":1},{"peer":2}]
	r.apply(other,r.capture(game).duplicate(true),peers,2)
	check(other.arena.players[1].look==HAT and other.arena.conversion.teams==[0,0],"LAN hat and team")
	game.finish_tick()
	check(game.phase==game.Phase.RESULT and game.winner==0,"conversion wins immediately")
	check(game.scores==[2,0],"one conversion plus round point")
	r.apply(other,r.capture(game).duplicate(true),peers,2)
	check(other.scores==[2,0] and other.winner==0,"LAN conversion score and winner")
	game.next_round()
	check(game.arena.players[1].look!=HAT and game.arena.conversion.teams==[0,1],"round reset")
	game.seats = 4
	game.start_match()
	game.phase = game.Phase.PLAY
	game.remaining = 600
	a = game.arena
	for i in 4:
		a.players[i].position = Vector2([310,250,370,900][i],630)
	for n in 4:
		await physics_frame
		a._physics_process(dt)
	for n in 3:
		a.conversion.pulse(a.players[0])
	game.finish_tick()
	check(game.scores==[2,0,0,0] and game.phase==game.Phase.PLAY,"two converts score while a rival survives")
	a.conversion.pulse(a.players[0])
	a.eliminate(a.players[0])
	a.eliminate(a.players[3])
	game.finish_tick()
	check(game.scores==[3,0,0,0] and game.winner==0 and game.phase==game.Phase.RESULT,"only converts alive win for captain without repeat bonuses")
	game.queue_free()
	other.queue_free()
	await create_timer(0.2).timeout
	quit(int(failures>0))
