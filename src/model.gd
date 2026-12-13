extends RefCounted
## Independent behavioral prototype. World units are normalized arcade coordinates.
const W: float = 160.0
## World-space budgets, independent of camera geometry.
const BUFFER_FORWARD: float = 224.0
const PROJECTILE_MAX_AHEAD: float = 147.0
const BLOCK: float = 32.0
const SECTION: float = 512.0
const STEP: float = 1.0 / 60.0
const PLAYER_HALF := Vector2(3.5, 6.5)
const FUEL_HALF := Vector2(3.5, 9.0)
const SCORES := {"boat":30, "heli":60, "jet":100, "bridge":500}
var seed_value: int = 1982
var distance: float = 0.0
var x: float = 80.0
var vx: float = 0.0
var speed: float = 60.0
var fuel: float = 100.0
var score: int = 0
var lives: int = 3
var sector: int = 1
var tick: int = 0
var next_bonus: int = 10000
var immune: float = 0.0
var shot: Vector2 = Vector2.ZERO
var shot_live: bool = false
var blocks: Dictionary = {}
var destroyed: Dictionary = {}
var rewarded: Dictionary = {}
var ended: bool = false
var paused: bool = false

func reset(new_seed: int = 1982) -> void:
	seed_value = new_seed
	distance = 0.0
	x = 80.0
	vx = 0.0
	speed = 60.0
	fuel = 100.0
	score = 0
	lives = 3
	sector = 1
	tick = 0
	next_bonus = 10000
	immune = 0.0
	shot_live = false
	blocks.clear()
	destroyed.clear()
	rewarded.clear()
	ended = false
	paused = false
	ensure_buffer()

func section_at(z: float) -> int:
	return maxi(1, floori(z / SECTION) + 1)

func random_for(index: int, salt: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, index, salt])
	return rng

func boundary_width(index: int) -> float:
	if index <= 0:
		return 72.0
	var level := section_at(float(index) * BLOCK)
	var slot := posmod(index, 16)
	if slot == 15 or slot == 0:
		return 56.0
	if level % 2 == 1:
		return 72.0
	var rng := random_for(index, 1)
	return rng.randf_range(maxf(40.0, 64.0 - (level - 2) * 3.0), 112.0)

func lane_width(z: float) -> float:
	var i := floori(z / BLOCK)
	var t := smoothstep(0.0, 1.0, z / BLOCK - float(i))
	var width := lerpf(boundary_width(i), boundary_width(i + 1), t)
	var bridge_z := floorf(z / SECTION) * SECTION + SECTION - 16.0
	var previous_bridge := bridge_z - SECTION
	var gap := minf(absf(z - bridge_z), absf(z - previous_bridge))
	var blend := 1.0 - smoothstep(4.0, 26.0, gap)
	if z >= 0.0:
		width = lerpf(width, 32.0, blend)
	return width

func island_width(z: float) -> float:
	var level := section_at(z)
	if z < 0.0 or level < 4 or level % 2 == 1:
		return 0.0
	var local_z := fposmod(z, SECTION)
	return 16.0 * (1.0 - smoothstep(16.0, 60.0, absf(local_z - 256.0)))

func safe_x(px: float, z: float, half: float) -> bool:
	var w := lane_width(z) * 0.5
	var island := island_width(z) * 0.5
	if absf(px - 80.0) + half > w:
		return false
	return island <= 0.0 or absf(px - 80.0) - half >= island

func make_block(i: int) -> Dictionary:
	var z := float(i) * BLOCK + 16.0
	var level := section_at(z)
	var slot := posmod(i, 16)
	var rng := random_for(i, 2)
	var kind := "house"
	if i < 0:
		kind = "house"
	elif slot == 15:
		kind = "bridge"
	elif slot == 0:
		kind = "house"
	elif slot == 3 or (slot == 10 and level < 9):
		kind = "fuel"
	else:
		var enemy_chance := minf(0.88, 0.50 + float(level - 1) * 0.012)
		if rng.randf() < enemy_chance:
			var roll := rng.randf()
			kind = "jet" if level >= 3 and roll < 0.13 else ("boat" if roll < 0.56 else "heli")
		elif rng.randf() < 0.50:
			kind = "fuel"
	var half := object_half(kind)
	var lane := lane_width(z) * 0.5 - half.x - 2.0
	var side := -1.0 if rng.randf() < 0.5 else 1.0
	var island := island_width(z) * 0.5
	var min_offset := island + half.x + 1.0 if island > 0.0 else 0.0
	if kind != "bridge" and kind != "house" and lane < min_offset:
		kind = "house"
	var ox := 80.0 + side * rng.randf_range(min_offset, maxf(min_offset, lane))
	if kind == "bridge":
		ox = 80.0
	elif kind == "house":
		ox = 80.0 + side * minf(73.0, lane_width(z) * 0.5 + 9.0)
	return {"id":i, "kind":kind, "z":z, "x":ox, "side":side, "phase":rng.randf(), "level":level}

func object_half(kind: String) -> Vector2:
	match kind:
		"boat": return Vector2(8.0, 4.0)
		"heli": return Vector2(4.0, 5.0)
		"jet": return Vector2(4.0, 4.0)
		"fuel": return FUEL_HALF
		"bridge": return Vector2(16.0, 4.0)
		"house": return Vector2(6.0, 5.0)
	return Vector2.ZERO

