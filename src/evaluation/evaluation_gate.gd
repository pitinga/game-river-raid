extends RefCounted
## Offline evaluation policy. No game state, network, or trusted-clock claim.
const DAY := 86400
const MIN_TIME := 1704067200
const MAX_TIME := 4102444800
const CLOCK_GRACE := 5
const CHECKPOINT_INTERVAL := 5
var enabled: bool
var reason := ""
var _valid_metadata: bool
var _build: int
var _expires: int
var _path: String
var _high := 0
var _saved := 0
var _anchor_wall := 0
var _anchor_ticks := -1
var _last_ticks := -1

func _init(mode: String, build: int, days: int, expires: int, feature: bool, path: String) -> void:
	enabled=mode!="RELEASE" or feature
	_build=build
	_expires=expires
	_path=path
	_valid_metadata=mode=="EVALUATION" and days>=1 and days<=365 and build>=MIN_TIME and build<=MAX_TIME and expires==build+days*DAY and expires<=MAX_TIME

## Derive the notice duration only from validated build metadata.
func duration_days() -> int:
	@warning_ignore("integer_division")
	return (_expires-_build)/DAY if _valid_metadata else 0

func _deny(why: String) -> bool:
	reason=why
	return false

## Returns zero for first launch and -1 for a malformed/unreadable record.
func _read_checkpoint(path: String) -> int:
	if not FileAccess.file_exists(path):
		return -1 if FileAccess.file_exists(path+".tmp") else 0
	var file := FileAccess.open(path,FileAccess.READ)
	if file==null:
		return -1
	var length := file.get_length()
	if length<1 or length>12:
		file.close()
		return -1
	var data := file.get_buffer(length)
	file.close()
	if data.size()!=length:
		return -1
	var raw := data.get_string_from_ascii()
	if not raw.is_valid_int():
		return -1
	var value := raw.to_int()
	return value if str(value)==raw and value>=MIN_TIME and value<=MAX_TIME else -1

func _save(value: int) -> bool:
	var tmp := _path+".tmp"
	var file := FileAccess.open(tmp,FileAccess.WRITE)
	if file==null:
		return false
	file.store_string(str(value))
	file.flush()
	var error := file.get_error()
	file.close()
	if error!=OK:
		return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(_path))!=OK:
		return false
	if _read_checkpoint(_path)!=value:
		return false
	_saved=value
	return true

## wall is integer UTC seconds; ticks is monotonic milliseconds since startup.
## Grace allows small clock corrections; the effective time never decreases.
## A denial is sticky for this process. Correcting the clock and relaunching
## can recover a clock error, but not an already persisted expiration.
func poll(wall: int, ticks: int, force_checkpoint: bool=false) -> bool:
	if not enabled:
		return true
	if not reason.is_empty():
		return false
	if not _valid_metadata:
		return _deny("metadata")
	if wall<_build or wall>MAX_TIME or ticks<0 or ticks<_last_ticks:
		return _deny("clock")
	if _anchor_ticks<0:
		_saved=_read_checkpoint(_path)
		if _saved<0:
			return _deny("storage")
		_high=maxi(wall,_saved)
		_anchor_wall=_high
		_anchor_ticks=ticks
	_last_ticks=ticks
	@warning_ignore("integer_division")
	var elapsed := (ticks-_anchor_ticks)/1000
	var monotonic_wall := _anchor_wall+elapsed
	var floor_time := maxi(_high,monotonic_wall)
	var effective := maxi(wall,floor_time)
	_high=effective
	if wall>monotonic_wall:
		_anchor_wall=wall
		_anchor_ticks=ticks
	if effective>=_expires:
		if not _save(mini(effective,MAX_TIME)):
			return _deny("storage")
		return _deny("expired")
	if wall+CLOCK_GRACE<floor_time:
		return _deny("clock")
	if force_checkpoint or _saved==0 or effective-_saved>=CHECKPOINT_INTERVAL:
		if not _save(effective):
			return _deny("storage")
	return true
