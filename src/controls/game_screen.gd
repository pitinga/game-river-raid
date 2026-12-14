extends Node2D
const Controls = preload("res://src/controls/control_layout.gd")
const ControlsRenderer = preload("res://src/controls/controls_renderer.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const CANVAS := Scale.CANVAS
var fingers: Dictionary = {}
var mouse_action: String = ""
var swapped := false
var scale_factor: float = 1.0
var offset := Vector2.ZERO
var font: Font = ThemeDB.fallback_font

func _ready() -> void:
	reset_game()
	set_process_input(true)
	get_viewport().size_changed.connect(_layout)
	_layout()

func _layout() -> void:
	var size := get_viewport_rect().size
	scale_factor = Scale.device_factor(size)
	offset = (size - CANVAS * scale_factor) * 0.5
	clear_inputs()
	queue_redraw()

func clear_inputs() -> void:
	fingers.clear()
	mouse_action = ""

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		clear_inputs()

func game_rect() -> Rect2:
	return Scale.game_rect(swapped)

func direction_offset() -> Vector2:
	return Controls.direction_offset(swapped)

func fire_offset() -> Vector2:
	return Controls.fire_offset(swapped)

func direction_center() -> Vector2:
	return Controls.direction_center(swapped)

func fire_center() -> Vector2:
	return Controls.fire_center(swapped)

func aux_center(i: int) -> Vector2:
	return Controls.aux_center(i, swapped)

func direction_at(p: Vector2) -> String:
	return Controls.direction_at(p, swapped)

func action_at(pos: Vector2) -> String:
	return Controls.action_at((pos - offset) / scale_factor, swapped)

func press_action(action: String) -> void:
	if action == "swap":
		swapped = not swapped
		clear_inputs()
	elif action == "reset":
		reset_game()
		clear_inputs()
	elif game_ended() and action != "":
		reset_game()
	elif action == "pause":
		toggle_pause()

func drag_action(previous: String, pos: Vector2) -> String:
	if previous.begins_with("direction"):
		return direction_at((pos - offset) / scale_factor)
	if previous == "fire":
		return "fire"
	return previous

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			var a := action_at(event.position)
			press_action(a)
			if a.begins_with("direction") or a == "fire":
				fingers[event.index] = a
		else:
			fingers.erase(event.index)
	elif event is InputEventScreenDrag:
		if fingers.has(event.index):
			fingers[event.index] = drag_action(str(fingers[event.index]), event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		mouse_action = action_at(event.position) if event.pressed else ""
		if event.pressed:
			press_action(mouse_action)
	elif event is InputEventMouseMotion and mouse_action != "":
		mouse_action = drag_action(mouse_action, event.position)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_P:
			press_action("pause")
		elif game_ended() and event.keycode == KEY_ENTER:
			reset_game()

func active(action: String) -> bool:
	if mouse_action.contains(action):
		return true
	for a in fingers.values():
		if str(a).contains(action):
			return true
	return false

func _physics_process(_dt: float) -> void:
	var steer := int(active("right") or Input.is_key_pressed(KEY_RIGHT)) - int(active("left") or Input.is_key_pressed(KEY_LEFT))
	var throttle := int(active("up") or Input.is_key_pressed(KEY_UP)) - int(active("down") or Input.is_key_pressed(KEY_DOWN))
	step_game(steer, throttle, active("fire") or Input.is_key_pressed(KEY_SPACE))
	queue_redraw()

func _draw() -> void:
	draw_set_transform(offset, 0.0, Vector2.ONE * scale_factor)
	draw_rect(Rect2(Vector2.ZERO, CANVAS), Color("#202124"))
	var pressed_directions: Array[bool] = []
	for action in Controls.DIRECTION_ACTIONS:
		pressed_directions.append(active(action))
	ControlsRenderer.draw(self, swapped, active("fire"), pressed_directions)
	# Both presentations use the approved P02 field/HUD transform.
	draw_set_transform(offset + (game_rect().position - Scale.LEGACY_ORIGIN * Scale.LEGACY_FACTOR) * scale_factor, 0.0, Vector2.ONE * scale_factor * Scale.LEGACY_FACTOR)
	draw_game()

## The shell owns controls, device layout and dispatch, not game state.
func reset_game() -> void:
	assert(false,"screen must implement reset_game")

func game_ended() -> bool:
	return false

func toggle_pause() -> void:
	assert(false,"screen must implement toggle_pause")

func step_game(_steer: int, _throttle: int, _fire: bool) -> void:
	assert(false,"screen must implement step_game")

func draw_game() -> void:
	assert(false,"screen must implement draw_game")
