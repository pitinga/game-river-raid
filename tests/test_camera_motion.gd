extends SceneTree
## Actual production screen at two anchors; synthetic immunity isolates motion from death.
const Model = preload("res://src/model.gd")
const Screen = preload("res://src/screen.gd")
const View = preload("res://src/rendering/view_projection.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const BASELINE := 141.0
const LOW := 148.5
const FIELDS := ["seed_value","distance","x","vx","speed","fuel","score","lives","sector","tick","next_bonus","immune","shot","shot_live","blocks","destroyed","rewarded","ended","paused"]
const SAMPLE_SPEEDS := {0:60.0,24:96.0,40:120.0,64:84.0,104:30.0,128:60.0}
var failures := 0
var viewport: SubViewport
var screen: Screen

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func state(m: Model) -> Dictionary:
	var result := {}
	for field in FIELDS:
		result[field] = m.get(field)
	return result.duplicate(true)

func _initialize() -> void:
	call_deferred("_run")

func capture(anchor: float) -> Image:
	screen.player_screen_y = anchor
	screen.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return viewport.get_texture().get_image()

func player_mask(image: Image, anchor: float) -> PackedByteArray:
	# Test provisional product art only: exact translated player-color mask.
	var center := Vector2i(1008,roundi(anchor * Scale.PIXELS_PER_UNIT.y))
	var mask := PackedByteArray()
	for y in range(center.y-42,center.y+42):
		for x in range(center.x-36,center.x+36):
			var c := image.get_pixel(x,y)
			mask.append(1 if c.r8 == 255 and c.g8 == 225 and c.b8 == 91 else 0)
	return mask

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		quit(1)
		return
	var out := args[0]
	if DirAccess.make_dir_recursive_absolute(out) != OK:
		quit(1)
		return
	viewport = SubViewport.new()
	viewport.size = Vector2i(Scale.CANVAS)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	screen = Screen.new()
	viewport.add_child(screen)
	check(screen.player_screen_y == LOW and View.PLAYER_SCREEN_Y == LOW, "production default is approved anchor")
	var model := Model.new()
	var direct := Model.new()
	model.reset(1982)
	direct.reset(1982)
	# Immunity is test-only; sample ticks are multiples of eight so the sprite is visible.
	model.immune = 100.0
	direct.immune = 100.0
	screen.attach_external_model(model)
	var samples := 0
	for tick in range(129):
		if tick > 0:
			var throttle := 1.0 if tick <= 40 else (-1.0 if tick <= 104 else 0.0)
			var before := model.distance
			model.step(0.0,throttle,true)
			direct.step(0.0,throttle,true)
			check(state(model) == state(direct), "world state at tick %d" % tick)
			var z := 200.0
			var baseline_delta := View.screen_y(model.distance,z,BASELINE) - View.screen_y(before,z,BASELINE)
			var lower_delta := View.screen_y(model.distance,z,LOW) - View.screen_y(before,z,LOW)
			check(is_equal_approx(baseline_delta,lower_delta) and is_equal_approx(baseline_delta,model.speed*Model.STEP), "scroll delta at tick %d" % tick)
		if not SAMPLE_SPEEDS.has(tick):
			continue
		check(is_equal_approx(model.speed,float(SAMPLE_SPEEDS[tick])), "expected speed at tick %d" % tick)
		var before_draw := state(model)
		var a := await capture(BASELINE)
		var b := await capture(View.PLAYER_SCREEN_Y)
		check(state(model) == before_draw and state(model) == state(direct), "render is read-only at tick %d" % tick)
		if a == null or b == null or a.is_empty() or b.is_empty() or a.get_size() != Vector2i(Scale.CANVAS) or b.get_size() != Vector2i(Scale.CANVAS):
			push_error("invalid capture")
			quit(1)
			return
		var ma := player_mask(a,BASELINE)
		var mb := player_mask(b,LOW)
		var pixels := ma.count(1)
		check(pixels > 0 and ma == mb, "player translated 45px with identical mask at tick %d" % tick)
		check(a.get_region(Rect2i(288,960,1440,120)).get_data() == b.get_region(Rect2i(288,960,1440,120)).get_data(), "HUD independent of camera")
		check(a.save_png(out.path_join("%03d-141.png" % tick)) == OK and b.save_png(out.path_join("%03d-148_5.png" % tick)) == OK, "save evidence")
		print("CAMERA tick=%d speed=%.1f player_pixels=%d" % [tick,model.speed,pixels])
		samples += 1
	check(samples == 6, "six paired captures")
	print("M2 camera motion: %d pairs, %d failures" % [samples,failures])
	quit(0 if failures == 0 else 1)
