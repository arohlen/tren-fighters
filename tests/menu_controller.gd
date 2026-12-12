extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	await process_frame
	await press(JOY_BUTTON_A)
	if current_scene.lan.page!="local":
		push_error("South should open Local Play")
		quit(1)
		return
	await press(JOY_BUTTON_B)
	if current_scene.lan.page!="title":
		push_error("East should return to the title")
		quit(1)
		return
	var settings = root.get_node("Settings")
	settings.open_menu()
	settings.controls_page()
	await press(JOY_BUTTON_B)
	if settings.editing or not settings.visible:
		push_error("East should return from Controls to Settings")
		quit(1)
		return
	await press(JOY_BUTTON_B)
	quit(int(settings.visible))

func press(code):
	for down in [true,false]:
		var event := InputEventJoypadButton.new()
		event.button_index = code
		event.pressed = down
		root.push_input(event)
		await process_frame
