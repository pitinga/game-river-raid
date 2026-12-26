extends RefCounted
## Candidate native-resolution visual composition, detached from the historical
## scene. Consumes the actual pre-update snapshot and its logical masks.
## No reference images, emulator, or presentation feedback into collision logic.
const Core = preload("res://src/domain/classic_frame_engine.gd")
const Provider = preload("res://src/domain/classic_object_projection.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")
const Motion = preload("res://src/domain/classic_enemy_motion.gd")
const Shapes = preload("res://src/domain/classic_sprite_geometry.gd")
const Palette = preload("res://src/rendering/render_palette.gd")
const WIDTH: int = 160
const HEIGHT: int = 160
const HOUSE_COLORS := [Color.BLACK,Color.BLACK,Color.BLACK,Color("#d6d6d6"),Color("#d6d6d6"),Color("#d6d6d6"),Color("#d6d6d6"),Color("#d6d6d6"),Color("#d6d6d6"),Color("#9ed065"),Color("#9ed065"),Color("#9ed065"),Color("#9ed065"),Color("#484800")]
const BOAT_COLORS := [Color.BLACK,Color.BLACK,Color.BLACK,Color("#a33915"),Color("#a33915"),Color("#54a0c5"),Color("#54a0c5")]
const HELI_COLORS := [Color("#d2a44a"),Color("#d2a44a"),Color("#d2a44a"),Color("#004030"),Color("#004030"),Color("#004030"),Color("#000094"),Color("#004030"),Color("#004030"),Color("#004030")]
const JET_COLORS := [Color("#7580f0"),Color("#7580f0"),Color("#7580f0"),Color("#75b5ef"),Color("#75b5ef"),Color("#75b5ef"),Color("#75cceb"),Color("#75cceb")]
const BLAST_COLORS := [Color("#183b9d"),Color("#482c00"),Color("#484800"),Color("#a26221"),Color("#aaaaaa"),Color("#e8e84a")]

static func land_color(s: Core.Snapshot, y: int) -> Color:
	var address := Raster.terrain_address(s.offset,y)
	var slot := s.slots[address.x]
	if slot.road:
		# Road stripes occupy 26 rows of a 32-line part; use the same
		# descending row coordinate as terrain, not an object's lifetime.
		var road_row: int = y-(s.offset+32*(4-address.x)+6)
		if road_row>=0 and road_row<26:
			if road_row<4 or road_row>=22:
				return Color("#6f6f6f")
			return Palette.COLORS.ink if road_row in [12,13] else Color("#aaaaaa")
	return Palette.COLORS.land if slot.light_land else Palette.COLORS.island

static func paint_part(image: Image, layout: Provider.ObjectLayout, part: Rect2i, color: Color, extra_x: int = 0) -> void:
	var left: int = layout.width-part.end.x if layout.reflected else part.position.x
	for dy in range(part.size.y):
		var y: int = layout.origin.y+part.position.y+dy
		if y<0 or y>=HEIGHT:
			continue
		for dx in range(part.size.x):
			var x: int = posmod(layout.origin.x+left+dx+extra_x,WIDTH)
			image.set_pixel(x,y,color)

static func paint_bridge(image: Image, layout: Provider.ObjectLayout) -> void:
	var support := Color("#7c2c00")
	paint_part(image,layout,Rect2i(4,0,4,1),support)
	paint_part(image,layout,Rect2i(24,0,4,1),support)
	paint_part(image,layout,Rect2i(0,1,32,1),support)
	for row in range(0,8,2):
		var color := Color("#86861d") if row%4==0 else Color("#69690f")
		paint_part(image,layout,Rect2i(0,2+row,32,2),color)
		paint_part(image,layout,Rect2i(0,18-row,32,2),color)
	paint_part(image,layout,Rect2i(0,10,32,2),Color("#bbbb35"))
	paint_part(image,layout,Rect2i(0,20,32,1),support)
	paint_part(image,layout,Rect2i(4,21,4,1),support)
	paint_part(image,layout,Rect2i(24,21,4,1),support)

