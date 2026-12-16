extends SceneTree
const Gate = preload("res://src/evaluation/evaluation_gate.gd")
const Screen = preload("res://src/classic_screen.gd")
const Stamp = preload("res://src/evaluation/build_stamp.gd")
const Notice = preload("res://src/evaluation/evaluation_notice.gd")
const BUILD := 1797292800
const DAYS := 30
const END := BUILD+30*86400
var failures := 0
var checks := 0
var prefix := "user://id05-test-"+str(OS.get_process_id())+"-"
var paths: Array[String] = []

class TestScreen extends Screen:
	var test_wall: int
	var test_ticks: int
	func _evaluation_now() -> int:
		return test_wall
	func _evaluation_ticks() -> int:
		return test_ticks

func check(value: bool, label: String) -> void:
	checks+=1
	if not value:
		failures+=1
		push_error("ID-05: "+label)

func path_for(label: String) -> String:
	var path := prefix+label
	paths.append(path)
	for p in [path,path+".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	return path

func gate(path: String) -> Gate:
	return Gate.new("EVALUATION",BUILD,DAYS,END,true,path)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	check(Notice.explanation("expired",30)=="The 30-day evaluation period has ended.","default notice uses stamped duration")
	check(Notice.explanation("expired",7)=="The 7-day evaluation period has ended.","non-default notice uses stamped duration")
	check(Notice.explanation("expired",1)=="The 1-day evaluation period has ended.","one day duration notice")
	check(Notice.explanation("clock",7)=="Check the device date and time, then reopen the game.","clock notice unchanged")
	check(Notice.explanation("metadata",0)=="Evaluation data could not be validated." and Notice.explanation("storage",7)=="Evaluation data could not be validated.","metadata and storage notices unchanged")
	var seven := Gate.new("EVALUATION",BUILD,7,BUILD+7*86400,true,path_for("seven-days"))
	check(seven.duration_days()==7 and seven.poll(BUILD+7*86400-1,0),"seven-day build uses actual stamped duration")
	check(not seven.poll(BUILD+7*86400,1000) and Notice.explanation(seven.reason,seven.duration_days())=="The 7-day evaluation period has ended.","seven-day gate and notice agree at expiry")
	check(Stamp.BUILD_TYPE=="RELEASE" and Stamp.BUILD_UTC==0 and Stamp.EXPIRATION_UTC==0,"source checkout has unrestricted stamp")
	var p := path_for("release")
	var release := Gate.new("RELEASE",0,0,0,false,p)
	check(release.poll(1,0,true) and release.poll(END+999999,1000,true),"release unrestricted even with dates outside evaluation")
	check(not FileAccess.file_exists(p),"release never writes evaluation state")
	var missing := Gate.new("RELEASE",0,0,0,true,p)
	check(not missing.poll(BUILD,0) and missing.reason=="metadata","evaluation preset without stamp fails closed")
	var invalid := Gate.new("EVALUATION",BUILD,DAYS,END+1,true,p)
	check(not invalid.poll(BUILD,0) and invalid.reason=="metadata","invalid expiration rejected")
	var wrong_days := Gate.new("EVALUATION",BUILD,0,BUILD,true,p)
	check(not wrong_days.poll(BUILD,0),"zero day metadata rejected")
	var unmarked := Gate.new("EVALUATION",BUILD,DAYS,END,false,path_for("unmarked"))
	check(not unmarked.poll(END,0) and unmarked.reason=="expired","evaluation stamp enforced even without feature")
	var early := gate(path_for("early"))
	check(not early.poll(BUILD-1,0) and early.reason=="clock","pre-build clock rejected")
	var first := gate(path_for("first"))
	check(first.poll(BUILD,0),"first instant valid")
	var late := gate(path_for("late"))
	check(late.poll(END-1,0),"first install on last second valid")
	check(not late.poll(END,1000) and late.reason=="expired","exact expiration boundary blocks")
	check(not late.poll(BUILD,2000,true),"expired session cannot unlock")
	var after := gate(path_for("after"))
	check(not after.poll(END+1,0) and after.reason=="expired","late first install denied")
	p=path_for("persist")
	var persisted := gate(p)
	check(persisted.poll(BUILD+100,0),"initial checkpoint")
	check(FileAccess.file_exists(p),"checkpoint stored")
	check(persisted.poll(BUILD+120,20000),"checkpoint advanced")
	var relaunched := gate(p)
	check(not relaunched.poll(BUILD+110,0) and relaunched.reason=="clock","rollback after relaunch rejected")
	var recovered := gate(p)
	check(recovered.poll(BUILD+120,0),"corrected clock accepted after relaunch")
	p=path_for("expired")
	var exp := gate(p)
	check(not exp.poll(END,0,true),"expiry persisted")
	var expired_again := gate(p)
	check(not expired_again.poll(END-2,0),"persisted expiry cannot unlock by small rollback")
	var grace := gate(path_for("grace"))
	check(grace.poll(BUILD+50,0),"clock baseline")
	check(grace.poll(BUILD+48,1000),"small clock adjustment tolerated")
	check(not grace.poll(BUILD+44,2000) and grace.reason=="clock","larger rollback denied")
	var frozen := gate(path_for("freeze"))
	check(frozen.poll(BUILD+10,0),"frozen clock starts")
	check(not frozen.poll(BUILD+10,6000) and frozen.reason=="clock","monotonic elapsed detects frozen wall clock")
	var backwards_tick := gate(path_for("ticks"))
	check(backwards_tick.poll(BUILD+10,1000),"monotonic start")
	check(not backwards_tick.poll(BUILD+10,999),"monotonic rollback denied")
	p=path_for("corrupt")
	var file := FileAccess.open(p,FileAccess.WRITE)
	file.store_string("not a timestamp")
	file.close()
	var corrupt := gate(p)
	check(not corrupt.poll(BUILD,0) and corrupt.reason=="storage","corrupt checkpoint denied")
	p=path_for("interrupted")
	file=FileAccess.open(p+".tmp",FileAccess.WRITE)
	file.store_string(str(BUILD))
	file.close()
	var interrupted := gate(p)
	check(not interrupted.poll(BUILD,0) and interrupted.reason=="storage","interrupted first checkpoint denied")
	var io_failure := gate(prefix+"missing-dir/checkpoint")
	check(not io_failure.poll(BUILD,0) and io_failure.reason=="storage","unwritable storage denied")
	# Real screen: denied launch must never initialize simulation or audio.
	var denied := TestScreen.new()
	denied._evaluation=gate(path_for("denied-screen"))
	denied.test_wall=END
	root.add_child(denied)
	check(denied._evaluation_locked and denied._core==null and denied._audio==null,"expired launch does not initialize game")
	check(not denied.is_physics_processing() and not denied.is_processing_input(),"expired launch input and ticks disabled")
	denied.reset_game()
	check(denied._core==null,"reset cannot bypass startup lock")
	denied.free()
	# Start a real active scene; expire while playing and confirm all routes stop.
	var playing := TestScreen.new()
	playing._evaluation=gate(path_for("playing-screen"))
	playing.test_wall=END-2
	root.add_child(playing)
	playing.set_physics_process(false)
	playing.step_game(1,0,true)
	var frame := playing.snapshot().frame
	var audio := playing.audio_ticks()
	check(frame>0 and not playing._evaluation_locked,"valid build plays normally")
	playing.begin_pointer(0,playing.offset+playing.fire_center()*playing.scale_factor)
	playing.test_wall=END
	playing.test_ticks=2000
	playing._process(0.0)
	check(playing._evaluation_locked and not playing.is_processing_input() and not playing.is_physics_processing(),"active play expires")
	check(playing.fingers.is_empty() and playing.mouse_action.is_empty() and playing.fire_owner==playing.NO_POINTER,"expiry clears held input")
	playing.step_game(1,1,true)
	playing.reset_game()
	playing.toggle_pause()
	playing.press_action("confirm_reset")
	playing.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(playing.snapshot().frame==frame and playing.audio_ticks()==audio and playing.paused,"reset resume and direct step cannot bypass lock")
	check(playing._audio._playback==null and not playing._audio._player.playing,"expiry silences audio")
	await create_timer(0.15).timeout
	playing.free()
	# Paused/backgrounded game must check immediately upon resume.
	var paused_screen := TestScreen.new()
	paused_screen._evaluation=gate(path_for("paused-screen"))
	paused_screen.test_wall=END-1
	root.add_child(paused_screen)
	paused_screen.toggle_pause()
	paused_screen.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	paused_screen.test_wall=END
	paused_screen.test_ticks=1000
	paused_screen.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	check(paused_screen._evaluation_locked and not paused_screen.is_physics_processing(),"resume checks expiry while paused")
	await create_timer(0.15).timeout
	paused_screen.free()
	for path in paths:
		for pth in [path,path+".tmp"]:
			if FileAccess.file_exists(pth):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(pth))
	print("ID-05 evaluation checks: ",checks)
	print("ID-05 evaluation failures: ",failures)
	quit(1 if failures else 0)
