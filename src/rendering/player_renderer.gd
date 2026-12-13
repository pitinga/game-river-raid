extends RefCounted
## Independent straight-flight pixel-style art in logical units.
## No imported sprite, input, physical shape or model dependency.
const Scale = preload("res://src/rendering/render_scale.gd")
const COLOR := Color8(232,232,74)
const SIZE := Vector2(7,13)
# Geometric components: stepped nose and swept wings, narrow central
# fuselage and three separated tail tips. Rectangles use the local 7x13 design grid.
const PARTS := [
	Rect2(3,0,1,3),
	Rect2(2,3,3,1),
	Rect2(1,4,5,1),
	Rect2(0,5,7,2),
	Rect2(0,7,2,1),
	Rect2(5,7,2,1),
	Rect2(0,8,1,1),
	Rect2(6,8,1,1),
	Rect2(3,7,1,3),
	Rect2(2,10,3,1),
	Rect2(1,11,5,1),
	Rect2(1,12,1,1),
	Rect2(3,12,1,1),
	Rect2(5,12,1,1)
]

static func draw(canvas: CanvasItem, player: Vector2, visible: bool) -> void:
	if not visible:
		return
	for part in PARTS:
		var origin: Vector2 = (part.position-SIZE*0.5)*Scale.LEGACY_PER_UNIT
		var size: Vector2 = part.size*Scale.LEGACY_PER_UNIT
		canvas.draw_rect(Rect2(player+origin,size),COLOR)
