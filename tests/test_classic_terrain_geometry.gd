extends SceneTree
const Geometry = preload("res://src/domain/classic_terrain_geometry.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")

var failures: int = 0

func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		push_error(label)

## Build the expected ramp using independent integer steps from the narrow edge.
func expected_samples(previous: int, current: int) -> PackedInt32Array:
	var values := PackedInt32Array()
	values.resize(16)
	values.fill(maxi(previous, current))
	if previous < current:
		for i in range(current - previous - 1):
			values[i] = previous + i + 1
	elif previous > current:
		for i in range(previous - current - 1):
			values[15 - i] = current + i + 1
	return values

func _initialize() -> void:
	check(Geometry.water_intervals(7, 7, 0, false) == [Vector2i(44,116)], "straight channel 72")
	check(Geometry.water_intervals(14, 14, 15, false) == [Vector2i(72,88)], "narrow channel 16")
	check(Geometry.water_intervals(0, 0, 0, false) == [Vector2i(16,144)], "wide channel 128")
	check(Geometry.water_intervals(2, 2, 7, true) == [Vector2i(16,72),Vector2i(88,144)], "central island")
	check(Geometry.water_intervals(0, 0, 0, true) == [Vector2i(16,144)], "zero island")
	check(Geometry.land_units(2, 5, 0) == 3 and Geometry.land_units(2, 5, 2) == 5, "ascending endpoints")
	check(Geometry.land_units(5, 2, 13) == 5 and Geometry.land_units(5, 2, 15) == 3, "descending endpoints")
	var width_mismatches: int = 0
	var cell_mismatches: int = 0
	var checked_cells: int = 0
	var land_count: int = 0
	var fingerprint: int = 0x811c9dc5
	for previous in range(15):
		for current in range(15):
			var expected := expected_samples(previous, current)
			for sample in range(16):
				if Geometry.land_units(previous, current, sample) != expected[sample]:
					width_mismatches += 1
				for flag in [false, true]:
					var island: bool = flag
					var spans := Geometry.water_intervals(previous, current, sample, island)
					var row := Raster.terrain_row(previous,current,sample,island)
					for x in range(160):
						var land := Geometry.is_land(previous, current, sample, island, x)
						var water: bool = false
						for span in spans:
							if x >= span.x and x < span.y:
								water = true
						if land == water or row[x]!=int(land):
							cell_mismatches += 1
						checked_cells += 1
						land_count += int(land)
						fingerprint = ((fingerprint ^ int(land)) * 16777619) & 0xffffffff
	check(width_mismatches == 0, "all 3600 pattern samples")
	check(cell_mismatches == 0, "interval/occupancy agreement")
	check(checked_cells == 1152000, "complete sample matrix")
	# Derived independently from the reflected playfield register interpretation
	# in the pinned annotated reference. No ROM bytes or pattern table embedded.
	check(land_count == 718720, "reference aggregate land cell count")
	check(fingerprint == 0x727f1d45, "reference occupancy fingerprint")
	print("M2 terrain geometry: %d cells, %d land cells, fingerprint %08x" % [checked_cells, land_count, fingerprint])
	print("M2 terrain geometry failures: %d" % failures)
	quit(0 if failures == 0 else 1)
