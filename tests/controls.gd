extends SceneTree

var failures := 0
var menu

func check(ok: bool, label: String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures += 1

func press(code: int, pad := false):
	for down in [true,false]:
		var event
		if pad:
			event = InputEventJoypadButton.new()
			event.button_index = code
		else:
			event = InputEventKey.new()
			event.keycode = code
			event.physical_keycode = code
		event.pressed = down
		root.push_input(event)
		await process_frame

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file("res://match.tscn")
	await scene_changed
	menu = root.get_node("Settings")
	var cues := []
	menu.menu_audio.triggered.connect(func(cue): cues.append(cue))
	menu.bindings.path = "user://test-bindings-"+str(OS.get_process_id())+".cfg"
	menu.bindings.slots = menu.Layout.DEFAULTS.duplicate(true)
	await press(KEY_ESCAPE)
	check(menu.visible and paused,"Esc opens and pauses")
	var left = current_scene.remaining
	cues.clear()
	menu.next_tick = 0
	await press(KEY_DOWN)
	await press(KEY_ENTER)
	check(cues.has(&"menu_tick") and cues.has(&"menu_select"),"keyboard navigation and selection audio while paused")
	check(menu.editing and current_scene.remaining==left,"keyboard navigation and paused clock")
	if not menu.editing:
		menu.controls_page()
	menu.capture(0,3)
	await press(KEY_L)
	check(menu.listening.x==0 and not current_scene.lan.opened,"reserved shortcut stays in capture")
	await press(KEY_W)
	check(menu.draft.slots[0][3]==KEY_W,"keyboard capture")
	menu.capture(1,7)
	await press(KEY_E)
	check(menu.draft.slots[1][7]==KEY_E and menu.draft.slots[0][7]==KEY_U,"duplicate swaps across seats")
	menu.capture(2,8)
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_MIDDLE
	mouse.pressed = true
	root.push_input(mouse)
	check(menu.draft.slots[2][8]==MOUSE_BUTTON_MIDDLE,"mouse capture")
	menu.capture(3,3)
	await press(JOY_BUTTON_B,true)
	check(menu.draft.slots[3][3]==JOY_BUTTON_B+1,"controller button capture")
	menu.capture(3,8)
	var axis := InputEventJoypadMotion.new()
	axis.axis = JOY_AXIS_TRIGGER_LEFT
	axis.axis_value = 0.9
	root.push_input(axis)
	check(menu.draft.slots[3][8]==109,"trigger capture")
	menu.capture(3,9)
	await press(JOY_BUTTON_START,true)
	check(menu.editing and menu.listening.x==-1,"Start cancels capture")
	menu.apply_changes()
	var other = menu.Layout.new()
	other.path = menu.bindings.path
	other.restore()
	check(other.slots==menu.bindings.slots and other.slots[0][3]==KEY_W,"reload from disk")
	await press(KEY_ESCAPE)
	check(not paused and not menu.visible,"resume")
	check(cues.back()==&"menu_back","resume audio")
	var jump := InputEventKey.new()
	jump.keycode = KEY_W
	jump.pressed = true
	Input.parse_input_event(jump)
	await process_frame
	check(current_scene.arena.read_input(0,0,2)[1]&1==1,"remapped jump reaches gameplay")
	jump.pressed = false
	Input.parse_input_event(jump)
	await press(JOY_BUTTON_START,true)
	check(menu.visible and paused,"controller Start opens")
	cues.clear()
	menu.next_tick = 0
	await press(JOY_BUTTON_DPAD_DOWN,true)
	await press(JOY_BUTTON_A,true)
	check(cues.has(&"menu_tick") and cues.has(&"menu_select"),"controller navigation and selection audio")
	check(menu.editing,"controller can enter controls")
	if not menu.editing:
		menu.controls_page()
	menu.reset_defaults()
	await press(KEY_ESCAPE)
	check(menu.bindings.slots[0][3]==KEY_W,"cancel preserves saved controls")
	menu.controls_page()
	menu.reset_defaults()
	menu.apply_changes()
	check(menu.bindings.slots==menu.Layout.DEFAULTS,"restore defaults")
	menu.close_menu()
	current_scene.lan.opened = true
	current_scene.lan.online = true
	await press(KEY_ESCAPE)
	check(menu.visible and not paused and current_scene.arena.read_input(0,0,2)==current_scene.arena.NEUTRAL,"LAN keeps running with neutral input")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(menu.bindings.path))
	quit(int(failures>0))
