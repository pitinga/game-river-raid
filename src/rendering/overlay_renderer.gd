extends RefCounted
const Model = preload("res://src/model.gd")
const Palette = preload("res://src/rendering/render_palette.gd")

static func draw(canvas: CanvasItem, m: Model, font: Font) -> void:
	if m.paused or m.ended:
		canvas.draw_rect(Rect2(250,170,460,130),Color("#142432"))
		Palette.label_at(canvas, font, "GAME OVER" if m.ended else "PAUSE",Vector2(395,222),30)
		Palette.label_at(canvas, font, "ENTER / TAP FIRE" if m.ended else "Ⅱ",Vector2(365,267),22)

