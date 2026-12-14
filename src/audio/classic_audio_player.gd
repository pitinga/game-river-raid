extends Node
## Presentation-only adapter. The host submits one detached pair of commands
## per committed simulation tick. Never feeds audio state back into gameplay.
const Synth = preload("res://src/audio/classic_audio_synth.gd")
const BUFFER_SECONDS: float = 0.10
var _synth := Synth.new()
var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var dropped_ticks: int

func start() -> bool:
	if _player!=null:
		return false
	_synth=Synth.new()
	dropped_ticks=0
	var stream := AudioStreamGenerator.new()
	stream.mix_rate=Synth.SAMPLE_RATE
	stream.buffer_length=BUFFER_SECONDS
	_player=AudioStreamPlayer.new()
	_player.stream=stream
	add_child(_player)
	_player.play()
	_playback=_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if _playback==null:
		stop()
		return false
	return true

## Nonblocking: a slow or absent audio device cannot stall the simulation.
## Advance oscillator phase even when the bounded device buffer is full.
func submit(channel0: Vector3i, channel1: Vector3i) -> bool:
	if _playback==null or not Synth.valid(channel0) or not Synth.valid(channel1):
		return false
	var samples := _synth.render_tick(channel0,channel1)
	if not _playback.can_push_buffer(samples.size()) or not _playback.push_buffer(samples):
		dropped_ticks+=1
		return false
	return true

func stop() -> void:
	_playback=null
	if _player!=null:
		_player.stop()
		_player.queue_free()
		_player=null
