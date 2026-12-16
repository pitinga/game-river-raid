extends "res://src/controls/game_screen.gd"
## Adaptive presentation shell only; old P02 screen remains isolated for M1 QA.
const Adaptive = preload("res://src/controls/adaptive_layout.gd")
const AdaptiveRenderer = preload("res://src/controls/adaptive_renderer.gd")
const Gesture = preload("res://src/controls/relative_direction.gd")
const NO_POINTER := -1
const MOUSE_POINTER := -2
var adaptive := Adaptive.new()
var control_overlay: Node2D
var direction_owner := NO_POINTER
var fire_owner := NO_POINTER
var direction_anchor := Vector2.ZERO
var direction_direct := false
var reset_pending := false
var remastered := false
var was_paused := false

func _ready() -> void:
	control_overlay=Node2D.new()
	control_overlay.name="ControlOverlay"
	control_overlay.z_index=1
	add_child(control_overlay)
	control_overlay.draw.connect(_draw_control_overlay)
	super._ready()

func clear_inputs() -> void:
	super.clear_inputs()
	direction_owner=NO_POINTER
	fire_owner=NO_POINTER
	direction_anchor=Vector2.ZERO
	direction_direct=false
	if is_inside_tree():
		queue_redraw()

func _layout() -> void:
	var display := Rect2(Vector2.ZERO,get_viewport_rect().size)
	var safe := display
	var cutouts: Array[Rect2] = []
	# SubViewport captures use their own full area; Android root uses actual safe area.
	if OS.has_feature("android") and get_viewport() == get_tree().root:
		var physical := DisplayServer.get_display_safe_area()
		if physical.has_area():
			var transform := get_viewport().get_screen_transform().affine_inverse()
			var candidate := transform*Rect2(physical)
			var usable := display.intersection(candidate)
			if usable.has_area():
				safe = usable
				for cutout in DisplayServer.get_display_cutouts():
					var clipped := display.intersection(transform*cutout)
					if clipped.has_area():
						cutouts.append(clipped)
	if not safe.has_area():
		return
	adaptive.configure_display(display,safe,cutouts)
	scale_factor = adaptive.factor
	offset = adaptive.offset
	clear_inputs()
	queue_redraw()

func game_rect() -> Rect2:
	return adaptive.game_rect(swapped)

func direction_offset() -> Vector2:
	return adaptive.direction_center(swapped)-Controls.DIRECTION_NEUTRAL

func fire_offset() -> Vector2:
	return adaptive.fire_center(swapped)-Controls.FIRE_CENTER

func direction_center() -> Vector2:
	return adaptive.direction_center(swapped)

func fire_center() -> Vector2:
	return adaptive.fire_center(swapped)

func aux_center(i: int) -> Vector2:
	return adaptive.aux_center(i,swapped)

func direction_at(p: Vector2) -> String:
	if direction_owner==NO_POINTER:
		return "direction"
	var previous := mouse_action if direction_owner==MOUSE_POINTER else str(fingers.get(direction_owner,"direction"))
	if direction_direct:
		return Gesture.direct_command(p-direction_center(),previous)
	return Gesture.command(p-direction_anchor,previous)

func action_at(pos: Vector2) -> String:
	if not adaptive.touch_allowed(pos):
		return ""
	var p := (pos-offset)/scale_factor
	if reset_pending:
		if adaptive.cancel_rect(swapped).has_point(p):
			return "cancel_reset"
		if adaptive.confirm_rect(swapped).has_point(p):
			return "confirm_reset"
		return ""
	for i in range(Adaptive.AUX_ACTIONS.size()):
		if adaptive.aux_rect(i,swapped).has_point(p):
			return Adaptive.AUX_ACTIONS[i]
	if adaptive.hit_region(true,swapped).has_point(p):
		return "direction"
	if adaptive.hit_region(false,swapped).has_point(p):
		return "fire"
	return ""

func is_game_paused() -> bool:
	return false

