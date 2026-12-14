extends SceneTree
const Core = preload("res://src/domain/classic_frame_engine.gd")
const Motion = preload("res://src/domain/classic_enemy_motion.gd")
const Provider = preload("res://src/domain/classic_object_projection.gd")
const Field = preload("res://src/rendering/classic_field_raster.gd")
const Palette = preload("res://src/rendering/render_palette.gd")
var failures: int

func check(ok: bool, message: String) -> void:
	if not ok:
		failures+=1
		push_error(message)

func _initialize() -> void:
	var core := Core.new(Provider.project,196,189,3,true)
	var s := core.snapshot()
	for slot in s.slots:
		slot.road=false
	var frame := Provider.project(s)
	var image := Field.render(s,frame)
	check(image.get_width()==160 and image.get_height()==160 and image.get_format()==Image.FORMAT_RGB8,"native RGB extent")
	check(image.get_pixel(0,0)==Color8(110,156,66) and image.get_pixel(80,0)==Color8(45,50,184),"complete terrain including left edge")
	s.offset=30
	s.slots[5].road=true
	s.slots[5].light_land=false
	s.effects.bridge=23
	frame=Provider.project(s)
	image=Field.render(s,frame)
	check(image.get_pixel(32,3)==Color8(53,95,24) and image.get_pixel(32,4)==Color8(111,111,111),"road begins at native registration")
	check(image.get_pixel(32,8)==Color8(170,170,170) and image.get_pixel(32,16)==Color8(232,232,74),"road stripe colors")
	check(image.get_pixel(80,16)==Color8(167,26,26),"bridge flash uses pre-decay phase")
	s.slots[5].road=false
	s.effects.bridge=0
	s.offset=0
	var slot := s.slots[3]
	slot.shape=Motion.Shape.EXPLOSION_1
	slot.x=72
	slot.scale=2
	var first := Field.render(s,Provider.project(s)).get_data()
	slot.shape=Motion.Shape.EXPLOSION_3
	var third := Field.render(s,Provider.project(s)).get_data()
	check(first==third,"first and third explosion IDs share visual pose")
	slot.shape=Motion.Shape.EXPLOSION_2
	frame=Provider.project(s)
	var prior := frame.object.duplicate()
	image=Field.render(s,frame)
	check(image.get_data()!=third,"middle explosion has distinct pose")
	check(frame.object==prior and Provider.project(s).object==prior,"rendering does not mutate collision geometry")
	check(core.snapshot().slots[3].shape==Motion.Shape.EMPTY,"detached visual state")
	print("M2 classic field raster failures: %d" % failures)
	quit(0 if failures==0 else 1)
