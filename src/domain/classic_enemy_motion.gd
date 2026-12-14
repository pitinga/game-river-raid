extends RefCounted
## Independent per-slot animation and movement; no rendering or terrain imports.
## Caller provides the post-activation flag and collision latched by the prior
## collision phase. The collision latch is consumed even on a skipped move.
enum Shape { EMPTY, EXPLOSION_1, EXPLOSION_2, EXPLOSION_3, JET, HELI_A, HELI_B, BOAT, BRIDGE, HOUSE, FUEL }
const FIELD_WIDTH: int = 160

class Update:
	var shape: int
	var x: int
	var left: bool
	var patrol: bool

## Direct helicopter selection starts at A; a narrow-channel ship
## substitution starts at B (the original selection decrements the ship ID).
static func spawn_helicopter(converted_from_boat: bool) -> int:
	return Shape.HELI_B if converted_from_boat else Shape.HELI_A

static func move_one_pixel(x: int, left: bool) -> int:
	assert(x >= 0 and x < FIELD_WIDTH)
	return posmod(x + (-1 if left else 1),FIELD_WIDTH)

static func animate(shape: int, frame_counter: int) -> int:
	if shape in [Shape.HELI_A,Shape.HELI_B] and (frame_counter & 1) == 0:
		return Shape.HELI_B if shape == Shape.HELI_A else Shape.HELI_A
	if shape >= Shape.EXPLOSION_1 and shape <= Shape.EXPLOSION_3 and (frame_counter & 15) == 0:
		return Shape.EMPTY if shape == Shape.EXPLOSION_3 else shape + 1
	return shape

static func step(shape: int, x: int, left: bool, patrol: bool,
		activated: bool, collided: bool, frame_counter: int,
		running: bool, level: int) -> Update:
	assert(shape >= Shape.EMPTY and shape <= Shape.FUEL)
	assert(x >= 0 and x < FIELD_WIDTH)
	assert(frame_counter >= 0 and frame_counter <= 255)
	assert(level >= 1 and level <= 48)
	var result := Update.new()
	result.shape = animate(shape,frame_counter)
	result.x = x
	result.left = left
	result.patrol = patrol
	if not running or level == 1:
		return result
	if result.shape == Shape.JET:
		result.x = move_one_pixel(x,left)
	elif result.shape in [Shape.HELI_A,Shape.HELI_B,Shape.BOAT] and activated and (frame_counter & 1) == 0:
		if collided:
			if not patrol:
				result.left = not left
				result.patrol = true
		else:
			result.patrol = false
		result.x = move_one_pixel(x,result.left)
	return result
