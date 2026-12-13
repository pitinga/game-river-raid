extends RefCounted
## Classic digital flight control, for the active-flight phase only.
## No camera, rendering, collision, fuel or scroll dependencies.
const MAX_ACCELERATION: int = 248
const ACCELERATION_STEP: int = 8
const SPEED_STEP: int = 2
const CRUISE_SPEED: int = 128
const MIN_SPEED: int = 64

class State:
	var x: int = 76
	var fraction: int = 0
	var acceleration: int = 0
	var speed: int = 64
	var previous_right: bool = false
	var banked: bool = false
	var reflected: bool = false

static func next_speed(speed: int, throttle: int) -> int:
	assert(speed >= 0 and speed <= 255)
	assert(throttle >= -1 and throttle <= 1)
	if throttle > 0:
		return speed + SPEED_STEP if speed <= 255 - SPEED_STEP else speed
	if throttle == 0:
		if speed < CRUISE_SPEED:
			return speed + SPEED_STEP
		if speed == CRUISE_SPEED:
			return speed
	return speed - SPEED_STEP if speed > MIN_SPEED else speed

static func step(current: State, steer: int, throttle: int) -> State:
	assert(current != null and current.x >= 0 and current.x <= 255)
	assert(current.fraction >= 0 and current.fraction <= 255)
	assert(current.acceleration >= 0 and current.acceleration <= MAX_ACCELERATION and current.acceleration % ACCELERATION_STEP == 0)
	assert(steer >= -1 and steer <= 1)
	var result := State.new()
	result.x = current.x
	result.speed = next_speed(current.speed,throttle)
	result.previous_right = steer > 0
	result.reflected = current.reflected
	if steer == 0:
		return result
	result.banked = true
	result.reflected = steer < 0
	var saturated: bool = current.acceleration == MAX_ACCELERATION
	result.acceleration = mini(current.acceleration + ACCELERATION_STEP,MAX_ACCELERATION)
	if steer < 0:
		var difference: int = 0 if saturated else current.fraction - result.acceleration
		if saturated or difference < 0:
			result.x = (current.x - 1) & 255
			# Preserve byte arithmetic at the underflow-to-zero boundary.
			# Real bank collisions are handled before flight by the caller.
			if result.x == 0:
				if saturated:
					result.x = 1
				else:
					difference = (current.fraction if current.previous_right else 255) + result.acceleration
					if difference > 255:
						result.x = 1
		result.fraction = difference & 255
	else:
		var sum: int = 256 if saturated else (current.fraction if current.previous_right else 255) + result.acceleration
		if sum > 255:
			result.x = (current.x + 1) & 255
		result.fraction = sum & 255
	return result
