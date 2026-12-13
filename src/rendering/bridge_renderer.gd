extends RefCounted
const Art = preload("res://src/rendering/retro_geometry.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const HEIGHT := 26.0
const GAP := 32.0
const ROAD := Color("#aaaaaa")
const SHOULDER := Color("#6f6f6f")
const LINE := Color("#e8e84a")

static func strip(canvas: CanvasItem, x: float, y: float, width: float, height: float, color: Color) -> void:
	Art.field_rect(canvas,Rect2(Scale.FIELD.position+Vector2(x,y)*Scale.LEGACY_PER_UNIT,Vector2(width,height)*Scale.LEGACY_PER_UNIT),color)

static func draw(canvas: CanvasItem, p: Vector2, destroyed: bool) -> void:
	var top := p.y/Scale.LEGACY_PER_UNIT.y-HEIGHT*0.5
	var side_width := (Scale.LOGICAL_SIZE.x-GAP)*0.5
	for x in [0.0,side_width+GAP]:
		strip(canvas,x,top,side_width,HEIGHT,SHOULDER)
		strip(canvas,x,top+4,side_width,18,ROAD)
		strip(canvas,x,top+12,side_width,2,LINE)
	if not destroyed:
		for row in range(0,18,2):
			strip(canvas,side_width,top+4+row,GAP,2,Color("#86861d") if row%4==0 else Color("#69690f"))
		strip(canvas,side_width,top+12,GAP,2,Color("#bbbb35"))
		strip(canvas,side_width,top+3,GAP,1,Color("#7c2c00"))
		strip(canvas,side_width,top+22,GAP,1,Color("#7c2c00"))
