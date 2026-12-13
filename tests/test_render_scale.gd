extends SceneTree
const Scale = preload("res://src/rendering/render_scale.gd")
const Model = preload("res://src/model.gd")
const View = preload("res://src/rendering/view_projection.gd")
var failures := 0

func check(ok: bool, name: String) -> void:
	if not ok:
		failures += 1
		push_error(name)

func _initialize() -> void:
	check(Scale.LOGICAL_SIZE.x == Model.W, "reference width matches world width")
	check(Scale.PIXELS_PER_UNIT == Vector2(9, 6), "P02 field mapping")
	check(Scale.FIELD_SIZE + Vector2(0, Scale.HUD_SIZE.y) == Scale.PANEL, "field plus HUD")
	check(Scale.logical_to_panel(Vector2(160,160)) == Scale.FIELD_SIZE, "full logical extent")
	check(Scale.logical_size_to_panel(Vector2(7,13)) == Vector2(63,78), "player example")
	check(Scale.logical_size_to_panel(Vector2(1,8)) == Vector2(9,48), "reference projectile example")
	check(Scale.logical_size_to_panel(Vector2(32,0)) == Vector2(288,0), "bridge passage")
	var point := Vector2(17.25, 120.5)
	check(Scale.panel_to_logical(Scale.logical_to_panel(point)).is_equal_approx(point), "roundtrip")
	check(Scale.logical_to_legacy(Vector2(80,141)) == Vector2(480,423), "legacy player anchor")
	check(Scale.game_rect(false) == Rect2(288,0,1440,1080), "P02 default")
	check(Scale.game_rect(true) == Rect2(192,0,1440,1080), "P02 mirrored")
	var m: Model = Model.new()
	m.reset()
	check(Scale.world(m.distance, m.x, m.distance) == Vector2(480,445.5), "production world projection")
	# Exact checkpoint formulas, not approximate equality: fractional points
	# expose premature Vector2 rounding at the rendering boundary.
	for px in [0.463, 0.503, 0.622, 0.747, 35.1234567, 80.0, 118.7654321, 159.99]:
		for y in [-2.1234567, 0.0, 47.7654321, 141.0, 160.0]:
			var expected_world := Vector2(120,0) + Vector2(px * 720.0 / 160.0, y * 480.0 / 160.0)
			var expected_terrain := Vector2(120.0 + px * 4.5, y * 3.0)
			check(Scale.project_world_position(px,y) == expected_world, "exact world arithmetic")
			check(Scale.terrain_point(px,y) == expected_terrain, "exact terrain arithmetic")
			check(Scale.terrain_island_rect(px,y) == Rect2(480.0-px*2.25,y*3.0,px*4.5,6.0), "exact island arithmetic")
	check(Scale.NATIVE_CAPTURE == Vector2i(160,210), "raw capture size")
	check(Scale.NATIVE_VISIBLE_FIELD == Rect2i(8,2,152,161), "observed colored aperture")
	check(Scale.NATIVE_VISIBLE_HUD == Rect2i(8,164,152,37), "observed HUD aperture")
	check(Vector2(Scale.NATIVE_FIELD.size) == Scale.LOGICAL_SIZE, "reference and logical extents")
	check(Scale.reference_to_panel(Vector2(0,3)) == Vector2.ZERO, "registration origin")
	check(Scale.reference_to_panel(Vector2(160,163)) == Scale.FIELD_SIZE, "registration extent")
	check(Scale.reference_size_to_panel(Vector2(7,13)) == Vector2(63,78), "straight player")
	check(Scale.reference_size_to_panel(Vector2(5,14)) == Vector2(45,84), "banked player")
	check(Scale.reference_size_to_panel(Vector2(16,8)) == Vector2(144,48), "boat")
	check(Scale.reference_size_to_panel(Vector2(8,10)) == Vector2(72,60), "helicopter")
	check(Scale.reference_size_to_panel(Vector2(8,6)) == Vector2(72,36), "enemy jet")
	check(Scale.reference_size_to_panel(Vector2(7,24)) == Vector2(63,144), "fuel")
	check(Scale.reference_size_to_panel(Vector2(16,19)) == Vector2(144,114), "house/tree group")
	check(Scale.reference_size_to_panel(Vector2(1,8)) == Vector2(9,48), "projectile")
	check(Scale.reference_size_to_panel(Vector2(32,13)) == Vector2(288,78), "bridge source nominal")
	check(is_equal_approx(Scale.device_factor(Vector2(1280,720)), 2.0/3.0), "720p uniform scale")
	check(is_equal_approx(Scale.device_factor(Vector2(2400,1080)), 1.0), "wide display uniform scale")
	check(is_equal_approx(Scale.device_factor(Vector2(2560,1440)), 4.0/3.0), "1440p uniform scale")
	# The camera can shift every projected entity without affecting world-space rules.
	var lower_anchor := 148.5
	check(View.screen_y(100.0,100.0,lower_anchor) == lower_anchor, "lower player anchor")
	check(View.screen_y(100.0,130.0,lower_anchor) - View.screen_y(100.0,130.0,141.0) == 7.5, "obstacle shifts with camera")
	check(View.world_z(100.0,0.0,lower_anchor) - View.world_z(100.0,0.0,141.0) == 7.5, "additional forward visibility")
	check(View.world_z(100.0,View.screen_y(100.0,135.0,lower_anchor),lower_anchor) == 135.0, "projection inverse")
	check(Scale.world(m.distance,m.x,m.distance,lower_anchor).y - Scale.world(m.distance,m.x,m.distance,141.0).y == 22.5, "legacy camera shift")
	check(Model.PROJECTILE_MAX_AHEAD == 147.0 and Model.BUFFER_FORWARD == 224.0, "world budgets independent of camera")
	print("M2 render scale failures: %d" % failures)
	quit(0 if failures == 0 else 1)
