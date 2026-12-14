extends RefCounted
## Single-player life cycle; does not own reserves, flight, score, checkpoint,
## input devices or the emulator observer's lives/terminal convention.
enum Phase { PREPARING, WAITING, ACTIVE, EXPLODING, TERMINAL }
enum Pose { HIDDEN, STRAIGHT, BANKED, EXPLOSION }
const PREPARATION_TICKS: int = 79
const EXPLOSION_TICKS: int = 96
const WAIT_CODE: int = 48
const DEATH_CODE: int = 223
const TERMINAL_CODE: int = 255
const FINAL_DISPLAY_TICKS: int = 1

class State:
	var phase: int
	var remaining: int
	var debit_on_ready: bool
	var waiting_displayed: bool

class Transition:
	var state: State
	var run_active: bool
	var start_flight: bool
	var reset_world: bool
	var debit_reserve: bool
	var enter_terminal: bool

static func make_state(phase: int, remaining: int = 0, debit_on_ready: bool = false) -> State:
	var value := State.new()
	value.phase = phase
	value.remaining = remaining
	value.debit_on_ready = debit_on_ready
	return value

static func initial() -> State:
	return make_state(Phase.PREPARING,PREPARATION_TICKS)

static func begin_loss(current: State) -> State:
	assert(current != null and current.phase==Phase.ACTIVE)
	return make_state(Phase.EXPLODING,EXPLOSION_TICKS)

## Diagnostic mode mapping, not a storage or RAM dependency.
static func mode_code(current: State) -> int:
	match current.phase:
		Phase.PREPARING: return WAIT_CODE + current.remaining
		Phase.WAITING: return WAIT_CODE
		Phase.ACTIVE: return 0
		Phase.EXPLODING: return DEATH_CODE - EXPLOSION_TICKS + current.remaining
		Phase.TERMINAL: return TERMINAL_CODE
	assert(false,"unknown lifecycle phase")
	return -1

## Scroll between updates is enabled by the resulting phase. Actual placement
## of that interval relative to collision latches is owned by the frame engine.
static func scroll_enabled(current: State) -> bool:
	return current.phase==Phase.PREPARING or current.phase==Phase.ACTIVE

## The original enters mode 255 before the final observed display tick.
## Keep this boundary distinct from the stable completed episode.
static func terminal_observed(current: State) -> bool:
	return current.phase==Phase.TERMINAL and current.remaining==0

## The observed state immediately after preparation has not yet selected the
## straight pose. The next waiting tick selects it before the display kernel.
## Keep this post-tick pose distinct from the upcoming collision projection.
static func observed_pose(current: State, banked: bool) -> int:
	match current.phase:
		Phase.ACTIVE: return Pose.BANKED if banked else Pose.STRAIGHT
		Phase.WAITING: return Pose.STRAIGHT if current.waiting_displayed else Pose.HIDDEN
		Phase.EXPLODING: return Pose.EXPLOSION
	return Pose.HIDDEN

## Counts the current aircraft until the final observed terminal tick.
static func aircraft_remaining(current: State, reserves: int) -> int:
	assert(reserves>=0 and reserves<=9)
	return 0 if terminal_observed(current) else reserves+1

## reserves is the number of spare aircraft, excluding the aircraft in play.
## A debit event is returned exactly once; the caller owns the count.
## Collision-triggered begin_loss happens later in the active update.
static func advance(current: State, input_present: bool, reserves: int) -> Transition:
	assert(current != null and reserves >= 0 and reserves <= 9)
	var result := Transition.new()
	match current.phase:
		Phase.PREPARING:
			assert(current.remaining >= 1 and current.remaining <= PREPARATION_TICKS)
			if current.remaining==1:
				assert(not current.debit_on_ready or reserves>0)
				result.state = make_state(Phase.WAITING)
				result.debit_reserve = current.debit_on_ready
			else:
				result.state = make_state(Phase.PREPARING,current.remaining-1,current.debit_on_ready)
		Phase.WAITING:
			if input_present:
				result.state = make_state(Phase.ACTIVE)
				result.run_active = true
				result.start_flight = true
			else:
				result.state = make_state(Phase.WAITING)
				result.state.waiting_displayed = true
		Phase.ACTIVE:
			result.state = make_state(Phase.ACTIVE)
			result.run_active = true
		Phase.EXPLODING:
			assert(current.remaining >= 1 and current.remaining <= EXPLOSION_TICKS)
			if current.remaining>1:
				result.state = make_state(Phase.EXPLODING,current.remaining-1)
			elif reserves>0:
				result.state = make_state(Phase.PREPARING,PREPARATION_TICKS,true)
				result.reset_world = true
			else:
				result.state = make_state(Phase.TERMINAL,FINAL_DISPLAY_TICKS)
				result.enter_terminal = true
		Phase.TERMINAL:
			result.state = make_state(Phase.TERMINAL,maxi(0,current.remaining-1))
		_:
			assert(false,"unknown lifecycle phase")
	return result
