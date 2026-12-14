extends SceneTree
## Actual GL gauge fixture: all 32 native fuel steps, no reference assets.
const Hud = preload("res://src/rendering/hud_renderer.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const Screen = preload("res://src/classic_screen.gd")
const EXTENT := Vector2i(351,90)

class GaugeView extends Node2D:
	var fuel: int
	func _draw() -> void:
		draw_set_transform(-Hud.GAUGE.position*2.0,0.0,Vector2.ONE*2.0)
		Hud.draw(self,0,0,100.0*float(fuel)/65535.0,1,ThemeDB.fallback_font)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or DisplayServer.get_name()=="headless" or DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(1)
		return
	var viewport := SubViewport.new()
	viewport.size=EXTENT
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var view := GaugeView.new()
	viewport.add_child(view)
	var levels: Array[PackedByteArray] = []
	for level in range(32):
		view.fuel=level*2048
		view.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var image := viewport.get_texture().get_image()
		image.convert(Image.FORMAT_RGB8)
		var logical := Image.create_empty(39,15,false,Image.FORMAT_RGB8)
		for y in range(15):
			for x in range(39):
				logical.set_pixel(x,y,image.get_pixel(x*9,y*6))
		var expanded := logical.duplicate() as Image
		expanded.resize(EXTENT.x,EXTENT.y,Image.INTERPOLATE_NEAREST)
		if expanded.get_data()!=image.get_data():
			push_error("Nonuniform gauge cell at level %d" % level)
			quit(1)
			return
		levels.append(image.get_data())
		var file := FileAccess.open(args[0].path_join("%02d.rgb" % level),FileAccess.WRITE)
		if file==null:
			quit(1)
			return
		file.store_buffer(logical.get_data())
		file.close()
	# Check the actual integrated scene at a tick where choosing the wrong
	# fuel phase would visibly move the needle. The input is generated here.
	view.queue_free()
	await process_frame
	viewport.size=Vector2i(1920,1080)
	var screen := (load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene).instantiate() as Screen
	viewport.add_child(screen)
	screen.set_physics_process(false)
	screen.set_process_input(false)
	for tick in range(1000):
		screen.step_game(0,0,true)
		if screen.displayed_fuel()>>11 != screen.snapshot().fuel>>11:
			break
	var pre: int = screen.displayed_fuel()>>11
	var post: int = screen.snapshot().fuel>>11
	if pre==post:
		push_error("Gauge phase boundary not exercised")
		quit(1)
		return
	screen._layout()
	await process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var screenshot := viewport.get_texture().get_image()
	screenshot.convert(Image.FORMAT_RGB8)
	var origin := Vector2i((screen.offset+(screen.game_rect().position+(Hud.GAUGE.position-Scale.LEGACY_ORIGIN)*Scale.LEGACY_FACTOR)*screen.scale_factor).round())
	var integrated := screenshot.get_region(Rect2i(origin,EXTENT))
	if integrated.get_data()!=levels[pre] or integrated.get_data()==levels[post]:
		push_error("Integrated gauge phase or pixel mismatch")
		quit(1)
		return
	if screenshot.save_png(args[0].path_join("integrated.png"))!=OK:
		quit(1)
		return
	screen.press_action("pause")
	await create_timer(0.15).timeout
	viewport.queue_free()
	await create_timer(0.15).timeout
	print("M2 classic gauge capture: 32 levels and integrated phase, 0 failures")
	quit(0)
