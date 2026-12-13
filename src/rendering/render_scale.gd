extends RefCounted
## One mapping for the existing 160x160 model and P02 field.
## Native capture aperture calibration is separate from the product HUD exception.
const Model = preload("res://src/model.gd")
const CANVAS := Vector2(1920, 1080)
const PANEL := Vector2(1440, 1080)
const FIELD_SIZE := Vector2(1440, 960)
const HUD_SIZE := Vector2(1440, 120)
const LEGACY_ORIGIN := Vector2(120, 0)
const LEGACY_FACTOR := 2.0
const LOGICAL_SIZE := Vector2(Model.W, Model.VIEW_H)
const PIXELS_PER_UNIT := FIELD_SIZE / LOGICAL_SIZE
const LEGACY_PER_UNIT := PIXELS_PER_UNIT / LEGACY_FACTOR
const FIELD := Rect2(LEGACY_ORIGIN, FIELD_SIZE / LEGACY_FACTOR)

static func logical_to_legacy(p: Vector2) -> Vector2:
	return LEGACY_ORIGIN + p * LEGACY_PER_UNIT

static func logical_size_to_panel(size: Vector2) -> Vector2:
	return size * PIXELS_PER_UNIT

static func logical_to_panel(p: Vector2) -> Vector2:
	return p * PIXELS_PER_UNIT

static func panel_to_logical(p: Vector2) -> Vector2:
	return p / PIXELS_PER_UNIT

static func world(m: Model, px: float, z: float) -> Vector2:
	return logical_to_legacy(Vector2(px, m.screen_y(z)))

static func game_rect(swapped: bool) -> Rect2:
	return Rect2(Vector2(192 if swapped else 288, 0), PANEL)
