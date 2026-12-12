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
		var kind: int = arena.Weapon.roll(arena.enabled)
		var tier: int = arena.Weapon.TIERS[kind]
		arena.ring(position,[37,63,112][tier],[Color.SILVER,Color.MEDIUM_PURPLE,Color.GOLD][tier])
		arena.sfx.play([&"clang",&"rare",&"legend"][tier])
		if tier==2:
			arena.sfx.play(&"lightweight" if kind==arena.K.RAGE else &"rep")
		arena.spawn_weapon(kind,position-Vector2(0,34),Vector2(fighter.facing*90,-265))
		queue_redraw()
		return

func _draw():
	draw_rect(Rect2(-20,-20,40,40),Color("201532"))
	draw_rect(Rect2(-17,-17,34,34),Color("594964") if cooldown else Color("adff54"))
	draw_rect(Rect2(-17,13,34*(1-cooldown/5),4),Color("fff3ae"))
	for x in [-16,12]:
		draw_rect(Rect2(x,-17,4,29),Color("34223f"))
	draw_rect(Rect2(-8,-8,16,16),Color("251e3b"))
	draw_rect(Rect2(-9,-12,18,3),Color("251e3b"))
	draw_line(Vector2(-5,0),Vector2(5,0),Color.WHITE,3)
	draw_line(Vector2(0,-5),Vector2(0,5),Color.WHITE,3)
