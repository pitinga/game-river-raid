extends RefCounted
## Visual geometry only. Timing, life decrement and restart are domain concerns.
const Scale = preload("res://src/rendering/render_scale.gd")
const Player = preload("res://src/rendering/player_renderer.gd")
enum Phase { FLIGHT, FRAGMENTS, ABSENT }
const FRAGMENT_SIZE := Vector2(7,11)
# Independent point geometry of the broken airframe in logical cells.
# The fragment top is two scanlines below the straight nose.
const FRAGMENTS := [
	Vector2(3,0),Vector2(4,1),Vector2(2,2),Vector2(0,3),
	Vector2(4,3),Vector2(1,4),Vector2(6,4),Vector2(3,5),
	Vector2(0,6),Vector2(2,8),Vector2(3,9),Vector2(5,10)
]

static func draw_fragments(canvas: CanvasItem, player: Vector2) -> void:
	var origin := Vector2(-FRAGMENT_SIZE.x*0.5,-Player.SIZE.y*0.5+2.0)
	for fragment in FRAGMENTS:
		var offset: Vector2 = (origin+fragment)*Scale.LEGACY_PER_UNIT
		canvas.draw_rect(Rect2(player+offset,Scale.LEGACY_PER_UNIT),Player.COLOR)
