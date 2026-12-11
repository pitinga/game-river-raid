extends SceneTree
const Model = preload("res://src/model.gd")
var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void:
	var m: Model = Model.new()
	m.reset(1982)
	check(m.blocks.size() <= 12, "initial bounded buffer")
	check(is_equal_approx(m.lane_width(100.0),72.0),"early channel")
	check(is_equal_approx(m.lane_width(496.0),32.0),"bridge width")
	var reference: Model = Model.new()
	reference.reset(1982)
	check(m.make_block(12)==reference.make_block(12),"seeded block")
	# Real collision and projectile progression at the seam; synthetic setup, not a played route.
	m.distance=475.0
	m.x=80.0
	m.fuel=75.0
	m.ensure_buffer()
	var bridge_id := 15
	check(m.blocks.has(bridge_id),"bridge buffered ahead")
	var before: float = m.distance
	var old_tick: int = m.tick
	for i in range(50):
		m.step(0.0,0.0,true)
		check(m.distance > before,"monotonic successful crossing")
		before=m.distance
	check(m.sector==2,"crossed sector")
	check(m.destroyed.has(bridge_id),"bridge destroyed by shot")
	check(m.score>=500,"bridge score")
	check(m.lives==3,"no life loss at bridge")
	check(m.fuel<75.0 and m.fuel>60.0,"fuel not reset")
	check(m.tick==old_tick+50,"tick not reset")
	check(m.blocks.size()<=12,"bounded crossing buffer")
	# Equal fixed-step inputs over varying outer-frame schedules.
	for fps in [30,60,120]:
		var n: Model = Model.new()
		n.reset(1982)
		var acc:=0.0
		for i in range(fps*2):
			acc+=1.0/float(fps)
			while acc+0.000000001>=Model.STEP:
				n.step(0.0,0.0,true)
				acc-=Model.STEP
		check(n.tick==120,"fixed step tick count "+str(fps))
		check(is_equal_approx(n.distance,120.0),"fixed step distance "+str(fps))
	print("G01 PORT failures: ",failures)
	quit(failures)
