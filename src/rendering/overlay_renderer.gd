extends RefCounted
const Scale = preload("res://src/rendering/render_scale.gd")
const PAUSE_SIZE := Vector2(300,80)
const CELL := 4.0
const GLYPH_WIDTH := 5
const GLYPH_HEIGHT := 7
const GLYPH_GAP := 1
const RED := Color("#ff0000")
# Original project lettering, deliberately pixel-aligned with equal visible margins.
const GLYPHS := [
	["11110","10001","10001","11110","10000","10000","10000"],
	["01110","10001","10001","11111","10001","10001","10001"],
	["10001","10001","10001","10001","10001","10001","01110"],
	["01111","10000","10000","01110","00001","00001","11110"],
	["11111","10000","10000","11110","10000","10000","11111"]
]

static func draw(canvas: CanvasItem, paused: bool, ended: bool, _font: Font) -> void:
	if ended or not paused:
		return
	var center := Scale.FIELD.get_center()
	canvas.draw_rect(Rect2(center-PAUSE_SIZE*0.5,PAUSE_SIZE),Color.BLACK)
	var columns := GLYPHS.size()*(GLYPH_WIDTH+GLYPH_GAP)-GLYPH_GAP
	var text_size := Vector2(columns,GLYPH_HEIGHT)*CELL
	var origin := center-text_size*0.5
	for index in range(GLYPHS.size()):
		for row in range(GLYPH_HEIGHT):
			for column in range(GLYPH_WIDTH):
				if GLYPHS[index][row].substr(column,1)=="1":
					var p := origin+Vector2(index*(GLYPH_WIDTH+GLYPH_GAP)+column,row)*CELL
					canvas.draw_rect(Rect2(p,Vector2.ONE*CELL),RED)
