extends RefCounted
## Interpret collision latches against object shapes after enemy animation/motion.
## Caller owns fuel subtraction, score, destruction, phase transitions and audio.
const Motion = preload("res://src/domain/classic_enemy_motion.gd")

class PlayerContact:
	var refuel: bool
	var crash: bool
	var destroyed_slot: int = -1
	var bridge_contact: bool

class MissileContact:
	var destroyed_slot: int = -1
	var family: String
	var disable_missile: bool

static func player_contact(shapes: PackedInt32Array, slot: int, terrain_hit: bool) -> PlayerContact:
	assert(shapes.size()==6 and slot >= -1 and slot < 6)
	var result := PlayerContact.new()
	if slot >= 0:
		var shape: int = shapes[slot]
		assert(shape >= Motion.Shape.EMPTY and shape <= Motion.Shape.FUEL)
		if shape >= Motion.Shape.JET and shape <= Motion.Shape.BRIDGE:
			result.crash = true
			result.destroyed_slot = slot
			result.bridge_contact = shape == Motion.Shape.BRIDGE
			return result
		# The original high-ID branch also reaches refuel for a house.
		# Whether that contact can occur depends on the actual raster geometry.
		result.refuel = shape >= Motion.Shape.HOUSE
	result.crash = terrain_hit
	return result

## Run only if player contact, terrain crash and fuel exhaustion have permitted
## the active flight phase to proceed. Direct player crashes score separately.
static func missile_contact(shapes: PackedInt32Array, slot: int, terrain_hit: bool) -> MissileContact:
	assert(shapes.size()==6 and slot >= -1 and slot < 6)
	var result := MissileContact.new()
	result.disable_missile = terrain_hit
	if slot < 0:
		return result
	var shape: int = shapes[slot]
	assert(shape >= Motion.Shape.EMPTY and shape <= Motion.Shape.FUEL)
	if shape < Motion.Shape.JET:
		return result
	result.destroyed_slot = slot
	result.family = family_for_shape(shape)
	result.disable_missile = true
	return result

static func family_for_shape(shape: int) -> String:
	match shape:
		Motion.Shape.JET: return "jet"
		Motion.Shape.HELI_A, Motion.Shape.HELI_B: return "heli"
		Motion.Shape.BOAT: return "boat"
		Motion.Shape.BRIDGE: return "bridge"
		Motion.Shape.HOUSE: return "house"
		Motion.Shape.FUEL: return "fuel"
	assert(false,"shape has no scoring family")
	return ""
