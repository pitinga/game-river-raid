extends RefCounted
## M3 geometry in a height-normalized canvas. P02 historical mapping stays intact.
const HEIGHT := 1080.0
const GAME_WIDTH := 1440.0
const MIN_CANVAS_WIDTH := 1920.0
const STRIPE_Y := 112.0
const STRIPE_HEIGHT := 23.0
const STRIPE_GAP := 3.0
const AUX_ACTIONS := ["pause", "reset", "swap", "style"]
const FIRE_Y := 570.0
var factor := 1.0
var offset := Vector2.ZERO
var width := MIN_CANVAS_WIDTH
var direction_width := 288.0
var fire_width := 192.0

func configure(safe: Rect2) -> void:
	# Narrow areas use uniform fallback rather than distorting the game or clipping controls.
	factor = minf(safe.size.y / HEIGHT, safe.size.x / MIN_CANVAS_WIDTH)
	width = safe.size.x / factor
	direction_width = roundf((width - GAME_WIDTH) * 0.6)
	fire_width = width - GAME_WIDTH - direction_width
	offset = safe.position + Vector2(0, (safe.size.y - HEIGHT * factor) * 0.5)

func game_rect(swapped: bool) -> Rect2:
	return Rect2(fire_width if swapped else direction_width, 0, GAME_WIDTH, HEIGHT)

func direction_rect(swapped: bool) -> Rect2:
	return Rect2(width - direction_width if swapped else 0.0, 0, direction_width, HEIGHT)

func fire_rect(swapped: bool) -> Rect2:
	return Rect2(0.0 if swapped else direction_width + GAME_WIDTH, 0, fire_width, HEIGHT)

func direction_center(swapped: bool) -> Vector2:
	return Vector2(direction_rect(swapped).get_center().x, FIRE_Y)

func fire_center(swapped: bool) -> Vector2:
	return Vector2(fire_rect(swapped).get_center().x, FIRE_Y)

func aux_hit_size() -> float:
	return 120.0 if fire_width >= 264.0 else 84.0

func aux_diameter() -> float:
	return 84.0 if fire_width >= 264.0 else 72.0

func aux_center(index: int, swapped: bool) -> Vector2:
	var half_gap := 68.0 if fire_width >= 264.0 else 48.0
	var first_y := 264.0 if fire_width >= 264.0 else 250.0
	var row_step := 136.0 if fire_width >= 264.0 else 96.0
	return Vector2(fire_rect(swapped).get_center().x + (-half_gap if index % 2 == 0 else half_gap), first_y + (0.0 if index < 2 else row_step))

func aux_rect(index: int, swapped: bool) -> Rect2:
	var extent := Vector2.ONE * aux_hit_size()
	return Rect2(aux_center(index, swapped) - extent * 0.5, extent)

func cancel_rect(swapped: bool) -> Rect2:
	return Rect2(game_rect(swapped).get_center() + Vector2(-280, 65), Vector2(260, 90))

func confirm_rect(swapped: bool) -> Rect2:
	return Rect2(game_rect(swapped).get_center() + Vector2(20, 65), Vector2(260, 90))
