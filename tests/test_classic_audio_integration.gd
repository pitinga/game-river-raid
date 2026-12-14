extends SceneTree
## Exercises the actual Godot audio bus via the main-scene adapter. The
## dummy driver is not an Android device or a phase-equivalent TIA capture.
const Screen = preload("res://src/classic_screen.gd")
var failures: int

func check(ok: bool, message: String) -> void:
	if not ok:
		failures+=1
		push_error(message)

func has_pcm_signal(samples: PackedVector2Array) -> bool:
	for sample in samples:
		if absf(sample.x)>0.001 or absf(sample.y)>0.001:
			return true
	return false

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var capture := AudioEffectCapture.new()
	capture.buffer_length=2.0
	var effect_index: int = AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,capture)
	var screen := (load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene).instantiate() as Screen
	root.add_child(screen)
	screen.set_physics_process(false)
	for i in range(79):
		screen.step_game(0,0,false)
	# Flush rapid preparation ticks, then feed the real mixer at game cadence.
	screen.press_action("pause")
	await create_timer(0.15).timeout
	screen.press_action("pause")
	capture.clear_buffer()
	for i in range(60):
		await physics_frame
		screen.step_game(0,0,true)
	await create_timer(0.15).timeout
	var playing := capture.get_buffer(capture.get_frames_available())
	check(playing.size()>0 and has_pcm_signal(playing),"actual mixer produces nonzero sound in flight")
	check(screen.audio_ticks()==screen.snapshot().frame and not screen.faulted,"audio generation follows game ticks")
	screen.press_action("pause")
	await create_timer(0.15).timeout
	capture.clear_buffer()
	await create_timer(0.25).timeout
	var silent := capture.get_buffer(capture.get_frames_available())
	check(silent.size()>0 and not has_pcm_signal(silent),"paused audio bus is silent")
	screen.press_action("pause")
	capture.clear_buffer()
	for i in range(20):
		await physics_frame
		screen.step_game(0,0,true)
	await create_timer(0.12).timeout
	var resumed := capture.get_buffer(capture.get_frames_available())
	check(resumed.size()>0 and has_pcm_signal(resumed),"audio resumes")
	screen.press_action("pause")
	await create_timer(0.15).timeout
	screen.queue_free()
	await create_timer(0.15).timeout
	AudioServer.remove_bus_effect(0,effect_index)
	print("M2 classic audio integration failures: %d" % failures)
	quit(0 if failures==0 else 1)
