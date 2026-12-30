extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	AudioServer.set_bus_mute(0,true)
	assert(AudioServer.get_driver_name()!="Dummy")
	AudioServer.add_bus()
	AudioServer.set_bus_name(1,"Test")
	var capture := AudioEffectCapture.new()
	capture.buffer_length = 1.0
	var demo := PackedByteArray()
	AudioServer.add_bus_effect(1,capture)
	var game = load("res://match.tscn").instantiate()
	game.get_node("Music").free()
	game.maps = [game.Stage.BEACH]
	root.add_child(game)
	game.set_physics_process(false)
	var a = game.arena
	var mix = a.get_node("BeachAudio")
	mix.set_process(false)
	var weather = a.background.weather
	weather.set_process(false)
	var prefs = root.get_node("Settings")
	prefs.volume = 1
	for voice in mix.get_children(): voice.bus = "Test"
	for voice in a.sfx.voices: voice.bus = "Test"
	a.hazards = true
	await create_timer(.8).timeout
	mix.duck = 0
	for event in ["surf","creak","plates","links","rush","combat","mute"]:
		match event:
			"creak": mix.previous = 1.0; weather.seconds = 1.07
			"plates": mix.previous = 7.8; weather.seconds = 7.85
			"links": a.beach.replica_cue = -1
			"rush": a.beach.replica_cue = 2
			"combat": a.sfx.play(&"bonk")
			"mute": prefs.volume = 0
		mix._process(.016)
		if event=="mute":
			await create_timer(.15).timeout
			assert(not mix.surf.playing and not mix.warning.playing and not mix.scenery.playing)
		capture.clear_buffer()
		await create_timer(.33).timeout
		var peak := 0.0
		for sample in capture.get_buffer(capture.get_frames_available()):
			var offset := demo.size()
			demo.resize(offset+2)
			demo.encode_s16(offset,int(clampf(sample.x,-1,1)*32767))
			peak = maxf(peak,absf(sample.x))
		print(event," peak ",peak)
		assert(peak<1 and (peak==0 if event=="mute" else peak>.001))
		if event in ["links","rush"]: assert(mix.warning.stream==mix.clips[event])
		if event in ["creak","plates"]: assert(mix.scenery.stream==mix.clips[event])
		if event=="combat": assert(mix.surf.volume_db < -30)
	if "--demo" in OS.get_cmdline_user_args():
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = int(AudioServer.get_mix_rate())
		wav.data = demo
		assert(wav.save_to_wav("res://.godot/beach-mix.wav")==OK)
	game.queue_free()
	await process_frame
	await create_timer(.2).timeout
	print("PASS beach mix")
	quit()
