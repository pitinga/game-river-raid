extends RefCounted
const Shapes = preload("res://src/domain/classic_sprite_geometry.gd")
const Art = preload("res://src/rendering/retro_geometry.gd")
## Static presentation phases only. Runtime destruction timing belongs to M2-06.
const EARLY_SIZE := Vector2(16,12)
const LATE_SIZE := Vector2(12,8)
const PALETTE := [Color("#183b9d"),Color("#482c00"),Color("#484800"),Color("#a26221"),Color("#aaaaaa"),Color("#e8e84a")]
const EARLY = Shapes.BLAST_EARLY
const LATE = Shapes.BLAST_LATE

static func draw(canvas: CanvasItem, p: Vector2, late: bool = false) -> void:
	if late:
		for bit in LATE:
			Art.part(canvas,p,LATE_SIZE,Rect2(bit,Vector2(2,1)),Color("#9ed065"))
	else:
		for bit in EARLY:
			Art.part(canvas,p,EARLY_SIZE,Rect2(Vector2(bit.x,bit.y),Vector2(2,1)),PALETTE[int(bit.z)])
