extends RefCounted
const Scale = preload("res://src/rendering/render_scale.gd")
## Conservative bounds of the current artwork in legacy coordinates.
const VISUAL_BOUNDS := Rect2(-15.75,-27,31.5,54)
const Palette = preload("res://src/rendering/render_palette.gd")

static func draw(canvas: CanvasItem, p: Vector2, font: Font) -> void:
	if not Scale.visible_bounds(p,VISUAL_BOUNDS):
		return
	canvas.draw_rect(Rect2(p+VISUAL_BOUNDS.position,VISUAL_BOUNDS.size),Color("#b34b37"))
	Palette.label_at(canvas, font, "F",p+Vector2(-5,5),16)
