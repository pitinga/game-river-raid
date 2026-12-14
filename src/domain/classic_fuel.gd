extends RefCounted
## Pure active-tick fuel arithmetic. Caller determines contact and crash priority.
## Exhaustion is checked before storing the subtraction, as in the original.
const CAPACITY: int = 65535
const CONSUMPTION: int = 32
const REFILL: int = 512
const LOW_THRESHOLD: int = 16384

class Tick:
	var remaining: int
	var exhausted: bool
	var refilled: bool
	var full: bool

static func refill(current: int) -> int:
	assert(current >= 0 and current <= CAPACITY)
	return mini(CAPACITY,current + REFILL)

static func step(current: int, refuel_contact: bool) -> Tick:
	assert(current >= 0 and current <= CAPACITY)
	var result := Tick.new()
	result.refilled = refuel_contact
	var available: int = refill(current) if refuel_contact else current
	result.full = refuel_contact and available == CAPACITY
	result.exhausted = available < CONSUMPTION
	result.remaining = available if result.exhausted else available - CONSUMPTION
	return result
