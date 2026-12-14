extends SceneTree
## Exact RGBA comparison by default. V01 explicitly allows only old/new
## player-colored differences inside the known historical player footprint.
func player_region(size: Vector2i, name: String) -> Rect2i:
	var factor := minf(float(size.x)/1920.0,float(size.y)/1080.0)
	var offset := (Vector2(size)-Vector2(1920,1080)*factor)*0.5
	var x := 73.0 if name.ends_with("-flight.png") else 80.0
	var panel_x := 192.0 if name.ends_with("-swapped_pressed.png") else 288.0
	var center := offset+Vector2(panel_x+x*9.0,846.0)*factor
	var half := Vector2(31.5,39.0)*factor
	var first := Vector2i(floori(center.x-half.x),floori(center.y-half.y))
	var last := Vector2i(ceili(center.x+half.x),ceili(center.y+half.y))
	return Rect2i(first,last-first)

func rgb_at(bytes: PackedByteArray, i: int, r: int, g: int, b: int) -> bool:
	return bytes[i]==r and bytes[i+1]==g and bytes[i+2]==b and bytes[i+3]==255

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=2 and not (args.size()==3 and args[2] in ["v01-player","m204-panel"]):
		quit(1)
		return
	var allow_player := args.size()==3 and args[2]=="v01-player"
	var allow_panel := args.size()==3 and args[2]=="m204-panel"
	var names := DirAccess.get_files_at(args[0])
	var other := DirAccess.get_files_at(args[1])
	if names != other or names.size()!=18:
		push_error("Screen capture set mismatch")
		quit(1)
		return
	var accepted := 0
	var changed := 0
	for name in names:
		if not name.ends_with(".png"):
			quit(1)
			return
		var before := Image.load_from_file(args[0].path_join(name))
		var after := Image.load_from_file(args[1].path_join(name))
		if before==null or after==null or before.is_empty() or after.is_empty() or before.get_size()!=after.get_size():
			push_error("Invalid image pair: "+name)
			quit(1)
			return
		before.convert(Image.FORMAT_RGBA8)
		after.convert(Image.FORMAT_RGBA8)
		var a := before.get_data()
		var b := after.get_data()
		if a==b:
			accepted += 1
			print("PIXELS EXACT: "+name)
			continue
		changed += 1
		var count := 0
		var unexpected := 0
		var bounds := Rect2i()
		var region := player_region(before.get_size(),name)
		if allow_panel:
			var size := before.get_size()
			var factor := minf(float(size.x)/1920.0,float(size.y)/1080.0)
			var offset := (Vector2(size)-Vector2(1920,1080)*factor)*0.5
			var panel_x := 192.0 if name.ends_with("-swapped_pressed.png") else 288.0
			var origin := offset+Vector2(panel_x*factor,0)
			region=Rect2i(Vector2i(roundi(origin.x),roundi(origin.y)),Vector2i(roundi(1440*factor),roundi(1080*factor)))
		for y in range(before.get_height()):
			for x in range(before.get_width()):
				var i := (y*before.get_width()+x)*4
				if a[i]==b[i] and a[i+1]==b[i+1] and a[i+2]==b[i+2] and a[i+3]==b[i+3]:
					continue
				var pixel := Vector2i(x,y)
				var rect := Rect2i(pixel,Vector2i.ONE)
				bounds = rect if count==0 else bounds.merge(rect)
				count += 1
				if not ((allow_panel and region.has_point(pixel)) or (allow_player and region.has_point(pixel) and (rgb_at(a,i,255,225,91) or rgb_at(b,i,232,232,74)))):
					unexpected += 1
		if unexpected==0:
			accepted += 1
		print("PIXELS %s: %s count=%d unexpected=%d bounds=%s" % ["PASS" if unexpected==0 else "FAIL",name,count,unexpected,str(bounds)])
	if allow_panel:
		print("M204 screen comparison: %d/18 accepted, %d changed, only game panel allowed" % [accepted,changed])
	elif allow_player:
		print("M2 V01 screen comparison: %d/18 accepted, %d changed, only player allowed" % [accepted,changed])
	else:
		print("M2 pixel comparison: %d/18 identical" % accepted)
	quit(0 if accepted==18 and (not (allow_player or allow_panel) or changed>0) else 1)
