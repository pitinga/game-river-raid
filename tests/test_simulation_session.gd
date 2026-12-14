extends SceneTree
const Session = preload("res://scripts/simulation/session.gd")
const Model = preload("res://src/model.gd")
var failures := 0

func check(ok: bool, name: String) -> void:
	if not ok:
		failures += 1
		push_error(name)

func _initialize() -> void:
	var valid := {"version":1,"seed":1982,"commands":[{"ticks":60,"steer":0.0,"throttle":0.0,"fire":true}]}
	check(Session.validate(valid) == "", "valid trace")
	for invalid in [null, [], {}, {"version":2,"seed":1,"commands":[]}]:
		check(Session.validate(invalid) != "", "reject invalid envelope")
	for invalid in [{"ticks":0,"steer":0,"throttle":0,"fire":true},{"ticks":1.5,"steer":0,"throttle":0,"fire":true},{"ticks":1,"steer":2,"throttle":0,"fire":true},{"ticks":1,"steer":0,"throttle":0,"fire":1},{"ticks":360001,"steer":0,"throttle":0,"fire":false}]:
		var spec := {"version":1,"seed":1982,"commands":[invalid]}
		check(Session.validate(spec) != "", "reject invalid command")
	var session := Session.new()
	var repeat := Session.new()
	var direct := Model.new()
	session.reset(1982)
	repeat.reset(1982)
	direct.reset(1982)
	for i in range(120):
		var steer := 0.25 if i < 30 else 0.0
		session.advance(steer,0.0,true)
		repeat.advance(steer,0.0,true)
		direct.step(steer,0.0,true)
		var baseline := session.observe(141.0)
		var lower_view := session.observe()
		check(lower_view.y == 148.5 and baseline.y == 141.0, "alternate camera observation")
		for field in ["distance","x","vx","speed","fuel","score","lives","sector","tick","ended"]:
			check(baseline[field] == lower_view[field], "camera-independent " + field)
		check(session.observe() == repeat.observe(), "alternate projection does not mutate model")
		check(session.model.distance == direct.distance and session.model.x == direct.x and session.model.fuel == direct.fuel and session.model.score == direct.score and session.model.lives == direct.lives and session.model.blocks == direct.blocks, "same production model")
	check(session.frame == 120, "frame count even after game over")
	session.reset(1982)
	check(session.frame == 0 and session.model.tick == 0 and not session.model.shot_live, "reset")
	print("M2 simulation session failures: %d" % failures)
	quit(0 if failures == 0 else 1)
