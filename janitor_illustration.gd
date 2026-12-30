extends RefCounted

# Local outlines follow the rig's landmarks. Draw at viewport scale so that
# antialiasing stays one pixel wide even under the Studio magnifier.
const INK := Color("261932")
const BLUE := Color("374999")
const LIT := Color("536abe")
const FOLD := Color("202759")
const DEEP := Color("161944")
const CREAM := Color("fff0d6")
const WHITE := Color("fffaf0")
const TAN := Color("f49b52")
const LIGHT := Color("ffc47a")
const RUST := Color("b95736")
const SHADE := Color("7e3829")
const GOLD := Color("ffc33b")
const RED := Color("c2383d")
const BROWN := Color("8d4e2e")
const LEATHER := Color("502736")
const NAVY := Color("3c3051")
const DARK := Color("231d3b")
var canvas: Node2D
var rig
var zoom: float
var basis := Transform2D.IDENTITY

func local(p: Vector2,angle := 0.0,x := 1.0,y := 1.0):
	basis = Transform2D(angle,Vector2(x,y),0,p)

func points(coords: Array) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(0,coords.size(),2):
		pts.append((basis*Vector2(coords[i],coords[i+1]))*zoom)
	return pts

func stroke(coords: Array,w := 0.38,color := INK):
	canvas.draw_polyline(points(coords),color,maxf(0.55,w*zoom),true)

func fill(coords: Array,color: Color,w := 0.0,rounded := false):
	var pts := points(coords)
	if rounded:
		for step in 2:
			var curve := PackedVector2Array()
			for i in pts.size():
				curve.append(pts[i-1].lerp(pts[i],0.75))
				curve.append(pts[i].lerp(pts[(i+1)%pts.size()],0.25))
			pts = curve
	canvas.draw_colored_polygon(pts,color)
	if w>0:
		pts.append(pts[0])
		canvas.draw_polyline(pts,INK,maxf(0.6,w*zoom),true)

func disc(x: float,y: float,r: float,c: Color):
	canvas.draw_circle((basis*Vector2(x,y))*zoom,r*zoom,c,true,-1,true)

func paint(node: Node2D,origin := Vector2.ZERO):
	canvas = node
	rig = canvas.rig
	zoom = maxf(1,canvas.get_global_transform_with_canvas().get_scale().x)
	canvas.draw_set_transform(origin,0,Vector2.ONE/zoom)
	var j: Dictionary = rig.joints
	canvas.draw_ellipse(Vector2(j.Hip.x-1,0)*zoom,19*zoom,1.42*zoom,Color("68394947"),true,-1,true)
	for side: int in [-1,1]:
		leg(side)
	var far: bool = rig.turn>0.8
	if far: arm(-1)
	shirt()
	if not rig.mop.is_empty(): mop()
	if not far: arm(-1)
	if rig.scratch_amount<=0: arm(1)
	if rig.look_right:
		canvas.draw_set_transform(origin+Vector2(2*j.Head.x,0),0,Vector2(-1,1)/zoom)
	head(j.Head)
	if rig.look_right:
		canvas.draw_set_transform(origin,0,Vector2.ONE/zoom)
	if rig.scratch_amount>0: arm(1)
	canvas.draw_set_transform(Vector2.ZERO)

