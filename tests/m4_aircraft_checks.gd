extends RefCounted
const Layer = preload("res://src/rendering/remastered_aircraft.gd")
const Core = preload("res://src/domain/classic_frame_engine.gd")
const Life = preload("res://src/domain/classic_lifecycle.gd")
const Provider = preload("res://src/domain/classic_object_projection.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")
const Field = preload("res://src/rendering/classic_field_raster.gd")

## Test-only observer of an independent simulation's exact projection boundary.
## Scroll runs before this callback; the committed snapshot is not the displayed state.
class ProjectionOracle extends RefCounted:
	var state: Core.Snapshot
	var frame: Raster.Frame

	func project(snapshot: Core.Snapshot) -> Raster.Frame:
		state=snapshot
		frame=Provider.project(snapshot)
		return frame

static func verify_projection_clock() -> bool:
	var oracle := ProjectionOracle.new()
	var core := Core.new(oracle.project,196,189,3,true)
	for i in range(121):
		if not core.step(0,0,i<120):
			return false
	var stale := core.snapshot()
	if not core.step(0,0,false):
		return false
	# Negative control: same frame number, different scroll registration.
	if oracle.state.frame!=stale.frame or oracle.state.offset==stale.offset:
		return false
	var old_base := Field.render_base(stale,Provider.project(stale))
	var projected_base := Field.render_base(oracle.state,oracle.frame)
	return core.snapshot().frame==oracle.state.frame+1 and old_base.get_data()!=projected_base.get_data()

static func verify() -> bool:
	var state := Core.new(Provider.project,196,189,3,true).snapshot()
	var layer := Layer.new()
	var atlas := Layer.Paint.get_image()
	if atlas.get_size()!=Vector2i(189,84) or not atlas.detect_alpha():
		return false
	var count := 0
	var independent_alpha := false
	for phase in [Life.Phase.PREPARING, Life.Phase.WAITING, Life.Phase.ACTIVE, Life.Phase.EXPLODING, Life.Phase.TERMINAL]:
		state.phase = phase
		for steer in [-1,0,1]:
			state.player.banked = steer!=0
			state.player.reflected = steer<0
			for x in [0,76,155,159,255]:
				state.player.x=x
				var frame := Provider.project(state)
				frame.missile.fill(0)
				var origin := Vector2i(x+(1 if steer==0 else 2),Provider.PLAYER_TOP)
				var expected := Rect2i(origin,Vector2i(7,13) if steer==0 else Vector2i(5,14)).intersection(Rect2i(0,0,160,160))
				if phase not in [Life.Phase.WAITING,Life.Phase.ACTIVE]:
					expected=Rect2i()
				var cells: Array[Vector2i]=[]
				if expected.has_area():
					frame.missile[expected.position.y*160+expected.position.x]=1
				var player_before := frame.player.duplicate()
				var missile_before := frame.missile.duplicate()
				layer.capture(phase,x,steer!=0,steer<0,frame)
				if layer.visible_region()!=expected or layer.is_visible()!=expected.has_area():
					return false
				if expected.has_area():
					var source := Rect2i(Vector2i((steer+1)*63+(0 if steer==0 else 9),0)+(expected.position-origin)*Vector2i(9,6),expected.size*Vector2i(9,6))
					if layer.source_region()!=source:
						return false
					if phase==Life.Phase.ACTIVE and steer==0 and x==76:
						for py in range(source.size.y):
							for px in range(source.size.x):
								var logical := expected.position+Vector2i(floori(px/9.0),floori(py/6.0))
								if frame.player[logical.y*160+logical.x]==0 and atlas.get_pixel(source.position.x+px,source.position.y+py).a>0.5:
									independent_alpha=true
				layer.visit_missile_cells(func(cell: Vector2i) -> void: cells.append(cell))
				if cells.size()!=(1 if expected.has_area() else 0) or (not cells.is_empty() and cells[0]!=expected.position):
					return false
				if frame.player!=player_before or frame.missile!=missile_before:
					return false
				var base := Field.render_base(state,frame)
				Field.paint_mask(base,frame.player,Field.Palette.COLORS.ink)
				Field.paint_mask(base,frame.missile,Field.Palette.COLORS.ink)
				if base.get_data()!=Field.render(state,frame).get_data():
					return false
				count+=1
	return count==75 and independent_alpha
