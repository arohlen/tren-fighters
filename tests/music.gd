extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	var music = game.get_node("Music")
	var settings = root.get_node("Settings")
	assert(music.playing and music.stream == music.MENU)
	game.lan.back()
	await create_timer(0.3).timeout
	assert(music.playing and music.stream == music.GAMEPLAY and music.stream.loop)
	game.next_round()
	assert(music.get_playback_position() > 0)
	settings.open_menu()
	await process_frame
	await process_frame
	assert(music.playing and music.stream == music.MENU and music.stream.loop)
	settings.close_menu()
	await process_frame
	await process_frame
	assert(music.playing and music.stream == music.GAMEPLAY and music.get_playback_position() > 0)
	print("PASS music playback, loops, round continuity and menu resume")
	game.queue_free()
	# The mixer drains in wall time even when simulations use --fixed-fps.
	var end := Time.get_ticks_msec()+200
	while Time.get_ticks_msec()<end:
		await process_frame
	quit()
