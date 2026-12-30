extends Node

signal triggered(cue: StringName)

const RATE := 24000
const FIRE := [&"heave",&"disc",&"wind",&"chain",&"rattle",&"gulp",&"scream",&"press"]
const CALLS = {&"lightweight":preload("res://lightweight.wav"),&"rep":preload("res://rep.wav")}
# Each layer is [delay ms, length ms, start Hz, end Hz, tone gain,
# filtered noise gain, noise smoothing coefficient, attack ms].
const LAYERS := {
	&"growl": [[0,210,126,56,.48,.32,.045,28],[105,280,84,48,.5,.34,.036,16],[205,150,149,91,.24,.21,.08,12]],
	&"burp": [[0,84,86,154,.4,.18,.08,9],[54,185,151,64,.55,.31,.06,13],[71,152,299,128,.18,.12,.09,9]],
	&"deflate": [[110,850,1050,155,.38,.12,.43,18],[360,560,760,95,.32,.16,.34,12],[1050,180,285,58,.38,.18,.4,3]],
	&"press": [[210,85,980,240,.32,.28,.7,1],[224,320,460,95,.18,.46,.39,15]],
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
	&"heave": [[0,230,260,70,.7,.5,.3,4]],
	&"disc": [[0,260,760,156,.22,1,.5,20]],
	&"wind": [[0,260,85,370,.5,.25,.3,40]],
	&"chain": [[0,95,1720,1320,.35,.4,.7,1],[58,160,770,680,.3,.2,.6,1]],
	&"swing": [[0,235,410,80,.34,1.3,.35,41]],
	&"rattle": [[0,140,740,260,.18,.9,.65,2],[145,160,680,320,.24,.8,.58,2],[295,920,1600,2300,.19,.4,.3,240]],
	&"whistle": [[0,590,1540,2750,.25,.2,.5,18]],
	&"spray": [[0,450,470,105,.27,1.1,.69,4]],
	&"pop": [[0,315,650,55,.8,1,.45,1]],
	&"gulp": [[0,185,235,560,.43,.13,.2,15],[180,203,430,112,.54,.22,.21,12]],
	&"heartbeat": [[0,270,131,46,.86,.27,.12,4],[174,270,111,45,.84,.27,.15,4],[301,400,270,1700,.23,.33,.31,12]],
	&"scream": [[0,670,190,690,.58,.42,.6,22],[0,640,387,1383,.33,.31,.4,33],[36,630,550,2070,.21,.21,.55,32]],
	&"roar": [[0,860,240,54,.85,1.1,.22,16],[42,850,483,113,.42,.42,.3,36]],
	&"shatter": [[0,260,1200,240,.3,1,.9,1],[33,315,2700,1720,.17,.5,.9,2]],
	&"rare": [[0,230,880,880,.4,0,0,1],[78,380,1320,1320,.34,0,0,3]],
	&"legend": [[0,245,206,64,.72,.74,.18,2],[8,110,610,408,.18,.55,.42,2],[56,270,1220,1190,.24,.14,.53,2],[62,320,1910,1870,.11,.08,.51,2],[93,185,170,99,.27,.39,.12,4]],
	&"latch": [[0,54,2470,2180,.14,.83,.68,1],[39,110,186,115,.32,.94,.33,1],[43,95,1650,1610,.19,.3,.55,1]],
	&"clang": [[0,74,311,105,.42,.8,.86,1],[0,320,1770,1720,.27,0,0,1],[4,213,2840,2820,.15,0,0,1]],
	&"throw": [[0,150,490,128,.15,.96,.29,36]],
	&"hit": [[0,118,246,65,.58,.64,.34,1]],
	&"grip": [[0,98,253,112,.54,.42,.19,2],[13,86,0,0,0,.52,.33,8],[32,138,924,865,.085,.12,.28,2]],
	&"pickup": [[0,74,625,720,.26,.23,.55,1],[47,115,1070,1220,.31,0,0,1]]
}

static var clips := {}
var voices: Array[AudioStreamPlayer] = []
var cursor := 0
var last_latch_ms := -100
var variation := RandomNumberGenerator.new()

func _ready():
	if clips.is_empty():
		for cue in LAYERS:
			clips[cue] = render_clip(LAYERS[cue],hash(cue))
	clips.merge(CALLS,true)
	for i in 12:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)

func play(cue: StringName, gain_db := 0.0):
	triggered.emit(cue)
	play_local(cue,gain_db)

func play_latch():
	# Several cases can reset together, especially in a guest snapshot.
	var now := Time.get_ticks_msec()
	if now-last_latch_ms<80: return
	last_latch_ms = now
	play_local(&"latch",-8.0)

func play_local(cue: StringName, gain_db := 0.0):
	var volume: float = get_node("/root/Settings").volume
	if volume<=0 or AudioServer.get_driver_name()=="Dummy":
		return
	var voice := voices[cursor]
	cursor = (cursor+1)%voices.size()
	voice.stream = clips[cue]
	voice.volume_db = -7.0 + gain_db + linear_to_db(volume)
	voice.pitch_scale = 0.81 if cue in CALLS else variation.randf_range(0.96,1.04)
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
