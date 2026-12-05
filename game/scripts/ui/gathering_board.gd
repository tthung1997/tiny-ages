class_name GatheringBoard
extends VBoxContainer
## An interactive log or river inside the existing skinned panel.

signal completed(activity: GatheringRound)

const BOARD_HEIGHT: float = 64.0
const CHOP_LOG_Y: int = 37
const CHOP_REST_Y: int = 16
const CHOP_IMPACT: float = 0.12
const CHOP_RECOVER: float = 0.42
const LANE_TOP: float = 16.0
const LANE_STEP: float = 17.0
const DRIFT_SPEED: float = 110.0
const FOAM: Color = Color("c2e0d9")

var _round: GatheringRound
var _surface: Control = Control.new()
var _hint: Label = Label.new()
var _action: Button = Button.new()
var _aim: Vector2 = Vector2(40, 33)
var _bobber: Vector2
var _drift_end: float
var _cast: bool = false
var _drifting: bool = false
var _on_course: bool = false
var _wood_feedback: String = "Line up with the crack."
var _chop_time: float = 0.0
var _chop_result: GatheringRound.Strike = GatheringRound.Strike.IGNORED
var _chop_offset: int
var _chop_mark: int
var _chop_tolerance: int


func _init(activity: GatheringRound) -> void:
	_round = activity
	add_theme_constant_override("separation", 2)
	var controls: HBoxContainer = HBoxContainer.new()
	controls.custom_minimum_size.y = 32.0 if _is_wood() else 28.0
	controls.add_theme_constant_override("separation", 4)
	add_child(controls)
	_hint.text = "%ds to split as many logs as you can.\nStrike over the crack." \
		% GatheringRound.WOOD_ROUND_SECONDS \
		if _is_wood() else "Click the water upstream of the ripple to cast."
	_hint.autowrap_mode = TextServer.AUTOWRAP_OFF if _is_wood() \
		else TextServer.AUTOWRAP_WORD_SMART
	_hint.clip_text = _is_wood()
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	controls.add_child(_hint)
	_action.text = "Start" if _is_wood() else "Cast"
	_action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_action.custom_minimum_size.x = 95.0
	_action.pressed.connect(_press_action)
	if _is_wood():
		_action.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		var focus_box: StyleBoxFlat = StyleBoxFlat.new()
		focus_box.draw_center = false
		focus_box.set_border_width_all(1)
		focus_box.border_color = UiTheme.INK
		_action.add_theme_stylebox_override("focus", focus_box)
	else:
		_action.button_down.connect(_start_reeling)
		_action.button_up.connect(_stop_reeling)
	controls.add_child(_action)
	_surface.custom_minimum_size.y = BOARD_HEIGHT
	_surface.clip_contents = _is_wood()
	var backdrop: Control = Control.new()
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.show_behind_parent = true
	_surface.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.draw.connect(_draw_backdrop.bind(backdrop))
	backdrop.resized.connect(backdrop.queue_redraw)
	_surface.draw.connect(_draw_board)
	if _is_wood():
		_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		_surface.focus_mode = Control.FOCUS_ALL
		_surface.gui_input.connect(_pick_spot)
		_surface.focus_entered.connect(_surface.queue_redraw)
		_surface.focus_exited.connect(_surface.queue_redraw)
	add_child(_surface)


func _ready() -> void:
	set_process(false)
	if _is_wood():
		_action.grab_focus()
	else:
		_surface.grab_focus()


func _process(delta: float) -> void:
	if _is_wood():
		_advance_chop(delta)
	elif _drifting:
		_bobber.x = move_toward(_bobber.x, _drift_end, delta * DRIFT_SPEED)
		if _bobber.x >= _drift_end:
			_end_drift()
	else:
		_round.reel(delta)
		if _round.completed:
			_finish()
		elif _round.pulling:
			set_process(false)
			_hint.text = "The fish is pulling! Let go to slacken the line."
	_surface.queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT and _round != null and _round.hooked:
		_stop_reeling()


func show_reward(amount: int) -> void:
	if amount > 0:
		_hint.text = "Brought home %d %s." % [amount, _round.resource]
	elif _is_wood() and _round.logs_split == 0:
		_hint.text = "Time's up. No logs split. You can try again."
	else:
		_hint.text = "Finished! The bonus is still resting."


func _is_wood() -> bool:
	return _round.resource == GatheringRound.WOOD


func _pick_spot(event: InputEvent) -> void:
	if _round.completed or _drifting or _round.hooked:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_surface.grab_focus()
		_aim = event.position
		_cast_line()
	elif event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"ui_down"):
		var step: int = -1 if event.is_action_pressed(&"ui_up") else 1
		var lane: int = clampi(_lane_at(_aim.y) + step, 0, GatheringRound.LANES - 1)
		_aim.y = _lane_y(lane)
	elif event.is_action_pressed(&"ui_accept"):
		_press_action()
	else:
		return
	_surface.accept_event()
	_surface.queue_redraw()


