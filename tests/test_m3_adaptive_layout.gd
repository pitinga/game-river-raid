extends SceneTree
const Layout = preload("res://src/controls/adaptive_layout.gd")
const SIZES := [Vector2(1280,720),Vector2(1600,900),Vector2(1920,1080),Vector2(2160,1080),Vector2(2340,1080),Vector2(2400,1080),Vector2(2520,1080),Vector2(2640,1080),Vector2(2560,1600),Vector2(2048,1536)]
var failures := 0
func check(ok: bool, label: String) -> void:
	if not ok:
		failures+=1
		push_error(label)

func test_cutouts() -> void:
	var display := Rect2(0,0,2400,1080)
	var safe := Rect2(104,0,2296,1080)
	var cutouts: Array[Rect2] = [Rect2(0,490,104,50)]
	var layout := Layout.new()
	layout.configure(safe)
	var old_center := layout.offset+layout.direction_center(false)*layout.factor
	layout.configure_display(display,safe,cutouts)
	var new_center := layout.offset+layout.direction_center(false)*layout.factor
	var game := layout.game_rect(false)
	check(new_center.x<old_center.x-16.0,"camera strip reclaimed for left direction")
	check(layout.offset.x+game.position.x*layout.factor-(new_center.x+210.0*layout.factor)>=8.0,"camera fixture gains gap before game")
	check(layout.display_clear(cutouts),"left camera clear in both orientations")
	check(not layout.touch_allowed(Vector2(52,515)),"camera touch excluded")
	check(layout.touch_allowed(new_center),"direction center remains usable")
	check(game==layout.game_rect(true),"camera swap preserves game")
	var mirrored: Array[Rect2] = [Rect2(2296,490,104,50)]
	layout.configure_display(display,Rect2(0,0,2296,1080),mirrored)
	check(layout.width>2296.0 and layout.display_clear(mirrored),"right camera reclaimed and controls clear")
	check(not layout.touch_allowed(Vector2(2350,515)),"right camera touch excluded")
	var tall: Array[Rect2] = [Rect2(0,300,104,600)]
	layout.configure_display(display,safe,tall)
	check(layout.display_clear(tall),"large notch remains clear")
	var unknown: Array[Rect2] = []
	layout.configure_display(display,safe,unknown)
	check(is_equal_approx(layout.offset.x,104.0) and is_equal_approx(layout.width,2296.0),"unknown inset stays reserved")
	layout.configure_display(display,Rect2(104,24,2296,1020),cutouts)
	check(layout.offset.y>=24.0 and layout.offset.y+1080.0*layout.factor<=1044.01,"vertical safe insets preserved")
	# A cutout on one edge never authorizes reclaiming an unrelated edge inset.
	layout.configure_display(display,Rect2(104,0,2256,1080),cutouts)
	check(layout.offset.x+layout.width*layout.factor<=2360.01,"unrelated right inset stays reserved")

