extends SceneTree
const Screen = preload("res://src/screen.gd")
var failures := 0

func check(ok: bool, name: String) -> void:
	if not ok:
		failures += 1
		push_error(name)

func _initialize() -> void:
	var s := Screen.new()
	s.scale_factor = 1.0
	check(s.game_rect() == Rect2(288,0,1440,1080), "P02 geometry")
	check(s.direction_center() == Vector2(144,570), "reference disc position")
	check(s.fire_center() == Vector2(1822,570), "reference fire position")
	check(s.action_at(Vector2(1822,642)) == "fire", "fire edge")
	check(s.action_at(Vector2(1822,656)) == "", "outside fire")
	check(s.action_at(s.direction_center()) == "direction", "neutral")
	check(s.action_at(s.direction_center()+Vector2(80,0)) == "direction:right", "right")
	check(s.action_at(s.direction_center()+Vector2(-80,-60)) == "direction:leftup", "diagonal")
	check(s.action_at(s.fire_center()) == "fire", "fire")
	check(s.action_at(s.aux_center(0)) == "swap", "swap hit")
	check(s.action_at(s.aux_center(1)) == "pause", "pause hit")
	check(s.action_at(s.aux_center(2)) == "reset", "reset hit")
	check(s.action_at(Vector2(960,540)) == "", "game not a control")
	s.fingers[0] = "direction:leftup"
	s.fingers[1] = "fire"
	check(s.active("left") and s.active("up") and s.active("fire") and not s.active("right"), "multitouch")
	check(s.drag_action("direction", s.direction_center()+Vector2(180,0)) == "direction:right", "continuous drag")
	s.press_action("swap")
	check(s.game_rect() == Rect2(192,0,1440,1080), "mirrored geometry")
	check(s.fingers.is_empty(), "swap releases input")
	check(s.action_at(s.fire_center()) == "fire", "mirrored fire")
	s.m.reset()
	s.press_action("pause")
	check(s.m.paused, "pause")
	s.press_action("pause")
	check(not s.m.paused, "resume")
	s.press_action("reset")
	check(not s.m.paused and s.fingers.is_empty(), "reset")
	s.free()
	print("M1 controls failures: %d" % failures)
	quit(0 if failures == 0 else 1)
