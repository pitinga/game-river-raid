extends RefCounted
const Shapes = preload("res://src/domain/classic_sprite_geometry.gd")
const Art = preload("res://src/rendering/retro_geometry.gd")
const SIZE = Shapes.HELI_SIZE
const ROTOR := Color("#d2a44a")
const FRAME := Color("#004030")
const CABIN := Color("#000094")

static func draw(canvas: CanvasItem, p: Vector2, reflected: bool = false, phase: int = 0) -> void:
	var parts := Shapes.heli_parts(phase)
	Art.part(canvas,p,SIZE,parts[0],ROTOR,reflected)
	Art.part(canvas,p,SIZE,parts[1],ROTOR,reflected)
	Art.part(canvas,p,SIZE,parts[2],ROTOR,reflected)
	Art.part(canvas,p,SIZE,parts[3],FRAME,reflected)
	Art.part(canvas,p,SIZE,parts[4],FRAME,reflected)
	Art.part(canvas,p,SIZE,parts[5],FRAME,reflected)
	Art.part(canvas,p,SIZE,parts[6],CABIN,reflected)
	Art.part(canvas,p,SIZE,parts[7],FRAME,reflected)
	Art.part(canvas,p,SIZE,parts[8],FRAME,reflected)
	Art.part(canvas,p,SIZE,parts[9],FRAME,reflected)
