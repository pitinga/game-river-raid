extends "res://src/controls/adaptive_game_screen.gd"
## Main-scene composition. Collision projection is still domain-only. Retain
## the exact pre-update projection for display, then submit audio from the
## committed post-update state, once per actual simulation tick.
const Evaluation = preload("res://src/evaluation/evaluation_gate.gd")
const BuildStamp = preload("res://src/evaluation/build_stamp.gd")
const EvaluationNotice = preload("res://src/evaluation/evaluation_notice.gd")
const Core = preload("res://src/domain/classic_frame_engine.gd")
const Provider = preload("res://src/domain/classic_object_projection.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")
const Field = preload("res://src/rendering/classic_field_raster.gd")
const Aircraft = preload("res://src/rendering/remastered_aircraft.gd")
const Fuel = preload("res://src/domain/classic_fuel.gd")
const Hud = preload("res://src/rendering/hud_renderer.gd")
const Overlay = preload("res://src/rendering/overlay_renderer.gd")
const Audio = preload("res://src/audio/classic_audio_player.gd")
const MOTION_SEED: int = 196
const INITIAL_COUNTER: int = 189
const INITIAL_RESERVES: int = 3
const GUIDED: bool = true
var _core: Core
var _state: Core.Snapshot
var _pending_state: Core.Snapshot
var _pending_frame: Raster.Frame
var _display_fuel: int
var _field_image: Image
var _aircraft := Aircraft.new()
var _texture: ImageTexture
var _remastered_texture: ImageTexture
var _audio: Audio
var _app_suspended: bool
var _shutting_down: bool
var paused: bool
var faulted: bool
var _evaluation: Evaluation
var _evaluation_locked := false
var _last_evaluation_check := -1000

func _ready() -> void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	# Only the real application scene owns the desktop/Android quit policy.
	if get_tree().current_scene==self:
		get_tree().auto_accept_quit=false
		get_tree().quit_on_go_back=false
	if _evaluation==null:
		_evaluation=Evaluation.new(BuildStamp.BUILD_TYPE,BuildStamp.BUILD_UTC,BuildStamp.EVALUATION_DAYS,BuildStamp.EXPIRATION_UTC,OS.has_feature("evaluation"),"user://evaluation-clock-v1")
	if not _evaluation_check(true):
		get_viewport().size_changed.connect(queue_redraw)
		return
	_audio=Audio.new()
	add_child(_audio)
	super._ready()
	set_process(_evaluation.enabled)

func _evaluation_now() -> int:
	return int(Time.get_unix_time_from_system())

func _evaluation_ticks() -> int:
	return Time.get_ticks_msec()

func _evaluation_check(force_checkpoint: bool=false) -> bool:
	if _evaluation_locked:
		return false
	if _evaluation==null or not _evaluation.enabled:
		return true
	_last_evaluation_check=_evaluation_ticks()
	if _evaluation.poll(_evaluation_now(),_last_evaluation_check,force_checkpoint):
		return true
	_evaluation_locked=true
	paused=true
	reset_pending=false
	clear_inputs()
	set_physics_process(false)
	set_process_input(false)
	set_process(false)
	if _audio!=null:
		_audio.suspend()
	if is_instance_valid(control_overlay):
		control_overlay.hide()
	queue_redraw()
	return false

func _process(_delta: float) -> void:
	if _evaluation_ticks()-_last_evaluation_check>=1000:
		_evaluation_check()

func _draw() -> void:
	if _evaluation_locked:
		EvaluationNotice.draw(self,font,get_viewport_rect().size,_evaluation.reason,_evaluation.duration_days())
	else:
		super._draw()

func press_action(action: String) -> void:
	if not _evaluation_locked:
		super.press_action(action)

func reset_game() -> void:
	if _evaluation_locked:
		return
	clear_inputs()
	paused=false
	faulted=false
	_pending_state=null
	_pending_frame=null
	_core=Core.new(_project,MOTION_SEED,INITIAL_COUNTER,INITIAL_RESERVES,GUIDED)
	_state=_core.snapshot()
	present(_state,Provider.project(_state))
	if _audio!=null:
		if not _audio.restart():
			push_warning("Classic audio generator unavailable; simulation continues")
		if _app_suspended:
			_audio.suspend()
	queue_redraw()

