extends RefCounted
## Visual geometry only. Timing, life decrement and restart are domain concerns.
const Shapes = preload("res://src/domain/classic_sprite_geometry.gd")
const Scale = preload("res://src/rendering/render_scale.gd")
const Player = preload("res://src/rendering/player_renderer.gd")
enum Phase { FLIGHT, FRAGMENTS, ABSENT }
const FRAGMENT_SIZE = Shapes.FRAGMENT_SIZE
# Independent point geometry of the broken airframe in logical cells.
# The fragment top is two scanlines below the straight nose.
const FRAGMENTS = Shapes.FRAGMENTS

static func draw_fragments(canvas: CanvasItem, player: Vector2) -> void:
	var origin := Vector2(-FRAGMENT_SIZE.x*0.5,-Player.SIZE.y*0.5+2.0)
	for fragment in FRAGMENTS:
		var offset: Vector2 = (origin+fragment)*Scale.LEGACY_PER_UNIT
		canvas.draw_rect(Rect2(player+offset,Scale.LEGACY_PER_UNIT),Player.COLOR)
