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
	check(s.direction_center() == Vector2(147,570), "measured neutral center")
	check(s.fire_center() == Vector2(1820,570), "measured fire rim center")
	check(s.action_at(Vector2(1820,640)) == "fire", "fire edge")
	check(s.action_at(Vector2(1820,641)) == "", "outside fire")
	check(s.action_at(Vector2(1889,570)) == "fire", "fire horizontal edge")
	check(s.action_at(Vector2(1890,570)) == "", "outside fire horizontal edge")
	check(s.action_at(Vector2(145,434)) == "direction:up", "disc upper rim")
	check(s.action_at(Vector2(145,433)) == "", "outside disc rim")
	check(s.action_at(Vector2(13,568)) == "direction:left", "disc left rim")
	check(s.action_at(Vector2(12,568)) == "", "outside disc left rim")
	check(s.action_at(Vector2(1765,101)) == "swap", "measured swap")
	check(s.action_at(Vector2(1824,101)) == "pause", "measured pause")
	check(s.action_at(Vector2(1883,101)) == "reset", "measured reset")
	check(s.action_at(Vector2(1794,101)) == "", "gap between auxiliary buttons")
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
	check(s.fire_center() == Vector2(92,570), "mirrored measured fire")
	check(s.direction_center() == Vector2(1779,570), "mirrored measured neutral")
	check(s.action_at(Vector2(37,101)) == "swap", "mirrored swap")
	check(s.action_at(Vector2(96,101)) == "pause", "mirrored pause")
	check(s.action_at(Vector2(155,101)) == "reset", "mirrored reset")
	check(s.action_at(Vector2(1777,434)) == "direction:up", "mirrored disc rim")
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
