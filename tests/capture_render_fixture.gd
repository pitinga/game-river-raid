extends SceneTree
const Fixture = preload("res://tests/render_fixture.gd")
const Scale = preload("res://src/rendering/render_scale.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if not args.is_empty() else "user://render-fixtures"
	var cases: Array = Fixture.CASES.duplicate()
	if args.size() > 1:
		if args[1] not in cases:
			push_error("Unknown fixture: " + args[1])
			quit(1)
			return
		cases = [args[1]]
	if DisplayServer.get_name() == "headless":
		push_error("Fixture capture requires a real rendering backend")
		quit(1)
		return
	var err := DirAccess.make_dir_recursive_absolute(out)
	if err != OK:
		push_error("Cannot create fixture output directory")
		quit(1)
		return
	var viewport := SubViewport.new()
	viewport.size = Vector2i(Scale.PANEL)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var fixture := Fixture.new()
	viewport.add_child(fixture)
	var report: Array[Dictionary] = []
	for name in cases:
		fixture.select_case(name)
		await process_frame
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var image := viewport.get_texture().get_image()
		if image == null or image.is_empty() or image.get_size() != Vector2i(Scale.PANEL):
			push_error("Invalid fixture image: " + name)
			quit(1)
			return
		var bounds := Rect2i()
		var found := false
		var bg := Color("#101820")
		var count := 0
		var wrong_player_color := 0
		for y in range(image.get_height()):
			for x in range(image.get_width()):
				if not image.get_pixel(x,y).is_equal_approx(bg):
					var rect := Rect2i(x,y,1,1)
					bounds = bounds.merge(rect) if found else rect
					found = true
					count += 1
					if name == "player":
						var color := image.get_pixel(x,y)
						if color.r8 != 232 or color.g8 != 232 or color.b8 != 74:
							wrong_player_color += 1
		if not found or (name != "composite" and count == image.get_width()*image.get_height()):
			push_error("Fixture missing foreground or background: " + name)
			quit(1)
			return
		if name == "player":
			var center := Vector2(bounds.position)+Vector2(bounds.size)*0.5
			if bounds.size != Vector2i(63,78) or absf(center.x-720.0)>0.5 or center.y!=480.0 or count!=2430 or wrong_player_color!=0:
				push_error("V01 straight player contract FAIL: bounds=%s pixels=%d wrong_color=%d" % [str(bounds),count,wrong_player_color])
				quit(1)
				return
			print("V01 straight player contract PASS: 63x78, 2430 pixels, RGB 232/232/74")
		if image.save_png(out.path_join(name+".png")) != OK:
			push_error("Cannot save fixture: " + name)
			quit(1)
			return
		report.append({"case":name,"panel":[image.get_width(),image.get_height()],"bbox":[bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y],"foreground_pixels":count})
	var file := FileAccess.open(out.path_join("report.json"),FileAccess.WRITE)
	if file == null:
		push_error("Cannot save fixture report")
		quit(1)
		return
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	print("M2 render fixtures: %d" % report.size())
	quit(0)
