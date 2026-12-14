extends SceneTree
const Sequence = preload("res://src/domain/classic_motion_sequence.gd")
const Motion = preload("res://src/domain/classic_enemy_motion.gd")
const Telemetry = preload("res://tests/classic_spawn_telemetry.gd")
var failures: int = 0

func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		push_error(label)

func _initialize() -> void:
	# Independent arithmetic oracle for every possible eight-bit state.
	for state in range(256):
		@warning_ignore("integer_division")
		var feedback: int = ((state / 128) + (state / 16) % 2) % 2
		check(Sequence.next_state(state) == (2 * state + feedback) % 256,"PRNG transition %d" % state)
	var seen: Dictionary = {}
	var state: int = 1
	while not seen.has(state) and seen.size() <= 256:
		seen[state] = true
		state = Sequence.next_state(state)
	check(seen.size() == 217 and state == 1,"boot seed orbit")
	var expected: Array[int] = [0,1,2,3,4,0,1,2]
	for i in range(8):
		for frame in range(256):
			check(Sequence.activation_slot(i,frame) == (expected[i] if frame % 16 == 0 else -1),"activation cadence")
	for x in range(160):
		check(Motion.move_one_pixel(x,false) == (x+1)%160,"right motion")
		check(Motion.move_one_pixel(x,true) == (x+159)%160,"left motion")
	check(Telemetry.encode(159,false,1) == Vector2i(0,112),"wrap coordinate encoding")
	var jet := Motion.step(Motion.Shape.JET,158,false,false,false,false,1,true,3)
	check(jet.x == 159 and not jet.left,"jet immediately moves")
	jet = Motion.step(Motion.Shape.JET,159,false,false,false,false,0,true,3)
	check(jet.x == 0,"jet wraps")
	jet = Motion.step(Motion.Shape.JET,0,true,false,false,false,1,true,3)
	check(jet.x == 159,"jet left wrap")
	check(Motion.step(Motion.Shape.JET,40,false,false,true,true,0,true,1).x == 40,"level one immobile")
	check(Motion.step(Motion.Shape.JET,40,false,false,true,true,0,false,3).x == 40,"non-running immobile")
	var boat := Motion.step(Motion.Shape.BOAT,40,false,false,true,true,0,true,2)
	check(boat.x == 39 and boat.left and boat.patrol,"collision reverses once")
	boat = Motion.step(Motion.Shape.BOAT,39,true,true,true,true,0,true,2)
	check(boat.x == 38 and boat.left and boat.patrol,"continuous collision not reversed again")
	boat = Motion.step(Motion.Shape.BOAT,38,true,true,true,false,0,true,2)
	check(boat.x == 37 and not boat.patrol,"patrol reset when clear")
	boat = Motion.step(Motion.Shape.BOAT,37,true,false,true,true,0,true,2)
	check(boat.x == 38 and not boat.left and boat.patrol,"new collision reverses again")
	check(Motion.step(Motion.Shape.BOAT,40,false,false,true,true,1,true,2).x == 40,"odd frame skipped")
	check(Motion.step(Motion.Shape.BOAT,40,false,false,false,true,0,true,2).x == 40,"inactive boat")
	check(Motion.spawn_helicopter(false)==Motion.Shape.HELI_A,"direct helicopter phase")
	check(Motion.spawn_helicopter(true)==Motion.Shape.HELI_B,"converted ship helicopter phase")
	check(Motion.animate(Motion.spawn_helicopter(true),1)==Motion.Shape.HELI_B,"converted ship odd tick phase")
	check(Motion.animate(Motion.spawn_helicopter(true),0)==Motion.Shape.HELI_A,"converted ship even tick phase")
	var heli := Motion.step(Motion.Shape.HELI_A,40,false,false,true,false,0,true,2)
	check(heli.shape == Motion.Shape.HELI_B and heli.x == 41,"helicopter moves and animates")
	heli = Motion.step(Motion.Shape.HELI_B,40,false,false,false,false,0,false,2)
	check(heli.shape == Motion.Shape.HELI_A and heli.x == 40,"animation independent of running")
	for shape in [Motion.Shape.HOUSE,Motion.Shape.BRIDGE,Motion.Shape.FUEL]:
		check(Motion.step(shape,40,false,false,true,true,0,true,2).x == 40,"stationary object")
	check(Motion.animate(Motion.Shape.EXPLOSION_1,16) == Motion.Shape.EXPLOSION_2,"explosion phase 1")
	check(Motion.animate(Motion.Shape.EXPLOSION_2,32) == Motion.Shape.EXPLOSION_3,"explosion phase 2")
	check(Motion.animate(Motion.Shape.EXPLOSION_3,0) == Motion.Shape.EMPTY,"explosion end")
	check(Motion.animate(Motion.Shape.EXPLOSION_1,2) == Motion.Shape.EXPLOSION_1,"explosion cadence")
	print("M2 classic movement failures: %d" % failures)
	quit(0 if failures == 0 else 1)
