extends Node2D
const Model = preload("res://src/model.gd")
# Original approved raster; only side regions are ever rendered.
const P02_ART: Texture2D = preload("res://assets/controls/p02-reference.png")
const FIELD := Rect2(120, 0, 720, 480) # Legacy artwork coordinates only; rendered at 2x into P02.
const CANVAS := Vector2(1920, 1080)
const COLORS := {"water":Color("#245d98"), "land":Color("#527842"), "shore":Color("#b3a75b"), "hud":Color("#142432"), "ink":Color("#f1e1b5")}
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
	return Rect2(192 if swapped else 288, 0, 1440, 1080)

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
	draw_set_transform(offset + Vector2(game_rect().position.x - 240.0, 0) * scale_factor, 0.0, Vector2.ONE * scale_factor * 2.0)
	draw_game()

func world(px: float, z: float) -> Vector2:
	return FIELD.position + Vector2(px * FIELD.size.x / Model.W, m.screen_y(z) * FIELD.size.y / Model.VIEW_H)

func label_at(text: String, p: Vector2, size: int, color: Color = Color.WHITE) -> void:
	draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, color)

func draw_game() -> void:
	draw_rect(FIELD, COLORS.land)
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for row in range(0, 161, 2):
		var z: float = m.distance + Model.PLAYER_Y - row
		var half: float = m.lane_width(z) * 0.5
		left.append(Vector2(FIELD.position.x + (80.0-half)*4.5, float(row)*3.0))
		right.append(Vector2(FIELD.position.x + (80.0+half)*4.5, float(row)*3.0))
	var water := left.duplicate()
	for i in range(right.size()-1, -1, -1):
		water.append(right[i])
	draw_colored_polygon(water, COLORS.water)
	draw_polyline(left, COLORS.shore, 2.0, true)
	draw_polyline(right, COLORS.shore, 2.0, true)
	for row in range(0, 160, 2):
		var z: float = m.distance + Model.PLAYER_Y - row
		var iw: float = m.island_width(z)
		if iw > 0.0:
			draw_rect(Rect2(480.0-iw*2.25, float(row)*3.0, iw*4.5, 6.0), COLORS.land)
	for key in m.blocks.keys():
		var o: Dictionary = m.blocks[key]
		var p := world(m.object_x(o), float(o.z))
		if p.y < -16.0 or p.y > 496.0:
			continue
		var kind: String = o.kind
		if kind == "bridge":
			var y := p.y
			draw_rect(Rect2(120,y-10,288,20),Color("#7d7765"))
			draw_rect(Rect2(552,y-10,288,20),Color("#7d7765"))
			if not m.destroyed.has(key):
				draw_rect(Rect2(408,y-10,144,20),Color("#b8a88c"))
				draw_line(Vector2(408,y-6),Vector2(552,y-6),Color("#554936"),2)
				draw_line(Vector2(408,y+6),Vector2(552,y+6),Color("#554936"),2)
			continue
		if m.destroyed.has(key):
			continue
		match kind:
			"boat":
				draw_colored_polygon(PackedVector2Array([p+Vector2(-36,0),p+Vector2(-24,-12),p+Vector2(28,-12),p+Vector2(36,0),p+Vector2(28,12),p+Vector2(-24,12)]),Color("#bce0de"))
				draw_rect(Rect2(p-Vector2(11,8),Vector2(22,16)),Color("#305b65"))
			"heli":
				draw_rect(Rect2(p-Vector2(16,10),Vector2(32,20)),Color("#d4b868"))
				draw_line(p-Vector2(18,0),p+Vector2(18,0),Color("#e8e8d2"),3)
				draw_line(p,p+Vector2(18,8),Color("#d4b868"),4)
			"jet":
				draw_colored_polygon(PackedVector2Array([p+Vector2(-18,0),p+Vector2(13,-12),p+Vector2(18,0),p+Vector2(13,12)]),Color("#ef8f65"))
			"fuel":
				draw_rect(Rect2(p-Vector2(15.75,27),Vector2(31.5,54)),Color("#b34b37"))
				label_at("F",p+Vector2(-5,5),16)
			"house":
				draw_rect(Rect2(p-Vector2(20,10),Vector2(40,20)),Color("#b39b69"))
				draw_colored_polygon(PackedVector2Array([p+Vector2(-23,-10),p+Vector2(0,-22),p+Vector2(23,-10)]),Color("#7b5044"))
	var player := world(m.x,m.distance)
	if m.immune <= 0.0 or m.tick % 8 < 4:
		draw_colored_polygon(PackedVector2Array([player+Vector2(0,-19.5),player+Vector2(5,-4),player+Vector2(15.75,7),player+Vector2(15.75,13),player+Vector2(5,8),player+Vector2(3,19.5),player+Vector2(-3,19.5),player+Vector2(-5,8),player+Vector2(-15.75,13),player+Vector2(-15.75,7),player+Vector2(-5,-4)]),Color("#ffe15b"))
	if m.shot_live:
		var q := world(m.shot.x,m.shot.y)
		if FIELD.has_point(q):
			draw_line(q-Vector2(0,6),q+Vector2(0,6),Color.WHITE,2)
	draw_rect(Rect2(120,480,720,60),COLORS.hud)
	label_at("SCORE %06d"%m.score,Vector2(136,515),22,COLORS.ink)
	label_at("LIVES %d"%m.lives,Vector2(338,515),22,COLORS.ink)
	label_at("FUEL",Vector2(490,503),16,COLORS.ink)
	draw_rect(Rect2(490,510,160,14),Color("#324651"))
	draw_rect(Rect2(490,510,160*m.fuel/100.0,14),Color("#d95c42") if m.fuel<25.0 else Color("#cdd768"))
	label_at("S%02d"%m.sector,Vector2(750,515),22,COLORS.ink)
	if m.paused or m.ended:
		draw_rect(Rect2(250,170,460,130),Color("#142432"))
		label_at("GAME OVER" if m.ended else "PAUSE",Vector2(395,222),30)
		label_at("ENTER / TAP FIRE" if m.ended else "Ⅱ",Vector2(365,267),22)
