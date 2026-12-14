extends SceneTree
const Screen = preload("res://src/classic_screen.gd")
const SIZES := [Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2160,1080),Vector2i(2340,1080),Vector2i(2400,1080),Vector2i(2520,1080),Vector2i(2560,1600)]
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
		for swapped in [false,true]:
			screen.swapped=swapped
			for state in range(1,9):
				screen.clear_inputs()
				if state==2 or state==4:
					touch(screen,0,screen.direction_center()+Vector2(80,0),true)
				if state==3 or state==4:
					touch(screen,1,screen.fire_center(),true)
				if state==5:
					touch(screen,2,screen.aux_center(0),true)
				elif state==6:
					touch(screen,2,screen.aux_center(0),true)
					touch(screen,3,screen.aux_center(1),true)
				elif state==7:
					touch(screen,3,screen.adaptive.cancel_rect(swapped).get_center(),true)
				elif state==8:
					touch(screen,3,screen.aux_center(3),true)
				if screen.snapshot().frame!=frame or screen.active("right")!=(state==2 or state==4) or screen.active("fire")!=(state==3 or state==4) or screen.reset_pending!=(state==6) or screen.paused!=(state==5 or state==6):
					failures+=1
					push_error("Unexpected screenshot state %d" % state)
				screen.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				var image := viewport.get_texture().get_image()
				var name := "%dx%d-%s-S%02d.png" % [size.x,size.y,"swap" if swapped else "normal",state]
				if image.get_size()!=size or image.save_png(args[0].path_join(name))!=OK:
					failures+=1
				records.append({"file":name,"width":size.x,"height":size.y,"swapped":swapped,"state":state,"frame":frame,"game_rect":str(screen.game_rect()),"scale":screen.scale_factor,"offset":str(screen.offset)})
	var report := FileAccess.open(args[0].path_join("manifest.json"),FileAccess.WRITE)
	if report==null:
		failures+=1
	else:
		report.store_string(JSON.stringify({"godot":Engine.get_version_info(),"captures":records,"failures":failures},"  "))
		report.close()
	screen.press_action("pause")
	await create_timer(0.15).timeout
	viewport.queue_free()
	await create_timer(0.15).timeout
	print("M3 real screen captures: %d images, %d failures" % [records.size(),failures])
	quit(0 if failures==0 and records.size()==128 else 1)
