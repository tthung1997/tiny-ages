class_name WoodlandRun
extends RefCounted
## Fixed-step rules for a short forest run, independent of the settlement and its clock.

enum Obstacle { STUMP, BRAMBLE, ROCK }

const WOOD_CAP: int = 5
const OBSTACLE_SIZES: Array[Vector2i] = [
	Vector2i(12, 11), Vector2i(19, 9), Vector2i(14, 12),
]
const FIRST_OBSTACLE: float = 112.0
const BUNDLE_OFFSET: float = 53.0
const BUNDLE_REACH: float = 7.0
const RUNNER_HALF_WIDTH: float = 4.0
const START_SPEED: float = 90.0
const SPEED_PER_BUNDLE: float = 22.0
const DOUBLE_HOP_SECONDS: Array[float] = [0.70, 0.64, 0.60, 0.59]
const JUMP_HEIGHT: float = 25.0
const TIME_TO_APEX: float = 0.28
const GRAVITY: float = 2.0 * JUMP_HEIGHT / (TIME_TO_APEX * TIME_TO_APEX)
const JUMP_BUFFER: float = 0.1

var trail: Array[Stretch] = []
var started: bool = false
var finished: bool = false
var stumbled: bool = false
var wood: int = 0
var distance: float = 0.0
var lift: float = 0.0

var _vertical_speed: float = 0.0
var _buffer: float = 0.0


func _init(rng: RandomNumberGenerator) -> void:
	var at: float = FIRST_OBSTACLE
	for index: int in WOOD_CAP:
		var stretch: Stretch = Stretch.new()
		stretch.hurdles.append(Hurdle.new(at, rng.randi_range(0, Obstacle.size() - 1)))
		if index > 0:
			# Allow a landing before the second hop, even at the best run's speed.
			at += (START_SPEED + index * SPEED_PER_BUNDLE) * DOUBLE_HOP_SECONDS[index - 1]
			stretch.hurdles.append(Hurdle.new(at, rng.randi_range(0, Obstacle.size() - 1)))
		stretch.bundle_x = at + BUNDLE_OFFSET
		trail.append(stretch)
		at += rng.randf_range(105.0, 128.0)


func start() -> void:
	started = true


func jump() -> void:
	if started and not finished:
		_buffer = JUMP_BUFFER


func speed() -> float:
	return START_SPEED + wood * SPEED_PER_BUNDLE


func step(delta: float) -> void:
	if not started or finished:
		return
	if lift == 0.0 and _buffer > 0.0:
		_vertical_speed = GRAVITY * TIME_TO_APEX
		_buffer = 0.0
	_buffer = maxf(0.0, _buffer - delta)
	if lift > 0.0 or _vertical_speed > 0.0:
		lift = maxf(0.0, lift + (_vertical_speed - GRAVITY * delta * 0.5) * delta)
		_vertical_speed = _vertical_speed - GRAVITY * delta if lift > 0.0 else 0.0
	distance += speed() * delta
	for stretch: Stretch in trail:
		for hurdle: Hurdle in stretch.hurdles:
			var bounds: Vector2i = hurdle.size()
			if absf(distance - hurdle.x) < bounds.x * 0.5 + RUNNER_HALF_WIDTH \
					and lift < bounds.y:
				stumbled = true
				finished = true
				return
		if not stretch.collected and absf(distance - stretch.bundle_x) <= BUNDLE_REACH \
				and lift <= BUNDLE_REACH:
			stretch.collected = true
			wood += 1
	finished = distance > trail[-1].bundle_x + BUNDLE_REACH


class Stretch:
	var hurdles: Array[Hurdle] = []
	var bundle_x: float
	var collected: bool = false


class Hurdle:
	var x: float
	var kind: int

	func _init(at: float, obstacle: int) -> void:
		x = at
		kind = obstacle

	func size() -> Vector2i:
		return OBSTACLE_SIZES[kind]
