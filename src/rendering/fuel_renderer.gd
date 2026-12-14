extends RefCounted
const Shapes = preload("res://src/domain/classic_sprite_geometry.gd")
const Art = preload("res://src/rendering/retro_geometry.gd")
const SIZE = Shapes.FUEL_SIZE
const RED := Color("#d65c5c")
const SILVER := Color("#d6d6d6")

# Independent geometric glyphs with transparent negative-space strokes.
static func cut_letter(letter: int, x: int, y: int) -> bool:
	return Shapes.cut_letter(letter,x,y)

static func draw(canvas: CanvasItem, p: Vector2, _font: Font) -> void:
	for part in Shapes.fuel_parts():
		@warning_ignore("integer_division")
		var letter: int = int(part.position.y)/6
		Art.part(canvas,p,SIZE,part,RED if letter%2==0 else SILVER)
