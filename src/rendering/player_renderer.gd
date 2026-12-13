extends RefCounted
## Independent straight and banked pixel-style art in logical units.
## No imported sprite, input, physical shape or model dependency.
const Scale = preload("res://src/rendering/render_scale.gd")
const COLOR := Color8(232,232,74)
const SIZE := Vector2(7,13)
const BANK_SIZE := Vector2(5,14)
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

# One right-bank geometry; reflect horizontally for the left pose.
# The nose stays at the straight-flight top; the extra line extends aft.
const BANK_PARTS := [
	Rect2(2,0,1,3),
	Rect2(1,3,2,1),
	Rect2(0,4,4,1),
	Rect2(0,5,5,2),
	Rect2(0,7,1,1),
	Rect2(2,7,3,1),
	Rect2(2,8,1,2),
	Rect2(4,8,1,1),
	Rect2(1,10,2,1),
	Rect2(0,11,4,1),
	Rect2(0,12,1,1),
	Rect2(2,12,3,1),
	Rect2(4,13,1,1)
]

static func draw(canvas: CanvasItem, player: Vector2, visible: bool, bank: int = 0) -> void:
	if not visible:
		return
	if bank == 0:
		draw_parts(canvas,player,PARTS,SIZE.x,false)
	else:
		draw_parts(canvas,player,BANK_PARTS,BANK_SIZE.x,bank<0)

static func draw_parts(canvas: CanvasItem, player: Vector2, parts: Array, width: float, reflected: bool) -> void:
	for part in parts:
		var x: float = width-part.end.x if reflected else part.position.x
		var origin := Vector2(x-width*0.5,part.position.y-SIZE.y*0.5)*Scale.LEGACY_PER_UNIT
		var size: Vector2 = part.size*Scale.LEGACY_PER_UNIT
		canvas.draw_rect(Rect2(player+origin,size),COLOR)
