class_name WinterSupplyRound
extends RefCounted
## An undirected trail network. Only a completed drag spends an edge.

const COLUMNS: int = 6
const ROWS: int = 3
const NO_NODE: int = -1
const _MAP_CENTER: float = 160.0
const _COLUMN_STEP: float = 52.0
const _ALL_CELLS: int = (1 << ((COLUMNS - 1) * (ROWS - 1))) - 1
const _SHORTCUT_LAYOUTS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0),
	Vector2i(1, 3), Vector2i(1, 4), Vector2i(2, 4),
]
const _MAX_LOOP_TRAILS: int = 22
const _FALLBACK_CELLS: int = 0b0000100011

var trails: Array[Vector2i] = []
var positions: PackedVector2Array = []
var camp: int
var current: int = NO_NODE
var covered: int = 0
var started: bool = false
var finished: bool = false
var returned: bool = false
var _used: PackedByteArray


func _init(rng: RandomNumberGenerator) -> void:
	var open_route: bool = rng.randi_range(0, 1) == 1
	_generate_loop(rng)
	if open_route:
		var links: Array[Vector2i] = _missing_links()
		var link: Vector2i = links[rng.randi_range(0, links.size() - 1)]
		trails.append(link)
		camp = link.x if rng.randi_range(0, 1) == 0 else link.y
	else:
		var active: Array[int] = _nodes()
		camp = active[rng.randi_range(0, active.size() - 1)]
	_used.resize(trails.size())
	var left: int = COLUMNS - 1
	var right: int = 0
	for node: int in _nodes():
		left = mini(left, node % COLUMNS)
		right = maxi(right, node % COLUMNS)
	var origin: float = _MAP_CENTER - (left + right) * _COLUMN_STEP * 0.5
	for node: int in COLUMNS * ROWS:
		@warning_ignore("integer_division")
		var row: int = node / COLUMNS
		positions.append(Vector2(origin + node % COLUMNS * _COLUMN_STEP + rng.randi_range(-5, 5),
			20 + row * 17 + rng.randi_range(-1, 1)))


func choose_start(node: int) -> bool:
	if not started or current != NO_NODE or finished or degree(node) == 0:
		return false
	current = node
	return true


func degree(node: int) -> int:
	var count: int = 0
	for trail: Vector2i in trails:
		if trail.x == node or trail.y == node:
			count += 1
	return count


func used(edge: int) -> bool:
	return _used[edge] != 0


func destination(edge: int) -> int:
	if edge < 0 or edge >= trails.size() or used(edge):
		return NO_NODE
	var trail: Vector2i = trails[edge]
	if trail.x == current:
		return trail.y
	return trail.x if trail.y == current else NO_NODE


func traverse(edge: int) -> bool:
	var next: int = destination(edge)
	if finished or next == NO_NODE:
		return false
	_used[edge] = 1
	covered += 1
	current = next
	if current == camp:
		for i: int in trails.size():
			if destination(i) != NO_NODE:
				return true
		bank()
	elif not _reachable(current, true).has(camp):
		finished = true
	return true


func can_bank() -> bool:
	return not finished and covered > 0 and current == camp


func bank() -> bool:
	if not can_bank():
		return false
	returned = true
	finished = true
	return true


func _generate_loop(rng: RandomNumberGenerator) -> void:
	for _attempt: int in 40:
		var base: Array[Vector2i] = _perimeters(rng.randi_range(1, _ALL_CELLS))
		trails = base
		if not _connected():
			continue
		var first: int = rng.randi_range(0, _SHORTCUT_LAYOUTS.size() - 1)
		for i: int in _SHORTCUT_LAYOUTS.size():
			var layout: Vector2i = _SHORTCUT_LAYOUTS[(first + i) % _SHORTCUT_LAYOUTS.size()]
			trails = base.duplicate()
			if not _add_diamond(layout.x) or (layout.y > 0 and not _add_diamond(layout.y)):
				continue
			# Limit forced stops and round length without giving away where to start.
			if trails.size() <= _MAX_LOOP_TRAILS and _nodes(4).size() * 2 >= _nodes().size() \
					and not _missing_links().is_empty():
				return
	trails = _perimeters(_FALLBACK_CELLS)
	_add_diamond(1)


func _add_diamond(column: int) -> bool:
	var center: int = COLUMNS + column
	var top: int = column
	var left: int = center - 1
	var right: int = center + 1
	var bottom: int = center + COLUMNS
	for node: int in [top, left, right, bottom]:
		if degree(node) == 0:
			return false
	# Four diagonals in separate grid cells; adding a cycle leaves all degrees even.
	trails.append_array([
		Vector2i(top, left), Vector2i(top, right), Vector2i(left, bottom), Vector2i(right, bottom),
	])
	return true


static func _perimeters(cells: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	# XOR cell perimeters: internal edges cancel, and all degrees stay even.
	for row: int in ROWS - 1:
		for col: int in COLUMNS - 1:
			if (cells & (1 << (row * (COLUMNS - 1) + col))) == 0:
				continue
			var a: int = row * COLUMNS + col
			var b: int = a + COLUMNS
			var border: Array[Vector2i] = [
				Vector2i(a, a + 1), Vector2i(a, b), Vector2i(a + 1, b + 1), Vector2i(b, b + 1),
			]
			for edge: Vector2i in border:
				if result.has(edge):
					result.erase(edge)
				else:
					result.append(edge)
	return result


func _missing_links() -> Array[Vector2i]:
	var links: Array[Vector2i] = []
	for a: int in COLUMNS * ROWS:
		if degree(a) == 0:
			continue
		for step: int in [1, COLUMNS]:
			if step == 1 and a % COLUMNS == COLUMNS - 1:
				continue
			var b: int = a + step
			var edge: Vector2i = Vector2i(a, b)
			if b < COLUMNS * ROWS and degree(b) > 0 and not trails.has(edge):
				links.append(edge)
	return links


func _nodes(min_degree: int = 1) -> Array[int]:
	var nodes: Array[int] = []
	for node: int in COLUMNS * ROWS:
		if degree(node) >= min_degree:
			nodes.append(node)
	return nodes


func _connected() -> bool:
	var active: Array[int] = _nodes()
	return not active.is_empty() and _reachable(active[0], false).size() == active.size()


func _reachable(origin: int, unused_only: bool) -> Array[int]:
	var seen: Array[int] = [origin]
	var index: int = 0
	while index < seen.size():
		var node: int = seen[index]
		index += 1
		for i: int in trails.size():
			if unused_only and used(i):
				continue
			var edge: Vector2i = trails[i]
			var next: int = edge.y if edge.x == node else (edge.x if edge.y == node else NO_NODE)
			if next != NO_NODE and not seen.has(next):
				seen.append(next)
	return seen
