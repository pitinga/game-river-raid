extends RefCounted
## Independent straight-flight pixel-style art, expressed in logical units.
## No imported sprite, physical shape, input or model dependency.
const Scale = preload("res://src/rendering/render_scale.gd")
const COLOR := Color8(232,232,74)
const SIZE := Vector2(7,13)
# Symmetric geometric bands, from nose to tail: width and height.
const BANDS := [Vector2(1,3),Vector2(3,3),Vector2(5,1),Vector2(7,2),Vector2(3,3),Vector2(5,1)]

static func draw(canvas: CanvasItem, player: Vector2, visible: bool) -> void:
	if not visible:
		return
	var top := -SIZE.y*0.5
	for band in BANDS:
		var origin := Vector2(-band.x*0.5,top)*Scale.LEGACY_PER_UNIT
		var size: Vector2 = band*Scale.LEGACY_PER_UNIT
		canvas.draw_rect(Rect2(player+origin,size),COLOR)
		top += band.y