func _project(state: Core.Snapshot) -> Raster.Frame:
	var frame := Provider.project(state)
	_pending_state=state
	_pending_frame=frame
	return frame

func present(state: Core.Snapshot, frame: Raster.Frame) -> void:
	_display_fuel=state.fuel
	var base := Field.render_base(state,frame)
	_aircraft.capture(state.phase, state.player.x, state.player.banked, state.player.reflected, frame)
	_field_image=base.duplicate() as Image
	Field.paint_mask(_field_image,frame.player,Field.Palette.COLORS.ink)
	Field.paint_mask(_field_image,frame.missile,Field.Palette.COLORS.ink)
	if _aircraft.is_visible():
		Field.paint_mask(base,frame.missile,Field.Palette.COLORS.ink)
		if _remastered_texture==null:
			_remastered_texture=ImageTexture.create_from_image(base)
		else:
			_remastered_texture.update(base)
	if _texture==null:
		_texture=ImageTexture.create_from_image(_field_image)
	else:
		_texture.update(_field_image)

func snapshot() -> Core.Snapshot:
	return _core.snapshot()

func field_image() -> Image:
	return _field_image.duplicate() as Image

func displayed_fuel() -> int:
	return _display_fuel

func audio_ticks() -> int:
	return _audio.generated_ticks if _audio!=null else 0

func game_ended() -> bool:
	return faulted or (_state!=null and _state.terminal_observed)

func is_game_paused() -> bool:
	return paused

func toggle_pause() -> void:
	if _evaluation_locked:
		return
	paused=not paused
	clear_inputs()
	if _audio!=null:
		if paused:
			_audio.suspend()
		elif not _app_suspended and not game_ended():
			_audio.resume()
	queue_redraw()

func _notification(what: int) -> void:
	super._notification(what)
	if _shutting_down:
		return
	if (what==NOTIFICATION_WM_CLOSE_REQUEST or what==NOTIFICATION_WM_GO_BACK_REQUEST) and is_inside_tree() and get_tree().current_scene==self:
		request_shutdown()
		return
	if what==NOTIFICATION_APPLICATION_FOCUS_IN or what==NOTIFICATION_APPLICATION_RESUMED:
		if not _evaluation_check(true):
			return
	elif what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED:
		_evaluation_check(true)
	if what==NOTIFICATION_APPLICATION_PAUSED:
		_app_suspended=true
		if _audio!=null:
			_audio.suspend()
	elif what==NOTIFICATION_APPLICATION_RESUMED:
		_app_suspended=false
		if _audio!=null and not paused and not game_ended():
			_audio.resume()

## Give the mixer time to release its generator playback reference on normal
## desktop close or Android Back. Forced engine termination bypasses this path.
func request_shutdown() -> void:
	if _shutting_down:
		return
	_evaluation_check(true)
	_shutting_down=true
	set_physics_process(false)
	set_process_input(false)
	clear_inputs()
	if _audio!=null:
		_audio.suspend()
	await get_tree().create_timer(0.15).timeout
	get_tree().quit(0)

func step_game(steer: int, throttle: int, fire: bool) -> void:
	if _evaluation_locked or _shutting_down or _core==null or paused or _app_suspended or game_ended():
		return
	if not _core.step(steer,throttle,fire):
		faulted=true
		clear_inputs()
		_pending_state=null
		_pending_frame=null
		_audio.suspend()
		push_error("Classic simulation failed; reset required")
		return
	var next := _core.snapshot()
	if next.frame==_state.frame:
		return
	assert(_pending_state!=null and _pending_frame!=null and next.frame==_pending_state.frame+1)
	_state=next
	present(_pending_state,_pending_frame)
	_pending_state=null
	_pending_frame=null
	_audio.submit(_state.effects.channel0,_state.effects.channel1)
	if game_ended():
		clear_inputs()
	queue_redraw()

func draw_game() -> void:
	if _texture==null or _state==null:
		return
	if remastered and _aircraft.is_visible():
		draw_texture_rect(_remastered_texture,Scale.FIELD,false)
		_aircraft.draw(self)
	else:
		draw_texture_rect(_texture,Scale.FIELD,false)
	Hud.draw(self,_state.score,_state.aircraft_remaining,100.0*float(_display_fuel)/float(Fuel.CAPACITY),_state.level,font)
	Overlay.draw(self,paused,game_ended(),font)
