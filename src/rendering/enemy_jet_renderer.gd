extends RefCounted

static func draw(canvas: CanvasItem, p: Vector2) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(-18,0),p+Vector2(13,-12),p+Vector2(18,0),p+Vector2(13,12)]),Color("#ef8f65"))
