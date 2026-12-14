extends RefCounted
## Geometry authored in this project; shared by the classical occupancy
## provider and existing leaf renderers. No reference bitmap or ROM tables.
## Rectangles are integral logical cells, not bounding-box collision proxies.
const PLAYER_SIZE := Vector2(7,13)
const BANK_SIZE := Vector2(5,14)
const PLAYER_PARTS := [
	Rect2(3,0,1,3),
	Rect2(2,3,3,1),
	Rect2(1,4,5,1),
	Rect2(0,5,7,2),
	Rect2(0,7,2,1),
	Rect2(5,7,2,1),
	Rect2(0,8,1,1),
	Rect2(6,8,1,1),
	Rect2(3,7,1,3),
	Rect2(2,10,3,1),
	Rect2(1,11,5,1),
	Rect2(1,12,1,1),
	Rect2(3,12,1,1),
	Rect2(5,12,1,1)
]
const BANK_PARTS := [
	Rect2(2,0,1,3),
	Rect2(1,3,2,1),
	Rect2(0,4,4,1),
	Rect2(0,5,5,2),
	Rect2(0,7,1,1),
	Rect2(2,7,3,1),
	Rect2(2,8,1,2),
	Rect2(4,8,1,1),
	Rect2(1,10,2,1),
	Rect2(0,11,4,1),
	Rect2(0,12,1,1),
	Rect2(2,12,3,1),
	Rect2(4,13,1,1)
]
const FRAGMENTS := [
	Vector2(3,0),Vector2(4,1),Vector2(2,2),Vector2(0,3),
	Vector2(4,3),Vector2(1,4),Vector2(6,4),Vector2(3,5),
	Vector2(0,6),Vector2(2,8),Vector2(3,9),Vector2(5,10)
]
const FRAGMENT_SIZE := Vector2(7,11)
const BOAT_SIZE := Vector2(16,8)
const BOAT_PARTS := [Rect2(6,0,2,3),Rect2(4,2,4,2),Rect2(2,3,8,1),Rect2(0,4,16,1),Rect2(0,5,14,1),Rect2(0,6,12,1),Rect2(2,7,10,1)]
const JET_SIZE := Vector2(8,6)
const JET_PARTS := [Rect2(0,0,1,2),Rect2(1,1,1,1),Rect2(5,1,2,1),Rect2(0,2,8,1),Rect2(1,3,1,1),Rect2(4,3,4,1),Rect2(2,4,3,1),Rect2(2,5,2,1)]
const HELI_SIZE := Vector2(8,10)
const FUEL_SIZE := Vector2(7,24)
const HOUSE_SIZE := Vector2(16,19)
const HOUSE_PARTS := [
	Rect2(4,0,6,1),Rect2(2,1,10,1),Rect2(0,2,14,1),Rect2(0,3,14,1),
	Rect2(0,4,2,2),Rect2(4,4,2,2),Rect2(8,4,2,2),Rect2(12,4,2,2),
	Rect2(0,6,14,1),Rect2(10,9,2,3),Rect2(8,12,6,2),Rect2(6,14,10,2),
	Rect2(8,16,6,1),Rect2(10,17,2,2)]
const BLAST_EARLY := [Vector3(10,0,5),Vector3(6,1,5),Vector3(12,2,2),Vector3(0,3,2),Vector3(4,4,0),Vector3(10,5,0),Vector3(2,6,3),Vector3(14,6,3),Vector3(6,7,3),Vector3(12,8,4),Vector3(0,9,4),Vector3(8,9,4),Vector3(4,10,1),Vector3(10,11,1)]
const BLAST_LATE := [Vector2(4,0),Vector2(8,1),Vector2(0,2),Vector2(6,3),Vector2(2,4),Vector2(10,5),Vector2(4,6),Vector2(8,7)]
const BRIDGE_WIDTH: int = 32
const BRIDGE_HEIGHT: int = 22

static func heli_parts(phase: int) -> Array[Rect2]:
	return [Rect2(5 if phase==0 else 3,0,3,1),Rect2(3 if phase==0 else 5,1,3,1),Rect2(5,2,1,1),Rect2(4,3,3,1),Rect2(3,4,5,1),Rect2(0,4,1,4),Rect2(0,5,8,2),Rect2(4,7,3,1),Rect2(5,8,1,1),Rect2(4,9,3,1)]

static func cut_letter(letter: int, x: int, y: int) -> bool:
	match letter:
		0: return (x == 2 and y >= 1) or (y == 1 and x in [3,4]) or (y == 3 and x == 3)
		1: return (y >= 1 and y <= 4 and x in [2,4]) or (y == 4 and x == 3)
		2: return (x == 2 and y <= 4) or (y in [0,4] and x in [3,4]) or (y == 2 and x == 3)
		3: return (x == 2 and y <= 4) or (y == 4 and x in [3,4])
	return false

static func fuel_parts() -> Array[Rect2]:
	var parts: Array[Rect2] = []
	for letter in range(4):
		for row in range(6):
			for column in range(7):
				if letter==0 and row==0 and column in [0,6]:
					continue
				if not cut_letter(letter,column,row):
					parts.append(Rect2(column,letter*6+row,1,1))
	return parts

static func fragment_parts() -> Array[Rect2]:
	var parts: Array[Rect2] = []
	for point in FRAGMENTS:
		parts.append(Rect2(point,Vector2.ONE))
	return parts

## Blast geometry uses existing authored two-wide artwork as a unit grid
## before expansion to the destroyed object's retained hardware scale.
static func blast_parts(late: bool, scale: int) -> Array[Rect2]:
	var parts: Array[Rect2] = []
	if late:
		for point in BLAST_LATE:
			parts.append(Rect2(point.x*0.5*scale,point.y,scale,1))
	else:
		for point in BLAST_EARLY:
			parts.append(Rect2(point.x*0.5*scale,point.y,scale,1))
	return parts

## Central bridge sprite only; roadside colors are presentation, not a solid
## rectangle across the navigable channel.
static func bridge_parts() -> Array[Rect2]:
	return [Rect2(4,0,4,1),Rect2(24,0,4,1),Rect2(0,1,32,20),
		Rect2(4,21,4,1),Rect2(24,21,4,1)]
