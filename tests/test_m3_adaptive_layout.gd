extends SceneTree
const Layout = preload("res://src/controls/adaptive_layout.gd")
const SIZES := [Vector2(1280,720),Vector2(1600,900),Vector2(1920,1080),Vector2(2160,1080),Vector2(2340,1080),Vector2(2400,1080),Vector2(2520,1080),Vector2(2560,1600)]
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures+=1
		push_error(label)

func _initialize() -> void:
	for anchor in [Vector2(1728,0.60),Vector2(1920,0.60),Vector2(2160,0.55),Vector2(2340,0.52),Vector2(2400,0.50),Vector2(2520,0.50)]:
		check(is_equal_approx(Layout.left_fraction(anchor.x),anchor.y),"approved aspect anchor")
	for size in SIZES:
		for inset in [Vector2.ZERO,Vector2(64,24)]:
			var safe := Rect2(inset,size-inset-Vector2(24,12)) if inset!=Vector2.ZERO else Rect2(Vector2.ZERO,size)
			var layout := Layout.new()
			layout.configure(safe)
			for swapped in [false,true]:
				var game := layout.game_rect(swapped)
				var direction := layout.direction_rect(swapped)
				var fire := layout.fire_rect(swapped)
				check(is_equal_approx(game.size.x/game.size.y,4.0/3.0),"game aspect")
				check(is_equal_approx(game.size.x+direction.size.x+fire.size.x,layout.width),"no horizontal gaps")
				check(not game.intersects(direction) and not game.intersects(fire) and not direction.intersects(fire),"disjoint panels")
				check(absf(layout.left_width/(layout.left_width+layout.right_width)-Layout.left_fraction(layout.width))<0.002,"adaptive distribution")
				check(layout.game_rect(false)==layout.game_rect(true),"game stationary on swap")
				check(layout.direction_rect(false)==layout.fire_rect(true) and layout.direction_rect(true)==layout.fire_rect(false),"only controls swap")
				var radii := Vector2(132,134)*layout.direction_scale(swapped)
				check(direction.encloses(Rect2(layout.direction_center(swapped)-radii,radii*2)),"direction fits")
				if layout.width>=2400.0:
					check(absf(game.get_center().x-layout.width*0.5)<=0.5,"wide game centered")
				check(layout.offset.y>=safe.position.y-0.01 and layout.offset.y+1080*layout.factor<=safe.end.y+0.01,"safe height")
				check(is_equal_approx(layout.width*layout.factor,safe.size.x),"safe width")
				var fire_box := Rect2(layout.fire_center(swapped)-Vector2(69,70),Vector2(138,140))
				check(fire.encloses(fire_box),"fire fits")
				for i in range(4):
					var hit := layout.aux_rect(i,swapped)
					check(fire.encloses(hit),"aux fits")
					check(hit.position.y>=Layout.STRIPE_Y+3*(Layout.STRIPE_HEIGHT+Layout.STRIPE_GAP),"aux below stripes")
					check(not hit.intersects(fire_box),"aux clear of fire")
					for k in range(i):
						check(not hit.intersects(layout.aux_rect(k,swapped)),"aux disjoint")
	print("M3 layout failures: %d" % failures)
	quit(0 if failures==0 else 1)
