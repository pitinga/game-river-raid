extends SceneTree
const Model = preload("res://src/model.gd")
const FIELDS := ["seed_value", "distance", "x", "vx", "speed", "fuel", "score", "lives", "sector", "tick", "next_bonus", "immune", "shot", "shot_live", "blocks", "destroyed", "rewarded", "ended", "paused"]

func snapshot(model: Model) -> Dictionary:
	var result := {}
	for field in FIELDS:
		result[field] = model.get(field)
	return result.duplicate(true)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		quit(1)
		return
	var records: Array[Dictionary] = []
	var model: Model = Model.new()
	for seed in [1982, 42, 2026]:
		model.reset(seed)
		records.append(snapshot(model))
		for i in range(720):
			var steer := float((floori(float(i) / 37.0)) % 3 - 1)
			var throttle := float((floori(float(i) / 53.0)) % 3 - 1)
			model.step(steer, throttle, i % 11 < 5)
			records.append(snapshot(model))
	# Synthetic seam, depletion, pause and reset scenarios: same inputs on both revisions.
	model.reset(1982)
	model.distance = 475.0
	model.fuel = 75.0
	model.ensure_buffer()
	for i in range(60):
		model.step(0.0, 0.0, true)
		records.append(snapshot(model))
	model.paused = true
	model.step(1.0, 1.0, true)
	records.append(snapshot(model))
	model.paused = false
	model.fuel = 0.01
	model.step(0.0, 0.0, false)
	records.append(snapshot(model))
	model.reset(1982)
	records.append(snapshot(model))
	var file := FileAccess.open(args[0], FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify(records, "", true, true))
	file.close()
	print("M2 model characterization: %d snapshots" % records.size())
	quit(0)
