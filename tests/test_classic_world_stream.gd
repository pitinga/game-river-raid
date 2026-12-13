extends SceneTree
const Stream = preload("res://src/classic_world_stream.gd")
var failures: int = 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	var stream := Stream.new()
	# Derived state vectors from an independent arithmetic walkthrough of the
	# section/part transitions. These are not emulator observations.
	var expected := {
		1:[20521,1,16,2,12,7,0,0,1,43028],
		2:[41043,1,16,1,7,7,0,0,1,43028],
		31:[54935,1,1,2,7,12,0,0,1,43028],
		32:[44334,1,1,1,12,12,0,1,0,43028],
		33:[23133,2,16,2,12,8,0,0,0,44334],
		35:[26998,2,15,2,8,6,0,0,0,44334],
		59:[50996,2,3,2,0,4,0,0,0,44334],
		64:[59039,2,1,1,12,12,0,1,1,44334],
		65:[52543,3,16,2,12,7,0,0,1,59039],
		128:[7097,4,1,1,12,12,0,1,1,16747],
		129:[14195,5,16,2,12,7,0,0,1,7097],
		1504:[59352,47,1,1,12,12,0,1,0,8160],
		1505:[53169,48,16,2,12,3,0,0,0,59352],
		1536:[4590,48,1,1,12,12,0,1,1,59352],
		1537:[9181,47,16,2,12,7,0,0,1,4590],
		1569:[54418,48,16,2,12,2,0,0,0,27209]}
	var roads: int = 0
	var mismatches: int = 0
	var first_section_two: Dictionary = {}
	for n in range(1, 3201):
		var value: Dictionary = stream.advance()
		if value.road:
			roads += 1
		if expected.has(n):
			var actual := [value.rng,value.level,value.remaining,value.part,value.previous_pattern,
				value.pattern,value.island_state,int(value.road),int(value.light_land),value.checkpoint_seed]
			if actual != expected[n]:
				mismatches += 1
		if n == 33:
			first_section_two = value.duplicate()
	check(mismatches == 0,"section/part state vectors")
	check(roads == 100,"one road per 32 streaming events")
	check(Stream.SECTION_LINES == 1024,"logical section spans 1024 lines")
	var restarted := Stream.new()
	restarted.reset(44334,2)
	var restart_part: Dictionary = restarted.advance()
	check(restart_part.rng == first_section_two.rng and restart_part.pattern == first_section_two.pattern
		and restart_part.initial_family == first_section_two.initial_family,"checkpoint regenerates first part")
	# Verify island transitions, including early-level caps and final closure.
	check(Stream.choose_pattern(0,10,2,0, true)==Vector2i(1,0),"begin island")
	check(Stream.choose_pattern(1,10,2,15,true)==Vector2i(3,8),"grow island and early cap")
	check(Stream.choose_pattern(3,10,6,63,false)==Vector2i(3,13),"island width cap")
	check(Stream.choose_pattern(3,2,6,255,false)==Vector2i(2,0),"close island")
	check(Stream.choose_pattern(2,1,6,255,false)==Vector2i(0,12),"bridge resets state")
	check(Stream.choose_pattern(2,9,6,63,false)==Vector2i(0,14),"leave island")
	# Independently enumerate all random bytes across every difficulty.
	var family_errors: int = 0
	for level in range(1,49):
		for high in range(256):
			for low in [0,64,128,255]:
				var want: String
				if high <= 126-2*level:
					want = "house" if low in [64,255] else "fuel"
				elif level < 3:
					want = "boat" if high%2 == 0 else "heli"
				else:
					want = ["boat","heli","boat","heli","jet","boat","heli","heli"][high%8]
				if Stream.choose_family(false,10,1,level,high*256+low)!=want:
					family_errors += 1
	check(family_errors == 0,"object family selection")
	check(Stream.choose_family(false,16,2,48,65535)=="house","first part house")
	check(Stream.choose_family(true,1,1,48,65535)=="bridge","road priority")
	print("M2 classic stream failures: %d" % failures)
	quit(0 if failures == 0 else 1)
