extends RefCounted
const Art = preload("res://src/rendering/retro_geometry.gd")
const SIZE := Vector2(8,6)
const FIN := Color("#7580f0")
const BODY := Color("#75b5ef")
const WING := Color("#75cceb")

static func draw(canvas: CanvasItem, p: Vector2, reflected: bool = false) -> void:
	Art.part(canvas,p,SIZE,Rect2(0,0,1,2),FIN,reflected)
	Art.part(canvas,p,SIZE,Rect2(1,1,1,1),FIN,reflected)
	Art.part(canvas,p,SIZE,Rect2(5,1,2,1),FIN,reflected)
	Art.part(canvas,p,SIZE,Rect2(0,2,8,1),BODY,reflected)
	Art.part(canvas,p,SIZE,Rect2(1,3,1,1),BODY,reflected)
	Art.part(canvas,p,SIZE,Rect2(4,3,4,1),BODY,reflected)
	Art.part(canvas,p,SIZE,Rect2(2,4,3,1),WING,reflected)
	Art.part(canvas,p,SIZE,Rect2(2,5,2,1),WING,reflected)
