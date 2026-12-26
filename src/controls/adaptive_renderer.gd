extends RefCounted
const Layout = preload("res://src/controls/adaptive_layout.gd")
const P02_ART: Texture2D = preload("res://assets/controls/p02-reference.png")
const STRIPES := [Color("#ffcc00"), Color("#ff8100"), Color("#d90000")]
const WHITE := Color("#eeeeee")
const DARK := Color("#18191b")

static func draw(canvas: CanvasItem, layout: Layout, swapped: bool, fire_pressed: bool, pressed: Array[bool], paused: bool, font: Font, remastered: bool) -> void:
	var left := layout.left_rect()
	var right := layout.right_rect()
	canvas.draw_rect(left, DARK)
	canvas.draw_rect(right, DARK)
	# One horizontal coordinate system; central gameplay is opaque and drawn later.
	for i in range(3):
		canvas.draw_rect(Rect2(0, Layout.STRIPE_Y + i * (Layout.STRIPE_HEIGHT + Layout.STRIPE_GAP), layout.width, Layout.STRIPE_HEIGHT), STRIPES[i])
	# Reuse only the existing approved P02 logo component, not either composite panel.
	var logo_scale := minf(1.0,left.size.x/288.0)
	var logo := Rect2(left.get_center().x-144*logo_scale,Layout.STRIPE_Y*(1.0-logo_scale),288*logo_scale,Layout.STRIPE_Y*logo_scale)
	canvas.draw_texture_rect_region(P02_ART, logo, Rect2(0, 0, 288, Layout.STRIPE_Y))
	draw_lower_stripes(canvas, right)
	var dc := layout.direction_center(swapped)
	var fc := layout.fire_center(swapped)
	# Sample only elliptical components: no surrounding P02 stripe fragments.
	var direction_scale := Layout.DIRECTION_DIAMETER/264.0
	draw_disc(canvas,dc,Vector2(132,134),Vector2(145,568),Layout.DIRECTION_DIAMETER*0.5)
	draw_disc(canvas,fc,Vector2(69,70),Vector2(1820,570),Layout.FIRE_DIAMETER*0.5)
	if fire_pressed:
		canvas.draw_circle(fc,Layout.FIRE_DIAMETER*0.37,Color(0,0,0,0.25),true,-1.0,true)
	var arrow_offsets := [Vector2(88, 0), Vector2(3, 89), Vector2(-85, -1), Vector2(3, -90)]
	for i in range(4):
		if pressed[i]:
			canvas.draw_circle(dc + arrow_offsets[i]*direction_scale, 18*direction_scale, Color(1,1,1,0.16), true, -1.0, true)
	for i in range(4):
		draw_aux(canvas, layout.aux_center(i, swapped), layout.aux_diameter(swapped), i, paused, font, remastered)

static func draw_disc(canvas: CanvasItem, center: Vector2, radii: Vector2, source: Vector2, radius: float) -> void:
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	var size := P02_ART.get_size()
	for i in range(96):
		var radial := Vector2.from_angle(TAU * float(i) / 96.0) * radii
		points.append(center+Vector2.from_angle(TAU*float(i)/96.0)*radius)
		uv.append((source + radial) / size)
	canvas.draw_polygon(points, PackedColorArray([Color.WHITE]), uv, P02_ART)

## Only thin, translucent outlines are drawn above the live game. The opaque
## component is underneath the game, so it cannot cover scenery.
static func draw_overlay(canvas: CanvasItem, layout: Layout, swapped: bool, fire_pressed: bool, pressed: Array[bool]) -> void:
	var game := layout.game_rect(swapped)
	# Keep the 120px HUD fully unobstructed and allow for half the stroke width.
	var field := Rect2(game.position+Vector2(3,3),Vector2(game.size.x-6,954))
	var dc := layout.direction_center(swapped)
	var fc := layout.fire_center(swapped)
	var outline := Color(0.91,0.93,0.95,0.38)
	var fire_color := Color(1.0,0.35,0.29,0.55 if fire_pressed else 0.36)
	draw_clipped_ring(canvas,field,dc,Layout.DIRECTION_DIAMETER*0.5-3,outline,5)
	draw_clipped_ring(canvas,field,dc,Layout.DIRECTION_DIAMETER*0.5-17,Color(0.72,0.75,0.78,0.25),3)
	draw_clipped_ring(canvas,field,fc,Layout.FIRE_DIAMETER*0.5-3,outline,5)
	draw_clipped_ring(canvas,field,fc,Layout.FIRE_DIAMETER*0.5-18,fire_color,5)
	var arrows := [0.0,PI*0.5,PI,PI*1.5]
	for i in range(4):
		var angle: float = arrows[i]
		var arrow := PackedVector2Array()
		for point in [Vector2(164,0),Vector2(111,-29),Vector2(111,29),Vector2(164,0)]:
			arrow.append(dc+point.rotated(angle)*(Layout.DIRECTION_DIAMETER/440.0))
		draw_clipped_line(canvas,field,arrow,Color(1,1,1,0.72 if pressed[i] else 0.38),5)

static func draw_clipped_ring(canvas: CanvasItem, field: Rect2, center: Vector2, radius: float, color: Color, stroke: float) -> void:
	if not field.intersects(Rect2(center-Vector2.ONE*radius,Vector2.ONE*radius*2)):
		return
	var line := PackedVector2Array()
	for i in range(97):
		line.append(center+Vector2.from_angle(TAU*float(i)/96.0)*radius)
	draw_clipped_line(canvas,field,line,color,stroke)

