extends Node2D
const Model = preload("res://src/model.gd")
const View = preload("res://src/rendering/view_projection.gd")
const Controls = preload("res://src/controls/control_layout.gd")
const ControlsRenderer = preload("res://src/controls/controls_renderer.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const GameRenderer = preload("res://src/rendering/game_renderer.gd")
const CANVAS := Scale.CANVAS
var m: Model = Model.new()
var fingers: Dictionary = {}
var mouse_action: String = ""
var swapped := false
var scale_factor: float = 1.0
var offset := Vector2.ZERO
var player_screen_y: float = View.PLAYER_SCREEN_Y
var font: Font = ThemeDB.fallback_font

func _ready() -> void:
	m.reset()
	set_process_input(true)
	get_viewport().size_changed.connect(_layout)
	_layout()

func _layout() -> void:
	var size := get_viewport_rect().size
	scale_factor = Scale.device_factor(size)
	offset = (size - CANVAS * scale_factor) * 0.5
	clear_inputs()
	queue_redraw()

## Explicit post-ready binding for offline replay/capture. The caller owns the model clock.
func attach_external_model(external_model: Model) -> void:
	assert(is_node_ready())
	assert(external_model != null)
	set_physics_process(false)
	set_process_input(false)
	m = external_model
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
		m.reset()
		clear_inputs()
	elif m.ended and action != "":
		m.reset()
	elif action == "pause":
		m.paused = not m.paused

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
		elif m.ended and event.keycode == KEY_ENTER:
			m.reset()

func active(action: String) -> bool:
	if mouse_action.contains(action):
		return true
	for a in fingers.values():
		if str(a).contains(action):
			return true
	return false

func _physics_process(_dt: float) -> void:
	var steer := float(int(active("right") or Input.is_key_pressed(KEY_RIGHT)) - int(active("left") or Input.is_key_pressed(KEY_LEFT)))
	var throttle := float(int(active("up") or Input.is_key_pressed(KEY_UP)) - int(active("down") or Input.is_key_pressed(KEY_DOWN)))
	m.step(steer, throttle, active("fire") or Input.is_key_pressed(KEY_SPACE))
	queue_redraw()

func _draw() -> void:
	draw_set_transform(offset, 0.0, Vector2.ONE * scale_factor)
	draw_rect(Rect2(Vector2.ZERO, CANVAS), Color("#202124"))
	var pressed_directions: Array[bool] = []
	for action in Controls.DIRECTION_ACTIONS:
		pressed_directions.append(active(action))
	ControlsRenderer.draw(self, swapped, active("fire"), pressed_directions)
	# Preserve the entire legacy game/HUD artwork and its relative positions.
	draw_set_transform(offset + (game_rect().position - Scale.LEGACY_ORIGIN * Scale.LEGACY_FACTOR) * scale_factor, 0.0, Vector2.ONE * scale_factor * Scale.LEGACY_FACTOR)
	draw_game()

func draw_game() -> void:
	GameRenderer.draw(self, m, font, player_screen_y)
