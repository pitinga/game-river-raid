extends RefCounted
const Scale = preload("res://src/rendering/render_scale.gd")

static func draw(canvas: CanvasItem, q: Vector2) -> void:
	if Scale.FIELD.has_point(q):
		canvas.draw_line(q-Vector2(0,6),q+Vector2(0,6),Color.WHITE,2)
