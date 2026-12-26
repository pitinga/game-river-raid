extends SceneTree
## Real GL capture of the main scene, without reference images. At the three
## supported integer scales every physical cell must be an exact expansion.
const Screen = preload("res://src/classic_screen.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const AircraftChecks = preload("res://tests/m4_aircraft_checks.gd")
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
	if not await capture_aircraft(viewport,screen,args[0].path_join("m4-aircraft")):
		failures+=1
		push_error("M4 aircraft capture or independent composition failed")
	screen.press_action("pause")
	await create_timer(0.15).timeout
	viewport.queue_free()
	await create_timer(0.15).timeout
	print("M2 classic screen capture: %d images, %d failures" % [count,failures])
	quit(0 if failures==0 and count==6 else 1)

# Dedicated, product-only comparison at the final 2400x1080 viewport.
# The previous six Classic captures and their assertions remain independent.
func capture_aircraft(viewport: SubViewport, screen: Screen, folder: String) -> bool:
	if DirAccess.make_dir_recursive_absolute(folder)!=OK or screen.remastered:
		return false
	var field := Rect2i(Vector2i((screen.offset+screen.game_rect().position*screen.scale_factor).round()),Vector2i((Scale.FIELD_SIZE*screen.scale_factor).round()))
	if field.size!=Vector2i(Scale.FIELD_SIZE):
		return false
	var oracle := AircraftChecks.ProjectionOracle.new()
	var reference := Screen.Core.new(oracle.project,Screen.MOTION_SEED,Screen.INITIAL_COUNTER,Screen.INITIAL_RESERVES,Screen.GUIDED)
	for i in range(120):
		if not reference.step(0,0,true):
			return false
	if reference.snapshot().frame!=screen.snapshot().frame:
		return false
	var atlas := Screen.Aircraft.Paint.get_image()
	atlas.convert(Image.FORMAT_RGBA8)
	if atlas.get_size()!=Vector2i(189,84):
		return false
	for steer: int in [0,-1,1]:
		screen.step_game(steer,0,false)
		if not reference.step(steer,0,false):
			return false
		# The next tick scrolls first, then displays the previous player pose.
		screen.step_game(0,0,false)
		if not reference.step(0,0,false):
			return false
		var displayed := oracle.state
		var projected := oracle.frame
		var tick := screen.snapshot().frame
		if displayed==null or projected==null or displayed.frame+1!=tick or tick!=reference.snapshot().frame:
			return false
		if displayed.player.banked!=(steer!=0) or displayed.player.reflected!=(steer<0):
			return false
		var prefix := folder.path_join(str(["left","straight","right"][steer+1]))
		var classic := await capture(viewport,screen)
		screen.press_action("style")
		var enhanced := await capture(viewport,screen)
		screen.press_action("style")
		var restored := await capture(viewport,screen)
		if tick!=screen.snapshot().frame or restored.get_data()!=classic.get_data():
			return false
		var before := classic.get_region(field)
		var after := enhanced.get_region(field)
		before.convert(Image.FORMAT_RGB8)
		after.convert(Image.FORMAT_RGB8)
		# Preserve artifacts even when a comparison fails, for pixel diagnosis.
		if classic.save_png(prefix+"-classic.png")!=OK or enhanced.save_png(prefix+"-remastered.png")!=OK:
			return false
		var expected_classic := Screen.Field.render(displayed,projected)
		expected_classic.resize(field.size.x,field.size.y,Image.INTERPOLATE_NEAREST)
		if before.get_data()!=expected_classic.get_data():
			push_error("Classic projection clock mismatch in "+prefix)
			return false
		if before.get_data()==after.get_data():
			return false
		var cell := Vector2i(9,6)
		var origin := Vector2i(displayed.player.x+(1 if steer==0 else 2),Screen.Provider.PLAYER_TOP)
		var bounds := Rect2i(origin,Vector2i(7,13) if steer==0 else Vector2i(5,14)).intersection(Rect2i(0,0,160,160))
		var target := Rect2i(bounds.position*cell,bounds.size*cell)
		var source := Rect2i(Vector2i((steer+1)*63+(0 if steer==0 else 9),0)+(bounds.position-origin)*cell,target.size)
		var expected := Screen.Field.render_base(displayed,projected)
		expected.resize(field.size.x,field.size.y,Image.INTERPOLATE_NEAREST)
		expected.convert(Image.FORMAT_RGBA8)
		expected.blend_rect(atlas,source,target.position)
		for i in range(projected.missile.size()):
			if projected.missile[i]!=0:
				expected.fill_rect(Rect2i(Vector2i(i%160,floori(i/160.0))*cell,cell),Screen.Field.Palette.COLORS.ink)
		expected.convert(Image.FORMAT_RGB8)
		# Exact outside the sprite; only partially transparent sprite texels
		# allow the existing single-byte CPU/GL alpha rounding difference.
		var actual := after.get_data()
		var expected_bytes := expected.get_data()
		for i in range(actual.size()):
			var delta := absi(int(actual[i])-int(expected_bytes[i]))
			if delta==0:
				continue
			var pixel := floori(i/3.0)
			var point := Vector2i(pixel%field.size.x,floori(float(pixel)/field.size.x))
			var tolerance := 0
			if target.has_point(point):
				var alpha := atlas.get_pixelv(source.position+point-target.position).a8
				var logical := Vector2i(floori(point.x/9.0),floori(point.y/6.0))
				if alpha>0 and alpha<255 and projected.missile[logical.y*160+logical.x]==0:
					tolerance=1
			if delta>tolerance:
				push_error("Unexpected aircraft pixels in %s at %s channel=%d expected=%d actual=%d" % [prefix,point,i%3,expected_bytes[i],actual[i]])
				expected.save_png(prefix+"-expected.png")
				return false
	print("M4 aircraft: 3 GL pairs, identical Classic round trips")
	return true

func capture(viewport: SubViewport, screen: Screen) -> Image:
	screen.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return viewport.get_texture().get_image()
