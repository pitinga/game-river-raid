extends RefCounted
const Art = preload("res://src/rendering/retro_geometry.gd")
const SIZE := Vector2(7,24)
const RED := Color("#d65c5c")
const SILVER := Color("#d6d6d6")
# Independently designed negative-space lettering; no font AA or texture.
const LETTERS := [["111","100","110","100"],["101","101","101","111"],["111","110","100","111"],["100","100","100","111"]]

static func draw(canvas: CanvasItem, p: Vector2, _font: Font) -> void:
	for letter in range(4):
		for row in range(6):
			for column in range(7):
				if letter==0 and row==0 and (column==0 or column==6):
					continue
				if row>=1 and row<=4 and column>=2 and column<=4 and LETTERS[letter][row-1].substr(column-2,1)=="1":
					continue
				Art.part(canvas,p,SIZE,Rect2(column,letter*6+row,1,1),RED if letter%2==0 else SILVER)
