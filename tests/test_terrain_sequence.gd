extends SceneTree
const Sequence = preload("res://src/terrain_sequence.gd")
var failures: int = 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

# Independent two-byte arithmetic oracle. No use of candidate shifts.
func byte_oracle(state: int) -> int:
	var high: int = floori(float(state) / 256.0)
	var low: int = state % 256
	var a: int = floori(float(high) / 128.0)
	var b: int = floori(float(high) / 16.0) % 2
	var carry: int = floori(float(low) / 128.0)
	return ((high * 2 + carry) % 256) * 256 + (low * 2 + (a + b) % 2) % 256

func _initialize() -> void:
	var state: int = Sequence.INITIAL_STATE
	for expected in [0x5029,0xA053,0x40A7,0x814E,0x029D,0x053A,0x0A74,0x14E8,0x29D1,0x53A2,0xA745,0x4E8B]:
		state = Sequence.next_state(state)
		check(state == expected, "initial sequence mismatch")
	var mismatches: int = 0
	for value in range(65536):
		if Sequence.next_state(value) != byte_oracle(value):
			mismatches += 1
	check(mismatches == 0, "all 65536 byte-state transitions")
	var visited := PackedByteArray()
	visited.resize(65536)
	state = Sequence.INITIAL_STATE
	var length: int = 0
	while visited[state] == 0 and length < 65536:
		visited[state] = 1
		length += 1
		state = Sequence.next_state(state)
	check(length == 57337 and state == Sequence.INITIAL_STATE, "seed orbit")
	check(Sequence.next_state(0) == 0, "zero absorbing state")
	print("M2 terrain PRNG failures: %d" % failures)
	quit(0 if failures == 0 else 1)
