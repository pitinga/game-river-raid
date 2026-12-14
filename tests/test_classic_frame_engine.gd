extends SceneTree
const ClassicEngine = preload("res://src/domain/classic_frame_engine.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")
const Life = preload("res://src/domain/classic_lifecycle.gd")
const Effects = preload("res://src/domain/classic_effects.gd")
const Motion = preload("res://src/domain/classic_enemy_motion.gd")
var failures: int
var fixture_contact: int
var invalid_projection: bool
var projection_calls: int

func check(ok: bool, label: String) -> void:
	if not ok:
		failures+=1
		push_error(label)

## Synthetic occupancy only. Never a substitute for original frame projection.
func project(s: ClassicEngine.Snapshot) -> Raster.Frame:
	projection_calls+=1
	var f := Raster.Frame.new()
	if invalid_projection:
		return f
	f.windows.append(Raster.window(0,160,4,4))
	if fixture_contact==1 and s.missile_y==13:
		f.missile[50]=1
		f.object[50]=1
	elif fixture_contact==2:
		f.player[20]=1
		f.terrain[20]=1
	# Projection sees detached state, not a mutable live object.
	s.player.x=0
	s.slots[5].shape=Motion.Shape.EMPTY
	s.effects.shot=255
	return f

func _initialize() -> void:
	var frame := Raster.Frame.new()
	frame.player=Raster.stamp_row(frame.player,0,159,PackedByteArray([1,0,1]),false,2,true)
	check(frame.player[159]==1 and frame.player[0]==1 and frame.player[1]==0 and frame.player[2]==0 and frame.player[3]==1 and frame.player[4]==1,"wrapped transparent scaled mask")
	var reflected := Raster.stamp_row(frame.object,1,-1,PackedByteArray([1,0]),true,2)
	check(reflected[160]==0 and reflected[161]==1 and reflected[162]==1,"clipped reflected mask")
	var bank := Raster.terrain_row(0,0,0,false)
	check(bank[15]==1 and bank[16]==0 and bank[143]==0 and bank[144]==1,"domain terrain occupancy")
	check(Raster.contacts(frame)==null,"missing windows rejected")
	frame.windows.append(Raster.window(0,159,5,5))
	check(Raster.contacts(frame)==null,"incomplete row coverage rejected")
	frame.windows[0].end_row=160
	check(Raster.contacts(frame)!=null,"complete coverage accepted")
	# Independent descending-line oracle: all offsets, all logical rows.
	for offset in range(32):
		var slot: int = 5
		var line: int = offset-1
		if line<0:
			slot-=1
			line=31
		for y in range(160):
			@warning_ignore("integer_division")
			var sample: int = line/2
			check(Raster.terrain_address(offset,y)==Vector2i(slot,sample),"terrain row address")
			line-=1
			if line<0:
				slot-=1
				line=31
	var parts: Array[Vector3i] = [Vector3i(0,0,0),Vector3i(0,0,0),Vector3i(0,0,0),
		Vector3i(0,0,0),Vector3i(2,2,1),Vector3i(12,12,0)]
	var field := Raster.terrain_mask(parts,1)
	check(field.size()==25600 and field[63]==1 and field[64]==0 and field[95]==0 and field[96]==1,"newest narrow row")
	check(field[160+16]==0 and field[160+79]==1 and field[160+88]==0,"next island row")
	check(field[159*160+16]==0,"oldest visible water")
	var engine := ClassicEngine.new(project,1,127,1,true)
	var initial := engine.snapshot()
	check(initial.slots[5].road and not initial.slots[4].road,"initial road in newest slot")
	var initial_terrain := initial.terrain_mask()
	check(initial_terrain.size()==25600,"initial terrain extent")
	for y in range(160):
		check(initial_terrain[y*160+63]==1 and initial_terrain[y*160+64]==0 and initial_terrain[y*160+95]==0 and initial_terrain[y*160+96]==1,"initial constant width")
	for i in range(79):
		check(engine.step(0,0,true),"preparation tick")
	var ready := engine.snapshot()
	check(ready.frame==79 and ready.mode==48 and ready.offset==30 and ready.player.x==76,"79-frame preparation and detached projection")
	check(ready.observed_pose==Life.Pose.HIDDEN and ready.aircraft_remaining==2,"ready observation")
	check(engine.step(0,0,false),"idle waiting tick")
	check(engine.snapshot().observed_pose==Life.Pose.STRAIGHT and engine.snapshot().mode==48,"idle waiting observation")
	check(ready.observed_pose==Life.Pose.HIDDEN,"detached ready observation")
	check(ready.slots[4].shape==Motion.Shape.FUEL,"fourth slot mapping after preparation")
	check(engine.step(0,0,true),"start")
	var active := engine.snapshot()
	check(active.mode==0 and active.offset==30 and active.player.speed==66 and active.fuel==65503 and active.missile_y==13,"first active frame")
	check(active.effects.shot==14 and active.effects.blast==0,"launch timer, projection detached")
	fixture_contact=1
	check(engine.step(0,0,true),"fuel destruction")
	var hit := engine.snapshot()
	check(hit.score==80 and hit.missile_y==180 and hit.slots[4].shape==Motion.Shape.EXPLOSION_1,"score and destroyed fuel before missile relaunch")
	check(hit.effects.blast==22 and hit.effects.shot==13 and hit.effects.bridge==0,"ordinary destruction timer")
	fixture_contact=2
	check(engine.step(0,0,true),"terrain crash")
	var loss := engine.snapshot()
	check(loss.mode==223 and loss.fuel==hit.fuel and loss.missile_y==180,"crash precedes consumption")
	check(loss.effects.sound==Effects.Sound.CRASH and loss.effects.sound_count==30,"crash timer")
	fixture_contact=0
	for i in range(96):
		check(engine.step(0,0,true),"death tick")
	var restarted := engine.snapshot()
	check(restarted.mode==127 and restarted.offset==0 and restarted.score==80 and restarted.fuel==65535,"reset checkpoint preserves score")
	check(restarted.effects.sound==Effects.Sound.FLIGHT and restarted.effects.sound_count==0 and restarted.effects.blast==0 and restarted.effects.shot==0,"effects decay through restart")
	check(restarted.slots[5].road and restarted.terrain_mask()==initial_terrain,"restart shares initial terrain geometry")
	for i in range(79):
		check(engine.step(0,0,true),"restart preparation")
	check(engine.snapshot().mode==48 and engine.snapshot().reserves==0,"debit once at ready")
	check(engine.step(0,0,true),"last aircraft starts")
	fixture_contact=2
	check(engine.step(0,0,true),"last crash")
	fixture_contact=0
	for i in range(96):
		check(engine.step(0,0,true),"last death tick")
	var terminal := engine.snapshot()
	check(terminal.mode==255 and terminal.reserves==0 and not terminal.terminal_observed and terminal.frame_counter==255,"internal terminal and counter reset")
	var before: int = projection_calls
	check(engine.step(0,0,true),"final display tick")
	var observed := engine.snapshot()
	check(observed.terminal_observed and observed.aircraft_remaining==0 and observed.frame==terminal.frame+1 and observed.frame_counter==254 and projection_calls==before+1,"final display update before observed terminal")
	check(observed.mode==255 and observed.offset==terminal.offset and observed.score==terminal.score and observed.fuel==terminal.fuel,"final display does not move or score")
	for i in range(6):
		check(observed.slots[i].shape==Motion.animate(terminal.slots[i].shape,254) and observed.slots[i].x==terminal.slots[i].x,"terminal object animation without movement")
	check(engine.step(0,0,true) and engine.snapshot().frame==observed.frame and projection_calls==before+1,"stable observed terminal")
	var broken := ClassicEngine.new(project,1,127,0,true)
	invalid_projection=true
	check(not broken.step(0,0,true) and broken.snapshot().faulted and broken.snapshot().frame==0,"invalid projection fails closed")
	invalid_projection=false
	check(not broken.step(0,0,true),"faulted instance cannot resume")
	print("M2 classic frame composition failures: %d" % failures)
	quit(0 if failures==0 else 1)
