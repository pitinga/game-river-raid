extends SceneTree
const Life = preload("res://src/domain/classic_lifecycle.gd")
var failures: int = 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	var initial := Life.initial()
	var state := initial
	check(Life.mode_code(state)==127 and Life.scroll_enabled(state),"initial preparation")
	for i in range(1,80):
		var next := Life.advance(state,true,3)
		state = next.state
		check(Life.mode_code(state)==127-i and not next.debit_reserve and not next.run_active,"initial countdown ignores held fire")
	check(state.phase==Life.Phase.WAITING and not Life.scroll_enabled(state),"initial waiting stops scroll")
	check(Life.mode_code(initial)==127,"detached state")
	check(Life.observed_pose(state,false)==Life.Pose.HIDDEN,"ready boundary has no observed pose")
	check(Life.aircraft_remaining(state,3)==4,"ready aircraft count")
	var first_ready := state
	for i in range(1000):
		var idle := Life.advance(state,false,3)
		state = idle.state
		check(Life.mode_code(state)==48 and not idle.run_active and not idle.reset_world,"indefinite waiting")
	check(Life.observed_pose(state,false)==Life.Pose.STRAIGHT,"idle waiting selects straight pose")
	check(Life.observed_pose(first_ready,false)==Life.Pose.HIDDEN,"waiting update is detached")
	var started := Life.advance(state,true,3)
	check(started.run_active and started.start_flight and Life.mode_code(started.state)==0,"start same active tick")
	check(Life.observed_pose(started.state,true)==Life.Pose.BANKED and Life.observed_pose(started.state,false)==Life.Pose.STRAIGHT,"active pose")
	var loss := Life.begin_loss(started.state)
	check(Life.observed_pose(loss,false)==Life.Pose.EXPLOSION and Life.aircraft_remaining(loss,3)==4,"explosion retains current aircraft count")
	check(Life.mode_code(loss)==223 and not Life.scroll_enabled(loss),"loss immediately freezes scroll")
	state = loss
	for i in range(1,96):
		var next := Life.advance(state,true,3)
		state = next.state
		check(Life.mode_code(state)==223-i and not next.reset_world and not next.run_active,"death countdown")
	var reset := Life.advance(state,true,3)
	check(reset.reset_world and Life.mode_code(reset.state)==127 and not reset.debit_reserve,"reset after 96 ticks")
	state = reset.state
	var debits: int = 0
	for i in range(1,80):
		var next := Life.advance(state,true,3)
		state = next.state
		debits += int(next.debit_reserve)
		check(next.debit_reserve==(i==79),"debit only at preparation completion")
	check(debits==1 and Life.mode_code(state)==48,"one reserve consumed")
	started = Life.advance(state,true,2)
	check(started.start_flight and started.run_active,"restart after preparation")
	var dead := Life.begin_loss(started.state)
	for i in range(95):
		dead = Life.advance(dead,true,0).state
	check(Life.mode_code(dead)==128,"last aircraft explosion")
	var finished := Life.advance(dead,true,0)
	check(finished.enter_terminal and not finished.reset_world and not finished.debit_reserve and Life.mode_code(finished.state)==255,"terminal without restart")
	check(not Life.terminal_observed(finished.state),"internal game-over precedes final observed tick")
	check(Life.observed_pose(finished.state,false)==Life.Pose.HIDDEN and Life.aircraft_remaining(finished.state,0)==1,"internal terminal count")
	var observed := Life.advance(finished.state,true,0)
	check(Life.aircraft_remaining(observed.state,0)==0,"observed terminal count")
	check(Life.terminal_observed(observed.state) and Life.mode_code(observed.state)==255 and not observed.run_active and not observed.enter_terminal,"one final display tick")
	var still := Life.advance(observed.state,true,0)
	check(Life.terminal_observed(still.state) and not still.enter_terminal and not still.run_active,"terminal stable; no implicit new game")
	print("M2 classic lifecycle failures: %d" % failures)
	quit(0 if failures==0 else 1)
