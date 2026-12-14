extends SceneTree
## Boot the real configured scene with its autonomous clock. Exercise either
## normal desktop close or the Android Back notification (synthetic on CI).
const Screen = preload("res://src/classic_screen.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()>1 or (args.size()==1 and args[0]!="back"):
		quit(1)
		return
	var back: bool = args.size()==1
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
	var audio_count: int = screen.audio_ticks()
	screen.fingers[0]="direction_right"
	screen.mouse_action="fire"
	var event: int = Node.NOTIFICATION_WM_GO_BACK_REQUEST if back else Node.NOTIFICATION_WM_CLOSE_REQUEST
	screen.notification(event)
	screen.notification(event)
	screen.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	screen.step_game(1,1,true)
	if not shutdown_stopped(screen,frame,audio_count):
		push_error("Shutdown did not stop input, simulation and audio")
		quit(1)
		return
	if quit_on_go_back:
		push_error("Classic application did not disable automatic Android Back quit")
		quit(1)
		return
	# A successful exit must occur after the drain begins, but before the watchdog.
	await create_timer(0.05).timeout
	if not shutdown_stopped(screen,frame,audio_count):
		push_error("Shutdown restarted input, simulation or audio during drain")
		quit(1)
		return
	print("M2 classic application smoke: PASS" if not back else "M2 classic Android Back smoke: PASS")
	await create_timer(1.0).timeout
	push_error("Controlled shutdown did not terminate")
	quit(1)

func shutdown_stopped(screen: Screen,frame: int,audio_count: int) -> bool:
	return screen.snapshot().frame==frame and screen.audio_ticks()==audio_count and not screen.is_physics_processing() and not screen.is_processing_input() and screen.fingers.is_empty() and screen.mouse_action=="" and screen._audio._playback==null and not screen._audio._player.playing
