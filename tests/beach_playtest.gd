extends SceneTree

# Run in real time with an active audio driver. Measure before the muted output.
var game
var tick := 0
var transitions := []
var out := "res://.godot/beach-review/"
var peak := 0.0
var samples := 0
var over := 0
var events := {}
var last := 0

func _initialize():
	run.call_deferred()

func _physics_process(_dt):
	if not game or game.phase!=game.Phase.PLAY: return false
	var a = game.arena
	var rate: int = game.rate
	if tick==0:
		for i in 4:
			var p = a.players[i]
			p.position = Vector2([704,940,973,270][i],627)
			p.facing = -1 if i==2 else 1
			p.look = [2,3,4,8][i]
	var frame := tick%rate
	for i in 4:
		var x: float = a.players[i].position.x
		var goal: float = [704,940,973,270][i]
		var move := clampf((goal-x)*.12,-1,1)
		var action := 0
		if i==0 and tick%(rate*3)==0: action = 4
		if i in [1,2] and frame==i*7 and tick/rate!=4: action = 4 if i==1 else 8
		if i==3 and frame==12: action = 1
		if i<3 and absf(x-goal)<7:
			move = 0
			a.players[i].facing = -1 if i==2 else 1
		a.network_inputs[i] = [move,action,Vector2.ZERO]
	tick += 1
	return false

func run():
	seed(731)
	AudioServer.set_bus_mute(0,true)
	assert(AudioServer.get_driver_name()!="Dummy")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var cap := AudioEffectCapture.new()
	cap.buffer_length = 1
	AudioServer.add_bus_effect(0,cap)
	root.get_node("Settings").volume = 1
	game = preload("res://match.tscn").instantiate()
	game.maps = [game.Stage.BEACH]
	game.seats = 4
	root.add_child(game)
	var a = game.arena
	a.hazards = true
	a.sfx.variation.seed = 731
	a.sfx.triggered.connect(func(c): events[c] = events.get(c,0)+1)
	a.network_inputs.resize(4)
	var mix = a.get_node("BeachAudio")
	# Keep the soundtrack in the master measurement but out of the effects demo.
	AudioServer.add_bus()
	var bus := AudioServer.bus_count-1
	AudioServer.set_bus_name(bus,"PlaytestFX")
	var fx := AudioEffectCapture.new()
	fx.buffer_length = 1
	AudioServer.add_bus_effect(bus,fx)
	for voice in mix.get_children()+a.sfx.voices: voice.bus = "PlaytestFX"
	var pcm := PackedByteArray()
	var w = a.background.weather
	var stop := 51.0 if "--full" in OS.get_cmdline_user_args() else 13.0
	var seen := {}
	var music = game.get_node("Music")
	var started := Time.get_ticks_msec()
	var frames := 0
	while w.seconds<stop and a==game.arena:
		await RenderingServer.frame_post_draw
		frames += 1
		var t: float = w.seconds
		for sample in cap.get_buffer(cap.get_frames_available()):
			var mag := maxf(absf(sample.x),absf(sample.y))
			peak = maxf(peak,mag)
			samples += 1
			if mag>=1: over += 1
		var block := fx.get_buffer(fx.get_frames_available())
		if t<10:
			var start := pcm.size()
			pcm.resize(start+2*block.size())
			for i in block.size():
				pcm.encode_s16(start+2*i,int(clampf(block[i].x,-1,1)*32767))
		var state := absi(a.beach.cue())
		var label := ""
		if state!=last and state in [1,2]:
			transitions.append([snappedf(t,.01),state])
			label = "swing" if state==1 else "danger"
		last = state
		if mix.scenery.playing:
			label = "lift" if mix.scenery.stream==mix.clips.creak else "catch"
		if t>26.4 and t<26.6: label = "flex"
		if label!="" and not seen.has(label):
			seen[label] = snappedf(t,.01)
			if "--no-images" in OS.get_cmdline_user_args(): continue
			root.get_texture().get_image().save_png(out+"play-"+label+".png")
	print("wall seconds ",(Time.get_ticks_msec()-started)*.001," frames ",frames," audio seconds ",float(samples)/AudioServer.get_mix_rate())
	print("shots ",seen," states ",transitions.slice(0,8)," events ",events)
	print("master peak ",peak," overs ",over," samples ",samples," dropped ",cap.get_discarded_frames()," music ",music.playing," time ",w.seconds)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = int(AudioServer.get_mix_rate())
	wav.data = pcm
	if "--full" in OS.get_cmdline_user_args(): assert(wav.save_to_wav(out+"match-fx.wav")==OK)
	var ok: bool = seen.has("lift") and seen.has("catch") and events.get(&"bonk",0)>=6 and cap.get_discarded_frames()==0 and peak>0 and over==0 and music.playing and seen.has("danger") and seen.has("swing") and w.seconds>=stop
	game.queue_free()
	await process_frame
	await create_timer(.2).timeout
	quit(0 if ok else 1)
