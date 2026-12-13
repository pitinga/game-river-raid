extends RefCounted
const Layout = preload("res://src/controls/control_layout.gd")
const P02_ART: Texture2D = preload("res://assets/controls/p02-reference.png")

static func draw(canvas: CanvasItem, swapped: bool, fire_pressed: bool, pressed_directions: Array[bool]) -> void:
	var dx := Layout.direction_offset(swapped).x
	var fx := Layout.FIRE_PANEL_X + Layout.fire_offset(swapped).x
	var direction_size := Vector2(Layout.DIRECTION_PANEL_WIDTH, Layout.PANEL_HEIGHT)
	var fire_size := Vector2(Layout.FIRE_PANEL_WIDTH, Layout.PANEL_HEIGHT)
	canvas.draw_texture_rect_region(P02_ART, Rect2(Vector2(dx,0),direction_size), Rect2(Vector2.ZERO,direction_size))
	canvas.draw_texture_rect_region(P02_ART, Rect2(Vector2(fx,0),fire_size), Rect2(Vector2(Layout.FIRE_PANEL_X,0),fire_size))
	# Remove the concept-only P02 identifier using adjacent panel texture.
	canvas.draw_texture_rect_region(P02_ART, Rect2(dx, 1014, 110, 66), Rect2(0, 928, 110, 66))
	if fire_pressed:
		canvas.draw_circle(Vector2(1821,571) + Layout.fire_offset(swapped), 52, Color(0,0,0,0.22), true, -1.0, true)
	for i in range(Layout.DIRECTION_ACTIONS.size()):
		if pressed_directions[i]:
			canvas.draw_circle(Layout.ARROW_CENTERS[i] + Layout.direction_offset(swapped), 18, Color(1,1,1,0.13), true, -1.0, true)
