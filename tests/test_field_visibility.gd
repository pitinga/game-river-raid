extends SceneTree
## Real GL tests of production composition, not duplicated renderer shapes.
const Model = preload("res://src/model.gd")
const Screen = preload("res://src/screen.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const BASELINE := 141.0
const LOWER := 148.5
const X := 1008
const FIELD := Rect2i(288,0,1440,960)
# Legacy center positions deliberately cross the field boundary while the art remains visible.
const CASES := [
	{"kind":"boat","top":-8.0,"bottom":488.0,"colors":["#bce0de"]},
	{"kind":"heli","top":-7.0,"bottom":487.0,"colors":["#d4b868"]},
	{"kind":"jet","top":-8.0,"bottom":488.0,"colors":["#ef8f65"]},
	{"kind":"fuel","top":-20.0,"bottom":500.0,"colors":["#b34b37"]},
	{"kind":"house","top":-5.0,"bottom":500.0,"colors":["#b39b69","#7b5044"]},
	{"kind":"bridge","top":-6.0,"bottom":486.0,"colors":["#b8a88c"]},
	{"kind":"projectile","top":-4.0,"bottom":484.0,"colors":["#ffffff"]}
]
var failures := 0
var viewport: SubViewport
var screen: Screen
var model: Model

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("VISIBILITY FAIL: " + label)

func setup_object(kind: String, z: float) -> void:
	model.blocks.clear()
	model.destroyed.clear()
	model.shot_live = kind == "projectile"
	if model.shot_live:
		model.shot = Vector2(80.0,z)
	else:
		model.blocks[0] = {"id":0,"kind":kind,"z":z,"x":80.0,"side":1.0,"phase":0.0,"level":1}

func capture(anchor: float) -> Image:
	screen.player_screen_y = anchor
	screen.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	assert(image != null and not image.is_empty() and image.get_size() == Vector2i(Scale.CANVAS))
	return image

func color_mask(image: Image, area: Rect2i, colors: Array) -> PackedByteArray:
	var palette: Array[Color] = []
	for value in colors:
		palette.append(Color(str(value)))
	var mask := PackedByteArray()
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var c := image.get_pixel(x,y)
			var found := false
			for target in palette:
				if c.r8 == target.r8 and c.g8 == target.g8 and c.b8 == target.b8:
					found = true
					break
			mask.append(1 if found else 0)
	return mask

func compare_fuel_body(a: PackedByteArray, b: PackedByteArray) -> bool:
	# Both masks are 160x120, centered on the same translated rectangle.
	# The F glyph is rasterized by the font engine at a different legacy
	# subpixel phase (22.5 units). Its anti-aliased pixels are not body geometry.
	# Exclude only the bounded label interior; retain exact equality elsewhere.
	const LABEL_REGION := Rect2i(60,24,44,60)
	var differing := 0
	var outside_label := 0
	var bounds := Rect2i()
	for i in range(a.size()):
		if a[i] == b[i]:
			continue
		var pixel := Vector2i(i % 160, floori(float(i)/160.0))
		var rect := Rect2i(pixel,Vector2i.ONE)
		bounds = rect if differing == 0 else bounds.merge(rect)
		differing += 1
		if not LABEL_REGION.has_point(pixel):
			outside_label += 1
	print("FUEL mask differences=%d outside_label=%d bounds=%s" % [differing,outside_label,str(bounds)])
	# Check the four body edges independently, with fixed 63x108 geometry
	# observed as a contiguous red span (raster boundary may choose either side).
	var top := 0
	var bottom := 0
	var left := 0
	var right := 0
	for x in range(49,111):
		top += int(a[8*160+x])
		bottom += int(a[111*160+x])
	for y in range(8,112):
		left += int(a[y*160+50])
		right += int(a[y*160+109])
	return a.count(1)>0 and b.count(1)>0 and outside_label==0 and top==62 and bottom==62 and left==104 and right==104

func edge_case(kind: String, anchor: float, legacy_y: float, colors: Array, expected: bool, label: String) -> void:
	setup_object(kind,model.distance+anchor-legacy_y/3.0)
	var image := await capture(anchor)
	var area := Rect2i(X-80,0 if legacy_y < 0.0 else 896,160,64)
	var count := color_mask(image,area,colors).count(1)
	check((count > 0) == expected,"%s %s anchor=%.1f" % [kind,label,anchor])

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	viewport = SubViewport.new()
	viewport.size = Vector2i(Scale.CANVAS)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	screen = Screen.new()
	viewport.add_child(screen)
	model = Model.new()
	model.reset(1982)
	model.distance = 470.0
	screen.attach_external_model(model)
	var edges := 0
	var pairs := 0
	for spec in CASES:
		var kind: String = spec.kind
		var colors: Array = spec.colors
		for anchor in [BASELINE,LOWER]:
			await edge_case(kind,anchor,float(spec.top),colors,true,"top partial")
			await edge_case(kind,anchor,float(spec.bottom),colors,true,"bottom partial")
			await edge_case(kind,anchor,-40.0,colors,false,"top outside")
			await edge_case(kind,anchor,520.0,colors,false,"bottom outside")
			edges += 4
		# Same world object; 7.5 logical units must translate the actual mask 45 pixels.
		setup_object(kind,model.distance+BASELINE-70.0)
		var a := await capture(BASELINE)
		var b := await capture(LOWER)
		var ma := color_mask(a,Rect2i(X-80,360,160,120),colors)
		var mb := color_mask(b,Rect2i(X-80,405,160,120),colors)
		if kind == "fuel":
			check(compare_fuel_body(ma,mb),"fuel projected body translation (glyph interior excluded)")
		else:
			check(ma.count(1)>0 and ma==mb,kind+" projected mask translation")
		pairs += 1
	# Terrain only: compare a narrow bridge corridor and a wider row at the same world z.
	model.blocks.clear()
	model.shot_live = false
	var terrain_a := await capture(BASELINE)
	var terrain_b := await capture(LOWER)
	var narrow_a := color_mask(terrain_a,Rect2i(FIELD.position.x,690,FIELD.size.x,1),["#245d98"]).count(1)
	var narrow_b := color_mask(terrain_b,Rect2i(FIELD.position.x,735,FIELD.size.x,1),["#245d98"]).count(1)
	var wide_a := color_mask(terrain_a,Rect2i(FIELD.position.x,402,FIELD.size.x,1),["#245d98"]).count(1)
	var wide_b := color_mask(terrain_b,Rect2i(FIELD.position.x,447,FIELD.size.x,1),["#245d98"]).count(1)
	# Shore stroke reduces solid water width; terrain is sampled every two logical rows.
	check(absi(narrow_a-288)<=12 and absi(narrow_b-288)<=12 and absi(narrow_a-narrow_b)<=4,"terrain narrow corridor")
	var expected_wide := roundi(model.lane_width(544.0)*9.0)
	check(absi(wide_a-expected_wide)<=18 and absi(wide_b-expected_wide)<=18 and wide_a>narrow_a and wide_b>narrow_b,"terrain wider corridor")
	check(model.distance==470.0 and model.tick==0 and model.lives==3 and model.score==0,"capture leaves world unchanged")
	print("M2 field visibility: %d edge cases, %d entity pairs, 2 terrain rows, %d failures" % [edges,pairs,failures])
	quit(0 if failures==0 else 1)
