extends RefCounted

const DARK := Color("260e28")
const RED := Color("f52c48")

static func pump_size(t: float) -> float:
	return 8*smoothstep(0.48,1.29,t)-11*smoothstep(1.49,1.97,t)+3*smoothstep(2.31,2.82,t)

static func leak(c,center: Vector2,s: float,dir: float,t: float):
	if t<1.46 or t>2.27:
		return
	for i in 3:
		var u := clampf((t-1.46-0.09*i)/0.58,0,1)
		if u<=0 or u>=1:
			continue
		var p := center+Vector2(dir*(12+u*18),-4-u*14+i*4)
		var steam := Color("ddfaff")
		steam.a = sin(PI*u)
		c.draw_line(p*s,(p+Vector2(dir*7,-4))*s,steam,1.9*s,true)
		c.draw_circle((p+Vector2(dir*8,-5))*s,3*u*s,steam,true,-1,true)

static func flex_portrait(c,actor):
	const Art = preload("res://old_school.gd")
	var origin := Vector2(165,475)
	var s := 3.0
	var t: float = 1.8-actor.victory
	var pump := smoothstep(0,0.42,t)*(1-smoothstep(1.0,1.55,t))
	var ink: Color = actor.ink
	var neck := Vector2(-4,-45-4*pump)
	c.draw_set_transform(origin,0,Vector2.ONE*s)
	for d in [-1,1]:
		var color := ink.darkened(0.2) if d<0 else ink
		Art.line(c,[Vector2(0,-26),Vector2(d*14,-16),Vector2(d*16,-4)],color,8)
		var elbow := neck+Vector2(d*33,6-6*pump)
		Art.line(c,[neck,elbow,neck+Vector2(d*26,-14-4*pump)],color,11)
		var bicep := neck.lerp(elbow,0.62)
		c.draw_circle(bicep,10+4*pump,color,true,-1,true)
		vein(c,bicep,1,t)
	Art.line(c,[Vector2(0,-26),neck],ink,16)
	c.draw_set_transform(origin+(neck+Vector2(-13,-8))*s,0,Vector2.ONE*s)
	prop(c,1,-0.65+0.07*sin(t*6))
	c.draw_set_transform(origin+(neck+Vector2(4,-7))*s)
	face(c,ink,s,t,pump,0,maxf(0.001,actor.victory),c.get_node("/root/Settings").flashes)
	c.draw_set_transform(Vector2.ZERO)

static func prop(c,s: float,angle: float,slosh := 0.0):
	var axis := Vector2.UP.rotated(angle)*s
	var cross := axis.orthogonal()
	c.draw_line(Vector2.ZERO,axis*23,DARK,4*s,true)
	c.draw_line(Vector2.ZERO,axis*23,Color.WHITE,2*s,true)
	c.draw_line(axis*5,axis*18,DARK,8*s,true)
	c.draw_line(axis*6,axis*17,Color.WHITE,5.5*s,true)
	var fill := PackedVector2Array([axis*6-cross*2,axis*6+cross*2,axis*(14+slosh)+cross*2,axis*(14-slosh)-cross*2])
	c.draw_colored_polygon(fill,Color("beef27"))
	c.draw_circle(axis*(11+slosh*0.5),0.7*s,Color.WHITE,true,-1,true)
	for k in [9,12]:
		c.draw_line(axis*k,axis*k+cross*2.7,DARK,s,true)
	for k in [18,23]:
		c.draw_line(axis*k-cross*5,axis*k+cross*5,DARK,4*s,true)
		c.draw_line(axis*k-cross*4,axis*k+cross*4,Color("ff5667"),2*s,true)

static func vein(c,p: Vector2,s: float,t: float):
	var width := s*(1.15+0.32*sin(t*9))
	var branch := p+Vector2(-1,1)*s
	c.draw_polyline(PackedVector2Array([p+Vector2(-4,-4)*s,branch,p+Vector2(4,4)*s]),RED,width,true)
	c.draw_line(branch,p+Vector2(3,-2)*s,RED,width,true)

static func back(c,s: float,tint: Color,t: float,stride: float,phase: float,mount: Vector2,pump: float):
	for x in [-10,-3,5]:
		var p := Vector2(x,-5 if x==-3 else -2)*s
		c.draw_circle(p,(10.6+pump*3)*s,DARK,true,-1,true)
		c.draw_circle(p,(9.5+pump*3)*s,tint.darkened(0.17),true,-1,true)
	vein(c,Vector2(-10,-5)*s,s,t)
	prop_at_shoulder(c,s,t,stride,phase,mount)

static func prop_at_shoulder(c,s,t,stride,phase,mount):
	c.draw_set_transform(mount,c.tumble,Vector2(c.facing,1)/s)
	prop(c,s,-0.65+0.07*sin(t*6)+0.15*stride*sin(phase),0.8*sin(t*5)+1.6*stride*sin(phase-0.8))

