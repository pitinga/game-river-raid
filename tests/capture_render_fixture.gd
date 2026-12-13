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
					if name in ["player","player_left","player_right","player_fragments"]:
						var color := image.get_pixel(x,y)
						if color.r8 != 232 or color.g8 != 232 or color.b8 != 74:
							wrong_player_color += 1
		if (not found and name not in ["player_absent","overlay_end"]) or (not name.begins_with("composite") and count == image.get_width()*image.get_height()):
			push_error("Fixture missing foreground or background: " + name)
			quit(1)
			return
		if name == "player":
			var center := Vector2(bounds.position)+Vector2(bounds.size)*0.5
			if bounds.size != Vector2i(63,78) or absf(center.x-720.0)>0.5 or center.y!=480.0 or count!=2430 or wrong_player_color!=0:
				push_error("V01 straight player contract FAIL: bounds=%s pixels=%d wrong_color=%d" % [str(bounds),count,wrong_player_color])
				quit(1)
				return
			# Own geometric design contract: stepped wings, separated tips and
			# a tapered tail. Measure full raster rows, not just total area.
			var expected_widths := [1,1,1,3,5,7,7,5,3,1,3,5,3]
			for row in range(13):
				var occupied := 0
				for y in range(bounds.position.y+row*6,bounds.position.y+(row+1)*6):
					for x in range(bounds.position.x,bounds.end.x):
						var c := image.get_pixel(x,y)
						if c.r8==232 and c.g8==232 and c.b8==74:
							occupied += 1
				if occupied!=expected_widths[row]*54:
					push_error("V01 straight player contract FAIL: row %d occupancy %d expected %d" % [row,occupied,expected_widths[row]*54])
					quit(1)
					return
			# At the swept trailing wing, a gap must separate each wing from
			# the central fuselage; no solid horizontal rectangle is accepted.
			for column in [2,4]:
				var sample := image.get_pixel(bounds.position.x+column*9+4,bounds.position.y+7*6+3)
				if not sample.is_equal_approx(bg):
					push_error("V01 straight player contract FAIL: trailing wing gap")
					quit(1)
					return
			# Verify the three separated tail tips across the entire final band.
			for y in range(bounds.end.y-6,bounds.end.y):
				for x in range(bounds.position.x,bounds.end.x):
					var column := floori(float(x-bounds.position.x)/9.0)
					var expected_ink := column in [1,3,5]
					var c := image.get_pixel(x,y)
					var ink := c.r8==232 and c.g8==232 and c.b8==74
					if ink!=expected_ink:
						push_error("V01 straight player contract FAIL: tail tip spacing")
						quit(1)
						return
			print("V01 straight player contract PASS: 63x78, 2430 pixels, RGB 232/232/74")
		if name in ["player_left","player_right"]:
			var center_x := float(bounds.position.x)+float(bounds.size.x)*0.5
			if bounds.size!=Vector2i(45,84) or absf(center_x-720.0)>0.5 or bounds.position.y!=441 or count!=1998 or wrong_player_color!=0:
				push_error("V01B banked fixture FAIL: %s bounds=%s pixels=%d wrong_color=%d" % [name,str(bounds),count,wrong_player_color])
				quit(1)
				return
			print("V01B banked fixture PASS: %s 45x84, 1998 pixels" % name)
		if name == "player_fragments":
			var center_x := float(bounds.position.x)+float(bounds.size.x)*0.5
			if bounds.size != Vector2i(63,66) or absf(center_x-720.0)>0.5 or bounds.position.y!=453 or count!=648 or wrong_player_color!=0:
				push_error("V02 fragments fixture FAIL: bounds=%s pixels=%d wrong_color=%d" % [str(bounds),count,wrong_player_color])
				quit(1)
				return
			print("V02 fragments fixture PASS: 63x66, 648 pixels")
		if name == "overlay_end" and found:
			push_error("M204 terminal overlay must be absent")
			quit(1)
			return
		if name == "player_absent":
			if found or count!=0:
				push_error("V02 absent fixture FAIL: visible pixels")
				quit(1)
				return
			print("V02 absent fixture PASS: zero pixels")
		var dimensions := {"boat":Vector2i(144,48),"boat_reflected":Vector2i(144,48),"helicopter":Vector2i(72,60),"helicopter_reflected":Vector2i(72,60),"helicopter_phase1":Vector2i(72,60),"helicopter_phase1_reflected":Vector2i(72,60),"enemy_jet":Vector2i(72,36),"enemy_jet_reflected":Vector2i(72,36),"fuel":Vector2i(63,144),"house":Vector2i(144,114),"projectile":Vector2i(9,48),"bridge_intact":Vector2i(1440,156),"bridge_open":Vector2i(1440,156),"blast_early":Vector2i(144,72),"blast_late":Vector2i(108,48)}
		if dimensions.has(name) and bounds.size!=dimensions[name]:
			push_error("M204 dimension FAIL: %s %s expected %s" % [name,str(bounds.size),str(dimensions[name])])
			quit(1)
			return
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
