extends Node2D

signal recruited(player: int, count: int)

const PULSE = preload("res://nugget/Bombaclat.wav")
const GOLD := Color("ffca48")
const RADIUS := 165.0
const REQUIRED := 2
var teams := []
var marks := []
var claiming := []
var window := []
var sequence := 0
var origin := Vector2.ZERO
var converted := false
var voice := AudioStreamPlayer.new()
@onready var arena = get_parent()

func _ready():
	z_index = 8
	voice.stream = PULSE
	add_child(voice)
	for i in arena.players.size():
		teams.append(i)
		marks.append(0)
		claiming.append(-1)
		window.append(0.0)

func advance(dt):
	for i in marks.size():
		if marks[i]:
			window[i] -= dt
			if window[i] <= 0:
				marks[i] = 0

func pulse(user):
	var player: int = arena.players.find(user)
	var team: int = teams[player]
	var count := 0
	origin = user.position - Vector2(0,32)
	converted = false
	for i in teams.size():
		var p = arena.players[i]
		if p.dead or teams[i] == team or user.position.distance_to(p.position) > RADIUS:
			continue
		if claiming[i] != team:
			marks[i] = 0
		claiming[i] = team
		window[i] = 3.0
		marks[i] += 1
		if p.item:
			p.item.cancel()
		p.stun = maxf(p.stun,0.35)
		if marks[i] == REQUIRED:
			# A captain brings their followers along. A follower can switch alone.
			for j in teams.size():
				if j == i or teams[j] == i:
					if not arena.players[j].dead:
						count += 1
					teams[j] = team
					marks[j] = 0
			converted = true
	if count:
		recruited.emit(player,count)
	sequence += 1
	present()

func present(remote := false):
	for i in teams.size():
		if teams[i] != i:
			arena.players[i].look = preload("res://accessory.gd").RASTA_TAM
			arena.players[i].queue_redraw()
	if not remote:
		arena.ring(origin,RADIUS,GOLD)
	if converted:
		arena.fx.burst(origin,"crumbs")
		if not remote:
			arena.ring(origin,68,Color.WHITE)
	voice.stop()
	voice.volume_db = -7 + linear_to_db(maxf(0.00001,arena.settings.volume))
	if arena.settings.volume > 0:
		voice.play()

func snapshot():
	return [teams,marks,sequence,origin,converted]

func apply(state):
	teams = state[0]
	marks = state[1]
	if state[2] > sequence:
		sequence = state[2]
		origin = state[3]
		converted = state[4]
		present(true)

func _process(_dt):
	if sequence:
		queue_redraw()

func _draw():
	for i in teams.size():
		var p = arena.players[i]
		if p.dead:
			continue
		var point: Vector2 = p.position - Vector2(0,99)
		if marks[i]:
			draw_circle(point,11,Color("221530"))
			draw_circle(point,8,Color("c96416"))
			draw_circle(point-Vector2(1,2),6,GOLD)
			draw_circle(point+Vector2(2,-4),2,Color.LIGHT_YELLOW)
		elif teams[i] != i:
			var color: Color = arena.players[teams[i]].ink
			draw_rect(Rect2(point-Vector2(17,9),Vector2(34,18)),Color("19142c"))
			draw_string(ThemeDB.fallback_font,point+Vector2(-16,5),"P%d" % (teams[i]+1),HORIZONTAL_ALIGNMENT_CENTER,32,14,color)
			draw_line(point+Vector2(-16,9),point+Vector2(16,9),GOLD,2)
