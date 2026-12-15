extends SceneTree
const Screen = preload("res://src/classic_screen.gd")
const Core = preload("res://src/domain/classic_frame_engine.gd")
const Provider = preload("res://src/domain/classic_object_projection.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")
const Field = preload("res://src/rendering/classic_field_raster.gd")
var failures: int
var expected_image: Image
var expected_fuel: int

func check(ok: bool, label: String) -> void:
	if not ok:
		failures+=1
		push_error(label)

func project(s: Core.Snapshot) -> Raster.Frame:
	var frame := Provider.project(s)
	expected_image=Field.render(s,frame)
	expected_fuel=s.fuel
	return frame

func same_state(a: Core.Snapshot,b: Core.Snapshot) -> bool:
	if [a.frame,a.mode,a.offset,a.score,a.fuel,a.level,a.aircraft_remaining,a.terminal_observed,a.player.x,a.player.speed,a.player.acceleration,a.missile_y,a.missile_x,a.rng,a.motion_rng,a.frame_counter,a.effects.channel0,a.effects.channel1]!=[b.frame,b.mode,b.offset,b.score,b.fuel,b.level,b.aircraft_remaining,b.terminal_observed,b.player.x,b.player.speed,b.player.acceleration,b.missile_y,b.missile_x,b.rng,b.motion_rng,b.frame_counter,b.effects.channel0,b.effects.channel1]:
		return false
	for i in range(6):
		if [a.slots[i].shape,a.slots[i].x,a.slots[i].left,a.slots[i].scale]!=[b.slots[i].shape,b.slots[i].x,b.slots[i].left,b.slots[i].scale]:
			return false
	return true

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene := load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene
	var screen := scene.instantiate() as Screen
	check(screen!=null,"classic main scene")
	if screen==null:
		quit(1)
		return
	root.add_child(screen)
	screen.set_physics_process(false)
	screen.set_process_input(false)
	var core := Core.new(project,196,189,3,true)
	check(same_state(screen.snapshot(),core.snapshot()) and screen.audio_ticks()==0,"initial calibrated state")
	for i in range(180):
		var steer: int = -1 if i%32<8 else (1 if i%32>=24 else 0)
		var throttle: int = 1 if i%48<16 else 0
		check(core.step(steer,throttle,true),"independent step")
		screen.step_game(steer,throttle,true)
		check(same_state(screen.snapshot(),core.snapshot()),"committed state equals independent engine")
		check(screen.field_image().get_data()==expected_image.get_data(),"display uses pre-update field")
		check(screen.displayed_fuel()==expected_fuel,"gauge uses pre-update fuel")
		check(screen.audio_ticks()==screen.snapshot().frame,"one audio generation per committed tick")
	var before := screen.snapshot()
	var rgb := screen.field_image().get_data()
	var fuel_display := screen.displayed_fuel()
	screen.press_action("pause")
	await create_timer(0.15).timeout
	for i in range(8):
		screen.step_game(1,1,true)
	check(screen.paused and same_state(screen.snapshot(),before) and screen.audio_ticks()==before.frame,"pause freezes physics and audio")
	check(screen.field_image().get_data()==rgb and screen.displayed_fuel()==fuel_display,"pause freezes raster and gauge")
	var game_before_swap := screen.game_rect()
	screen.press_action("swap")
	check(screen.game_rect()==game_before_swap and screen.swapped and screen.paused,"M3-A2 swap preserves game position and pause")
	screen.press_action("pause")
	await create_timer(0.15).timeout
	screen.notification(NOTIFICATION_APPLICATION_PAUSED)
	await create_timer(0.15).timeout
	screen.step_game(1,1,true)
	check(same_state(screen.snapshot(),before) and screen.audio_ticks()==before.frame,"background freezes physics and audio")
	screen.notification(NOTIFICATION_APPLICATION_RESUMED)
	check(core.step(0,0,true),"resume independent step")
	screen.step_game(0,0,true)
	check(same_state(screen.snapshot(),core.snapshot()) and screen.audio_ticks()==before.frame+1,"resume once")
	var before_reset := screen.snapshot()
	screen.press_action("reset")
	await create_timer(0.15).timeout
	check(screen.reset_pending and screen.paused,"reset opens confirmation")
	screen.step_game(1,1,true)
	check(same_state(screen.snapshot(),before_reset),"confirmation freezes simulation")
	screen.press_action("cancel_reset")
	check(not screen.reset_pending and not screen.paused and same_state(screen.snapshot(),before_reset),"cancel preserves progress and pause state")
	screen.press_action("style")
	check(same_state(screen.snapshot(),before_reset),"unavailable style preserves state")
	screen.press_action("reset")
	await create_timer(0.15).timeout
	screen.press_action("confirm_reset")
	check(screen.snapshot().frame==0 and screen.snapshot().score==0 and screen.audio_ticks()==0 and not screen.paused,"reset state and audio")
	# A real sequence of bank collisions exhausts the reserves. No synthetic
	# state injection is needed to check the terminal integration boundary.
	var guard: int = 0
	while not screen.game_ended() and guard<3000:
		screen.step_game(-1,0,true)
		guard+=1
	check(screen.snapshot().terminal_observed and not screen.faulted,"real terminal reached")
	var terminal := screen.snapshot()
	var audio_count := screen.audio_ticks()
	var terminal_image := screen.field_image().get_data()
	for i in range(4):
		screen.step_game(1,1,true)
	check(same_state(terminal,screen.snapshot()) and screen.audio_ticks()==audio_count and screen.field_image().get_data()==terminal_image,"terminal is stable")
	screen.press_action("reset")
	screen.press_action("confirm_reset")
	check(screen.snapshot().frame==0 and screen.audio_ticks()==0 and not screen.game_ended(),"terminal reset")
	screen.press_action("pause")
	await create_timer(0.15).timeout
	screen.queue_free()
	await create_timer(0.15).timeout
	print("M2 classic screen failures: %d" % failures)
	quit(0 if failures==0 else 1)
