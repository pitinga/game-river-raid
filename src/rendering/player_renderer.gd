extends RefCounted
## Independent straight and banked pixel-style art in logical units.
## No imported sprite, input, physical shape or model dependency.
const Shapes = preload("res://src/domain/classic_sprite_geometry.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const COLOR := Color8(232,232,74)
const SIZE = Shapes.PLAYER_SIZE
const BANK_SIZE = Shapes.BANK_SIZE
# Geometric components: stepped nose and swept wings, narrow central
# fuselage and three separated tail tips. Rectangles use the local 7x13 design grid.
const PARTS = Shapes.PLAYER_PARTS

# One right-bank geometry; reflect horizontally for the left pose.
# The nose stays at the straight-flight top; the extra line extends aft.
const BANK_PARTS = Shapes.BANK_PARTS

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
