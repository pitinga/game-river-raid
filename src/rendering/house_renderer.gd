extends RefCounted
const Shapes = preload("res://src/domain/classic_sprite_geometry.gd")
const Art = preload("res://src/rendering/retro_geometry.gd")
const SIZE = Shapes.HOUSE_SIZE
const ROOF := Color("#000000")
const WALL := Color("#d6d6d6")
const LEAVES := Color("#9ed065")
const TRUNK := Color("#484800")

static func draw(canvas: CanvasItem, p: Vector2) -> void:
	var colors: Array[Color] = [ROOF,ROOF,ROOF,WALL,WALL,WALL,WALL,WALL,WALL,LEAVES,LEAVES,LEAVES,LEAVES,TRUNK]
	for i in range(Shapes.HOUSE_PARTS.size()):
		Art.part(canvas,p,SIZE,Shapes.HOUSE_PARTS[i],colors[i])
