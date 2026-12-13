extends Node2D
const Model = preload("res://src/model.gd")
# Original approved raster; only side regions are ever rendered.
const P02_ART: Texture2D = preload("res://assets/controls/p02-reference.png")
const Scale = preload("res://src/rendering/render_scale.gd")
const GameRenderer = preload("res://src/rendering/game_renderer.gd")
const CANVAS := Scale.CANVAS
var m: Model = Model.new()
var fingers: Dictionary = {}
var mouse_action: String = ""
var swapped := false
var scale_factor: float = 1.0
var offset := Vector2.ZERO
var font: Font = ThemeDB.fallback_font

func _ready() -> void:
	m.reset()
	set_process_input(true)
	get_viewport().size_changed.connect(_layout)
	_layout()

func _layout() -> void:
	var size := get_viewport_rect().size
	scale_factor = minf(size.x / CANVAS.x, size.y / CANVAS.y)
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

# Measured from the approved 1920x1080 P02 raster, not estimated by the reviewer.
const DIRECTION_NEUTRAL := Vector2(147, 570)
const DIRECTION_RIM_CENTER := Vector2(145, 568)
const DIRECTION_RIM_RADII := Vector2(132, 134)
const FIRE_CENTER := Vector2(1820, 570)
const FIRE_RADII := Vector2(69, 70)
const AUX_CENTERS := [Vector2(1765, 101), Vector2(1824, 101), Vector2(1883, 101)]
const AUX_RADII := Vector2(25, 26)
const ARROW_CENTERS := [Vector2(233, 570), Vector2(148, 659), Vector2(60, 569), Vector2(148, 480)]

func direction_offset() -> Vector2:
	return Vector2(1632, 0) if swapped else Vector2.ZERO

func fire_offset() -> Vector2:
	return Vector2(-1728, 0) if swapped else Vector2.ZERO

func direction_center() -> Vector2:
	return DIRECTION_NEUTRAL + direction_offset()

func fire_center() -> Vector2:
	return FIRE_CENTER + fire_offset()

func aux_center(i: int) -> Vector2:
	return AUX_CENTERS[i] + fire_offset()

func ellipse_contains(p: Vector2, center: Vector2, radii: Vector2) -> bool:
	return ((p - center) / radii).length_squared() <= 1.0

func direction_at(p: Vector2) -> String:
	var delta := p - direction_center()
	if delta.length() < 24.0:
		return "direction"
	var a := ""
	if absf(delta.x) >= absf(delta.y) * 0.5:
		a += "right" if delta.x > 0 else "left"
	if absf(delta.y) >= absf(delta.x) * 0.5:
		a += "down" if delta.y > 0 else "up"
	return "direction:" + a

func action_at(pos: Vector2) -> String:
	var p := (pos - offset) / scale_factor
	if ellipse_contains(p, DIRECTION_RIM_CENTER + direction_offset(), DIRECTION_RIM_RADII):
		return direction_at(p)
	if ellipse_contains(p, fire_center(), FIRE_RADII):
		return "fire"
	for i in range(3):
		if ellipse_contains(p, aux_center(i), AUX_RADII):
			return ["swap", "pause", "reset"][i]
	return ""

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
	var dx := 1632.0 if swapped else 0.0
	var fx := 0.0 if swapped else 1728.0
	draw_texture_rect_region(P02_ART, Rect2(dx, 0, 288, 1080), Rect2(0, 0, 288, 1080))
	draw_texture_rect_region(P02_ART, Rect2(fx, 0, 192, 1080), Rect2(1728, 0, 192, 1080))
	# Remove concept-only P02 identifier with matching adjacent panel texture.
	draw_texture_rect_region(P02_ART, Rect2(dx, 1014, 110, 66), Rect2(0, 928, 110, 66))
	# Subtle pressed feedback; unpressed artwork matches the approved raster.
	if active("fire"):
		draw_circle(Vector2(1821, 571) + fire_offset(), 52, Color(0, 0, 0, 0.22), true, -1.0, true)
	for i in range(4):
		var keys := ["right", "down", "left", "up"]
		if active(keys[i]):
			draw_circle(ARROW_CENTERS[i] + direction_offset(), 18, Color(1, 1, 1, 0.13), true, -1.0, true)
	# Preserve the entire legacy game/HUD artwork and its relative positions.
	draw_set_transform(offset + (game_rect().position - Scale.LEGACY_ORIGIN * Scale.LEGACY_FACTOR) * scale_factor, 0.0, Vector2.ONE * scale_factor * Scale.LEGACY_FACTOR)
	draw_game()

func draw_game() -> void:
	GameRenderer.draw(self, m, font)
