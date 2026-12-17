extends RefCounted

# Host snapshots use stable instance IDs for loose items and moving shots.
var items := {}
var targets := []
var corrections := []
const SNAPSHOT_TICKS := 4
var visuals := {}
var ticks_left := 0

func clear():
	items.clear()
	targets.clear()
	corrections.clear()
	visuals.clear()

func capture(game) -> Array:
	var arena = game.arena
	var fighters := []
	var objects := []
	for p in arena.players:
		# Preserve LAN snapshot indices for the two retired movement fields.
		fighters.append([p.position,p.velocity,p.facing,p.dead,p.low,p.anim,p.wind,p.stun,p.flash,p.tumble,0.0,p.recoil_x,p.extra,0.0,p.stride,p.air,p.squat,p.lean,p.phase,p.slide,p.emote.action,p.emote.serial,p.rage,p.shield,p.boost,p.crash,p.foam,p.flex,p.scream,p.overswing,p.spin_recovery,p.is_on_floor()])
	for w in arena.weapons:
		if is_instance_valid(w) and not w.is_queued_for_deletion():
			var row := [w.get_instance_id(),w.kind,w.position,w.rotation,arena.players.find(w.holder),w.aim,w.phase,w.timer,not w.blink_off,w.deviation,w.thrown,w.idle,w.pour_duration]
			objects.append(row)
	for s in arena.shots:
		if is_instance_valid(s) and not s.is_queued_for_deletion():
			var row := [s.get_instance_id(),s.kind,s.position,s.rotation,s.trail_length,s.mode,s.power]
			if s.mode==s.Mode.SPRAY:
				row.append_array([s.drops,s.speeds,s.radii])
			objects.append(row)
	return [arena.layout,game.phase,game.remaining,game.number,game.scores,game.winner,game.timeout,
		fighters,objects,arena.blocks.map(func(b): return b.cooldown),
		arena.hazards,arena.terrain.elapsed,arena.terrain.collapse,arena.terrain.gone,arena.conversion.snapshot()]

