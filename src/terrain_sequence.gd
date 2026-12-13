extends RefCounted
## Mathematical state transition for the classic terrain stream.
## Pure domain calculation; no dependency on player input, clock or rendering.
const INITIAL_STATE: int = 0xA814
const MASK: int = 0xFFFF

static func next_state(state: int) -> int:
	assert(state >= 0 and state <= MASK)
	var feedback: int = ((state >> 15) ^ (state >> 12)) & 1
	return ((state << 1) & MASK) | feedback
