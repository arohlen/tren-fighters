extends StaticBody2D

const RING_SIZES := [37,63,112]
const FLEX_RADIUS := 114
const SPARKS := [Color.SILVER,Color.MEDIUM_PURPLE,Color.GOLD]
var tier := 0
var impact_age := 1.0
var latch_age := 1.0
var flex := false
var meter := Node2D.new()
var cooldown := 0.0:
	set(value):
		if value==cooldown: return
		var latched := cooldown>0 and value==0
		if latched or cooldown==0: queue_redraw()
		cooldown = value
		meter.visible = cooldown>0
		meter.queue_redraw()
		if latched and is_inside_tree():
			latch_age = 0.0
			set_process(true)
			get_parent().sfx.play_latch()

func _init():
	set_process(false)
	meter.visible = false
	meter.draw.connect(draw_meter)
	add_child(meter)
	var solid := CollisionShape2D.new()
	solid.shape = RectangleShape2D.new()
	solid.shape.size = Vector2(40,40)
	add_child(solid)

func reveal(rarity: int, show_arms: bool):
	tier = rarity
	flex = show_arms
	impact_age = 0
	latch_age = 1
	set_process(true)
	queue_redraw()

func _process(dt):
	impact_age += dt
	latch_age += dt
	queue_redraw()
	if impact_age>=0.58 and latch_age>=0.32:
		set_process(false)

func advance(dt: float):
	if cooldown>0:
		cooldown = maxf(0,cooldown-dt)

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
		var rarity: int = arena.Weapon.TIERS[kind]
		# A wider gold burst carries the bonus pose through the existing effect RPC.
		var bonus: bool = kind==arena.K.NUGGET or (kind==arena.K.RAGE and arena.fx.rng.randf()<0.2)
		arena.ring(position,FLEX_RADIUS if bonus else RING_SIZES[rarity],SPARKS[rarity])
		arena.sfx.play([&"clang",&"rare",&"legend"][rarity])
		arena.spawn_weapon(kind,position-Vector2(0,34),Vector2(fighter.facing*90,-265))
		queue_redraw()
		return

const INK := Color("231932")
const STEEL := Color("847b93")
const LIGHT := Color("fff5cb")

func panel(x: float, y: float, cut: float, color: Color):
	draw_colored_polygon(PackedVector2Array([
		Vector2(-x+cut,-y),Vector2(x-cut,-y),Vector2(x,-y+cut),Vector2(x,y-cut),
		Vector2(x-cut,y),Vector2(-x+cut,y),Vector2(-x,y-cut),Vector2(-x,-y+cut)]),color)

func _draw():
	var ready := cooldown<=0
	var flash: float = get_parent().settings.flashes
	if impact_age<0.58:
		if flex: draw_flex()
		if impact_age<0.3 and flash>0: draw_sparks(flash)
	# Squash the art only. Keep the top lip anchored to the collision box.
	var press := sin(PI*minf(impact_age/0.16,1))
	var stretch := Vector2(1+0.07*press,1-0.18*press)
	var offset := Vector2(0,-3.6*press)
	meter.position = offset
	meter.scale = stretch
	draw_set_transform(offset,0,stretch)
	# Chamfered steel case with an enamel face and protective corner bolts.
	panel(20,20,5,INK)
	panel(18,18,4,Color("b14d29") if ready else Color("48425c"))
	draw_set_transform(offset+Vector2(0,-2)*stretch,0,stretch)
	panel(18,16,4,Color("ffb735") if ready else STEEL)
	draw_polyline(PackedVector2Array([Vector2(-17,-11),Vector2(-13,-15),Vector2(13,-15),Vector2(17,-11)]),LIGHT if ready else Color("afa9bb"),2,true)
	panel(15,12,4,Color("663032") if ready else INK)
	panel(14,11,4,Color("302039") if ready else Color("443951"))
	for side in [-1,1]:
		for row in [-1,1]:
			var bolt := Vector2(side*14,row*12)
			draw_circle(bolt,1.65,INK)
			draw_circle(bolt+Vector2(0,-0.4),0.8,LIGHT if ready else STEEL)
	# Chunky chrome dumbbell. The shaft and four plates read at match scale.
	draw_set_transform(offset+Vector2(0,-2)*stretch,-0.24,stretch)
	var metal := LIGHT if ready else Color("82778a")
	draw_line(Vector2(-12,0),Vector2(12,0),INK,6,true)
	draw_line(Vector2(-12,0),Vector2(12,0),metal,3,true)
	for side in [-1,1]:
		for outer in [true,false]:
			var x: float = side*(10.0 if outer else 6.0)
			var h := 4.5 if outer else 7.0
			var a := Vector2(x,-h)
			var b := Vector2(x,h)
			draw_line(a,b,INK,6,true)
			draw_line(a,b,metal,3.8,true)
			if ready:
				draw_line(b-Vector2(0,3),b,Color("e59354"),3.8,true)
				draw_line(a,a+Vector2(0,2),Color.WHITE,3.8,true)
	draw_set_transform(offset,0,stretch)
	draw_rect(Rect2(-13,12,26,6),INK)
	if ready:
		for side in [-1,1]:
			draw_line(Vector2(side*7,15),Vector2(side*11,15),LIGHT,2)
		draw_polyline(PackedVector2Array([Vector2(-5,17),Vector2(0,13),Vector2(5,17)]),INK,6,true)
		draw_polyline(PackedVector2Array([Vector2(-5,17),Vector2(0,13),Vector2(5,17)]),LIGHT,2.4,true)
		if latch_age<0.32 and flash>0:
			var x := lerpf(-12,12,latch_age/0.32)
			var shine := Color(LIGHT,0.65*flash*sin(PI*latch_age/0.32))
			draw_line(Vector2(x+3,-12),Vector2(x-3,8),shine,4,true)
			draw_line(Vector2(x,-17),Vector2(x+5,-17),shine,2,true)

