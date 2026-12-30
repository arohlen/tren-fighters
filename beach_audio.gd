extends Node

# Map-local playback. Guests read the replicated cue without sending another sound.
const Sound = preload("res://weapon_audio.gd")
const Beach = preload("res://muscle_beach.gd")
const EFFECTS := {
	"links": [[19,105,1960,1770,.38,.55,.72,2],[77,170,1140,1010,.54,.28,.66,2],[86,245,410,108,.12,1.3,.14,40]],
	"rush": [[0,230,260,75,.35,1.35,.21,20],[0,125,1080,560,.18,.32,.5,5],[18,165,0,0,0,.41,.69,27]],
	"plates": [[0,230,178,87,.66,1,.25,3],[8,220,1220,1192,.3,.2,.6,1],[107,160,913,900,.29,.45,.6,2]],
	"creak": [[0,450,157,225,.46,.39,.09,30],[88,360,360,449,.21,.23,.17,18],[236,460,263,150,.36,.33,.13,38],[270,340,520,305,.14,.12,.19,22],[407,305,295,184,.22,.21,.17,25]]
}
static var clips := {}
var surf := AudioStreamPlayer.new()
var warning := AudioStreamPlayer.new()
var scenery := AudioStreamPlayer.new()
var previous := 0.0
var last_state := 0
var duck := 0.0

static func waves() -> AudioStreamWAV:
	# Crossfade the extra wash into the beginning without a dip at the seam.
	var rng := RandomNumberGenerator.new()
	rng.seed = 572
	var pcm := PackedByteArray()
	var count := 12000*9
	pcm.resize(count*2)
	var low := 0.0
	var foam := 0.0
	var overlap := 1200
	for i in range(-256,count+overlap):
		var noise := rng.randf_range(-1,1)
		low = lerpf(low,noise,.044)
		foam = lerpf(foam,noise,.39)
		if i<0: continue
		var phase := TAU*i/count
		var swell := pow(.5+.5*sin(2*phase+.61*sin(phase)),2)
		var wash := low*(.78+.48*swell)+foam*(.06+.24*swell)
		var index := 2*(i%count)
		var value := wash*25000
		if i>=count:
			var blend := (i-count)*PI/(2*overlap)
			value = value*cos(blend)+pcm.decode_s16(index)*sin(blend)
		pcm.encode_s16(index,clampi(int(value),-32767,32767))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = 12000
	clip.data = pcm
	clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
	clip.loop_end = count
	return clip

func _ready():
	for player in [surf,warning,scenery]:
		add_child(player)
	if AudioServer.get_driver_name()=="Dummy":
		set_process(false)
		return
	if clips.is_empty():
		clips.surf = waves()
		for key in EFFECTS:
			clips[key] = Sound.render_clip(EFFECTS[key],hash(key))
	surf.stream = clips.surf
	get_parent().sfx.triggered.connect(combat)

func combat(cue):
	# The one-second countdown beep overlaps the first trolley lift.
	if cue==&"count": return
	duck = .38

func _process(dt):
	var arena = get_parent()
	var weather = arena.background.weather
	var now: float = weather.seconds
	var state := absi(arena.beach.cue())
	var volume: float = get_node("/root/Settings").volume
	var gain := linear_to_db(maxf(volume,.0001))
	duck = maxf(0,duck-dt)
	warning.volume_db = gain-10
	if state!=last_state and state in [Beach.Cue.SWING,Beach.Cue.DANGER]:
		duck = .38
		warning.stream = clips.links if state==Beach.Cue.SWING else clips.rush
		if volume>0: warning.play()
	elif state==Beach.Cue.LOCKED:
		warning.stop()
	last_state = state
	scenery.volume_db = gain-19-9*smoothstep(0,.32,duck)
	if weather.running and now>previous and now-previous<.25 and volume>0:
		var t := fposmod(now,48)
		var before := t-(now-previous)
		if before<1.05 and t>=1.05 and weather.contest.enabled:
			scenery.stream = clips.creak
			scenery.play()
		var catch_time: float = weather.bench.START+4.33
		if before<catch_time and t>=catch_time and weather.bench.visible:
			scenery.stream = clips.plates
			scenery.play()
	previous = now
	if volume<=0:
		warning.stop()
		scenery.stop()
	surf.volume_db = gain-25-6*smoothstep(0,.32,duck)
	if volume<=0 or not weather.ocean or not weather.running:
		surf.stop()
	elif not surf.playing:
		surf.play()
