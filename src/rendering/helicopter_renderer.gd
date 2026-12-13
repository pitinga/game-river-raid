extends RefCounted
const Scale = preload("res://src/rendering/render_scale.gd")
## Conservative bounds of the current artwork in legacy coordinates.
const VISUAL_BOUNDS := Rect2(-20,-11,40,22)

static func draw(canvas: CanvasItem, p: Vector2) -> void:
	if not Scale.visible_bounds(p,VISUAL_BOUNDS):
		return
	canvas.draw_rect(Rect2(p-Vector2(16,10),Vector2(32,20)),Color("#d4b868"))
	canvas.draw_line(p-Vector2(18,0),p+Vector2(18,0),Color("#e8e8d2"),3)
	canvas.draw_line(p,p+Vector2(18,8),Color("#d4b868"),4)
