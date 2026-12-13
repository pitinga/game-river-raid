extends RefCounted
const Art = preload("res://src/rendering/retro_geometry.gd")
const SIZE := Vector2(16,19)
const ROOF := Color("#000000")
const WALL := Color("#d6d6d6")
const LEAVES := Color("#9ed065")
const TRUNK := Color("#484800")

static func draw(canvas: CanvasItem, p: Vector2) -> void:
	Art.part(canvas,p,SIZE,Rect2(4,0,6,1),ROOF)
	Art.part(canvas,p,SIZE,Rect2(2,1,10,1),ROOF)
	Art.part(canvas,p,SIZE,Rect2(0,2,14,1),ROOF)
	Art.part(canvas,p,SIZE,Rect2(0,3,14,1),WALL)
	for column in [0,4,8,12]:
		Art.part(canvas,p,SIZE,Rect2(column,4,2,2),WALL)
	Art.part(canvas,p,SIZE,Rect2(0,6,14,1),WALL)
	Art.part(canvas,p,SIZE,Rect2(10,9,2,3),LEAVES)
	Art.part(canvas,p,SIZE,Rect2(8,12,6,2),LEAVES)
	Art.part(canvas,p,SIZE,Rect2(6,14,10,2),LEAVES)
	Art.part(canvas,p,SIZE,Rect2(8,16,6,1),LEAVES)
	Art.part(canvas,p,SIZE,Rect2(10,17,2,2),TRUNK)
