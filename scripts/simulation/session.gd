extends RefCounted
## Tool-only deterministic session. No network, no synthetic game state.
const Model = preload("res://src/model.gd")
const View = preload("res://src/rendering/view_projection.gd")
const MAX_TICKS := 360000
const MAX_COMMANDS := 10000
var model: Model = Model.new()
var frame: int = 0

static func is_integer(value: Variant, lo: int, hi: int) -> bool:
	if not (value is int or value is float):
		return false
	var n := float(value)
	return is_finite(n) and n >= lo and n <= hi and n == floor(n)

static func is_axis(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and absf(float(value)) <= 1.0

static func validate(spec: Variant) -> String:
	if not spec is Dictionary:
		return "expected JSON object"
	if spec.size() != 3 or not is_integer(spec.get("version"), 1, 1):
		return "expected version, seed, commands (version 1)"
	if not is_integer(spec.get("seed"), 0, 2147483647):
		return "invalid seed"
	var commands: Variant = spec.get("commands")
	if not commands is Array or commands.is_empty() or commands.size() > MAX_COMMANDS:
		return "invalid command count"
	var total := 0
	for command in commands:
		if not command is Dictionary or command.size() != 4:
			return "expected ticks, steer, throttle, fire"
		if not is_integer(command.get("ticks"), 1, MAX_TICKS):
			return "invalid ticks"
		if not is_axis(command.get("steer")) or not is_axis(command.get("throttle")):
			return "invalid axis"
		if not command.get("fire") is bool:
			return "invalid fire"
		total += int(command.ticks)
		if total > MAX_TICKS:
			return "tick budget exceeded"
	return ""

func reset(seed: int) -> void:
	model = Model.new()
	model.reset(seed)
	frame = 0

func advance(steer: float, throttle: float, fire: bool) -> void:
	model.step(steer, throttle, fire)
	frame += 1

func observe(anchor: float = View.PLAYER_SCREEN_Y) -> Dictionary:
	var objects: Array[Dictionary] = []
	for key in model.blocks.keys():
		var obj: Dictionary = model.blocks[key]
		var y := View.screen_y(model.distance, float(obj.z), anchor)
		if y < 0.0 or y >= View.FIELD_HEIGHT:
			continue
		objects.append({"id":int(key),"kind":str(obj.kind),"x":model.object_x(obj),"y":y,"destroyed":model.destroyed.has(key)})
	var terrain: Array[Dictionary] = []
	for row in range(0, int(View.FIELD_HEIGHT), 4):
		var z := View.world_z(model.distance, float(row), anchor)
		terrain.append({"y":row,"river_width":model.lane_width(z),"island_width":model.island_width(z)})
	return {
		"frame":frame,"tick":model.tick,"seed":model.seed_value,
		"distance":model.distance,"x":model.x,"y":anchor,
		"vx":model.vx,"speed":model.speed,"fuel":model.fuel,"score":model.score,
		"lives":model.lives,"sector":model.sector,"ended":model.ended,
		"immune":model.immune,"projectile":{"active":model.shot_live,"x":model.shot.x,"y":View.screen_y(model.distance, model.shot.y, anchor)},
		"objects":objects,"terrain":terrain
	}
