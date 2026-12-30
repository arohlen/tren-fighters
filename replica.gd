extends RefCounted

# Host snapshots use stable instance IDs for loose items and moving shots.
var items := {}
var targets := []
const SNAPSHOT_TICKS := 4
var visuals := {}
var ticks_left := 0
var history := {}
var pending_replay := {}
const HISTORY := 120
var previous_targets := []
var previous_tick := -1
var snapshot_tick := -1
var render_tick := 0.0

func clear():
	history.clear()
	pending_replay.clear()
	previous_targets = []
	snapshot_tick = -1
	items.clear()
	targets.clear()
	visuals.clear()

func capture(game) -> Array:
	var arena = game.arena
	var fighters := []
	var objects := []
	for p in arena.players:
		# Preserve LAN snapshot indices for the two retired movement fields.
		fighters.append([p.position,p.velocity,p.facing,p.dead,p.low,p.anim,p.wind,p.stun,p.flash,p.tumble,0.0,p.recoil_x,p.extra,0.0,p.stride,p.air,p.squat,p.lean,p.phase,p.slide,p.emote.action,p.emote.serial,p.rage,p.shield,p.boost,p.crash,p.foam,p.flex,p.scream,p.overswing,p.spin_recovery])
		fighters.back().append(game.lan.input_ticks.get(fighters.size()-1,-1))
		fighters.back().append(game.lan.input_changes.get(fighters.size()-1,-1))
		fighters.back().append([p.grace,p.buffer,p.wall,p.used_wall,p.is_on_floor(),
			arena.terrain.bodies.find(p.support()),arena.terrain.bodies.find(p.dropped),
			arena.previous[fighters.size()-1]])
		fighters.back().append(game.lan.remote.get(fighters.size()-1,arena.NEUTRAL)[0])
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
	var state := [arena.layout,game.phase,game.remaining,game.number,game.scores,game.winner,game.timeout,
		fighters,objects,arena.blocks.map(func(b): return b.cooldown),
		arena.hazards,arena.terrain.elapsed,arena.terrain.collapse,arena.terrain.gone,arena.conversion.snapshot(),
		arena.beach.angle if arena.beach else 0.0]
	# Append a visual cue only on Beach. Preserve all earlier field positions.
	if arena.beach:
		state.append(arena.beach.cue())
	return state

func apply(game,state,active,id,tick := -1):
	var arena = game.arena
	arena.hazards = state[10]
	arena.terrain.elapsed = state[11]
	arena.terrain.collapse = state[12]
	arena.terrain.gone = state[13]
	arena.terrain.sync()
	arena.conversion.apply(state[14])
	if arena.beach:
		arena.beach.angle = state[15]
		arena.beach.replica_cue = state[16] if state.size()>16 else null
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
	previous_targets = targets
	previous_tick = snapshot_tick
	snapshot_tick = tick
	if initial or game.overlay.visible or absf(render_tick-tick)>18:
		render_tick = tick-2
	elif tick>=0:
		# Follow the host clock without reproducing packet arrival jitter.
		render_tick += clampf((tick-2-render_tick)*0.1,-0.5,0.5)
	targets = state[7]
	for i in targets.size():
		var p = arena.players[i]
		var f = targets[i]
		var local: bool = active[i].peer==id
		p.item = null
		p.remote_grounded = null if local else (f[33][4] if f.size()>33 else f[15]<0.05)
		var predict: bool = local and tick>=0 and not initial and not game.overlay.visible and not f[3]
		if not predict:
			p.velocity = f[1]
		if predict:
			pending_replay[i] = f
		elif initial or f[3] or p.position.distance_to(f[0])>160 or game.overlay.visible or local:
			p.position = f[0]
			p.visual_offset = Vector2.ZERO
			history.erase(i)
			pending_replay.erase(i)
		if f[3]:
			arena.eliminate(p)
			continue
		if not predict:
			p.facing = f[2]
			p.extra = f[12]
		if f.size() >= 22 and f[20] != 0:
			p.emote.perform(f[20],f[21])
		if not predict:
			p.low = f[4]
			p.stun = f[7]
			p.recoil_x = f[11]
		p.anim = f[5]
		p.wind = f[6]
		p.flash = f[8]
		p.tumble = f[9]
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
		p.request_pose_draw()
	for i in arena.blocks.size():
		arena.blocks[i].cooldown = state[9][i]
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

