extends SceneTree
const Scale = preload("res://src/rendering/render_scale.gd")
const Model = preload("res://src/model.gd")
var failures := 0

func check(ok: bool, name: String) -> void:
	if not ok:
		failures += 1
		push_error(name)

func _initialize() -> void:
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
	check(Scale.world(m, m.x, m.distance) == Vector2(480,423), "world projection")
	print("M2 render scale failures: %d" % failures)
	quit(0 if failures == 0 else 1)
