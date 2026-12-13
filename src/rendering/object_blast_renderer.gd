extends RefCounted
const Art = preload("res://src/rendering/retro_geometry.gd")
## Static presentation phases only. Runtime destruction timing belongs to M2-06.
const EARLY_SIZE := Vector2(16,12)
const LATE_SIZE := Vector2(12,8)
const PALETTE := [Color("#183b9d"),Color("#482c00"),Color("#484800"),Color("#a26221"),Color("#aaaaaa"),Color("#e8e84a")]
const EARLY := [Vector3(10,0,5),Vector3(6,1,5),Vector3(12,2,2),Vector3(0,3,2),Vector3(4,4,0),Vector3(10,5,0),Vector3(2,6,3),Vector3(14,6,3),Vector3(6,7,3),Vector3(12,8,4),Vector3(0,9,4),Vector3(8,9,4),Vector3(4,10,1),Vector3(10,11,1)]
const LATE := [Vector2(4,0),Vector2(8,1),Vector2(0,2),Vector2(6,3),Vector2(2,4),Vector2(10,5),Vector2(4,6),Vector2(8,7)]

static func draw(canvas: CanvasItem, p: Vector2, late: bool = false) -> void:
	if late:
		for bit in LATE:
			Art.part(canvas,p,LATE_SIZE,Rect2(bit,Vector2(2,1)),Color("#9ed065"))
	else:
		for bit in EARLY:
			Art.part(canvas,p,EARLY_SIZE,Rect2(Vector2(bit.x,bit.y),Vector2(2,1)),PALETTE[int(bit.z)])
