extends SceneTree
## Offline product-only export from a completed candidate JSONL trace.
## Does not read reference PCM, original state, ROM, or expected commands.
const Synth = preload("res://src/audio/classic_audio_synth.gd")

func command(value: Variant) -> Vector3i:
	if not value is Array or value.size()!=3:
		return Vector3i(-1,-1,-1)
	for v in value:
		if not (v is float or v is int) or float(v)!=floorf(float(v)) or v<0 or v>31:
			return Vector3i(-1,-1,-1)
	return Vector3i(int(value[0]),int(value[1]),int(value[2]))

func fail(message: String) -> void:
	push_error(message)
	quit(1)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=3 or not args[2].is_valid_int() or int(args[2])<1 or FileAccess.file_exists(args[1]):
		fail("Expected candidate JSONL, new PCM output path, expected frame count")
		return
	var input := FileAccess.open(args[0],FileAccess.READ)
	if input==null:
		fail("Missing candidate input")
		return
	var output := FileAccess.open(args[1],FileAccess.WRITE)
	if output==null:
		fail("Cannot open PCM output")
		return
	var synth := Synth.new()
	var frame: int = 0
	while input.get_position()<input.get_length():
		var row: Variant = JSON.parse_string(input.get_line())
		frame+=1
		if not row is Dictionary or row.get("frame")!=frame or row.get("engine_frame")!=frame or row.get("faulted")!=false or frame>int(args[2]):
			fail("Invalid candidate frame sequence")
			return
		var c0 := command(row.get("channel0"))
		var c1 := command(row.get("channel1"))
		if not Synth.valid(c0) or not Synth.valid(c1):
			fail("Invalid channel command")
			return
		output.store_buffer(synth.render_reference_tick(c0,c1))
	if frame!=int(args[2]):
		fail("Incomplete candidate trace")
		return
	output.close()
	print("Classic audio PCM: %d frames, %d samples" % [frame,frame*Synth.REFERENCE_SAMPLES])
	quit(0)
