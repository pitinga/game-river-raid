extends SceneTree
const Screen = preload("res://src/classic_screen.gd")
const SIZES := [Vector2i(2400,1080),Vector2i(2340,1080),Vector2i(2640,1080),Vector2i(1920,1080),Vector2i(2560,1600)]
var failures := 0
var records: Array[Dictionary] = []

func _initialize() -> void:
	call_deferred("run")

func touch(screen: Screen, index: int, point: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index=index
	event.position=screen.offset+point*screen.scale_factor
	event.pressed=pressed
	screen._input(event)

func drag(screen: Screen,index: int,point: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index=index
	event.position=screen.offset+point*screen.scale_factor
	screen._input(event)

## Compare the entire frame except actual moving control discs and their
## antialiasing fringe. A rectangular exclusion of the whole middle band
## would hide a diagonal-stripe regression (REV-05).
func static_pixels(image: Image, screen: Screen) -> Image:
	var result := image.duplicate() as Image
	result.convert(Image.FORMAT_RGBA8)
	var centers: Array[Vector2] = []
	var radii: Array[float] = []
	for orientation in [false,true]:
		for direction in [true,false]:
			var bounds := screen.adaptive.visual_rect(direction,orientation)
			centers.append(screen.offset+bounds.get_center()*screen.scale_factor)
			radii.append(bounds.size.x*0.5*screen.scale_factor+3.0)
		for i in range(4):
			centers.append(screen.offset+screen.adaptive.aux_center(i,orientation)*screen.scale_factor)
			radii.append(screen.adaptive.aux_diameter(orientation)*0.5*screen.scale_factor+3.0)
	for i in range(centers.size()):
		var center := centers[i]
		var radius := radii[i]
		for y in range(maxi(0,floori(center.y-radius)),mini(result.get_height(),ceili(center.y+radius)+1)):
			var dy := float(y)+0.5-center.y
			if absf(dy)>radius:
				continue
			var half_width := sqrt(maxf(0.0,radius*radius-dy*dy))
			var x0 := maxi(0,floori(center.x-half_width))
			var x1 := mini(result.get_width(),ceili(center.x+half_width)+1)
			if x1>x0:
				result.fill_rect(Rect2i(x0,y,x1-x0,1),Color.BLACK)
	return result

func verify_static_swap(normal: Image, swapped_image: Image, screen: Screen) -> void:
	var a := static_pixels(normal,screen)
	var b := static_pixels(swapped_image,screen)
	if a.get_data()!=b.get_data():
		failures+=1
		push_error("Fixed pixels changed on swap outside moving controls")
	# Negative control: alter one visible yellow diagonal pixel at logical
	# Y900, inside the previous untested Y190..960 band.
	var layout := screen.adaptive
	var y := 900.0
	var x := layout.width-layout.LOWER_STRIPE_INSET+layout.LOWER_STRIPE_RUN*(layout.HEIGHT-y)/layout.LOWER_STRIPE_RISE+17.0
	var point := Vector2i((screen.offset+Vector2(x,y)*screen.scale_factor).floor())
	if not Rect2i(Vector2i.ZERO,normal.get_size()).has_point(point) or a.get_pixelv(point)!=Color("#ffcc00"):
		failures+=1
		push_error("Diagonal negative control is not an unmasked yellow stripe pixel")
		return
	var mutated := normal.duplicate() as Image
	mutated.set_pixelv(point,Color.MAGENTA)
	if static_pixels(mutated,screen).get_data()==a.get_data():
		failures+=1
		push_error("Diagonal mutation escaped static pixel comparison")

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
	var frame := screen.snapshot().frame
	for size in SIZES:
		viewport.size=size
		await process_frame
		screen._layout()
		var normal_image: Image
		var normal_game := screen.adaptive.game_rect(false)
		for swapped in [false,true]:
			if screen.swapped!=swapped:
				screen.press_action("swap")
			if screen.game_rect()!=normal_game:
				failures+=1
				push_error("Game shifted on swap")
			for state in range(1,9):
				# Each scenario starts in a declared state, rather than inheriting
				# pause/modal state from the preceding numbered scenario.
				if screen.reset_pending:
					screen.press_action("cancel_reset")
				if screen.paused:
					screen.press_action("pause")
				screen.clear_inputs()
				if screen.paused or screen.reset_pending:
					failures+=1
					push_error("Capture scenario did not start clean")
				if state==2 or state==4:
					touch(screen,0,screen.direction_center(),true)
					if screen.active("right") or screen.active("left"):
						failures+=1
					drag(screen,0,screen.direction_center()+Vector2(80,0))
				if state==3 or state==4:
					touch(screen,1,screen.fire_center(),true)
				if state==5:
					touch(screen,2,screen.aux_center(0),true)
				elif state==6 or state==7:
					touch(screen,3,screen.aux_center(1),true)
					if state==7:
						if not screen.reset_pending or not screen.paused:
							failures+=1
							push_error("Cancel scenario never opened confirmation")
						touch(screen,3,screen.adaptive.cancel_rect(swapped).get_center(),true)
				elif state==8:
					touch(screen,3,screen.aux_center(3),true)
					if not screen.remastered:
						failures+=1
						push_error("FX did not enter Remastered")
					touch(screen,3,screen.aux_center(3),false)
					touch(screen,3,screen.aux_center(3),true)
					touch(screen,3,screen.aux_center(3),false)
					if screen.remastered:
						failures+=1
						push_error("CRT did not restore Classic")
				if screen.snapshot().frame!=frame or screen.active("right")!=(state==2 or state==4) or screen.active("fire")!=(state==3 or state==4) or screen.reset_pending!=(state==6) or screen.paused!=(state==5 or state==6):
					failures+=1
					push_error("Unexpected screenshot state %d" % state)
				# Retain one unpressed image per aspect ratio and control orientation.
				# Render the swapped idle frame in memory and compare decoration pixels.
				if state!=1:
					continue
				screen.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var image := viewport.get_texture().get_image()
				if image.get_size()!=size:
					failures+=1
				if swapped:
					verify_static_swap(normal_image,image,screen)
				else:
					normal_image=image
				var name := "%dx%d-%s.png" % [size.x,size.y,"swap" if swapped else "normal"]
				if image.save_png(args[0].path_join(name))!=OK:
					failures+=1
				records.append({"file":name,"width":size.x,"height":size.y,"swapped":swapped,"state":state,"frame":frame,"game_rect":str(screen.game_rect()),"scale":screen.scale_factor,"offset":str(screen.offset),"left_width":screen.adaptive.left_width,"right_width":screen.adaptive.right_width,"aux_diameter":screen.adaptive.aux_diameter(swapped),"aux_hit":screen.adaptive.aux_hit_size(swapped),"aux_centers":[str(screen.aux_center(0)),str(screen.aux_center(1)),str(screen.aux_center(2)),str(screen.aux_center(3))],"aux_gap":24,"aux_single_column":screen.adaptive.aux_single_column()})
	var report := FileAccess.open(args[0].path_join("manifest.json"),FileAccess.WRITE)
	if report==null:
		failures+=1
	else:
		report.store_string(JSON.stringify({"godot":Engine.get_version_info(),"captures":records,"static_swap_comparison":"full_frame_excluding_moving_discs_with_negative_control","failures":failures},"  "))
		report.close()
	screen.press_action("pause")
	await create_timer(0.15).timeout
	viewport.queue_free()
	await create_timer(0.15).timeout
	print("M3 real screen captures: %d images, %d failures" % [records.size(),failures])
	quit(0 if failures==0 and records.size()==10 else 1)
