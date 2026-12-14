extends RefCounted
## Per-tick sound commands, (control, frequency divisor, volume). The original
## TIA's two independent channels use modes 4, 8 and 12 in this game.
## No dependency on synthesis, renderer, audio device or reference media.
const PURE: int = 4
const NOISE: int = 8
const LOW_TONE: int = 12
const FLIGHT_VOLUMES: Vector3i = Vector3i(4,5,7) # brake, neutral, accelerate

static func channel_zero(previous: Vector3i, sound: int, count: int,
		active: bool, fuel: int, speed: int, throttle: int) -> Vector3i:
	assert(sound>=0 and sound<=4 and count>=0 and count<=63)
	assert(fuel>=0 and fuel<=65535 and speed>=0 and speed<=255 and throttle>=-1 and throttle<=1)
	match sound:
		1: return Vector3i(NOISE,28,count>>1)
		2: return Vector3i(NOISE,8,(count>>1)&15) # AUDV is four-bit, including exhaustion onset
		3: return Vector3i(PURE,15,count)
		4: return Vector3i(PURE,31,count)
	if not active:
		return Vector3i(previous.x,previous.y,0)
	if fuel<16384:
		var remaining: int = (63 if count==0 else count)-1
		if fuel<1024:
			return Vector3i(LOW_TONE,31-(fuel>>6),15)
		if remaining>=28:
			return Vector3i(LOW_TONE,remaining>>1,15)
	return Vector3i(NOISE,31-(speed>>4),FLIGHT_VOLUMES[throttle+1])

static func channel_one(previous: Vector3i, blast: int, shot: int, random: int) -> Vector3i:
	assert(blast>=0 and blast<=23 and shot>=0 and shot<=15 and random>=0 and random<=255)
	if blast>0:
		return Vector3i(NOISE,24|(random&7),4+(blast>>1))
	if shot>0:
		return Vector3i(LOW_TONE,28-shot,8)
	return Vector3i(previous.x,previous.y,0)
