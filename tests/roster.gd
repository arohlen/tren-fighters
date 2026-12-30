extends SceneTree

# Run headless at --fixed-fps 120. Feed the arena the same frames used in LAN play.
const DT := 1.0/120
const Arena = preload("res://arena.gd")
const K = Arena.K
const STAGE = preload("res://arena.tscn")
var failed := 0
var cases := 0
var label := ""

func _initialize():
	run.call_deferred()

func check(ok: bool, action: String):
	if not ok:
		failed += 1
		print("FAIL ",label," ",action)

func tick(a,axis := 0.0,buttons := 0):
	await physics_frame
	a.network_inputs = [[axis,buttons,Vector2.ZERO],a.NEUTRAL]
	a._physics_process(DT)

func exercise(look: int, kind: int, side: int):
	label = "%s %s facing %d" % [Arena.LOOKS[look],K.keys()[kind],side]
	var a = STAGE.instantiate()
	root.add_child(a)
	a.set_physics_process(false)
	var p = a.players[0]
	p.look = look
	p.position = Vector2(510,630)
	p.facing = side
	await tick(a)
	await tick(a)
	p.idle_seconds = 5.6 if look==p.Gear.GOBLIN else 4.25
	var signature: bool = look in [p.Gear.GOBLIN,p.Gear.SARM,p.Gear.EGO]
	if signature:
		check(p.signature_time()>1,"character routine started")
	if look==p.Gear.GOBLIN:
		check(p.Gear.GoblinArt.poke(p.signature_time())>0.99,"finger seals leak before pickup")
		check(p.collider.shape.size==Vector2(26,64),"pump preserves collision size")
	check(p.can_idle_pose(),"idle eligibility")
	var w = a.spawn_weapon(kind,p.position-Vector2(0,24))
	await tick(a,0,16)
	check(p.item==w and w.holder==p and not p.can_idle_pose(),"pickup interrupts idle")
	if signature:
		check(p.signature_time()<0,"prop gone on pickup frame")
	for i in 12:
		await tick(a,side)
	check(p.velocity.x*side>0 and p.facing==side and p.stride>0,"running")
	check(w.global_position.distance_to(p.global_position)<100 and is_finite(w.rotation),"grip")
	await tick(a,0,128)
	check(p.low and p.collider.shape.size==Vector2(26,42),"crouching")
	await tick(a,0,1)
	check(p.velocity.y<0 and p.collider.shape.size==Vector2(26,64),"jump")
	await tick(a,0,64)
	check(not p.item and w.thrown and w.velocity.x==740*side,"airborne throw")
	a.summon(p,kind)
	w = p.item
	await tick(a,0,32)
	match kind:
		K.DUMBBELL,K.PLATE: check(not p.item and a.shots.size()==1,"launch")
		K.SALTS: check(not p.item,"shockwave")
		K.NUGGET: check(w.cooldown>0,"pulse")
		K.SHAKER: check(w.phase==w.Phase.CHARGE,"charging")
		K.BARBELL,K.KETTLEBELL: check(w.phase==w.Phase.WINDUP,"windup")
		K.PRE,K.RAGE: check(w.phase==w.Phase.CONSUME,"consume")
	var active := false
	for i in 80:
		await tick(a,0,32 if i<32 else 0)
		if p.item:
			active = active or p.item.phase in [p.item.Phase.ACTIVE,p.item.Phase.POUR]
	match kind:
		K.PRE: check(p.boost>0,"boost")
		K.RAGE: check(p.rage>0 and p.shield,"rage")
		K.SHAKER,K.BARBELL,K.KETTLEBELL: check(active,"active attack")
	check(not p.dead and p.position.is_finite(),"survived use")
	a.eliminate(p)
	check(p.dead and not p.visible and p.collision_layer==0 and not p.item,"elimination")
	a.queue_free()
	cases += 1

