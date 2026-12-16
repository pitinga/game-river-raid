extends RefCounted
## Paint only the aircraft cells in the displayed projection. The underlying
## Classic texture is never edited. Missile cells retain their draw priority.
const Scale = preload("res://src/rendering/render_scale.gd")
const Shapes = preload("res://src/domain/classic_sprite_geometry.gd")
const Provider = preload("res://src/domain/classic_object_projection.gd")
const Life = preload("res://src/domain/classic_lifecycle.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")
const Paint: Texture2D = preload("res://assets/remastered/sunbird.png")
const CELL := Vector2i(Scale.PIXELS_PER_UNIT)
const BOARD := Vector2i(int(Shapes.PLAYER_SIZE.x), int(Shapes.BANK_SIZE.y))

var _origin: Vector2i
var _panel: int
var _player: PackedByteArray
var _missile: PackedByteArray

func capture(phase: int, player_x: int, banked: bool, reflected: bool, frame: Raster.Frame) -> void:
	# Keep pre-update inputs even in Classic, so a paused switch uses this frame.
	_player = frame.player if phase in [Life.Phase.ACTIVE, Life.Phase.WAITING] else PackedByteArray()
	_missile = frame.missile
	_origin = Vector2i(player_x + 1, Provider.PLAYER_TOP)
	_panel = (0 if reflected else 2) if banked else 1

func _occupied(x: int, y: int) -> bool:
	var index := y * Raster.WIDTH + x
	return _player[index] != 0 and _missile[index] == 0

## Each region pairs a logical field run with its exact source in the paint atlas.
func visit_runs(paint_run: Callable) -> void:
	if _player.is_empty():
		return
	var bounds := Rect2i(_origin, BOARD).intersection(Rect2i(0, 0, Raster.WIDTH, Raster.HEIGHT))
	for y in range(bounds.position.y, bounds.end.y):
		var x := bounds.position.x
		while x < bounds.end.x:
			if not _occupied(x, y):
				x += 1
				continue
			var start := x
			x += 1
			while x < bounds.end.x and _occupied(x, y):
				x += 1
			var run := Rect2i(start, y, x - start, 1)
			var local := run.position - _origin + Vector2i(_panel * BOARD.x, 0)
			paint_run.call(run, Rect2i(local * CELL, run.size * CELL))

func draw(canvas: CanvasItem) -> void:
	visit_runs(func(run: Rect2i, source: Rect2i) -> void:
		var target := Rect2(Scale.logical_to_legacy(Vector2(run.position)), Vector2(run.size) * Scale.LEGACY_PER_UNIT)
		canvas.draw_texture_rect_region(Paint, target, Rect2(source))
	)
