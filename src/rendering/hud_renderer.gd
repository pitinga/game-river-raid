extends RefCounted
const Model = preload("res://src/model.gd")
const Palette = preload("res://src/rendering/render_palette.gd")

static func draw(canvas: CanvasItem, m: Model, font: Font) -> void:
	canvas.draw_rect(Rect2(120,480,720,60),Palette.COLORS.hud)
	Palette.label_at(canvas, font, "SCORE %06d"%m.score,Vector2(136,515),22,Palette.COLORS.ink)
	Palette.label_at(canvas, font, "LIVES %d"%m.lives,Vector2(338,515),22,Palette.COLORS.ink)
	Palette.label_at(canvas, font, "FUEL",Vector2(490,503),16,Palette.COLORS.ink)
	canvas.draw_rect(Rect2(490,510,160,14),Color("#324651"))
	canvas.draw_rect(Rect2(490,510,160*m.fuel/100.0,14),Color("#d95c42") if m.fuel<25.0 else Color("#cdd768"))
	Palette.label_at(canvas, font, "S%02d"%m.sector,Vector2(750,515),22,Palette.COLORS.ink)

