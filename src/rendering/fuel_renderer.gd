extends RefCounted
const Art = preload("res://src/rendering/retro_geometry.gd")
const SIZE := Vector2(7,24)
const RED := Color("#d65c5c")
const SILVER := Color("#d6d6d6")

# Independent geometric glyphs with transparent negative-space strokes.
static func cut_letter(letter: int, x: int, y: int) -> bool:
	match letter:
		0: return (x == 2 and y >= 1) or (y == 1 and x in [3,4]) or (y == 3 and x == 3)
		1: return (y >= 1 and y <= 4 and x in [2,4]) or (y == 4 and x == 3)
		2: return (x == 2 and y <= 4) or (y in [0,4] and x in [3,4]) or (y == 2 and x == 3)
		3: return (x == 2 and y <= 4) or (y == 4 and x in [3,4])
	return false

static func draw(canvas: CanvasItem, p: Vector2, _font: Font) -> void:
	for letter in range(4):
		for row in range(6):
			for column in range(7):
				if letter == 0 and row == 0 and column in [0,6]:
					continue
				if cut_letter(letter,column,row):
					continue
				Art.part(canvas,p,SIZE,Rect2(column,letter*6+row,1,1),RED if letter%2==0 else SILVER)
