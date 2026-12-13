extends SceneTree
## Product-only stream observations. Never reads the original replay.
const Stream = preload("res://src/classic_world_stream.gd")
const Placement = preload("res://src/domain/classic_object_placement.gd")
const Telemetry = preload("res://tests/classic_spawn_telemetry.gd")
const Motion = preload("res://src/domain/classic_enemy_motion.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or not args[1].is_valid_int() or FileAccess.file_exists(args[0]):
		push_error("usage: -- NEW_OUTPUT_FILE EVENT_COUNT")
		quit(1)
		return
	var count: int = args[1].to_int()
	if count < 1 or count > 100000:
		push_error("invalid event count")
		quit(1)
		return
	var output := FileAccess.open(args[0], FileAccess.WRITE)
	if output == null:
		push_error("cannot write stream output")
		quit(1)
		return
	var stream := Stream.new()
	for i in range(1, count + 1):
		var event := stream.advance()
		var p := Placement.place(event.placed_family,event.level,event.previous_pattern,event.pattern,
			event.island_state >= Stream.IslandState.ISLAND_ONLY,event.early_width_limit,event.rng & 255)
		var encoded := Telemetry.encode(p.x,p.left,p.scale)
		# Only the deterministic jet displacement on the first active frame.
		# This is not a full frame simulation or a replay of the movement PRNG.
		var observed_x: int = p.x
		if event.placed_family == "jet" and event.level > 1:
			observed_x = Motion.step(Motion.Shape.JET,p.x,p.left,false,false,false,0,true,event.level).x
		var observed := Telemetry.encode(observed_x,p.left,p.scale)
		output.store_line(JSON.stringify({"event":i,"level":event.level,"road":event.road,
			"light_land":event.light_land,"initial_family":event.initial_family,
			"placed_family":event.placed_family,"rng":event.rng,"pattern":event.pattern,
			"previous_pattern":event.previous_pattern,"island_state":event.island_state,
			"spawn_x":p.x,"spawn_left":p.left,"spawn_scale":p.scale,
			"spawn_coarse_x":encoded.x,"spawn_flags":encoded.y,
			"post_jet_coarse_x":observed.x,"post_jet_flags":observed.y}))
	output.close()
	print("Classic stream exported: %d events" % count)
	quit(0)
