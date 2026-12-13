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

## Candidate terrain registration: native row 3 corresponds to logical y=0.
## The uppermost slot has offset rows, then older slots follow in descending
## order. Each pattern sample covers two scanlines. Object/latch boundaries
## are distinct and are NOT inferred from this terrain-only mapping.
static func terrain_address(offset: int, y: int) -> Vector2i:
	assert(offset>=0 and offset<32 and y>=0 and y<HEIGHT)
	var z: int = offset-1-y
	var line: int = posmod(z,32)
	@warning_ignore("integer_division")
	var slot: int = 5+(z-line)/32
	@warning_ignore("integer_division")
	var sample: int = line/2
	assert(slot>=0 and slot<6)
	return Vector2i(slot,sample)

## parts are indexed oldest to newest; x/y are previous/current pattern,
## z is the island flag (0/1). Logical occupancy includes all 160 columns.
static func terrain_mask(parts: Array[Vector3i], offset: int) -> PackedByteArray:
	assert(parts.size()==6 and offset>=0 and offset<32)
	for p in parts:
		assert(p.x>=0 and p.x<=Geometry.MAX_PATTERN and p.y>=0 and p.y<=Geometry.MAX_PATTERN and p.z in [0,1])
	var result := PackedByteArray()
	var rows: Dictionary = {}
	for y in range(HEIGHT):
		var addr := terrain_address(offset,y)
		var p := parts[addr.x]
		var key := Vector4i(p.x,p.y,p.z,Geometry.land_units(p.x,p.y,addr.y))
		if not rows.has(key):
			rows[key] = terrain_row(p.x,p.y,addr.y,p.z==1)
		result.append_array(rows[key])
	return result

## Explicit pattern sample, independent of screen-coordinate conversion.
static func terrain_row(previous: int, current: int, sample: int, island: bool) -> PackedByteArray:
	var result := PackedByteArray()
	result.resize(WIDTH)
	result.fill(1)
	for span in Geometry.water_intervals(previous,current,sample,island):
		for x in range(span.x,span.y):
			result[x] = 0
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
