extends StaticBody2D

var cooldown := 0.0

func _init():
	var solid := CollisionShape2D.new()
	solid.shape = RectangleShape2D.new()
	solid.shape.size = Vector2(40,40)
	add_child(solid)

func advance(dt: float):
	if cooldown>0:
		cooldown = maxf(0,cooldown-dt)
		queue_redraw()

func bump(fighter):
	if cooldown>0 or fighter.dead or not fighter.is_on_ceiling():
		return
	for i in fighter.get_slide_collision_count():
		var hit = fighter.get_slide_collision(i)
		if hit.get_collider()!=self or hit.get_normal().y<0.9:
			continue
		var arena := get_parent()
		if arena.enabled.is_empty():
			return
		cooldown = 5
		arena.spawn_weapon(arena.enabled.pick_random(),position-Vector2(0,34),Vector2(fighter.facing*90,-265))
		queue_redraw()
		return

func _draw():
	draw_rect(Rect2(-20,-20,40,40),Color("201532"))
	draw_rect(Rect2(-17,-17,34,34),Color("594964") if cooldown else Color("ffcb51"))
	draw_rect(Rect2(-17,13,34*(1-cooldown/5),4),Color("fff3ae"))
	var diamond := PackedVector2Array([Vector2(0,-12),Vector2(10,-2),Vector2(0,8),Vector2(-10,-2)])
	draw_colored_polygon(diamond,Color("422340"))
	draw_circle(Vector2(0,-2),4,Color("ffebe0") if not cooldown else Color("92799b"))
