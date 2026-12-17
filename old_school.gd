extends RigidBody2D

enum Part { HAIR, BAND, STACHE }
const DARK := Color("271928")
const BROWN := Color("713727")
const RUST := Color("ab5730")
var part: Part
var facing := 1.0

static func line(c,points: Array,col: Color,width: float):
	for i in range(1,points.size()):
		c.draw_line(points[i-1],points[i],col,width,true)
	for p in points:
		c.draw_circle(p,width/2,col,true,-1,true)

static func hair(c,wind: float):
	for i in 3:
		var root := Vector2(-7,-12+i*4)
		var tail := root+Vector2(-12-wind,-3+5*i)
		var tuft := PackedVector2Array([root+Vector2(3,-4),tail.lerp(root,0.38)+Vector2(0,-2),tail,tail+Vector2(4,3),root+Vector2(-3,4),root+Vector2(3,3)])
		c.draw_colored_polygon(tuft,BROWN)
		c.draw_polyline(tuft,DARK,1.3,true)
	for i in 3:
		var p := Vector2(6-i*6,-12-2*sin(i*1.6))
		var wave := [p,p+Vector2(-1,-3),p+Vector2(-6,-4),p+Vector2(-8-wind*0.5,-5)]
		line(c,wave,DARK,7)
		line(c,wave,BROWN,4.9)
		line(c,[p+Vector2(-1,-3),p+Vector2(-5,-4)],RUST,1.4)

static func band(c,p: Vector2,compression := 0.0):
	var stripe := [p+Vector2(-12,0),p+Vector2(1,1),p+Vector2(11,0)]
	line(c,stripe,DARK,8-compression)
	line(c,stripe,Color.WHITE,6.1-compression)
	for d in [-1,1]:
		var shift := Vector2(0,d*(1.9-compression*0.35))
		line(c,[stripe[0]+shift,stripe[1]+shift,stripe[2]+shift],Color("ee3547") if d<0 else Color("2865d8"),2)

static func moustache(c,p: Vector2,flap := 0.0):
	for d in [-1,1]:
		var end := p+Vector2(d*8,6+flap)
		var half := [p+Vector2(d,0),p+Vector2(d*5,-0.5),p+Vector2(d*7,1),end]
		line(c,half,DARK,5.7)
		line(c,half,BROWN,3.8)
		line(c,[half[0],half[1]],RUST,1.1)
		line(c,[half[2],end+Vector2(-d,-1)],RUST,0.8)
		line(c,[half[1]+Vector2(0,1.2),half[2]+Vector2(-d,1.4)],DARK,0.65)

static func chest(c,p: Vector2,ink: Color,pump := 0.0):
	c.draw_ellipse(p,8+6*pump,6+2*pump,ink,true,-1,true)
	c.draw_arc(p+Vector2(1,0),2.2,-1.7,3.6,13,DARK,1.1,true)
	c.draw_arc(p,1,3.5,6.7,9,DARK,1.1,true)

static func face(c,t: float,wind: float,flap: float,squish: float,glance: float,boost := false):
	hair(c,wind)
	band(c,Vector2(0,-10+0.6*squish),squish)
	var brow := maxf(glance,smoothstep(0.8,1,sin(t*2.7)))
	for x in [1,8]:
		var eye := Vector2(x+glance,-0.6+glance*1.2)
		c.draw_ellipse(eye,2.1,2.2,Color.GREEN_YELLOW if boost else Color.WHITE,true,-1,true)
		var pupil := eye+Vector2(0.55+0.38*glance,0.25)
		c.draw_circle(pupil,1.24,DARK,true,-1,true)
		c.draw_circle(pupil+Vector2(-0.4,-0.5),0.44,Color.WHITE)
		var lift := brow*2 if x==1 else 0.0
		line(c,[Vector2(x-2.6,-3.6-lift),Vector2(x+2.4,-2.3-lift if x==1 else -4.4)],DARK,2)
	moustache(c,Vector2(4,5),flap)

