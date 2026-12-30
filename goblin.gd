extends RefCounted

const DARK := Color("260e28")
const RED := Color("f52c48")

const IDLE_DURATION := 5.2

static func pump_size(t: float) -> float:
	var size := 0.0
	for i in 3:
		var u := clampf((t-0.38-i*0.36)/0.3,0,1)
		size += (3+i)*smoothstep(0,0.73,u)+sin(PI*u)*1.3
	# Pressure holds while the finger covers the hole.
	return size-4*smoothstep(1.88,2.42,t)-12*smoothstep(2.91,3.98,t)+4*smoothstep(4.66,5.08,t)

static func wobble(t: float) -> float:
	return sin((t-2.91)*23)*smoothstep(2.88,3.04,t)*(1-smoothstep(3.12,4.2,t))

static func sag(t: float) -> float:
	return smoothstep(2.93,3.96,t)*(1-smoothstep(4.61,4.99,t))

static func poke(t: float) -> float:
	return smoothstep(2.02,2.43,t)*(1-smoothstep(2.91,3.36,t))

static func finger(t: float) -> Vector2:
	var press := smoothstep(2.38,2.5,t)*(1-smoothstep(2.78,2.93,t))
	return Vector2(-0.36,0.93)*(8.5+pump_size(t)-2.4*press)

# Draw in mirrored, neck-relative coordinates so the hole and finger stay together.
static func repair(c,center: Vector2,elbow: Vector2,rest: Vector2,col: Color,t: float):
	if t<1.88 or t>4.05:
		return
	var hole := center+finger(t)
	var reach := poke(t)
	c.draw_circle(hole,1.6,DARK,true,-1,true)
	if reach>0:
		var palm := rest.lerp(hole+Vector2(-8,6),reach)
		palm.y += 3*sin(PI*reach)
		var joint := elbow.lerp(palm,0.43)+Vector2(0,7*reach)
		c.draw_polyline(PackedVector2Array([elbow,joint,palm]),col,8.5,true)
		c.draw_circle(palm,5.8,col,true,-1,true)
		var tip := palm+Vector2(8,-6)*reach
		c.draw_line(palm.lerp(tip,0.4),tip,DARK,5.1,true)
		c.draw_line(palm,tip,col,3.8,true)
		c.draw_circle(tip,2.1,col,true,-1,true)
		for i in 2:
			c.draw_line(palm+Vector2(i*2,1),palm+Vector2(i*2+1,4),col.darkened(0.4),1,true)
	var burst := t>=2.91
	var elapsed := t-(2.91 if burst else 1.88)
	for i in (6 if burst else 3):
		var u := (elapsed-0.1*i)/(0.52 if burst else 0.32)
		if u<=0 or u>=1:
			continue
		var dir := Vector2(0.82,0.57).rotated(sin(i*4.0)*0.29)
		var steam := Color("ddfaff",sin(PI*u)*0.88)
		var p := hole+dir*u*(21 if burst else 14)
		c.draw_line(p,p+dir*6,steam,1.6,true)
		c.draw_ellipse(p+dir*6,(7 if burst else 4)*u,4*u,steam,true,-1,true)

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

static func face(c,tint: Color,s: float,t: float,power: float,flare: float,victory: float,flashes: float,story := -1.0):
	var pulse := (0.5+0.5*sin(t*(7+power*4)))*flashes
	var steam := fmod(t,3.2)
	var stare := smoothstep(0.06,0.33,story)*(1-smoothstep(4.54,4.78,story))
	var shock := smoothstep(1.88,2.04,story)*(1-smoothstep(4.52,4.7,story))
	if story>=0:
		steam = story-4.58 if story>=4.58 else 1.0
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
		var gaze := Vector2(1.38,0.1+1.15*sag(story))*stare
		c.draw_circle((eye+gaze)*s,(1.55+intensity-0.46*shock)*s,Color("fff3a2"),true,-1,true)
		c.draw_line(Vector2(4.5,-2-4*shock)*s,Vector2(4.5+side*7.5,-5.7+shock+side*stare)*s,DARK,2.7*s,true)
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
