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
	ui.rows[0][2].select(game.arena.Fighter.Gear.NATURAL)
	ui.hazards.select(1)
	ui.host_pressed(true)
	check(not game.arena.hazards and game.arena.players[0].look==game.arena.Fighter.Gear.NATURAL,"local setup")
	check(game.arena.Fighter.Gear.RASTA_TAM>=game.arena.LOOKS.size(),"conversion hat stays outside selectable roster")
	game.seats = 4
	for layout in game.arena.MAPS.size():
		game.replace_stage(false,layout)
		var a = game.arena
		var t = a.terrain
		for i in 4:
			a.players[i].look = (layout*4+i)%a.LOOKS.size()
		for tick in 20:
			await physics_frame
			a._physics_process(1.0/120)
		check(t.elapsed==0 and a.players.all(func(p): return p.is_on_floor() and not p.dead),"safe spawns "+a.MAPS[layout])
		a.hazards = true
		var p = a.players[0]
		match layout:
			0:
				for slot in [0,1]:
					var actor = a.players[slot]
					actor.anim = actor.Strike.PUNCH
					actor.wind = 1.0
					actor.idle_seconds = 3.2
					actor._physics_process(0.01)
					check(actor.idle_seconds>3.2,"idle resumes after punch "+a.LOOKS[slot])
					actor.velocity.x = 50
					actor._physics_process(0.01)
					check(actor.idle_seconds==0,"movement interrupts idle "+a.LOOKS[slot])
					actor.velocity.x = 0
					actor.victory = 0.01
					actor._physics_process(0.02)
					check(actor.victory==0,"win pose ends "+a.LOOKS[slot])
				const Power = preload("res://powerlifter.gd")
				p.look = p.Gear.POWER
				a.eliminate(p)
				var power_doll = a.get_child(-1)
				var verdict = power_doll.get_children().filter(func(node): return node is Power)[0]
				var props = power_doll.get_children().filter(func(node): return node is RigidBody2D and not node.has_node("Limb"))
				check(props.size()==3 and props[0].angular_velocity*props[2].angular_velocity<0,"Powerlifter drops beard and independent wrist wraps")
				check(verdict.impact<0,"judges wait for landing")
				await create_timer(0.85).timeout
				check(verdict.impact>=0.54,"red lights follow the impact")
				var bro = a.players[1]
				var goblin = a.players[2]
				goblin.look = a.Fighter.Gear.GOBLIN
				bro.look = a.Fighter.Gear.BRO
				a.eliminate(bro)
				var parts = a.get_children().slice(-3)
				check(parts.map(func(prop): return prop.piece)==a.Fighter.Gear.Piece.values(),"Gym Bro drops cap, headphones and chain separately")
				check(parts[0].linear_velocity!=parts[1].linear_velocity and parts[1].linear_velocity!=parts[2].linear_velocity,"independent accessory motion")
				check(goblin.heat==2,"goblin aura grows after elimination")
				a.eliminate(goblin)
				check(a.get_child(-1).style==a.Fighter.Gear.GOBLIN,"goblin prop detaches")
				var sarm = a.players[3]
				sarm.look = a.Fighter.Gear.SARM
				a.eliminate(sarm)
				var curls = a.get_child(-2)
				var bud = a.get_child(-1)
				check(not curls.earbud and bud.earbud and curls.angular_velocity*bud.angular_velocity<0,"SARM curls and earbud separate")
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
	game.replace_stage(false,0)
	var stage = game.arena
	stage.set_physics_process(false)
	var veteran = stage.players[0]
	const Old = preload("res://old_school.gd")
	veteran.look = veteran.Gear.OLD_SCHOOL
	veteran.position = Vector2(510,630)
	stage.eliminate(veteran)
	var doll = stage.get_child(-1)
	var drops = func(): return doll.get_children().filter(func(node): return node is Old).map(func(prop): return prop.part)
	check(drops.call()==[Old.Part.HAIR,Old.Part.BAND],"Old School drops hair and band separately")
	await create_timer(0.8).timeout
	check(not drops.call().has(Old.Part.STACHE),"moustache stays attached during the fall")
	await create_timer(0.85).timeout
	check(drops.call().count(Old.Part.STACHE)==1,"moustache peels off once after a pause")
	var rat = stage.players[1]
	rat.look = rat.Gear.RAT
	check(stage.LOOKS[rat.look]=="Gym Rat" and rat.look!=rat.Gear.RASTA_TAM,"Gym Rat has a distinct roster slot")
	stage.summon(rat,stage.K.SHAKER)
	rat.item.position = rat.position+Vector2.LEFT*18
	rat.item.release(1)
	check(rat.rat.sniff>0 and rat.rat.scent<0,"Gym Rat smells a dropped shaker")
	rat.velocity.x = -300
	rat.facing = -1
	for tick in 60:
		rat.rat.tick(rat,1.0/120)
	check(rat.rat.sway>1,"tail trails a leftward run")
	rat.velocity.x = 300
	rat.facing = 1
	rat.rat.tick(rat,1.0/120)
	check(rat.rat.sway>0,"tail keeps momentum on reversal")
	for tick in 60:
		rat.rat.tick(rat,1.0/120)
	check(rat.rat.sway<0,"tail settles after reversal")
	var bulk = stage.players[2]
	bulk.look = bulk.Gear.BULK
	bulk.position = Vector2(510,630)
	check(stage.LOOKS[bulk.look]=="The Bulk" and bulk.collider.shape.size==Vector2(26,64),"Bulk keeps standard hitbox")
	rat.position = Vector2(300,630)
	stage.summon(rat,stage.K.NUGGET)
	check(bulk.bulk.hungry>0 and bulk.bulk.gaze<0,"Bulk reacts to another player's nugget")
	bulk.velocity.x = 360
	for tick in 45:
		bulk.bulk.tick(bulk,1.0/120)
	check(bulk.bulk.lag.x<0,"belly trails a run")
	bulk.velocity = Vector2.ZERO
	for tick in 180:
		bulk.bulk.tick(bulk,1.0/120)
	check(bulk.bulk.lag.length()<0.1,"belly settles after stopping")
	var cut = stage.players[3]
	cut.look = cut.Gear.CUT
	cut.position = Vector2(620,630)
	cut.facing = 1
	bulk.step(1.0/120,0,false,false)
	bulk.idle_seconds = 4.5
	cut.cut.tick(cut,0.01)
	check(cut.cut.attention>0 and cut.cut.side==-1 and cut.facing==1,"Cutting Phase looks at The Bulk without turning aim")
	cut.position.x = 960
	cut.cut.tick(cut,1.0)
	check(cut.cut.attention==0,"distant burger does not attract Cutting Phase")
	stage.summon(bulk,stage.K.NUGGET)
	check(cut.cut.attention>1 and cut.cut.side==-1,"Cutting Phase spots a nugget pickup")
	check(cut.collider.shape.size==Vector2(26,64),"Cutting Phase keeps standard hitbox")
	stage.eliminate(bulk)
	var spill = stage.get_child(-1).get_child(-1)
	await create_timer(1.45).timeout
	check(spill.count==6,"food spills before the final nugget")
	await create_timer(0.65).timeout
	check(spill.count==7,"one delayed nugget follows the spill")
	stage.eliminate(cut)
	const Ghost = preload("res://cut_ghost.gd")
	var ghost = stage.get_child(-1).get_children().filter(func(node): return node is Ghost)[0]
	await create_timer(0.85).timeout
	check(ghost.age>0,"ghost rises after landing")
	await create_timer(2.6).timeout
	check(not is_instance_valid(ghost),"ghost leaves after the burger")
	game.replace_stage(false,0)
	var gym = game.arena
	gym.set_physics_process(false)
	var skipper = gym.players[0]
	var rival = gym.players[1]
	skipper.look = skipper.Gear.SKIP
	skipper.position = Vector2(220,630)
	skipper.facing = -1
	rival.look = rival.Gear.CUT
	rival.position = Vector2(350,630)
	await physics_frame
	skipper.step(0.01,0,false,false)
	skipper._physics_process(0.01)
	check(skipper.skipper.compare>0 and skipper.skipper.rival==1 and skipper.facing==-1,"arm comparison leaves aim alone")
	skipper.step(0.01,1,false,false)
	skipper._physics_process(0.01)
	check(skipper.skipper.compare==0 and skipper.collider.shape.size==Vector2(26,64),"Skipper can interrupt pose with standard hitbox")
	gym.summon(skipper,gym.K.BARBELL)
	skipper._physics_process(0.01)
	check(skipper.skipper.check>0,"barbell prompts a nervous glance")
	skipper.item.release(1)
	gym.eliminate(skipper)
	var legs = gym.get_child(-1).get_child(-1)
	await create_timer(0.8).timeout
	check(legs.position.x*legs.side>10 and legs.side==-skipper.facing and legs.collision_layer==0,"separated legs walk away without hitting fighters")
	await create_timer(1.25).timeout
	check(not is_instance_valid(legs),"separated legs disappear after collapse")
	var king = gym.players[2]
	king.look = king.Gear.KING
	king.position = Vector2(300,630)
	king.facing = -1
	rival.position = Vector2(420,630)
	gym.players[3].position = Vector2(970,630)
	await physics_frame
	king.step(0.01,0,false,false)
	king._physics_process(0.01)
	check(king.king.reaction==king.Gear.King.Act.OFFER and king.facing==-1,"scoop offer leaves aim alone")
	king.king.cooldown = 0
	king.king.remaining = 0
	rival.look = rival.Gear.RAT
	king._physics_process(0.01)
	check(king.king.reaction==king.Gear.King.Act.GUARD,"King guards crown from Gym Rat")
	king.king.remaining = 0
	gym.summon(rival,gym.K.SHAKER)
	king._physics_process(0.01)
	check(king.king.stare>0 and king.king.side==1,"King spots a shaker")
	gym.summon(king,gym.K.NUGGET)
	check(king.king.reaction==king.Gear.King.Act.BOW and king.collider.shape.size==Vector2(26,64),"nugget bow preserves hitbox")
	gym.eliminate(king)
	var heir = gym.get_child(-1).get_child(-1)
	await create_timer(1.6).timeout
	check(heir.landed and heir.age>1.14,"chick inherits the crown")
	await create_timer(1.65).timeout
	check(not is_instance_valid(heir),"chick exits after succession")
	quit(int(failed))
