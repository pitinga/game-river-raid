extends RefCounted
const Art = preload("res://src/rendering/retro_geometry.gd")
const SIZE := Vector2(1,8)
const COLOR := Color("#e8e84a")

static func draw(canvas: CanvasItem, q: Vector2) -> void:
	Art.part(canvas,q,SIZE,Rect2(Vector2.ZERO,SIZE),COLOR)
