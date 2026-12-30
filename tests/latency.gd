extends SceneTree

const DT := 1.0/120
const SEATS := [{"peer":1},{"peer":2}]

func _initialize():
	run.call_deferred()

func setup_game():
	var g = load("res://match.tscn").instantiate()
	g.maps = [0]
	g.get_node("Music").free()
	root.add_child(g)
	g.set_physics_process(false)
	g.phase = g.Phase.PLAY
	g.overlay.hide()
	for i in 2:
		g.arena.players[i].position = Vector2(210+i*560,629)
	return g

func run():
	var guest = setup_game()
	var host = setup_game()
	host.arena.position.x = 2000
	var replica = guest.lan.replica
	var packets := {}
	var stalls := 0
	var peak := 0.0
	var local = guest.arena.players[1]
	var remote = guest.arena.players[0]
	var origin := Vector2.ZERO
	var jump_origin := 0.0
	var passed := true
	for t in 185:
		await physics_frame
		guest.lan.frame = t
		host.lan.input_ticks[1] = t-6
		if t in [40,104,110,111]:
			guest.lan.input_changes[1] = t
		if t-6 in [40,104,110,111]:
			host.lan.input_changes[1] = t-6
		var axis := 1.0 if t>=40 and t<104 else 0.0
		var buttons := int(t==110)
		host.arena.move_player(0,DT,[axis,0,Vector2.ZERO])
		host.lan.remote[1] = [float(t>=46 and t<110),int(t==116),Vector2.ZERO]
		host.arena.move_player(1,DT,host.lan.remote[1])
		if t%4==0 and t!=72:
			var state = replica.capture(host)
			packets[t+6+[0,2,-1,1][(t/4)%4]] = [state,t]
		var before: Vector2 = remote.position
		if packets.has(t):
			replica.apply(guest,packets[t][0],SEATS,2,packets[t][1])
		replica.animate(guest,[[],[axis,buttons,Vector2.ZERO]],2,SEATS,DT)
		if t==39:
			origin = local.position
		if t==52:
			print("Local travel after 108 ms: ",local.position.x-origin.x)
			passed = passed and local.position.x-origin.x>17
		if t>=68 and t<=106:
			var step: float = remote.position.x-before.x
			peak = maxf(step,peak)
			stalls += int(step<1.5)
		if t==109:
			jump_origin = local.position.y
		if t==122:
			print("Jump rise after 108 ms: ",jump_origin-local.position.y)
			passed = passed and jump_origin-local.position.y>60
	print("Remote steady run: slow ticks ",stalls," peak px/tick ",peak)
	quit(0 if passed and stalls<=2 and peak<5 else 1)
