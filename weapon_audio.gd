extends Node

signal triggered(cue: StringName)

const RATE := 24000
const FIRE := [&"snap", &"thump", &"chatter", &"crack", &"launch", &"lob", &"slash", &"zap"]
# Each layer is [delay ms, length ms, start Hz, end Hz, tone gain,
# filtered noise gain, noise smoothing coefficient, attack ms].
const LAYERS := {
	&"menu_tick": [[0,58,940,740,.25,.06,.65,2]],
	&"menu_select": [[0,94,590,660,.38,0,0,3],[46,128,920,990,.32,0,0,4]],
	&"menu_back": [[0,96,780,660,.34,0,0,3],[45,124,530,440,.30,0,0,4]],
	&"menu_adjust": [[0,75,480,555,.32,.08,.42,2]],
	&"bonk": [[0,195,510,132,.72,.26,.4,1],[9,128,882,530,.27,0,0,3]],
	&"squeak": [[0,94,590,1580,.42,0,0,4],[65,135,1660,420,.39,.11,.5,2]],
	&"impact": [[0,295,205,42,.86,1.1,.37,1],[39,290,418,84,.41,.62,.18,2]],
	&"count": [[0,154,440,440,.47,0,0,4]],
	&"fight": [[0,245,880,880,.4,0,0,4],[32,240,1320,1320,.21,0,0,6]],
	&"warning": [[0,140,740,740,.38,0,0,3]],
	&"timeout": [[0,300,380,215,.46,0,0,5],[200,510,260,122,.45,0,0,5]],
	&"draw": [[0,320,460,440,.36,0,0,4],[130,380,355,330,.3,0,0,4]],
	&"victory": [[0,220,523,523,.38,0,0,5],[95,240,659,659,.36,0,0,5],[190,260,784,784,.33,0,0,5],[300,490,1047,1047,.32,0,0,5]],
	&"snap": [[0,100,620,105,.65,.82,.8,1],[32,88,245,80,.4,.18,.3,1],[74,42,1720,1220,.18,.28,.8,1]],
	&"thump": [[0,350,160,43,.9,1.8,.22,2],[0,140,450,75,.3,.85,.85,1],[152,75,820,320,.24,.68,.65,2],[226,64,340,160,.25,.5,.5,1]],
	&"chatter": [[0,82,360,114,.62,.86,.54,1],[22,40,1300,610,.24,.2,.9,1]],
	&"crack": [[0,98,1020,136,.52,1.2,.98,1],[0,340,189,57,.76,.61,.25,1],[76,310,1670,425,.22,.21,.56,4],[178,340,246,74,.16,.48,.29,4]],
	&"launch": [[0,265,231,51,.88,1.0,.38,1],[20,425,105,630,.22,1.2,.2,48]],
	&"lob": [[0,48,2010,1160,.35,.32,.78,1],[36,222,210,520,.23,.7,.32,51]],
	&"slash": [[0,180,1180,148,.22,1.2,.38,46],[42,244,2530,1940,.14,.12,.87,2]],
	&"zap": [[0,226,1940,95,.57,0,0,2],[7,188,2810,186,.18,0,0,2]],
	&"bounce": [[0,74,730,421,.46,.38,.55,1],[3,110,1470,1330,.15,0,0,1]],
	&"ricochet": [[0,130,720,2460,.35,0,0,1],[12,112,1340,3240,.11,0,0,1]],
	&"clang": [[0,74,311,105,.42,.8,.86,1],[0,320,1770,1720,.27,0,0,1],[4,213,2840,2820,.15,0,0,1]],
	&"blast": [[0,430,200,50,.78,1.5,.4,1],[28,382,98,32,.48,1.2,.16,2]],
	&"boom": [[0,590,137,37,1,1.4,.33,1],[37,665,92,28,.76,1.6,.14,4],[126,423,65,41,.51,1.1,.22,8]],
	&"empty": [[0,43,1910,1330,.27,.25,.87,1],[21,47,754,579,.28,.18,.51,1]],
	&"throw": [[0,150,490,128,.15,.96,.29,36]],
	&"hit": [[0,118,246,65,.58,.64,.34,1]],
	&"pickup": [[0,74,625,720,.26,.23,.55,1],[47,115,1070,1220,.31,0,0,1]]
}

static var clips := {}
var voices: Array[AudioStreamPlayer] = []
var cursor := 0
var variation := RandomNumberGenerator.new()

func _ready():
	if clips.is_empty():
		for cue in LAYERS:
			clips[cue] = render_clip(LAYERS[cue],hash(cue))
	for i in 12:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)

func play(cue: StringName, gain_db := 0.0):
	triggered.emit(cue)
	var volume: float = get_node("/root/Settings").volume
	if volume<=0 or AudioServer.get_driver_name()=="Dummy":
		return
	var voice := voices[cursor]
	cursor = (cursor+1)%voices.size()
	voice.stream = clips[cue]
	voice.volume_db = -7.0 + gain_db + linear_to_db(volume)
	voice.pitch_scale = variation.randf_range(0.96,1.04)
	voice.play()

static func render_clip(layers: Array, noise_seed: int) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = noise_seed
	var mix := PackedFloat32Array()
	for layer in layers:
		var start := int(layer[0]*RATE/1000)
		var count := int(layer[1]*RATE/1000)
		var attack := int(layer[7]*RATE/1000)
		mix.resize(maxi(mix.size(),start+count))
		var phase := 0.0
		var noise := 0.0
		for i in count:
			var u := float(i)/count
			var envelope := minf(1.0,float(i)/attack)*pow(1-u,2.4)
			var pitch := lerpf(layer[3],layer[2],pow(1-u,4))
			phase += TAU*pitch/RATE
			noise = lerpf(noise,rng.randf_range(-1,1),layer[6])
			mix[start+i] += envelope*(sin(phase)*layer[4]+noise*layer[5])
	var pcm := PackedByteArray()
	pcm.resize(mix.size()*2)
	for i in mix.size():
		pcm.encode_s16(i*2,int(30000*tanh(mix[i])))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = pcm
	return clip
