extends RefCounted
## Headless logical occupancy contacts, independent of RGB, textures and camera.
## Inputs are calibrated pre-update occupancy rows, with one object mask per
## hardware latch window. The caller owns physical scanline/slot registration.
const WIDTH: int = 160
const SLOT_COUNT: int = 6
const PLAYER_TERRAIN: int = 1
const MISSILE_TERRAIN: int = 2
const PLAYER_OBJECT: int = 4
const MISSILE_OBJECT: int = 8
const OBJECT_TERRAIN: int = 16

class Latches:
	var player_slot: int = -1
	var missile_slot: int = -1
	var player_terrain: bool = false
	var missile_terrain: bool = false
	var enemy_terrain: PackedByteArray = PackedByteArray([0,0,0,0,0,0])

	## Commit windows in original kernel order; a later positive contact replaces
	## the earlier slot. Separate object and terrain indices allow the caller to
	## express the kernel's boundary timing without guessing scanline ownership.
	func record_window(bits: int, object_slot: int, enemy_terrain_slot: int) -> void:
		assert(bits >= 0 and bits <= 31)
		assert(object_slot >= 0 and object_slot < SLOT_COUNT)
		assert(enemy_terrain_slot >= 0 and enemy_terrain_slot < SLOT_COUNT)
		if bits & PLAYER_TERRAIN:
			player_terrain = true
		if bits & MISSILE_TERRAIN:
			missile_terrain = true
		if bits & PLAYER_OBJECT:
			player_slot = object_slot
		if bits & MISSILE_OBJECT:
			missile_slot = object_slot
		if bits & OBJECT_TERRAIN:
			enemy_terrain[enemy_terrain_slot] = 1

## Nonzero cells are occupied. No bounding-box approximation, RGB comparison
## or HMOVE exclusion. OR consecutive row results within one latch window.
static func scanline(player: PackedByteArray, missile: PackedByteArray,
		object: PackedByteArray, terrain: PackedByteArray) -> int:
	assert(player.size()==WIDTH and missile.size()==WIDTH and object.size()==WIDTH and terrain.size()==WIDTH)
	return scan_cells(player,missile,object,terrain)

## OR-reduction over a complete latch window is identical to reducing each
## row first. Keep the nonzero contract for nonbinary callers as well.
static func scan_cells(player: PackedByteArray, missile: PackedByteArray,
		object: PackedByteArray, terrain: PackedByteArray) -> int:
	var size: int = player.size()
	assert(missile.size()==size and object.size()==size and terrain.size()==size)
	var bits: int = 0
	# Empty rows cannot generate contacts, regardless of terrain.
	if player.count(0)==size and missile.count(0)==size and object.count(0)==size:
		return 0
	# Logical projected masks are binary; preserve the nonzero contract for
	# other callers by falling back to the general scan below.
	if player.count(0)+player.count(1)==size and missile.count(0)+missile.count(1)==size and object.count(0)+object.count(1)==size:
		var x: int = player.find(1)
		while x>=0:
			if terrain[x]!=0:
				bits |= PLAYER_TERRAIN
			if object[x]!=0:
				bits |= PLAYER_OBJECT
			x=player.find(1,x+1) if x+1<size else -1
		x=missile.find(1)
		while x>=0:
			if terrain[x]!=0:
				bits |= MISSILE_TERRAIN
			if object[x]!=0:
				bits |= MISSILE_OBJECT
			x=missile.find(1,x+1) if x+1<size else -1
		x=object.find(1)
		while x>=0:
			if terrain[x]!=0:
				bits |= OBJECT_TERRAIN
				break
			x=object.find(1,x+1) if x+1<size else -1
		return bits
	for x in range(size):
		var p: bool = player[x]!=0
		var m: bool = missile[x]!=0
		var o: bool = object[x]!=0
		var t: bool = terrain[x]!=0
		if p and t:
			bits |= PLAYER_TERRAIN
		if m and t:
			bits |= MISSILE_TERRAIN
		if p and o:
			bits |= PLAYER_OBJECT
		if m and o:
			bits |= MISSILE_OBJECT
		if o and t:
			bits |= OBJECT_TERRAIN
	return bits