func leg(side: int):
	var s := "L" if side<0 else "R"
	var a: Vector2 = rig.joints[s+" hip"]
	var k: Vector2 = rig.joints[s+" knee"]
	var b: Vector2 = rig.joints[s+" ankle"]
	var cast: bool = side<0 and rig.turn>0.6
	var col := DARK if cast else NAVY
	local(a,(k-a).angle()-PI/2,side,a.distance_to(k)/18)
	fill([-5,-1,4,-2,7,5,6.2,12,4.4,19,-4.3,20,-5.7,12,-7,7],col,0.65,true)
	fill([-5,0,4,-0.5,-1,3,3,2,-3,6,0,11,-4,18,-5,9],DARK)
	stroke([5.6,4,5.9,8,4.7,13],0.42,Color("655272"))
	local(k,(b-k).angle()-PI/2,side,k.distance_to(b)/17)
	fill([-4,-2,4,-2,5.4,0,4.2,2,5.7,8,4.1,14,5,16,-5.2,16,-4,14,-5,7,-4,3,-5,1],col,0.62,true)
	fill([-4.1,-3,4,-3,4,0,1.2,3,-3,-0.8,-3.9,0],col)
	fill([-4,0,-1,2,-3,1.7,-1,8,3,3,0,10,3,8,-2,14,-4,14,-3,10],DARK)
	stroke([4.3,3,4.8,7,3.8,12],0.4,Color("705b79"))
	local(b,0,-1 if rig.turn>0.8 else side)
	fill([-4,3,-4.3,-1,-3.7,-4.1,3,-4,4,-1,6.6,0,7.3,3.4],BROWN,0.65,true)
	fill([-4,1,-1.7,0,0,-3.8,-3.8,-3.6],LEATHER)
	fill([-4,2.4,6.9,2,7,3.7,-4,3.7],LEATHER,0.6)
	stroke([-4,-4,-1,-3.4,3,-4],0.8)
	if not rig.rear:
		for i in 3:
			stroke([-0.5,-2.8+i*0.9,2.9,-2.9+i*0.9],0.38,GOLD)
		fill([-0.1,1.6,1,-0.2,4,-0.5,6.7,1.3,3,0.6],Color("c08249"))
		stroke([2,0.7,3,0.4,4,0.6],0.38,LIGHT)
	for i in 3: stroke([i*2,3.8,i*2,3.05],0.5)

func shirt():
	var a: Vector2 = rig.joints.Chest
	var b: Vector2 = rig.joints.Hip
	var w: float = canvas.width*(1+0.46*rig.tension-0.21*rig.turn)
	var lean := (b-a).angle()-PI/2
	local(a,lean,w,a.distance_to(b)/20)
	var belt := 9.0/w
	var slope := sin(lean)*belt*0.93
	fill([-10,-2,-3,-5,4,-5,10,-2,14,0,13,9,belt,15-slope,belt+2,18-slope,belt,20-slope,-belt,20+slope,-belt-2,18+slope,-belt,15+slope,-14,7,-13,0],BLUE,0.68,true)
	for s: int in [-1,1]:
		local(a,lean,s*w,a.distance_to(b)/20)
		fill([12,3,9,10,4,12,8,9],FOLD)
		fill([2,12,belt,15-s*slope,belt-1,17-s*slope],FOLD)
		fill([4,-2,10,0,12,3,8,1],LIT)
		if rig.rear:
			stroke([0,2,6,0,10,0],0.42)
			fill([11,4,8,8,2,10,7,7],FOLD)
			fill([0.2,3,2,4,5,3,2,5],FOLD)
			fill([2,10,6,11,3,11.4],LIT)
			fill([3,5,7,3,9,3,6,4],LIT)
			fill([3,18,2,12,6,16,3,15],DEEP)
	if not rig.rear:
		var offset: float = -rig.turn*6
		local(a,lean,1,a.distance_to(b)/20)
		fill([offset-5,-3,offset,5,offset+5,-3],RUST,0.5)
		for s: int in [-1,1]:
			fill([offset,5,offset+4*s,-4,offset+7*s,-2,offset+7*s,3,offset+4*s,2],BLUE,0.5)
		stroke([offset,5,offset,19],0.33,DEEP)
		for y in [13,17]:
			disc(offset,y,0.86,INK)
			disc(offset,y,0.55,CREAM)
		var x := offset+2.35
		fill([x,6,x+5,6,x+5,10,x+2.5,11,x,10],BLUE,0.44)
		stroke([x,6.5,x+5,6.5],0.45,CREAM)
		stroke([x+2.6,4.2,x+2.6,7.6],1.3)
		stroke([x+2.6,4.2,x+2.6,7.6],0.82,GOLD)
		if rig.pinch>0.15:
			for sign_x in [-1,1]:
				fill([0,9,sign_x*6,10,sign_x*5,11],FOLD)
				fill([0,9,sign_x*3,13,sign_x*4,13],LIT)
		disc(offset,9,1.45,INK)
		disc(offset,9,1.12,Color("c6b7b0"))
		disc(offset,9,0.69,INK)
		disc(offset,9,0.39,CREAM)
		if canvas.clip==rig.ROUTINE:
			var shine := maxf(0,1-absf(canvas.t-8.94)*9)
			if shine>0:
				for d in [Vector2.RIGHT,Vector2.DOWN]:
					var p := Vector2(offset+1,8)
					var ray: Vector2 = d*shine*2.35
					stroke([p.x-ray.x,p.y-ray.y,p.x+ray.x,p.y+ray.y],0.46,WHITE)
	local(b,0,1-0.21*rig.turn)
	fill([-9,-1.7,9,-1.7,9,1.7,-9,1.7],LEATHER,0.66,true)
	for i in [-6,6]:
		stroke([i,-1.8,i,1.8],1.55)
		stroke([i,-1.8,i,1.8],0.94,NAVY)
	if not rig.rear:
		local(b+Vector2(-6*rig.turn,0),0,1-0.57*rig.turn)
		fill([-3,-1.9,3,-1.9,3,1.9,-3,1.9],GOLD,0.5,true)
		fill([-2.3,-1.35,2.3,-1.35,2.3,1.35,-2.3,1.35],BROWN)
		stroke([-0.8,-0.55,0,-1,0,1],0.66,GOLD)
		stroke([-0.85,1,0.85,1],0.55,GOLD)

