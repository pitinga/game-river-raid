extends RefCounted
## QA-only encoding of logical position into the archived telemetry representation.
## Not a runtime TIA emulation or a rendering transform.
static func encode(x: int, left: bool, scale: int) -> Vector2i:
	assert(x >= 0 and x < 160 and scale in [1,2,4])
	var coordinate: int = (x + 1) % 160
	@warning_ignore("integer_division")
	var coarse: int = coordinate / 15
	var fine: int = ((coordinate % 15) ^ 7) << 4
	var size: int = 7 if scale == 4 else (5 if scale == 2 else 0)
	return Vector2i(coarse,fine | size | (8 if left else 0))
