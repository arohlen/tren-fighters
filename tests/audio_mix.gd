extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	if AudioServer.get_driver_name()=="Dummy":
		push_error("Run this smoke test with an active audio driver")
		quit(1)
		return
	# Capture before the muted master output, without playing through speakers.
	AudioServer.set_bus_mute(0,true)
	AudioServer.add_bus()
	AudioServer.set_bus_name(1,"Test")
	var capture := AudioEffectCapture.new()
	capture.buffer_length = 1.0
	AudioServer.add_bus_effect(1,capture)
	var sfx := preload("res://weapon_audio.gd").new()
	root.add_child(sfx)
	for voice in sfx.voices:
		voice.bus = "Test"
	var failed := false
	var prefs = root.get_node("Settings")
	prefs.volume = 0
	sfx.play(&"bonk")
	failed = sfx.voices.any(func(v): return v.playing)
	prefs.volume = 1
	for cue in sfx.FIRE + sfx.CALLS.keys() + [&"shatter",&"legend",&"roar",&"swing",&"spray",&"burp",&"growl"] + [&"bonk",&"squeak",&"impact",&"menu_tick",&"menu_select",&"menu_back",&"menu_adjust"]:
		capture.clear_buffer()
		sfx.play(cue)
		await create_timer(0.35).timeout
		var peak := 0.0
		for sample in capture.get_buffer(capture.get_frames_available()):
			peak = maxf(peak,absf(sample.x))
		print(cue," peak ",peak)
		failed = failed or peak<0.01 or peak>=1.0
		for voice in sfx.voices:
			voice.stop()
		await create_timer(0.12).timeout
	quit(int(failed))
