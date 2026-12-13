extends RefCounted
const Scale = preload("res://src/rendering/render_scale.gd")
const Palette = preload("res://src/rendering/render_palette.gd")
const Model = preload("res://src/model.gd")

static func draw(canvas: CanvasItem, m: Model) -> void:
	canvas.draw_rect(Scale.FIELD, Palette.COLORS.land)
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for row in range(0, int(Model.VIEW_H)+1, 2):
		var z: float = m.distance + Model.PLAYER_Y - row
		var half: float = m.lane_width(z) * 0.5
		left.append(Scale.terrain_point(Model.W*0.5-half, float(row)))
		right.append(Scale.terrain_point(Model.W*0.5+half, float(row)))
	var water := left.duplicate()
	for i in range(right.size()-1, -1, -1):
		water.append(right[i])
	canvas.draw_colored_polygon(water, Palette.COLORS.water)
	canvas.draw_polyline(left, Palette.COLORS.shore, 2.0, true)
	canvas.draw_polyline(right, Palette.COLORS.shore, 2.0, true)
	for row in range(0, int(Model.VIEW_H), 2):
		var z: float = m.distance + Model.PLAYER_Y - row
		var iw: float = m.island_width(z)
		if iw > 0.0:
			canvas.draw_rect(Scale.terrain_island_rect(iw, float(row)), Palette.COLORS.land)

