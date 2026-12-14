extends "res://src/controls/game_screen.gd"
## Adaptive presentation shell only; old P02 screen remains isolated for M1 QA.
const Adaptive = preload("res://src/controls/adaptive_layout.gd")
const AdaptiveRenderer = preload("res://src/controls/adaptive_renderer.gd")
var adaptive := Adaptive.new()
var reset_pending := false
var was_paused := false

func _layout() -> void:
	var safe := Rect2(Vector2.ZERO,get_viewport_rect().size)
	# SubViewport captures use their own full area; Android root uses actual safe area.
	if OS.has_feature("android") and get_viewport() == get_tree().root:
		var physical := DisplayServer.get_display_safe_area()
		if physical.has_area():
			var candidate := get_viewport().get_screen_transform().affine_inverse() * Rect2(physical)
			var usable := safe.intersection(candidate)
			if usable.has_area():
				safe = usable
	if not safe.has_area():
		return
	adaptive.configure(safe)
	scale_factor = adaptive.factor
	offset = adaptive.offset
	clear_inputs()
	queue_redraw()

func game_rect() -> Rect2:
	return adaptive.game_rect(swapped)

func direction_offset() -> Vector2:
	return adaptive.direction_center(swapped)-Controls.DIRECTION_NEUTRAL

func fire_offset() -> Vector2:
	return adaptive.fire_center(swapped)-Controls.FIRE_CENTER

func direction_center() -> Vector2:
	return adaptive.direction_center(swapped)

func fire_center() -> Vector2:
	return adaptive.fire_center(swapped)

func aux_center(i: int) -> Vector2:
	return adaptive.aux_center(i,swapped)

func direction_at(p: Vector2) -> String:
	# Preserve M2's digital direction contract; relative anchor is next M3 phase.
	return Controls.direction_at(Controls.DIRECTION_NEUTRAL+(p-direction_center())/adaptive.direction_scale(swapped),false)

func action_at(pos: Vector2) -> String:
	var p := (pos-offset)/scale_factor
	if reset_pending:
		if adaptive.cancel_rect(swapped).has_point(p):
			return "cancel_reset"
		if adaptive.confirm_rect(swapped).has_point(p):
			return "confirm_reset"
		return ""
	if Controls.ellipse_contains(p,direction_center(),Controls.DIRECTION_RIM_RADII*adaptive.direction_scale(swapped)):
		return direction_at(p)
	if Controls.ellipse_contains(p,fire_center(),Controls.FIRE_RADII):
		return "fire"
	for i in range(Adaptive.AUX_ACTIONS.size()):
		if adaptive.aux_rect(i,swapped).has_point(p):
			return Adaptive.AUX_ACTIONS[i]
	return ""

func is_game_paused() -> bool:
	return false

func press_action(action: String) -> void:
	if reset_pending:
		if action == "cancel_reset":
			reset_pending=false
			clear_inputs()
			if not was_paused:
				toggle_pause()
		elif action == "confirm_reset":
			reset_pending=false
			clear_inputs()
			reset_game()
		queue_redraw()
		return
	if action == "style" or action == "cancel_reset" or action == "confirm_reset":
		return
	if action == "reset":
		was_paused=is_game_paused()
		reset_pending=true
		clear_inputs()
		if not was_paused:
			toggle_pause()
		queue_redraw()
		return
	super.press_action(action)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if not reset_pending:
		super._input(event)
		return
	if event is InputEventScreenTouch and event.pressed and not event.canceled:
		press_action(action_at(event.position))
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		press_action(action_at(event.position))
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			press_action("cancel_reset")
		elif event.keycode == KEY_ENTER:
			press_action("confirm_reset")

func _draw() -> void:
	draw_set_transform(offset,0,Vector2.ONE*scale_factor)
	var pressed: Array[bool] = []
	for action in Controls.DIRECTION_ACTIONS:
		pressed.append(active(action))
	AdaptiveRenderer.draw(self,adaptive,swapped,active("fire"),pressed,is_game_paused(),font)
	draw_set_transform(offset+(game_rect().position-Scale.LEGACY_ORIGIN*Scale.LEGACY_FACTOR)*scale_factor,0,Vector2.ONE*scale_factor*Scale.LEGACY_FACTOR)
	draw_game()
	if reset_pending:
		draw_set_transform(offset,0,Vector2.ONE*scale_factor)
		AdaptiveRenderer.draw_reset(self,adaptive,swapped,font)
