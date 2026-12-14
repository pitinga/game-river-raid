extends RefCounted
## Two independent TIA-style nine-bit shift registers with a shared output
## stage for noise and tones. Match the NTSC reference's digital sample grid
## (512 clocks per game tick), then convert to the Godot device stream.
## No sampled original audio, emulator dependency, or gameplay RNG.
const NATIVE_CLOCK_HZ: int = 31400 # nominal hardware/reference setting
const REFERENCE_SAMPLES: int = 512
const SAMPLE_RATE: int = 48000
const GAME_HZ: int = 60
const SAMPLES_PER_TICK: int = 800
const HEADROOM: float = 0.9

class Voice:
	# Four-bit output stage and five-bit feedback stage, each starting at 1.
	var register_bits: int = 0x21
	var elapsed: int

	func clock(command: Vector3i) -> void:
		# Changing the divisor retains elapsed clocks, including while muted.
		elapsed+=1
		if elapsed<=command.y:
			return
		elapsed=0
		if command.x==8:
			# Nine-bit maximal polynomial: taps 9 and 5, output at bit 9.
			var feedback: int = 1 if register_bits==0 else ((register_bits>>8)^(register_bits>>4))&1
			register_bits=((register_bits<<1)|feedback)&0x1ff
			return
		var stage: int = register_bits>>5
		var bit: int = 1
		match command.x:
			4: bit=1-(stage&1)
			12:
				# The divide-by-six waveform shares the same four-bit stage.
				# In steady state it alternates three zeros and three ones.
				bit=int((stage&7)!=0 and (stage&4)==0)
				stage^=15
		register_bits=((((stage<<1)|bit)&15)<<5)|(register_bits&31)

	func level(command: Vector3i) -> int:
		return command.z if (register_bits&256)!=0 else 0

var _voices: Array[Voice] = [Voice.new(),Voice.new()]

static func valid(command: Vector3i) -> bool:
	return command.x in [0,4,8,12] and command.y>=0 and command.y<=31 and command.z>=0 and command.z<=15

## Digital observation format used by the pinned ALE reference: unsigned
## eight-bit mono, silence 128, each four-bit channel contributes 4*volume.
## Exactly one committed 60 Hz gameplay tick; no resampling in this path.
func render_reference_tick(channel0: Vector3i, channel1: Vector3i) -> PackedByteArray:
	assert(valid(channel0) and valid(channel1))
	var output := PackedByteArray()
	output.resize(REFERENCE_SAMPLES)
	for i in range(REFERENCE_SAMPLES):
		_voices[0].clock(channel0)
		_voices[1].clock(channel1)
		output[i]=128+4*(_voices[0].level(channel0)+_voices[1].level(channel1))
	return output

## Map the complete digital observation to 800 device samples. The effective
## source rate is 30,720 samples/s (512*60), not the nominal 31,400 Hz TIA
## setting. Preserve the frame length and phase instead of accumulating drift.
## Hold each source sample to its next boundary (zero-order hold), scale to
## headroom and duplicate mono. This does not emulate the analog speaker path.
func render_tick(channel0: Vector3i, channel1: Vector3i) -> PackedVector2Array:
	var reference := render_reference_tick(channel0,channel1)
	var output := PackedVector2Array()
	output.resize(SAMPLES_PER_TICK)
	for i in range(SAMPLES_PER_TICK):
		@warning_ignore("integer_division")
		var source: int = i*REFERENCE_SAMPLES/SAMPLES_PER_TICK
		var mixed: float = float(reference[source]-128)*(HEADROOM/120.0)
		output[i]=Vector2(mixed,mixed)
	return output
