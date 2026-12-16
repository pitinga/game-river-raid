extends SceneTree
## Real GL capture of the main scene, without reference images. At the three
## supported integer scales every physical cell must be an exact expansion.
const Screen = preload("res://src/classic_screen.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const SIZES := [Vector2i(1920,1080),Vector2i(1280,720),Vector2i(2400,1080)]
var failures: int

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or DisplayServer.get_name()=="headless" or DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(1)
		return
	var viewport := SubViewport.new()
	viewport.size=SIZES[0]
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var screen := (load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene).instantiate() as Screen
	viewport.add_child(screen)
	screen.set_physics_process(false)
	screen.set_process_input(false)
	for i in range(120):
		screen.step_game(0,0,true)
	var count: int = 0
	var frame: int = screen.snapshot().frame
	var native := screen.field_image()
	for size in SIZES:
		viewport.size=size
		await process_frame
		screen._layout()
		for swapped in [false,true]:
			screen.swapped=swapped
			screen.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var screenshot := viewport.get_texture().get_image()
			# A3 adds an intentional presentation-only overlay. Preserve the exact
			# M2 game-raster gate by checking the actual underlying draw separately.
			screen.control_overlay.hide()
			await process_frame
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var underlying := viewport.get_texture().get_image()
			screen.control_overlay.show()
			screen.queue_redraw()
			var origin := Vector2i((screen.offset+screen.game_rect().position*screen.scale_factor).round())
			var extent := Vector2i((Scale.FIELD_SIZE*screen.scale_factor).round())
			var visible := underlying.get_region(Rect2i(origin,extent))
			visible.convert(Image.FORMAT_RGB8)
			var expected := native.duplicate() as Image
			expected.resize(extent.x,extent.y,Image.INTERPOLATE_NEAREST)
			if visible.get_data()!=expected.get_data() or screen.snapshot().frame!=frame:
				failures+=1
				push_error("Integrated texture or clock mismatch at %s swapped=%s" % [size,swapped])
			var composed := screenshot.get_region(Rect2i(origin,extent))
			composed.convert(Image.FORMAT_RGB8)
			var changes := composed.get_data()!=expected.get_data()
			if changes!=(size.x<size.y*2.0):
				failures+=1
				push_error("Expected outline only on narrow viewport: %s" % size)
			var center_x := roundi(extent.x*0.4)
			var center_width := roundi(extent.x*0.2)
			var center := Rect2i(center_x,0,center_width,extent.y)
			if composed.get_region(center).get_data()!=expected.get_region(center).get_data():
				failures+=1
				push_error("Overlay changed central game area")
			if screenshot.save_png(args[0].path_join("%dx%d-%s.png" % [size.x,size.y,"swap" if swapped else "normal"]))!=OK:
				failures+=1
			count+=1
	screen.press_action("pause")
	await create_timer(0.15).timeout
	viewport.queue_free()
	await create_timer(0.15).timeout
	print("M2 classic screen capture: %d images, %d failures" % [count,failures])
	quit(0 if failures==0 and count==6 else 1)
