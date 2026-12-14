extends SceneTree
## QA: capture logical occupancy at the actual projection boundary. No native
## data enters the engine. Sampling does not alter contacts or simulation.
const Core = preload("res://src/domain/classic_frame_engine.gd")
const Provider = preload("res://src/domain/classic_object_projection.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")
const Field = preload("res://src/rendering/classic_field_raster.gd")
const ACTIONS := [Vector2i(0,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,0),
	Vector2i(-1,0),Vector2i(0,-1),Vector2i(1,1),Vector2i(-1,1),Vector2i(1,-1),
	Vector2i(-1,-1),Vector2i(0,1),Vector2i(1,0),Vector2i(-1,0),Vector2i(0,-1),
	Vector2i(1,1),Vector2i(-1,1),Vector2i(1,-1),Vector2i(-1,-1)]
var wanted: Dictionary = {}
var destination: String
var captured: int
var failed: bool

func project(s: Core.Snapshot) -> Raster.Frame:
	var frame := Provider.project(s)
	var tick: int = s.frame+1
	if wanted.has(tick):
		var path: String = destination.path_join(str(tick))
		var file := FileAccess.open(path+".masks",FileAccess.WRITE)
		if file==null:
			failed=true
			return frame
		for mask in [frame.terrain,frame.object,frame.player,frame.missile]:
			file.store_buffer(mask)
		file.close()
		var image := Field.render(s,frame)
		if image.save_png(path+".png")!=OK:
			failed=true
			return frame
		var slots: Array = []
		for slot in s.slots:
			slots.append([slot.previous_pattern,slot.pattern,slot.island,slot.light_land,slot.road,slot.shape,slot.x,slot.left,slot.scale,slot.bridge_blast])
		var rgb := FileAccess.open(path+".rgb",FileAccess.WRITE)
		if rgb==null:
			failed=true
			return frame
		rgb.store_buffer(image.get_data())
		rgb.close()
		var meta := FileAccess.open(path+".json",FileAccess.WRITE)
		if meta==null:
			failed=true
			return frame
		meta.store_string(JSON.stringify({"frame":tick,"mode":s.mode,"offset":s.offset,"slots":slots,"x":s.player.x,"banked":s.player.banked,"reflected":s.player.reflected,"missile_x":s.missile_x,"missile_y":s.missile_y,"bridge":s.effects.bridge}))
		meta.close()
		captured+=1
	return frame

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=3 or DirAccess.dir_exists_absolute(args[2]):
		push_error("Expected input JSON, sample frame JSON, new output directory")
		quit(1)
		return
	var input: Variant = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var samples: Variant = JSON.parse_string(FileAccess.get_file_as_string(args[1]))
	if not input is Dictionary or not samples is Array or samples.is_empty():
		quit(1)
		return
	var last: int = 0
	for value in samples:
		var tick: int = int(value)
		if tick<=last or tick>int(input["frames"]):
			quit(1)
			return
		wanted[tick]=true
		last=tick
	if DirAccess.make_dir_recursive_absolute(args[2])!=OK:
		quit(1)
		return
	destination=args[2]
	var core := Core.new(project,int(input["motion_seed"]),int(input["counter"]),int(input["reserves"]),bool(input["guided"]))
	var frame: int = 0
	for run in input["runs"]:
		var action: int = int(run[0])
		if action<0 or action>=18 or int(run[1])<1:
			quit(1)
			return
		for i in range(int(run[1])):
			var direction: Vector2i = ACTIONS[action]
			if not core.step(direction.x,direction.y,action==1 or action>=10) or failed:
				quit(1)
				return
			frame+=1
			if frame==last:
				print("Classic field samples: %d/%d" % [captured,wanted.size()])
				quit(0 if captured==wanted.size() else 1)
				return
	quit(1)
