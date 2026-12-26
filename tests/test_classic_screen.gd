extends SceneTree
const Screen = preload("res://src/classic_screen.gd")
const AircraftChecks = preload("res://tests/m4_aircraft_checks.gd")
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

func terminal_touch(screen: Screen, point: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index=0
	event.position=screen.offset+point*screen.scale_factor
	event.pressed=pressed
	screen._input(event)

func terminal_mouse(screen: Screen, point: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.position=screen.offset+point*screen.scale_factor
	event.pressed=pressed
	screen._input(event)

func key(screen: Screen, code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode=code
	event.pressed=true
	screen._input(event)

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
	check(not screen.remastered and AircraftChecks.verify(),"M4 Classic default and independent aircraft coverage")
	check(AircraftChecks.verify_projection_clock(),"M4 projection clock rejects stale scroll registration")
	var core := Core.new(project,196,189,3,true)
	check(same_state(screen.snapshot(),core.snapshot()) and screen.audio_ticks()==0,"initial calibrated state")
	for i in range(180):
		if i in [85, 117, 143, 170]:
			terminal_touch(screen,screen.aux_center(3),true)
			terminal_touch(screen,screen.aux_center(3),false)
			check(screen.remastered==(i in [85,143]),"M4 switch while flying")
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
	screen.press_action("style")
	check(screen.paused and screen.remastered and screen.audio_ticks()==before.frame and same_state(screen.snapshot(),before),"FX while paused")
	screen.press_action("style")
	check(not screen.remastered and screen.paused and screen.field_image().get_data()==rgb,"restore Classic in pause")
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
	check(screen.remastered and same_state(screen.snapshot(),before_reset),"style preserves state")
	screen.press_action("style")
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
	# REV-01: real terminal reached above; every input route must preserve it.
	for orientation in [false,true]:
		if screen.swapped!=orientation:
			screen.press_action("swap")
		check(screen.swapped==orientation and same_state(terminal,screen.snapshot()),"terminal swap preserves run")
		for point in [screen.direction_center(),screen.fire_center(),screen.aux_center(0),screen.aux_center(3),screen.game_rect().get_center()]:
			terminal_touch(screen,point,true)
			check(same_state(terminal,screen.snapshot()) and screen.game_ended() and not screen.reset_pending and not screen.paused,"terminal touch cannot restart")
			check(screen.direction_owner==screen.NO_POINTER and screen.fire_owner==screen.NO_POINTER and screen.fingers.is_empty(),"terminal touch has no ownership")
			terminal_touch(screen,point,false)
			terminal_mouse(screen,point,true)
			check(same_state(terminal,screen.snapshot()) and screen.game_ended() and screen.mouse_action.is_empty() and screen.direction_owner==screen.NO_POINTER and screen.fire_owner==screen.NO_POINTER,"terminal mouse cannot restart or acquire ownership")
			terminal_mouse(screen,point,false)
		for code in [KEY_P,KEY_ESCAPE,KEY_SPACE,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
			key(screen,code)
			check(same_state(terminal,screen.snapshot()) and screen.game_ended() and not screen.reset_pending and not screen.paused,"terminal keyboard cannot restart")
		key(screen,KEY_ENTER)
		check(screen.reset_pending and screen.paused and same_state(terminal,screen.snapshot()),"terminal Enter opens confirmation only")
		await create_timer(0.15).timeout
		key(screen,KEY_ESCAPE)
		check(not screen.reset_pending and not screen.paused and same_state(terminal,screen.snapshot()),"terminal keyboard cancel preserves run")
		terminal_touch(screen,screen.aux_center(1),true)
		check(screen.reset_pending and screen.paused and same_state(terminal,screen.snapshot()),"terminal Reset tap opens confirmation")
		await create_timer(0.15).timeout
		terminal_touch(screen,screen.adaptive.cancel_rect(screen.swapped).get_center(),true)
		check(not screen.reset_pending and not screen.paused and same_state(terminal,screen.snapshot()),"terminal touch cancel preserves run")
		check(screen.audio_ticks()==audio_count and screen.field_image().get_data()==terminal_image,"terminal audio and raster unchanged")
	# REV-02: cancel also restores an already paused nonterminal run; exercise it
	# after confirmed terminal reset below, independent of the screenshot fixture.
	screen.press_action("reset")
	await create_timer(0.15).timeout
	key(screen,KEY_ENTER)
	check(screen.snapshot().frame==0 and screen.audio_ticks()==0 and not screen.game_ended() and not screen.paused and not screen.reset_pending,"terminal explicit confirmation resets")
	screen.press_action("pause")
	await create_timer(0.15).timeout
	var paused_before := screen.snapshot()
	screen.press_action("reset")
	check(screen.paused and screen.reset_pending,"paused reset opens confirmation")
	screen.press_action("cancel_reset")
	check(screen.paused and not screen.reset_pending and same_state(paused_before,screen.snapshot()),"cancel restores preexisting pause")
	screen.press_action("pause")
	screen.press_action("pause")
	await create_timer(0.15).timeout
	screen.queue_free()
	await create_timer(0.15).timeout
	print("M2 classic screen failures: %d" % failures)
	quit(0 if failures==0 else 1)
