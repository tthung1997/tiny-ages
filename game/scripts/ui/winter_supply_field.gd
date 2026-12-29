class_name WinterSupplyField
extends Control
## Commits each junction reached in a drag; only the last unfinished trail is tentative.

signal route_changed

const WOODS: Texture2D = preload("res://assets/ui/winter_supply_woods.svg")
const DEFAULT_RUNNER: Texture2D = preload("res://assets/world/cave/villagers/mira.png")
const WIDTH: float = 320.0
const NODE_RADIUS: float = 7.0
const TRACE_WIDTH: float = 8.0
const TRACE_DEADZONE: float = 3.0
const RUNNER_GRAB: Rect2 = Rect2(-8, -19, 16, 20)
const FROST: Color = Color("edf3f4")
const SLATE: Color = Color("526974")
const CYAN: Color = Color("72dadd")
const GOLD: Color = GatheringArt.WOOD_CUT_HI

var _round: WinterSupplyRound
var _runner: Texture2D
var _junctions: Array[int] = []
var _dragging: bool = false
var _edge: int = -1
var _tip: Vector2
var _pointer: Vector2
var _grab_offset: Vector2


func _init(activity: WinterSupplyRound, runner: Texture2D) -> void:
	_round = activity
	_runner = runner if runner != null else DEFAULT_RUNNER
	for node: int in _round.positions.size():
		if _round.degree(node) > 0:
			_junctions.append(node)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	resized.connect(queue_redraw)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_cancel_drag()


func _gui_input(event: InputEvent) -> void:
	if not _round.started or _round.finished:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin_drag(event.position)
		else:
			if _dragging:
				_trace(event.position)
			_cancel_drag()
	elif event is InputEventMouseMotion and _dragging:
		_trace(event.position)
	else:
		return
	accept_event()


func _get_tooltip(at_position: Vector2) -> String:
	if _round.started and at_position.distance_to(_at(_round.camp)) <= NODE_RADIUS:
		return "Supply Camp"
	return ""


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("afc3cc"))
	draw_texture(WOODS, _offset())
	if not _round.started:
		return
	for i: int in _round.trails.size():
		_draw_trail(i)
	if _edge >= 0:
		var origin: Vector2 = _at(_round.current)
		draw_line(origin, _tip.round(), SLATE, 4)
		draw_line(origin, _tip.round(), CYAN, 2)
	for node: int in _junctions:
		_draw_junction(node)
	if _round.current != WinterSupplyRound.NO_NODE:
		var feet: Vector2 = _runner_feet()
		draw_texture_rect_region(_runner, Rect2(feet + WorldLayout.FOOT_OFFSET,
			WorldLayout.CELL_SIZE), Rect2(Vector2.ZERO, WorldLayout.CELL_SIZE))


func start() -> void:
	_round.started = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func _begin_drag(pointer: Vector2) -> void:
	_grab_offset = Vector2.ZERO
	if _round.current == WinterSupplyRound.NO_NODE:
		for node: int in _junctions:
			if pointer.distance_to(_at(node)) <= NODE_RADIUS and _round.choose_start(node):
				route_changed.emit()
				break
	if _round.current != WinterSupplyRound.NO_NODE:
		var origin: Vector2 = _at(_round.current)
		_dragging = pointer.distance_to(origin) <= NODE_RADIUS
		if not _dragging and RUNNER_GRAB.has_point(pointer - origin):
			_dragging = true
			_grab_offset = origin - pointer
	_pointer = pointer + _grab_offset
	queue_redraw()


