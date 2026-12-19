class_name HuntField
extends Control
## Draws and plays the glade inside the gathering panel, in a fixed pixel coordinate space.

signal shot_landed

const GLADE: Texture2D = preload("res://assets/ui/hunt_glade.svg")
const DEER: Texture2D = preload("res://assets/ui/hunt_deer.svg")
const SPEAR: Texture2D = preload("res://assets/ui/hunt_spear.svg")
const INITIAL_PULL: Vector2 = Vector2(27, 0)
const FLIGHT_SECONDS: float = 0.65
const FLEE_SECONDS: float = 0.38
const WIND_PLATE: Color = Color("332e37")
const LEAF_EDGE: Color = Color("674331")
const LEAF_COLORS: Array[Color] = [Color("c67b3a"), Color("ba6040"), Color("a69249")]
const LEAF_STARTS: Array[Vector2] = [
	Vector2(41, 27), Vector2(133, 39), Vector2(235, 23), Vector2(314, 35),
]
const AIM_COLOR: Color = Color("fff1ba")

var _shot: HuntShot
var _pull: Vector2 = INITIAL_PULL
var _drag_origin: Vector2
var _dragging: bool = false
var _elapsed: float = 0.0
var _wind_time: float = 0.0


func _init(shot: HuntShot) -> void:
	_shot = shot
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_entered.connect(queue_redraw)
	focus_exited.connect(_cancel_drag)


func _process(delta: float) -> void:
	_wind_time += delta
	queue_redraw()
	if not _shot.released:
		return
	var finish: float = FLIGHT_SECONDS + FLEE_SECONDS
	_elapsed = minf(_elapsed + delta, finish)
	if _elapsed >= finish:
		set_process(false)
		shot_landed.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_cancel_drag()


func _gui_input(event: InputEvent) -> void:
	if _shot.released:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if (event.position - _board_offset()).distance_to(HuntShot.ORIGIN) > 16.0:
				return
			grab_focus()
			_drag_origin = event.position
			_dragging = true
			_pull = Vector2.ZERO
		elif _dragging:
			_dragging = false
			if not _shot.release(_drag_origin - event.position):
				_pull = INITIAL_PULL
		else:
			return
	elif event is InputEventMouseMotion and _dragging:
		_pull = HuntShot.limit_pull(_drag_origin - event.position)
	elif not _dragging and event.is_action_pressed(&"ui_accept"):
		_shot.release(_pull)
	elif _dragging or not _adjust_aim(event):
		return
	accept_event()
	queue_redraw()


func _draw() -> void:
	var offset: Vector2 = _board_offset()
	draw_texture(GLADE, offset)
	if _shot.wind != 0 and _elapsed < FLIGHT_SECONDS + FLEE_SECONDS:
		_draw_wind_leaves(offset)
	_draw_wind()
	var flight: float = minf(1.0, _elapsed / FLIGHT_SECONDS)
	var contact_time: float = _shot.contact_progress * FLIGHT_SECONDS
	var flee: float = maxf(0.0, (_elapsed - contact_time) / FLEE_SECONDS)
	if _shot.released:
		_draw_spear(offset + _shot.position_at(flight), _shot.direction_at(flight))
	if flee < 1.0:
		var deer: Vector2 = _shot.target
		if not _shot.hit:
			var travel: float = GLADE.get_width() - deer.x + DEER.get_width() * 0.5
			deer += Vector2(flee * travel, -absf(sin(flee * PI * 3.0)) * 3.0)
		var tint: Color = Color(Color.WHITE, 1.0 - flee) if _shot.hit else Color.WHITE
		draw_texture(DEER, (offset + deer - DEER.get_size() * 0.5).round(), tint)
	if _shot.released:
		if _elapsed >= FLIGHT_SECONDS:
			_draw_landing(offset, _elapsed - FLIGHT_SECONDS)
	elif focus_mode != Control.FOCUS_NONE:
		var origin: Vector2 = offset + HuntShot.ORIGIN
		var held: Vector2 = origin - _pull * 0.45
		draw_arc(origin, 9.0, 0.0, TAU, 16, AIM_COLOR)
		draw_line(held.round(), origin.round(), AIM_COLOR)
		if _pull.x >= HuntShot.MIN_PULL:
			for step: int in range(1, 9):
				var point: Vector2 = offset + HuntShot.aim_position(_pull, step / 9.0)
				draw_rect(Rect2(point.round(), Vector2(2, 2)), AIM_COLOR)
			var landing: Vector2 = (offset + HuntShot.aim_position(_pull, 1.0)).round()
			draw_line(landing - Vector2(4, 0), landing + Vector2(4, 0), AIM_COLOR)
			draw_line(landing, landing - Vector2(0, 3), AIM_COLOR)
		_draw_spear(held, 0.0)
	else:
		_draw_spear(offset + HuntShot.ORIGIN, 0.0)
	if has_focus():
		draw_rect(Rect2(Vector2.ONE, size - Vector2(2, 2)), AIM_COLOR, false)


