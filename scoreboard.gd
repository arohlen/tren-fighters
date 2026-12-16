extends Node2D

const WHITE = Color("fff7ec")
const DARK = Color("111329")
const GOLD = Color("ffd66c")
var font := SystemFont.new()

func _ready():
	z_index = 100
	font.font_names = PackedStringArray(["Arial","Helvetica","DejaVu Sans"])
	font.font_weight = 900

func label(value: String,y: float,size: int,color: Color,x:=640.0):
	var origin := Vector2(x-font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2,y)
	draw_string_outline(font,origin,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,6,DARK)
	draw_string(font,origin,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw():
	var game = get_parent()
	var stage = game.arena
	var t: float = float(game.remaining)/game.rate
	if game.phase==game.Phase.COUNTDOWN:
		var count := ceili(t-0.35)
		label("ROUND %02d   /   %s" % [game.number,stage.MAPS[stage.layout]],169,23,WHITE)
		var pulse := pow(fposmod(t-0.35,1.0),5)
		label(str(count) if count>0 else "FIGHT!",292,100+int(16*pulse),GOLD)
		if game.number==1:
			var hint := "    •    2–4   PLAYERS" if Input.get_connected_joypads().size()>=2 else ""
			var mode := "LAN   •   ESC / START   MENU" if game.lan.online else "L   LAN    •    P   PRACTICE    •    ESC / START   MENU"+hint
			if OS.has_feature("web"):
				mode = ("ONLINE" if game.lan.online else "P   PRACTICE")+"    •    ESC / START   MENU"
			label("%d PLAYERS    •    FIRST TO %d    •    %s" % [game.seats,game.target,mode],685,18,WHITE)
		return
	var final: bool = game.phase==game.Phase.FINISHED
	var won: bool = game.winner>=0
	var accent: Color = stage.colors[game.winner] if won else GOLD
	var progress := 1.0 if final else clampf((2.0-t)*4,0,1)
	draw_rect(Rect2(0,0,1280,720),Color(0.04,0.04,0.12,0.58))
	var height: int = 188+game.seats*50
	draw_rect(Rect2(350,150,580,height),Color("101126f5"))
	draw_rect(Rect2(350,150,580,5),accent)
	label("MATCH COMPLETE" if final else "ROUND %02d" % game.number,197,21,WHITE)
	var title: String = stage.names[game.winner]+" WINS" if won else ("TIME UP  /  DRAW" if game.timeout else "DRAW")
	label(title,262+12*(1-progress),min(49,780/maxi(1,title.length())),accent)
	for i in game.seats:
		var y: int = 313+i*50
		var color: Color = stage.colors[i]
		label(stage.names[i],y,min(21,145/maxi(1,stage.names[i].length())),color,452)
		var step := minf(48,310.0/game.target)
		for j in game.target:
			var point := Vector2(557+j*step,y-8)
			draw_circle(point,11,Color("363754"),true,-1,true)
			if j<game.scores[i]:
				var scale_in := progress if i==game.winner and j==game.scores[i]-1 else 1.0
				draw_circle(point,10*scale_in,color,true,-1,true)
		label(str(game.scores[i]),y,25,WHITE,870)
	var prompt := "SPACE   REMATCH" if not game.lan.online or game.lan.host else "WAITING FOR HOST"
	label(prompt if final else "NEXT ROUND",190+height,20,WHITE)
