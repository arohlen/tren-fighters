extends Node

const PORT := 28760
const DISCOVERY := 28761
const MAGIC := "TREN/6"
const Stage = preload("res://arena.gd")
var page := ""
var opened := false
var online := false
var host := false
var web_room
var invite := ""
var lobby := false
var connecting := false
var roster := []
var active := []
var ready_peers := {}
var profiles := []
var local_players := []
var local_pool := Stage.K.values()
var hazards := true
var local_hazards := true
var allowed := Stage.K.values()
var remote := {}
var input_ticks := {}
var input_changes := {}
var pending := {}
var last_sent := {}
var epoch := 0
var frame := 0
var game
var screen := preload("res://lan_screen.gd").new()
var replica := preload("res://replica.gd").new()
var udp: PacketPeerUDP
var search_time := 0.0
var found := {}
var last_packet := -1
var assembling := -1
var chunks := {}
const CHUNK := 1100
var local_defaults := []
var loopback_only := false
var game_port: int:
	get: return 38760 if loopback_only else PORT
var discovery_port: int:
	get: return 38761 if loopback_only else DISCOVERY

func _ready():
	game = get_parent()
	local_defaults = [game.seats,game.target,game.duration,game.maps]
	add_child(screen)
	multiplayer.connected_to_server.connect(_connected)
	multiplayer.connection_failed.connect(func(): fail("Could not reach the host." if web_room else "Could not reach the host. Check the IP and UDP port 28760."))
	multiplayer.server_disconnected.connect(func(): fail("The host left. This match has ended."))
	multiplayer.peer_disconnected.connect(depart)

func open_invite():
	if OS.has_feature("web"):
		invite = JavaScriptBridge.eval("new URL(location.href).searchParams.get('room') || ''",true)
		if not invite.is_empty():
			setup("join")

func connect_room(entries: Array, create: bool, code := ""):
	if create:
		code = Crypto.new().generate_random_bytes(6).hex_encode()
	code = code.to_lower()
	if code.length()!=12 or not code.is_valid_hex_number(false) or code.contains("-") or code.contains("+"):
		screen.notice("Enter the 12-character room code.")
		return
	profiles = entries
	if not create:
		invite = code
	connecting = true
	web_room = preload("res://web_room.gd").new()
	add_child(web_room)
	screen.waiting("Creating room…" if create else "Joining room…")
	web_room.start(code,create)

func main_menu(note := ""):
	leave()
	opened = true
	page = "title"
	if game.arena:
		game.remove_child(game.arena)
		game.arena.queue_free()
		game.arena = null
	screen.title(note)

func setup(mode):
	page = mode
	if mode=="join" and not OS.has_feature("web"):
		browse()
	else:
		screen.browser("")

func cancel_setup():
	if page.is_empty():
		back()
	else:
		main_menu()

func handle_key(code) -> bool:
	if not opened:
		if code!=KEY_L or OS.has_feature("web"):
			return false
		opened = true
		page = ""
		game.arena.set_physics_process(false)
		game.overlay.hide()
		browse()
	elif code==KEY_ESCAPE:
		if online or connecting:
			leave()
			browse()
		else:
			back()
	elif online and host and not lobby and game.phase==game.Phase.FINISHED:
		if code in [KEY_SPACE,KEY_ENTER,KEY_R]:
			begin()
	return true

func browse(note := ""):
	screen.browser(note)
	found.clear()
	if udp:
		udp.close()
	udp = PacketPeerUDP.new()
	if udp.bind(0)==OK:
		udp.set_broadcast_enabled(true)
		search_time = 0

func back():
	page = ""
	leave()
	opened = false
	screen.hide()
	game.start_match()

func leave():
	online = false
	connecting = false
	lobby = false
	host = false
	if udp:
		udp.close()
		udp = null
	if web_room:
		web_room.stop()
		web_room = null
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	elif multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	roster = []
	active = []
	ready_peers = {}
	remote.clear()
	pending.clear()
	last_sent.clear()
	last_packet = -1
	assembling = -1
	chunks.clear()
	epoch = 0
	game.seats = local_defaults[0]
	game.target = local_defaults[1]
	game.duration = local_defaults[2]
	game.maps = local_defaults[3]
	game.overlay.hide()

func fail(reason):
	if online or connecting:
		if game.launch_menu:
			main_menu(reason)
		else:
			leave()
			browse(reason)

func host_game(choices: Array):
	if OS.has_feature("web"):
		connect_room(choices,true)
		return
	var peer := ENetMultiplayerPeer.new()
	if loopback_only:
		peer.set_bind_ip("127.0.0.1")
	var err := peer.create_server(game_port,4)
	if err!=OK:
		screen.notice("Hosting failed. UDP port 28760 may already be in use.")
		return
	multiplayer.multiplayer_peer = peer
	multiplayer.server_relay = false
	start_lobby(choices)
	udp = PacketPeerUDP.new()
	if udp.bind(discovery_port,"127.0.0.1" if loopback_only else "*")!=OK:
		screen.notice("Discovery unavailable. Join by IP.")

