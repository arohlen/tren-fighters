extends Node

# Keep the original dance ID for LAN snapshots.
const DANCE := 3
var serial := 0
var action := 0
var remaining := 0.0

func request():
	if remaining <= 0:
		perform(DANCE, serial+1)

func perform(code: int, sequence: int):
	if code != DANCE or sequence <= serial:
		return
	serial = sequence
	action = DANCE
	remaining = 2.4

func _process(dt):
	if remaining > 0:
		remaining = maxf(0,remaining-dt)
		if remaining == 0:
			action = 0
		get_parent().queue_redraw()
