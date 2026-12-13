extends SceneTree
const ClassicEngine = preload("res://src/domain/classic_frame_engine.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")
const Life = preload("res://src/domain/classic_lifecycle.gd")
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
	var engine := ClassicEngine.new(project,1,127,1,true)
	for i in range(79):
		check(engine.step(0,0,true),"preparation tick")
	var ready := engine.snapshot()
	check(ready.frame==79 and ready.mode==48 and ready.offset==30 and ready.player.x==76,"79-frame preparation and detached projection")
	check(ready.slots[4].shape==Motion.Shape.FUEL,"fourth slot mapping after preparation")
	check(engine.step(0,0,true),"start")
	var active := engine.snapshot()
	check(active.mode==0 and active.offset==30 and active.player.speed==66 and active.fuel==65503 and active.missile_y==13,"first active frame")
	fixture_contact=1
	check(engine.step(0,0,true),"fuel destruction")
	var hit := engine.snapshot()
	check(hit.score==80 and hit.missile_y==180 and hit.slots[4].shape==Motion.Shape.EXPLOSION_1,"score and destroyed fuel before missile relaunch")
	fixture_contact=2
	check(engine.step(0,0,true),"terrain crash")
	var loss := engine.snapshot()
	check(loss.mode==223 and loss.fuel==hit.fuel and loss.missile_y==180,"crash precedes consumption")
	fixture_contact=0
	for i in range(96):
		check(engine.step(0,0,true),"death tick")
	var restarted := engine.snapshot()
	check(restarted.mode==127 and restarted.offset==0 and restarted.score==80 and restarted.fuel==65535,"reset checkpoint preserves score")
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
	check(terminal.mode==255 and terminal.reserves==0,"terminal")
	var before: int = projection_calls
	check(engine.step(0,0,true) and engine.snapshot().frame==terminal.frame and projection_calls==before,"stable terminal")
	var broken := ClassicEngine.new(project,1,127,0,true)
	invalid_projection=true
	check(not broken.step(0,0,true) and broken.snapshot().faulted and broken.snapshot().frame==0,"invalid projection fails closed")
	invalid_projection=false
	check(not broken.step(0,0,true),"faulted instance cannot resume")
	print("M2 classic frame composition failures: %d" % failures)
	quit(0 if failures==0 else 1)
