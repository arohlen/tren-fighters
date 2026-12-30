extends RefCounted

const Gear = preload("res://accessory.gd")
const Art = preload("res://old_school.gd")

static func pulse(t: float,start: float,peak: float,end: float) -> float:
	return smoothstep(start,peak,t)*(1.0-smoothstep(peak,end,t))

static func routine(c,origin: Vector2,s: float,ink: Color,t: float,side: float,win: bool,duet := false):
	var zoom: Vector2 = Vector2(side,1)*s/c.scale.x
	var adjust := smoothstep(0.06,0.44,t)*(1.0-smoothstep(1.84,2.29,t)) if not win else 0.0
	var nod := adjust*(1.0-cos((t-0.44)*TAU*2.15))*0.5
	if duet:
		const Music = preload("res://sarm.gd")
		adjust = smoothstep(0,0.18,t)*(1-smoothstep(Music.BEATS-0.18,Music.BEATS,t))
		nod = Music.bass(t+Music.DROP)
	var beat := pulse(t,0.16,0.26,0.42)+pulse(t,0.49,0.59,0.75) if win else 0.0
	var ready := smoothstep(0,0.14,t)*(1.0-smoothstep(0.72,0.94,t)) if win else 0.0
	var lift := smoothstep(0.94,1.22,t)*(1.0-smoothstep(1.42,1.66,t)) if win else 0.0
	var grab := smoothstep(0.74,0.94,t)*(1.0-smoothstep(1.44,1.72,t)) if win else 0.0
	var hip := Vector2(0,-27+nod*2)
	var neck := hip+Vector2(-beat*4+lift*3,-21+nod*2+beat*2)
	var head := neck+Vector2(2*nod+lift*2,-7+nod+lift)
	var far := ink.darkened(0.25)
	c.draw_ellipse(origin,23*absf(zoom.x),4*zoom.y,Color(0,0,0,0.3))
	c.draw_set_transform(origin,0,zoom)
	for d in [-1,1]:
		var foot := Vector2(13*d,-4)
		Art.line(c,[hip,hip.lerp(foot,0.5)+Vector2(3+nod,0),foot],far if d<0 else ink,8)
	var back := neck+Vector2(-15-ready*4,18-5*ready)
	if win:
		Art.line(c,[neck,neck+Vector2(-14,8),back],far,7.5)
	else:
		var hand := neck+Vector2(16+nod*3,18-nod*5)
		Art.line(c,[neck,neck+Vector2(11,7),hand],far,7.5)
	Art.line(c,[hip,neck],ink,9)
	var sway := sin((t-0.4)*13.5)*adjust*4+beat*6
	if win and t>1.45:
		sway += sin((t-1.45)*15)*6
	var motion := Vector2(sway+lift*6,-beat*3-nod*1.6-lift*16)
	var clasp := Vector2(motion.x*0.72,12+motion.y-motion.x*motion.x*0.047)
	var plate := neck+clasp+Vector2.DOWN.rotated(-motion.x*0.058)*6
	if lift<0.5:
		c.draw_set_transform(origin+neck*zoom,0,zoom)
		Gear.draw_chain(c,1.0,motion)
	c.draw_set_transform(origin+head*zoom,side*(nod*0.19+lift*0.22-beat*0.15),zoom)
	c.draw_circle(Vector2.ZERO,11.5,ink,true,-1,true)
	for x in [2,7]:
		c.draw_ellipse(Vector2(x,-1),1.75,2.7-2.2*maxf(lift,nod),Color.WHITE,true,-1,true)
	Gear.expression(c,Gear.BRO,0,Vector2.ZERO,1,maxf(lift,nod)>0.66)
	for part in [Gear.Piece.CAP,Gear.Piece.PHONES]:
		Gear.draw_piece(c,part,1.0)
	if lift>=0.5:
		c.draw_set_transform(origin+neck*zoom,0,zoom)
		Gear.draw_chain(c,1.0,motion)
	c.draw_set_transform(origin,0,zoom)
	if win:
		var fist := (neck+Vector2(15,18)).lerp(neck+Vector2(23,-2),ready)
		fist = fist.lerp(neck+Vector2(6,7),beat).lerp(plate+Vector2(6,4),grab)
		Art.line(c,[neck+Vector2(4,8),neck+Vector2(17,15),fist],ink.lightened(0.09),7.5)
		if beat>0.6:
			for i in 3:
				var ray := Vector2.RIGHT.rotated(-0.45+i*0.5)
				c.draw_line(fist+ray*6,fist+ray*11,Color("ffdd61"),1.5,true)
		if lift>0.8:
			var star := plate+Vector2(5,-5)
			for i in 4:
				c.draw_line(star,star+Vector2.RIGHT.rotated(t*4+i*PI/2)*5,Color.WHITE,1.3,true)
	else:
		var hand := back.lerp(head+Vector2(-13,3+sin(t*16)),adjust)
		var elbow := neck+Vector2(-10-13*adjust,10-5*adjust)
		Art.line(c,[neck+Vector2(-3,4),elbow,hand],ink,7.5)
	c.draw_set_transform(Vector2.ZERO)
