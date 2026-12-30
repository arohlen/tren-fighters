extends SceneTree

var game
var lan
var role
var started := Time.get_ticks_msec()
var local_ticks := 0
var launched := false
var moved := false
var saw_input := false
var saw_weapon := false
var saw_shot := false
var joined := false
var late := false
var was_online := false
var ready_sent := false
var stage := 0

func _initialize():
	role = OS.get_cmdline_user_args()[0]
	run.call_deferred()

func run():
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	lan = game.lan
	lan.loopback_only = true
	lan.setup("host" if role=="host" else "join")
	if role=="host":
		lan.screen.rows[0][0].text = "Host"
		lan.screen.host_pressed()
		if "--beach" in OS.get_cmdline_user_args(): game.maps = [game.Stage.BEACH]
		if not lan.host:
			await finish(game,1)
			return
		lan.toggle_ready()
		print("HOST LISTENING")
	while Time.get_ticks_msec()-started<24000:
		await physics_frame
		if role!="host" and not joined and not lan.found.is_empty():
			print("PASS discovered host")
			joined = true
			lan.screen.rows[0][0].text = role
			lan.screen.choose_server(1)
			lan.screen.join_pressed()
		if not lan.online:
			if was_online:
				print("PASS disconnect returned to browser")
				await finish(game,0)
				return
			continue
		was_online = true
		if lan.lobby:
			if launched:
				print("PASS disconnect returned to lobby")
				await finish(game,0)
				return
			if role=="guest" and not ready_sent:
				ready_sent = true
				lan.toggle_ready()
			if role=="host" and lan.can_start():
				print("PASS ready seats ",lan.roster.size())
				lan.begin()
			continue
		if lan.epoch==0 or game.number==0:
			continue
		if "--beach" in OS.get_cmdline_user_args() and not game.arena.beach:
			print("FAIL expected beach")
			await finish(game,1)
			return
		if not launched:
			print("PASS match started ",lan.active)
			launched = true
		if role=="late":
			if game.number==1 and not late:
				late = not lan.active.any(func(r): return r.peer==lan.multiplayer.get_unique_id())
				if late:
					print("PASS spectating")
			if late and game.number==2 and game.seats==3 and game.scores==[1,0,0]:
				print("PASS late entry with zero points")
				await finish(game,0)
				return
			continue
		if game.number==2:
			if stage==0:
				print("ROUND 2 ",game.scores," input ",saw_input," weapon ",saw_weapon," shot ",saw_shot)
				if game.scores.slice(0,2)!=[1,0] or not saw_input or not saw_weapon or not saw_shot:
					await finish(game,1)
					return
				print("PASS score and new round")
				stage = 1
			if role=="guest" and game.phase==game.Phase.PLAY:
				lan.back()
				await finish(game,0)
				return
			continue
		if game.phase==game.Phase.PLAY:
			local_ticks += 1
			if role=="guest" and local_ticks in [12,64]:
				var event := InputEventKey.new()
				event.keycode = game.arena.settings.bindings.slots[0][1]
				event.physical_keycode = event.keycode
				event.pressed = local_ticks==12
				Input.parse_input_event(event)
			if role=="host" and local_ticks==1:
				game.arena.summon(game.arena.players[0],game.arena.K.PLATE)
			if role=="host" and local_ticks==25:
				var w = game.arena.players[0].item
				w.aim = Vector2.UP
				w.sync_grip()
				w.fire()
			var guest = game.arena.players[1]
			if guest.velocity.x > 100:
				saw_input = true
			if game.arena.players[0].item:
				saw_weapon = true
			if role=="host":
				if not game.arena.shots.is_empty():
					saw_shot = true
				if local_ticks==240:
					game.arena.eliminate(guest)
			elif lan.replica.items.values().any(func(obj): return not obj is CharacterBody2D):
				saw_shot = true
	print("FAIL timeout ",role," ",lan.online," ",lan.lobby," ",game.phase," ",game.number)
	await finish(game,1)

func finish(scene,code):
	scene.lan.leave()
	scene.queue_free()
	await create_timer(0.35).timeout
	quit(code)
