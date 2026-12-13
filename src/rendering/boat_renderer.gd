extends RefCounted
const Scale = preload("res://src/rendering/render_scale.gd")
## Conservative bounds of the current artwork in legacy coordinates.
const VISUAL_BOUNDS := Rect2(-36,-12,72,24)

static func draw(canvas: CanvasItem, p: Vector2) -> void:
	if not Scale.visible_bounds(p,VISUAL_BOUNDS):
		return
	canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(-36,0),p+Vector2(-24,-12),p+Vector2(28,-12),p+Vector2(36,0),p+Vector2(28,12),p+Vector2(-24,12)]),Color("#bce0de"))
	canvas.draw_rect(Rect2(p-Vector2(11,8),Vector2(22,16)),Color("#305b65"))
