extends SceneTree

# Bake the exact map actors offscreen, with no simulation or audio.
const Cache = preload("res://beach_cache.gd")

func _initialize():
	run.call_deferred()

func run():
	var view := SubViewport.new()
	view.size = Vector2i(1280,720)
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var w = preload("res://beach_weather.gd").new()
	view.add_child(w)
	w.sky = false
	w.ocean = false
	w.running = false
	w.set_process(false)
	var old: FileAccess
	var table := PackedInt32Array()
	if "--repack" in OS.get_cmdline_user_args():
		# Validate the original Phase 5 source list including its original reader.
		var key := Engine.get_version_info().string as String
		for source in Cache.SOURCES:
			key += FileAccess.get_md5("res://"+source)
			if source=="beach_weather.gd": key += "0c46f2ba8dff1a4b11091be517cc0c90"
		if FileAccess.get_file_as_string("res://.godot/beach-60.bin.key")!=key:
			push_error("Source art changed. Run a fresh bake without --repack.")
			quit(1)
			return
		old = FileAccess.open("res://.godot/beach-60.bin",FileAccess.READ)
		assert(old.get_32()==Cache.FRAMES)
		table = old.get_buffer(4*(Cache.FRAMES+1)).to_int32_array()
	var file := FileAccess.open("res://.godot/beach.tmp",FileAccess.WRITE)
	file.store_32(Cache.MAGIC)
	file.store_buffer(Cache.signature().to_ascii_buffer())
	var header := file.get_position()
	var count := Cache.FRAMES/Cache.GROUP*Cache.REGIONS.size()
	for i in count+1: file.store_32(0)
	var offsets := []
	var stride := 0
	for rect in Cache.REGIONS: stride += rect.get_area()*4
	for base in range(0,Cache.FRAMES,Cache.GROUP):
		var regions := [PackedByteArray(),PackedByteArray(),PackedByteArray()]
		for i in range(base,base+Cache.GROUP):
			if old:
				var src := old.get_buffer(table[i+1]-table[i]).decompress(stride,FileAccess.COMPRESSION_ZSTD)
				assert(src.size()==stride)
				var p := 0
				for j in regions.size():
					var n: int = Cache.REGIONS[j].get_area()*4
					regions[j].append_array(src.slice(p,p+n))
					p += n
			else:
				w.seconds = i/60.0
				w._process(0)
				await RenderingServer.frame_post_draw
				var art := view.get_texture().get_image()
				assert(art.get_format()==Image.FORMAT_RGBA8)
				for j in regions.size():
					regions[j].append_array(art.get_region(Cache.REGIONS[j]).get_data())
		for data in regions:
			offsets.append(file.get_position())
			var packed: PackedByteArray = data.compress(FileAccess.COMPRESSION_ZSTD)
			assert(packed.decompress(data.size(),FileAccess.COMPRESSION_ZSTD)==data)
			file.store_buffer(packed)
	offsets.append(file.get_position())
	file.seek(header)
	for pos in offsets: file.store_32(pos)
	file.close()
	var err := DirAccess.rename_absolute("res://.godot/beach.tmp",Cache.PATH)
	assert(err==OK)
	print("DONE ",Cache.FRAMES," frames ",offsets[-1]," bytes")
	quit()