func start_lobby(choices: Array):
	connecting = false
	page = ""
	host = true
	online = true
	lobby = true
	if udp:
		udp.close()
		udp = null
	admit(1,choices)

func join_game(address: String, choices: Array):
	if OS.has_feature("web"):
		connect_room(choices,false,address)
		return
	if not address.is_valid_ip_address():
		screen.notice("Enter the host's LAN IP address.")
		return
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(address,game_port)!=OK:
		screen.notice("Cannot open connection.")
		return
	profiles = choices
	connecting = true
	if udp:
		udp.close()
		udp = null
	multiplayer.multiplayer_peer = peer
	screen.waiting("Joining "+address+"…   •   Esc for menu")

func _connected():
	page = ""
	register.rpc_id(1,MAGIC,profiles)

func _process(dt):
	if not opened or not udp or not udp.is_bound():
		return
	if not host:
		search_time -= dt
		if search_time<=0:
			search_time = 1.5
			for address in (["127.0.0.1"] if loopback_only else ["255.255.255.255","127.0.0.1"]):
				udp.set_dest_address(address,discovery_port)
				udp.put_packet(MAGIC.to_utf8_buffer())
			for address in found.keys():
				if Time.get_ticks_msec()-found[address][1]>4500:
					found.erase(address)
					screen.refresh_servers()
	for i in mini(32,udp.get_available_packet_count()):
		var bytes := udp.get_packet()
		if bytes.size()>128:
			continue
		var text := bytes.get_string_from_utf8()
		var address := udp.get_packet_ip()
		if host and text==MAGIC and not roster.is_empty():
			udp.set_dest_address(address,udp.get_packet_port())
			udp.put_packet((MAGIC+" "+roster[0].nick+"   "+str(roster.size())+"/4").to_utf8_buffer())
		elif not host and text.begins_with(MAGIC+" "):
			found[address] = [text.substr(MAGIC.length()+1),Time.get_ticks_msec()]
			screen.refresh_servers()

@rpc("any_peer","call_remote","reliable")
func register(version: String, choices: Array):
	if not host:
		return
	var id := multiplayer.get_remote_sender_id()
	if ready_peers.has(id):
		return
	if version!=MAGIC or choices.is_empty() or roster.size()+choices.size()>4:
		reject.rpc_id(id,"Not enough seats or incompatible game version.")
		return
	for entry in choices:
		if not entry is Array or entry.size()!=3 or not entry[0] is String or not entry[1] is int or not entry[2] is int or entry[2]<0 or entry[2]>=Stage.LOOKS.size():
			reject.rpc_id(id,"Invalid player settings.")
			return
	admit(id,choices)

@rpc("authority","call_remote","reliable")
func reject(reason: String):
	fail(reason)

func make_players(id,choices,existing: Array) -> Array:
	var result := existing.duplicate()
	for i in choices.size():
		var entry = choices[i]
		var color := clampi(entry[1],0,3)
		while result.any(func(r): return r.color==color):
			color = (color+1)%4
		var nick: String = entry[0].strip_escapes().strip_edges().left(10)
		if nick.is_empty():
			nick = Stage.NAMES[color]
		result.append({"peer":id,"seat":i,"nick":nick,"color":color,"look":int(entry[2])})
	return result

func admit(id,choices):
	roster = make_players(id,choices,roster)
	ready_peers[id] = not lobby
	if lobby:
		reset_lobby()
	announce()

func depart(id):
	if not host or not ready_peers.has(id):
		return
	ready_peers.erase(id)
	roster = roster.filter(func(r): return r.peer!=id)
	if lobby or roster.size()<2:
		lobby = true
		for peer in ready_peers:
			ready_peers[peer] = false
		reset_lobby()
	else:
		for i in active.size():
			if active[i].peer==id:
				game.arena.eliminate(game.arena.players[i])
				remote.erase(i)
				pending.erase(i)
	announce()

func commit_roster():
	var kept := []
	for r in roster:
		var old := active.find(r)
		kept.append(game.scores[old] if old>=0 and old<game.scores.size() else 0)
	game.seats = roster.size()
	game.scores = kept
	active = roster.duplicate()

func reset_lobby():
	commit_roster()
	game.number = 0
	game.overlay.hide()
	game.phase = game.Phase.PLAY
	game.replace_stage(false,0)

func dress(players):
	var arena = game.arena
	for i in mini(players.size(),arena.seats):
		var r = players[i]
		arena.names[i] = r.nick
		arena.colors[i] = Stage.COLORS[r.color]
		arena.players[i].ink = arena.colors[i]
		arena.players[i].look = r.look

func configure_stage():
	var arena = game.arena
	remote.clear()
	input_ticks.clear()
	input_changes.clear()
	arena.enabled = allowed
	pending.clear()
	last_sent.clear()
	replica.clear()
	dress(active)
	if host:
		epoch += 1
		arena.sfx.triggered.connect(send_sound)
		arena.effect.connect(send_effect)

func announce():
	for id in ready_peers:
		if id!=1:
			room.rpc_id(id,roster,ready_peers,lobby,game.target,game.duration)
	screen.room()

