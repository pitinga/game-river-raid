extends SceneTree
const Layout = preload("res://src/controls/adaptive_layout.gd")
const SIZES := [Vector2(1280,720),Vector2(1600,900),Vector2(1920,1080),Vector2(2160,1080),Vector2(2340,1080),Vector2(2400,1080),Vector2(2520,1080),Vector2(2640,1080),Vector2(2560,1600),Vector2(2048,1536)]
var failures := 0
func check(ok: bool, label: String) -> void:
	if not ok:
		failures+=1
		push_error(label)

func _initialize() -> void:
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
				for i in range(4):
					var hit := layout.aux_rect(i,swapped)
					check(fire.encloses(hit),"aux fits")
					check(hit.position.y>=Layout.STRIPE_Y+3*(Layout.STRIPE_HEIGHT+Layout.STRIPE_GAP)-0.01,"aux below stripes")
					check(not hit.intersects(bh) and not hit.intersects(dh),"aux independent")
					for k in range(i):
						check(not hit.intersects(layout.aux_rect(k,swapped)),"aux disjoint")
	print("M3 layout failures: %d" % failures)
	quit(0 if failures==0 else 1)
