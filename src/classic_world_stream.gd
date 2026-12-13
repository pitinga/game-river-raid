extends RefCounted
## Candidate classic block selection, derived from documented behavior.
## One call per 32-line streaming event, not one call per rendered frame.
## Raster geometry, object X and runtime movement are separate, pending modules.
const Sequence = preload("res://src/terrain_sequence.gd")
const LINES_PER_PART: int = 32
const PARTS_PER_BLOCK: int = 2
const BLOCKS_PER_SECTION: int = 16
const SECTION_LINES: int = LINES_PER_PART * PARTS_PER_BLOCK * BLOCKS_PER_SECTION
const MAX_LEVEL: int = 48
enum IslandState { STATIC, OPENING, ISLAND, CLOSING_OR_WIDE }
var random_state: int
var level: int
var remaining: int
var part: int
var pattern: int
var island_state: int
var light_land: bool
var saved_seed: int
var previous_saved_seed: int

func _init() -> void:
	reset()

## A section restart uses the saved seed and level, not the current stream state.
func reset(seed: int = Sequence.INITIAL_STATE, difficulty: int = 1) -> void:
	assert(seed >= 0 and seed <= Sequence.MASK)
	assert(difficulty >= 1 and difficulty <= MAX_LEVEL)
	random_state = seed
	saved_seed = seed
	previous_saved_seed = 0
	level = difficulty
	remaining = BLOCKS_PER_SECTION + 1
	part = 1
	pattern = 12
	island_state = IslandState.STATIC
	light_land = level % 2 == 1

## Pure pattern selector, with compact two-bit semantic state (not RAM flags).
static func choose_pattern(state: int, blocks_left: int, difficulty: int, low: int, early_width_limit: bool) -> Vector2i:
	if blocks_left == 1:
		return Vector2i(IslandState.STATIC, 12)
	if difficulty % 2 == 1:
		return Vector2i(state, 7)
	if blocks_left == 2:
		if state == IslandState.CLOSING_OR_WIDE:
			return Vector2i(IslandState.ISLAND, 0)
		state = IslandState.STATIC
	elif state == IslandState.OPENING:
		state = IslandState.CLOSING_OR_WIDE
	elif state == IslandState.ISLAND:
		state = IslandState.STATIC
	elif (low & 0x30) == 0:
		state = IslandState.ISLAND if state == IslandState.CLOSING_OR_WIDE else IslandState.OPENING
		return Vector2i(state, 0)
	var candidate: int = low & 15
	if candidate < 2:
		candidate += 2
	var ceiling: int = 8 if early_width_limit else (13 if state >= IslandState.ISLAND else 14)
	return Vector2i(state, mini(candidate, ceiling))

## Select the initial object family. X-position and narrow-channel substitution
## are not implemented here; this value is explicitly the pre-placement family.
static func choose_family(road: bool, blocks_left: int, block_part: int, difficulty: int, random_word: int) -> String:
	if road:
		return "bridge"
	if blocks_left + block_part >= BLOCKS_PER_SECTION + PARTS_PER_BLOCK:
		return "house"
	var high: int = random_word >> 8
	var low: int = random_word & 255
	if high > 2 * (63 - difficulty):
		var code: int = high & (1 if difficulty < 3 else 7)
		if code == 4:
			return "jet"
		if code in [0, 2, 5]:
			return "boat"
		return "heli"
	return "fuel" if (low & 64) == 0 else "house"

func advance() -> Dictionary:
	var early: bool = level < 5
	var previous_pattern: int = pattern
	var road: bool = false
	part -= 1
	if part == 0:
		remaining -= 1
		if remaining == 0:
			previous_saved_seed = saved_seed
			saved_seed = random_state
			level = 47 if level == MAX_LEVEL else level + 1
			remaining = BLOCKS_PER_SECTION
		random_state = Sequence.next_state(random_state)
		var selection: Vector2i = choose_pattern(island_state, remaining, level, random_state & 255, early)
		island_state = selection.x
		pattern = selection.y
		part = PARTS_PER_BLOCK
	else:
		random_state = Sequence.next_state(random_state)
		if remaining == 1:
			road = true
			light_land = level % 2 == 0
	return {"rng":random_state,"level":level,"remaining":remaining,"part":part,
		"previous_pattern":previous_pattern,"pattern":pattern,"island_state":island_state,
		"road":road,"light_land":light_land,"checkpoint_seed":saved_seed,
		"previous_checkpoint_seed":previous_saved_seed,"early_width_limit":early,
		"initial_family":choose_family(road,remaining,part,level,random_state)}
