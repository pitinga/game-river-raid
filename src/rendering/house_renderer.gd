extends RefCounted
const Scale = preload("res://src/rendering/render_scale.gd")
## Conservative bounds of the current artwork in legacy coordinates.
const VISUAL_BOUNDS := Rect2(-23,-22,46,32)

static func draw(canvas: CanvasItem, p: Vector2) -> void:
	if not Scale.visible_bounds(p,VISUAL_BOUNDS):
		return
	canvas.draw_rect(Rect2(p-Vector2(20,10),Vector2(40,20)),Color("#b39b69"))
	canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(-23,-10),p+Vector2(0,-22),p+Vector2(23,-10)]),Color("#7b5044"))
