extends RefCounted
const Layer = preload("res://src/rendering/remastered_aircraft.gd")
const Core = preload("res://src/domain/classic_frame_engine.gd")
const Life = preload("res://src/domain/classic_lifecycle.gd")
const Provider = preload("res://src/domain/classic_object_projection.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")

static func verify() -> bool:
	var state := Core.new(Provider.project,196,189,3,true).snapshot()
	var layer := Layer.new()
	var count := 0
	for phase in [Life.Phase.PREPARING, Life.Phase.WAITING, Life.Phase.ACTIVE, Life.Phase.EXPLODING, Life.Phase.TERMINAL]:
		state.phase = phase
		for steer in [-1, 0, 1]:
			state.player.banked = steer != 0
			state.player.reflected = steer < 0
			for x in [0, 76, 155, 159, 255]:
				state.player.x = x
				var frame := Provider.project(state)
				frame.missile.fill(0)
				var visible: bool = phase in [Life.Phase.WAITING, Life.Phase.ACTIVE]
				if not matches(layer, state, frame, visible, steer):
					return false
				var first := frame.player.find(1)
				if first >= 0:
					frame.missile[first] = 1
					if not matches(layer, state, frame, visible, steer):
						return false
				count += 1
	return count == 75

static func matches(layer: Layer, state: Core.Snapshot, frame: Raster.Frame, visible: bool, steer: int) -> bool:
	var expected := frame.player.duplicate()
	if not visible:
		expected.fill(0)
	var missile := frame.missile.find(1)
	if missile >= 0:
		expected[missile] = 0
	var painted := PackedByteArray()
	painted.resize(Raster.CELLS)
	var panel := Rect2i((steer + 1) * 63, 0, 63, 84)
	layer.capture(state.phase, state.player.x, state.player.banked, state.player.reflected, frame)
	layer.visit_runs(func(run: Rect2i, region: Rect2i) -> void:
		if not panel.encloses(region) or region.size != run.size * Vector2i(9,6):
			painted[0] = 255
			return
		for x in range(run.position.x, run.end.x):
			painted[run.position.y * Raster.WIDTH + x] += 1
	)
	return painted == expected
