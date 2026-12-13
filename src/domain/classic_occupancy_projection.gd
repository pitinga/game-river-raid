extends RefCounted
## Logical occupancy projection contract. A calibrated provider supplies the
## physical row samples and window schedule. No RGB or camera dependency.
const Collision = preload("res://src/domain/classic_collision_latches.gd")
const Geometry = preload("res://src/domain/classic_terrain_geometry.gd")
const WIDTH: int = 160
const HEIGHT: int = 160
const CELLS: int = WIDTH * HEIGHT

class LatchWindow:
	var first_row: int
	var end_row: int
	var object_slot: int
	var terrain_slot: int

class Frame:
	var player: PackedByteArray
	var missile: PackedByteArray
	var object: PackedByteArray
	var terrain: PackedByteArray
	var windows: Array[LatchWindow] = []

	func _init() -> void:
		player.resize(CELLS)
		missile.resize(CELLS)
		object.resize(CELLS)
		terrain.resize(CELLS)

static func window(first: int, end: int, object_slot: int, terrain_slot: int) -> LatchWindow:
	var result := LatchWindow.new()
	result.first_row = first
	result.end_row = end
	result.object_slot = object_slot
	result.terrain_slot = terrain_slot
	return result

## Explicit pattern sample, never an assumed screen-coordinate conversion.
static func terrain_row(previous: int, current: int, sample: int, island: bool) -> PackedByteArray:
	var result := PackedByteArray()
	result.resize(WIDTH)
	for x in range(WIDTH):
		result[x] = int(Geometry.is_land(previous,current,sample,island,x))
	return result

## Project a logical sprite row with reflection, horizontal expansion and
## optional explicit wrapping. Copies are separate calls using their origins.
static func stamp_row(mask: PackedByteArray, y: int, x: int, pixels: PackedByteArray,
		reflected: bool, scale: int, wrap_x: bool = false) -> PackedByteArray:
	assert(mask.size()==CELLS and scale in [1,2,4])
	if y<0 or y>=HEIGHT:
		return mask
	for i in range(pixels.size()):
		var source: int = pixels.size()-1-i if reflected else i
		if pixels[source]==0:
			continue
		for sub in range(scale):
			var destination: int = x+i*scale+sub
			if wrap_x:
				destination = posmod(destination,WIDTH)
			if destination>=0 and destination<WIDTH:
				mask[y*WIDTH+destination] = 1
	return mask

## Candidate logical windows cover every row exactly once, top to bottom.
## Real hardware boundary timing is not certified by this contract.
static func contacts(frame: Frame) -> Collision.Latches:
	if frame==null or frame.player.size()!=CELLS or frame.missile.size()!=CELLS or frame.object.size()!=CELLS or frame.terrain.size()!=CELLS:
		return null
	var cursor: int = 0
	for w in frame.windows:
		if w==null or w.first_row!=cursor or w.end_row<=cursor or w.end_row>HEIGHT or w.object_slot<0 or w.object_slot>=6 or w.terrain_slot<0 or w.terrain_slot>=6:
			return null
		cursor = w.end_row
	if cursor!=HEIGHT:
		return null
	var result := Collision.Latches.new()
	for w in frame.windows:
		var bits: int = 0
		for y in range(w.first_row,w.end_row):
			var first: int = y*WIDTH
			var end: int = first+WIDTH
			bits |= Collision.scanline(frame.player.slice(first,end),frame.missile.slice(first,end),frame.object.slice(first,end),frame.terrain.slice(first,end))
		result.record_window(bits,w.object_slot,w.terrain_slot)
	return result
