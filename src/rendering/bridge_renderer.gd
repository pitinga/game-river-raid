extends RefCounted

static func draw(canvas: CanvasItem, p: Vector2, destroyed: bool) -> void:
	var y := p.y
	canvas.draw_rect(Rect2(120,y-10,288,20),Color("#7d7765"))
	canvas.draw_rect(Rect2(552,y-10,288,20),Color("#7d7765"))
	if not destroyed:
		canvas.draw_rect(Rect2(408,y-10,144,20),Color("#b8a88c"))
		canvas.draw_line(Vector2(408,y-6),Vector2(552,y-6),Color("#554936"),2)
		canvas.draw_line(Vector2(408,y+6),Vector2(552,y+6),Color("#554936"),2)
