extends SceneTree
## Private QA adapter: only digital commands and explicit initial configuration.
## No access to original state, results, masks, rewards or trajectory corrections.
const Core = preload("res://src/domain/classic_frame_engine.gd")
const Provider = preload("res://src/domain/classic_object_projection.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")
const Field = preload("res://src/rendering/classic_field_raster.gd")
const ACTIONS := [Vector2i(0,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,0),
	Vector2i(-1,0),Vector2i(0,-1),Vector2i(1,1),Vector2i(-1,1),Vector2i(1,-1),
	Vector2i(-1,-1),Vector2i(0,1),Vector2i(1,0),Vector2i(-1,0),Vector2i(0,-1),
	Vector2i(1,1),Vector2i(-1,1),Vector2i(1,-1),Vector2i(-1,-1)]

var field_output: FileAccess
var field_frames: int
var field_failed: bool

func project(s: Core.Snapshot) -> Raster.Frame:
	var frame := Provider.project(s)
	if field_output!=null:
		field_output.store_buffer(Field.render(s,frame).get_data())
		field_frames+=1
		if field_output.get_error()!=OK:
			field_failed=true
	return frame

func fail(message: String) -> void:
	push_error(message)
	quit(1)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() not in [2,3]:
		fail("expected input, new state output, optional new RGB stream output")
		return
	if FileAccess.file_exists(args[1]):
		fail("output already exists")
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	if not data is Dictionary or not data.has("runs") or not data.has("frames"):
		fail("invalid input")
		return
	if args.size()==3:
		if args[1]==args[2] or FileAccess.file_exists(args[2]):
			fail("RGB output already exists or aliases state output")
			return
		field_output=FileAccess.open(args[2],FileAccess.WRITE)
		if field_output==null:
			fail("cannot create RGB stream")
			return
	var core := Core.new(project,int(data["motion_seed"]),int(data["counter"]),int(data["reserves"]),bool(data["guided"]))
	var output := FileAccess.open(args[1],FileAccess.WRITE)
	if output==null:
		fail("cannot create output")
		return
	var frame: int = 0
	var prior_score: int = 0
	for run in data["runs"]:
		var action: int = int(run[0])
		var ticks: int = int(run[1])
		if action<0 or action>=18 or ticks<1 or ticks>360000:
			fail("invalid action run")
			return
		for i in range(ticks):
			var direction: Vector2i = ACTIONS[action]
			if not core.step(direction.x,direction.y,action==1 or action>=10) or field_failed:
				fail("candidate step failed at frame %d" % (frame+1))
				return
			frame+=1
			var s := core.snapshot()
			var ids: Array[int] = []
			for slot in s.slots:
				ids.append(slot.shape)
			var slots: Array = []
			for slot in s.slots:
				slots.append([slot.x,slot.left,slot.scale,slot.activated,slot.patrol,slot.bridge_blast,slot.light_land,slot.road,slot.island,slot.previous_pattern,slot.pattern])
			var row := {"frame":frame,"action":action,"engine_frame":s.frame,
				"mode":s.mode,"x":s.player.x,"speed":s.player.speed,
				"acceleration":s.player.acceleration,"missile":s.missile_y,
				"fuel":s.fuel,"level":s.level,"offset":s.offset,
				"ids":ids,"score":s.score,"reward":s.score-prior_score,
				"reserves":s.reserves,"faulted":s.faulted,
				"slots":slots,"phase":s.phase,"terminal":s.terminal_observed,
				"observed_pose":s.observed_pose,"lives":s.aircraft_remaining,
				"banked":s.player.banked,"reflected":s.player.reflected,
				"counter":s.frame_counter,"motion_rng":s.motion_rng,"rng":s.rng,
				"bridge":s.effects.bridge,"sound":s.effects.sound,"sound_count":s.effects.sound_count,
				"blast":s.effects.blast,"shot":s.effects.shot,
				"channel0":[s.effects.channel0.x,s.effects.channel0.y,s.effects.channel0.z],
				"channel1":[s.effects.channel1.x,s.effects.channel1.y,s.effects.channel1.z],
				"fraction":s.player.fraction,"scroll_fraction":s.scroll_fraction,"missile_x":s.missile_x}
			prior_score=s.score
			output.store_line(JSON.stringify(row))
	output.close()
	if field_output!=null:
		field_output.close()
		if field_frames!=frame:
			fail("RGB projection coverage mismatch")
			return
	if frame!=int(data["frames"]):
		fail("candidate frame count mismatch")
		return
	print("Classic replay candidate frames: %d" % frame)
	quit(0)
