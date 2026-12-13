extends RefCounted
const Palette = preload("res://src/rendering/render_palette.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const BLACK := Color("#000000")
const YELLOW := Color("#e8e84a")
const HUD := Rect2(120,480,720,60)
const GAUGE := Rect2(384,488,192,44)

static func centered(canvas: CanvasItem, font: Font, value: String, center: Vector2, size: int, color: Color) -> void:
	var width := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	Palette.label_at(canvas,font,value,center-Vector2(width*0.5,0),size,color)

static func draw(canvas: CanvasItem, score: int, lives: int, fuel: float, _sector: int, font: Font) -> void:
	canvas.draw_rect(HUD,Palette.COLORS.hud)
	centered(canvas,font,str(lives),Vector2(340,518),26,YELLOW)
	centered(canvas,font,"%06d"%score,Vector2(636,518),26,YELLOW)
	canvas.draw_rect(GAUGE,BLACK,false,2)
	centered(canvas,font,"E",Vector2(400,507),14,BLACK)
	centered(canvas,font,"1/2",Vector2(480,507),14,BLACK)
	centered(canvas,font,"F",Vector2(560,507),14,BLACK)
	for i in range(9):
		var x := lerpf(400,560,float(i)/8.0)
		canvas.draw_rect(Rect2(x-1,510,2,4 if i%2 else 7),BLACK)
	var needle := lerpf(400,560,clampf(fuel,0,100)/100.0)
	canvas.draw_rect(Rect2(needle-2,516,4,11),Color("#fcfc54"))
