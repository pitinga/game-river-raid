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
var left_width := 288.0
var right_width := 192.0

func configure(safe: Rect2) -> void:
	# Narrow areas use uniform fallback rather than distorting the game or clipping controls.
	factor = minf(safe.size.y / HEIGHT, safe.size.x / MIN_CANVAS_WIDTH)
	width = safe.size.x / factor
	left_width = roundf((width - GAME_WIDTH) * left_fraction(width))
	right_width = width - GAME_WIDTH - left_width
	offset = safe.position + Vector2(0, (safe.size.y - HEIGHT * factor) * 0.5)

## M3-A2: interpolate continuously through the approved aspect-ratio anchors.
static func left_fraction(normalized_width: float) -> float:
	if normalized_width <= 1920.0:
		return 0.60
	if normalized_width <= 2160.0:
		return lerpf(0.60,0.55,(normalized_width-1920.0)/240.0)
	if normalized_width <= 2340.0:
		return lerpf(0.55,0.52,(normalized_width-2160.0)/180.0)
	if normalized_width < 2400.0:
		return lerpf(0.52,0.50,(normalized_width-2340.0)/60.0)
	return 0.50

func game_rect(_swapped: bool) -> Rect2:
	return Rect2(left_width, 0, GAME_WIDTH, HEIGHT)

func left_rect() -> Rect2:
	return Rect2(0, 0, left_width, HEIGHT)

func right_rect() -> Rect2:
	return Rect2(left_width + GAME_WIDTH, 0, right_width, HEIGHT)

func direction_rect(swapped: bool) -> Rect2:
	return right_rect() if swapped else left_rect()

func fire_rect(swapped: bool) -> Rect2:
	return left_rect() if swapped else right_rect()

func direction_scale(swapped: bool) -> float:
	# Keep the game and decoration stationary on swap. Fit the disc in the
	# narrower destination panel with a small margin, preserving its shape.
	return minf(1.0,(direction_rect(swapped).size.x-12.0)/264.0)

func direction_center(swapped: bool) -> Vector2:
	return Vector2(direction_rect(swapped).get_center().x, FIRE_Y)

func fire_center(swapped: bool) -> Vector2:
	return Vector2(fire_rect(swapped).get_center().x, FIRE_Y)

func aux_hit_size(swapped: bool) -> float:
	return 120.0 if fire_rect(swapped).size.x >= 264.0 else 84.0

func aux_diameter(swapped: bool) -> float:
	return 84.0 if fire_rect(swapped).size.x >= 264.0 else 72.0

func aux_center(index: int, swapped: bool) -> Vector2:
	var half_gap := 68.0 if fire_rect(swapped).size.x >= 264.0 else 48.0
	var first_y := 264.0 if fire_rect(swapped).size.x >= 264.0 else 250.0
	var row_step := 136.0 if fire_rect(swapped).size.x >= 264.0 else 96.0
	return Vector2(fire_rect(swapped).get_center().x + (-half_gap if index % 2 == 0 else half_gap), first_y + (0.0 if index < 2 else row_step))

func aux_rect(index: int, swapped: bool) -> Rect2:
	var extent := Vector2.ONE * aux_hit_size(swapped)
	return Rect2(aux_center(index, swapped) - extent * 0.5, extent)

func cancel_rect(swapped: bool) -> Rect2:
	return Rect2(game_rect(swapped).get_center() + Vector2(-280, 65), Vector2(260, 90))

func confirm_rect(swapped: bool) -> Rect2:
	return Rect2(game_rect(swapped).get_center() + Vector2(20, 65), Vector2(260, 90))
