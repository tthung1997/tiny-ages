class_name FloodDebrisRound
extends RefCounted
## A finite wave of driftwood in panel pixels. The settlement clock is not involved.

const SIZE: Vector2 = Vector2(336, 64)
const ROCKS: Array[Vector2] = [Vector2(94, 24), Vector2(161, 41), Vector2(229, 20)]
const CATCH_RADIUS: float = 8.0
const _UPPER_FLOW: Vector2 = Vector2(12, 21)
const _LOWER_FLOW: Vector2 = Vector2(43, 52)
const _CROSS_FLOW: Vector2 = Vector2(_UPPER_FLOW.x, _LOWER_FLOW.y)
const _TETHER_SLACK: float = 12.0
const _MAX_TOW: float = 180.0
const _ROCK_REACH: float = 19.0
const _SURGE_SPEED: float = 196.0

var handle: Vector2 = Vector2(182, 32)
var basket: Vector2 = handle + Vector2(23, 0)
var branches: Array[Branch] = []
var caught: int = 0
var rescue: bool = false

var _elapsed: float = 0.0
var _surges: Array[float] = []
var _basket_velocity: Vector2 = Vector2.ZERO


func _init(rng: RandomNumberGenerator) -> void:
	var arrival: float = 0.38
	var cross_burst: int = rng.randi_range(0, 1)
	for burst: int in 2:
		_surges.append(arrival)
		var speed: float = rng.randf_range(156.0, 186.0)
		var first_upper: bool = rng.randf() < 0.5
		_send(rng, arrival, _UPPER_FLOW if first_upper else _LOWER_FLOW, speed)
		_send(rng, arrival + rng.randf_range(0.03, 0.1),
			_LOWER_FLOW if first_upper else _UPPER_FLOW, speed + rng.randf_range(-10.0, 10.0))
		if burst == cross_burst:
			_send(rng, arrival + rng.randf_range(0.19, 0.27),
				_CROSS_FLOW, speed + rng.randf_range(13.0, 22.0))
		arrival += rng.randf_range(0.78, 1.0)


func steer(point: Vector2) -> void:
	handle = point.clamp(Vector2(8, _CROSS_FLOW.x),
		Vector2(SIZE.x - 36, _CROSS_FLOW.y))


func current_at(point: Vector2) -> Vector2:
	var upstream_time: float = _elapsed - point.x / _SURGE_SPEED
	var swell: float = 0.0
	for arrival: float in _surges:
		var phase: float = (upstream_time - arrival) / 0.65
		if phase > 0.0 and phase < 1.0:
			swell = maxf(swell, sin(phase * PI))
	var midstream: float = 1.0 - clampf(absf(point.y - SIZE.y * 0.5) / 20.0, 0.0, 1.0)
	var downstream: float = lerpf(48.0, 86.0, midstream) + swell * lerpf(36.0, 62.0, midstream)
	var sideways: float = sin(point.x / 32.0 - _elapsed * 5.0) * (8.0 + swell * 38.0)
	return Vector2(downstream, sideways)


func advance(delta: float) -> void:
	if delta == 0.0:
		return
	_elapsed += delta
	_move_basket(delta)
	for index: int in range(branches.size() - 1, -1, -1):
		var branch: Branch = branches[index]
		branch.advance(delta)
		if branch.position.distance_squared_to(basket) <= CATCH_RADIUS * CATCH_RADIUS:
			caught += 1
			branches.remove_at(index)
		elif branch.position.x > SIZE.x + 10.0:
			branches.remove_at(index)


func _move_basket(delta: float) -> void:
	var rope: Vector2 = handle - basket
	var tension: float = clampf((rope.length() - _TETHER_SLACK) * 10.0, 0.0, _MAX_TOW)
	var goal: Vector2 = current_at(basket) + rope.normalized() * tension
	_basket_velocity = _basket_velocity.lerp(goal, 1.0 - exp(-8.0 * delta))
	basket = (basket + _basket_velocity * delta).clamp(Vector2(10, _CROSS_FLOW.x),
		Vector2(SIZE.x - 10, _CROSS_FLOW.y))


func _send(rng: RandomNumberGenerator, arrival: float, flow: Vector2, speed: float) -> void:
	branches.append(Branch.new(-arrival * speed, flow, speed,
		rng.randf_range(0.0, TAU), rng.randf_range(24.0, 44.0)))


class Branch extends RefCounted:
	var position: Vector2
	var velocity: Vector2
	var flow: Vector2
	var speed: float
	var _phase: float
	var _bend: float

	func _init(x: float, current: Vector2, downstream_speed: float, phase: float, bend: float) -> void:
		flow = current
		speed = downstream_speed
		_phase = phase
		_bend = bend
		position = Vector2(x, 0)
		position.y = _stream_y()
		velocity = Vector2(speed, 0)

	func advance(delta: float) -> void:
		position.x += speed * delta
		var lateral: float = (_stream_y() - position.y) * 4.0
		for rock: Vector2 in FloodDebrisRound.ROCKS:
			var offset: float = position.y - rock.y
			if absf(position.x - rock.x) < _ROCK_REACH and absf(offset) < 11.0:
				lateral += 44.0 if offset >= 0.0 else -44.0
		var next_y: float = clampf(position.y + lateral * delta, flow.x, flow.y)
		velocity.y = (next_y - position.y) / delta
		position.y = next_y

	func _stream_y() -> float:
		return lerpf(flow.x, flow.y, 0.5 + 0.5 * sin(_phase + position.x / _bend))