static func face(c,tint: Color,s: float,t: float,power: float,flare: float,victory: float,flashes: float):
	var pulse := (0.5+0.5*sin(t*(7+power*4)))*flashes
	var steam := fmod(t,3.2)
	if victory>0:
		steam = 1.24-victory
	if steam<0.7:
		for side in [-1,1]:
			for i in 4:
				var u := (steam-i*0.06)*2
				if u>0 and u<1:
					var size := 1.65 if victory>0 else 1.0
					var puff := Vector2(side*(13+11*u*size+sin(u*7)*2),-9-21*u*size)
					c.draw_circle(puff*s,(1.8+3*u)*size*s,Color(1,1,1,0.68*(1-u)),true,-1,true)
	for side in [-1,1]:
		var ear := PackedVector2Array([Vector2(side*8,-5)*s,Vector2(side*19,-10)*s,Vector2(side*14,0)*s,Vector2(side*8,3)*s,Vector2(side*8,-5)*s])
		c.draw_colored_polygon(ear,tint)
		c.draw_polyline(ear,DARK,1.3*s,true)
		c.draw_line(Vector2(side*10,-1)*s,Vector2(side*15,-6)*s,tint.darkened(0.44),1.6*s,true)
	c.draw_circle(Vector2(0,-4)*s,13*s,DARK,true,-1,true)
	c.draw_circle(Vector2(0,-4)*s,11.8*s,tint,true,-1,true)
	c.draw_circle(Vector2(4,7)*s,9.3*s,DARK,true,-1,true)
	c.draw_circle(Vector2(4,7)*s,8.2*s,tint.darkened(0.14),true,-1,true)
	for i in 3:
		c.draw_line(Vector2(-4+i*4,-15)*s,Vector2(-6+i*4,-19+i%2*2)*s,DARK,1.2*s,true)
	c.draw_arc(Vector2(3,0)*s,10*s,4.35,5.22,10,tint.darkened(0.27),s,true)
	c.draw_arc(Vector2(3,0)*s,7.5*s,4.35,5.22,10,tint.darkened(0.33),s,true)
	var vein := PackedVector2Array([Vector2(-10,1),Vector2(-6,-2),Vector2(-8,-6),Vector2(-4,-9)])
	c.draw_polyline(Transform2D.IDENTITY.scaled(Vector2.ONE*s)*vein,Color("a21033"),(1.4+pulse)*s,true)
	c.draw_line(Vector2(-6,-2)*s,Vector2(-3,0)*s,RED,1.6*s,true)
	var intensity := flare*flashes
	for side in [-1,1]:
		var eye := Vector2(4.5+3.45*side,-0.6)
		if side<0 and t>0:
			eye.y += 0.9*sin(t*58)*exp(-45*pow(fmod(t,4.6)-1.12,2))
		for i in 5:
			var radius := 4+(i+1)*(0.65+power*0.25+intensity*1.1)
			c.draw_circle(eye*s,radius*s,Color(1,0.04,0.13,(5-i)*(0.022+0.013*pulse+intensity*0.025)),true,-1,true)
		c.draw_circle(eye*s,3.85*s,DARK,true,-1,true)
		c.draw_circle(eye*s,3.1*s,RED,true,-1,true)
		c.draw_circle(eye*s,(1.55+intensity)*s,Color("fff3a2"),true,-1,true)
		c.draw_line(Vector2(4.5,-2)*s,Vector2(4.5+side*7.5,-5.7)*s,DARK,2.7*s,true)
	if intensity>0:
		c.draw_line(Vector2(-3,-1)*s,Vector2(12+intensity*10,-1)*s,Color(1,0.55,0.26,intensity),1.3*s,true)
	c.draw_ellipse(Vector2(4,4)*s,3.8*s,2.4*s,DARK,true,-1,true)
	c.draw_ellipse(Vector2(4,3.3)*s,3.2*s,1.9*s,tint,true,-1,true)
	for x in [2.4,5.6]:
		c.draw_ellipse(Vector2(x,4)*s,(0.68+0.32*power)*s,0.58*s,DARK,true,-1,true)
	c.draw_ellipse(Vector2(4,9)*s,7*s,4*s,DARK,true,-1,true)
	c.draw_ellipse(Vector2(4,11)*s,3.6*s,1.15*s,Color("b52645"),true,-1,true)
	for x in [-1,2,6,9]:
		c.draw_line(Vector2(x,6)*s,Vector2(x,8.5)*s,Color("fff0b6"),2*s,true)
	for side in [-1,1]:
		var base := Vector2(4+side*6,12)*s
		var fang := PackedVector2Array([base+Vector2.LEFT*1.7*s,base+Vector2.RIGHT*1.7*s,base+Vector2(side*1.2,-6.5)*s])
		c.draw_colored_polygon(fang,Color("fff0b6"))
		fang.append(fang[0])
		c.draw_polyline(fang,DARK,0.65*s,true)