func test_duet():
	label = "earbud duet"
	var a = STAGE.instantiate()
	root.add_child(a)
	a.set_physics_process(false)
	var bro = a.players[0]
	var kid = a.players[1]
	bro.look = bro.Gear.BRO
	kid.look = kid.Gear.SARM
	bro.position = Vector2(340,630)
	kid.position = Vector2(460,630)
	await tick(a)
	await tick(a)
	kid.idle_seconds = 4.4
	check(bro.nearby_beat()<0,"music still off")
	for t in [1.32,1.88,2.25]:
		check(kid.SarmArt.charge(t)==1,"shaking and blowing cannot recharge earbud")
	check(kid.SarmArt.charge(2.28)==2,"first forehead tap gives two bars")
	check(kid.SarmArt.charge(2.57)==3,"second forehead tap gives three bars")
	check(kid.SarmArt.charge(2.87)==4,"full charge before bass drop")
	for launch in [false,true]:
		check(kid.SarmArt.bud_position(5.05,launch).x < -25 if launch else kid.SarmArt.bud_position(5.05,launch)==kid.SarmArt.EAR,"catch only on launch")
		check(kid.SarmArt.bud_position(5.9,launch)==kid.SarmArt.EAR,"earbud returned")
	kid.idle_seconds = 3+kid.SarmArt.DROP+0.18
	check(bro.nearby_beat()>0,"joins beat")
	kid.position.x += 200
	check(bro.nearby_beat()<0,"out of range")
	kid.position.x -= 200
	a.summon(kid,K.DUMBBELL)
	check(bro.nearby_beat()<0,"pickup ends duet")
	a.queue_free()
	await physics_frame

func test_belt():
	label = "Ego Lifter belt"
	var a = STAGE.instantiate()
	root.add_child(a)
	a.set_physics_process(false)
	var ego = a.players[0]
	var witness = a.players[1]
	ego.look = ego.Gear.EGO
	ego.position = Vector2(310,630)
	witness.position = Vector2(425,630)
	await tick(a)
	await tick(a)
	for look in [ego.Gear.BULK,ego.Gear.POWER]:
		witness.look = look
		var aim = witness.facing
		ego.idle_seconds = 4.12
		await tick(a)
		check(witness.belt_spectator()==ego and witness.facing==aim,"watches without changing aim")
		ego.idle_seconds = 6.5
		ego.belt_record = true
		await tick(a)
		check(ego.signature_time()>3 and ego.stun<=0 and ego.collider.shape.size==Vector2(26,64),"PR faint stays cosmetic")
		check(witness.belt_spectator()==null,"reaction ends before catch")
		await tick(a,1)
		check(ego.velocity.x>0 and ego.signature_time()<0,"movement interrupts faint")
		ego.velocity = Vector2.ZERO
	a.queue_free()
	await physics_frame

func test_replica():
	var host = load("res://match.tscn").instantiate()
	var client = load("res://match.tscn").instantiate()
	for game in [host,client]:
		game.maps = [0]
		root.add_child(game)
		game.set_physics_process(false)
		game.phase = game.Phase.PLAY
	var seats := [{"peer":1},{"peer":2}]
	var replica = client.lan.replica
	var source = host.arena.players[0]
	var remote = client.arena.players[0]
	for look in Arena.LOOKS.size():
		label = "LAN "+Arena.LOOKS[look]
		source.look = look
		remote.look = look
		source.position = Vector2(280,630)
		source.velocity = Vector2(0,100)
		await physics_frame
		source.step(DT,0,false,false)
		replica.apply(client,bytes_to_var(var_to_bytes(replica.capture(host))),seats,2)
		check(remote.can_idle_pose(),"grounded remote idle")
		check(client.arena.players[1].remote_grounded==null,"local uses physics contacts")
		source.step(DT,0,false,true)
		replica.apply(client,replica.capture(host),seats,2)
		check(not remote.can_idle_pose(),"jump interrupts remote idle")
		for kind in K.values():
			host.arena.summon(source,kind)
			replica.apply(client,replica.capture(host),seats,2)
			check(remote.item and remote.item.kind==kind and remote.item.holder==remote,"replicated "+K.keys()[kind])
		source.item.spend()
	host.queue_free()
	client.queue_free()
	await physics_frame

func run():
	for look in Arena.LOOKS.size():
		var before := failed
		for kind in K.values():
			for side in [-1,1]:
				await exercise(look,kind,side)
		if failed==before:
			print("PASS ",Arena.LOOKS[look]," all weapons, both directions")
	await physics_frame
	await test_duet()
	await test_belt()
	await test_replica()
	print(cases," weapon scenarios plus replica checks, ",failed," failures")
	quit(int(failed>0 or cases!=Arena.LOOKS.size()*K.size()*2))
