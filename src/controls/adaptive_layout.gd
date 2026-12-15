extends RefCounted
## M3-A4 B: centered 4:3 presentation, independent control artwork and hit areas.
const HEIGHT := 1080.0
const GAME_WIDTH := 1440.0
const MIN_CANVAS_WIDTH := 1728.0
const STRIPE_Y := 112.0
const STRIPE_HEIGHT := 23.0
const STRIPE_GAP := 3.0
const AUX_ACTIONS := ["pause", "reset", "swap", "style"]
const CONTROL_Y := 740.0
const LOWER_STRIPE_INSET := 110.0
const LOWER_STRIPE_RISE := 430.0
const LOWER_STRIPE_RUN := 176.0
const DIRECTION_DIAMETER := 420.0
const FIRE_DIAMETER := 220.0
const AUX_DIAMETER := 96.0
const AUX_HIT := 108.0
const AUX_GAP := 24.0
const AUX_GRID_PITCH := AUX_DIAMETER+AUX_GAP
const AUX_GRID_Y := 350.0
const AUX_COLUMN_DIAMETER := 84.0
const AUX_COLUMN_HIT := 96.0
const AUX_COLUMN_Y := 242.0
const AUX_COLUMN_PITCH := AUX_COLUMN_DIAMETER+AUX_GAP
const AUX_GRID_MIN_WIDTH := AUX_GRID_PITCH+AUX_HIT+12.0
const EDGE_MARGIN := 8.0
const CUTOUT_MARGIN := EDGE_MARGIN
const CUTOUT_MATCH := 24.0
var blocked_cutouts: Array[Rect2] = []
var factor := 1.0
var offset := Vector2.ZERO
var width := 2400.0
var left_width := 480.0
var right_width := 480.0

func configure(safe: Rect2) -> void:
	blocked_cutouts.clear()
	# 16:10 and wider use the entire safe height. Near-square screens use a
	# uniform fallback; never stretch gameplay or create overlapping touch owners.
	factor = minf(safe.size.y / HEIGHT, safe.size.x / MIN_CANVAS_WIDTH)
	width = safe.size.x / factor
	left_width = (width-GAME_WIDTH)*0.5
	right_width = left_width
	offset = safe.position+Vector2(0,(safe.size.y-HEIGHT*factor)*0.5)

## Reclaim horizontal insets only when a reported camera cutout accounts
## for that inset. Keep vertical and unrelated system insets intact.
func configure_display(display: Rect2, safe: Rect2, cutouts: Array[Rect2]) -> void:
	var usable := display.intersection(safe)
	if not usable.has_area():
		usable=display
	var unit := usable.size.y/HEIGHT
	var left := 0.0
	var right := 0.0
	for cutout in cutouts:
		if not cutout.has_area():
			continue
		if usable.position.x>display.position.x and cutout.position.x<usable.position.x and absf(cutout.end.x-usable.position.x)<=CUTOUT_MATCH*unit:
			left=usable.position.x-display.position.x
		if usable.end.x<display.end.x and cutout.end.x>usable.end.x and absf(cutout.position.x-usable.end.x)<=CUTOUT_MATCH*unit:
			right=display.end.x-usable.end.x
	# Try full reclamation first, then progressively smaller amounts. Choose
	# a single layout valid in both orientations; swapping never shifts game.
	for step in range(16,-1,-1):
		var fraction := float(step)/16.0
		var expanded := Rect2(usable.position-Vector2(left*fraction,0),usable.size+Vector2((left+right)*fraction,0))
		configure(expanded)
		if display_clear(cutouts):
			break
	for cutout in cutouts:
		if cutout.has_area():
			blocked_cutouts.append(cutout.grow(CUTOUT_MARGIN*factor))

