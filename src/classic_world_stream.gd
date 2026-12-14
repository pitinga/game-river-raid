extends RefCounted
## Candidate classic block selection, derived from documented behavior.
## One call per 32-line streaming event, not one call per rendered frame.
## Geometry and nominal placement are separate domain modules; runtime motion is pending.
const Sequence = preload("res://src/terrain_sequence.gd")
const LINES_PER_PART: int = 32
const PARTS_PER_BLOCK: int = 2
const BLOCKS_PER_SECTION: int = 16
const SECTION_LINES: int = LINES_PER_PART * PARTS_PER_BLOCK * BLOCKS_PER_SECTION
const MAX_LEVEL: int = 48
## Neutral flag names until exact geometry is validated.
enum IslandState { NONE, CHANGE_ONLY, ISLAND_ONLY, ISLAND_AND_CHANGE }

# Detached typed value objects. GDScript has no private/read-only instance fields;
# consumers may modify a snapshot but cannot thereby mutate the stream.
class Checkpoint:
	var level: int
	var seed: int
	var previous_seed: int

class PartState:
	var rng: int
	var level: int
	var remaining: int
	var part: int
	var previous_pattern: int
	var pattern: int
	var island_state: int
	var road: bool
	var light_land: bool
	var checkpoint_seed: int
	var previous_checkpoint_seed: int
	var early_width_limit: bool
	var initial_family: String
	var placed_family: String

var _random_state: int
var _level: int
var _remaining: int
var _part: int
var _pattern: int
var _island_state: int
var _light_land: bool
var _saved_seed: int
var _previous_saved_seed: int

func _init() -> void:
	reset()

## Cold start. Death/restart must use restart_at, not discard seed history.
func reset(seed: int = Sequence.INITIAL_STATE, difficulty: int = 1) -> void:
	restart_at(make_checkpoint(difficulty, seed, 0))

static func make_checkpoint(difficulty: int, seed: int, previous_seed: int) -> Checkpoint:
	assert(difficulty >= 1 and difficulty <= MAX_LEVEL)
	assert(seed >= 0 and seed <= Sequence.MASK)
	assert(previous_seed >= 0 and previous_seed <= Sequence.MASK)
	var result := Checkpoint.new()
	result.level = difficulty
	result.seed = seed
	result.previous_seed = previous_seed
	return result

func checkpoint() -> Checkpoint:
	return make_checkpoint(_level, _saved_seed, _previous_saved_seed)

func restart_at(value: Checkpoint) -> void:
	assert(value != null)
	assert(value.level >= 1 and value.level <= MAX_LEVEL)
	assert(value.seed >= 0 and value.seed <= Sequence.MASK)
	assert(value.previous_seed >= 0 and value.previous_seed <= Sequence.MASK)
	_random_state = value.seed
	_saved_seed = value.seed
	_previous_saved_seed = value.previous_seed
	_level = value.level
	_remaining = BLOCKS_PER_SECTION + 1
	_part = 1
	_pattern = 12
	_island_state = IslandState.NONE
	_light_land = _level % 2 == 1

static func next_level(difficulty: int) -> int:
	return 47 if difficulty == MAX_LEVEL else difficulty + 1

## Derived checkpoint choice on loss, before clearing the display slots.
## Inputs are the actual flags at the collision, not a distance approximation.
## section_end means the original section-end counter equals zero.
## This selects the checkpoint only; life-loss animation/score timing is separate.
static func checkpoint_after_loss(current: Checkpoint, rng: int, front_light: bool,
		tail_light: bool, tail_road: bool, section_end: bool) -> Checkpoint:
	assert(current != null)
	assert(rng >= 0 and rng <= Sequence.MASK)
	if front_light == tail_light:
		return make_checkpoint(current.level, current.seed, current.previous_seed)
	if not section_end:
		if tail_road:
			return make_checkpoint(next_level(current.level), rng, current.seed)
		return make_checkpoint(current.level, current.seed, current.previous_seed)
	if tail_road:
		return make_checkpoint(current.level, current.seed, current.previous_seed)
	# The original decrement maps 46 to 48 on the 47/48 difficulty cycle.
	assert(current.level > 1)
	var prior_level: int = current.level - 1
	if prior_level == 46:
		prior_level = 48
	return make_checkpoint(prior_level, current.previous_seed, current.previous_seed)

## Pure pattern selector, with compact two-bit semantic state (not RAM flags).
static func choose_pattern(state: int, blocks_left: int, difficulty: int, low: int, early_width_limit: bool) -> Vector2i:
	if blocks_left == 1:
		return Vector2i(IslandState.NONE, 12)
	if difficulty % 2 == 1:
		return Vector2i(state, 7)
	if blocks_left == 2:
		if state == IslandState.ISLAND_AND_CHANGE:
			return Vector2i(IslandState.ISLAND_ONLY, 0)
		state = IslandState.NONE
	elif state == IslandState.CHANGE_ONLY:
		state = IslandState.ISLAND_AND_CHANGE
	elif state == IslandState.ISLAND_ONLY:
		state = IslandState.NONE
	elif (low & 0x30) == 0:
		state = IslandState.ISLAND_ONLY if state == IslandState.ISLAND_AND_CHANGE else IslandState.CHANGE_ONLY
		return Vector2i(state, 0)
	var candidate: int = low & 15
	if candidate < 2:
		candidate += 2
	var ceiling: int = 8 if early_width_limit else (13 if state >= IslandState.ISLAND_ONLY else 14)
	return Vector2i(state, mini(candidate, ceiling))

## Select the initial object family, before narrow-channel substitution and placement.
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

## The classic game substitutes a helicopter when a double-width boat
## cannot fit the channel. Equal-pattern straight sections bypass this rule.
static func resolve_family(family: String, difficulty: int, previous_pattern: int,
		current_pattern: int, flags: int) -> String:
	if family != "boat" or (difficulty % 2 == 1 and previous_pattern == current_pattern):
		return family
	var maximum: int = 10 if flags >= IslandState.ISLAND_ONLY else 13
	return "heli" if maxi(previous_pattern, current_pattern) > maximum else family

func advance() -> PartState:
	var early: bool = _level < 5
	var previous_pattern: int = _pattern
	var road: bool = false
	_part -= 1
	if _part == 0:
		_remaining -= 1
		if _remaining == 0:
			_previous_saved_seed = _saved_seed
			_saved_seed = _random_state
			_level = next_level(_level)
			_remaining = BLOCKS_PER_SECTION
		_random_state = Sequence.next_state(_random_state)
		var selection: Vector2i = choose_pattern(_island_state, _remaining, _level, _random_state & 255, early)
		_island_state = selection.x
		_pattern = selection.y
		_part = PARTS_PER_BLOCK
	else:
		_random_state = Sequence.next_state(_random_state)
		if _remaining == 1:
			road = true
			_light_land = _level % 2 == 0
	var result := PartState.new()
	result.rng = _random_state
	result.level = _level
	result.remaining = _remaining
	result.part = _part
	result.previous_pattern = previous_pattern
	result.pattern = _pattern
	result.island_state = _island_state
	result.road = road
	result.light_land = _light_land
	result.checkpoint_seed = _saved_seed
	result.previous_checkpoint_seed = _previous_saved_seed
	result.early_width_limit = early
	result.initial_family = choose_family(road, _remaining, _part, _level, _random_state)
	result.placed_family = resolve_family(result.initial_family, _level, previous_pattern, _pattern, _island_state)
	return result