static func draw_clipped_line(canvas: CanvasItem, field: Rect2, line: PackedVector2Array, color: Color, stroke: float) -> void:
	var polygon := PackedVector2Array([field.position,Vector2(field.end.x,field.position.y),field.end,Vector2(field.position.x,field.end.y)])
	for segment in Geometry2D.intersect_polyline_with_polygon(line,polygon):
		if segment.size()>=2:
			canvas.draw_polyline(segment,color,stroke,true)

static func draw_lower_stripes(canvas: CanvasItem, panel: Rect2) -> void:
	var clip := PackedVector2Array([panel.position, Vector2(panel.end.x,0), panel.end, Vector2(panel.position.x,panel.end.y)])
	for i in range(3):
		var x := panel.end.x - Layout.LOWER_STRIPE_INSET + i * 40
		var stripe := PackedVector2Array([Vector2(x,1080), Vector2(x+34,1080), Vector2(x+34+Layout.LOWER_STRIPE_RUN,1080-Layout.LOWER_STRIPE_RISE), Vector2(x+Layout.LOWER_STRIPE_RUN,1080-Layout.LOWER_STRIPE_RISE)])
		for part in Geometry2D.intersect_polygons(stripe, clip):
			canvas.draw_colored_polygon(part, STRIPES[i])

static func draw_aux(canvas: CanvasItem, center: Vector2, diameter: float, index: int, paused: bool, font: Font, remastered: bool) -> void:
	var radius := diameter * 0.5
	var k := diameter / 72.0
	canvas.draw_circle(center, radius, Color("#76797d"), true, -1.0, true)
	canvas.draw_circle(center, radius-3, Color("#090a0b"), true, -1.0, true)
	canvas.draw_circle(center, radius-6, Color("#292c30"), true, -1.0, true)
	var c := WHITE
	match index:
		0:
			if paused:
				canvas.draw_colored_polygon(PackedVector2Array([center+Vector2(-9,-15)*k,center+Vector2(16,0)*k,center+Vector2(-9,15)*k]),c)
			else:
				for x in [-7.0,7.0]:
					canvas.draw_line(center+Vector2(x,-13)*k,center+Vector2(x,13)*k,c,6*k,true)
		1:
			canvas.draw_arc(center,16*k,-PI*0.28,PI*1.28,40,c,3.5*k,true)
			canvas.draw_line(center+Vector2(0,-20)*k,center+Vector2(0,-2)*k,c,4*k,true)
		2:
			var outline := PackedVector2Array()
			for point in [Vector2(-13,-12),Vector2(13,-12),Vector2(20,-7),Vector2(25,12),Vector2(19,16),Vector2(8,7),Vector2(-8,7),Vector2(-19,16),Vector2(-25,12),Vector2(-20,-7),Vector2(-13,-12)]:
				outline.append(center+point*k)
			canvas.draw_polyline(outline,c,2.6*k,true)
			canvas.draw_line(center+Vector2(-16,-2)*k,center+Vector2(-6,-2)*k,c,2.6*k,true)
			canvas.draw_line(center+Vector2(-11,-7)*k,center+Vector2(-11,3)*k,c,2.6*k,true)
			canvas.draw_circle(center+Vector2(11,-4)*k,2.2*k,c)
			canvas.draw_circle(center+Vector2(17,2)*k,2.2*k,c)
		3:
			if remastered:
				# Destination Classic: CRT, two tuning knobs and short feet.
				canvas.draw_rect(Rect2(center+Vector2(-21,-15)*k,Vector2(42,28)*k),c,false,2.5*k)
				canvas.draw_rect(Rect2(center+Vector2(-16,-10)*k,Vector2(24,18)*k),c,false,2*k)
				for y in [-6,4]:
					canvas.draw_circle(center+Vector2(15,y)*k,2*k,c)
				for x in [-13,13]:
					canvas.draw_line(center+Vector2(x,13)*k,center+Vector2(x,18)*k,c,3*k)
				return
			canvas.draw_rect(Rect2(center+Vector2(-21,-17)*k,Vector2(42,28)*k),c,false,2.5*k)
			canvas.draw_line(center+Vector2(0,11)*k,center+Vector2(0,18)*k,c,2.5*k,true)
			canvas.draw_line(center+Vector2(-9,18)*k,center+Vector2(9,18)*k,c,2.5*k,true)
			draw_centered(canvas,font,"FX",center+Vector2(0,2)*k,roundi(18*k),c)

static func draw_centered(canvas: CanvasItem, font: Font, value: String, center: Vector2, size: int, color: Color) -> void:
	var extent := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size)
	canvas.draw_string(font,center+Vector2(-extent.x*0.5,(font.get_ascent(size)-font.get_descent(size))*0.5),value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

static func draw_reset(canvas: CanvasItem, layout: Layout, swapped: bool, font: Font) -> void:
	var panel := layout.game_rect(swapped)
	var center := panel.get_center()
	canvas.draw_rect(panel,Color(0,0,0,0.65))
	canvas.draw_rect(Rect2(center-Vector2(330,200),Vector2(660,400)),Color("#222428"))
	draw_centered(canvas,font,"Restart game?",center+Vector2(0,-100),48,WHITE)
	draw_centered(canvas,font,"Your current progress will be lost.",center+Vector2(0,-22),28,WHITE)
	var cancel := layout.cancel_rect(swapped)
	var confirm := layout.confirm_rect(swapped)
	canvas.draw_rect(cancel,Color("#44464b"))
	canvas.draw_rect(confirm,Color("#a6211b"))
	draw_centered(canvas,font,"Cancel",cancel.get_center(),32,WHITE)
	draw_centered(canvas,font,"Restart",confirm.get_center(),32,WHITE)
