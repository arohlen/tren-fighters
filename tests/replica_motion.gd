extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://match.tscn").instantiate()
	game.get_node("Music").free()
	root.add_child(game)
	game.phase = game.Phase.PLAY
	var host = load("res://match.tscn").instantiate()
	host.maps = [game.arena.layout]
	host.get_node("Music").free()
	root.add_child(host)
	host.phase = host.Phase.PLAY
	var replica = game.lan.replica
	var seats := [{"peer":1},{"peer":2}]
	var item = host.arena.spawn_weapon(game.arena.K.DUMBBELL,host.arena.players[0].position-Vector2(0,24))
	assert(item.take(host.arena.players[0]))
	host.arena.players[0].rage = 9.5
	host.arena.players[0].shield = true
	host.arena.players[1].boost = 6.5
	replica.apply(game,replica.capture(host),seats,3)
	assert(game.arena.players[0].shield and game.arena.players[0].rage==9.5)
	assert(game.arena.players[1].boost==6.5)
	var visual = replica.items[item.get_instance_id()]
	item.toss()
	var angle = visual.rotation
	item.rotation = angle + 0.4
	var start = visual.position
	item.position = start + Vector2(24,0)
	replica.apply(game,replica.capture(host),seats,3)
	var steps := []
	var ok := true
	for tick in range(1,5):
		var before = visual.position
		replica.animate(game,[],3,seats,1.0/120)
		steps.append(visual.position.x-before.x)
		ok = ok and visual.position.is_equal_approx(start+Vector2(6*tick,0))
		ok = ok and absf(angle_difference(visual.rotation,angle+0.1*tick)) < 0.00001
	print("Client pixels per tick ",steps)
	var user = host.arena.players[0]
	host.arena.summon(user,host.arena.K.SHAKER)
	user.item.fire()
	user.item.discharge()
	host.arena.advance_weapons(1.0/120)
	var spray = host.arena.shots.back()
	replica.apply(game,bytes_to_var(var_to_bytes(replica.capture(host))),seats,3)
	var remote = replica.items[spray.get_instance_id()]
	ok = ok and remote.drops==spray.drops and remote.radii==spray.radii
	replica.animate(game,[],3,seats,1.0/120)
	ok = ok and remote.drops!=spray.drops
	quit(0 if ok else 1)
