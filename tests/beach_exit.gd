extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	AudioServer.set_bus_mute(0,true)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	var window_close := "--window" in OS.get_cmdline_user_args()
	if window_close:
		game.maps = [game.Stage.BEACH]
		game.lan.back()
		game.start_match()
	await create_timer(.4).timeout
	if not game.get_node("Music").playing:
		quit(1)
		return
	if window_close:
		if not root.close_requested.is_connected(game.request_exit):
			push_error("Missing close handler")
			quit(1)
			return
		root.close_requested.emit()
	else:
		for node in game.lan.screen.find_children("*","Button",true,false):
			if node.text=="Quit":
				node.pressed.emit()
				break
	if not game.closing:
		push_error("Exit was not requested")
		quit(1)
		return
	print("PASS shutdown requested ",window_close)
	await create_timer(2).timeout
	quit(1)
