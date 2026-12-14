extends RefCounted
## Candidate deterministic composition. A logical occupancy provider is
## required; no fallback to approximate hitboxes, no replay-state injection.
## Not yet connected to the historical model or a calibrated Atari provider.
const Stream = preload("res://src/classic_world_stream.gd")
const Placement = preload("res://src/domain/classic_object_placement.gd")
const MotionSequence = preload("res://src/domain/classic_motion_sequence.gd")
const Motion = preload("res://src/domain/classic_enemy_motion.gd")
const Flight = preload("res://src/domain/classic_player_flight.gd")
const Scroll = preload("res://src/domain/classic_scroll.gd")
const Life = preload("res://src/domain/classic_lifecycle.gd")
const Fuel = preload("res://src/domain/classic_fuel.gd")
const Missile = preload("res://src/domain/classic_missile.gd")
const Score = preload("res://src/domain/classic_score.gd")
const Rules = preload("res://src/domain/classic_collision_rules.gd")
const Effects = preload("res://src/domain/classic_effects.gd")
const Raster = preload("res://src/domain/classic_occupancy_projection.gd")

class Slot:
	var previous_pattern: int = 12
	var pattern: int = 12
	var island: bool
	var light_land: bool = true
	var road: bool
	var shape: int
	var x: int
	var left: bool
	var scale: int = 1
	var activated: bool
	var patrol: bool
	var bridge_blast: bool

	func detached() -> Slot:
		var s := Slot.new()
		s.previous_pattern=previous_pattern
		s.pattern=pattern
		s.island=island
		s.light_land=light_land
		s.road=road
		s.shape=shape
		s.x=x
		s.left=left
		s.scale=scale
		s.activated=activated
		s.patrol=patrol
		s.bridge_blast=bridge_blast
		return s

class Snapshot:
	var frame: int
	var phase: int
	var mode: int
	var level: int
	var offset: int
	var scroll_fraction: int
	var rng: int
	var motion_rng: int
	var frame_counter: int
	var player: Flight.State
	var slots: Array[Slot] = []
	var reserves: int
	var score: int
	var fuel: int
	var missile_x: int
	var missile_y: int
	var faulted: bool
	var terminal_observed: bool
	var observed_pose: int
	var aircraft_remaining: int
	var effects: Effects.State

	## Shared terrain occupancy candidate. Road colors and enemy sprite
	## occupancy are separate; this mask is not inferred from captured RGB.
	func terrain_mask() -> PackedByteArray:
		var parts: Array[Vector3i] = []
		for slot in slots:
			parts.append(Vector3i(slot.previous_pattern,slot.pattern,int(slot.island)))
		return Raster.terrain_mask(parts,offset)

var _effects := Effects.State.new()
var _stream := Stream.new()
var _slots: Array[Slot] = []
var _life := Life.initial()
var _player := Flight.State.new()
var _projection: Callable
var _frame: int
var _offset: int
var _scroll_fraction: int
var _rng: int
var _motion_rng: int
var _frame_counter: int
var _reserves: int
var _score: int
var _fuel: int
var _missile_x: int
var _missile_y: int
var _section_end: bool
var _restart_checkpoint: Stream.Checkpoint
var _guided: bool
var _faulted: bool

## Initial motion seed/phase and difficulty switch are explicit configuration.
func _init(projection: Callable, motion_seed: int, counter: int,
		reserves: int, guided: bool) -> void:
	assert(projection.is_valid() and motion_seed>=0 and motion_seed<=255 and counter>=0 and counter<=255)
	assert(reserves>=0 and reserves<=9)
	_projection=projection
	_motion_rng=motion_seed
	_frame_counter=counter
	_reserves=reserves
	_guided=guided
	_reset_world(_stream.checkpoint())

func _reset_world(checkpoint: Stream.Checkpoint) -> void:
	_stream.restart_at(checkpoint)
	_rng=checkpoint.seed
	_slots.clear()
	for i in range(6):
		var slot := Slot.new()
		slot.light_land=checkpoint.level%2==1
		slot.road=i==5
		_slots.append(slot)
	_player=Flight.State.new()
	_player.speed=254
	_offset=0
	_scroll_fraction=0
	_fuel=Fuel.CAPACITY
	_missile_x=0
	_missile_y=Missile.DISABLED_Y
	_section_end=true

func snapshot() -> Snapshot:
	var s := Snapshot.new()
	s.frame=_frame
	s.phase=_life.phase
	s.mode=Life.mode_code(_life)
	s.level=_stream.checkpoint().level
	s.offset=_offset
	s.scroll_fraction=_scroll_fraction
	s.rng=_rng
	s.motion_rng=_motion_rng
	s.frame_counter=_frame_counter
	s.player=Flight.State.new()
	s.player.x=_player.x
	s.player.fraction=_player.fraction
	s.player.acceleration=_player.acceleration
	s.player.speed=_player.speed
	s.player.previous_right=_player.previous_right
	s.player.banked=_player.banked
	s.player.reflected=_player.reflected
	for slot in _slots:
		s.slots.append(slot.detached())
	s.reserves=_reserves
	s.score=_score
	s.fuel=_fuel
	s.missile_x=_missile_x
	s.missile_y=_missile_y
	s.faulted=_faulted
	s.terminal_observed=Life.terminal_observed(_life)
	s.observed_pose=Life.observed_pose(_life,_player.banked)
	s.aircraft_remaining=Life.aircraft_remaining(_life,_reserves)
	s.effects=_effects.detached()
	return s