func _initialize() -> void:
	test_cutouts()
	for size in SIZES:
		for inset in [Vector2.ZERO,Vector2(64,24)]:
			var safe := Rect2(inset,size-inset-Vector2(24,12)) if inset!=Vector2.ZERO else Rect2(Vector2.ZERO,size)
			var layout := Layout.new()
			layout.configure(safe)
			for swapped in [false,true]:
				var game := layout.game_rect(swapped)
				var direction := layout.direction_rect(swapped)
				var fire := layout.fire_rect(swapped)
				var canvas := Rect2(0,0,layout.width,Layout.HEIGHT)
				check(is_equal_approx(game.size.x/game.size.y,4.0/3.0),"game aspect")
				check(is_equal_approx(game.get_center().x,layout.width*0.5),"game centered")
				check(is_equal_approx(layout.left_width,layout.right_width),"50/50")
				check(game==layout.game_rect(not swapped),"game stationary on swap")
				check(direction==layout.fire_rect(not swapped),"control swap")
				check(not game.intersects(direction) and not game.intersects(fire),"panels disjoint")
				check(layout.offset.y>=safe.position.y-0.01 and layout.offset.y+1080*layout.factor<=safe.end.y+0.01,"safe height")
				check(is_equal_approx(layout.width*layout.factor,safe.size.x),"safe width")
				if safe.size.x/safe.size.y>=1.6:
					check(is_equal_approx(layout.factor*1080,safe.size.y),"full safe height")
				var d := layout.visual_rect(true,swapped)
				var b := layout.visual_rect(false,swapped)
				var dh := layout.hit_region(true,swapped)
				var bh := layout.hit_region(false,swapped)
				check(canvas.encloses(d) and canvas.encloses(b),"visuals inside safe canvas")
				check(d.size==Vector2.ONE*420 and b.size==Vector2.ONE*220,"constant control sizes")
				check(dh.encloses(d) and bh.encloses(b),"touch targets contain visuals")
				check(dh.get_area()>d.get_area() and bh.get_area()>b.get_area(),"tolerant hit areas")
				check(not dh.intersects(bh),"exclusive gameplay touch owners")
				check(d.end.y<960 and b.end.y<960,"HUD clear")
				if layout.width>=2400.0:
					check(direction.encloses(d) and fire.encloses(b),"wide controls outside game")
				if layout.width<=1920.01:
					check(game.intersects(d),"narrow directional overlap")
				if layout.width<=1728.01:
					check(game.intersects(b),"narrow fire overlap")
				check(d.get_center().y==b.get_center().y and d.get_center().y==740.0,"common lower center")
				# Conservative distance from the rightmost control center to the
				# infinite line of the innermost decorative stripe. All other stripes lie further right.
				var right_control := d if swapped else b
				var slope := Layout.LOWER_STRIPE_RUN/Layout.LOWER_STRIPE_RISE
				var stripe_x := layout.width-Layout.LOWER_STRIPE_INSET+slope*(1080.0-right_control.get_center().y)
				var clearance := (stripe_x-right_control.get_center().x)/sqrt(1.0+slope*slope)-right_control.size.x*0.5
				check(clearance>=8.0,"diagonal stripe clearance in both orientations")
				var narrow := layout.left_width<240.0-0.001
				check(layout.aux_single_column()==narrow,"A4 explicit narrow fallback")
				var diameter := layout.aux_diameter(swapped)
				var hit_size := layout.aux_hit_size(swapped)
				check(diameter==(84.0 if narrow else 96.0) and hit_size==(96.0 if narrow else 108.0),"A4 fixed diameters and hit sizes")
				var p0 := layout.aux_center(0,swapped)
				var p1 := layout.aux_center(1,swapped)
				var p2 := layout.aux_center(2,swapped)
				var p3 := layout.aux_center(3,swapped)
				if narrow:
					check(p0.y==242.0 and p0.x==p1.x and p1.x==p2.x and p2.x==p3.x,"A4 single column")
					check(p1.y-p0.y-diameter==24.0 and p2.y-p1.y-diameter==24.0 and p3.y-p2.y-diameter==24.0,"A4 constant column gaps")
				else:
					check(p0.y==350.0 and p1.y==350.0 and p2.y==470.0 and p3.y==470.0,"A4 B row anchors")
					check(p1.x-p0.x-diameter==24.0 and p3.x-p2.x-diameter==24.0 and p2.y-p0.y-diameter==24.0,"A4 equal grid gaps")
				check(is_equal_approx((p0.x+p3.x)*0.5,fire.get_center().x),"A4 group centered")
				for i in range(4):
					var hit := layout.aux_rect(i,swapped)
					check(fire.encloses(hit),"aux fits")
					check(hit.position.y>=Layout.STRIPE_Y+3*(Layout.STRIPE_HEIGHT+Layout.STRIPE_GAP)-0.01,"aux below stripes")
					check(not hit.intersects(bh) and not hit.intersects(dh),"aux independent")
					for k in range(i):
						check(not hit.intersects(layout.aux_rect(k,swapped)),"aux disjoint")
	print("M3 layout failures: %d" % failures)
	quit(0 if failures==0 else 1)