func press_action(action: String) -> void:
	if reset_pending:
		if action == "cancel_reset":
			reset_pending=false
			clear_inputs()
			if not was_paused:
				toggle_pause()
		elif action == "confirm_reset":
			reset_pending=false
			clear_inputs()
			reset_game()
		queue_redraw()
		return
	if action == "style":
		remastered = not remastered
		queue_redraw()
		return
	if action == "cancel_reset" or action == "confirm_reset":
		return
	if action == "reset":
		was_paused=is_game_paused()
		reset_pending=true
		clear_inputs()
		if not was_paused:
			toggle_pause()
		queue_redraw()
		return
	# Do not delegate terminal input to the historical P02 implicit-reset
	# fallback. Swapping remains a harmless layout preference at Game Over.
	if game_ended() and action!="swap":
		return
	super.press_action(action)
	queue_redraw()

func set_pointer_action(pointer: int, action: String) -> void:
	if pointer==MOUSE_POINTER:
		mouse_action=action
	elif action.is_empty():
		fingers.erase(pointer)
	else:
		fingers[pointer]=action

func begin_pointer(pointer: int, position: Vector2) -> void:
	if pointer==direction_owner or pointer==fire_owner:
		return
	var action := action_at(position)
	if action!="direction" and action!="fire":
		press_action(action)
		return
	if reset_pending or is_game_paused():
		return
	if game_ended():
		return
	if action=="direction" and direction_owner==NO_POINTER:
		direction_owner=pointer
		direction_anchor=(position-offset)/scale_factor
		var delta := direction_anchor-direction_center()
		direction_direct=Gesture.direct_start(delta)
		set_pointer_action(pointer,Gesture.direct_command(delta,"direction") if direction_direct else "direction")
	elif action=="fire" and fire_owner==NO_POINTER:
		fire_owner=pointer
		set_pointer_action(pointer,"fire")
	queue_redraw()

func move_pointer(pointer: int, position: Vector2) -> void:
	if pointer==direction_owner:
		set_pointer_action(pointer,direction_at((position-offset)/scale_factor))
		queue_redraw()

func end_pointer(pointer: int) -> void:
	if pointer==direction_owner:
		direction_owner=NO_POINTER
		direction_anchor=Vector2.ZERO
		direction_direct=false
	if pointer==fire_owner:
		fire_owner=NO_POINTER
	set_pointer_action(pointer,"")
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			begin_pointer(event.index,event.position)
		else:
			end_pointer(event.index)
	elif event is InputEventScreenDrag:
		move_pointer(event.index,event.position)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			begin_pointer(MOUSE_POINTER,event.position)
		else:
			end_pointer(MOUSE_POINTER)
	elif event is InputEventMouseMotion:
		move_pointer(MOUSE_POINTER,event.position)
	elif event is InputEventKey and event.pressed and not event.echo:
		if reset_pending:
			if event.keycode==KEY_ESCAPE:
				press_action("cancel_reset")
			elif event.keycode==KEY_ENTER:
				press_action("confirm_reset")
		elif event.keycode==KEY_ENTER and game_ended():
			press_action("reset")
		elif event.keycode==KEY_ESCAPE or event.keycode==KEY_P:
			press_action("pause")

func _draw() -> void:
	draw_set_transform(offset,0,Vector2.ONE*scale_factor)
	var pressed: Array[bool] = []
	for action in Controls.DIRECTION_ACTIONS:
		pressed.append(active(action))
	AdaptiveRenderer.draw(self,adaptive,swapped,active("fire"),pressed,is_game_paused(),font,remastered)
	draw_set_transform(offset+(game_rect().position-Scale.LEGACY_ORIGIN*Scale.LEGACY_FACTOR)*scale_factor,0,Vector2.ONE*scale_factor*Scale.LEGACY_FACTOR)
	draw_game()
	if is_instance_valid(control_overlay):
		control_overlay.queue_redraw()

func _draw_control_overlay() -> void:
	control_overlay.draw_set_transform(offset,0,Vector2.ONE*scale_factor)
	var pressed: Array[bool] = []
	for action in Controls.DIRECTION_ACTIONS:
		pressed.append(active(action))
	AdaptiveRenderer.draw_overlay(control_overlay,adaptive,swapped,active("fire"),pressed)
	if reset_pending:
		AdaptiveRenderer.draw_reset(control_overlay,adaptive,swapped,font)
