extends RefCounted

static func draw(canvas: CanvasItem, player: Vector2, visible: bool) -> void:
	if visible:
		canvas.draw_colored_polygon(PackedVector2Array([player+Vector2(0,-19.5),player+Vector2(5,-4),player+Vector2(15.75,7),player+Vector2(15.75,13),player+Vector2(5,8),player+Vector2(3,19.5),player+Vector2(-3,19.5),player+Vector2(-5,8),player+Vector2(-15.75,13),player+Vector2(-15.75,7),player+Vector2(-5,-4)]),Color("#ffe15b"))

