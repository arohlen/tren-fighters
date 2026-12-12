extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

func check(ok,label):
	print("PASS " if ok else "FAIL ",label)
	failed = failed or not ok

func run():
	var game = load("res://match.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.lan.handle_key(KEY_L)
	var ui = game.lan.screen
	check(ui.selected(ui.pool)==game.arena.K.values(),"rarity headers preserve pickup IDs")
	ui.pool.id_pressed.emit(game.arena.K.PRE)
	check(not ui.selected(ui.pool).has(game.arena.K.PRE) and ui.selected(ui.pool).size()==8,"toggle pickup across tier headers")
	ui.show_rows(1)
	ui.rows[0][2].select(8)
	ui.hazards.select(1)
	ui.host_pressed(true)
	check(not game.arena.hazards and game.arena.players[0].look==8,"local setup")
	game.seats = 4
	for layout in 5:
		game.replace_stage(false,layout)
		var a = game.arena
		var t = a.terrain
		for i in 4:
			a.players[i].look = (layout*4+i)%9
		for tick in 20:
			await physics_frame
			a._physics_process(1.0/120)
		check(t.elapsed==0 and a.players.all(func(p): return p.is_on_floor() and not p.dead),"safe spawns "+a.MAPS[layout])
		a.hazards = true
		var p = a.players[0]
		match layout:
			0:
				var count = a.get_child_count()
				p.look = 7
				a.eliminate(p)
				check(a.get_child_count()==count+2,"accessory separates from ragdoll")
			1:
				p.position = Vector2(640,610)
				t.advance(4.5)
				t.contacts()
				check(not p.dead and t.bodies[5].position.y!=375 and t.bodies[0].constant_linear_velocity.x!=0,"crusher warns while machinery moves")
				t.advance(1.2)
				t.contacts()
				check(p.dead,"crusher contact")
			2:
				p.position = Vector2(640,490)
				for tick in 30:
					await physics_frame
					a._physics_process(1.0/120)
				check(t.collapse>=0 and not t.gone,"bridge warning")
				t.advance(1)
				check(t.bodies[4].collision_layer==0,"collapse removes collision")
			3:
				for side in 2:
					var x := 365 if side==0 else 915
					var fighter = a.players.filter(func(f): return absf(f.position.x-x)<1).front()
					var index = a.players.find(fighter)
					a.network_inputs = [a.NEUTRAL,a.NEUTRAL,a.NEUTRAL,a.NEUTRAL]
					a.network_inputs[index] = [0.0,1,Vector2.ZERO]
					for tick in 150:
						await physics_frame
						a._physics_process(1.0/120)
						a.network_inputs[index] = a.NEUTRAL
					check(a.blocks[side].cooldown>0,"Warehouse lower spawn jump "+str(side))
					a.network_inputs[index] = [1.0 if side==0 else -1.0,0,Vector2.ZERO]
					for tick in 28:
						await physics_frame
						a._physics_process(1.0/120)
					a.network_inputs[index] = [0.0,16,Vector2.ZERO]
					await physics_frame
					a._physics_process(1.0/120)
					check(fighter.item!=null and fighter.is_on_floor(),"Warehouse ground pickup "+str(side))
				t.blast(Vector2(640,488),28)
				check(t.gone and t.bodies[8].collision_layer==0,"blast breaks bridge")
				var snapshot = game.lan.replica.capture(game)
				t.gone = false
				t.sync()
				game.lan.replica.apply(game,snapshot,[{"peer":1},{"peer":1},{"peer":1},{"peer":1}],2)
				check(t.gone and t.bodies[8].collision_layer==0,"replica restores collision")
			4:
				t.advance(13)
				t.contacts()
				check(p.dead and t.lava()==320,"rising lava")
				t.advance(5)
				check(t.lava()==720,"lava recedes")
	quit(int(failed))
