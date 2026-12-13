extends RefCounted
const Palette = preload("res://src/rendering/render_palette.gd")
const Scale = preload("res://src/rendering/render_scale.gd")

# Terminal has no modal. Pause is a remake-only status indicator.
static func draw(canvas: CanvasItem, paused: bool, ended: bool, font: Font) -> void:
	if ended or not paused:
		return
	var label := "PAUSE"
	var size := 24
	var width := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var position := Vector2(Scale.FIELD.get_center().x-width*0.5,40)
	Palette.label_at(canvas,font,label,position+Vector2(1,1),size,Color("#000000"))
	Palette.label_at(canvas,font,label,position,size,Palette.COLORS.ink)