func apply(game,state,active,id):
	var arena = game.arena
	arena.hazards = state[10]
	arena.terrain.elapsed = state[11]
	arena.terrain.collapse = state[12]
	arena.terrain.gone = state[13]
	arena.terrain.sync()
	arena.conversion.apply(state[14])
	game.phase = state[1]
	game.remaining = state[2]
	game.number = state[3]
	game.scores = state[4]
	if state[5]>=0 and state[5]!=game.winner:
		arena.players[state[5]].victory = 1.8
	game.winner = state[5]
	game.timeout = state[6]
	game.overlay.visible = game.phase in [game.Phase.COUNTDOWN,game.Phase.RESULT,game.Phase.FINISHED]
	game.overlay.queue_redraw()
	var initial := targets.is_empty()
	targets = state[7]
	corrections.resize(targets.size())
	for i in targets.size():
		var p = arena.players[i]
		var f = targets[i]
		var local: bool = active[i].peer==id
		p.item = null
		p.velocity = f[1]
		p.remote_grounded = null if local else (f[31] if f.size()>31 else f[15]<0.05)
		if initial or f[3] or p.position.distance_to(f[0])>80 or game.overlay.visible:
			p.position = f[0]
			corrections[i] = Vector2.ZERO
		elif local:
			corrections[i] = f[0]-p.position
		if f[3]:
			arena.eliminate(p)
			continue
		p.facing = f[2]
		if f.size() >= 22 and f[20] != 0:
			p.emote.perform(f[20],f[21])
		p.low = f[4]
		p.anim = f[5]
		p.wind = f[6]
		p.stun = f[7]
		p.flash = f[8]
		p.tumble = f[9]
		p.recoil_x = f[11]
		p.extra = f[12]
		p.rage = f[22]
		p.shield = f[23]
		p.boost = f[24]
		p.crash = f[25]
		p.foam = f[26]
		p.flex = f[27]
		p.scream = f[28]
		p.overswing = f[29]
		p.spin_recovery = f[30]
		if p.spin_recovery:
			p.lean = 0
		if initial or not local:
			p.stride = f[14]
			p.air = f[15]
			p.squat = f[16]
			p.lean = f[17]
			p.phase = f[18]
			p.slide = f[19]
			p.collider.shape.size.y = 42 if p.low else 64
			p.collider.position.y = -p.collider.shape.size.y/2
		p.queue_redraw()
	for i in arena.blocks.size():
		arena.blocks[i].cooldown = state[9][i]
		arena.blocks[i].queue_redraw()
	ticks_left = SNAPSHOT_TICKS
	var seen := {}
	for row in state[8]:
		var key = row[0]
		seen[key] = true
		var shot: bool = row.size() in [7,10]
		if not items.has(key):
			var node
			if shot:
				node = preload("res://shot.gd").new()
				node.kind = row[1]
				node.mode = row[5]
				node.power = row[6]
				node.setup()
			else:
				node = arena.Weapon.new(row[1])
			arena.add_child(node)
			node.position = row[2]
			node.rotation = row[3]
			items[key] = node
		var obj = items[key]
		visuals[key] = row
		if game.overlay.visible:
			obj.position = row[2]
			obj.rotation = row[3]
		if shot:
			obj.trail_length = row[4]
			if obj.mode==obj.Mode.SPRAY:
				obj.drops = row[7].duplicate()
				obj.speeds = row[8]
				obj.radii = row[9]
		else:
			if obj.kind==obj.Kind.SHAKER and obj.holder and row[4]<0:
				arena.shaker_dropped(row[2])
			if obj.kind==obj.Kind.NUGGET and row[4]>=0 and obj.holder!=arena.players[row[4]]:
				arena.nugget_taken(arena.players[row[4]])
			obj.holder = null if row[4]<0 else arena.players[row[4]]
			obj.aim = row[5]
			obj.phase = row[6]
			obj.timer = row[7]
			obj.deviation = row[9]
			obj.thrown = row[10]
			obj.idle = row[11]
			obj.pour_duration = row[12]
			obj.show_expiry(not row[8])
			if obj.holder:
				obj.holder.item = obj
				obj.sync_grip()
		obj.queue_redraw()
	for key in items.keys():
		if not seen.has(key):
			items[key].queue_free()
			items.erase(key)
			visuals.erase(key)

func animate(game,frames,id,active,dt):
	if targets.is_empty() or game.overlay.visible:
		return
	var arena = game.arena
	for i in active.size():
		var p = arena.players[i]
		if p.dead:
			continue
		if p.item and p.item.spinning() and ticks_left>0:
			# Animate between host snapshots without resolving attacks on the client.
			p.item.timer = minf(0.8,p.item.timer+dt*p.tempo())
		elif p.item and p.item.kind in [arena.K.KETTLEBELL,arena.K.SHAKER,arena.K.RAGE] and ticks_left>0:
			if p.item.phase!=p.item.Phase.IDLE:
				p.item.timer += dt*(1.0 if p.item.phase in [p.item.Phase.POUR,p.item.Phase.CONSUME] else p.tempo())
		if active[i].peer==id:
			var correction: Vector2 = corrections[i]*0.25
			p.position += correction
			corrections[i] -= correction
			arena.move_player(i,dt,frames[i],true)
		else:
			p.age += dt
			p.position = p.position.lerp(targets[i][0],0.44)
			if p.item:
				p.item.sync_grip()
			p.queue_redraw()
	if ticks_left == 0:
		return
	# Divide the remaining distance evenly, including after an early snapshot.
	var weight := 1.0 / ticks_left
	ticks_left -= 1
	for key in items:
		var obj = items[key]
		if not obj is CharacterBody2D and obj.mode==obj.Mode.SPRAY:
			for i in obj.drops.size():
				obj.drops[i] += obj.speeds[i]*dt
			obj.queue_redraw()
		if obj is CharacterBody2D and obj.holder:
			continue
		obj.position = obj.position.lerp(visuals[key][2],weight)
		obj.rotation = lerp_angle(obj.rotation,visuals[key][3],weight)
