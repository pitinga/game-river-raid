extends RefCounted
const Art = preload("res://src/rendering/retro_geometry.gd")
const SIZE := Vector2(16,8)
const CABIN := Color("#000000")
const HULL := Color("#a33915")
const WATERLINE := Color("#54a0c5")

static func draw(canvas: CanvasItem, p: Vector2, reflected: bool = false) -> void:
	Art.part(canvas,p,SIZE,Rect2(6,0,2,3),CABIN,reflected)
	Art.part(canvas,p,SIZE,Rect2(4,2,5,2),CABIN,reflected)
	Art.part(canvas,p,SIZE,Rect2(2,3,9,1),CABIN,reflected)
	Art.part(canvas,p,SIZE,Rect2(0,4,16,1),HULL,reflected)
	Art.part(canvas,p,SIZE,Rect2(0,5,14,1),HULL,reflected)
	Art.part(canvas,p,SIZE,Rect2(0,6,12,1),WATERLINE,reflected)
	Art.part(canvas,p,SIZE,Rect2(2,7,10,1),WATERLINE,reflected)
