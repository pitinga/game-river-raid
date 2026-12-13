extends RefCounted
const Scale = preload("res://src/rendering/render_scale.gd")

const HALF_LENGTH := 6.0
const WIDTH := 2.0
const VISUAL_BOUNDS := Rect2(-WIDTH*0.5,-HALF_LENGTH,WIDTH,HALF_LENGTH*2.0)

static func draw(canvas: CanvasItem, q: Vector2) -> void:
	if Scale.visible_bounds(q,VISUAL_BOUNDS):
		canvas.draw_line(q-Vector2(0,HALF_LENGTH),q+Vector2(0,HALF_LENGTH),Color.WHITE,WIDTH)