func arm() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	if is_inside_tree():
		grab_focus()
	queue_redraw()


func _board_offset() -> Vector2:
	return Vector2(floorf((size.x - GLADE.get_width()) * 0.5), 0)


func _cancel_drag() -> void:
	if _dragging:
		_dragging = false
		_pull = INITIAL_PULL
	queue_redraw()


func _adjust_aim(event: InputEvent) -> bool:
	var step: Vector2 = Vector2.ZERO
	if event.is_action_pressed(&"ui_left", true):
		step.x = -1.0
	elif event.is_action_pressed(&"ui_right", true):
		step.x = 1.0
	elif event.is_action_pressed(&"ui_up", true):
		step.y = 1.0
	elif event.is_action_pressed(&"ui_down", true):
		step.y = -1.0
	else:
		return false
	_pull = HuntShot.limit_pull(_pull + step)
	return true


func _draw_wind() -> void:
	draw_rect(Rect2(6, 4, 77, 14), WIND_PLATE)
	var direction: float = signf(_shot.wind)
	var tip: Vector2 = Vector2(62 + 10 * direction, 11)
	var shaft: float = remap(absf(_shot.wind), HuntShot.WIND_MIN, HuntShot.WIND_MAX, 12, 19)
	var root: Vector2 = tip - Vector2(direction * roundf(shaft), 0)
	draw_line(root, tip, AIM_COLOR)
	draw_polyline([tip + Vector2(-3 * direction, -3), tip,
		tip + Vector2(-3 * direction, 3)], AIM_COLOR)
	draw_string(get_theme_default_font(), Vector2(10, 15), "Wind %d" % absi(_shot.wind),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, AIM_COLOR)


func _draw_wind_leaves(offset: Vector2) -> void:
	var strength: float = inverse_lerp(HuntShot.WIND_MIN, HuntShot.WIND_MAX, absf(_shot.wind))
	var direction: float = signf(_shot.wind)
	var span: float = GLADE.get_width() - 12.0
	for index: int in LEAF_STARTS.size():
		var start: Vector2 = LEAF_STARTS[index]
		var speed: float = lerpf(56.0, 144.0, strength) + index * 2.0
		var phase: float = _wind_time * (lerpf(2.4, 5.4, strength) + index * 0.3) + index * 2.3
		var x: float = fposmod(start.x + _wind_time * speed * direction, span)
		var at: Vector2 = offset + Vector2(
			x + 6.0, start.y + sin(phase) * lerpf(3.0, 7.0, strength)
		).round()
		var fade: float = smoothstep(0.0, 16.0, minf(x, span - x))
		var edge: Color = Color(LEAF_EDGE, fade)
		var fill: Color = Color(LEAF_COLORS[index % LEAF_COLORS.size()], fade)
		var turn: float = cos(phase * 1.7)
		if absf(turn) < 0.3:
			draw_rect(Rect2(at + Vector2(-1, 0), Vector2(3, 1)), edge)
			continue
		var tilt: float = signf(turn)
		draw_rect(Rect2(at + Vector2(-2, 0), Vector2(5, 1)), edge)
		draw_rect(Rect2(at + Vector2(-1, -tilt), Vector2(3, 1)), fill)
		draw_rect(Rect2(at + Vector2(0, tilt), Vector2(2, 1)), edge)
		draw_rect(Rect2(at + Vector2(-1, 0), Vector2(3, 1)), fill)


func _draw_landing(offset: Vector2, elapsed: float) -> void:
	var spread: float = clampf(elapsed / 0.2, 0.0, 1.0)
	if spread < 1.0:
		var at: Vector2 = (offset + _shot.ground_position()).round()
		draw_arc(at, 2.0 + spread * 6.0, PI, TAU, 8, Color(AIM_COLOR, 1.0 - spread))


func _draw_spear(tip: Vector2, angle: float) -> void:
	draw_set_transform(tip.round(), angle)
	draw_texture(SPEAR, Vector2(-SPEAR.get_width(), -floorf(SPEAR.get_height() * 0.5)))
	draw_set_transform(Vector2.ZERO)
