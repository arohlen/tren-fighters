extends SceneTree

# Catch stale source art and damaged animation blocks before Web export.
func _initialize():
	var cache := preload("res://beach_cache.gd").new()
	var valid := cache.open()
	if valid:
		for group in cache.FRAMES/cache.GROUP:
			for i in cache.REGIONS.size():
				var expected: int = cache.REGIONS[i].get_area()*4*cache.GROUP
				if cache.unpack(group,i).size()!=expected:
					valid = false
					break
			if not valid: break
	cache.free()
	if valid:
		print("PASS cache source fingerprint and 927 region blocks")
	else:
		push_error("Missing or stale animation cache. Rebuild with tests/beach_bake.gd.")
	quit(0 if valid else 1)
