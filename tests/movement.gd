extends SceneTree

var a
var b
var failures := 0

func check(ok: bool, label: String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures += 1

func tick(n: int, axis := 0.0, down := false, jump := false, dash := false):
	for i in n:
		await physics_frame
		b.step(1.0/120,0,false,false,false)
		a.step(1.0/120,axis,down,jump and i==0,dash and i==0)

func _initialize():
	run.call_deferred()

func run():
	var arena = load("res://arena.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	a = arena.players[0]
	b = arena.players[1]
	await tick(24)
	check(a.is_on_floor(),"floor")
	await tick(12,1.0)
	check(a.velocity.x==360,"acceleration")
	await tick(10)
	check(absf(a.velocity.x)<1,"stop")
	await tick(2,0.0,true)
	check(a.collider.shape.size.y==42,"crouch")
	await tick(49,0.0,false,true)
	check(absf(a.position.y-470)<5,"jump height")
	await tick(25)
	check(a.is_on_floor() and absf(a.position.y-490)<2,"one-way landing")
	await tick(12,0.0,true,true)
	check(a.position.y>495,"drop through")
	await tick(50)
	await tick(18,1.0,false,false,true)
	check(a.velocity.x>900,"dash")
	await tick(2,1.0,false,false,true)
	check(a.velocity.x<=360,"dash cooldown")
	await tick(10)
	await tick(35,0.0,false,true)
	await tick(2,0.0,false,true)
	check(not a.extra and a.velocity.y < -600,"double jump")
	await tick(10)
	var vy = a.velocity.y
	await tick(1,0.0,false,true)
	check(a.velocity.y>vy,"no third jump")
	await tick(120)
	a.position = Vector2(70,430)
	await tick(20,-1.0)
	check(a.is_on_wall(),"wall contact")
	await tick(1,-1.0,false,true)
	check(a.velocity.x>0 and a.used_wall==1,"wall jump")
	await tick(34,-1.0)
	a.extra = false
	var before = a.velocity.y
	await tick(1,-1.0,false,true)
	check(a.is_on_wall() and a.velocity.y>before,"no repeated wall jump")
	await tick(150)
	a.position = Vector2(770,630)
	await tick(60,1.0)
	check(absf(b.position.x-a.position.x-26)<1,"body blocking")
	a.position = b.position-Vector2(0,100)
	await tick(36)
	check(a.support()==b,"stand on head")
	await tick(35,-1.0)
	check(a.position.x<b.position.x-50,"separate")
	a.position = Vector2(415,480)
	a.velocity = Vector2.ZERO
	await tick(28)
	await tick(18,1.0)
	check(not a.is_on_floor() and a.grace>0,"coyote window")
	await tick(1,1.0,false,true)
	check(a.velocity.y< -790 and a.extra,"late ground jump")
	a.position = Vector2(700,610)
	a.velocity = Vector2(0,400)
	a.extra = false
	await tick(8,0.0,false,true)
	check(a.velocity.y< -700,"buffered landing jump")
	quit(int(failures>0))