func ensure_buffer() -> void:
	var lo := floori((distance - 64.0) / BLOCK)
	var hi := floori((distance + BUFFER_FORWARD) / BLOCK)
	for i in range(lo, hi + 1):
		if not blocks.has(i):
			blocks[i] = make_block(i)
	for key in blocks.keys():
		if int(key) < lo or int(key) > hi:
			blocks.erase(key)
	# Retain score ledger only for the current and previous checkpoint.
	var oldest := (sector - 2) * 16
	for key in destroyed.keys():
		if int(key) < oldest:
			destroyed.erase(key)
	for key in rewarded.keys():
		if int(key) < oldest:
			rewarded.erase(key)

func object_x(o: Dictionary) -> float:
	var kind: String = o.kind
	var level: int = o.level
	if kind == "jet" and level >= 3:
		return fposmod(float(tick) + float(o.phase) * W, W)
	if (kind == "boat" or kind == "heli") and level >= 2:
		var half := object_half(kind).x
		var w := lane_width(float(o.z)) * 0.5 - half - 2.0
		var island := island_width(float(o.z)) * 0.5
		var left := 80.0 - w
		var right := 80.0 + w
		if island > 0.0:
			if float(o.side) < 0.0:
				right = 80.0 - island - half - 1.0
			else:
				left = 80.0 + island + half + 1.0
		if right > left:
			var span := right - left
			return left + pingpong(float(tick) * 0.5 + float(o.phase) * span * 2.0, span)
	return float(o.x)

func add_points(id: int, value: int) -> void:
	if not rewarded.has(id):
		rewarded[id] = true
		score += value
		if score >= next_bonus:
			lives = mini(lives + 1, 5)
			next_bonus += 10000

func lose() -> void:
	lives -= 1
	shot_live = false
	if lives <= 0:
		ended = true
		return
	distance = float(sector - 1) * SECTION
	x = 80.0
	vx = 0.0
	speed = 60.0
	fuel = 100.0
	immune = 1.0
	for key in destroyed.keys():
		if int(key) >= (sector - 1) * 16:
			destroyed.erase(key)
	ensure_buffer()

func step(steer: float, throttle: float, fire: bool) -> void:
	if ended or paused:
		return
	tick += 1
	_advance_flight(steer, throttle)
	_update_projectile(fire)
	if _apply_contacts_and_fuel():
		return
	_advance_checkpoint()

func _advance_flight(steer: float, throttle: float) -> void:
	var target_speed := lerpf(60.0, 120.0, throttle) if throttle >= 0.0 else lerpf(60.0, 30.0, -throttle)
	speed = move_toward(speed, target_speed, 90.0 * STEP)
	vx = move_toward(vx, clampf(steer, -1.0, 1.0) * 60.0, 180.0 * STEP)
	x = clampf(x + vx * STEP, PLAYER_HALF.x, W - PLAYER_HALF.x)
	distance += speed * STEP
	immune = maxf(0.0, immune - STEP)
	ensure_buffer()

func _update_projectile(fire: bool) -> void:
	if fire and not shot_live:
		shot = Vector2(x, distance + PLAYER_HALF.y + 1.0)
		shot_live = true
	if shot_live:
		var previous := shot.y
		shot.y += (360.0 + speed) * STEP
		var best_id := -999999
		var best_z := INF
		for key in blocks.keys():
			var o: Dictionary = blocks[key]
			var kind: String = o.kind
			if not SCORES.has(kind) or destroyed.has(key):
				continue
			var half := object_half(kind)
			var z: float = o.z
			if previous <= z + half.y and shot.y >= z - half.y and absf(shot.x - object_x(o)) <= half.x and z < best_z:
				best_id = int(key)
				best_z = z
		if best_id != -999999:
			destroyed[best_id] = true
			add_points(best_id, int(SCORES[blocks[best_id].kind]))
			shot_live = false
		elif shot.y > distance + PROJECTILE_MAX_AHEAD:
			shot_live = false

func _apply_contacts_and_fuel() -> bool:
	var refuel := false
	var hit := not safe_x(x, distance - PLAYER_HALF.y, PLAYER_HALF.x) or not safe_x(x, distance, PLAYER_HALF.x) or not safe_x(x, distance + PLAYER_HALF.y, PLAYER_HALF.x)
	for key in blocks.keys():
		var o: Dictionary = blocks[key]
		var kind: String = o.kind
		if kind == "house" or destroyed.has(key):
			continue
		var half := object_half(kind)
		if absf(x - object_x(o)) <= PLAYER_HALF.x + half.x and absf(distance - float(o.z)) <= PLAYER_HALF.y + half.y:
			if kind == "fuel":
				refuel = true
			else:
				hit = true
	fuel = clampf(fuel + (48.0 if refuel else -5.0) * STEP, 0.0, 100.0)
	if fuel <= 0.0 or (hit and immune <= 0.0):
		lose()
		return true
	return false

func _advance_checkpoint() -> void:
	# Successful bridge passage changes only logical progress: never reset distance or scene.
	var new_sector := section_at(distance)
	if new_sector > sector:
		sector = new_sector
	ensure_buffer()