func display_clear(cutouts: Array[Rect2]) -> bool:
	for cutout in cutouts:
		if not cutout.has_area():
			continue
		var forbidden := cutout.grow(CUTOUT_MARGIN*factor)
		var game := game_rect(false)
		if Rect2(offset+game.position*factor,game.size*factor).intersects(forbidden):
			return false
		for swapped in [false,true]:
			for direction in [false,true]:
				var visual := visual_rect(direction,swapped)
				var center := offset+visual.get_center()*factor
				var nearest := Vector2(clampf(center.x,forbidden.position.x,forbidden.end.x),clampf(center.y,forbidden.position.y,forbidden.end.y))
				if center.distance_to(nearest)+0.001<visual.size.x*factor*0.5:
					return false
			for i in range(4):
				var target := aux_rect(i,swapped)
				if Rect2(offset+target.position*factor,target.size*factor).intersects(forbidden):
					return false
	return true

func touch_allowed(position: Vector2) -> bool:
	for cutout in blocked_cutouts:
		if cutout.has_point(position):
			return false
	return true

func game_rect(_swapped: bool) -> Rect2:
	return Rect2(left_width,0,GAME_WIDTH,HEIGHT)

func left_rect() -> Rect2:
	return Rect2(0,0,left_width,HEIGHT)

func right_rect() -> Rect2:
	return Rect2(left_width+GAME_WIDTH,0,right_width,HEIGHT)

func direction_rect(swapped: bool) -> Rect2:
	return right_rect() if swapped else left_rect()

func fire_rect(swapped: bool) -> Rect2:
	return left_rect() if swapped else right_rect()

func control_center(on_right: bool, diameter: float) -> Vector2:
	var x := maxf(left_width*0.5,diameter*0.5+EDGE_MARGIN)
	return Vector2(width-x if on_right else x,CONTROL_Y)

func direction_center(swapped: bool) -> Vector2:
	return control_center(swapped,DIRECTION_DIAMETER)

func fire_center(swapped: bool) -> Vector2:
	return control_center(not swapped,FIRE_DIAMETER)

func visual_rect(direction: bool, swapped: bool) -> Rect2:
	var diameter := DIRECTION_DIAMETER if direction else FIRE_DIAMETER
	var center := direction_center(swapped) if direction else fire_center(swapped)
	return Rect2(center-Vector2.ONE*diameter*0.5,Vector2.ONE*diameter)

func hit_region(direction: bool, swapped: bool) -> Rect2:
	var on_right := swapped if direction else not swapped
	var visual := visual_rect(direction,swapped)
	var reach := maxf(left_width, (width-visual.position.x if on_right else visual.end.x)+48.0)
	if not direction:
		reach=maxf(reach,398.0) # retain the previous generous fire target
	reach = minf(reach,width*0.5-80.0)
	var top := 430.0 if direction else (624.0 if aux_single_column() else 536.0)
	return Rect2(width-reach if on_right else 0.0,top,reach,959.0-top)

func aux_single_column() -> bool:
	# Keep a 24px visual gap at every aspect. A narrow panel cannot contain
	# the fixed-size 2x2 grid, so switch to a single column, not variable gaps.
	return left_width<AUX_GRID_MIN_WIDTH-0.001

func aux_hit_size(_swapped: bool) -> float:
	return AUX_COLUMN_HIT if aux_single_column() else AUX_HIT

func aux_diameter(_swapped: bool) -> float:
	return AUX_COLUMN_DIAMETER if aux_single_column() else AUX_DIAMETER

func aux_center(index: int, swapped: bool) -> Vector2:
	var center_x := fire_rect(swapped).get_center().x
	if aux_single_column():
		return Vector2(center_x,AUX_COLUMN_Y+index*AUX_COLUMN_PITCH)
	return Vector2(center_x+(-AUX_GRID_PITCH*0.5 if index%2==0 else AUX_GRID_PITCH*0.5),AUX_GRID_Y+(0.0 if index<2 else AUX_GRID_PITCH))

func aux_rect(index: int, swapped: bool) -> Rect2:
	var extent := Vector2.ONE*aux_hit_size(swapped)
	return Rect2(aux_center(index,swapped)-extent*0.5,extent)

func cancel_rect(swapped: bool) -> Rect2:
	return Rect2(game_rect(swapped).get_center()+Vector2(-280,65),Vector2(260,90))

func confirm_rect(swapped: bool) -> Rect2:
	return Rect2(game_rect(swapped).get_center()+Vector2(20,65),Vector2(260,90))
