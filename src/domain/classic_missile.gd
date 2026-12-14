extends RefCounted
## Active-tick missile update; physical hit detection is owned by collision phase.
## Vertical coordinates are the classic missile coordinate, not screen pixels.
const DISABLED_Y: int = 180
const LAUNCH_Y: int = 13
const MAX_ACTIVE_Y: int = 161
const SPEED: int = 6
const PLAYER_X_OFFSET: int = 5

class Tick:
	var x: int
	var y: int
	var launched: bool

static func step(x_y: int, x: int, player_x: int, fire: bool,
		terrain_hit: bool, object_hit: bool, guided: bool) -> Tick:
	assert(x_y >= 0 and x_y <= 255 and x >= 0 and x <= 255)
	assert(player_x >= 0 and player_x <= 255)
	var result := Tick.new()
	result.x = x
	result.y = DISABLED_Y
	if terrain_hit or object_hit:
		return result
	if x_y <= MAX_ACTIVE_Y:
		result.y = x_y + SPEED
		if guided:
			result.x = (player_x + PLAYER_X_OFFSET) & 255
	elif fire:
		result.y = LAUNCH_Y
		result.x = (player_x + PLAYER_X_OFFSET) & 255
		result.launched = true
	return result
