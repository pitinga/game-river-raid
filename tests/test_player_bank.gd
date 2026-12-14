extends SceneTree
## Compare isolated production fixtures with real integrated steering states.
const Screen = preload("res://src/screen.gd")
const Model = preload("res://src/model.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const PLAYER_COLOR := Color8(232,232,74)
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		print("V01B FAIL: "+label)

func foreground(image: Image, region: Rect2i) -> Rect2i:
	var bounds := Rect2i()
	var found := false
	for y in range(region.position.y,region.end.y):
		for x in range(region.position.x,region.end.x):
			var c := image.get_pixel(x,y)
			if c.r8==232 and c.g8==232 and c.b8==74:
				var pixel := Rect2i(x,y,1,1)
				bounds = bounds.merge(pixel) if found else pixel
				found = true
	return bounds

func mask(image: Image, bounds: Rect2i) -> PackedByteArray:
	var data := PackedByteArray()
	for y in range(bounds.position.y,bounds.end.y):
		for x in range(bounds.position.x,bounds.end.x):
			var c := image.get_pixel(x,y)
			data.append(1 if c.r8==232 and c.g8==232 and c.b8==74 else 0)
	return data

func state(m: Model) -> Array:
	return [m.seed_value,m.tick,m.x,m.vx,m.speed,m.distance,m.fuel,m.lives,m.score,m.sector,m.immune,m.paused,m.ended,m.shot,m.shot_live,m.next_bonus,m.blocks.duplicate(true),m.destroyed.duplicate(true),m.rewarded.duplicate(true)]

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=2 or DisplayServer.get_name()=="headless":
		quit(1)
		return
	if DirAccess.make_dir_recursive_absolute(args[1])!=OK:
		quit(1)
		return
	var expected := {}
	for name in ["player","player_left","player_right"]:
		var image := Image.load_from_file(args[0].path_join(name+".png"))
		if image==null or image.is_empty():
			push_error("Missing fixture "+name)
			quit(1)
			return
		var bounds := foreground(image,Rect2i(680,435,80,100))
		expected[name] = {"size":bounds.size,"mask":mask(image,bounds)}
	var left: PackedByteArray = expected["player_left"].mask
	var right: PackedByteArray = expected["player_right"].mask
	if left.size()!=45*84 or right.size()!=45*84:
		push_error("Invalid bank fixtures")
		quit(1)
		return
	var mirrored := true
	for y in range(84):
		for x in range(45):
			if left[y*45+x]!=right[y*45+44-x]:
				mirrored = false
	check(mirrored and left!=right,"bank fixtures are distinct mirrors")
	var viewport := SubViewport.new()
	viewport.size = Vector2i(Scale.CANVAS)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var screen := Screen.new()
	viewport.add_child(screen)
	var model := Model.new()
	var direct := Model.new()
	model.reset(1982)
	direct.reset(1982)
	screen.attach_external_model(model)
	var cases := [
		["straight-start","player",0.0,0,0.0],
		["left","player_left",-1.0,8,-24.0],
		["straight-after-left","player",0.0,8,0.0],
		["right","player_right",1.0,8,24.0],
		["straight-after-right","player",0.0,8,0.0]
	]
	for item in cases:
		var name: String = item[0]
		var pose: String = item[1]
		for tick in range(int(item[3])):
			model.step(float(item[2]),0.0,false)
			direct.step(float(item[2]),0.0,false)
			check(state(model)==state(direct),"state "+name)
		check(model.vx==float(item[4]) and model.lives==3 and model.immune==0.0,"velocity/lives "+name)
		var before := state(model)
		screen.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var image := viewport.get_texture().get_image()
		if image==null or image.is_empty() or image.get_size()!=Vector2i(Scale.CANVAS):
			push_error("Invalid capture")
			quit(1)
			return
		var center_x := 288.0+model.x*9.0
		var bounds := foreground(image,Rect2i(floori(center_x)-36,845,73,100))
		var data := mask(image,bounds)
		check(bounds.size==expected[pose].size and data==expected[pose].mask,"integrated pose "+name)
		check(absf(float(bounds.position.x)+float(bounds.size.x)*0.5-center_x)<=0.5 and bounds.position.y==852,"anchor "+name)
		check(state(model)==before and state(model)==state(direct),"read-only render "+name)
		check(image.save_png(args[1].path_join(name+".png"))==OK,"save "+name)
		print("V01B capture %s vx=%.1f bounds=%s pixels=%d" % [name,model.vx,str(bounds),data.count(1)])
	print("V01B integrated: 5 poses, %d failures" % failures)
	quit(0 if failures==0 else 1)