static func paint_object(image: Image, s: Core.Snapshot, index: int) -> void:
	var layout := Provider.object_layout(s,index)
	if layout==null:
		return
	var slot := s.slots[index]
	if slot.shape==Motion.Shape.BRIDGE:
		paint_bridge(image,layout)
		return
	# Native display of nonlethal blast fragments is registered two rows
	# below their contact mask. Late fragments also shift one shape unit.
	# Keep the independently validated collision projection unchanged.
	if slot.shape in [Motion.Shape.EXPLOSION_1,Motion.Shape.EXPLOSION_2,Motion.Shape.EXPLOSION_3]:
		layout.origin.y+=2
	# The first and third IDs share the same green fragment pose.
	if slot.shape==Motion.Shape.EXPLOSION_1:
		layout.origin.y+=2
		layout.parts=Shapes.blast_parts(true,slot.scale)
	for i in range(layout.parts.size()):
		var part := Rect2i(layout.parts[i])
		var color := Palette.COLORS.ink as Color
		match slot.shape:
			Motion.Shape.JET: color=JET_COLORS[i]
			Motion.Shape.HELI_A,Motion.Shape.HELI_B: color=HELI_COLORS[i]
			Motion.Shape.BOAT: color=BOAT_COLORS[i]
			Motion.Shape.HOUSE: color=HOUSE_COLORS[i]
			Motion.Shape.FUEL:
				@warning_ignore("integer_division")
				var letter: int = part.position.y/6
				color=Color("#d65c5c") if letter%2==0 else Color("#d6d6d6")
			Motion.Shape.EXPLOSION_2: color=BLAST_COLORS[int(Shapes.BLAST_EARLY[i].z)]
			Motion.Shape.EXPLOSION_1,Motion.Shape.EXPLOSION_3:
				part.position.x+=slot.scale
				color=Color("#9ed065")
		paint_part(image,layout,part,color)
		if slot.bridge_blast:
			paint_part(image,layout,part,color,16)

## Binary occupancy is owned by the projection. Fill continuous runs instead
## of issuing a separate Godot Image call for every one of the 25,600 cells.
static func paint_mask(image: Image, mask: PackedByteArray, color: Color) -> void:
	assert(mask.size()==WIDTH*HEIGHT)
	var cursor: int = mask.find(1)
	while cursor>=0:
		@warning_ignore("integer_division")
		var y: int = cursor/WIDTH
		var end: int = mask.find(0,cursor)
		if end<0:
			end=mask.size()
		end=mini(end,(y+1)*WIDTH)
		image.fill_rect(Rect2i(cursor%WIDTH,y,end-cursor,1),color)
		cursor=mask.find(1,end) if end<mask.size() else -1

static func render_base(s: Core.Snapshot, frame: Raster.Frame) -> Image:
	assert(s!=null and frame!=null and frame.terrain.size()==WIDTH*HEIGHT)
	var image := Image.create_empty(WIDTH,HEIGHT,false,Image.FORMAT_RGB8)
	var water := Palette.COLORS.flash as Color if s.effects.bridge%2==1 else Palette.COLORS.water as Color
	image.fill(water)
	for y in range(HEIGHT):
		var land := land_color(s,y)
		var limit: int = (y+1)*WIDTH
		var cursor: int = frame.terrain.find(1,y*WIDTH)
		while cursor>=0 and cursor<limit:
			var end: int = frame.terrain.find(0,cursor)
			end=mini(limit,end if end>=0 else limit)
			image.fill_rect(Rect2i(cursor%WIDTH,y,end-cursor,1),land)
			cursor=frame.terrain.find(1,end) if end<limit else -1
	for index in range(s.slots.size()-1,-1,-1):
		paint_object(image,s,index)
	return image

static func render(s: Core.Snapshot, frame: Raster.Frame) -> Image:
	var image := render_base(s,frame)
	paint_mask(image,frame.player,Palette.COLORS.ink)
	paint_mask(image,frame.missile,Palette.COLORS.ink)
	return image
