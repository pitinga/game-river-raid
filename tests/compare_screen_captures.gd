extends SceneTree
## Compare decoded RGBA bytes, never use a visual tolerance or PNG compression identity.
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2:
		quit(1)
		return
	var names := DirAccess.get_files_at(args[0])
	var other := DirAccess.get_files_at(args[1])
	if names != other or names.size() != 18:
		push_error("Screen capture set mismatch")
		quit(1)
		return
	var different := 0
	for name in names:
		if not name.ends_with(".png"):
			quit(1)
			return
		var before := Image.load_from_file(args[0].path_join(name))
		var after := Image.load_from_file(args[1].path_join(name))
		if before == null or after == null or before.is_empty() or after.is_empty() or before.get_size() != after.get_size():
			push_error("Invalid image pair: " + name)
			quit(1)
			return
		before.convert(Image.FORMAT_RGBA8)
		after.convert(Image.FORMAT_RGBA8)
		var a := before.get_data()
		var b := after.get_data()
		if a == b:
			print("PIXELS PASS: " + name)
			continue
		different += 1
		var count := 0
		var bounds := Rect2i()
		var max_delta := 0
		for y in range(before.get_height()):
			for x in range(before.get_width()):
				var i := (y * before.get_width() + x) * 4
				var delta := maxi(maxi(absi(int(a[i])-int(b[i])),absi(int(a[i+1])-int(b[i+1]))),maxi(absi(int(a[i+2])-int(b[i+2])),absi(int(a[i+3])-int(b[i+3]))))
				if delta > 0:
					var pixel := Rect2i(x,y,1,1)
					bounds = pixel if count == 0 else bounds.merge(pixel)
					count += 1
					max_delta = maxi(max_delta,delta)
		print("PIXELS FAIL: %s count=%d bounds=%s max_channel_delta=%d" % [name,count,str(bounds),max_delta])
	print("M2 pixel comparison: %d/18 identical" % (18-different))
	quit(0 if different == 0 else 1)
