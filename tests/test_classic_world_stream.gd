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
	var section_two: Array = []
	var first_level_five_early: bool = false
	for n in range(1, 3201):
		var value := stream.advance()
		if value.road:
			roads += 1
		if expected.has(n):
			var actual := [value.rng,value.level,value.remaining,value.part,value.previous_pattern,
				value.pattern,value.island_state,int(value.road),int(value.light_land),value.checkpoint_seed]
			if actual != expected[n]:
				mismatches += 1
		if n >= 33 and n <= 64:
			section_two.append(value)
		if n == 129:
			first_level_five_early = value.early_width_limit
	check(mismatches == 0,"section/part state vectors")
	check(roads == 100,"one road per 32 streaming events")
	check(Stream.SECTION_LINES == 1024,"logical section spans 1024 lines")
	var restarted := Stream.new()
	restarted.restart_at(Stream.make_checkpoint(2,44334,43028))
	for expected_part in section_two:
		var actual_part := restarted.advance()
		check(actual_part.rng == expected_part.rng and actual_part.pattern == expected_part.pattern
			and actual_part.initial_family == expected_part.initial_family
			and actual_part.remaining == expected_part.remaining and actual_part.part == expected_part.part
			and actual_part.road == expected_part.road and actual_part.light_land == expected_part.light_land
			and actual_part.previous_pattern == expected_part.previous_pattern
			and actual_part.island_state == expected_part.island_state
			and actual_part.checkpoint_seed == expected_part.checkpoint_seed
			and actual_part.previous_checkpoint_seed == expected_part.previous_checkpoint_seed
			and actual_part.early_width_limit == expected_part.early_width_limit,"checkpoint regenerates section two")
	var current := Stream.make_checkpoint(5,7097,16747)
	var stayed := Stream.checkpoint_after_loss(current,1234,true,true,false,true)
	check(stayed.level == 5 and stayed.seed == 7097 and stayed.previous_seed == 16747,"same-color loss")
	stayed = Stream.checkpoint_after_loss(current,1234,true,false,false,false)
	check(stayed.level == 5 and stayed.seed == 7097 and stayed.previous_seed == 16747,"no road before section end")
	stayed = Stream.checkpoint_after_loss(current,1234,true,false,true,true)
	check(stayed.level == 5 and stayed.seed == 7097 and stayed.previous_seed == 16747,"road at section end")
	var advanced := Stream.checkpoint_after_loss(current,1234,true,false,true,false)
	check(advanced.level == 6 and advanced.seed == 1234 and advanced.previous_seed == 7097,"advance saved checkpoint")
	var rolled := Stream.checkpoint_after_loss(current,1234,true,false,false,true)
	check(rolled.level == 4 and rolled.seed == 16747 and rolled.previous_seed == 16747,"restore previous saved checkpoint")
	var at_max := Stream.make_checkpoint(48,100,200)
	advanced = Stream.checkpoint_after_loss(at_max,1234,true,false,true,false)
	check(advanced.level == 47 and advanced.seed == 1234 and advanced.previous_seed == 100,"maximum difficulty wraps forward")
	rolled = Stream.checkpoint_after_loss(advanced,4321,true,false,false,true)
	check(rolled.level == 48 and rolled.seed == 100,"maximum difficulty wraps backward")
	restarted.restart_at(current)
	check(first_level_five_early and not restarted.advance().early_width_limit,"width-limit flag differs on level five restart")
	# Returned objects are detached snapshots, not mutable internal state.
	var original := Stream.new()
	var twin := Stream.new()
	var detached := original.advance()
	twin.advance()
	detached.rng = 0
	detached.level = 48
	var saved := original.checkpoint()
	saved.seed = 0
	check(original.checkpoint().seed == 43028,"checkpoint snapshot is detached")
	check(original.advance().rng == twin.advance().rng,"part snapshot is detached")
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
	# Synthetic boundary tests of the channel-width substitution.
	check(Stream.resolve_family("boat",6,13,13,3)=="heli","island narrow")
	check(Stream.resolve_family("boat",6,10,10,3)=="boat","island exact threshold")
	check(Stream.resolve_family("boat",10,14,12,0)=="heli","bank narrow")
	check(Stream.resolve_family("boat",10,13,13,0)=="boat","bank exact threshold")
	check(Stream.resolve_family("boat",9,14,14,0)=="boat","straight equal pattern bypass")
	check(Stream.resolve_family("boat",9,14,7,0)=="heli","straight changing pattern")
	check(Stream.resolve_family("fuel",10,14,14,0)=="fuel","non-boat unchanged")
	var emitted := Stream.new()
	var swaps: int = 0
	for i in range(398):
		var event := emitted.advance()
		if event.initial_family != event.placed_family:
			swaps += 1
	check(swaps == 9,"first 398 parts substitute nine boats")
	print("M2 classic stream failures: %d" % failures)
	quit(0 if failures == 0 else 1)
