extends SceneTree

const Weapon = preload("res://weapon.gd")
const K = Weapon.Kind
var arena
var a
var b
var failures := 0
var cues: Array[StringName] = []
const DT = 1.0/120

func check(ok: bool, label: String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures += 1

func reset():
	if arena:
		arena.queue_free()
	arena = load("res://arena.tscn").instantiate()
	root.add_child(arena)
	arena.sfx.triggered.connect(func(cue): cues.append(cue))
	arena.set_physics_process(false)
	a = arena.players[0]
	b = arena.players[1]
	a.position = Vector2(500,630)
	b.position = Vector2(660,630)
	await tick(3)

func tick(n):
	for i in n:
		await physics_frame
		arena.advance_weapons(DT)
		for p in arena.players:
			p.step(DT,0,false,false)
		arena.resolve()

func equip(kind):
	var w = arena.spawn_weapon(kind,a.position-Vector2(0,30))
	w.take(a)
	return w

func _initialize():
	run.call_deferred()

func run():
	await reset()
	var nearby = arena.spawn_weapon(K.PISTOL,a.position-Vector2(0,24))
	arena.network_inputs = [[0.0,16,Vector2.UP],arena.NEUTRAL]
	arena._physics_process(DT)
	check(a.item == nearby,"pickup takes a nearby weapon")
	arena._physics_process(DT)
	check(a.item == nearby,"holding pickup keeps the weapon")
	arena.network_inputs[0][1] = 0
	arena._physics_process(DT)
	arena.spawn_weapon(K.SHOTGUN,a.position-Vector2(0,24))
	arena.network_inputs[0][1] = 16
	arena._physics_process(DT)
	check(not a.item and nearby.thrown and nearby.velocity == Vector2.RIGHT*740,"second pickup throws forward even near another weapon")
	await reset()
	equip(K.GRENADE).toss()
	var live = arena.shots[0]
	await tick(34)
	check(live.velocity.x < 0 and not b.dead, "grenade rebounds off opponent")
	arena.pickup_nearest(b)
	check(b.item != null and live.is_queued_for_deletion(), "opponent catches live grenade")
	var caught_time: float = b.item.fuse
	await tick(5)
	b.item.aim = Vector2.LEFT
	b.item.sync_grip()
	b.item.fire()
	live = arena.shots.back()
	check(is_equal_approx(live.lifetime,caught_time-5*DT), "rethrow preserves countdown")
	await tick(30)
	arena.pickup_nearest(a)
	check(a.item != null and a.item.fuse < caught_time, "original thrower catches return")
	await tick(120)
	check(a.dead and not a.item and cues.count(&"blast")==1, "held grenade expires once")
	await reset()
	equip(K.GRENADE).fire()
	await tick(3)
	arena.pickup_nearest(a)
	check(a.item != null and a.item.fuse > 0, "thrower can recover own grenade")
	var dropped = a.item
	dropped.release(1)
	await tick(5)
	check(is_equal_approx(dropped.fuse,1.45-8*DT), "dropped grenade stays live")
	await reset()
	var hashes := {}
	for clip in arena.sfx.clips.values():
		var data: PackedByteArray = clip.data
		var peak := 0
		for i in range(0,data.size(),2):
			peak = maxi(peak,absi(data.decode_s16(i)))
		if peak>1000 and peak<32767:
			hashes[hash(data)] = true
	check(hashes.size()==arena.sfx.LAYERS.size(),"distinct non-silent audio clips without clipping")
	a.position.x = 310
	arena.enabled = [K.LASER]
	for i in 12:
		await physics_frame
		a.step(DT,0,false,i==0)
		arena.blocks[0].bump(a)
	check(arena.weapons.size()==1 and arena.weapons[0].kind==K.LASER,"jump from below draws enabled weapon")
	check(a.position.y>=593.9 and a.velocity.y>=0,"solid block stops upward movement")
	await tick(120)
	check(arena.weapons[0].is_on_floor() and arena.weapons[0].bounced,"bounce and settle")
	check(arena.blocks[0].cooldown>3.9,"block locked")
	await tick(481)
	check(arena.blocks[0].cooldown==0,"block recharged")
	await tick(1300)
	check(arena.weapons.is_empty(),"ground expiry")
	await reset()
	var first = equip(K.PISTOL)
	var second = equip(K.SHOTGUN)
	check(not first.holder and a.item==second,"swap drops previous")
	second.ammo = 0
	cues.clear()
	second.fire()
	check(cues.size()==1 and cues.has(&"empty"),"empty weapon clicks only")
	check(arena.shots.is_empty(),"empty click")
	second.toss()
	await tick(28)
	check(not b.dead and b.stun>0.4 and not a.item,"nonlethal thrown empty weapon")
	await reset()
	var sword = equip(K.SWORD)
	sword.toss()
	await tick(26)
	check(b.dead and not a.dead and not sword.thrown,"thrown sword eliminates opponent")
	for kind in [K.SHOTGUN,K.SNIPER]:
		await reset()
		var gun = equip(kind)
		var start = a.position.x
		gun.fire()
		await tick(20)
		check(a.position.x < start-(100 if kind==K.SHOTGUN else 75),K.keys()[kind]+" stronger recoil")
		check(not a.is_on_floor() and a.position.y<620,K.keys()[kind]+" airborne recoil")
	await reset()
	var left = equip(K.SHOTGUN)
	left.aim = Vector2.LEFT
	left.sync_grip()
	left.fire()
	await tick(20)
	check(a.position.x>525,"recoil follows aim instead of facing")
	await tick(45)
	left.ammo = 0
	var resting = a.position
	left.fire()
	await tick(18)
	check(a.position.is_equal_approx(resting),"no recoil on empty click")
	for k in K.values():
		await reset()
		if k==K.NUGGET:
			var snack = equip(k)
			snack.fire()
			check(arena.conversion.sequence==1 and not arena.conversion.marks[1],"nugget pulse respects range")
			continue
		if k==K.SWORD:
			b.position.x = 550
		var w = equip(k)
		cues.clear()
		if k==K.ROCKET:
			w.fire()
			check(cues.is_empty(),"blocked launch silent")
			check(w.ammo==1 and arena.shots.is_empty(),"standing cannot launch")
			await brace()
			check(a.shouldering() and w.position.y<a.position.y-20,"launcher raised")
		w.fire()
		var expected = [&"snap",&"thump",&"chatter",&"crack",&"launch",&"lob",&"slash",&"zap"][k]
		check(cues.count(expected)==1 and cues.front()==expected,K.keys()[k]+" plays once")
		if k!=K.GRENADE and k!=K.SWORD:
			var tip = [Vector2(20.5,-2),Vector2(34.5,-2),Vector2(30.5,-1.5),Vector2(46.5,-1.5),Vector2(29.5,-1.5),null,null,Vector2(35,-2)][k]
			check(arena.shots.all(func(s): return s.position.is_equal_approx(w.position+tip)),K.keys()[k]+" starts at sprite tip")
		if k==K.GRENADE:
			check(not a.item and w.is_queued_for_deletion() and arena.shots.size()==1,"grenade consumed on use")
		else:
			check(w.ammo==[5,1,19,0,0,0,-1,2][k],K.keys()[k]+" ammo")
		if k==K.SHOTGUN:
			check(arena.shots.size()==5,"spread")
		if k==K.SNIPER:
			await tick(1)
			check(not b.dead and arena.shots.size()==1 and arena.shots[0].position.x>w.position.x+46.5,"sniper travels before hit")
		if k==K.GRENADE:
			await tick(92)
			check(arena.shots[0].rebounds>0 and not b.dead,"grenade bounces before fuse")
			await tick(75)
			b.position = arena.shots[0].position+Vector2(0,20)
		if k==K.ROCKET:
			await tick(20)
			check(not a.is_on_floor() and a.position.y<610,"launcher lifts crouched shooter")
		await tick(90)
		if k==K.ROCKET:
			check(a.position.x<370,"rocket kickback")
			check(cues.has(&"boom"),"rocket explosion audio")
		if k==K.GRENADE:
			check(cues.has(&"bounce") and cues.has(&"blast"),"grenade bounce and blast audio")
		if k==K.SWORD:
			check(cues.has(&"clang"),"sword contact audio")
		check(b.dead and not a.dead,K.keys()[k]+" elimination")
	await reset()
	var diagonal = equip(K.PISTOL)
	diagonal.aim = Vector2(-1,-1).normalized()
	diagonal.sync_grip()
	diagonal.fire()
	check(arena.shots[0].position.is_equal_approx(diagonal.to_global(Vector2(20.5,2))),"mirrored diagonal tip")
	await reset()
	b.position.x = 532
	await tick(2)
	equip(K.SNIPER).fire()
	await tick(2)
	check(b.dead,"close target inside sprite reach")
	await reset()
	var grenade = equip(K.GRENADE)
	grenade.toss()
	check(not a.item and grenade.is_queued_for_deletion() and arena.shots.size()==1,"throw also uses grenade")
	await reset()
	var laser = equip(K.LASER)
	laser.aim = Vector2.LEFT
	cues.clear()
	laser.fire()
	await tick(120)
	check(cues.has(&"ricochet"),"laser reflection audio")
	check(a.dead,"ricochet self elimination")
	await reset()
	b.position.x = 1100
	var fast = equip(K.ROCKET)
	await brace()
	fast.fire()
	var missile = arena.shots[0]
	await tick(24)
	check(is_equal_approx(missile.velocity.length(),1200),"rocket gains speed")
	await tick(26)
	check(is_equal_approx(missile.velocity.length(),1950),"rocket reaches speed cap")
	await tick(6)
	check(b.dead and not a.dead,"full speed rocket hits distant fighter")
	await reset()
	var rocket = equip(K.ROCKET)
	await brace()
	rocket.aim = Vector2.DOWN
	rocket.sync_grip()
	rocket.fire()
	await tick(15)
	check(a.dead,"explosive self elimination")
	await reset()
	for k in K.values():
		arena.summon(b,k)
		check(b.item.kind==k and b.item.ammo==Weapon.CAPACITY[k],"summon "+K.keys()[k])
	await tick(2)
	check(arena.weapons.size()==1,"summoning replaces previous weapon")
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = KEY_5
	arena._unhandled_key_input(event)
	check(a.item.kind==K.ROCKET,"shortcut 5 equips launcher")
	await physics_frame
	a.step(DT,0,true,true)
	a.item.fire()
	check(not a.is_on_floor() and arena.shots.is_empty(),"jump cancels bracing")
	arena.explode(b.position+Vector2(140,-32),true)
	check(b.dead and not a.dead,"larger rocket blast")
	for kind in [K.PISTOL,K.MACHINE]:
		for margin in [-1,1]:
			await reset()
			a.position.x = 350
			await tick(2)
			var gun = equip(kind)
			var limit := 350 if kind==K.PISTOL else 420
			b.position.x = gun.projectile_origin().x+limit+13+margin
			await tick(2)
			gun.fire()
			# Isolate distance from random spread.
			var shot = arena.shots[0]
			shot.velocity = Vector2.RIGHT*shot.velocity.length()
			await tick(80)
			check(b.dead==(margin<0) and arena.shots.is_empty(),K.keys()[kind]+" range margin "+str(margin))
	quit(int(failures>0))

func brace():
	for i in 20:
		await physics_frame
		a.step(DT,0,true,false)
