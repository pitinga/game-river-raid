extends RefCounted
## One mapping for the existing 160x160 model and P02 field.
## Reference geometry and product mapping are deliberately distinct.
## Source: NTSC ALE capture, confirmed against the 160-line kernel.
const NATIVE_CAPTURE := Vector2i(160, 210)
const NATIVE_VISIBLE_FIELD := Rect2i(8, 2, 152, 161)
const NATIVE_VISIBLE_HUD := Rect2i(8, 164, 152, 37)
# Use 160 main lines, excluding the extra colored setup/boundary line.
# y=3 is a registration convention; exact scanline phase is not established.
const NATIVE_FIELD := Rect2i(0, 3, 160, 160)
const Layout = preload("res://src/p02_layout.gd")
const View = preload("res://src/rendering/view_projection.gd")
const CANVAS := Layout.CANVAS
const PANEL := Layout.PANEL
const FIELD_SIZE := Vector2(1440, 960)
const HUD_SIZE := Vector2(1440, 120)
const LEGACY_ORIGIN := Vector2(120, 0)
const LEGACY_FACTOR := 2.0
const LOGICAL_SIZE := Vector2(NATIVE_FIELD.size.x, View.FIELD_HEIGHT)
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
	return FIELD.position + Vector2(px * FIELD.size.x / LOGICAL_SIZE.x, y * FIELD.size.y / View.FIELD_HEIGHT)

static func terrain_point(px: float, y: float) -> Vector2:
	return Vector2(FIELD.position.x + px * LEGACY_PER_UNIT.x, y * LEGACY_PER_UNIT.y)

static func terrain_island_rect(width: float, y: float) -> Rect2:
	return Rect2(FIELD.position.x + FIELD.size.x * 0.5 - width * (LEGACY_PER_UNIT.x * 0.5), y * LEGACY_PER_UNIT.y, width * LEGACY_PER_UNIT.x, 2.0 * LEGACY_PER_UNIT.y)

static func world(player_distance: float, px: float, z: float, anchor: float = View.PLAYER_SCREEN_Y) -> Vector2:
	return project_world_position(px, View.screen_y(player_distance, z, anchor))

static func game_rect(swapped: bool) -> Rect2:
	return Layout.game_rect(swapped)

# Native measurements use the whole logical width, not a cropped color mask.
static func reference_size_to_panel(size: Vector2) -> Vector2:
	return logical_size_to_panel(size)

static func reference_to_logical(point: Vector2) -> Vector2:
	return point - Vector2(NATIVE_FIELD.position)

static func reference_to_panel(point: Vector2) -> Vector2:
	return logical_to_panel(reference_to_logical(point))

# Uniform device scaling of the complete 16:9 P02 canvas (M3 may change layout).
static func device_factor(viewport_size: Vector2) -> float:
	return minf(viewport_size.x / CANVAS.x, viewport_size.y / CANVAS.y)

# Bounds are visual legacy-space extents, never collision boxes.
static func visible_bounds(position: Vector2, local_bounds: Rect2) -> bool:
	return FIELD.intersects(Rect2(position + local_bounds.position, local_bounds.size))
