extends RefCounted
const Art = preload("res://src/rendering/retro_geometry.gd")
const SIZE := Vector2(8,10)
const ROTOR := Color("#d2a44a")
const FRAME := Color("#004030")
const CABIN := Color("#000094")

static func draw(canvas: CanvasItem, p: Vector2, reflected: bool = false, phase: int = 0) -> void:
	Art.part(canvas,p,SIZE,Rect2(5 if phase==0 else 3,0,3,1),ROTOR,reflected)
	Art.part(canvas,p,SIZE,Rect2(3 if phase==0 else 5,1,3,1),ROTOR,reflected)
	Art.part(canvas,p,SIZE,Rect2(5,2,1,1),ROTOR,reflected)
	Art.part(canvas,p,SIZE,Rect2(4,3,3,1),FRAME,reflected)
	Art.part(canvas,p,SIZE,Rect2(3,4,5,1),FRAME,reflected)
	Art.part(canvas,p,SIZE,Rect2(0,4,1,4),FRAME,reflected)
	Art.part(canvas,p,SIZE,Rect2(0,5,8,2),CABIN,reflected)
	Art.part(canvas,p,SIZE,Rect2(4,7,3,1),FRAME,reflected)
	Art.part(canvas,p,SIZE,Rect2(5,8,1,1),FRAME,reflected)
	Art.part(canvas,p,SIZE,Rect2(4,9,3,1),FRAME,reflected)
