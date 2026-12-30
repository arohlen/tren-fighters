extends SceneTree

var game
var failures := 0
var cues := []

func check(ok: bool, label: String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures += 1

func _initialize():
	run.call_deferred()

func tick(count: int):
	for i in count:
		await physics_frame
		game._physics_process(1.0/120.0)

func key(code: Key):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_key_input(event)

func run():
	game = load("res://match.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var first = game.arena
	var pos = first.players[0].position
	check(game.target==5 and game.duration==60 and game.scores==[0,0],"match defaults")
	await tick(370)
	check(game.phase==game.Phase.COUNTDOWN and first.players[0].position==pos,"countdown freezes movement")
	await tick(game.remaining)
	check(game.phase==game.Phase.PLAY and not game.overlay.visible,"HUD-free play")
	first.summon(first.players[0],first.K.PLATE)
	first.players[0].item.fire()
	first.eliminate(first.players[1])
	await tick(1)
	check(game.scores==[0,0] and game.phase==game.Phase.SURVIVAL and Engine.time_scale==1.0,"normal speed without early point")
	var plate = first.shots[0]
	var x = plate.position.x
	await tick(1)
	check(plate.position.x!=x and not game.overlay.visible,"projectiles continue without overlay")
	await tick(358)
	check(game.winner==-1 and game.scores==[0,0],"no score before final survival tick")
	await tick(1)
	check(game.phase==game.Phase.RESULT and game.overlay.visible and game.scores==[1,0],"score after three seconds")
	var prior = game.last
	await tick(game.remaining+1)
	check(game.number==2 and game.last!=prior and game.scores==[1,0],"next layout and score")
	check(not is_instance_valid(first) and game.arena.weapons.is_empty() and game.arena.shots.is_empty() and game.arena.blocks.all(func(block): return block.cooldown==0),"round cleanup")
	await tick(game.remaining)
	game.arena.players[0].position = Vector2(70,700)
	game.arena.players[1].position = Vector2(1200,700)
	await tick(1)
	check(game.winner==-1 and game.phase==game.Phase.RESULT and game.scores==[1,0],"simultaneous falls draw")
	await tick(240)
	await tick(game.remaining)
	game.remaining = 1
	game.arena.eliminate(game.arena.players[1])
	await tick(360)
	check(game.phase==game.Phase.SURVIVAL and game.remaining==1,"full window after last tick elimination")
	game.arena.players[0].position = Vector2(70,700)
	await tick(1)
	check(game.phase==game.Phase.RESULT and game.winner==-1 and game.scores==[1,0],"last tick fall cancels point")
	await tick(240)
	await tick(game.remaining)
	var survivor = game.arena.players[0]
	game.arena.eliminate(game.arena.players[1])
	await tick(30)
	survivor.position = Vector2(120,400)
	game.arena.summon(survivor,game.arena.K.DUMBBELL)
	survivor.item.aim = Vector2.LEFT
	survivor.item.fire()
	var rebound = game.arena.shots.back()
	rebound.rebounds = 1
	rebound.position = survivor.position-Vector2(0,32)
	await tick(2)
	check(survivor.dead and game.phase==game.Phase.RESULT and game.winner==-1 and game.scores==[1,0],"survivor can attack and lose the point to a rebound")
	await tick(game.remaining)
	game.arena.sfx.triggered.connect(func(cue): cues.append(cue))
	await tick(game.remaining)
	for i in 7200:
		game.finish_tick()
	check(cues.count(&"warning")==5 and cues.back()==&"timeout","five final beeps and timeout")
	check(game.phase==game.Phase.RESULT and game.timeout and game.scores==[1,0],"timeout awards no points")
	await tick(240)
	game.scores[1] = 4
	await tick(game.remaining)
	game.arena.eliminate(game.arena.players[0])
	await tick(361)
	check(game.phase==game.Phase.FINISHED and game.scores==[1,5],"first to five")
	key(KEY_SPACE)
	check(game.scores==[0,0] and game.number==1,"rematch resets")
	key(KEY_P)
	check(game.arena.practice and not game.overlay.visible,"practice toggle")
	key(KEY_R)
	check(game.arena.practice,"practice reset")
	key(KEY_P)
	check(not game.arena.practice and game.number==1,"return to match")
	game.seats = 4
	game.start_match()
	await tick(game.remaining+1)
	game.arena.eliminate(game.arena.players[1])
	game.arena.eliminate(game.arena.players[2])
	await tick(1)
	check(game.phase==game.Phase.PLAY,"two survivors keep playing")
	game.arena.eliminate(game.arena.players[0])
	await tick(361)
	check(game.scores==[0,0,0,1],"four-player winner")
	game.start_match()
	var maps := [game.last]
	for i in game.maps.size()*4-1:
		maps.append(game.next_map())
	var valid := true
	for i in maps.size():
		if i>0 and maps[i]==maps[i-1]:
			valid = false
		if i%game.maps.size()==0:
			var cycle := maps.slice(i,i+game.maps.size())
			cycle.sort()
			valid = valid and cycle==range(game.maps.size())
	check(valid,"complete shuffled cycles without repeats")
	quit(int(failures>0))
