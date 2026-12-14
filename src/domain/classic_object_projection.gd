extends RefCounted
## Concrete candidate occupancy provider. Uses authored shared geometry and
## pre-update snapshots, never video/trace pixels or presentation coordinates.
## Native sample timing and the latch schedule still require independent parity.
const Core = preload("res://src/domain/classic_frame_engine.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")
const Shapes = preload("res://src/domain/classic_sprite_geometry.gd")
const Motion = preload("res://src/domain/classic_enemy_motion.gd")
const Life = preload("res://src/domain/classic_lifecycle.gd")
const WIDTH: int = 160
const HEIGHT: int = 160
const PART_LINES: int = 32
const PLAYER_TOP: int = 142

## Distinct from the terrain sample index. The final object contact slot
## changes at offset 26. The adjacent enemy/PF sample uses its own phase.
static func contact_slots(offset: int, y: int) -> Vector2i:
	assert(offset>=0 and offset<32 and y>=0 and y<HEIGHT)
	var object_z: int = offset+5-y
	var terrain_z: int = object_z+1
	@warning_ignore("integer_division")
	var a: int = 5+(object_z-posmod(object_z,PART_LINES))/PART_LINES
	@warning_ignore("integer_division")
	var b: int = 5+(terrain_z-posmod(terrain_z,PART_LINES))/PART_LINES
	return Vector2i(clampi(a,0,5),clampi(b,0,5))

static func windows(offset: int) -> Array[Raster.LatchWindow]:
	var output: Array[Raster.LatchWindow] = []
	var first: int = 0
	var slots := contact_slots(offset,0)
	for y in range(1,HEIGHT):
		var next := contact_slots(offset,y)
		if next!=slots:
			output.append(Raster.window(first,y,slots.x,slots.y))
			first=y
			slots=next
	output.append(Raster.window(first,HEIGHT,slots.x,slots.y))
	return output

## Stamping real occupied subparts preserves transparent gaps. A rectangle
## describes a filled geometric component, not the enclosing sprite bounds.
static func stamp(mask: PackedByteArray, origin: Vector2i, parts: Array,
		width: int, reflected: bool = false, wrap_x: bool = false) -> PackedByteArray:
	assert(mask.size()==WIDTH*HEIGHT)
	for part in parts:
		var r := Rect2i(part)
		var left: int = width-r.end.x if reflected else r.position.x
		for dy in range(r.size.y):
			var y: int = origin.y+r.position.y+dy
			if y<0 or y>=HEIGHT:
				continue
			for dx in range(r.size.x):
				var x: int = origin.x+left+dx
				if wrap_x:
					x=posmod(x,WIDTH)
				if x>=0 and x<WIDTH:
					mask[y*WIDTH+x]=1
	return mask

static func player_mask(s: Core.Snapshot) -> PackedByteArray:
	var mask := PackedByteArray()
	mask.resize(WIDTH*HEIGHT)
	if s.phase in [Life.Phase.PREPARING,Life.Phase.TERMINAL]:
		return mask
	if s.phase==Life.Phase.EXPLODING:
		return stamp(mask,Vector2i(s.player.x+1,PLAYER_TOP+2),Shapes.fragment_parts(),7,s.player.reflected)
	# The reflected pose receives an extra X increment in the original setup.
	if s.player.banked:
		return stamp(mask,Vector2i(s.player.x+2,PLAYER_TOP),Shapes.BANK_PARTS,5,s.player.reflected)
	return stamp(mask,Vector2i(s.player.x+1,PLAYER_TOP),Shapes.PLAYER_PARTS,7,s.player.reflected)

## ENAM0 is suppressed in the ordinary player-drawing path (JET_Y).
## The two unconditional enable writes in the block transition can retain
## two pairs of scanlines in that region. Both paths use the same phase.
static func missile_mask(s: Core.Snapshot) -> PackedByteArray:
	var mask := PackedByteArray()
	mask.resize(WIDTH*HEIGHT)
	if s.missile_y<=167:
		var phase: int = s.offset&1
		var top: int = HEIGHT-s.missile_y-8+2-phase
		var x: int = s.missile_x-1
		if x>=0 and x<WIDTH:
			# The even entry phase first writes ENAM0 on logical row 1.
			# Odd entry can already enable it on row 0.
			for y in range(maxi(1-phase,top),mini(HEIGHT,top+8)):
				var transition_row: int = posmod(y-s.offset-3,PART_LINES)
				if y<=142-phase or transition_row<4:
					mask[y*WIDTH+x]=1
	return mask

## Registration from native block coordinate and measured sprite extents.
## Multi-width objects use their authored expanded geometry directly.
class ObjectLayout:
	var origin: Vector2i
	var parts: Array
	var width: int
	var reflected: bool

## Shared placement descriptor: geometry and position only, no visual palette.
static func object_layout(s: Core.Snapshot, index: int) -> ObjectLayout:
	var slot := s.slots[index]
	var top: int = s.offset+PART_LINES*(4-index)
	var x: int = slot.x+int(slot.scale>1)
	var parts: Array = []
	var width: int = 8
	var local_y: int = 0
	match slot.shape:
		Motion.Shape.EMPTY: return null
		Motion.Shape.JET:
			parts=Shapes.JET_PARTS
			local_y=14
		Motion.Shape.HELI_A,Motion.Shape.HELI_B:
			parts=Shapes.heli_parts(int(slot.shape==Motion.Shape.HELI_B))
			local_y=13
		Motion.Shape.BOAT:
			parts=Shapes.BOAT_PARTS
			width=16
			local_y=16
		Motion.Shape.FUEL:
			parts=Shapes.fuel_parts()
			width=8
			local_y=6
		Motion.Shape.HOUSE:
			parts=Shapes.HOUSE_PARTS
			width=16
			# Native house top is nine lines into its object block.
			local_y=9
		Motion.Shape.BRIDGE:
			parts=Shapes.bridge_parts()
			width=Shapes.BRIDGE_WIDTH
			local_y=8
		Motion.Shape.EXPLOSION_1,Motion.Shape.EXPLOSION_2,Motion.Shape.EXPLOSION_3:
			var late: bool = slot.shape==Motion.Shape.EXPLOSION_3
			parts=Shapes.blast_parts(late,slot.scale)
			width=8*slot.scale
			local_y=10 if not late else 12
	var layout := ObjectLayout.new()
	layout.origin=Vector2i(x,top+local_y)
	layout.parts=parts
	layout.width=width
	layout.reflected=slot.left
	return layout

static func object_mask(s: Core.Snapshot) -> PackedByteArray:
	var mask := PackedByteArray()
	mask.resize(WIDTH*HEIGHT)
	for index in range(s.slots.size()):
		var layout := object_layout(s,index)
		if layout!=null:
			mask=stamp(mask,layout.origin,layout.parts,layout.width,layout.reflected,true)
	return mask

static func project(s: Core.Snapshot) -> Raster.Frame:
	assert(s!=null and s.slots.size()==6)
	var frame := Raster.Frame.new()
	frame.terrain=s.terrain_mask()
	frame.player=player_mask(s)
	frame.missile=missile_mask(s)
	frame.object=object_mask(s)
	frame.windows=windows(s.offset)
	return frame
