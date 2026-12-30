extends SceneTree

var guest_frame: Image

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var lan = game.lan
	lan.loopback_only = true
	var server := OS.get_cmdline_user_args()[0]=="host"
	lan.setup("host" if server else "join")
	var beach := "--beach" in OS.get_cmdline_user_args()
	if server:
		if beach: game.maps = [game.Stage.BEACH]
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
	var swing := false
	var danger := false
	var rebound := false
	var flex_seen := false
	var reset_seen := false
	var ticks := 0
	while Time.get_ticks_msec()-start<18000:
		await physics_frame
		if not lan.online:
			if joined:
				print("PASS host disconnect ",lan.screen.status.text)
				print("Received volley ",volley)
				await finish(game,0 if jumped and volley and (not beach or rebound) and lan.screen.visible and lan.page=="title" else 1)
				return
			continue
		if not joined and not server:
			joined = true
			lan.toggle_ready()
		if server and lan.lobby and lan.roster.size()==4 and lan.can_start():
			lan.begin()
		if game.number==0 or lan.lobby or lan.active.size()!=4 or game.phase!=game.Phase.PLAY:
			continue
		ticks += 1
		if ticks==1:
			print("PASS four seats ",lan.active)
			if game.arena.colors[0]==game.arena.colors[2] or game.arena.players[2].look!=6:
				await finish(game,1)
				return
		if beach:
			var bag = game.arena.beach
			if not bag:
				print("FAIL expected Muscle Beach ",game.number," ",lan.epoch," ",game.arena.layout)
				await finish(game,1)
				return
			if server and ticks==2: bag.strike(bag.HOOK+Vector2.DOWN*bag.LENGTH,1)
			if not server and ticks==35 and "--capture" in OS.get_cmdline_user_args():
				RenderingServer.frame_post_draw.connect(capture_guest,CONNECT_ONE_SHOT)
			var block = game.arena.blocks[0]
			if server and ticks==12:
				for b in game.arena.blocks: b.cooldown = 0.35
				game.arena.ring(block.position,block.FLEX_RADIUS,Color.GOLD)
			flex_seen = flex_seen or (block.flex and block.tier==2 and block.cooldown>0)
			reset_seen = reset_seen or (flex_seen and game.arena.blocks.all(func(b): return b.cooldown==0 and b.latch_age<0.32))
			var state := absi(bag.cue())
			swing = swing or state==bag.Cue.SWING
			danger = danger or (swing and state==bag.Cue.DANGER)
			rebound = rebound or (danger and bag.cue()==bag.Cue.TENSION)
			if ticks==112:
				print("Beach swing ",swing," danger ",danger," rebound ",rebound)
				print("Beach flex ",flex_seen," simultaneous reset ",reset_seen)
				if not rebound or not flex_seen or not reset_seen:
					await finish(game,1)
					return
		if not server and ticks in [15,25]:
			var event := InputEventKey.new()
			event.keycode = game.arena.settings.bindings.slots[0][3]
			event.physical_keycode = event.keycode
			event.pressed = ticks==15
			Input.parse_input_event(event)
		if game.arena.players[2].velocity.y < -100:
			jumped = true
		if server and ticks==50:
			for p in game.arena.players:
				lan.game.arena.summon(p,game.arena.K.PLATE)
				if not p.item:
					print("FAIL summon ",p.dead," ",p.stun)
					await finish(game,1)
					return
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

func capture_guest():
	guest_frame = root.get_texture().get_image()

func finish(scene,code):
	if guest_frame:
		assert(guest_frame.save_png("res://.godot/beach-guest.png")==OK)
	scene.lan.leave()
	scene.queue_free()
	await create_timer(0.35).timeout
	quit(code)