func mop():
	var base: Vector2 = rig.mop[0]
	var top: Vector2 = rig.mop[1]
	var length := base.distance_to(top)
	local(base,(top-base).angle()-PI/2)
	stroke([0,2,0,length],2.65)
	stroke([0,2,0,length],1.66,BROWN)
	stroke([-0.44,2,-0.44,length],0.56,LIGHT)
	local(base)
	for i in range(-4,5):
		var x := i*1.72
		var y := 1.4+sin(i*8)*0.45
		var cord := [x*0.24,-5,x*0.55,-1,x*0.83,y-0.7,x,y,x+1,y,x+1.3,y-0.5]
		stroke(cord,2.38)
		stroke(cord,1.66,CREAM if i%2 else Color("ddb99a"))
	stroke([-1.9,-5,2.3,-4.5],1.75)
	stroke([-1.9,-5,2.3,-4.5],1.0,CREAM)

func arm(side: int):
	var s := "L" if side<0 else "R"
	var a: Vector2 = rig.joints[s+" shoulder"]
	var b: Vector2 = rig.joints[s+" elbow"]
	var c: Vector2 = rig.joints[s+" wrist"]
	var u := (b-a).angle()-PI/2
	var v := (c-b).angle()-PI/2
	var f: float = rig.tension
	var mass: float = canvas.mass
	var size := mass*(1+0.28*f)
	var length := a.distance_to(b)
	local(a,u,side*size,length/15)
	fill([-4,2,4,0,5+f*6,5.5,6.6+f*3.5,9,5.7+f,13,3,17,-3,17,-5.7,13,-5,7],TAN,0.64,true)
	if f>0.3:
		fill([3,5,5+4*f,6.4,5+4*f,9,5.4,7.6,3,7],LIGHT,0,true)
	fill([-4,7,-1,12,2,14,4,13,2,16,-3,16,-4,12],RUST)
	fill([4,7,5.8,9,4.8,12,4.5,10,2,9],LIGHT)
	# Sleeve grows from the shoulder to a cuff that slides up during a flex.
	var hem := 10.7-6.3*f
	local(a,u,side*size)
	fill([-5.7,hem+0.5,-5.7,hem*0.48,-5,-3,-1,-5.8,3,-5,6,-1,6.8,hem*0.6,6.9,hem+1,1,hem-0.1],BLUE,0.65,true)
	fill([-5,hem-2,-4,-1,-2,hem*0.42,0,1,-1,hem-2],FOLD)
	fill([-2,-4.7,2,-4.4,4,-2,0,-3],LIT)
	fill([-5.3,hem,-5.3,hem-1.42,0,hem-2,6.45,hem-1.26,6.45,hem,1,hem-0.77],CREAM)
	stroke([-4.9,hem+0.24,0,hem-0.05,6.25,hem+0.45],0.4)
	# Strong taper from forearm flexors to a narrow wrapped wrist.
	local(b,v,side*mass,b.distance_to(c)/13)
	fill([-3,-2,1,-3,4,-1,5,4,3.2,12,-3,12,-4.9,6,-4,1],TAN,0.65,true)
	if canvas.clip<=2:
		fill([-3.8,0,-3.3,-2.5,2.1,-3.1,3.8,-0.5,3,1,-3,1],TAN)
	elif rig.stoop>0:
		disc(0,0,2.45*mass,TAN)
	fill([-3.5,0,-1.7,6,0.2,9,-2.5,10,-4.2,5],RUST)
	fill([1,-1,3.6,1,4,4,2.4,8,2.8,4],LIGHT)
	stroke([-2.2,1,-0.3,4,0.2,6],0.27,RUST)
	local(c,v,side*mass)
	fill([-3.7,-4.1,3.6,-4.1,3.6,-0.1,-3.6,0.2],RED,0.55,true)
	stroke([-3.3,-2.3,0,-2.6,3.2,-2.1],0.4,SHADE)
	stroke([-1.2,-3.5,1.1,-0.5],0.45,CREAM)
	stroke([1.2,-3.4,-1.2,-0.6],0.45,CREAM)
	var gripping: bool = rig.targets.has(s+" grip")
	var closed: bool = gripping or rig.pinch>0.1 or rig.scratch_amount>0 or rig.tension>0 or canvas.clip==5 or (rig.cart_hand and side>0)
	if not closed:
		local(c,v*0.5,side)
		fill([-3,0,2.9,-0.1,3.6,4,2,8,0.2,9,-2,8,-2,4,-3.4,6,-4.2,4],TAN,0.59,true)
		for i in 3:
			stroke([-1+i*1.4,4.8,-1.5+i*1.3,7.3+sin(i)],0.31,SHADE)
		fill([-2.7,0.4,0,1,-2,2,-2.7,4.5],LIGHT)
	elif gripping:
		# Center the curled fingers on the handle rather than beyond the wrist.
		local(c,(rig.mop[1]-rig.mop[0]).angle()+PI/2,side)
		fill([-3,-3,2,-3.9,4,-2,3.8,2,2,3.5,-2,3.7,-4,2],TAN,0.55,true)
		for i in 3:
			stroke([-3.3,-1.5+i*1.6,-0.6,-1.2+i*1.6,0.5,-0.9+i*1.6],0.35,SHADE)
		fill([3,-2.8,1,-3.6,-1.5,-2.7,-1.3,-1.1,1,-1,2.4,1],LIGHT,0.42,true)
	elif rig.pinch>0.1:
		# Aim the index fingertip at the fastening and leave its rim visible.
		local(c,v,-side)
		fill([-3,-0.6,2.6,-0.6,3.3,1,2.7,3.5,1.3,4.2,-2.2,4,-3.4,2],TAN,0.52,true)
		stroke([-1.9,2,0.2,3.5],0.32,SHADE)
		stroke([0,1.8,1.9,3.3],0.32,SHADE)
		fill([-3,-0.4,-3.7,2.9,-2.8,5.1,-1.7,5.3,-1.4,3,-0.1,1.5],LIGHT,0.45,true)
		if side<0:
			fill([1.3,1.2,2.9,1,1.6,5.5,0.2,6.2,-0.3,5,0.8,3],TAN,0.43,true)
	else:
		local(c,v,side)
		fill([-3,-1,2.4,-1,4,1.6,3.7,4,1.3,5.3,-2,4.9,-3.6,3.2],TAN,0.64,true)
		for i in 3:
			stroke([-1.2+i*1.4,3,-1.4+i*1.4,4.65],0.33,SHADE)
		fill([-3.2,0,-0.6,1.3,0.3,2.9,-1,3.6,-2.4,2.4,-3.4,3.2,-4.2,2.2],LIGHT,0.44,true)

