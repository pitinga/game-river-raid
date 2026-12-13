extends SceneTree
const Placement = preload("res://src/domain/classic_object_placement.gd")
const Stream = preload("res://src/classic_world_stream.gd")
const Telemetry = preload("res://tests/classic_spawn_telemetry.gd")
var failures: int = 0

func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		push_error(label)

func check_placement(family: String, level: int, previous: int, current: int,
		island: bool, early: bool, low: int, x: int, left: bool, scale: int) -> void:
	var actual := Placement.place(family, level, previous, current, island, early, low)
	check(actual.x == x and actual.left == left and actual.scale == scale,
		"placement %s level %d patterns %d/%d low %d" % [family, level, previous, current, low])

func _initialize() -> void:
	check_placement("bridge",1,12,12,false,true,255,63,false,4)
	check_placement("house",1,7,7,false,true,15,24,false,2)
	check_placement("house",1,7,7,false,true,16,118,false,2)
	check_placement("house",1,7,7,false,true,255,133,true,2)
	check_placement("house",6,4,5,false,false,0,132,false,2)
	check_placement("house",6,5,4,true,false,128,71,true,2)
	check_placement("house",6,0,4,true,false,0,143,false,2)
	check_placement("boat",1,7,7,false,true,63,91,false,2)
	check_placement("heli",1,7,7,false,true,63,100,false,1)
	check_placement("fuel",5,7,7,false,false,255,106,false,1)
	check_placement("boat",6,8,10,false,false,128,84,true,2)
	check_placement("fuel",6,8,10,false,false,128,95,false,1)
	check_placement("heli",6,8,10,true,false,0,30,true,1)
	check_placement("heli",6,8,10,true,false,128,122,false,1)
	check_placement("fuel",6,0,0,true,false,128,135,false,1)
	check(Telemetry.encode(14,false,1) == Vector2i(1,112),"coarse boundary")
	check(Telemetry.encode(13,false,1) == Vector2i(0,144),"fine boundary")
	var stream := Stream.new()
	var fingerprint: int = 0x811c9dc5
	for i in range(398):
		var event := stream.advance()
		var p := Placement.place(event.placed_family,event.level,event.previous_pattern,event.pattern,
			event.island_state >= Stream.IslandState.ISLAND_ONLY,event.early_width_limit,event.rng & 255)
		var encoded := Telemetry.encode(p.x,p.left,p.scale)
		for value in [p.x,encoded.x,encoded.y]:
			fingerprint = ((fingerprint ^ int(value)) * 16777619) & 0xffffffff
	check(fingerprint == 0x2fa75c44,"independent nominal spawn reconstruction fingerprint")
	print("M2 classic placement fingerprint: %08x" % fingerprint)
	print("M2 classic placement failures: %d" % failures)
	quit(0 if failures == 0 else 1)
