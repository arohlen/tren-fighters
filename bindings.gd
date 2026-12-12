extends RefCounted

const ACTIONS := ["Move left","Move right","Crouch","Jump","Dash","Punch","Kick","Pick up","Fire / use","Throw","Aim left","Aim right","Aim up","Aim down","Emote"]
const TITLES := ["Keyboard 1","Keyboard 2","Mouse · P1","Controller"]
const MOUSE := 2
const PAD := 3
const RESERVED := [KEY_ESCAPE,KEY_L,KEY_P,KEY_M,KEY_R,KEY_0,KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9]
const BUTTONS := ["A / South","B / East","X / West","Y / North","Back","Guide","Start","L3","R3","LB","RB","D-pad up","D-pad down","D-pad left","D-pad right","Share","Paddle 1","Paddle 2","Paddle 3","Paddle 4","Touchpad"]
const AXES := ["Left stick ←","Left stick →","Left stick ↑","Left stick ↓","Right stick ←","Right stick →","Right stick ↑","Right stick ↓","LT −","LT","RT −","RT"]
# Zero clears a binding. Pad buttons use index + 1 and signed axes use 100 + axis*2 + sign.
const DEFAULTS := [
	[KEY_A,KEY_D,KEY_S,KEY_SPACE,KEY_SHIFT,KEY_F,KEY_G,KEY_E,KEY_Q,KEY_T,0,0,0,0,KEY_V],
	[KEY_LEFT,KEY_RIGHT,KEY_DOWN,KEY_UP,KEY_ENTER,KEY_J,KEY_K,KEY_U,KEY_I,KEY_O,0,0,0,0,KEY_H],
	[0,0,0,0,0,0,0,0,MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT,0,0,0,0,0],
	[100,101,103,JOY_BUTTON_A+1,JOY_BUTTON_X+1,JOY_BUTTON_RIGHT_SHOULDER+1,JOY_BUTTON_B+1,JOY_BUTTON_Y+1,111,JOY_BUTTON_LEFT_SHOULDER+1,104,105,106,107,JOY_BUTTON_DPAD_UP+1]
]
var slots := DEFAULTS.duplicate(true)
var path := "user://controls.cfg"

func valid(col: int, code: int) -> bool:
	if code==0:
		return true
	if col==PAD:
		return (code>=1 and code<=BUTTONS.size() and code!=JOY_BUTTON_START+1) or (code>=100 and code<112 and code not in [108,110])
	if col==MOUSE:
		return code in [1,2,3,8,9]
	return code>0 and code<KEY_CODE_MASK and code not in RESERVED

func change(col:int,row:int,code:int) -> bool:
	if not valid(col,code):
		return false
	var old = slots[col][row]
	for other in ([0,1] if col<2 else [col]):
		var index: int = slots[other].find(code)
		if code!=0 and index>=0:
			slots[other][index] = old
	slots[col][row] = code
	return true

func restore():
	var file := ConfigFile.new()
	if file.load(path)!=OK:
		return
	var candidate = file.get_value("controls","v1")
	if not candidate is Array or candidate.size()!=4:
		return
	# Upgrade older profiles without stealing custom bindings.
	if candidate.all(func(c): return c is Array and c.size()==ACTIONS.size()-1):
		for col in 4:
			var code: int = DEFAULTS[col].back()
			var used_codes: Array = candidate[0]+candidate[1] if col<2 else candidate[col]
			candidate[col].append(0 if code in used_codes else code)
	var seen := [{},{},{}]
	for col in 4:
		if not candidate[col] is Array or candidate[col].size()!=ACTIONS.size():
			return
		var used: Dictionary = seen[maxi(0,col-1)]
		for code in candidate[col]:
			if not code is int or not valid(col,code) or (code and used.has(code)):
				return
			used[code] = true
	slots = candidate

func save() -> Error:
	var file := ConfigFile.new()
	file.set_value("controls","v1",slots)
	return file.save(path)

func title(col:int,row:int) -> String:
	var code: int = slots[col][row]
	if not code:
		return "—"
	if col==MOUSE:
		return {1:"Left click",2:"Right click",3:"Middle click",8:"Mouse 4",9:"Mouse 5"}[code]
	if col==PAD:
		return AXES[code-100] if code>=100 else BUTTONS[code-1]
	return OS.get_keycode_string(code)

func pad_value(pad:int,code:int) -> float:
	if pad<0 or code==0:
		return 0
	if code<100:
		return float(Input.is_joy_button_pressed(pad,code-1))
	var axis := (code-100)>>1
	var amount := Input.get_joy_axis(pad,axis)*(1 if code%2 else -1)
	return amount if amount>0.2 else 0.0

func sample(seat:int,pad:int,mouse:Vector2,brace:bool) -> Array:
	var v := PackedFloat32Array()
	v.resize(ACTIONS.size())
	var aimed_click := false
	for i in ACTIONS.size():
		v[i] = pad_value(pad,slots[PAD][i])
		if seat<2 and slots[seat][i] and Input.is_key_pressed(slots[seat][i]):
			v[i] = 1
		if seat==0 and slots[MOUSE][i] and Input.is_mouse_button_pressed(slots[MOUSE][i]):
			v[i] = 1
			aimed_click = aimed_click or i in [8,9]
	var buttons := 128 if v[2]>0.5 else 0
	for i in range(3,10):
		if v[i]>0.4:
			buttons |= 1<<(i-3)
	var move := v[1]-v[0]
	var aim := Vector2(v[11]-v[10],v[13]-v[12])
	if aimed_click:
		aim = mouse
	elif aim.length()<0.3:
		aim = Vector2.ZERO
		if seat==1 and not slots[1].slice(10,14).any(func(k): return k!=0):
			var keys: Array = slots[1]
			var x := float(Input.is_key_pressed(keys[1]))-float(Input.is_key_pressed(keys[0]))
			aim = Vector2(x,float(not brace and Input.is_key_pressed(keys[2]))-float(Input.is_key_pressed(keys[3])))
	return [move,buttons,aim.normalized(),v[14]>0.4,Vector2(move,v[2])]
