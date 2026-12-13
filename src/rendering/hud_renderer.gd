extends RefCounted
const Palette = preload("res://src/rendering/render_palette.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const BLACK := Color("#000000")
const YELLOW := Color("#e8e84a")
const HUD := Rect2(120,480,720,60)
const GAUGE := Rect2(384,488,192,44)
const NUMBER_GAP := 12.0
const NUMBER_CELL := 3.0
const DIGITS := [
	["01110","10001","10001","10001","10001","10001","01110"],
	["00100","01100","00100","00100","00100","00100","11111"],
	["01110","10001","00001","00010","00100","01000","11111"],
	["11110","00001","00001","01110","00001","00001","11110"],
	["00010","00110","01010","10010","11111","00010","00010"],
	["11111","10000","10000","11110","00001","00001","11110"],
	["01110","10000","10000","11110","10001","10001","01110"],
	["11111","00001","00010","00100","01000","01000","01000"],
	["01110","10001","10001","01110","10001","10001","01110"],
	["01110","10001","10001","01111","00001","00001","01110"]
]

# Anchor the visible digit bounds, not the center of a variable-width string.
static func numbers(canvas: CanvasItem, value: String, edge: float, right_aligned: bool) -> void:
	var width := float(value.length()*6-1)*NUMBER_CELL
	var x := edge-width if right_aligned else edge
	var y := GAUGE.get_center().y-7.0*NUMBER_CELL*0.5
	for index in range(value.length()):
		var glyph: Array = DIGITS[value.substr(index,1).to_int()]
		for row in range(7):
			for column in range(5):
				if glyph[row].substr(column,1)=="1":
					canvas.draw_rect(Rect2(Vector2(x+float(index*6+column)*NUMBER_CELL,y+float(row)*NUMBER_CELL),Vector2.ONE*NUMBER_CELL),YELLOW)

static func centered(canvas: CanvasItem, font: Font, value: String, center: Vector2, size: int, color: Color) -> void:
	var width := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	Palette.label_at(canvas,font,value,center-Vector2(width*0.5,0),size,color)

static func draw(canvas: CanvasItem, score: int, lives: int, fuel: float, _sector: int, font: Font) -> void:
	canvas.draw_rect(HUD,Palette.COLORS.hud)
	numbers(canvas,str(maxi(0,lives)),GAUGE.position.x-NUMBER_GAP,true)
	numbers(canvas,"%06d"%score,GAUGE.end.x+NUMBER_GAP,false)
	canvas.draw_rect(GAUGE,BLACK,false,2)
	centered(canvas,font,"E",Vector2(400,507),14,BLACK)
	centered(canvas,font,"1/2",Vector2(480,507),14,BLACK)
	centered(canvas,font,"F",Vector2(560,507),14,BLACK)
	for i in range(9):
		var x := lerpf(400,560,float(i)/8.0)
		canvas.draw_rect(Rect2(x-1,510,2,4 if i%2 else 7),BLACK)
	var needle := lerpf(400,560,clampf(fuel,0,100)/100.0)
	canvas.draw_rect(Rect2(needle-2,516,4,11),Color("#fcfc54"))
