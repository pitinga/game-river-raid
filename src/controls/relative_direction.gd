extends RefCounted
## Digital hybrid D-pad: exact cardinal arrows or a relative center gesture.
## Reference-height units; no simulation or movement-speed dependency.
const ENTER := 76.8
const EXIT := 48.0
const VERTICAL_ENTER := 96.0
const VERTICAL_EXIT := 57.6
const DIAGONAL_RATIO := 0.85
const DIAGONAL_EXIT_RATIO := 0.75
const DIRECT_ENTER := 104.0
const DIRECT_EXIT := 76.0
const DIRECT_OUTER := 234.0
const DIRECT_AXIS_RATIO := 1.25

static func direct_start(delta: Vector2) -> bool:
	var radius := delta.length()
	var x := absf(delta.x)
	var y := absf(delta.y)
	return radius>=DIRECT_ENTER and radius<=DIRECT_OUTER and maxf(x,y)>=minf(x,y)*DIRECT_AXIS_RATIO

static func direct_command(delta: Vector2, previous: String) -> String:
	var threshold := DIRECT_EXIT if previous!="direction" else DIRECT_ENTER
	if delta.length()<threshold:
		return "direction"
	var x := absf(delta.x)
	var y := absf(delta.y)
	var horizontal := "right" if delta.x>0 else "left"
	var vertical := "down" if delta.y>0 else "up"
	# Cardinal D-pad: retain the held axis near a sector boundary.
	if previous.contains("left") or previous.contains("right"):
		return "direction:"+vertical if y>x*DIRECT_AXIS_RATIO else "direction:"+horizontal
	if previous.contains("up") or previous.contains("down"):
		return "direction:"+horizontal if x>y*DIRECT_AXIS_RATIO else "direction:"+vertical
	return "direction:"+horizontal if x>=y else "direction:"+vertical

static func command(delta: Vector2, previous: String) -> String:
	var x := absf(delta.x)
	var y := absf(delta.y)
	var horizontal := "right" if delta.x>0 else "left"
	var vertical := "down" if delta.y>0 else "up"
	var h_threshold := EXIT if previous.contains(horizontal) else ENTER
	var v_threshold := VERTICAL_EXIT if previous.contains(vertical) else VERTICAL_ENTER
	var h := x>=h_threshold
	var v := y>=v_threshold
	var same_diagonal := previous.contains(horizontal) and previous.contains(vertical)
	var ratio := DIAGONAL_EXIT_RATIO if same_diagonal else DIAGONAL_RATIO
	var diagonal := h and v and minf(x,y)>=maxf(x,y)*ratio
	if diagonal:
		return "direction:"+horizontal+vertical
	if h and (not v or x>=y):
		return "direction:"+horizontal
	if v and (not h or y>x):
		return "direction:"+vertical
	return "direction"
