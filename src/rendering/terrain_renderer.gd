extends RefCounted
const Scale = preload("res://src/rendering/render_scale.gd")
const Palette = preload("res://src/rendering/render_palette.gd")
const Model = preload("res://src/model.gd")
const View = preload("res://src/rendering/view_projection.gd")

# Rasterize continuous world geometry in logical scanlines; no model mutation.
static func draw(canvas: CanvasItem, m: Model, anchor: float = View.PLAYER_SCREEN_Y, flash: bool = false) -> void:
	var water_color: Color = Palette.COLORS.flash if flash else Palette.COLORS.water
	for row in range(int(View.FIELD_HEIGHT)):
		var z := View.world_z(m.distance,float(row)+0.5,anchor)
		var land_color: Color = Palette.COLORS.land if m.section_at(z)%2==1 else Palette.COLORS.island
		var y := float(row)*Scale.LEGACY_PER_UNIT.y
		var h := Scale.LEGACY_PER_UNIT.y
		canvas.draw_rect(Rect2(Scale.FIELD.position.x,y,Scale.FIELD.size.x,h),land_color)
		var half := roundf(m.lane_width(z)*0.5)
		var left := Scale.terrain_point(Model.W*0.5-half,float(row))
		canvas.draw_rect(Rect2(left,Vector2(half*2.0*Scale.LEGACY_PER_UNIT.x,h)),water_color)
		var island := roundf(m.island_width(z)*0.5)
		if island > 0.0:
			var origin := Scale.terrain_point(Model.W*0.5-island,float(row))
			canvas.draw_rect(Rect2(origin,Vector2(island*2.0*Scale.LEGACY_PER_UNIT.x,h)),Palette.COLORS.island)
