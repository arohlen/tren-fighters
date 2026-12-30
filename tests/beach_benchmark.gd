extends "res://tests/beach_playtest.gd"

# Inherit the exact input script, without either audio capture or screenshots.
var before_draw := 0
var after_draw := 0

func run():
	RenderingServer.frame_pre_draw.connect(func(): before_draw = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(func(): after_draw = Time.get_ticks_usec())
	seed(731)
	AudioServer.set_bus_mute(0,true)
	root.get_node("Settings").volume = 1
	game = preload("res://match.tscn").instantiate()
	game.maps = [game.Stage.BEACH]
	game.seats = 4
	root.add_child(game)
	var a = game.arena
	a.hazards = true
	a.sfx.variation.seed = 731
	a.network_inputs.resize(4)
	print(OS.get_processor_name()," ",root.size," vsync ",DisplayServer.window_get_vsync_mode()," ",AudioServer.get_driver_name())
	var args := OS.get_cmdline_user_args()
	var w = a.background.weather
	var modes := ["match"]
	if "--probe" in args: modes = ["match","no surf","no scenery","bare","match"]
	print("cache available ",w.cache!=null)
	while game.phase!=game.Phase.PLAY: await process_frame
	for mode in modes:
		w.ocean = mode!="no surf"
		w.visible = mode not in ["no scenery","bare"]
		w.set_process(w.visible)
		a.visible = mode!="bare"
		await create_timer(.5).timeout
		await measure(mode,48 if "--full" in args else (2 if modes.size()>1 else 6))
	game.queue_free()
	await process_frame
	await create_timer(.2).timeout
	quit()

func measure(label: String,duration: float):
	var times := PackedFloat64Array()
	var cache = game.arena.background.weather.cache
	var reads: int = cache.decode_count if cache else 0
	var decoded := PackedFloat64Array()
	var other := PackedFloat64Array()
	var late := 0
	var calls := 0
	var primitives := 0
	var begin := Time.get_ticks_usec()
	var prev := begin
	var start_mem := OS.get_static_memory_usage()
	var start_sim: float = game.arena.background.weather.seconds
	var start_tick := tick
	var sample_tick := tick
	var trace := []
	var tracing := "--trace" in OS.get_cmdline_user_args()
	var cases := "--cases" in OS.get_cmdline_user_args()
	var next_burst: int = tick+game.rate
	var bursts := 0
	while prev-begin<duration*1e6:
		# Optional worst case. Exercise the real effects without spawning weapons
		# that would change the scripted fight or the default baseline.
		if cases and tick>=next_burst:
			var arena = game.arena
			for block in arena.blocks:
				block.cooldown = 5
				arena.ring(block.position,block.FLEX_RADIUS,block.SPARKS[2])
				arena.sfx.play(&"legend")
			bursts += 1
			next_burst += game.rate*6
		await process_frame
		var now := Time.get_ticks_usec()
		times.append((now-prev)*.001)
		if tracing:
			trace.append([now-prev,before_draw-prev,after_draw-before_draw,now-after_draw,tick-sample_tick,tick,cache.decode_count!=reads if cache else false])
		sample_tick = tick
		if cache and cache.decode_count!=reads:
			decoded.append(times[-1])
			reads = cache.decode_count
		else:
			other.append(times[-1])
		if now-prev>16667: late += 1
		prev = now
		calls += int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		primitives += int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	if cases: print("Simultaneous flex waves ",bursts," cases per wave ",game.arena.blocks.size())
	if tracing:
		var log_file := FileAccess.open("res://.godot/beach-trace.json",FileAccess.WRITE)
		log_file.store_string(JSON.stringify(trace))
		log_file.close()
	var n := times.size()
	times.sort()
	for group in [decoded,other]:
		if group.is_empty(): continue
		var reading: bool = group==decoded
		group.sort()
		print("decode " if reading else "steady ",group.size()," p95 ",group[int(group.size()*.95)]," max ",group[-1])
	print("over 16.67ms ",late," process ms ",Performance.get_monitor(Performance.TIME_PROCESS)*1000," physics ms ",Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000)
	print("%s %.1f FPS n=%d ms 50/95/99/max %.2f %.2f %.2f %.2f draws %d prim %d mem delta %.2fMB ticks %d sim %.2f" % [label,n*1e6/(prev-begin),n,times[n/2],times[int(n*.95)],times[int(n*.99)],times[-1],calls/n,primitives/n,(OS.get_static_memory_usage()-start_mem)/1e6,tick-start_tick,game.arena.background.weather.seconds-start_sim])
