extends SceneTree

var failures := 0

func _initialize():
	run.call_deferred()

func press(code: Key):
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event)
	await process_frame
	await process_frame
	await process_frame

func check(ok: bool, label: String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures += 1

func in_match() -> bool:
	return current_scene.scene_file_path=="res://match.tscn" and current_scene.overlay.visible and not current_scene.arena.practice

func run():
	for path in ["res://match.tscn","res://arena.tscn"]:
		change_scene_to_file(path)
		await scene_changed
		if path=="res://match.tscn":
			check(in_match(),"project starts in match")
			await press(KEY_P)
			check(current_scene.arena.practice,"P enters practice")
		await press(KEY_P)
		check(in_match(),"P returns to match from "+path)
		change_scene_to_file(path)
		await scene_changed
		if path=="res://match.tscn":
			await press(KEY_P)
		await press(KEY_M)
		check(in_match(),"M starts match from "+path)
		var arena = current_scene.get("arena")
		await press(KEY_M)
		check(in_match() and current_scene.arena==arena,"M preserves active match")
	quit(int(failures>0))
