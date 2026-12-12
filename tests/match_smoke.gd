extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	if game.lan.page!="title" or game.arena!=null:
		quit(1)
		return
	game.lan.screen.first_button.pressed.emit()
	# The timeout scenario requires idle players to survive rising lava.
	game.lan.screen.hazards.select(1)
	game.lan.screen.host_pressed(true)
	for i in 8050:
		await physics_frame
		if game.phase==game.Phase.RESULT and not game.timeout:
			print("Unexpected elimination during idle round")
			quit(1)
			return
	var ok: bool = game.number==2 and game.phase==game.Phase.COUNTDOWN and game.scores==[0,0]
	print("PASS automatic timeout and transition" if ok else "FAIL timeout transition")
	quit(int(not ok))
