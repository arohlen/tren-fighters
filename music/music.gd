extends AudioStreamPlayer

const MENU = preload("res://music/level_up_dude.mp3")
const GAMEPLAY = preload("res://music/arcade_brawl.mp3")
var gameplay_position := 0.0
@onready var lan = get_parent().lan
@onready var settings = get_node("/root/Settings")

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	volume_db = -14
	get_parent().ready.connect(update_track)

func _process(_delta):
	update_track()

func update_track():
	var in_menu: bool = settings.visible or (lan.opened and (not lan.online or lan.lobby))
	var track := MENU if in_menu else GAMEPLAY
	if stream == track:
		return
	if stream == GAMEPLAY:
		gameplay_position = get_playback_position()
	stream = track
	play(0.0 if in_menu else gameplay_position)
