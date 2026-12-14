extends SceneTree
const Core = preload("res://src/domain/classic_frame_engine.gd")
const Provider = preload("res://src/domain/classic_object_projection.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")
const Shapes = preload("res://src/domain/classic_sprite_geometry.gd")
const Life = preload("res://src/domain/classic_lifecycle.gd")
const Motion = preload("res://src/domain/classic_enemy_motion.gd")
var failures: int

func check(ok: bool, label: String) -> void:
	if not ok:
		failures+=1
		push_error(label)

func project(s: Core.Snapshot) -> Raster.Frame:
	return Provider.project(s)

func _initialize() -> void:
	# Independently check full window coverage and bottom slot threshold.
	for offset in range(32):
		var cursor: int = 0
		for w in Provider.windows(offset):
			check(w.first_row==cursor and w.end_row>cursor,"ordered nonempty window")
			cursor=w.end_row
		check(cursor==160,"full coverage")
		check(Provider.contact_slots(offset,159).x==int(offset>=26),"original final slot threshold")
	var blank := PackedByteArray()
	blank.resize(25600)
	var gaps := Provider.stamp(blank,Vector2i(10,10),[Rect2(0,0,1,1),Rect2(2,0,1,1)],3)
	check(gaps[1610]==1 and gaps[1611]==0 and gaps[1612]==1,"transparent gap")
	var edge := Provider.stamp(blank,Vector2i(159,0),[Rect2(0,0,2,1)],2,false,true)
	check(edge[159]==1 and edge[0]==1,"object wrap")
	var core := Core.new(project,1,127,3,true)
	var state := core.snapshot()
	check(Provider.player_mask(state).count(1)==0,"preparation absent")
	state.phase=Life.Phase.ACTIVE
	state.player.x=76
	state.offset=0
	# Synthetic scene in detached snapshot, not contact flags or replay state
	# passed to the running engine. Actual geometry computes every contact.
	for slot in state.slots:
		slot.shape=Motion.Shape.EMPTY
		slot.previous_pattern=0
		slot.pattern=0
		slot.island=false
	# The missile enable phase changes with odd/even scroll entry offsets.
	state.missile_x=71
	state.missile_y=85
	for offset in range(32):
		state.offset=offset
		var shot := Provider.missile_mask(state)
		var first_y: int = 69 if offset%2==0 else 68
		check(shot.count(1)==8 and shot[first_y*160+70]==1 and shot[(first_y-1)*160+70]==0,"missile phase")
	# Native launch is not a solid eight-line missile: normal player rows
	# disable it, while two transition writes can re-enable it. The 32
	# offset oracle was checked with isolated original emulator probes.
	state.missile_y=13
	for offset in range(32):
		state.offset=offset
		var shot := Provider.missile_mask(state)
		var expected: Array[int] = []
		expected.assign([140,141] if offset%2 else [141,142])
		# Unconditional transition pairs overlap the launch range only here.
		if offset>=9 and offset<=16:
			for y in range(offset+131,offset+135):
				if y>=expected[0] and y<expected[0]+8 and y not in expected:
					expected.append(y)
		check(shot.count(1)==expected.size(),"launch enable extent")
		for y in range(160):
			check(shot[y*160+70]==int(y in expected),"launch enable row")
	# All ordinary reachable missile coordinates, the top entry clip and
	# disabled state: independent native-probe row oracle for every offset.
	for offset in range(32):
		state.offset=offset
		for missile_y in range(19,164,6):
			state.missile_y=missile_y
			var shot := Provider.missile_mask(state)
			var expected: Array[int] = []
			if missile_y<=151:
				var first: int = 154-missile_y-offset%2
				for y in range(first,first+8):
					expected.append(y)
			elif missile_y==157:
				expected.assign([0,1,2,3] if offset%2 else [1,2,3,4])
			check(shot.count(1)==expected.size(),"missile visible extent")
			for y in range(160):
				check(shot[y*160+70]==int(y in expected),"missile visible row")
		state.missile_y=180
		check(Provider.missile_mask(state).count(1)==0,"disabled missile")
	state.missile_y=13
	# A launch at the bottom fuel's transparent top-left corner must miss;
	# moving one pixel into the occupied top row must still destroy fuel.
	state.offset=10
	state.player.x=63
	state.slots[0].shape=Motion.Shape.FUEL
	state.slots[0].x=67
	state.missile_x=68
	check(Raster.contacts(Provider.project(state)).missile_slot==-1,"launch misses fuel corner")
	state.missile_x=69
	check(Raster.contacts(Provider.project(state)).missile_slot==0,"launch hits occupied fuel")
	state.slots[0].shape=Motion.Shape.EMPTY
	state.player.x=76
	state.offset=0
	state.player.banked=true
	state.player.reflected=true
	var banked := Provider.player_mask(state)
	check(banked[147*160+78]==1 and banked[147*160+77]==0,"reflected pose X increment")
	state.player.banked=false
	state.player.reflected=false
	# Clipped upper bridge remains hittable at its actual lower support row.
	state.offset=11
	state.missile_x=72
	state.missile_y=145
	state.slots[5].shape=Motion.Shape.BRIDGE
	state.slots[5].x=63
	state.slots[5].scale=4
	check(Raster.contacts(Provider.project(state)).missile_slot==5,"partial bridge support contact")
	state.slots[5].shape=Motion.Shape.EMPTY
	state.offset=0
	# A house on land must not set the next newer slot's PF collision latch.
	# Native slot-local top is nine rows; the former top at six overlapped
	# the adjacent hardware read window. Check all visible full placements.
	state.missile_y=180
	for offset in range(32):
		state.offset=offset
		for index in range(1,4):
			var house := state.slots[index]
			house.shape=Motion.Shape.HOUSE
			house.x=0
			house.scale=2
			var house_frame := Provider.project(state)
			var house_hit := Raster.contacts(house_frame)
			check(house_hit.enemy_terrain[index]==1 and house_hit.enemy_terrain[index+1]==0,"house contact slot isolation")
			var top: int = offset+32*(4-index)+9
			if top<160:
				check(house_frame.object[top*160+5]==1 and house_frame.object[(top-1)*160+5]==0,"house native top")
			house.shape=Motion.Shape.EMPTY
	state.offset=0
	var target := state.slots[2]
	target.shape=Motion.Shape.FUEL
	target.x=80
	target.scale=1
	state.missile_x=81
	state.missile_y=79
	var projected := Provider.project(state)
	check(projected.player.count(1)>0 and projected.missile.count(1)==8 and projected.object.count(1)>0,"all sprite masks produced")
	var hit := Raster.contacts(projected)
	check(hit!=null and hit.missile_slot==2 and not hit.missile_terrain,"physical projectile/fuel contact")
	state.missile_x=16
	check(Raster.contacts(Provider.project(state)).missile_terrain,"physical projectile/bank contact")
	state.missile_x=121
	check(Raster.contacts(Provider.project(state)).missile_slot==-1,"missile misses fuel")
	state.player.x=2
	check(Raster.contacts(Provider.project(state)).player_terrain,"physical player/bank contact")
	state.player.x=76
	check(not Raster.contacts(Provider.project(state)).player_terrain,"player in channel")
	target.shape=Motion.Shape.EMPTY
	check(Provider.object_mask(state).count(1)==0,"destroyed/empty object absent")
	for shape in range(Motion.Shape.EXPLOSION_1,Motion.Shape.FUEL+1):
		target.shape=shape
		target.scale=2 if shape in [Motion.Shape.BOAT,Motion.Shape.HOUSE] else (4 if shape==Motion.Shape.BRIDGE else 1)
		check(Provider.object_mask(state).count(1)>0,"shape coverage %d" % shape)
	# Run actual composition using geometry, not supplied collision outcomes.
	var a := Core.new(project,1,127,3,true)
	var b := Core.new(project,1,127,3,true)
	for i in range(120):
		check(a.step(0,0,true) and b.step(0,0,true),"concrete provider tick")
		var sa := a.snapshot()
		var sb := b.snapshot()
		check(sa.mode==sb.mode and sa.fuel==sb.fuel and sa.score==sb.score and sa.player.x==sb.player.x and sa.offset==sb.offset and sa.missile_y==sb.missile_y,"repeatability")
	check(a.snapshot().frame==120 and not a.snapshot().faulted,"full concrete-provider run")
	print("M2 classic object projection failures: %d" % failures)
	quit(0 if failures==0 else 1)
