extends SceneTree
const Fuel = preload("res://src/domain/classic_fuel.gd")
const Missile = preload("res://src/domain/classic_missile.gd")
const Score = preload("res://src/domain/classic_score.gd")
var failures: int = 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	for fuel in range(65536):
		var normal := Fuel.step(fuel,false)
		var filled := Fuel.step(fuel,true)
		check(normal.exhausted == (fuel < 32) and normal.remaining == (fuel if fuel < 32 else fuel-32),"consume")
		# Refill increases the high byte; on overflow the full tank is restored.
		var after_refill: int = mini(65535,fuel+512)
		check(not filled.exhausted and filled.remaining == after_refill-32,"refill")
	check(Fuel.step(65279,true).remaining == 65503,"observed saturation")
	check(Fuel.step(65503,true).remaining == 65503,"maintain full")
	check(Fuel.step(32,false).remaining == 0 and not Fuel.step(32,false).exhausted,"zero reached before exhaustion")
	check(Fuel.step(31,false).exhausted,"insufficient fuel triggers loss")
	var shot := Missile.step(180,0,76,true,false,false,true)
	check(shot.y == 13 and shot.x == 81 and shot.launched,"fire from idle")
	var flying := Missile.step(shot.y,shot.x,80,false,false,false,true)
	check(flying.y == 19 and flying.x == 85 and not flying.launched,"guided movement")
	var direct := Missile.step(shot.y,shot.x,80,false,false,false,false)
	check(direct.y == 19 and direct.x == 81,"direct movement")
	check(Missile.step(shot.y,shot.x,80,true,true,false,true).y == 180,"terrain hit suppresses same tick fire")
	check(Missile.step(shot.y,shot.x,80,true,false,true,true).y == 180,"target hit suppresses same tick fire")
	check(Missile.step(157,81,80,true,false,false,true).y == 163,"last step beyond visible field")
	check(Missile.step(163,81,80,true,false,false,true).y == 13,"held fire relaunch")
	check(Missile.step(163,81,80,false,false,false,true).y == 180,"expired shot disabled")
	check(Missile.step(180,0,76,false,false,false,true).y == 180,"no automatic firing")
	check(Score.points("jet")==100 and Score.points("heli")==60 and Score.points("boat")==30 and Score.points("bridge")==500 and Score.points("house")==0 and Score.points("fuel")==80,"original scores")
	var award := Score.award(9950,4,"fuel")
	check(award.score == 10030 and award.reserves == 5 and award.bonus == 1,"bonus life")
	award = Score.award(9950,9,"fuel")
	check(award.score == 10030 and award.reserves == 9 and award.bonus == 0,"reserve cap")
	award = Score.award(999990,4,"boat")
	check(award.overflow and award.reserves == 0,"terminal score overflow")
	print("M2 classic combat/fuel failures: %d" % failures)
	quit(0 if failures == 0 else 1)