# Only the fill changes during the five-second recharge. Retain the steelwork.
func draw_meter():
	for i in 5:
		var segment := Rect2(-12+5*i,13,4,4)
		meter.draw_rect(segment,Color("534860"))
		var amount := clampf(5-cooldown-i,0,1)
		if amount>0:
			segment.size.x *= amount
			meter.draw_rect(segment,Color("ffbb3c"))

func draw_sparks(flash: float):
	var t := impact_age/0.3
	for side in [-1,1]:
		for i in 2+tier:
			var ray := Vector2(side,0).rotated(side*(-0.9+1.6*i/(1+tier)))
			var point := ray*(24+(13+tier*4)*(1-pow(1-t,3)))+Vector2(0,12*t*t)
			var end := point+ray*(7-5*t)
			draw_line(point,end,Color(INK,flash*(1-t)),4,true)
			draw_line(point,end,Color(SPARKS[tier],flash*(1-t)),2.3,true)

func draw_flex():
	var pose := smoothstep(0.02,0.16,impact_age)*(1-smoothstep(0.40,0.58,impact_age))
	if pose<0.02: return
	for side in [-1,1]:
		draw_set_transform(Vector2(side*16,2),side*(1-pose)*0.55,Vector2(side*pose,pose))
		var skin := Color("ea7e38")
		for edge in [2,0]:
			var tone := INK if edge else skin
			draw_line(Vector2.ZERO,Vector2(21,5),tone,10+edge*2,true)
			draw_circle(Vector2(9,-1),7+edge,tone,true,-1,true)
			draw_circle(Vector2(21,4),5+edge,tone,true,-1,true)
			draw_line(Vector2(22,5),Vector2(21,-14),tone,9+edge*2,true)
			draw_circle(Vector2(18,-16),5.6+edge,tone,true,-1,true)
		draw_polyline(PackedVector2Array([Vector2(16,-5),Vector2(16,1),Vector2(13,3)]),INK,1.6,true)
		draw_line(Vector2(6,4),Vector2(15,6),Color("b14d29"),2.5,true)
		draw_circle(Vector2(14,-14),2.6,INK,true,-1,true)
		draw_circle(Vector2(14,-14),1.6,skin,true,-1,true)
		draw_arc(Vector2(9,-1),5,3.8,5.1,8,LIGHT,1.5,true)
		draw_line(Vector2(16,-9),Vector2(26,-10),INK,5,true)
		draw_line(Vector2(16,-9),Vector2(26,-10),Color.GOLD,2.6,true)
		for x in [16,19]: draw_line(Vector2(x,-21),Vector2(x,-18),INK,1,true)
	draw_set_transform(Vector2.ZERO)
