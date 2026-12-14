extends RefCounted
const Shapes = preload("res://src/domain/classic_sprite_geometry.gd")
const Art = preload("res://src/rendering/retro_geometry.gd")
const SIZE = Shapes.JET_SIZE
const FIN := Color("#7580f0")
const BODY := Color("#75b5ef")
const WING := Color("#75cceb")

static func draw(canvas: CanvasItem, p: Vector2, reflected: bool = false) -> void:
	Art.part(canvas,p,SIZE,Shapes.JET_PARTS[0],FIN,reflected)
	Art.part(canvas,p,SIZE,Shapes.JET_PARTS[1],FIN,reflected)
	Art.part(canvas,p,SIZE,Shapes.JET_PARTS[2],FIN,reflected)
	Art.part(canvas,p,SIZE,Shapes.JET_PARTS[3],BODY,reflected)
	Art.part(canvas,p,SIZE,Shapes.JET_PARTS[4],BODY,reflected)
	Art.part(canvas,p,SIZE,Shapes.JET_PARTS[5],BODY,reflected)
	Art.part(canvas,p,SIZE,Shapes.JET_PARTS[6],WING,reflected)
	Art.part(canvas,p,SIZE,Shapes.JET_PARTS[7],WING,reflected)
