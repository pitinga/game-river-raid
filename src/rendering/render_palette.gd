extends RefCounted
## Measured classic palette; flash is an explicit presentation preview.
const COLORS := {"water":Color("#2d32b8"), "land":Color("#6e9c42"), "island":Color("#355f18"), "flash":Color("#a71a1a"), "hud":Color("#8e8e8e"), "ink":Color("#e8e84a")}

static func label_at(canvas: CanvasItem, font: Font, text: String, p: Vector2, size: int, color: Color = Color.WHITE) -> void:
	canvas.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, color)
