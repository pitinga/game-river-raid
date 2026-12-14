extends RefCounted
## Independent eight-bit movement generator. Caller owns seed and frame phase.
## The original boot initializes zero to one; replay-start seed is not assumed.

static func next_state(state: int) -> int:
	assert(state >= 0 and state <= 255)
	return ((state << 1) & 255) | (((state >> 7) ^ (state >> 4)) & 1)

## Called with the newly advanced PRNG state and decremented frame counter.
## -1 means no activation. Slots 0..2 are twice as likely as 3..4.
static func activation_slot(state: int, frame_counter: int) -> int:
	assert(state >= 0 and state <= 255)
	assert(frame_counter >= 0 and frame_counter <= 255)
	if (frame_counter & 15) != 0:
		return -1
	var slot: int = state & 7
	return slot - 5 if slot >= 5 else slot
