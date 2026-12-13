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

# Preserve scalar precision until the same Vector2 boundary as the checkpoint.
# Algebraic simplification through an intermediate Vector2 can round twice.
static func project_world_position(px: float, y: float) -> Vector2:
	return FIELD.position + Vector2(px * FIELD.size.x / Model.W, y * FIELD.size.y / Model.VIEW_H)

static func terrain_point(px: float, y: float) -> Vector2:
	return Vector2(FIELD.position.x + px * LEGACY_PER_UNIT.x, y * LEGACY_PER_UNIT.y)

static func terrain_island_rect(width: float, y: float) -> Rect2:
	return Rect2(FIELD.position.x + FIELD.size.x * 0.5 - width * (LEGACY_PER_UNIT.x * 0.5), y * LEGACY_PER_UNIT.y, width * LEGACY_PER_UNIT.x, 2.0 * LEGACY_PER_UNIT.y)

static func world(m: Model, px: float, z: float) -> Vector2:
	return project_world_position(px, m.screen_y(z))

static func game_rect(swapped: bool) -> Rect2:
	return Rect2(Vector2(192 if swapped else 288, 0), PANEL)
