class_name FloodDebrisField
extends Control
## The rain-swollen channel: steer a tethered basket ahead of the moving wood.

signal branch_caught(count: int, newly_caught: int)
signal wave_finished

const _RIVER: Texture2D = preload("res://assets/ui/flood_debris_river.svg")
const _OBJECTS: Texture2D = preload("res://assets/ui/flood_debris_objects.svg")
const _CELL: Vector2 = Vector2(24, 24)
const _BRANCH: int = 0
const _ROCK: int = 1
const _BASKET: int = 2
const _LOADED_BASKET: int = 3
const _HANDLE: int = 4
const _ROPE: Color = GatheringArt.CREEL_HI
const _STEER_STEP: float = 9.0

var _wave: FloodDebrisRound
var _flow_travel: float = 0.0
var _dragging: bool = false
var _splash: float = 0.0


func _init(wave: FloodDebrisRound) -> void:
	_wave = wave
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	resized.connect(queue_redraw)
	focus_exited.connect(_end_drag)


func _ready() -> void:
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	var previous: int = _wave.caught
	_wave.advance(delta)
	_flow_travel += _wave.current_at(FloodDebrisRound.SIZE * 0.5).x * delta
	_splash = maxf(0.0, _splash - delta)
	if _wave.caught != previous:
		_splash = 0.24
		branch_caught.emit(_wave.caught, _wave.caught - previous)
	queue_redraw()
	if _wave.branches.is_empty() and _splash == 0.0:
		set_physics_process(false)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		focus_mode = Control.FOCUS_NONE
		wave_finished.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_end_drag()


func _gui_input(event: InputEvent) -> void:
	if not is_physics_processing() or _wave.branches.is_empty():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if _dragging:
			grab_focus()
			_wave.steer(event.position - _offset())
	elif event is InputEventMouseMotion and _dragging:
		_wave.steer(event.position - _offset())
	elif event.is_action_pressed(&"ui_left", true):
		_wave.steer(_wave.handle + Vector2.LEFT * _STEER_STEP)
	elif event.is_action_pressed(&"ui_right", true):
		_wave.steer(_wave.handle + Vector2.RIGHT * _STEER_STEP)
	elif event.is_action_pressed(&"ui_up", true):
		_wave.steer(_wave.handle + Vector2.UP * _STEER_STEP)
	elif event.is_action_pressed(&"ui_down", true):
		_wave.steer(_wave.handle + Vector2.DOWN * _STEER_STEP)
	else:
		return
	accept_event()


func _draw() -> void:
	var at: Vector2 = _offset()
	draw_texture(_RIVER, at)
	for row: int in [13, 19, 27, 35, 44, 51]:
		var pace: float = 0.65 if row == 13 or row == 51 else 1.0
		for i: int in 7:
			var x: float = 4 + posmod(i * 47 + row * 11 + floori(_flow_travel * pace), 314)
			draw_rect(Rect2(at + Vector2(x, row), Vector2(12 + i % 4 * 3, 1)),
				Color(GatheringArt.WATER_GLINT, 0.48))
	for rock: Vector2 in FloodDebrisRound.ROCKS:
		var p: Vector2 = rock + at
		draw_line(p + Vector2(-4, 3), p + Vector2(13, 6), GatheringArt.WATER_GLINT)
		draw_line(p + Vector2(-4, -2), p + Vector2(12, -6), GatheringArt.WATER_SPARKLE)
		_draw_object(_ROCK, p)
	for branch: FloodDebrisRound.Branch in _wave.branches:
		var center: Vector2 = at + branch.position.round()
		if branch.position.x >= 18.0 and branch.position.x < FloodDebrisRound.SIZE.x - 6.0:
			var wake: Vector2 = (branch.velocity.normalized() * 16.0).round()
			draw_line(center - wake, center - Vector2(6, 0), GatheringArt.WATER_GLINT)
		_draw_object(_BRANCH, center)
	_draw_basket(at)


func start() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	if is_inside_tree():
		grab_focus()
	set_physics_process(true)


func _draw_object(cell: int, center: Vector2) -> void:
	var sprite: Rect2 = Rect2(center - _CELL * 0.5, _CELL)
	var visible_part: Rect2 = sprite.intersection(Rect2(_offset(), FloodDebrisRound.SIZE))
	if visible_part.has_area():
		var source: Vector2 = Vector2(cell * _CELL.x, 0) + visible_part.position - sprite.position
		draw_texture_rect_region(_OBJECTS, visible_part, Rect2(source, visible_part.size))


func _draw_basket(at: Vector2) -> void:
	var handle: Vector2 = at + _wave.handle.round()
	var basket: Vector2 = at + _wave.basket.round()
	var current: Vector2 = _wave.current_at(_wave.basket)
	var slip: Vector2 = (current.normalized() * (10.0 + current.x * 0.13)).round()
	var turn: Vector2 = Vector2(-slip.y, slip.x).normalized()
	for side: int in [-1, 1]:
		var rim: Vector2 = (turn * side * 6.0).round()
		var end: Vector2 = (basket + slip + rim * 2.0).clamp(at + Vector2(1, 9),
			at + FloodDebrisRound.SIZE - Vector2(2, 9))
		draw_line(basket + rim, end, Color(GatheringArt.WATER_GLINT, 0.7))
	draw_line(handle, basket, UiTheme.INK, 2.0)
	draw_line(handle, basket, _ROPE)
	_draw_object(_HANDLE, handle)
	_draw_object(_LOADED_BASKET if _wave.caught > 0 else _BASKET, basket)
	if _splash > 0.0:
		var ring: float = lerpf(15.0, 9.0, _splash / 0.24)
		draw_arc(basket, ring, 0.0, TAU, 12, GatheringArt.WATER_GLINT)


func _offset() -> Vector2:
	return Vector2(floorf((size.x - FloodDebrisRound.SIZE.x) * 0.5), 0)


func _end_drag() -> void:
	_dragging = false
