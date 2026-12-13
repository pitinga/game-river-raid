extends RefCounted
const Scale = preload("res://src/rendering/render_scale.gd")
## Conservative bounds of the current artwork in legacy coordinates.
const VISUAL_BOUNDS := Rect2(-18,-12,36,24)

static func draw(canvas: CanvasItem, p: Vector2) -> void:
	if not Scale.visible_bounds(p,VISUAL_BOUNDS):
		return
	canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(-18,0),p+Vector2(13,-12),p+Vector2(18,0),p+Vector2(13,12)]),Color("#ef8f65"))
