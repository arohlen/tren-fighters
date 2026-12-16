extends "res://tests/latency.gd"

func run():
	var guest = setup_game()
	var host = setup_game()
	host.arena.position.x = 2000
	var replica = guest.lan.replica
	var packets := {}
	var local = guest.arena.players[1]
	var opponent = guest.arena.players[0]
	var authority = host.arena.players[1]
	local.position = Vector2(1100,629)
	authority.position = local.position
	var worst := 0.0
	var penetration := 0.0
	var remote_penetration := 0.0
	var largest_visual_step := 0.0
	var landed := false
	var resets := 0
	var pending := []
	var input := 0
	var last_delivery := 0
	for t in 430:
		await physics_frame
		guest.lan.frame = t
		var jump := int(t%130>=37 and t%130<45)
		host.arena.move_player(0,DT,[0.0,jump,Vector2.ZERO])
		if t%130 in [37,45] or t%12==0:
			if t%130 in [37,45]:
				guest.lan.input_changes[1] = t
			last_delivery = maxi(last_delivery,t+9+[1,5,-4,0,-3,6][(t/5)%6])
			pending.append([last_delivery,t,jump])
		if pending.size() and pending[0][0]<=t:
			var sample = pending.pop_front()
			host.lan.input_ticks[1] = sample[1]
			host.lan.input_changes[1] = sample[1]
			input = sample[2]
		elif host.lan.input_ticks.has(1):
			host.lan.input_ticks[1] += 1
		host.arena.move_player(1,DT,[0.0,input,Vector2.ZERO])
		if t%4==0 and t%52!=0:
			packets[t+9+[0,2,-1,1][(t/4)%4]] = [replica.capture(host),t]
		var before: Vector2 = local.position
		var shown: Vector2 = before+local.visual_offset
		if packets.has(t):
			replica.apply(guest,packets[t][0],SEATS,2,packets[t][1])
		replica.animate(guest,[[],[0.0,jump,Vector2.ZERO]],2,SEATS,DT)
		if t<38:
			continue
		worst = maxf(worst,absf(local.position.y-before.y))
		largest_visual_step = maxf(largest_visual_step,absf(local.position.y+local.visual_offset.y-shown.y))
		if t>124:
			remote_penetration = maxf(remote_penetration,opponent.position.y-480)
		if local.is_on_floor() and absf(local.position.y-480)<1:
			landed = true
		if landed:
			penetration = maxf(penetration,local.position.y-480)
		if t%130==36 and absf(local.position.y-480)>1:
			resets += 1
	print("Landed ",landed," penetration ",penetration," biggest step ",worst," missed landings ",resets)
	print("Remote penetration ",remote_penetration," biggest visible step ",largest_visual_step)
	quit(0 if landed and penetration<1 and worst<9 and resets==0 and remote_penetration<1 and largest_visual_step<9 else 1)