func _press_action() -> void:
	if _round.completed:
		return
	if _is_wood():
		_play_wood()
	elif not _round.hooked:
		_cast_line()


func _play_wood() -> void:
	if _chop_result != GatheringRound.Strike.IGNORED:
		return
	if not _round.wood_started:
		_round.start_wood()
		_action.text = "Strike"
		set_process(true)
	else:
		_chop_offset = _round.wedge_offset()
		_chop_mark = _round.mark_offset
		_chop_tolerance = _round.hit_tolerance()
		_chop_result = _round.strike()
		_chop_time = 0.0
	_update_wood_status()
	_surface.queue_redraw()


func _advance_chop(delta: float) -> void:
	if _chop_result != GatheringRound.Strike.IGNORED:
		var step: float = minf(delta, CHOP_RECOVER - _chop_time)
		_round.advance_wood(step, false)
		delta -= step
		if _chop_time < CHOP_IMPACT and _chop_time + step >= CHOP_IMPACT:
			_wood_feedback = "Clean split!" if _chop_result == GatheringRound.Strike.HIT \
				else "Miss! -%ds. Try again." % GatheringRound.MISS_SECONDS
		_chop_time = minf(CHOP_RECOVER, _chop_time + step)
		if _chop_time >= CHOP_RECOVER:
			_chop_result = GatheringRound.Strike.IGNORED
	if _chop_result == GatheringRound.Strike.IGNORED:
		_round.advance_wood(delta)
		if _round.completed:
			_finish()
			return
	_update_wood_status()


func _update_wood_status() -> void:
	var score: int = _round.logs_split
	if _chop_result == GatheringRound.Strike.HIT and _chop_time < CHOP_IMPACT:
		score -= 1
	var status: String = "%ds left   |   Logs: %d\n%s" % [
		ceili(_round.wood_time_left), score, _wood_feedback,
	]
	if _hint.text != status:
		_hint.text = status


func _cast_line() -> void:
	if _drifting or _round.completed:
		return
	var river_end: float = _surface.size.x - 13.0
	var start_x: float = clampf(_aim.x, 13.0, river_end - 8.0)
	var lane: int = _lane_at(_aim.y)
	_bobber = Vector2(start_x, _lane_y(lane))
	_on_course = start_x < _ripple_x() - 3.0 and lane == _round.ripple_lane
	_drift_end = _ripple_x() if _on_course else river_end
	_cast = true
	_drifting = true
	_action.disabled = true
	_hint.text = "The bobber is drifting..."
	set_process(true)


func _end_drift() -> void:
	_drifting = false
	set_process(false)
	_action.disabled = false
	if _on_course and _round.hook_fish(_lane_at(_bobber.y)):
		_hint.text = "A big fish! Hold to reel; let go when it pulls." if _round.big_fish \
			else "Fish on! Hold to reel; let go when it pulls."
		_action.text = "Hold to reel"
		_action.grab_focus()
	else:
		_hint.text = "No bite. Cast in line with the ripple, upstream."
		_action.text = "Cast again"


func _start_reeling() -> void:
	if _round.hooked and not _round.completed:
		set_process(true)


func _stop_reeling() -> void:
	if not _round.hooked or _round.completed:
		return
	set_process(false)
	if _round.pulling:
		_round.slacken()
		_hint.text = "The line is slack again. Hold to reel."
	_surface.queue_redraw()


func _finish() -> void:
	set_process(false)
	_action.disabled = true
	completed.emit(_round)


func _draw_board() -> void:
	if _is_wood():
		_draw_log()
	else:
		_draw_river()
	if _surface.has_focus():
		_surface.draw_rect(Rect2(Vector2.ZERO, _surface.size), UiTheme.INK, false, 1.0)


