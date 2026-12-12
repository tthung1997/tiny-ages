class_name HuntShot
extends RefCounted
## A single arcade toss. Distances and wind are in playfield pixels, not world units.

const ORIGIN: Vector2 = Vector2(64, 43)
const GROUND_Y: float = 52.0
const MIN_PULL: float = 6.0
const MAX_PULL: Vector2 = Vector2(40, 14)
const HIT_BOX: Vector2 = Vector2(16, 10)
const NEAR_TARGET_X: int = 174
const FAR_TARGET_X: int = 236
const WIND_MIN: int = 24
const WIND_MAX: int = 64
const PATH_SEGMENTS: int = 32

var target: Vector2
var wind: int
var released: bool = false
var hit: bool = false
var contact_progress: float = 1.0
var _pull: Vector2


func _init(rng: RandomNumberGenerator) -> void:
	target = Vector2(rng.randi_range(NEAR_TARGET_X, FAR_TARGET_X), 43)
	wind = rng.randi_range(WIND_MIN, WIND_MAX) * (1 if rng.randf() < 0.5 else -1)


static func limit_pull(pull: Vector2) -> Vector2:
	return pull.clamp(Vector2(0, -MAX_PULL.y), MAX_PULL)


## The dotted guide shows where the spear would go in still air.
static func aim_position(pull: Vector2, progress: float) -> Vector2:
	var bounded: Vector2 = limit_pull(pull)
	var loft: float = 32.0 + bounded.y * 0.35
	var y: float = lerpf(ORIGIN.y, GROUND_Y, progress) - loft * sin(progress * PI)
	return Vector2(ORIGIN.x + bounded.x * 6.0 * _range_progress(progress), y)


func release(pull: Vector2) -> bool:
	if released or pull.x < MIN_PULL:
		return false
	_pull = limit_pull(pull)
	released = true
	_find_contact()
	return true


## The tip follows one arc through contact and down to the ground.
func position_at(progress: float) -> Vector2:
	return _flight_position(clampf(progress, 0.0, 1.0))


func ground_position() -> Vector2:
	return position_at(1.0)


func direction_at(progress: float) -> float:
	var before: Vector2 = position_at(progress - 0.005)
	var after: Vector2 = position_at(progress + 0.005)
	return before.angle_to_point(after)


func _flight_position(progress: float) -> Vector2:
	var travel: float = _range_progress(progress)
	var drift: float = wind * travel * (0.5 + 0.5 * travel)
	return aim_position(_pull, progress) + Vector2(drift, 0)


# Slow down on approach without losing all horizontal speed at touchdown.
static func _range_progress(progress: float) -> float:
	var remaining: float = 1.0 - progress
	return lerpf(progress, 1.0 - remaining * remaining, 0.6)


func _find_contact() -> void:
	var bounds: Rect2 = Rect2(target - HIT_BOX * 0.5, HIT_BOX)
	var previous: Vector2 = ORIGIN
	for step: int in range(1, PATH_SEGMENTS + 1):
		var progress: float = float(step) / PATH_SEGMENTS
		var next: Vector2 = _flight_position(progress)
		var contact: float = _segment_entry(previous, next, bounds)
		if contact >= 0.0:
			hit = true
			contact_progress = (step - 1 + contact) / PATH_SEGMENTS
			return
		previous = next


## Clip the segment's progress interval to both axes of the hit box.
static func _segment_entry(from: Vector2, to: Vector2, bounds: Rect2) -> float:
	var enter: float = 0.0
	var leave: float = 1.0
	for axis: int in 2:
		var movement: float = to[axis] - from[axis]
		if is_zero_approx(movement):
			if from[axis] < bounds.position[axis] or from[axis] > bounds.end[axis]:
				return -1.0
			continue
		var a: float = (bounds.position[axis] - from[axis]) / movement
		var b: float = (bounds.end[axis] - from[axis]) / movement
		enter = maxf(enter, minf(a, b))
		leave = minf(leave, maxf(a, b))
		if enter > leave:
			return -1.0
	return enter
