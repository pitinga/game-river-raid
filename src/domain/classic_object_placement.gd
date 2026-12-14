extends RefCounted
## Pure nominal spawn placement; no motion, collision, render or camera state.
## x is the classic positioning coordinate before the same-frame enemy update.
class Spawn:
	var x: int
	var left: bool
	var scale: int

static func place(family: String, level: int, previous: int, current: int,
		island: bool, early_width_limit: bool, random_low: int) -> Spawn:
	assert(family in ["bridge","house","boat","heli","jet","fuel"])
	assert(level >= 1 and level <= 48)
	assert(previous >= 0 and previous <= 14 and current >= 0 and current <= 14)
	assert(random_low >= 0 and random_low <= 255)
	var result := Spawn.new()
	result.scale = 4 if family == "bridge" else (2 if family in ["house","boat"] else 1)
	var negative: bool = (random_low & 128) != 0
	var straight: bool = level % 2 == 1
	var margin: int = 6 if early_width_limit else 0
	if family == "bridge":
		result.x = 63
	elif family == "house":
		var narrower: int = mini(previous,current)
		if straight:
			result.x = 9 + (random_low & 31)
			if result.x >= 25:
				result.x += 93
		else:
			result.x = 71 if island and narrower != 0 else house_bank_x(narrower)
		result.left = negative
	elif straight and previous == current:
		var maximum: int = (97 if result.scale == 2 else 106) - margin
		result.x = mini(46 + (random_low & 63) + margin,maximum)
		result.left = negative and family != "fuel"
	else:
		var wider: int = maxi(previous,current)
		var center_island: bool = island and wider != 0
		var boundary: int = 80 - 4 * wider if center_island else 16 + 4 * wider
		var left_facing: bool = not negative if center_island else negative
		var width_adjustment: int = 10 if result.scale == 2 else 0
		var fuel_adjustment: int = 0 if family == "fuel" else 1
		if center_island:
			result.x = boundary - 9 - fuel_adjustment - margin - width_adjustment if left_facing else 160 - boundary + 2 + margin
		else:
			result.x = 160 - boundary - 9 - fuel_adjustment - margin - width_adjustment if left_facing else boundary + 2 + margin
		result.left = left_facing and family != "fuel"
	assert(result.x >= 0 and result.x < 160)
	return result

## Odd-width banks use alternating sides and special narrow-end positions.
## Express the observed historical placement behavior as arithmetic.
static func house_bank_x(pattern: int) -> int:
	match pattern:
		0: return 143
		1: return 141
		2: return 7
		3: return 10
		5: return 13
	return 2 * pattern + 4 if pattern % 2 == 1 else 140 - 2 * pattern
