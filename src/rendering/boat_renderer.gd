extends RefCounted
const Shapes = preload("res://src/domain/classic_sprite_geometry.gd")
const Art = preload("res://src/rendering/retro_geometry.gd")
const SIZE = Shapes.BOAT_SIZE
const CABIN := Color("#000000")
const HULL := Color("#a33915")
const WATERLINE := Color("#54a0c5")

static func draw(canvas: CanvasItem, p: Vector2, reflected: bool = false) -> void:
	Art.part(canvas,p,SIZE,Shapes.BOAT_PARTS[0],CABIN,reflected)
	Art.part(canvas,p,SIZE,Shapes.BOAT_PARTS[1],CABIN,reflected)
	Art.part(canvas,p,SIZE,Shapes.BOAT_PARTS[2],CABIN,reflected)
	Art.part(canvas,p,SIZE,Shapes.BOAT_PARTS[3],HULL,reflected)
	Art.part(canvas,p,SIZE,Shapes.BOAT_PARTS[4],HULL,reflected)
	Art.part(canvas,p,SIZE,Shapes.BOAT_PARTS[5],WATERLINE,reflected)
	Art.part(canvas,p,SIZE,Shapes.BOAT_PARTS[6],WATERLINE,reflected)
