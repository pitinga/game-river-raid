extends RefCounted

static func draw(canvas: CanvasItem, p: Vector2) -> void:
	canvas.draw_rect(Rect2(p-Vector2(16,10),Vector2(32,20)),Color("#d4b868"))
	canvas.draw_line(p-Vector2(18,0),p+Vector2(18,0),Color("#e8e8d2"),3)
	canvas.draw_line(p,p+Vector2(18,8),Color("#d4b868"),4)