func head(h: Vector2):
	var turn: float = rig.head_turn
	var tilt: float = -0.23*rig.stoop+0.12*rig.glance+0.1*rig.pinch+(0.12 if canvas.expression==2 else 0.0)
	local(h,tilt,0.9,0.9)
	if rig.head_back:
		fill([-5,1,5,1,4,8,-4,8],RUST,0.58)
		fill([-8,-3,8,-3,9,1,7,0,8,5,5,4,3,7,1,5,-2,7,-5,4,-7,5,-9,0,-8,0],CREAM,0.68)
		# Keep the straight hair edge from (6,2) to (2,6) free of collinear
		# vertices. Subpixel head turns can otherwise fail triangulation.
		fill([-7,1,-4,3,-1,4,3,2,2,4,6,2,2,6,1,4,-2,6,-4,4],Color("c69f94"))
		if turn>0.15:
			local(h+Vector2(-6.9,0),tilt,turn,0.88)
			fill([1,-3,-1,-3,-2,1,-4.2,2,-1.7,3,-1,6,1,5],TAN,0.45,true)
			if canvas.moustache:
				fill([-1,2,-4,4,-2,5,1,3],CREAM,0.34,true)
			fill([-1,-1,1,-2,3,-1,1,3,0,2],TAN,0.45,true)
	else:
		face(h,tilt)
	local(h,tilt,0.9,0.9)
	fill([-8,-3,-7.7,-8,-5,-11,0,-11.8,5,-11,8,-8,8,-2],BLUE,0.63,true)
	fill([-7,-5,-6,-9,-3,-10,-4,-7,-4,-5],LIT)
	stroke([2,-10.9,4,-8,4.5,-4],0.32,FOLD)
	disc(0,-11.25,0.78,INK)
	disc(0,-11.45,0.5,LIT)
	if rig.head_back:
		if turn>0.1:
			fill([-7,-4,-8-turn*6,-2,-6,-2],FOLD,0.4)
		fill([-8,-4,0,-3,8,-4,8,-1,0,0,-8,-1],FOLD,0.56,true)
		fill([-3,-0.7,-2,-3,2,-3,3,-0.7],INK,0,true)
	else:
		var x := turn*-5.0
		local(h,tilt,0.9,0.9)
		fill([x-3+turn,-8,x+3,-8.5,x+3,-5.4,x-3+turn,-5.2],GOLD,0.42,true)
		fill([-8,-4,3,-4.8,7,-3.4,3,-2.6,-3,-2.9,-9-turn*5,-1.8],FOLD,0.56,true)
		stroke([-8,-3.6,0,-4.3,5,-3.8],0.4,LIT)

