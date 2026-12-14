extends RefCounted
const Scale = preload("res://src/rendering/render_scale.gd")
const Palette = preload("res://src/rendering/render_palette.gd")
const Model = preload("res://src/model.gd")
const View = preload("res://src/rendering/view_projection.gd")
const HORIZONTAL_STEP := 4.0
const SCANLINE_PAIR := 2.0

# Presentation-only rounding of each bank; world geometry remains unchanged.
static func visual_half(width: float) -> float:
	return roundf(width*0.5/HORIZONTAL_STEP)*HORIZONTAL_STEP

static func draw(canvas: CanvasItem, m: Model, anchor: float = View.PLAYER_SCREEN_Y, flash: bool = false) -> void:
	var water_color: Color = Palette.COLORS.flash if flash else Palette.COLORS.water
	var top_z := m.distance+anchor
	var first := floori((top_z-View.FIELD_HEIGHT)/SCANLINE_PAIR)
	var last := floori(top_z/SCANLINE_PAIR)
	for band in range(first,last+1):
		var bottom_z := float(band)*SCANLINE_PAIR
		var z := bottom_z+SCANLINE_PAIR*0.5
		var top := maxf(0.0,View.screen_y(m.distance,bottom_z+SCANLINE_PAIR,anchor))
		var bottom := minf(View.FIELD_HEIGHT,View.screen_y(m.distance,bottom_z,anchor))
		if bottom<=top:
			continue
		var land_color: Color = Palette.COLORS.land if m.section_at(z+Model.BLOCK*0.5)%2==1 else Palette.COLORS.island
		var y := top*Scale.LEGACY_PER_UNIT.y
		var h := (bottom-top)*Scale.LEGACY_PER_UNIT.y
		canvas.draw_rect(Rect2(Scale.FIELD.position.x,y,Scale.FIELD.size.x,h),land_color)
		var half := visual_half(m.lane_width(z))
		var left := Scale.terrain_point(Model.W*0.5-half,top)
		canvas.draw_rect(Rect2(left,Vector2(half*2.0*Scale.LEGACY_PER_UNIT.x,h)),water_color)
		var island := visual_half(m.island_width(z))
		if island > 0.0:
			var origin := Scale.terrain_point(Model.W*0.5-island,top)
			canvas.draw_rect(Rect2(origin,Vector2(island*2.0*Scale.LEGACY_PER_UNIT.x,h)),land_color)
