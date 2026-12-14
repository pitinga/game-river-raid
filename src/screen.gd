extends "res://src/controls/game_screen.gd"
## Historical presentation kept for immutable characterization and old QA.
## The application entry point uses classic_screen.tscn instead.
const Model = preload("res://src/model.gd")
const View = preload("res://src/rendering/view_projection.gd")
const GameRenderer = preload("res://src/rendering/game_renderer.gd")
var m: Model = Model.new()
var player_screen_y: float = View.PLAYER_SCREEN_Y

func reset_game() -> void:
	m.reset()

func game_ended() -> bool:
	return m.ended

func toggle_pause() -> void:
	m.paused = not m.paused

func step_game(steer: int, throttle: int, fire: bool) -> void:
	m.step(float(steer),float(throttle),fire)

## Explicit post-ready binding for offline replay/capture. The caller owns the model clock.
func attach_external_model(external_model: Model) -> void:
	assert(is_node_ready())
	assert(external_model != null)
	set_physics_process(false)
	set_process_input(false)
	m = external_model
	clear_inputs()
	queue_redraw()

func draw_game() -> void:
	GameRenderer.draw(self,m,font,player_screen_y)
