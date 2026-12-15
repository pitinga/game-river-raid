extends RefCounted
## Digital relative gesture. Thresholds in reference-height units; no simulation dependency.
const ENTER := 24.0
const EXIT := 16.0
const VERTICAL_RATIO := 0.70
const HORIZONTAL_RATIO := 0.50

static func command(delta: Vector2, previous: String) -> String:
	var x := absf(delta.x)
	var y := absf(delta.y)
	var horizontal := "right" if delta.x>0 else "left"
	var vertical := "down" if delta.y>0 else "up"
	var result := "direction"
	var axes := ""
	var h_threshold := EXIT if previous.contains(horizontal) else ENTER
	var v_threshold := EXIT if previous.contains(vertical) else ENTER
	if x>=h_threshold and x>=y*HORIZONTAL_RATIO:
		axes+=horizontal
	if y>=v_threshold and y>=x*VERTICAL_RATIO:
		axes+=vertical
	if not axes.is_empty():
		result+=":"+axes
	return result
