extends RefCounted
## Deterministic effect scheduling, independent of audio synthesis, rendering,
## input devices and wall-clock time. The coordinator supplies gameplay events.
enum Sound { FLIGHT, CRASH, EXHAUSTED, FULL, REFUEL }
const CRASH_TICKS: int = 31
const EXHAUSTED_TICKS: int = 35
const REFUEL_TICKS: int = 8
const BLAST_TICKS: int = 23
const SHOT_TICKS: int = 15
const LOW_FUEL: int = 16384
const LOW_FUEL_PERIOD: int = 63

class State:
	var bridge: int
	var sound: int
	var sound_count: int
	var blast: int
	var shot: int

	func detached() -> State:
		var value := State.new()
		value.bridge=bridge
		value.sound=sound
		value.sound_count=sound_count
		value.blast=blast
		value.shot=shot
		return value

	## The bridge's visual countdown is consumed before collision processing.
	func begin_display() -> void:
		bridge=maxi(0,bridge-1)

	func refuel(saturated: bool) -> void:
		var next: int = Sound.FULL if saturated else Sound.REFUEL
		if sound!=next:
			sound=next
			sound_count=REFUEL_TICKS

	func loss(exhausted: bool) -> void:
		sound=Sound.EXHAUSTED if exhausted else Sound.CRASH
		sound_count=EXHAUSTED_TICKS if exhausted else CRASH_TICKS

	func destroy(is_bridge: bool) -> void:
		blast=BLAST_TICKS
		if is_bridge:
			bridge=BLAST_TICKS

	func launch() -> void:
		shot=SHOT_TICKS

	## Called once per committed tick, after gameplay events. Both channel-one
	## counters decay even when the blast takes precedence over the shot.
	func finish(active: bool, fuel: int) -> void:
		if sound!=Sound.FLIGHT:
			sound_count-=1
			if sound_count==0:
				sound=Sound.FLIGHT
		elif active and fuel<LOW_FUEL:
			sound_count=(LOW_FUEL_PERIOD if sound_count==0 else sound_count)-1
		blast=maxi(0,blast-1)
		shot=maxi(0,shot-1)
