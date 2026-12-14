extends SceneTree
## Boot the real configured scene, allow its autonomous clock to run, then
## exercise the normal window-close path rather than forced --quit-after.
const Screen = preload("res://src/classic_screen.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	if change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))!=OK:
		quit(1)
		return
	await scene_changed
	var screen := current_scene as Screen
	if screen==null or auto_accept_quit:
		push_error("Classic application did not register graceful close")
		quit(1)
		return
	for i in range(120):
		await physics_frame
	if screen.snapshot().frame<100 or screen.snapshot().frame!=screen.audio_ticks() or screen.faulted:
		push_error("Application tick or audio smoke failed")
		quit(1)
		return
	var frame: int = screen.snapshot().frame
	screen.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	screen.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	screen.step_game(1,1,true)
	if screen.snapshot().frame!=frame or screen.is_physics_processing() or screen.is_processing_input():
		push_error("Shutdown did not stop input and simulation")
		quit(1)
		return
	print("M2 classic application smoke: PASS")