func _trace(mouse: Vector2) -> void:
	var pointer: Vector2 = mouse + _grab_offset
	var from: Vector2 = _pointer
	_pointer = pointer
	while _dragging:
		var origin: Vector2 = _at(_round.current)
		var distance_from_node: float = pointer.distance_to(origin)
		if distance_from_node <= TRACE_DEADZONE:
			_edge = -1
			queue_redraw()
			return
		if _edge < 0:
			var guide: Vector2 = from.move_toward(pointer, NODE_RADIUS + 3.0)
			_edge = _trail_toward(origin, guide)
			if _edge < 0:
				if distance_from_node > NODE_RADIUS:
					_cancel_drag()
				else:
					queue_redraw()
				return
		var target: Vector2 = _at(_round.destination(_edge))
		var reached: Vector2 = Geometry2D.get_closest_point_to_segment(target, from, pointer)
		if reached.distance_to(target) > NODE_RADIUS:
			_tip = Geometry2D.get_closest_point_to_segment(pointer, origin, target)
			if pointer.distance_to(_tip) > TRACE_WIDTH:
				_cancel_drag()
			else:
				queue_redraw()
			return
		# A fast motion event can cross a junction and continue down another trail.
		var edge: int = _edge
		_edge = -1
		if not _round.traverse(edge):
			_cancel_drag()
			return
		if _round.finished:
			_cancel_drag()
		queue_redraw()
		route_changed.emit()
		from = reached


func _trail_toward(origin: Vector2, guide: Vector2) -> int:
	var best: int = -1
	var closest: float = TRACE_WIDTH
	for i: int in _round.trails.size():
		var node: int = _round.destination(i)
		if node == WinterSupplyRound.NO_NODE:
			continue
		var target: Vector2 = _at(node)
		if (guide - origin).dot(target - origin) <= 0.0:
			continue
		var tip: Vector2 = Geometry2D.get_closest_point_to_segment(guide, origin, target)
		var distance: float = guide.distance_to(tip)
		if distance < closest:
			closest = distance
			best = i
	return best


func _runner_feet() -> Vector2:
	return _tip.round() if _edge >= 0 else _at(_round.current)


func _cancel_drag() -> void:
	if _dragging or _edge >= 0:
		_dragging = false
		_edge = -1
		queue_redraw()


func _draw_trail(index: int) -> void:
	var edge: Vector2i = _round.trails[index]
	var a: Vector2 = _at(edge.x)
	var b: Vector2 = _at(edge.y)
	draw_line(a, b, SLATE, 3)
	if _round.used(index):
		draw_line(a, b, GOLD, 2)
		var step: Vector2 = (b - a).normalized()
		for distance: int in range(10, floori(a.distance_to(b)) - 6, 8):
			var foot: Vector2 = (a + step * distance).round()
			draw_rect(Rect2(foot, Vector2(2, 1)), GatheringArt.WOOD_CUT_RING)
	else:
		draw_dashed_line(a, b, FROST, 1.0, 3.0)


func _draw_junction(node: int) -> void:
	var at: Vector2 = _at(node)
	if node == _round.camp:
		_draw_camp(at, node == _round.current)
		return
	if node == _round.current:
		draw_circle(at, 7, GOLD)
	draw_circle(at, 5, UiTheme.INK)
	draw_circle(at, 4, SLATE)
	draw_rect(Rect2(at + Vector2(-2, -2), Vector2(4, 3)), FROST)


func _draw_camp(at: Vector2, occupied: bool) -> void:
	draw_circle(at, 9.0, CYAN if occupied else GOLD)
	draw_circle(at, 7.5, UiTheme.INK)
	var outline: PackedVector2Array = [
		at + Vector2(0, -8), at + Vector2(8, 5), at + Vector2(-8, 5),
	]
	var shelter: PackedVector2Array = [
		at + Vector2(0, -6), at + Vector2(6, 4), at + Vector2(-6, 4),
	]
	draw_colored_polygon(outline, UiTheme.INK)
	draw_colored_polygon(shelter, GatheringArt.WOOD_CUT_MID)
	shelter[1] = at + Vector2(0, 4)
	draw_colored_polygon(shelter, GOLD)
	draw_rect(Rect2(at + Vector2(-2, 0), Vector2(4, 4)), UiTheme.INK)
	draw_rect(Rect2(at + Vector2(-1, 1), Vector2(2, 3)), Color("f6ce78"))


func _at(node: int) -> Vector2:
	return _offset() + _round.positions[node]


func _offset() -> Vector2:
	return Vector2(floorf((size.x - WIDTH) * 0.5), 0)