func _draw_log() -> void:
	var center: Vector2 = Vector2(floorf(_surface.size.x * 0.5), CHOP_LOG_Y)
	var animating: bool = _chop_result != GatheringRound.Strike.IGNORED
	var hit: bool = _chop_result == GatheringRound.Strike.HIT
	var settled: bool = not hit or _chop_time >= lerpf(CHOP_IMPACT, CHOP_RECOVER, 0.75)
	GatheringArt.split_wood(_surface, int(center.x), _round.logs_split - int(not settled))
	var origin: int = GatheringRound.WEDGE_TRAVEL / 2
	var mark: int = (_chop_mark if animating else _round.mark_offset) - origin
	var tolerance: int = _chop_tolerance if animating else _round.hit_tolerance()
	var axe_x: float = center.x + (_chop_offset if animating else _round.wedge_offset()) - origin
	var aligned: bool = _round.wood_started and not _round.completed and _round.wedge_on_mark()
	var split: float = -1.0
	var appearance: float = 1.0
	var axe_y: float = CHOP_REST_Y
	if animating:
		var target: float = CHOP_LOG_Y if hit else CHOP_LOG_Y - 5
		aligned = hit
		if _chop_time < CHOP_IMPACT:
			var down: float = _chop_time / CHOP_IMPACT
			axe_y = lerpf(CHOP_REST_Y, target, down * down)
		else:
			var recovery: float = inverse_lerp(CHOP_IMPACT, CHOP_RECOVER, _chop_time)
			axe_y = lerpf(target, CHOP_REST_Y, 1.0 - pow(1.0 - recovery, 2.0))
			if hit:
				split = minf(1.0, recovery / 0.75)
				appearance = clampf(inverse_lerp(0.65, 1.0, recovery), 0.0, 1.0)
				if not _round.completed and appearance > 0.0:
					GatheringArt.draw_chop_log(_surface, center, _round.mark_offset - origin,
						_round.hit_tolerance(), false, -1.0, appearance)
	if animating or not _round.completed:
		GatheringArt.draw_chop_log(_surface, center, mark, tolerance, aligned, split,
			1.0 if hit else appearance)
		GatheringArt.draw_chop_axe(_surface, Vector2(axe_x, roundf(axe_y)))


func _draw_river() -> void:
	if not _round.hooked:
		var ripple: Vector2 = Vector2(_ripple_x(), _lane_y(_round.ripple_lane))
		_surface.draw_arc(ripple, 8.0, 0.0, TAU, 12, FOAM, 1.0)
		_surface.draw_arc(ripple, 4.0, 0.0, TAU, 8, FOAM, 1.0)
	if not _cast:
		var aim: Vector2 = Vector2(_aim.x, _lane_y(_lane_at(_aim.y)))
		_surface.draw_line(aim - Vector2(5, 0), aim + Vector2(5, 0), FOAM)
		_surface.draw_line(aim - Vector2(0, 5), aim + Vector2(0, 5), FOAM)
		return
	var bobber: Vector2 = _bobber
	if _round.hooked:
		var duration: float = GatheringRound.REEL_TIME + (1.5 if _round.big_fish else 0.0)
		bobber.x = floorf(lerpf(_drift_end, 19.0, _round.reeled / duration))
		if _round.pulling:
			bobber.y += 5.0
		var fish: Vector2 = bobber + Vector2(8.0, 5.0)
		var stretch: float = 1.5 if _round.big_fish else 1.0
		var silhouette: PackedVector2Array = [
			fish + Vector2(-5.0 * stretch, 0), fish + Vector2(0, -3),
			fish + Vector2(5.0 * stretch, -1), fish + Vector2(9.0 * stretch, -3),
			fish + Vector2(9.0 * stretch, 3), fish + Vector2(5.0 * stretch, 1),
			fish + Vector2(0, 3),
		]
		_surface.draw_colored_polygon(silhouette, Color("2c4f5c"))
	var line_start: Vector2 = Vector2(10.0, 54.0)
	if _round.pulling:
		_surface.draw_line(line_start, bobber, Color("f3bb91"), 2.0)
	else:
		var slack: Vector2 = (line_start + bobber) * 0.5 + Vector2(0.0, 7.0)
		_surface.draw_polyline(PackedVector2Array([line_start, slack, bobber]), FOAM, 1.0)
	_surface.draw_rect(Rect2(bobber - Vector2(4, 4), Vector2(8, 8)), UiTheme.INK)
	_surface.draw_rect(Rect2(bobber - Vector2(3, 3), Vector2(6, 3)), Color("bb5342"))
	_surface.draw_rect(Rect2(bobber - Vector2(3, 0), Vector2(6, 3)), Color("fff4d8"))


func _draw_backdrop(backdrop: Control) -> void:
	if _is_wood():
		GatheringArt.wood(backdrop, Vector2.ZERO, backdrop.size.x, BOARD_HEIGHT)
	else:
		GatheringArt.river(backdrop, Vector2.ZERO, backdrop.size.x, BOARD_HEIGHT)


func _ripple_x() -> float:
	return floorf(_surface.size.x * 0.77)


static func _lane_y(lane: int) -> float:
	return LANE_TOP + float(lane) * LANE_STEP


static func _lane_at(y: float) -> int:
	return clampi(roundi((y - LANE_TOP) / LANE_STEP), 0, GatheringRound.LANES - 1)
