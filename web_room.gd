extends Node

const CHANNELS := [MultiplayerPeer.TRANSFER_MODE_RELIABLE,
	MultiplayerPeer.TRANSFER_MODE_UNRELIABLE, MultiplayerPeer.TRANSFER_MODE_UNRELIABLE]
var code := ""
var link := ""
var hosting := false
var socket := WebSocketPeer.new()
var peer := WebRTCMultiplayerPeer.new()
var servers := []
var elapsed := 0.0
var lan

func start(room_code: String, create: bool):
	lan = get_parent()
	hosting = create
	code = room_code
	var origin: String = JavaScriptBridge.eval("location.origin", true)
	link = origin + "/?room=" + code
	var url := origin.replace("http", "ws") + "/room/" + code
	if socket.connect_to_url(url + ("/host" if hosting else "/join")) != OK:
		lan.fail("Could not reach the room service.")

func stop():
	set_process(false)
	socket.close()
	peer.close()
	queue_free()

func _process(dt):
	elapsed += dt
	socket.poll()
	while socket.get_available_packet_count() > 0:
		var message = JSON.parse_string(socket.get_packet().get_string_from_utf8())
		if message is Dictionary:
			receive(message)
		if is_queued_for_deletion():
			return
	if socket.get_ready_state() == WebSocketPeer.STATE_CLOSED:
		lan.fail("Room closed. Check your connection or ask for a new invite.")
	elif lan.connecting and elapsed > 25:
		lan.fail("Connection timed out. Try another network or a new invite.")

func receive(msg: Dictionary):
	if msg.has("error"):
		lan.fail(msg.error)
	elif msg.has("id"):
		servers = msg.servers
		var err := peer.create_server(CHANNELS) if hosting else peer.create_client(int(msg.id), CHANNELS)
		if err != OK:
			lan.fail("Could not start WebRTC.")
			return
		if not hosting and not add_connection(1):
			return
		multiplayer.multiplayer_peer = peer
		multiplayer.server_relay = false
		if hosting:
			lan.start_lobby(lan.profiles)
	elif msg.has("join"):
		add_connection(int(msg.join))
	elif msg.has("left"):
		var id := int(msg.left)
		if peer.has_peer(id):
			peer.remove_peer(id)
		lan.depart(id)
	elif msg.has("from"):
		var id := int(msg.from)
		if not peer.has_peer(id):
			return
		var connection: WebRTCPeerConnection = peer.get_peer(id).connection
		if msg.type == "ice":
			connection.add_ice_candidate(msg.mid, int(msg.line), msg.value)
		elif msg.type == ("answer" if hosting else "offer"):
			connection.set_remote_description(msg.type, msg.value)

func add_connection(id: int) -> bool:
	var connection := WebRTCPeerConnection.new()
	if connection.initialize({"iceServers": servers}) != OK or peer.add_peer(connection, id) != OK:
		lan.fail("WebRTC unavailable. Try a current desktop browser.")
		return false
	connection.session_description_created.connect(description.bind(id))
	connection.ice_candidate_created.connect(candidate.bind(id))
	if hosting:
		connection.create_offer()
	return true

func description(kind: String, value: String, id: int):
	if peer.has_peer(id):
		peer.get_peer(id).connection.set_local_description(kind, value)
		socket.send_text(JSON.stringify({"to": id, "type": kind, "value": value}))

func candidate(mid: String, line: int, value: String, id: int):
	if peer.has_peer(id):
		socket.send_text(JSON.stringify({"to": id, "type": "ice", "mid": mid, "line": line, "value": value}))
