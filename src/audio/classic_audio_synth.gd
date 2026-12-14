extends RefCounted
## Independent procedural synthesis of the three TIA waveform families used
## by the classic game. Nominal NTSC audio clock, integer phase accumulation,
## continuous divider/polynomial state; no sampled ROM audio or engine RNG.
## It is not a cycle-level TIA circuit emulator.
const CLOCK_HZ: int = 31400
const SAMPLE_RATE: int = 48000
const GAME_HZ: int = 60
const SAMPLES_PER_TICK: int = 800
const HEADROOM: float = 0.9

class Voice:
	var divider: int = 0
	var polynomial: int = 511
	var high: bool

	func clock(command: Vector3i) -> void:
		# Silence/control zero retains a quiet channel. The clocks continue
		# during volume-zero writes when a waveform is selected.
		if command.x==0:
			return
		if divider>0:
			divider-=1
			return
		divider=(command.y+1)*(3 if command.x==12 else 1)-1
		if command.x==8:
			var feedback: int = (polynomial^(polynomial>>4))&1
			polynomial=(polynomial>>1)|(feedback<<8)
			high=(polynomial&1)!=0
		else:
			high=not high

	func amplitude(command: Vector3i) -> float:
		return float(command.z)*(1.0 if high else -1.0) if command.x!=0 else 0.0

var _voices: Array[Voice] = [Voice.new(),Voice.new()]
var _phase: int

static func valid(command: Vector3i) -> bool:
	return command.x in [0,4,8,12] and command.y>=0 and command.y<=31 and command.z>=0 and command.z<=15

## A complete 60 Hz frame; each sample is mono duplicated for Godot's stereo
## stream. State is retained between calls, including when volume is zero.
func render_tick(channel0: Vector3i, channel1: Vector3i) -> PackedVector2Array:
	assert(valid(channel0) and valid(channel1))
	var output := PackedVector2Array()
	output.resize(SAMPLES_PER_TICK)
	for i in range(SAMPLES_PER_TICK):
		_phase+=CLOCK_HZ
		while _phase>=SAMPLE_RATE:
			_phase-=SAMPLE_RATE
			_voices[0].clock(channel0)
			_voices[1].clock(channel1)
		var mixed: float = (_voices[0].amplitude(channel0)+_voices[1].amplitude(channel1))*(HEADROOM/30.0)
		output[i]=Vector2(mixed,mixed)
	return output
