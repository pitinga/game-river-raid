extends SceneTree
## Local batch protocol: no listening port, no player input, no APK changes.
const Session = preload("res://scripts/simulation/session.gd")
const Screen = preload("res://src/screen.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const MAX_SPEC_BYTES := 1048576
const MAX_IMAGES := 3600
var viewport: SubViewport
var screen: Screen

func _initialize() -> void:
	call_deferred("_run")

func fail(message: String) -> void:
	push_error(message)
	quit(1)

func capture(path: String) -> bool:
	screen.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	return image != null and not image.is_empty() and image.get_size() == Vector2i(Scale.CANVAS) and image.save_png(path) == OK

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2 or args.size() > 3:
		fail("usage: -- trace.json NEW_OUTPUT_DIRECTORY [capture_stride]")
		return
	var stride := 0
	if args.size() == 3:
		if not args[2].is_valid_int():
			fail("capture_stride must be an integer divisor of 60")
			return
		stride = args[2].to_int()
		if stride < 1 or stride > 60 or 60 % stride != 0 or DisplayServer.get_name() == "headless":
			fail("capture requires real GL and a positive divisor of 60")
			return
	var input := FileAccess.open(args[0], FileAccess.READ)
	if input == null or input.get_length() > MAX_SPEC_BYTES:
		fail("missing or oversized trace")
		return
	var parser := JSON.new()
	var parse_result := parser.parse(input.get_as_text())
	input.close()
	if parse_result != OK:
		fail("invalid JSON trace")
		return
	var spec: Variant = parser.data
	var validation := Session.validate(spec)
	if not validation.is_empty():
		fail(validation)
		return
	var total := 0
	for command in spec.commands:
		total += int(command.ticks)
	if stride > 0 and ceili(float(total)/stride) > MAX_IMAGES:
		fail("capture budget exceeded")
		return
	var out := args[1]
	if DirAccess.dir_exists_absolute(out) or FileAccess.file_exists(out):
		fail("output directory must not exist")
		return
	if DirAccess.make_dir_recursive_absolute(out) != OK:
		fail("cannot create output directory")
		return
	var session := Session.new()
	session.reset(int(spec.seed))
	if stride > 0:
		viewport = SubViewport.new()
		viewport.size = Vector2i(Scale.CANVAS)
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(viewport)
		screen = Screen.new()
		viewport.add_child(screen)
		screen.set_physics_process(false)
		screen.set_process_input(false)
		screen.m = session.model
		screen._layout()
		if DirAccess.make_dir_recursive_absolute(out.path_join("frames")) != OK:
			fail("cannot create frames directory")
			return
	var log_file := FileAccess.open(out.path_join("observations.jsonl"), FileAccess.WRITE)
	if log_file == null:
		fail("cannot open observations")
		return
	log_file.store_line(JSON.stringify({"action":null,"state":session.observe()},"",true,true))
	var images := 0
	for command in spec.commands:
		var steer := float(command.steer)
		var throttle := float(command.throttle)
		var fire := bool(command.fire)
		for i in range(int(command.ticks)):
			if stride > 0 and session.frame % stride == 0:
				if not await capture(out.path_join("frames/%06d.png" % images)):
					fail("capture failed")
					return
				images += 1
			session.advance(steer, throttle, fire)
			log_file.store_line(JSON.stringify({"action":{"steer":steer,"throttle":throttle,"fire":fire},"state":session.observe()},"",true,true))
	log_file.close()
	if stride > 0 and not await capture(out.path_join("final.png")):
		fail("final capture failed")
		return
	var manifest := FileAccess.open(out.path_join("manifest.json"), FileAccess.WRITE)
	if manifest == null:
		fail("cannot open manifest")
		return
	manifest.store_string(JSON.stringify({"version":1,"seed":int(spec.seed),"frames":session.frame,"tick_hz":60,"capture_stride":stride,"images":images,"video_fps":60.0/stride if stride > 0 else 0.0,"final":session.observe()},"\t",true,true))
	manifest.close()
	print("M2 simulation: %d frames, %d images" % [session.frame,images])
	quit(0)
