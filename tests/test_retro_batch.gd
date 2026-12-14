extends SceneTree
const PANEL := Vector2i(1440,1080)
const BG := Color("#101820")
const CASES := {"boat":"composite_boat","boat_reflected":"composite_boat_reflected","helicopter":"composite_heli","helicopter_reflected":"composite_heli_reflected","helicopter_phase1":"composite_heli_phase1","helicopter_phase1_reflected":"composite_heli_phase1_reflected","enemy_jet":"composite_jet","fuel":"composite_fuel","house":"composite_house","bridge_intact":"composite_bridge","bridge_open":"composite_bridge_open","projectile":"composite_projectile","blast_early":"composite_blast_early","blast_late":"composite_blast_late"}
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures+=1
		print("M204 FAIL: "+label)

func load_image(folder: String, name: String) -> Image:
	var result := Image.load_from_file(folder.path_join(name+".png"))
	assert(result!=null and not result.is_empty() and result.get_size()==PANEL)
	result.convert(Image.FORMAT_RGBA8)
	return result

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1:
		quit(1)
		return
	var folder := args[0]
	var empty := load_image(folder,"composite_empty")
	for name in CASES:
		var isolated := load_image(folder,name)
		var integrated := load_image(folder,CASES[name])
		var mismatched := 0
		var ink := 0
		# All fixtures share logical center (80,80). Only the entity region is
		# expected to change; outside it the same synthetic scene is rendered.
		var region := Rect2i(0,384,1440,192)
		for y in range(region.position.y,region.end.y):
			for x in range(region.position.x,region.end.x):
				var c := isolated.get_pixel(x,y)
				if c!=BG:
					ink+=1
					if c!=integrated.get_pixel(x,y):
						mismatched+=1
				elif integrated.get_pixel(x,y)!=empty.get_pixel(x,y):
					mismatched+=1
		check(ink>0 and mismatched==0,str(name)+" isolated/composed pixels")
		print("M204 entity %s ink=%d mismatched=%d" % [name,ink,mismatched])
	for pair in [["boat","boat_reflected"],["helicopter","helicopter_reflected"],["helicopter_phase1","helicopter_phase1_reflected"],["enemy_jet","enemy_jet_reflected"]]:
		var left := load_image(folder,pair[0])
		var right := load_image(folder,pair[1])
		left.flip_x()
		check(left.get_data()==right.get_data() and load_image(folder,pair[0]).get_data()!=right.get_data(),"mirror "+str(pair[0]))
	var hud := load_image(folder,"hud_full")
	var low := load_image(folder,"hud_low")
	var empty_hud := load_image(folder,"hud_empty")
	check(hud.get_pixel(5,970).is_equal_approx(Color("#8e8e8e")),"HUD gray")
	check(hud.get_data()!=low.get_data() and low.get_data()!=empty_hud.get_data(),"HUD varies")
	for name in ["hud_full","hud_low","hud_empty","hud_reference","hud_reference_low","hud_reference_mid","hud_reference_full"]:
		var a := load_image(folder,name)
		var b := load_image(folder,"composite_"+name)
		check(a.get_region(Rect2i(0,960,1440,120)).get_data()==b.get_region(Rect2i(0,960,1440,120)).get_data(),"HUD composed "+name)
	var terrain := load_image(folder,"terrain")
	var flash := load_image(folder,"terrain_flash")
	check(terrain.get_pixel(720,400).is_equal_approx(Color("#2d32b8")) and flash.get_pixel(720,400).is_equal_approx(Color("#a71a1a")),"water/flash palette")
	check(terrain.get_pixel(5,400).is_equal_approx(Color("#6e9c42")),"land palette")
	# Independently check selected raster points, not just matching composition.
	var fuel_art := load_image(folder,"fuel")
	check(fuel_art.get_pixel(711,417).is_equal_approx(BG),"fuel F top cutout")
	check(fuel_art.get_pixel(711,447).is_equal_approx(Color("#d6d6d6")),"fuel U upper separator")
	var bridge := load_image(folder,"bridge_intact")
	check(bridge.get_pixel(720,405).is_equal_approx(BG),"bridge outer water gap")
	check(bridge.get_pixel(720,423).is_equal_approx(Color("#7c2c00")),"bridge deck end cap")
	check(bridge.get_pixel(720,477).is_equal_approx(Color("#bbbb35")),"bridge middle stripe")
	check(load_image(folder,"bridge_open").get_pixel(720,477).is_equal_approx(BG),"bridge open center")
	# Bridge context at a real generated checkpoint, not a wide river fixture.
	var context := load_image(folder,"composite_bridge_context")
	var open_context := load_image(folder,"composite_bridge_context_open")
	var red_context := load_image(folder,"composite_bridge_context_flash")
	check(context.get_pixel(20,390).is_equal_approx(Color("#6e9c42")) and context.get_pixel(20,570).is_equal_approx(Color("#355f18")),"bridge palette transition across checkpoint")
	check(open_context.get_pixel(720,480).is_equal_approx(Color("#2d32b8")) and red_context.get_pixel(720,480).is_equal_approx(Color("#a71a1a")),"bridge opening follows water color")
	check(open_context.get_pixel(575,480).is_equal_approx(Color("#e8e84a")) and open_context.get_pixel(576,480).is_equal_approx(Color("#2d32b8")) and open_context.get_pixel(863,480).is_equal_approx(Color("#2d32b8")) and open_context.get_pixel(864,480).is_equal_approx(Color("#e8e84a")),"bridge opening 32 logical units")
	# Number cells: actual visible horizontal gaps for sample lives 3 and score 004910.
	check(hud.get_pixel(519,1008).is_equal_approx(Color("#e8e84a")) and hud.get_pixel(520,1008).is_equal_approx(Color("#8e8e8e")),"lives right edge aligned")
	check(hud.get_pixel(919,1008).is_equal_approx(Color("#e8e84a")) and hud.get_pixel(918,1008).is_equal_approx(Color("#8e8e8e")),"score left edge aligned")
	# Check the measured native gauge bounds and a matched fuel state.
	var matched_hud := load_image(folder,"hud_reference")
	check(matched_hud.get_pixel(10,960)==Color.BLACK and matched_hud.get_pixel(10,966).is_equal_approx(Color("#8e8e8e")),"HUD single logical separator")
	var gauge := Rect2i(544,975,351,90)
	var needle := Rect2i(778,999,18,60)
	var gauge_errors := 0
	var yellow_count := 0
	for y in range(gauge.position.y,gauge.end.y):
		for x in range(gauge.position.x,gauge.end.x):
			var c := matched_hud.get_pixel(x,y)
			if c==Color("#fcfc54"):
				yellow_count+=1
			if needle.has_point(Vector2i(x,y)) and c!=Color("#fcfc54"):
				gauge_errors+=1
			if (x<gauge.position.x+9 or x>=gauge.end.x-9 or y<gauge.position.y+6 or y>=gauge.end.y-6) and c!=Color.BLACK:
				gauge_errors+=1
	check(gauge_errors==0 and yellow_count==1080,"native gauge frame and matched fuel needle")
	# Compare every gauge raster pixel at the three other measured needle positions.
	# The high reference has no needle/marking overlap, so it exposes the entire fixed black mask.
	for spec in [["hud_reference_low",10,20],["hud_reference_mid",18,16],["hud_reference_full",34,19]]:
		var sample := load_image(folder,str(spec[0]))
		var needle_start := 544+int(spec[1])*9
		var count := 0
		var differences := 0
		for y in range(gauge.position.y,gauge.end.y):
			for x in range(gauge.position.x,gauge.end.x):
				var expected := Color("#8e8e8e")
				if matched_hud.get_pixel(x,y)==Color.BLACK:
					expected=Color.BLACK
				elif x>=needle_start and x<needle_start+18 and y>=999 and y<1059:
					expected=Color("#fcfc54")
				var actual := sample.get_pixel(x,y)
				if actual!=expected:
					differences+=1
				if actual==Color("#fcfc54"):
					count+=1
		check(differences==0 and count==int(spec[2])*54,"gauge marking priority "+str(spec[0]))
	var pause := load_image(folder,"composite_pause")
	var terminal := load_image(folder,"composite_end")
	# Actual GL raster: field is 1440x960; black panel is 600x160.
	var isolated_pause := load_image(folder,"overlay_pause")
	var running := load_image(folder,"composite")
	var panel := Rect2i(420,400,600,160)
	var ink := Rect2i()
	var ink_count := 0
	var invalid := 0
	var changed_outside := 0
	for y in range(PANEL.y):
		for x in range(PANEL.x):
			var point := Vector2i(x,y)
			var c := isolated_pause.get_pixel(x,y)
			if panel.has_point(point):
				if c==Color("#ff0000"):
					var pixel := Rect2i(point,Vector2i.ONE)
					ink=ink.merge(pixel) if ink_count>0 else pixel
					ink_count+=1
				elif c!=Color.BLACK:
					invalid+=1
				if pause.get_pixel(x,y)!=c:
					invalid+=1
			else:
				if c!=BG:
					invalid+=1
				if pause.get_pixel(x,y)!=running.get_pixel(x,y):
					changed_outside+=1
	check(invalid==0,"pause single black panel and red lettering")
	check(ink==Rect2i(604,452,232,56),"pause actual ink centered on both axes")
	check(ink_count==5184,"pause only five intended glyphs")
	check(changed_outside==0,"pause preserves scene outside panel")
	check(terminal.get_pixel(720,891).is_equal_approx(Color("#2d32b8")),"terminal no player")
	check(load_image(folder,"overlay_end").get_pixel(720,480).is_equal_approx(BG),"terminal no modal")
	print("M204 batch: %d entity comparisons, %d failures" % [CASES.size(),failures])
	quit(0 if failures==0 else 1)
