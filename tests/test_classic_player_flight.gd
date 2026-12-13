extends SceneTree
const Flight = preload("res://src/domain/classic_player_flight.gd")
const Scroll = preload("res://src/domain/classic_scroll.gd")
var failures: int = 0

func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		push_error(label)

func _initialize() -> void:
	for speed in range(256):
		check(Flight.next_speed(speed,1) == (speed+2 if speed <= 253 else speed),"up speed")
		check(Flight.next_speed(speed,-1) == (speed-2 if speed >= 65 else speed),"down speed")
		var neutral: int = speed + 2 if speed < 128 else (speed if speed == 128 else speed - 2)
		check(Flight.next_speed(speed,0) == neutral,"neutral speed")
	var state := Flight.State.new()
	var right := Flight.step(state,1,1)
	check(right.x == 77 and right.acceleration == 8 and right.fraction == 7 and right.speed == 66,"initial right movement")
	check(right.banked and not right.reflected and right.previous_right,"right pose")
	check(state.x == 76 and state.acceleration == 0,"input snapshot not mutated")
	var continued := Flight.step(right,1,0)
	check(continued.x == 77 and continued.fraction == 23 and continued.acceleration == 16,"continued right")
	var left := Flight.step(state,-1,-1)
	check(left.x == 75 and left.fraction == 248 and left.acceleration == 8 and left.reflected,"initial left movement")
	var straight := Flight.step(left,0,0)
	check(straight.x == 75 and straight.acceleration == 0 and straight.fraction == 0 and not straight.banked and not straight.reflected,"neutral resets lateral accumulator and reflection")
	var reversed := Flight.step(left,1,0)
	check(reversed.x == 76 and reversed.fraction == 15,"right after left uses fresh fractional origin")
	state.acceleration = 248
	state.fraction = 100
	var maximum_left := Flight.step(state,-1,0)
	check(maximum_left.x == 75 and maximum_left.acceleration == 248 and maximum_left.fraction == 8,"maximum left")
	var maximum_right := Flight.step(state,1,0)
	check(maximum_right.x == 77 and maximum_right.acceleration == 248 and maximum_right.fraction == 0,"maximum right")
	# Exhaustively compare the two sequential carry steps against a closed-form oracle.
	var cases: int = 0
	for speed in range(256):
		for fraction in range(256):
			var value := Scroll.advance(31,fraction,speed)
			var total: int = fraction + 2*speed
			@warning_ignore("integer_division")
			var lines: int = 2 if speed >= 254 else total / 256
			var next_fraction: int = fraction if speed >= 254 else total % 256
			check(value.lines == lines and value.fraction == next_fraction and value.offset == (31+lines)%32 and value.parts == int(31+lines>=32),"scroll carry")
			cases += 1
	var first := Scroll.advance(0,0,64)
	check(first.lines == 0 and first.fraction == 128,"minimum speed first tick")
	var second := Scroll.advance(first.offset,first.fraction,64)
	check(second.lines == 1 and second.fraction == 0,"minimum speed second tick")
	print("M2 classic flight: %d scroll cases" % cases)
	print("M2 classic flight failures: %d" % failures)
	quit(0 if failures == 0 else 1)