static func routine(c,origin: Vector2,s: float,ink: Color,t: float,side: float,win: bool):
	var zoom: Vector2 = Vector2(side,1)*s/c.scale.x
	c.draw_ellipse(origin,23*absf(zoom.x),4*zoom.y,Color(0,0,0,0.3))
	c.draw_set_transform(origin,0,zoom)
	var hold := 0.0 if win else smoothstep(0.24,0.69,t)*(1-smoothstep(1.86,2.02,t))
	var strain := hold*smoothstep(0.82,1.82,t)
	var puff := 0.0 if win else smoothstep(1.86,2.09,t)*(1-smoothstep(2.12,2.68,t))
	var pump := smoothstep(0,0.2,t)*(1-smoothstep(1.62,1.78,t)) if win else hold
	var twist := smoothstep(0.47,0.65,t) if win else 0.0
	var point := smoothstep(0.94,1.14,t) if win else 0.0
	var far := ink.darkened(0.23)
	var hip := Vector2(0,-27)
	var neck := Vector2(-5*hold+10*puff+(7*twist-13*point)*pump,-48-4*pump+8*puff)
	var scan := 0.0 if win else sin(t*TAU/0.55)*(1-smoothstep(0.26,0.55,t))
	var head := neck+Vector2(1+2*puff+scan*3,-8)
	for d in [-1,1]:
		var foot := Vector2(d*(12+4*pump),-4)
		line(c,[hip,hip.lerp(foot,0.5)+Vector2(3+3*point,0),foot],far if d<0 else ink,8)
	var waist := hip.lerp(neck,0.46)+Vector2(-10*hold+5*puff,0)
	line(c,[hip,waist,neck],ink,9-2*hold)
	if puff>0:
		c.draw_circle(waist,4+8*puff,ink,true,-1,true)
	chest(c,neck+Vector2(3,5),ink,pump)
	for d in [-1,1]:
		var shoulder := neck+Vector2(d*(5+4*pump),4)
		var elbow := neck+Vector2(d*12,13)
		var fist := hip+Vector2(d*14,-2)
		if win:
			var joint := Vector2(d*27,1).lerp(Vector2(d*17,13),twist)
			var hand := Vector2(d*21,-15).lerp(Vector2(6,15),twist)
			joint = joint.lerp(Vector2(20,-5) if d>0 else Vector2(-21,11),point)
			hand = hand.lerp(Vector2(35,-15) if d>0 else Vector2(-5,17),point)
			elbow = elbow.lerp(neck+joint,pump)
			fist = fist.lerp(neck+hand,pump)
		else:
			elbow = elbow.lerp(neck+Vector2(23*d,-7),hold)
			fist = fist.lerp(head+Vector2(12*d,-1),hold)
		var col := far if d<0 else ink.lightened(0.1)
		line(c,[shoulder,elbow,fist],col,7.5)
		c.draw_circle(shoulder.lerp(elbow,0.55)+Vector2.UP*2,4+4*pump,col,true,-1,true)
		if win and d>0 and point>0:
			line(c,[fist,fist+Vector2(7,-6)*point*pump],col,3.4)
	c.draw_circle(head,11.5,ink.lerp(Color("ff4141"),0.92*strain),true,-1,true)
	c.draw_set_transform(origin+head*zoom,scan*0.15,zoom)
	face(c,t,0,sin(t*69)*strain*2.8-puff*4,0,0)
	if puff>0:
		for i in 3:
			var p := Vector2(13+28*(t-1.86),7+5*i)
			line(c,[p,p+Vector2(8,2)],Color(Color.WHITE,puff),1.6)
	if win and t>1.17 and t<1.67:
		var u := (t-1.17)/0.5
		var star := Vector2(-4+16*u,4)
		for i in 8:
			c.draw_line(star,star+Vector2.RIGHT.rotated(i*PI/4+u)*(9 if i%2==0 else 4)*sin(PI*u),Color("ffde54"),1.8,true)
		c.draw_circle(star,2*sin(PI*u),Color.WHITE)
	c.draw_set_transform(Vector2.ZERO)

static func toss(parent,kind: Part,at: Vector2,speed: Vector2,spin: float,side: float,angle := 0.0):
	var prop := new()
	prop.part = kind
	prop.collision_layer = 0
	prop.collision_mask = 1
	prop.position = parent.to_local(at)
	prop.linear_velocity = speed
	prop.angular_velocity = spin
	var hit := CollisionShape2D.new()
	hit.shape = CircleShape2D.new()
	hit.shape.radius = 10 if kind==Part.HAIR else 4
	prop.add_child(hit)
	prop.facing = side
	prop.rotation = angle
	if kind==Part.STACHE:
		hit.shape = CapsuleShape2D.new()
		hit.shape.radius = 5
		hit.shape.height = 21
		hit.rotation = PI/2
		prop.z_index = 2
		prop.gravity_scale = 0.52
	parent.add_child(prop)

func _draw():
	draw_set_transform(Vector2.ZERO,0,Vector2(facing,1))
	match part:
		Part.HAIR:
			draw_set_transform(Vector2(0,10),0,Vector2(facing,1))
			hair(self,0)
		Part.BAND:
			band(self,Vector2.ZERO)
		Part.STACHE:
			moustache(self,Vector2(0,-3))
