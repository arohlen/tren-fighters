extends Control

const Fighter = preload("res://fighter.gd")
const Mint = Color("35f5cf")
const Coral = Color("ff596f")
var font := SystemFont.new()

func _ready():
	size = Vector2(1280,720)
	font.font_names = PackedStringArray(["Arial Black","Helvetica Neue","Arial"])
	font.font_weight = 1000
	for i in 2:
		var actor := Fighter.new()
		actor.collision_layer = 0
		actor.collision_mask = 0
		actor.position = Vector2(698,514) if i==0 else Vector2(1082,489)
		actor.scale = Vector2.ONE*4.4
		actor.facing = 1 if i==0 else -1
		actor.ink = Mint if i==0 else Coral
		actor.look = Fighter.Gear.BRO if i==0 else Fighter.Gear.OLD_SCHOOL
		actor.anim = Fighter.Strike.PUNCH if i==0 else Fighter.Strike.KICK
		actor.wind = 0.095
		actor.lean = 6 if i==0 else -4
		actor.air = 0.4 if i==0 else 1.0
		actor.stride = 0.85
		actor.phase = 1.5
		add_child(actor)

func _draw():
	for y in range(0,720,3):
		draw_rect(Rect2(0,y,1280,3),Color("10102d").lerp(Color("ac467a"),y/720.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	for i in 145:
		draw_circle(Vector2(rng.randf()*1280,rng.randf()*405),rng.randf_range(0.5,1.8),Color("fff3dc99"))
	for r in [260,226,194]:
		draw_circle(Vector2(896,320),r,Color("ffba8616") if r>194 else Color("ffbe83"))
	for layer in 2:
		for x in range(0,1280,63):
			var top := rng.randi_range(396,555)+layer*92
			draw_rect(Rect2(x,top,64,720-top),Color("462858") if layer==0 else Color("231d40"))
			for y in range(top+10,720,19):
				for j in 3:
					if rng.randf()<0.45:
						draw_rect(Rect2(x+10+16*j,y,8,5),Color("ffbf9155"))
	draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(610,0),Vector2(462,720),Vector2(0,720)]),Color("0f1129f5"))
	draw_line(Vector2(610,0),Vector2(462,720),Color("63558c"),3)
	for i in 2:
		var x := 567+403*i
		draw_rect(Rect2(x,525,276,37),Color("111329"))
		draw_rect(Rect2(x,525,276,5),Mint if i==0 else Coral)
		for j in 10:
			draw_line(Vector2(x+21+j*26,538),Vector2(x+13+j*26,551),Color("41355d"),5)
	draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2(-0.15,1),Vector2(87,0)))
	for i in 2:
		var at := Vector2(0,118+i*79)
		var word := "TREN" if i==0 else "FIGHTERS"
		var pt := 93 if i==0 else 76
		draw_string(font,at+Vector2(4,6),word,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,Color("58335f"))
		draw_string(font,at,word,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,Mint if i==0 else Color("fff3da"))
