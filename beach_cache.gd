extends Node2D

# Native and web cache of native-size, premultiplied RGBA actor layers.
# No camera, combat, lighting effects or gameplay state is baked.
const PATH := "res://beach_frames.bin"
const GROUP := 10
const MAGIC := 0x31424654 # TFB1
const REGIONS := [Rect2i(0,382,344,117),Rect2i(550,452,215,64),Rect2i(990,456,290,192)]
const FRAMES := 3090
const SOURCES := ["beach_weather.gd","beach_actor.gd","beach_focus.gdshader",
	"boardwalk.gd","flamingo.gd","bench_press.gd","flex_off.gd","beach_janitor.gd",
	"janitor_rig.gd","janitor_illustration.gd","trophy_cart.gd","muscle_beach.png"]
var file: FileAccess
var offsets := PackedInt32Array()
var frame := -1
var textures: Array[ImageTexture] = []
var current := -1
var blocks := []
var upcoming := []
var decode_count := 0
var pending := -1
var threaded := not OS.has_feature("web") and "--serial-cache" not in OS.get_cmdline_user_args()

# The worker owns these input buffers and only writes to the next group.
# Rendering and FileAccess stay on the main thread.
func prepare(packed: Array):
	for i in REGIONS.size():
		var size: int = REGIONS[i].get_area()*4*GROUP
		upcoming.append(packed[i].decompress(size,FileAccess.COMPRESSION_ZSTD))

func finish_pending():
	if pending>=0:
		WorkerThreadPool.wait_for_task_completion(pending)
		pending = -1

func _exit_tree():
	finish_pending()

static func signature() -> String:
	var key := ""
	for path in SOURCES:
		if path.ends_with(".png"):
			key += FileAccess.get_md5("res://"+path)
		else:
			key += FileAccess.get_file_as_string("res://"+path).replace("\r","").md5_text()
	return key.md5_text()

func open() -> bool:
	if not FileAccess.file_exists(PATH): return false
	file = FileAccess.open(PATH,FileAccess.READ)
	if not file or file.get_32()!=MAGIC: return false
	var key := file.get_buffer(32).get_string_from_ascii()
	# Source scripts and original textures are remapped in exported packs.
	if OS.has_feature("editor") and key!=signature(): return false
	var entries := FRAMES/GROUP*REGIONS.size()+1
	offsets = file.get_buffer(entries*4).to_int32_array()
	if offsets.size()!=entries or offsets[-1]!=file.get_length(): return false
	var blend := CanvasItemMaterial.new()
	blend.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	material = blend
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return true

func read_region(group: int, region: int) -> PackedByteArray:
	var slot := group*REGIONS.size()+region
	var length := offsets[slot+1]-offsets[slot]
	var size: int = REGIONS[region].get_area()*4*GROUP
	if length<=0 or length>size*2: return PackedByteArray()
	file.seek(offsets[slot])
	decode_count += 1
	return file.get_buffer(length)

func unpack(group: int, region: int) -> PackedByteArray:
	var size: int = REGIONS[region].get_area()*4*GROUP
	return read_region(group,region).decompress(size,FileAccess.COMPRESSION_ZSTD)

func successor(group: int) -> int:
	return group+1 if group+1<FRAMES/GROUP else 210/GROUP

func show_time(seconds: float) -> bool:
	var index := roundi(seconds*60)
	if index>=FRAMES: index = 210+(index-210)%2880
	if index==frame: return true
	var group := index/GROUP
	var part := index%GROUP
	if group!=current:
		finish_pending()
		blocks = upcoming if group==successor(current) else []
		upcoming = []
		current = group
		# Initial frame and arbitrary seeks can land anywhere in the loop.
		while blocks.size()<REGIONS.size():
			blocks.append(unpack(group,blocks.size()))
	# Spread the next three reads over separate frames, including on single-thread Web.
	if threaded:
		if pending<0:
			var packed := []
			for i in REGIONS.size(): packed.append(read_region(successor(group),i))
			pending = WorkerThreadPool.add_task(prepare.bind(packed))
	elif upcoming.size()<REGIONS.size() and part>=1+upcoming.size()*3:
		upcoming.append(unpack(successor(group),upcoming.size()))
	for i in REGIONS.size():
		var rect: Rect2i = REGIONS[i]
		var stride := rect.get_area()*4
		var data: PackedByteArray = blocks[i]
		if data.size()!=stride*GROUP: return false
		var pixels := data.slice(part*stride,(part+1)*stride)
		var image := Image.create_from_data(rect.size.x,rect.size.y,false,Image.FORMAT_RGBA8,pixels)
		if textures.size()<=i:
			textures.append(ImageTexture.create_from_image(image))
		else:
			textures[i].update(image)
	# A menu launch can draw the empty node before the first weather update.
	if frame<0: queue_redraw()
	frame = index
	return true

func _draw():
	for i in textures.size():
		draw_texture(textures[i],REGIONS[i].position)
