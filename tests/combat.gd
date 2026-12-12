extends SceneTree

const Strike = preload("res://fighter.gd").Strike
var arena
var a
var b
var failures := 0

func check(ok: bool, label: String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures += 1

func tick(count: int):
	for i in count:
		await physics_frame
		arena.advance_weapons(1.0/120)
		for p in arena.players:
			p.step(1.0/120,0,false,false,false)
		arena.resolve()

func _initialize():
	run.call_deferred()

func run():
	arena = load("res://arena.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	a = arena.players[0]
	b = arena.players[1]
	a.position.x = 598
	b.position.x = 640
	var item = arena.spawn_weapon(arena.K.PISTOL,Vector2(640,610))
	await tick(25)
	check(item.take(b),"manual pickup")
	for kind in [Strike.NONE,Strike.PUNCH,Strike.KICK]:
		b.strike(kind)
		var error := 0.0
		for i in 60:
			await physics_frame
			item.advance(1.0/120)
			b.step(1.0/120,1 if kind==Strike.NONE else 0,false,false,false)
			arena.resolve()
			error = maxf(error,item.global_position.distance_to(b.to_global(b.grip_position())))
		check(error<0.01,"grip during %s (max %.2f px)" % [["run","punch","kick"][kind],error])
	b.position.x = 640
	b.facing = -1
	await tick(1)
	a.strike(Strike.KICK)
	await tick(11)
	check(not b.item and b.stun>0.23,"disarm")
	b.strike(Strike.PUNCH)
	check(b.attack==Strike.NONE,"stun interrupts")
	await tick(32)
	check(item.position.x < 625,"weapon flies toward attacker")
	item.position = (a.position+b.position)/2-Vector2(0,24)
	check(not item.take(b),"former holder locked")
	check(item.take(a),"attacker can steal")
	item.release(1)
	await tick(61)
	item.position = a.position-Vector2(0,24)
	check(item.take(a),"pickup lock expires")
	await tick(20)
	b.position.x = 640
	a.strike(Strike.PUNCH)
	await tick(8)
	check(b.velocity.x>800 and b.stun>0.13 and a.item==item,"armed punch")
	await tick(50)
	check(b.position.x>750 and not b.dead,"nonlethal push")
	a.strike(Strike.KICK)
	await tick(60)
	check(b.stun<=0,"out of range")
	b.position.x = 640
	a.strike(Strike.PUNCH)
	b.strike(Strike.PUNCH)
	await tick(8)
	check(a.stun>0 and b.stun>0,"trade")
	await tick(60)
	a.position.x = 1090
	b.position.x = 1130
	a.strike(Strike.PUNCH)
	await tick(60)
	check(b.dead and not b.visible and b.collision_layer==0,"ring out")
	arena.eliminate(a)
	await tick(100)
	var doll = arena.get_child(-1)
	check(doll.get_child_count()==19 and doll.get_child(0).collision_layer==0,"ragdoll segments and pins")
	check(not a.item and not item.holder,"release on elimination")
	quit(int(failures>0))
