extends RefCounted
## Camera geometry only. The world simulation never imports this module.
const FIELD_HEIGHT: float = 160.0
const PLAYER_SCREEN_Y: float = 141.0

static func screen_y(player_distance: float, world_z: float, anchor: float = PLAYER_SCREEN_Y) -> float:
	return anchor - (world_z - player_distance)

static func world_z(player_distance: float, screen_row: float, anchor: float = PLAYER_SCREEN_Y) -> float:
	return player_distance + anchor - screen_row
