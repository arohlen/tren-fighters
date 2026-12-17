extends RefCounted

static func limb(c,a: Vector2,joint: Vector2,tip: Vector2,col: Color):
	c.draw_line(a,joint,col,6.6,true)
	c.draw_line(joint,tip,col,6.6,true)
	c.draw_circle(joint,3.3,col,true,-1,true)
	c.draw_circle(tip,4.6,col,true,-1,true)

static func routine(c,origin: Vector2,s: float,ink: Color,t: float,side: float,win: bool):
	var zoom: Vector2 = Vector2(side,1)*s/c.scale.x
	c.draw_ellipse(origin,23*absf(zoom.x),4*zoom.y,Color(0,0,0,0.3))
	c.draw_set_transform(origin,0,zoom)
	var far := ink.darkened(0.28)
	var stretch := 0.0 if win else smoothstep(0,0.42,t)*(1-smoothstep(0.69,1.08,t))
	var flex := smoothstep(0.48,0.79,t) if win else smoothstep(0.76,1.15,t)*(1-smoothstep(1.93,2.38,t))
	var look := smoothstep(0.12,0.23,t)*(1-smoothstep(0.36,0.48,t)) if win else 0.0
	var surprise := smoothstep(0.85,0.95,t)*(1-smoothstep(1.22,1.45,t)) if win else 0.0
	var slump := 0.0 if win else smoothstep(1.57,1.82,t)*(1-smoothstep(2.07,2.39,t))
	var hip := Vector2(0,-27)
	var neck := Vector2(4*slump-4*surprise,-48-3*stretch+4*slump)
	var head := neck+Vector2(-3*look+2*slump,-7-2*surprise)
	limb(c,hip,Vector2(-7,-16),Vector2(-12,-4),far)
	limb(c,hip,Vector2(6,-16),Vector2(12,-4),ink)
	var back := Vector2(-14,-29).lerp(Vector2(-12,-75),stretch).lerp(Vector2(-5,-28),flex)
	limb(c,neck,Vector2(-13,-38).lerp(Vector2(-18,-61),stretch).lerp(Vector2(-17,-34),flex),back,far)
	c.draw_line(hip,neck,ink,9,true)
	c.draw_circle(hip,4.5,ink,true,-1,true)
	var elbow := Vector2(11,-38).lerp(Vector2(18,-61),stretch).lerp(neck+Vector2(23,5),flex)
	var hand := Vector2(15,-29).lerp(Vector2(12,-75),stretch).lerp(neck+Vector2(22,-11),flex)
	limb(c,neck,elbow,hand,ink)
	var bump := elbow.lerp(neck,0.35)
	if win:
		var pop := smoothstep(0.8,0.92,t)*(1-smoothstep(1.01,1.22,t))
		c.draw_circle(bump+Vector2.UP*(1+2*pop),3+2*flex+2*pop,ink,true,-1,true)
		if pop>0:
			for i in 3:
				var ray := Vector2.UP.rotated((i-1)*0.55)
				c.draw_line(bump+ray*11,bump+ray*(11+5*pop),Color(Color.WHITE,pop),1.2,true)
	# Separate his jaw from the flex without adding a permanent face outline.
	if flex>0:
		c.draw_arc(head,11.4,0.12,1.96,18,ink.darkened(0.19*flex),1.6,true)
	c.draw_circle(head,11.5,ink,true,-1,true)
	var gaze := Vector2(4.5-9*look, -1-3*stretch+flex*(3 if not win else 2*surprise))
	var blink := 1-smoothstep(0.018,0.084,absf(t-(0.72 if win else 1.49)))
	for d in [-1,1]:
		c.draw_ellipse(head+gaze+Vector2(d*2.6,0),1.75+0.4*surprise,lerpf(2.7+surprise-1.6*slump,0.52,blink),Color.WHITE,true,-1,true)
	c.draw_set_transform(Vector2.ZERO)
