class_name GatheringRound
extends RefCounted
## Rules for one gathering game. Its random stream is separate from the world.

enum Strike { IGNORED, HIT, MISS }

const WOOD: StringName = &"wood"
const FOOD: StringName = &"food"
const HUNT: StringName = &"hunt"
const FLOOD_DEBRIS: StringName = &"flood_debris"
const WOODLAND_RUN: StringName = &"woodland_run"
const WINTER_SUPPLY: StringName = &"winter_supply"
const WOOD_ROUND_SECONDS: float = 10.0
const MISS_SECONDS: float = 1.0
const WEDGE_TRAVEL: int = 40
const HIT_TOLERANCE: int = 4
const WEDGE_SPEED: float = 36.0
const SPEED_PER_LOG: float = 9.0
const MAX_WEDGE_SPEED: float = 72.0
const REEL_TIME: float = 6.0
const TUG_START: float = 0.6

var resource: StringName
var completed: bool = false
var hunt: HuntShot
var flood_debris: FloodDebrisRound
var woodland_run: WoodlandRun
var winter_supply: WinterSupplyRound
var wood_started: bool = false
var wood_time_left: float = WOOD_ROUND_SECONDS
var logs_split: int = 0
var mark_offset: int = -1
var big_fish: bool
var hooked: bool = false
var fish_escaped: bool = false
var tug_grip: float = 0.0
var reeled: float = 0.0

var _rng: RandomNumberGenerator
var _wedge_phase: float
var _next_pull: float
var _pulls_left: int


func _init(kind: StringName, rng: RandomNumberGenerator) -> void:
	resource = kind
	_rng = rng
	if resource == WOOD:
		_next_log()
	elif resource == FOOD:
		big_fish = _rng.randf() < 0.35
		_pulls_left = 3 if big_fish else 2
		_next_pull = _rng.randf_range(0.8, 1.4)
	elif resource == HUNT:
		hunt = HuntShot.new(_rng)
	elif resource == FLOOD_DEBRIS:
		flood_debris = FloodDebrisRound.new(_rng)
	elif resource == WOODLAND_RUN:
		woodland_run = WoodlandRun.new(_rng)
	elif resource == WINTER_SUPPLY:
		winter_supply = WinterSupplyRound.new(_rng)
	else:
		push_error("Unknown gathering minigame: %s" % resource)


func start_wood() -> void:
	wood_started = true


func advance_wood(delta: float, sweep: bool = true) -> void:
	if not wood_started or completed:
		return
	var elapsed: float = minf(delta, wood_time_left)
	if sweep:
		_wedge_phase = fposmod(_wedge_phase + elapsed * wedge_speed(), 2.0 * WEDGE_TRAVEL)
	_spend_wood_time(elapsed)


func wedge_speed() -> float:
	return minf(WEDGE_SPEED + logs_split * SPEED_PER_LOG, MAX_WEDGE_SPEED)


func hit_tolerance() -> int:
	return maxi(2, HIT_TOLERANCE - floori(logs_split / 2.0))


func wedge_offset() -> int:
	return roundi(WEDGE_TRAVEL - absf(_wedge_phase - WEDGE_TRAVEL))


func wedge_on_mark() -> bool:
	return absi(wedge_offset() - mark_offset) <= hit_tolerance()


func strike() -> Strike:
	if not wood_started or completed:
		return Strike.IGNORED
	if not wedge_on_mark():
		_spend_wood_time(MISS_SECONDS)
		return Strike.MISS
	logs_split += 1
	_next_log()
	return Strike.HIT


func _spend_wood_time(seconds: float) -> void:
	wood_time_left = maxf(0.0, wood_time_left - seconds)
	completed = wood_time_left == 0.0


func _next_log() -> void:
	var next_mark: int = _rng.randi_range(8, WEDGE_TRAVEL - 8 - int(mark_offset >= 0))
	if mark_offset >= 0 and next_mark >= mark_offset:
		next_mark += 1
	mark_offset = next_mark
	_wedge_phase = float(WEDGE_TRAVEL) if mark_offset < WEDGE_TRAVEL / 2.0 else 0.0


func hook_fish() -> void:
	hooked = true


func reel_distance() -> float:
	return REEL_TIME + (1.5 if big_fish else 0.0)


func advance_fish(delta: float, reeling: bool) -> void:
	if not hooked or completed:
		return
	if tug_grip == 0.0 and reeling:
		var stop: float = _next_pull if _pulls_left > 0 else reel_distance()
		var step: float = minf(delta, stop - reeled)
		reeled += step
		delta -= step
		if reeled < stop:
			return
		if _pulls_left == 0:
			completed = true
			return
		_pulls_left -= 1
		tug_grip = TUG_START
		_next_pull += _rng.randf_range(1.0, 1.7)
	if tug_grip > 0.0:
		var drain: float = 0.66 if big_fish else 0.48
		tug_grip = maxf(0.0, tug_grip - delta * drain)
		if tug_grip == 0.0:
			hooked = false
			fish_escaped = true


func tap_tug() -> void:
	if tug_grip == 0.0:
		return
	tug_grip += 0.13 if big_fish else 0.14
	if tug_grip >= 1.0:
		tug_grip = 0.0
