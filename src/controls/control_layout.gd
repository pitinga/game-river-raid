extends RefCounted
## P02 coordinates are measured in the approved reference canvas, not device pixels.
const DIRECTION_NEUTRAL := Vector2(147, 570)
const DIRECTION_RIM_CENTER := Vector2(145, 568)
const DIRECTION_RIM_RADII := Vector2(132, 134)
const FIRE_CENTER := Vector2(1820, 570)
const FIRE_RADII := Vector2(69, 70)
const AUX_CENTERS := [Vector2(1765, 101), Vector2(1824, 101), Vector2(1883, 101)]
const AUX_RADII := Vector2(25, 26)
const ARROW_CENTERS := [Vector2(233, 570), Vector2(148, 659), Vector2(60, 569), Vector2(148, 480)]
const AUX_ACTIONS := ["swap", "pause", "reset"]
const DIRECTION_ACTIONS := ["right", "down", "left", "up"]
const DIRECTION_DEAD_ZONE := 24.0
const DIAGONAL_RATIO := 0.5
const DIRECTION_PANEL_WIDTH := 288.0
const FIRE_PANEL_WIDTH := 192.0
const PANEL_HEIGHT := 1080.0
const FIRE_PANEL_X := 1728.0

static func direction_offset(swapped: bool) -> Vector2:
	return Vector2(1632, 0) if swapped else Vector2.ZERO

static func fire_offset(swapped: bool) -> Vector2:
	return Vector2(-1728, 0) if swapped else Vector2.ZERO

static func direction_center(swapped: bool) -> Vector2:
	return DIRECTION_NEUTRAL + direction_offset(swapped)

static func fire_center(swapped: bool) -> Vector2:
	return FIRE_CENTER + fire_offset(swapped)

static func aux_center(index: int, swapped: bool) -> Vector2:
	return AUX_CENTERS[index] + fire_offset(swapped)

static func ellipse_contains(p: Vector2, center: Vector2, radii: Vector2) -> bool:
	return ((p - center) / radii).length_squared() <= 1.0

static func direction_at(p: Vector2, swapped: bool) -> String:
	var delta := p - direction_center(swapped)
	if delta.length() < DIRECTION_DEAD_ZONE:
		return "direction"
	var action := ""
	if absf(delta.x) >= absf(delta.y) * DIAGONAL_RATIO:
		action += "right" if delta.x > 0 else "left"
	if absf(delta.y) >= absf(delta.x) * DIAGONAL_RATIO:
		action += "down" if delta.y > 0 else "up"
	return "direction:" + action

static func action_at(p: Vector2, swapped: bool) -> String:
	if ellipse_contains(p, DIRECTION_RIM_CENTER + direction_offset(swapped), DIRECTION_RIM_RADII):
		return direction_at(p, swapped)
	if ellipse_contains(p, fire_center(swapped), FIRE_RADII):
		return "fire"
	for i in range(AUX_ACTIONS.size()):
		if ellipse_contains(p, aux_center(i, swapped), AUX_RADII):
			return AUX_ACTIONS[i]
	return ""