@rpc("authority","call_remote","reliable")
func room(entries: Array,ready_state: Dictionary,in_lobby: bool,target: int,duration: int):
	roster = entries
	ready_peers = ready_state
	lobby = in_lobby
	game.target = target
	game.duration = duration
	connecting = false
	online = true
	screen.room()

func toggle_ready():
	if host:
		ready_peers[1] = not ready_peers[1]
		announce()
	else:
		set_ready.rpc_id(1,not ready_peers.get(multiplayer.get_unique_id(),false))

@rpc("any_peer","call_remote","reliable")
func set_ready(value: bool):
	var id := multiplayer.get_remote_sender_id()
	if host and lobby and ready_peers.has(id):
		ready_peers[id] = value
		announce()

func can_start() -> bool:
	return host and roster.size()>=2 and not ready_peers.values().has(false)

func begin():
	if not can_start():
		return
	lobby = false
	commit_roster()
	game.start_match()
	announce()

func intercept(dt: float) -> bool:
	if not opened:
		return false
	if not online:
		return true
	frame += 1
	if not host and epoch==0:
		return true
	var arena = game.arena
	var frames := []
	var local_id := multiplayer.get_unique_id()
	var count := roster.filter(func(r): return r.peer==local_id).size()
	for i in active.size():
		var r = active[i]
		var input = Stage.NEUTRAL
		if r.peer==local_id:
			input = arena.read_input(i,r.seat,count)
			if not host and (input!=last_sent.get(i) or frame%12==0):
				if input!=last_sent.get(i):
					input_changes[i] = frame
				control.rpc_id(1,epoch,r.seat,input[0],input[1],input[2],frame)
				last_sent[i] = input
		elif host:
			if pending.has(i) and not pending[i].is_empty():
				var sample: Array = pending[i].pop_front()
				input_ticks[i] = sample.pop_back()
				input_changes[i] = input_ticks[i]
				remote[i] = sample
			elif input_ticks.has(i):
				input_ticks[i] += 1
			input = remote.get(i,Stage.NEUTRAL)
		frames.append(input)
	if not host:
		replica.animate(game,frames,local_id,active,dt)
		return true
	arena.network_inputs = frames
	if lobby:
		for i in active.size():
			var p = arena.players[i]
			arena.move_player(i,dt,frames[i])
			if p.position.y>690:
				p.position = Vector2(260+240*i,100)
				p.velocity = Vector2.ZERO
		publish()
		return true
	return false

@rpc("any_peer","call_remote","reliable",1)
func control(stage: int,seat: int,axis: float,buttons: int,aim: Vector2,client_tick: int):
	if not host or stage!=epoch or not is_finite(axis) or not aim.is_finite():
		return
	var id := multiplayer.get_remote_sender_id()
	for i in active.size():
		if active[i].peer==id and active[i].seat==seat:
			if not pending.has(i):
				pending[i] = []
			if pending[i].size()<12:
				pending[i].append([clampf(axis,-1,1),buttons&2047,aim.limit_length(),client_tick])
			return

func publish():
	if frame%replica.SNAPSHOT_TICKS!=0 or ready_peers.size()<2:
		return
	# Keep every ENet datagram below its MTU, including during simultaneous attacks.
	var raw := var_to_bytes([active,replica.capture(game)])
	var payload := raw.compress(FileAccess.COMPRESSION_FASTLZ)
	var count := ceili(float(payload.size())/CHUNK)
	for id in ready_peers:
		if id!=1:
			for i in count:
				snapshot.rpc_id(id,epoch,frame,i,count,raw.size(),payload.slice(i*CHUNK,(i+1)*CHUNK))

@rpc("authority","call_remote","unreliable",2)
func snapshot(stage: int,tick: int,index: int,count:int,size:int,chunk: PackedByteArray):
	if not online or host or tick<=last_packet or tick<assembling or stage<epoch:
		return
	if size<=0 or size>65536 or count<1 or count>64 or index<0 or index>=count or chunk.size()>CHUNK:
		return
	if tick!=assembling:
		chunks.clear()
		assembling = tick
	chunks[index] = chunk
	if chunks.size()!=count:
		return
	var payload := PackedByteArray()
	for i in count:
		payload.append_array(chunks[i])
	var data = bytes_to_var(payload.decompress(size,FileAccess.COMPRESSION_FASTLZ))
	if not data is Array or data.size()!=2:
		return
	var state: Array = data[1]
	last_packet = tick
	if stage!=epoch:
		epoch = stage
		active = data[0]
		game.seats = active.size()
		game.replace_stage(false,state[0])
		screen.room()
	replica.apply(game,state,active,multiplayer.get_unique_id(),tick)

func send_sound(cue):
	if ready_peers.size()>1:
		sound.rpc(cue)

@rpc("authority","call_remote","unreliable",3)
func sound(cue: StringName):
	if online and game.arena:
		game.arena.sfx.play(cue)

func send_effect(point,radius,color):
	if ready_peers.size()>1:
		flash.rpc(point,float(radius),color)

@rpc("authority","call_remote","unreliable",3)
func flash(point: Vector2,radius: float,color: Color):
	if online and game.arena:
		game.arena.ring(point,radius,color)