func _scroll() -> void:
	var delta := Scroll.advance(_offset,_scroll_fraction,_player.speed)
	_offset=delta.offset
	_scroll_fraction=delta.fraction
	for i in range(delta.parts):
		var part := _stream.advance()
		_rng=part.rng
		var placed := Placement.place(part.placed_family,part.level,part.previous_pattern,part.pattern,
			part.island_state>=Stream.IslandState.ISLAND_ONLY,part.early_width_limit,part.rng&255)
		var s := Slot.new()
		s.previous_pattern=part.previous_pattern
		s.pattern=part.pattern
		s.island=part.island_state>=Stream.IslandState.ISLAND_ONLY
		s.light_land=part.light_land
		s.road=part.road
		s.x=placed.x
		s.left=placed.left
		s.scale=placed.scale
		match part.placed_family:
			"jet": s.shape=Motion.Shape.JET
			"heli": s.shape=Motion.spawn_helicopter(part.initial_family=="boat")
			"boat": s.shape=Motion.Shape.BOAT
			"bridge": s.shape=Motion.Shape.BRIDGE
			"house": s.shape=Motion.Shape.HOUSE
			"fuel": s.shape=Motion.Shape.FUEL
		_slots.remove_at(0)
		_slots.append(s)
		if part.road:
			_section_end=true

func _begin_loss(exhausted: bool = false) -> void:
	_effects.loss(exhausted)
	_restart_checkpoint=Stream.checkpoint_after_loss(_stream.checkpoint(),_rng,
		_slots[0].light_land,_slots[5].light_land,_slots[5].road,_section_end)
	_life=Life.begin_loss(_life)
	_missile_y=Missile.DISABLED_Y

func _destroy(index: int, crash: bool) -> void:
	var slot: Slot = _slots[index]
	var family: String = Rules.family_for_shape(slot.shape)
	slot.shape=Motion.Shape.EXPLOSION_2 if crash else Motion.Shape.EXPLOSION_1
	_effects.destroy(family=="bridge")
	if family=="bridge":
		_section_end=false
		slot.bridge_blast=true
		slot.x=68
		slot.scale=1
		slot.left=false
	var award := Score.award(_score,_reserves,family)
	_score=award.score
	_reserves=award.reserves
	if award.overflow and _life.phase==Life.Phase.ACTIVE:
		_begin_loss()

func _finish_tick(throttle: int) -> bool:
	_effects.finish(_life.phase==Life.Phase.ACTIVE,_fuel,_player.speed,throttle,_motion_rng)
	return true

## One complete candidate tick. Invalid projection fails closed; the instance
## becomes unusable and the incomplete tick cannot be exported as successful.
func step(steer: int, throttle: int, fire: bool) -> bool:
	assert(steer>=-1 and steer<=1 and throttle>=-1 and throttle<=1)
	if _faulted:
		return false
	if Life.terminal_observed(_life):
		return true
	if Life.scroll_enabled(_life):
		_scroll()
	var projected: Variant = _projection.call(snapshot())
	if not projected is Raster.Frame:
		_faulted=true
		return false
	var latches := Raster.contacts(projected as Raster.Frame)
	if latches==null:
		_faulted=true
		return false
	_effects.begin_display()
	_frame_counter=(_frame_counter-1)&255
	_motion_rng=MotionSequence.next_state(_motion_rng)
	var activation: int = MotionSequence.activation_slot(_motion_rng,_frame_counter)
	if activation>=0:
		_slots[activation].activated=true
	for i in range(6):
		var slot: Slot = _slots[i]
		var next := Motion.step(slot.shape,slot.x,slot.left,slot.patrol,slot.activated,
			latches.enemy_terrain[i]!=0,_frame_counter,_life.phase==Life.Phase.ACTIVE,_stream.checkpoint().level)
		slot.shape=next.shape
		slot.x=next.x
		slot.left=next.left
		slot.patrol=next.patrol
		if slot.shape==Motion.Shape.EMPTY:
			slot.bridge_blast=false
	var transition := Life.advance(_life,steer!=0 or throttle!=0 or fire,_reserves)
	_life=transition.state
	_frame+=1
	if transition.enter_terminal:
		# FinishGame initializes the counter before the next display update.
		_frame_counter=255
	if transition.reset_world:
		_reset_world(_restart_checkpoint)
	if transition.debit_reserve:
		_reserves-=1
	if not transition.run_active:
		return _finish_tick(throttle)
	if transition.start_flight:
		_player.speed=Flight.MIN_SPEED
	var shapes := PackedInt32Array()
	for slot in _slots:
		shapes.append(slot.shape)
	var contact := Rules.player_contact(shapes,latches.player_slot,latches.player_terrain)
	if contact.destroyed_slot>=0:
		if contact.bridge_contact:
			_section_end=false
		_begin_loss()
		_destroy(contact.destroyed_slot,true)
		return _finish_tick(throttle)
	if contact.refuel:
		_effects.refuel(_fuel+Fuel.REFILL>Fuel.CAPACITY)
		_fuel=Fuel.refill(_fuel)
	if contact.crash:
		_begin_loss()
		return _finish_tick(throttle)
	var consumption := Fuel.step(_fuel,false)
	_fuel=consumption.remaining
	if consumption.exhausted:
		_begin_loss(true)
		return _finish_tick(throttle)
	_player=Flight.step(_player,steer,throttle)
	var hit := Rules.missile_contact(shapes,latches.missile_slot,latches.missile_terrain)
	if hit.destroyed_slot>=0:
		_destroy(hit.destroyed_slot,false)
		if _life.phase!=Life.Phase.ACTIVE:
			return _finish_tick(throttle)
	var shot := Missile.step(_missile_y,_missile_x,_player.x,fire,latches.missile_terrain,
		hit.destroyed_slot>=0,_guided)
	_missile_x=shot.x
	_missile_y=shot.y
	if shot.launched:
		_effects.launch()
	return _finish_tick(throttle)
