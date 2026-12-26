extends RefCounted
## Original C09 visual layer. Its alpha is independent of physical occupancy.
## The displayed frame still owns phase, pose, position and missile priority.
const Scale = preload("res://src/rendering/render_scale.gd")
const Shapes = preload("res://src/domain/classic_sprite_geometry.gd")
const Provider = preload("res://src/domain/classic_object_projection.gd")
const Life = preload("res://src/domain/classic_lifecycle.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")
const Palette = preload("res://src/rendering/render_palette.gd")
const Paint: Texture2D = preload("res://assets/remastered/a03-06-c09.png")
const CELL := Vector2i(Scale.PIXELS_PER_UNIT)

var _bounds: Rect2i
var _source: Rect2i
var _missile: PackedByteArray

func capture(phase: int, player_x: int, banked: bool, reflected: bool, frame: Raster.Frame) -> void:
	_bounds = Rect2i()
	_source = Rect2i()
	_missile = frame.missile
	if phase not in [Life.Phase.ACTIVE, Life.Phase.WAITING]:
		return
	var size := Vector2i(Shapes.BANK_SIZE if banked else Shapes.PLAYER_SIZE)
	var origin := Vector2i(player_x + (2 if banked else 1), Provider.PLAYER_TOP)
	var panel := (0 if reflected else 2) if banked else 1
	_bounds = Rect2i(origin,size).intersection(Rect2i(0,0,Raster.WIDTH,Raster.HEIGHT))
	if not _bounds.has_area():
		return
	var atlas_origin := Vector2i(panel * 63 + (9 if banked else 0),0)
	_source = Rect2i(atlas_origin + (_bounds.position-origin)*CELL,_bounds.size*CELL)

func is_visible() -> bool:
	return _bounds.has_area()

func visible_region() -> Rect2i:
	return _bounds

func source_region() -> Rect2i:
	return _source

func visit_missile_cells(paint_cell: Callable) -> void:
	for y in range(_bounds.position.y,_bounds.end.y):
		for x in range(_bounds.position.x,_bounds.end.x):
			if _missile[y*Raster.WIDTH+x]!=0:
				paint_cell.call(Vector2i(x,y))

func draw(canvas: CanvasItem) -> void:
	if not is_visible():
		return
	var target := Rect2(Scale.logical_to_legacy(Vector2(_bounds.position)),Vector2(_bounds.size)*Scale.LEGACY_PER_UNIT)
	canvas.draw_texture_rect_region(Paint,target,Rect2(_source))
	visit_missile_cells(func(cell: Vector2i) -> void:
		canvas.draw_rect(Rect2(Scale.logical_to_legacy(Vector2(cell)),Scale.LEGACY_PER_UNIT),Palette.COLORS.ink)
	)
