extends RefCounted
## Approved P02 composition at the reference canvas. No world or input dependency.
const CANVAS := Vector2(1920,1080)
const PANEL := Vector2(1440,1080)
const DIRECTION_WIDTH := 288.0
const FIRE_WIDTH := CANVAS.x - PANEL.x - DIRECTION_WIDTH
const FIRE_X := DIRECTION_WIDTH + PANEL.x

static func game_rect(swapped: bool) -> Rect2:
	return Rect2(Vector2(FIRE_WIDTH if swapped else DIRECTION_WIDTH,0),PANEL)

static func direction_offset(swapped: bool) -> Vector2:
	return Vector2(CANVAS.x-DIRECTION_WIDTH,0) if swapped else Vector2.ZERO

static func fire_offset(swapped: bool) -> Vector2:
	return Vector2(-FIRE_X,0) if swapped else Vector2.ZERO
