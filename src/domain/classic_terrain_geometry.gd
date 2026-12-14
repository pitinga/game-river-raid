extends RefCounted
## Pure classic playfield occupancy. No rendering, camera, clock, RAM tables or textures.
## Samples are the 16 pattern indices, ordered from low to high terrain coordinate.
## Mapping these samples onto physical scanlines is a separate kernel/calibration task.

const FIELD_WIDTH: int = 160
const HALF_WIDTH: int = FIELD_WIDTH / 2
const FIXED_BANK: int = 16
const CELL_WIDTH: int = 4
const SAMPLES_PER_PART: int = 16
const MAX_PATTERN: int = 14

## Number of additional four-pixel land cells in one half of the playfield.
## The transition excludes the narrower endpoint when the patterns differ.
static func land_units(previous_pattern: int, current_pattern: int, sample: int) -> int:
	assert(previous_pattern >= 0 and previous_pattern <= MAX_PATTERN)
	assert(current_pattern >= 0 and current_pattern <= MAX_PATTERN)
	assert(sample >= 0 and sample < SAMPLES_PER_PART)
	if previous_pattern < current_pattern:
		return mini(current_pattern, previous_pattern + 1 + sample)
	if previous_pattern > current_pattern:
		var retreat: int = maxi(0, sample + previous_pattern - current_pattern - SAMPLES_PER_PART)
		return maxi(current_pattern + 1, previous_pattern - retreat)
	return current_pattern

## Half-open navigable intervals [start, end), before bridge/objects.
## The island flag transfers the variable land width from both banks to the center.
static func water_intervals(previous_pattern: int, current_pattern: int, sample: int,
		island: bool) -> Array[Vector2i]:
	var variable_width: int = CELL_WIDTH * land_units(previous_pattern, current_pattern, sample)
	var spans: Array[Vector2i] = []
	if island and variable_width > 0:
		spans.append(Vector2i(FIXED_BANK, HALF_WIDTH - variable_width))
		spans.append(Vector2i(HALF_WIDTH + variable_width, FIELD_WIDTH - FIXED_BANK))
	else:
		var bank: int = FIXED_BANK if island else FIXED_BANK + variable_width
		spans.append(Vector2i(bank, FIELD_WIDTH - bank))
	return spans

## Single-cell occupancy query for shared logical terrain, not a collision system.
static func is_land(previous_pattern: int, current_pattern: int, sample: int,
		island: bool, x: int) -> bool:
	assert(x >= 0 and x < FIELD_WIDTH)
	var variable_width: int = CELL_WIDTH * land_units(previous_pattern, current_pattern, sample)
	var mirrored: int = mini(x, FIELD_WIDTH - 1 - x)
	if island:
		return mirrored < FIXED_BANK or mirrored >= HALF_WIDTH - variable_width
	return mirrored < FIXED_BANK + variable_width
