extends RefCounted
## Points/reserve rules. Reserve count is the original display count, not ALE lives.
## Collision outcome and terminal mode scheduling remain owned by the caller.
const BONUS_INTERVAL: int = 10000
const MAX_RESERVES: int = 9
const MAX_SCORE: int = 999990

class Award:
	var score: int
	var reserves: int
	var bonus: int
	var overflow: bool

static func points(family: String) -> int:
	match family:
		"jet": return 100
		"heli": return 60
		"boat": return 30
		"bridge": return 500
		"house": return 0
		"fuel": return 80
	assert(false,"unsupported object family")
	return 0

static func award(current: int, reserves: int, family: String) -> Award:
	assert(current >= 0 and current <= MAX_SCORE and current % 10 == 0)
	assert(reserves >= 0 and reserves <= MAX_RESERVES)
	var result := Award.new()
	var total: int = current + points(family)
	result.overflow = total > MAX_SCORE
	result.score = mini(total,MAX_SCORE)
	if result.overflow:
		result.reserves = 0
		return result
	@warning_ignore("integer_division")
	var crossed: int = total / BONUS_INTERVAL - current / BONUS_INTERVAL
	result.bonus = mini(crossed,MAX_RESERVES-reserves)
	result.reserves = reserves + result.bonus
	return result
