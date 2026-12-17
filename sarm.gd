extends RefCounted

const Gear = preload("res://accessory.gd")
const DARK := Color("191529")

static func bass(t: float) -> float:
	var beat := clampf((t-1.88)/1.02,0,1)
	return pow(sin(beat*PI*3),4)

static func bud_offset(t: float) -> Vector2:
	var out := smoothstep(0.55,0.83,t)*(1-smoothstep(1.48,1.76,t))
	return Vector2(-16,3+sin(t*39)*4)*out

static func battery(c,s: float,t: float):
	if t>=2.2:
		notes(c,s,t-2.2)
	if t<0.08 or t>2.2:
		return
	var p := Vector2(-23,-21)*s
	var charged := t>1.82
	c.draw_rect(Rect2(p+Vector2(8,-2)*s,Vector2(3,4)*s),DARK)
	c.draw_rect(Rect2(p-Vector2(9,5)*s,Vector2(18,10)*s),DARK)
	c.draw_rect(Rect2(p-Vector2(8,4)*s,Vector2(16,8)*s),Color.WHITE,false,s)
	for i in (3 if charged else 1):
		c.draw_rect(Rect2(p+Vector2(-6+i*4.5,-2.5)*s,Vector2(3.5,5)*s),Color("70ff90") if charged else Color("ff364c"))

static func notes(c,s: float,t: float):
	for i in 2:
		var u := fmod(t+0.38*i,2.4)
		if u>=1:
			continue
		var col := Color("70f5f0" if i==0 else "ffcf55")
		col.a = sin(PI*u)
		var base := Vector2(-17-10*u+sin(u*6)*2,1-u*23)*s
		c.draw_ellipse(base,2.2*s,1.65*s,col,true,-1,true)
		var top := base+Vector2(1.6,-7)*s
		c.draw_polyline(PackedVector2Array([base+Vector2.RIGHT*s,top,top+Vector2(3,1.5)*s]),col,1.5*s,true)

static func arm(c,a,b,d,col,s):
	c.draw_line(a*s,b*s,col,6.6*s,true)
	c.draw_line(b*s,d*s,col,6.6*s,true)
	c.draw_circle(b*s,3.3*s,col,true,-1,true)
	c.draw_circle(d*s,4.6*s,col,true,-1,true)

# Pose coordinates are relative to the feet. A separate pose keeps the
# celebration independent of held items, knockback and the last input.
static func mirror(c,origin: Vector2,s: float,ink: Color,t: float,side: float):
	var shade := ink.darkened(0.28)
	var reach := smoothstep(0,0.17,t)*(1-smoothstep(1.63,1.8,t))
	var pull := smoothstep(0.17,0.37,t)*(1-smoothstep(1.40,1.63,t))
	var fluff := smoothstep(0.17,0.42,t)*(1-smoothstep(0.52,0.73,t))
	var flex := smoothstep(0.52,0.78,t)*(1-smoothstep(1.36,1.63,t))
	var pump := smoothstep(0.8,0.96,t)*(1-smoothstep(1.27,1.39,t))
	var unit: float = s/c.scale.x
	var head := Vector2(3*flex,-55+2*flex)
	var neck := Vector2(0,-47)
	var hip := Vector2(0,-27)
	var ear := head+Vector2(-10,1)
	var bud := ear+Vector2(-13,15)*pull
	var hand := Vector2(-14,-28).lerp(bud+Vector2(-2,3),reach)
	var elbow := neck+Vector2(18+20*flex,11-2*flex-23*fluff)
	var fist := Vector2(14,-28).lerp(Vector2(32,-62),flex)
	fist = fist.lerp(head+Vector2(6-15*smoothstep(0.35,0.56,t),-19),fluff)
	c.draw_set_transform(origin,0,Vector2(side,1)/c.scale.x)
	arm(c,hip,Vector2(-6,-15),Vector2(-13,-4),shade,s)
	arm(c,hip,Vector2(10,-16),Vector2(14,-4),ink,s)
	arm(c,neck,Vector2(-18,-31-9*reach),hand,shade,s)
	c.draw_line(hip*s,neck*s,ink,9*s,true)
	c.draw_circle(hip*s,4.5*s,ink,true,-1,true)
	c.draw_circle(head*s,11.5*s,ink,true,-1,true)
	c.draw_set_transform(origin+Vector2(head.x*side,head.y)*unit,0,Vector2(side,1)/c.scale.x)
	Gear.draw_sarm(c,s,false,t,-5*fluff,fluff*3*sin(t*16))
	c.draw_set_transform(origin,0,Vector2(side,1)/c.scale.x)
	arm(c,neck,elbow,fist,ink,s)
	for x in [2,7]:
		c.draw_ellipse((head+Vector2(x+flex,-1+flex*3))*s,1.75*s,2.7*s,Color.WHITE,true,-1,true)
	c.draw_set_transform(origin+Vector2(head.x*side,head.y)*unit,0,Vector2(side,1)/c.scale.x)
	Gear.expression(c,Gear.SARM,0,Vector2(flex,flex*3),s)
	c.draw_set_transform(origin,0,Vector2(side,1)/c.scale.x)
	var muscle := neck.lerp(elbow,0.69)+Vector2(0,-pump*5)
	c.draw_circle(muscle*s,(3.4+9*pump)*s,ink,true,-1,true)
	if pump>0.15:
		c.draw_arc(muscle*s,(2+8*pump)*s,3.6,5.3,14,shade,1.4*s,true)
	if t>1.3 and t<1.53:
		for i in 4:
			var v := Vector2.from_angle(PI*i/4-PI*0.55)
			c.draw_line((muscle+v*10)*s,(muscle+v*15)*s,Color("ffcf55"),1.7*s,true)
	var offset := bud-Vector2(-10,0.3)
	c.draw_set_transform(origin+Vector2(offset.x*side,offset.y)*unit,0,Vector2(side,1)/c.scale.x)
	Gear.draw_sarm(c,s,true)
	c.draw_set_transform(Vector2.ZERO)
