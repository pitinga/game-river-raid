extends RefCounted
const Palette = preload("res://src/rendering/render_palette.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const BLACK := Color("#000000")
const YELLOW := Color("#e8e84a")
const HUD := Rect2(120,480,720,60)
const GAUGE := Rect2(392,487.5,175.5,45)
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

# Native logical gauge: 39 clocks by 15 scanlines. Draw geometric strokes
# on the same calibrated X9/Y6 grid as the field, not a scaled system font.
static func gauge_part(canvas: CanvasItem, x: int, y: int, w: int, h: int, color: Color = BLACK) -> void:
	canvas.draw_rect(Rect2(GAUGE.position+Vector2(x,y)*Scale.LEGACY_PER_UNIT,Vector2(w,h)*Scale.LEGACY_PER_UNIT),color)

static func gauge_letter(canvas: CanvasItem, x: int, bottom: bool) -> void:
	gauge_part(canvas,x,6,1,7)
	gauge_part(canvas,x,6,4,1)
	gauge_part(canvas,x,9,3,1)
	if bottom:
		gauge_part(canvas,x,12,4,1)

static func gauge_fraction(canvas: CanvasItem) -> void:
	# 1, diagonal separator and 2 are separate geometric components.
	gauge_part(canvas,16,3,1,5)
	gauge_part(canvas,15,4,1,1)
	gauge_part(canvas,15,7,3,1)
	for i in range(8):
		gauge_part(canvas,22-i,4+i,2,1)
	gauge_part(canvas,21,8,3,1)
	gauge_part(canvas,23,9,1,1)
	gauge_part(canvas,21,10,3,1)
	gauge_part(canvas,21,11,1,1)
	gauge_part(canvas,21,12,3,1)

static func draw_gauge(canvas: CanvasItem, fuel: float) -> void:
	# The stationary black markings occlude the moving yellow needle.
	var needle_x := 3+mini(31,floori(clampf(fuel,0.0,100.0)*32.0/100.0))
	gauge_part(canvas,needle_x,4,2,10,Color("#fcfc54"))
	gauge_part(canvas,0,0,39,1)
	gauge_part(canvas,0,14,39,1)
	gauge_part(canvas,0,1,1,13)
	gauge_part(canvas,38,1,1,13)
	gauge_part(canvas,3,1,2,3)
	gauge_part(canvas,19,1,1,3)
	gauge_part(canvas,34,1,2,3)
	gauge_letter(canvas,3,true)
	gauge_letter(canvas,31,false)
	gauge_fraction(canvas)

static func draw(canvas: CanvasItem, score: int, lives: int, fuel: float, _sector: int, _font: Font) -> void:
	canvas.draw_rect(HUD,Palette.COLORS.hud)
	canvas.draw_rect(Rect2(HUD.position,Vector2(HUD.size.x,Scale.LEGACY_PER_UNIT.y)),BLACK)
	numbers(canvas,str(maxi(0,lives)),GAUGE.position.x-NUMBER_GAP,true)
	numbers(canvas,"%06d"%score,GAUGE.end.x+NUMBER_GAP,false)
	draw_gauge(canvas,fuel)
