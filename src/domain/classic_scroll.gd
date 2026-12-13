extends RefCounted
## Classic vertical accumulator, independent of controls and terrain generation.
## Caller supplies the speed used in the interval, before the next flight update.
const PART_LINES: int = 32
const SUBSTEPS: int = 2

class Advance:
	var offset: int
	var fraction: int
	var lines: int
	var parts: int

static func advance(offset: int, fraction: int, speed: int) -> Advance:
	assert(offset >= 0 and offset < PART_LINES)
	assert(fraction >= 0 and fraction <= 255)
	assert(speed >= 0 and speed <= 255)
	var result := Advance.new()
	result.offset = offset
	result.fraction = fraction
	for i in range(SUBSTEPS):
		var line: bool = speed >= 254
		if not line:
			var total: int = result.fraction + speed
			result.fraction = total & 255
			line = total > 255
		if line:
			result.lines += 1
			result.offset += 1
			if result.offset == PART_LINES:
				result.offset = 0
				result.parts += 1
	return result
