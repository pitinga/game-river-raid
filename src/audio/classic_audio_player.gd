extends Node
## Presentation-only adapter. The host submits one detached pair of commands
## per committed simulation tick. Never feeds audio state back into gameplay.
const Synth = preload("res://src/audio/classic_audio_synth.gd")
const BUFFER_SECONDS: float = 0.10
var _synth := Synth.new()
var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var dropped_ticks: int
var generated_ticks: int

func start() -> bool:
	if _player!=null:
		return false
	_synth=Synth.new()
	dropped_ticks=0
	generated_ticks=0
	var stream := AudioStreamGenerator.new()
	stream.mix_rate_mode=AudioStreamGenerator.MIX_RATE_CUSTOM
	stream.mix_rate=Synth.SAMPLE_RATE
	stream.buffer_length=BUFFER_SECONDS
	_player=AudioStreamPlayer.new()
	_player.stream=stream
	# Stop before the child receives EXIT_TREE (which pauses playback).
	# This avoids the engine's pause/stop race, Godot issue #125785.
	_player.tree_exiting.connect(_player.stop)
	add_child(_player)
	if not resume():
		stop()
		return false
	return true

## Flush queued sound during pause without resetting oscillator phase.
func suspend() -> void:
	_playback=null
	if _player!=null:
		_player.stop()

func resume() -> bool:
	if _player==null:
		return false
	if _playback!=null:
		return true
	_player.play()
	_playback=_player.get_stream_playback() as AudioStreamGeneratorPlayback
	return _playback!=null

## A new game resets the synth and reuses the same playback node.
func restart() -> bool:
	if _player==null:
		return start()
	suspend()
	_synth=Synth.new()
	generated_ticks=0
	dropped_ticks=0
	return resume()

## Nonblocking: a slow or absent audio device cannot stall the simulation.
## Advance oscillator phase even when the bounded device buffer is full.
func submit(channel0: Vector3i, channel1: Vector3i) -> bool:
	if _player==null or not Synth.valid(channel0) or not Synth.valid(channel1):
		return false
	var samples := _synth.render_tick(channel0,channel1)
	generated_ticks+=1
	if _playback==null or not _playback.can_push_buffer(samples.size()) or not _playback.push_buffer(samples):
		dropped_ticks+=1
		return false
	return true

func stop() -> void:
	suspend()
	if _player!=null:
		_player.queue_free()
		_player=null

func _exit_tree() -> void:
	# Release the handle; child tree_exiting stops before its own teardown.
	suspend()
