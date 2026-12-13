extends RefCounted
## Baseline provisional colors: retro fidelity is a later stage.
const COLORS := {"water":Color("#245d98"), "land":Color("#527842"), "shore":Color("#b3a75b"), "hud":Color("#142432"), "ink":Color("#f1e1b5")}

static func label_at(canvas: CanvasItem, font: Font, text: String, p: Vector2, size: int, color: Color = Color.WHITE) -> void:
	canvas.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, color)
