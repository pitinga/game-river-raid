extends RefCounted
const Palette = preload("res://src/rendering/render_palette.gd")

static func draw(canvas: CanvasItem, paused: bool, ended: bool, font: Font) -> void:
	if paused or ended:
		canvas.draw_rect(Rect2(250,170,460,130),Color("#000000"))
		Palette.label_at(canvas, font, "GAME OVER" if ended else "PAUSE",Vector2(395,222),30,Palette.COLORS.ink)
		Palette.label_at(canvas, font, "ENTER / TAP FIRE" if ended else "Ⅱ",Vector2(365,267),22,Palette.COLORS.ink)

