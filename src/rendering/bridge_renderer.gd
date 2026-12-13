extends RefCounted
const Scale = preload("res://src/rendering/render_scale.gd")
const HALF_HEIGHT := 10.0

static func draw(canvas: CanvasItem, p: Vector2, destroyed: bool) -> void:
	var y := p.y
	# The bridge is field-wide; its x coordinate is not an object center.
	if not Scale.FIELD.intersects(Rect2(Scale.FIELD.position.x,y-HALF_HEIGHT,Scale.FIELD.size.x,2.0*HALF_HEIGHT)):
		return
	canvas.draw_rect(Rect2(120,y-HALF_HEIGHT,288,2.0*HALF_HEIGHT),Color("#7d7765"))
	canvas.draw_rect(Rect2(552,y-HALF_HEIGHT,288,2.0*HALF_HEIGHT),Color("#7d7765"))
	if not destroyed:
		canvas.draw_rect(Rect2(408,y-HALF_HEIGHT,144,2.0*HALF_HEIGHT),Color("#b8a88c"))
		canvas.draw_line(Vector2(408,y-6),Vector2(552,y-6),Color("#554936"),2)
		canvas.draw_line(Vector2(408,y+6),Vector2(552,y+6),Color("#554936"),2)
