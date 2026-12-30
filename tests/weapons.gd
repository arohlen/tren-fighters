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
	var nearby = arena.spawn_weapon(K.DUMBBELL,a.position-Vector2(0,24))
	arena.network_inputs = [[0.0,16,Vector2.UP],arena.NEUTRAL]
	arena._physics_process(DT)
	check(a.item == nearby,"pickup takes a nearby weapon")
	arena._physics_process(DT)
	check(a.item == nearby,"holding pickup keeps the weapon")
	arena.network_inputs[0][1] = 0
	arena._physics_process(DT)
	arena.spawn_weapon(K.PLATE,a.position-Vector2(0,24))
	arena.network_inputs[0][1] = 16
	arena._physics_process(DT)
	check(not a.item and nearby.thrown and nearby.velocity == Vector2.RIGHT*740,"second pickup throws forward even near another weapon")
	await reset()
	var hashes := {}
	for cue in arena.sfx.LAYERS:
		var clip = arena.sfx.clips[cue]
		var data: PackedByteArray = clip.data
		var peak := 0
		for i in range(0,data.size(),2):
			peak = maxi(peak,absi(data.decode_s16(i)))
		if peak>1000 and peak<32767:
			hashes[hash(data)] = true
	check(hashes.size()==arena.sfx.LAYERS.size(),"distinct non-silent audio clips without clipping")
	for kind in [K.NUGGET,K.RAGE]:
		await reset()
		cues.clear()
		a.position.x = 310
		arena.enabled = [kind]
		for i in 12:
			await physics_frame
			a.step(DT,0,false,i==0)
			arena.blocks[0].bump(a)
		check(cues==[&"legend"] and arena.blocks[0].tier==2,"single legendary reveal "+K.keys()[kind])
		if kind==K.NUGGET:
			check(arena.blocks[0].flex,"Nugget always flexes")
		var dropped = arena.weapons[0]
		dropped.position = a.position-Vector2(0,24)
		check(dropped.take(a) and cues.back()==&"grip","legendary grip "+K.keys()[kind])
	await reset()
	a.position.x = 310
	arena.enabled = [K.PRE]
	for i in 12:
		await physics_frame
		a.step(DT,0,false,i==0)
		arena.blocks[0].bump(a)
	check(arena.weapons.size()==1 and arena.weapons[0].kind==K.PRE,"jump from below draws enabled weapon")
	check(a.position.y>=593.9 and a.velocity.y>=0,"solid block stops upward movement")
	await tick(120)
	check(arena.weapons[0].is_on_floor() and arena.weapons[0].bounced,"bounce and settle")
	check(arena.blocks[0].cooldown>3.9,"block locked")
	await tick(481)
	check(arena.blocks[0].cooldown==0,"block recharged")
	await tick(1300)
	check(arena.weapons.is_empty(),"ground expiry")
	await reset()
	var counts := [0,0,0]
	for i in 10000:
		counts[Weapon.TIERS[Weapon.roll(K.values())]] += 1
	check(abs(counts[0]-6000)<350 and abs(counts[1]-3000)<350 and abs(counts[2]-1000)<350,"weighted tiers")
	check(Weapon.roll([K.NUGGET])==K.NUGGET,"disabled tiers redistribute")
	for k in K.values():
		arena.summon(a,k)
		check(a.item.kind==k,"shortcut "+Weapon.TITLES[k])
	await reset()
	equip(K.DUMBBELL).fire()
	check(a.item==null and arena.shots.size()==1,"dumbbell spends immediately")
	await tick(40)
	check(b.dead,"dumbbell direct hit")
	await reset()
	a.position.x = 100
	a.facing = -1
	equip(K.DUMBBELL).fire()
	await tick(45)
	check(a.dead,"wall rebound can eliminate thrower")
	await reset()
	equip(K.PLATE).fire()
	check(arena.shots.back().mode==arena.shots.back().Mode.DISC,"standing disc")
	await tick(24)
	check(b.dead,"disc hits")
	await reset()
	arena.blocks[0].position = Vector2(875,610)
	a.step(DT,0,true,false)
	equip(K.PLATE).fire()
	var roll = arena.shots.back()
	await tick(40)
	check(roll.mode==roll.Mode.ROLL and b.dead and absf(roll.position.y-614)<2,"rolling plate follows floor")
	await tick(48)
	check(roll.rebounds==1,"roll reflects off wall")
	await reset()
	a.step(DT,0,false,true)
	equip(K.PLATE).fire()
	var dive = arena.shots.back()
	check(dive.mode==dive.Mode.DIVE and dive.velocity.y>0,"airborne dive")
	await tick(8)
	check(dive.rebounds==1 and dive.velocity.y<0,"diving plate bounces")
	await reset()
	b.position.x = 555
	var bar = equip(K.BARBELL)
	check(absf(bar.position.y-a.neck_position().y-a.position.y)<9,"bar rests at shoulders")
	bar.fire()
	await tick(26)
	check(not b.dead,"barbell windup")
	b.shield = true
	b.rage = 12
	await tick(40)
	check(bar.spinning() and is_zero_approx(bar.rotation) and absf(bar.turn())>TAU,"fighter turns around the vertical axis")
	check(not b.shield and not b.dead,"one spin breaks shield once")
	await tick(66)
	check(a.item==bar and a.stun>0,"barbell retained through dizziness")
	a.velocity.x = 95
	await tick(1)
	check(a.tumble==0 and a.lean==0 and a.neck_position().x==0,"spin recovery stays upright with momentum")
	await tick(75)
	check(not a.spin_recovery and a.tumble==0,"spin finishes upright")
	bar.fire()
	await tick(35)
	check(b.dead,"second spin eliminates")
	await reset()
	equip(K.BARBELL).fire()
	arena.network_inputs = [[-1.0,0,Vector2.ZERO],arena.NEUTRAL]
	for i in 135:
		await physics_frame
		arena._physics_process(DT)
	check(a.spin_recovery and a.velocity.x<0,"moving into spin recovery")
	var released_x: float = a.position.x
	arena.network_inputs[0] = arena.NEUTRAL
	for i in 24:
		await physics_frame
		arena._physics_process(DT)
	check(a.spin_recovery and absf(a.position.x-released_x)<7 and a.velocity.x==0 and a.stride<0.03,"stick release stops walking during recovery")
	await reset()
	var bell = equip(K.KETTLEBELL)
	for direction in [-1,1]:
		a.facing = direction
		bell.aim = Vector2(direction,0)
		bell.sync_grip()
		check(a.near_hand_carry() and is_equal_approx(a.grip_position().x,-6.0*direction),"kettlebell uses dumbbell carry side")
		check(bell.to_global(Vector2(0,-13)*Weapon.BELL_SCALE).is_equal_approx(a.to_global(a.grip_position())),"handle meets near hand")
	bell.fire()
	await tick(37)
	check(a.position.x>580 and a.item==bell and b.dead,"kettlebell carries attacker through swing")
	var distances := []
	for axis in [0.0,1.0]:
		await reset()
		b.position.x = 1000
		a.velocity.x = axis*a.SPEED
		var start: float = a.position.x
		var swing = equip(K.KETTLEBELL)
		swing.fire()
		var lowest := -INF
		for i in 58:
			await physics_frame
			arena.advance_weapons(DT)
			a.step(DT,axis,false,false)
			var center := swing.to_global(Vector2(0,6)*Weapon.BELL_SCALE) as Vector2
			lowest = maxf(lowest,center.y+15*Weapon.BELL_SCALE-a.position.y)
		distances.append(a.position.x-start)
		check(lowest<=0,"bell stays above feet")
	print("Standing and running swing distances ",distances)
	check(absf(distances[0]-distances[1])<1,"running does not extend kettlebell lunge")
	await reset()
	arena.network_inputs = [[0.0,32,Vector2.ZERO],arena.NEUTRAL]
	var shaker = equip(K.SHAKER)
	var high := INF
	var low := -INF
	for i in 125:
		arena._physics_process(DT)
		high = minf(high,shaker.position.y)
		low = maxf(low,shaker.position.y)
	check(low-high>20,"hand visibly shakes bottle")
	arena.network_inputs[0][1] = 0
	arena._physics_process(DT)
	check(a.item.phase==Weapon.Phase.POUR and arena.shots[0].power==1,"charged spray releases from held shaker")
	check(arena.shots[0].position.is_equal_approx(a.item.to_global(Weapon.SPOUT)),"spray starts at nozzle")
	await tick(20)
	check(b.dead,"spray connects")
	await tick(12)
	check(not a.item and arena.shots.size()==1,"shaker spent once after discharge")
	await reset()
	b.rage = 12
	b.shield = true
	var tap = equip(K.SHAKER)
	tap.fire()
	tap.discharge()
	await tick(34)
	check(not b.shield and not b.dead,"one burst can only hit once")
	await reset()
	arena.blocks[0].position = Vector2(595,589)
	await tick(2)
	var blocked = equip(K.SHAKER)
	blocked.fire()
	blocked.discharge()
	await tick(34)
	check(not b.dead,"solid crate stops the spray")
	await reset()
	equip(K.SHAKER).fire()
	await tick(190)
	check(not a.item and a.stun>0 and a.foam>0 and not a.dead,"overcharge knocks down")
	await reset()
	equip(K.PRE).fire()
	await tick(12)
	a.receive(a.Strike.PUNCH,1)
	check(a.item and a.item.phase==a.item.Phase.IDLE and a.boost==0,"punch interrupts consumption")
	await reset()
	equip(K.PRE).fire()
	await tick(50)
	check(a.boost>7 and a.tempo()==1.5 and not a.item,"pre-workout consumed")
	var syringe = equip(K.RAGE)
	syringe.fire()
	await tick(40)
	var tip: Vector2 = syringe.to_global(Vector2(17,0)*Weapon.SYRINGE_SCALE)
	var thigh: Vector2 = a.to_global(a.hip_position()+a.raised_knee()*0.58)
	check(tip.distance_to(thigh)<3 and not a.shield,"Tren Rage reaches the thigh before activation")
	await tick(35)
	check(a.rage>11 and a.shield and a.boost>0,"different buffs stack")
	a.tick_buffs(7.5)
	check(a.crash>0 and a.boost==0,"crash after boost")
	arena.weapon_hit(a)
	check(not a.dead and not a.shield and a.rage>0,"first hit absorbed")
	arena.weapon_hit(a)
	check(a.dead,"second hit kills")
	await reset()
	arena.summon(b,K.BARBELL)
	equip(K.SALTS).fire()
	check(not a.item and not b.item and not b.dead and b.velocity.x>1000 and a.velocity.y<0,"salts disarm and launch")
	await reset()
	a.rage = 12
	a.shield = true
	a.position.y = 700
	arena.resolve()
	check(a.dead,"ring-out bypasses shield")
	await reset()
	var discard = equip(K.BARBELL)
	discard.toss()
	await tick(25)
	check(not b.dead and b.stun>0 and not discard.take(a) and discard.awaiting_landing,"discard knocks down without becoming catchable")
	await reset()
	var interrupted = equip(K.RAGE)
	interrupted.fire()
	await tick(35)
	a.receive(a.Strike.KICK,1)
	check(a.item==null and not a.shield and interrupted.phase==interrupted.Phase.IDLE,"kick interrupts Tren Rage")
	await reset()
	a.boost = 8
	for i in 20:
		await physics_frame
		a.step(DT,-1,false,false)
	check(is_equal_approx(a.velocity.x,-648),"boosted movement speed")
	a.step(DT,0,false,true)
	check(is_equal_approx(a.velocity.y,-800*sqrt(1.3)),"boosted jump height")
	for kind in K.values():
		await reset()
		var held = equip(kind)
		var unchanged := true
		for side in [-1,1]:
			a.facing = side
			held.aim = Vector2(side,0)
			a.look = 0
			held.sync_grip()
			var original: Transform2D = held.global_transform
			a.look = a.Gear.SKIP
			var offset: Vector2 = a.carry_art_offset()
			held.sync_grip()
			unchanged = unchanged and held.global_transform.is_equal_approx(original) and offset.is_finite() and offset.x*side>=0
		check(unchanged,"Skipper preserves both gameplay grips for "+K.keys()[kind])
	arena.queue_free()
	await create_timer(0.25).timeout
	quit(int(failures>0))
