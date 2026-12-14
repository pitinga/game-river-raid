extends SceneTree
const Screen = preload("res://src/screen.gd")
const Model = preload("res://src/model.gd")
const SIZES := [Vector2i(1920,1080), Vector2i(1280,720), Vector2i(2400,1080)]
const CASES := ["start", "flight", "bridge_open", "pause", "ended", "swapped_pressed"]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		quit(1)
		return
	var out := args[0]
	if DirAccess.make_dir_recursive_absolute(out) != OK:
		quit(1)
		return
	var viewport := SubViewport.new()
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var screen := Screen.new()
	viewport.add_child(screen)
	screen.set_physics_process(false)
	screen.set_process_input(false)
	# Historical parity at a matched anchor; old checkpoint has no configurable camera.
	for property in screen.get_property_list():
		if property.name == "player_screen_y":
			screen.set("player_screen_y", 141.0)
			break
	var count := 0
	for size in SIZES:
		viewport.size = size
		await process_frame
		screen._layout()
		for name in CASES:
			screen.m.reset(1982)
			screen.swapped = false
			screen.clear_inputs()
			match name:
				"flight":
					screen.m.distance = 180.0
					screen.m.x = 73.0
					screen.m.fuel = 24.0
					screen.m.score = 770
					screen.m.shot_live = true
					screen.m.shot = Vector2(73,220)
					screen.m.ensure_buffer()
				"bridge_open":
					screen.m.distance = 470.0
					screen.m.destroyed[15] = true
					screen.m.ensure_buffer()
				"pause":
					screen.m.paused = true
				"ended":
					screen.m.ended = true
				"swapped_pressed":
					screen.swapped = true
					screen.fingers[0] = "direction:leftup"
					screen.fingers[1] = "fire"
			screen.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var image := viewport.get_texture().get_image()
			if image == null or image.is_empty() or image.get_size() != size:
				push_error("Invalid screen capture")
				quit(1)
				return
			var path := out.path_join("%dx%d-%s.png" % [size.x,size.y,name])
			if image.save_png(path) != OK:
				quit(1)
				return
			count += 1
	print("M2 screen characterization: %d images" % count)
	quit(0)
