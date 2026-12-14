extends RefCounted
## Logical geometry, shared scaling, and real field clipping for retro rectangles.
const Scale = preload("res://src/rendering/render_scale.gd")

static func field_rect(canvas: CanvasItem, rect: Rect2, color: Color) -> void:
	var clipped := rect.intersection(Scale.FIELD)
	if clipped.has_area():
		canvas.draw_rect(clipped,color)

static func part(canvas: CanvasItem, center: Vector2, extent: Vector2, rect: Rect2, color: Color, reflected: bool = false) -> void:
	var x := extent.x-rect.end.x if reflected else rect.position.x
	var origin := (Vector2(x,rect.position.y)-extent*0.5)*Scale.LEGACY_PER_UNIT
	field_rect(canvas,Rect2(center+origin,rect.size*Scale.LEGACY_PER_UNIT),color)
