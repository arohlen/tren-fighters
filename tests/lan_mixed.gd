extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var lan = game.lan
	lan.loopback_only = true
	var server := OS.get_cmdline_user_args()[0]=="host"
	lan.setup("host" if server else "join")
	if server:
		lan.host_game([["Alpha",0,0],["Beta",1,1]])
		if not lan.host:
			await finish(game,1)
			return
		lan.toggle_ready()
		print("HOST LISTENING")
	else:
		lan.join_game("127.0.0.1",[["Gamma",0,6],["Delta",1,0]])
	var start := Time.get_ticks_msec()
	var joined := false
	var jumped := false
	var volley := false
	var ticks := 0
	while Time.get_ticks_msec()-start<18000:
		await physics_frame
		if not lan.online:
			if joined:
				print("PASS host disconnect ",lan.screen.status.text)
				print("Received volley ",volley)
				await finish(game,0 if jumped and volley and lan.screen.visible and lan.page=="title" else 1)
				return
			continue
		if not joined and not server:
			joined = true
			lan.toggle_ready()
		if server and lan.lobby and lan.roster.size()==4 and lan.can_start():
			lan.begin()
		if lan.lobby or lan.active.size()!=4 or game.phase!=game.Phase.PLAY:
			continue
		ticks += 1
		if ticks==1:
			print("PASS four seats ",lan.active)
			if game.arena.colors[0]==game.arena.colors[2] or game.arena.players[2].look!=6:
				await finish(game,1)
				return
		if not server and ticks in [15,25]:
			var event := InputEventKey.new()
			event.keycode = KEY_SPACE
			event.physical_keycode = KEY_SPACE
			event.pressed = ticks==15
			Input.parse_input_event(event)
		if game.arena.players[2].velocity.y < -100:
			jumped = true
		if server and ticks==50:
			for p in game.arena.players:
				lan.game.arena.summon(p,game.arena.K.PLATE)
				p.item.aim = Vector2.UP
				p.item.sync_grip()
				p.item.fire()
		if not server and lan.replica.items.size()>=4:
			volley = true
		if server and ticks==120:
			print("Mixed guest jump ",jumped)
			lan.back()
			await create_timer(0.35).timeout
			await finish(game,0 if jumped else 1)
			return
	print("FAIL mixed timeout")
	await finish(game,1)

func finish(scene,code):
	scene.lan.leave()
	scene.queue_free()
	await create_timer(0.35).timeout
	quit(code)