func remember(game,i,input,tick):
	var p = game.arena.players[i]
	if not history.has(i):
		history[i] = {}
	history[i][tick%HISTORY] = [tick,input,p.position,p.velocity,p.stun,p.extra]

func reconcile(game,i,f,dt):
	var arena = game.arena
	var p = arena.players[i]
	var last: int = game.lan.frame-1
	var ack: int = mini(f[31],last)
	if ack<0 or not history.has(i):
		return
	var samples: Dictionary = history[i]
	# The host advances held inputs between messages. A later input change
	# still in flight must always be replayed, even if its tick has passed.
	for t in range(maxi(f[32]+1,last-HISTORY+1),ack+1):
		var sample = samples.get(t%HISTORY)
		if sample and sample[0]==t and (sample[1][1]!=f[33][7] or sample[1][0]!=f[34]):
			ack = t-1
			break
	if last-ack>=HISTORY:
		ack = last
	# Jitter can shift a held movement by a few ticks without changing
	# the trajectory. Avoid rewinding an already matching jump or landing.
	for t in range(maxi(0,ack-8),mini(last,ack+8)+1):
		var past = samples.get(t%HISTORY)
		if past and past[0]==t and past[2].distance_to(f[0])<1.5 and past[3].distance_to(f[1])<25 and (past[4]>0)==(f[7]>0) and past[5]==f[12]:
			return
	var old: Vector2 = p.position+p.visual_offset
	var age: float = p.age
	var motion: Array = f[33]
	p.position = f[0]
	p.velocity = f[1]
	p.facing = f[2]
	p.low = f[4]
	p.stun = f[7]
	p.recoil_x = f[11]
	p.extra = f[12]
	p.grace = motion[0]
	p.buffer = motion[1]
	p.wall = motion[2]
	p.used_wall = motion[3]
	p.restored_contact = true
	p.restored_floor = motion[4]
	var bodies: Array = arena.terrain.bodies
	p.restored_support = bodies[motion[5]] if motion[5]>=0 else null
	if p.dropped:
		p.remove_collision_exception_with(p.dropped)
	p.dropped = bodies[motion[6]] if motion[6]>=0 else null
	if p.dropped:
		p.add_collision_exception_with(p.dropped)
	arena.previous[i] = motion[7]
	p.visual_offset = Vector2.ZERO
	for t in range(ack+1,last+1):
		var saved = samples.get(t%HISTORY)
		if saved and saved[0]==t:
			arena.move_player(i,dt,saved[1],true)
			remember(game,i,saved[1],t)
	p.age = age
	# Smooth only the artwork. Physics must stay on the collision surface.
	p.visual_offset = (old-p.position).limit_length(48)

func remote_position(arena,i,dt) -> Vector2:
	var target: Array = targets[i]
	var age := render_tick-snapshot_tick
	if age<0 and previous_tick>=0 and snapshot_tick>previous_tick:
		var start: Vector2 = previous_targets[i][0]
		if start.distance_to(target[0])<100:
			return start.lerp(target[0],clampf(1+age/(snapshot_tick-previous_tick),0,1))
	# Coast through a missed update, but never run away on a lost connection.
	var goal: Vector2 = target[0]+target[1]*dt*clampf(age,0,6)
	if goal.y>target[0].y:
		for j in arena.terrain.bodies.size():
			var body = arena.terrain.bodies[j]
			if body.collision_layer==0 or j==target[33][6]:
				continue
			var top: Vector2 = body.position
			if top.y>=target[0].y and goal.y>top.y and goal.x>=top.x and goal.x<=top.x+arena.ledges[j].size.x:
				goal.y = top.y
	return goal

func animate(game,frames,id,active,dt):
	if targets.is_empty() or game.overlay.visible:
		return
	var arena = game.arena
	render_tick += 1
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
			if pending_replay.has(i):
				reconcile(game,i,pending_replay[i],dt)
				pending_replay.erase(i)
			p.visual_offset *= exp(-22*dt)
			arena.move_player(i,dt,frames[i],true)
			if p.is_on_floor():
				p.visual_offset.y = minf(0,p.visual_offset.y)
			if snapshot_tick>=0:
				remember(game,i,frames[i],game.lan.frame)
		else:
			p.age += dt
			var goal: Vector2 = remote_position(arena,i,dt) if snapshot_tick>=0 else targets[i][0]
			p.position = p.position.lerp(goal,0.44)
			if p.item:
				p.item.sync_grip()
			p.request_pose_draw()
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
