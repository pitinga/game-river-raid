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
# Include every ink color: a clipped nose, tail or bridge center can contain no body color.
const CASES := [
	{"kind":"boat","top":-4.0,"bottom":484.0,"colors":["#000000","#a33915","#54a0c5"]},
	{"kind":"heli","top":-1.0,"bottom":481.0,"colors":["#d2a44a","#004030","#000094"]},
	{"kind":"jet","top":-1.0,"bottom":481.0,"colors":["#7580f0","#75b5ef","#75cceb"]},
	{"kind":"fuel","top":-20.0,"bottom":500.0,"colors":["#d65c5c","#d6d6d6"]},
	{"kind":"house","top":-5.0,"bottom":500.0,"colors":["#000000","#d6d6d6","#9ed065","#484800"]},
	{"kind":"bridge","top":-6.0,"bottom":486.0,"colors":["#aaaaaa","#6f6f6f","#86861d","#69690f","#bbbb35","#7c2c00","#e8e84a"]},
	{"kind":"projectile","top":-4.0,"bottom":484.0,"colors":["#e8e84a"]}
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
	model.x = 40.0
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
		var ma := color_mask(a,Rect2i(X-80,336,160,168),colors)
		var mb := color_mask(b,Rect2i(X-80,381,160,168),colors)
		check(ma.count(1)>0 and ma==mb,kind+" projected mask translation")
		pairs += 1
	# Terrain only: compare a narrow bridge corridor and a wider row at the same world z.
	model.blocks.clear()
	model.shot_live = false
	var terrain_a := await capture(BASELINE)
	var terrain_b := await capture(LOWER)
	var narrow_a := color_mask(terrain_a,Rect2i(FIELD.position.x,690,FIELD.size.x,1),["#2d32b8"]).count(1)
	var narrow_b := color_mask(terrain_b,Rect2i(FIELD.position.x,735,FIELD.size.x,1),["#2d32b8"]).count(1)
	var wide_a := color_mask(terrain_a,Rect2i(FIELD.position.x,402,FIELD.size.x,1),["#2d32b8"]).count(1)
	var wide_b := color_mask(terrain_b,Rect2i(FIELD.position.x,447,FIELD.size.x,1),["#2d32b8"]).count(1)
	# Native horizontal steps are 4 units per bank; world-aligned paired rows.
	check(narrow_a==288 and narrow_b==288,"terrain narrow corridor")
	var exact_width := model.lane_width(543.0)
	var expected_wide := roundi(exact_width/8.0)*72
	check(wide_a==expected_wide and wide_b==expected_wide and wide_a>narrow_a and wide_b>narrow_b,"terrain wider corridor")
	check(absf(float(expected_wide)/9.0-exact_width)<=4.0,"visual quantization bounded")
	check(model.distance==470.0 and model.tick==0 and model.lives==3 and model.score==0,"capture leaves world unchanged")
	print("M2 field visibility: %d edge cases, %d entity pairs, 2 terrain rows, %d failures" % [edges,pairs,failures])
	quit(0 if failures==0 else 1)