func face(h: Vector2,tilt: float):
	var turn: float = rig.head_turn
	var expr: int = canvas.expression
	if expr==0 and rig.glance>0.5: expr = 2
	if rig.blink: expr = 3
	var down: bool = rig.pinch>0 or rig.stoop>0.2 or expr==1
	fill([-7,-5,7,-5,7.8,1,6,6,3,9,-3-3*turn,9,-7-1.6*turn,5,-8,0],TAN,0.69,true)
	fill([-6,2,-1,5,4,4,7,0,5,6,2,8,-3,8],RUST)
	fill([-3,6,3,6,1,8,-2,8],TAN)
	for s: int in [-1,1]:
		if s<0 and turn>0.72: continue
		var ear := h+Vector2(7.0*s-2.5*turn,0).rotated(tilt)
		local(ear,tilt,0.92*s,0.92)
		fill([-2,-4,2,-6,1,-4,3,-4,1,-1,2,3,-1,5,-2,1],CREAM,0.49,true)
		fill([0,-1,2,-2,3,-1,2,2,0,3,-0.6,2],TAN,0.5,true)
		stroke([0,1,1,0,1.8,0.2],0.4,RUST)
	var pivot := h+Vector2(-turn*5.2,0).rotated(tilt)
	if turn>0.8:
		local(pivot)
		fill([-2,1,-1,5,0,7,3,7,5,4,4,1],TAN,0,true)
		stroke([0,5.5,2.4,5.25],0.5)
		if expr==3:
			stroke([-1,-0.3,1,0.1,3,-0.6],0.48)
		else:
			var eye := Vector2(1.65 if expr==2 else 0.1,0.42 if expr==1 else -0.2)
			fill([-1,-1,0,-2,2,-2.5,3,-1,2.5,1.2,0,1.3],WHITE,0.33,true)
			disc(eye.x,eye.y,0.88,INK)
			disc(eye.x-0.25,eye.y-0.35,0.21,WHITE)
		if expr==4: disc(0,5.6,1,INK)
		fill([-2,-2,0,-3.3,4,-3.6,5,-4,4,-2.3,1,-2.2,-1,-1.2],CREAM,0.4,true)
		if canvas.moustache:
			fill([-3,2,1,1.3,4,2.8,6,2,5,4,3,5,0,4,-3.8,4],CREAM,0.5,true)
		fill([-1,-0.6,-4,1,-4.8,2.3,-2,3,0.1,2,0,1],TAN,0.45,true)
		return
	for s: int in [-1,1]:
		if s<0 and turn>0.72: continue
		local(pivot,tilt,s*(0.89+0.12*turn*s),0.9)
		var raised := -1.26 if expr==2 and s>0 else 0.0
		if expr==3:
			stroke([1,0.35,2.4,1,4,0.94,5,0.12],0.52)
		else:
			var size := 1.32 if expr==4 else 0.72
			fill([0.58,0.2,1.4,-1.7*size,4,-2.3*size,5.5,-1,5,1.4*size,2.1,2.2*size],WHITE,0.18,true)
			var gaze := 1.0 if expr==2 else -turn*0.88
			var x := 2.92+gaze*s
			var y := 0.51 if down else 0.04
			disc(x,y,0.83,INK)
			disc(x+0.22,y-0.42,0.29,WHITE)
		var brow := -1.1+raised-(0.8 if expr==4 else 0.0)
		var arch := 1.35 if expr==1 else 0.75
		fill([0.2,brow-1,2,brow-arch-1.6,5,brow-2.1,6.6,brow-2.5,5.5,brow-0.6,3.8,brow-arch,0.6,brow+0.65],CREAM,0.3,true)
		stroke([3.8,2.1,5.4,1.5,5.9,1],0.27,SHADE)
		stroke([4.7,2.5,6,2.1],0.22,SHADE)
	local(pivot,tilt,0.91-turn*0.22,0.9)
	if expr==4:
		disc(0,5.6,1.18,INK)
	else:
		stroke([-2,5.8,0,5.4,2,5.9],0.54)
	if canvas.moustache:
		fill([-0.1,2,-3.9,1.85,-6,3.6,-7.7,4.1,-6.8,5.2,-4,5.9,-1.6,5,0,4.1,2,5.4,5.2,5.8,7.7,4,6,3.8,3.7,2,1,1.8],CREAM,0.55,true)
		fill([-6.6,4.6,-4.4,4.9,-1.4,3.8,-3.4,5.2,-5.1,5.4],Color("d6ada0"))
		fill([1,4,4.9,4.7,6.5,4.5,5.1,5.4,3.2,5.3],Color("d6ada0"))
	fill([-1.35,0,-2.4-turn,1.65,-1.8-turn,2.8,0,3.35,2,2.4,1.5,0.9],TAN,0.45,true)
	disc(-0.74-turn,1.52,0.58,LIGHT)
