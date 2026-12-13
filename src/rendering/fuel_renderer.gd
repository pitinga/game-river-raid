extends RefCounted
const Palette = preload("res://src/rendering/render_palette.gd")

static func draw(canvas: CanvasItem, p: Vector2, font: Font) -> void:
	canvas.draw_rect(Rect2(p-Vector2(15.75,27),Vector2(31.5,54)),Color("#b34b37"))
	Palette.label_at(canvas, font, "F",p+Vector2(-5,5),16)
