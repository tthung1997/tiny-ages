class_name GatheringBoard
extends VBoxContainer
## An interactive gathering game inside the existing skinned panel.

signal completed(activity: GatheringRound)
signal start_requested
signal fish_lost
signal wood_rescued(count: int)

enum Fishing { AIM, CAST, DRIFT, FIGHT, ESCAPE, LAND, DONE }

const BOARD_HEIGHT: float = 64.0
const CHOP_LOG_Y: int = 37
const CHOP_REST_Y: int = 16
const CHOP_IMPACT: float = 0.12
const CHOP_RECOVER: float = 0.42
const DRIFT_SPEED: float = 110.0
const CURRENT_FRAME_TIME: float = 1.0 / 12.0
const CAST_X: float = 75.0
const CAST_TIME: float = 0.28
const HOOK_SPLASH_TIME: float = 0.25
const BITE_X_FRACTION: float = 0.8
const LAND_TIME: float = 0.65
const ESCAPE_TIME: float = 0.45
const CREEL: Vector2 = Vector2(24, 46)
const LANDING: Vector2 = Vector2(58, 43)
const FOAM: Color = Color("c2e0d9")

var _round: GatheringRound
var _surface: Control = Control.new()
var _hint: Label = Label.new()
var _action: Button = Button.new()
var _hunt_field: HuntField
var _debris_field: FloodDebrisField
var _woodland_field: WoodlandRunField
var _winter_field: WinterSupplyField
var _bobber: Vector2
var _cast_target: Vector2
var _fishing: Fishing = Fishing.AIM
var _fish_time: float = 0.0
var _reeling: bool = false
var _current_frame: int = 0
var _wood_feedback: String = "Line up with the crack."
var _chop_time: float = 0.0
var _chop_result: GatheringRound.Strike = GatheringRound.Strike.IGNORED
var _chop_offset: int
var _chop_mark: int
var _chop_tolerance: int


func _init(activity: GatheringRound, entry_cost: int, season: int, runner: Texture2D) -> void:
	_round = activity
	add_theme_constant_override("separation", 2)
	var controls: HBoxContainer = HBoxContainer.new()
	controls.custom_minimum_size.y = 32.0
	controls.add_theme_constant_override("separation", 4)
	add_child(controls)
	_hint.text = _start_hint()
	_hint.clip_text = true
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	controls.add_child(_hint)
	var verb: String = "Start" if _is_wood() or _is_woodland_run() else "Cast"
	if _is_hunt() or _is_flood_debris() or _is_winter_supply():
		verb = "Begin"
	_action.text = verb if _is_flood_debris() else "%s −%d" % [verb, entry_cost]
	_action.alignment = HORIZONTAL_ALIGNMENT_CENTER if _is_flood_debris() \
		else HORIZONTAL_ALIGNMENT_RIGHT
	_action.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_action.add_theme_constant_override("h_separation", 3)
	if not _is_flood_debris():
		_action.tooltip_text = "Costs %d %s" % [
			entry_cost, Simulation.gathering_cost_resource(resource()),
		]
	_action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_action.custom_minimum_size.x = 95.0
	var focus_box: StyleBoxFlat = StyleBoxFlat.new()
	focus_box.draw_center = false
	focus_box.set_border_width_all(1)
	focus_box.border_color = UiTheme.INK
	_action.add_theme_stylebox_override("focus", focus_box)
	if _is_wood():
		_action.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		_action.pressed.connect(_play_wood)
	elif _is_woodland_run():
		_action.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		_action.pressed.connect(_play_woodland_run)
	elif _is_hunt() or _is_flood_debris():
		_action.pressed.connect(_request_begin)
	elif _is_winter_supply():
		_action.pressed.connect(_winter_action)
	else:
		_action.button_down.connect(_fish_action_down)
		_action.button_up.connect(_stop_reeling)
	controls.add_child(_action)
	_surface.custom_minimum_size.y = BOARD_HEIGHT
	_surface.clip_contents = true
	_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_surface)
	if _is_hunt():
		_hunt_field = HuntField.new(_round.hunt)
		_surface.add_child(_hunt_field)
		_hunt_field.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_hunt_field.shot_landed.connect(_on_round_landed)
		return
	if _is_flood_debris():
		_debris_field = FloodDebrisField.new(_round.flood_debris)
		_surface.add_child(_debris_field)
		_debris_field.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_debris_field.branch_caught.connect(_on_branch_caught)
		_debris_field.wave_finished.connect(_on_round_landed)
		return
	if _is_woodland_run():
		_woodland_field = WoodlandRunField.new(_round.woodland_run, season, runner)
		_surface.add_child(_woodland_field)
		_woodland_field.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_woodland_field.trail_finished.connect(_on_round_landed)
		_woodland_field.wood_gathered.connect(_show_run_count)
		return
	if _is_winter_supply():
		_winter_field = WinterSupplyField.new(_round.winter_supply, runner)
		_surface.add_child(_winter_field)
		_winter_field.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_winter_field.route_changed.connect(_update_winter_route)
		return
	var backdrop: Control = Control.new()
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.show_behind_parent = true
	_surface.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.draw.connect(_draw_backdrop.bind(backdrop))
	backdrop.resized.connect(backdrop.queue_redraw)
	_surface.draw.connect(_draw_board)
	if not _is_wood():
		_action.focus_exited.connect(_stop_reeling)
		_add_current_layer()


func _ready() -> void:
	set_process(false)
	_action.grab_focus()


func _process(delta: float) -> void:
	if _is_wood():
		_advance_chop(delta)
	else:
		_advance_fishing(delta)
	_surface.queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT and _fishing == Fishing.FIGHT:
		_stop_reeling()


func show_reward(amount: int, food: int = 0) -> void:
	if _is_winter_supply():
		var run: WinterSupplyRound = _round.winter_supply
		var tally: String = "%d/%d trails. " % [run.covered, run.trails.size()]
		if run.returned:
			var haul: String = "%d wood" % amount
			if food > 0:
				haul += " and %d food" % food
			_hint.text = tally + "Back at camp.\nBrought home %s." % haul
		else:
			_hint.text = tally + "No route back to camp.\nNo supplies brought home."
	elif _is_flood_debris() and _round.flood_debris.rescue:
		var saved: int = _round.flood_debris.caught
		_hint.text = "Rescue: %d wood saved, %d lost." % [saved, Simulation.FLOOD_DEBRIS_WOOD - saved]
	elif _is_woodland_run():
		var ending: String = "A stumble ends the run." if _round.woodland_run.stumbled \
			else "End of the trail."
		_hint.text = "%s\nBrought home %d wood." % [ending, amount]
	elif amount > 0:
		var stock: StringName = resource()
		if _is_hunt():
			stock = GatheringRound.FOOD
		elif _is_flood_debris():
			stock = GatheringRound.WOOD
		_hint.text = "Brought home %d %s." % [amount, stock]
	elif _is_hunt() and not _round.hunt.hit:
		_hint.text = "The deer slipped away.\nNo food this time."
	elif _is_wood() and _round.logs_split == 0:
		_hint.text = "Time's up. No logs split.\nReopen the game to try again."
	elif _is_flood_debris() and _round.flood_debris.caught == 0:
		_hint.text = "The branches washed past.\nNo wood this time."
	else:
		_hint.text = "Finished! The bonus is still resting."


func resource() -> StringName:
	return _round.resource


func set_start_available(available: bool) -> void:
	if awaiting_start():
		_action.disabled = not available
		if not available and _is_flood_debris():
			_hint.text = "Needs rain and %d wood.\nThe wood bonus must be ready." \
				% Simulation.FLOOD_DEBRIS_WOOD
		elif not available and _is_winter_supply():
			_hint.text = "Needs winter and enough food.\nThe wood bonus must be ready."
		elif not available:
			_hint.text = "Not enough %s to start." % Simulation.gathering_cost_resource(resource())
		else:
			_hint.text = _start_hint()


func set_entry_icon(icon: Texture2D) -> void:
	if awaiting_start():
		_action.icon = icon


func start_round(rescue: bool = false) -> void:
	_action.icon = null
	_action.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_action.tooltip_text = ""
	if _is_wood():
		_round.start_wood()
		_action.text = "Strike"
		_update_wood_status()
		set_process(true)
	elif _is_woodland_run():
		_action.text = "Jump"
		_show_run_count(0)
		_woodland_field.start()
	elif _is_hunt():
		_action.hide()
		_hint.text = "Drag back from the spear, then release.\nOr aim with arrows and press Space."
		_hunt_field.arm()
	elif _is_flood_debris():
		_round.flood_debris.rescue = rescue
		_action.hide()
		_show_catch_count(0)
		_debris_field.start()
	elif _is_winter_supply():
		_action.text = "Bank supplies"
		_winter_field.start()
		_update_winter_route()
	else:
		_action.text = "Hold to reel"
		_cast_line()


func awaiting_start() -> bool:
	if _is_hunt() or _is_flood_debris():
		return _action.visible
	if _is_woodland_run():
		return not _round.woodland_run.started
	if _is_winter_supply():
		return not _round.winter_supply.started
	return not _round.wood_started if _is_wood() else _fishing == Fishing.AIM


func _start_hint() -> String:
	if _is_hunt():
		return "The marker shows where it lands in still air.\nStronger wind means a bigger change in range."
	if _is_flood_debris():
		return "Play to gain or lose up to %d wood.\nDrag the tether or use the arrow keys." \
			% Simulation.FLOOD_DEBRIS_WOOD
	if _is_woodland_run():
		return "Jump over hazards. Run into tied bundles.\nKeep what you gather, up to %d wood." \
			% WoodlandRun.WOOD_CAP
	if _is_winter_supply():
		return "Start anywhere. Trace each trail once.\nBring your haul back to the camp."
	return "%ds to split as many logs as you can.\nStrike over the crack." \
		% GatheringRound.WOOD_ROUND_SECONDS \
		if _is_wood() else "Press Cast to throw the bait.\nHold to reel once a fish bites."


func _is_wood() -> bool:
	return _round.resource == GatheringRound.WOOD


func _is_hunt() -> bool:
	return _round.resource == GatheringRound.HUNT


func _is_flood_debris() -> bool:
	return _round.resource == GatheringRound.FLOOD_DEBRIS


func _is_woodland_run() -> bool:
	return _round.resource == GatheringRound.WOODLAND_RUN


func _is_winter_supply() -> bool:
	return _round.resource == GatheringRound.WINTER_SUPPLY


func _winter_action() -> void:
	if awaiting_start():
		start_requested.emit()
	elif _round.winter_supply.bank():
		_update_winter_route()


func _update_winter_route() -> void:
	var run: WinterSupplyRound = _round.winter_supply
	if run.finished:
		_on_round_landed()
		return
	_action.disabled = not run.can_bank()
	if run.current == WinterSupplyRound.NO_NODE:
		_hint.text = "Start anywhere. The tent is camp.\nDrag the villager along the trails."
	elif run.can_bank():
		_hint.text = "%d/%d trails. Bank here, or keep going." % [run.covered, run.trails.size()]
	else:
		_hint.text = "%d/%d trails. Use each trail once.\nReturn to the tent to bank." % [
			run.covered, run.trails.size(),
		]


func _play_woodland_run() -> void:
	if awaiting_start():
		start_requested.emit()
	else:
		_round.woodland_run.jump()


func _show_run_count(count: int) -> void:
	_hint.text = "Space or click Jump to hop.\nWood gathered: %d/%d" % [count, WoodlandRun.WOOD_CAP]


func _request_begin() -> void:
	if awaiting_start():
		start_requested.emit()


func _show_catch_count(count: int) -> void:
	if _round.flood_debris.rescue:
		_hint.text = "Rescue: Each miss costs 1 wood.\nWood saved: %d" % count
	else:
		_hint.text = "Salvage: Each catch earns 1 wood.\nBranches caught: %d" % count


func _on_branch_caught(count: int, newly_caught: int) -> void:
	_show_catch_count(count)
	if _round.flood_debris.rescue:
		wood_rescued.emit(newly_caught)


func _on_round_landed() -> void:
	_round.completed = true
	_finish()


func _play_wood() -> void:
	if _round.completed or _chop_result != GatheringRound.Strike.IGNORED:
		return
	if not _round.wood_started:
		start_requested.emit()
		return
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
	var start_x: float = minf(CAST_X, _ripple_x() - 8.0)
	_cast_target = Vector2(start_x, BOARD_HEIGHT * 0.5)
	_fishing = Fishing.CAST
	_fish_time = 0.0
	_action.disabled = true
	_hint.text = "Watch the float as it drifts."
	set_process(true)


func _advance_fishing(delta: float) -> void:
	_fish_time += delta
	match _fishing:
		Fishing.CAST:
			if _fish_time >= CAST_TIME:
				_bobber = _cast_target
				_fishing = Fishing.DRIFT
				_fish_time = 0.0
		Fishing.DRIFT:
			var ripple: float = _ripple_x()
			_bobber.x = move_toward(_bobber.x, ripple, delta * DRIFT_SPEED)
			if _bobber.x >= ripple:
				_end_drift()
		Fishing.FIGHT:
			var was_tugging: bool = _round.tug_grip > 0.0
			_round.advance_fish(delta, _reeling)
			if _round.fish_escaped:
				_fishing = Fishing.ESCAPE
				_fish_time = 0.0
				_reeling = false
				_action.disabled = true
				_action.text = "Resting"
				_hint.text = "Line snapped! No food.\nTry again another day."
				fish_lost.emit()
			elif _round.completed:
				_fishing = Fishing.LAND
				_fish_time = 0.0
				_hint.text = "Fish landed!"
				_action.disabled = true
			else:
				if not was_tugging and _round.tug_grip > 0.0:
					_reeling = false
				_update_fight_hint()
				if not _reeling and not _fish_is_moving():
					set_process(false)
		Fishing.ESCAPE:
			if _fish_time >= ESCAPE_TIME:
				_fish_time = ESCAPE_TIME
				set_process(false)
		Fishing.LAND:
			if _fish_time >= LAND_TIME:
				_fishing = Fishing.DONE
				_finish()


func _end_drift() -> void:
	_round.hook_fish()
	_fishing = Fishing.FIGHT
	_fish_time = 0.0
	_action.text = "Hold to reel"
	_update_fight_hint()
	_action.disabled = false
	if is_inside_tree():
		_action.grab_focus()


func _fish_action_down() -> void:
	match _fishing:
		Fishing.AIM:
			start_requested.emit()
		Fishing.FIGHT:
			if _round.tug_grip > 0.0:
				_round.tap_tug()
			else:
				_reeling = true
			_update_fight_hint()
			set_process(true)
			_surface.queue_redraw()


func _stop_reeling() -> void:
	_reeling = false
	if _fishing == Fishing.FIGHT:
		_update_fight_hint()
		set_process(_fish_is_moving())
	_surface.queue_redraw()


func _fish_is_moving() -> bool:
	return _round.tug_grip > 0.0 or _fish_time < HOOK_SPLASH_TIME


func _update_fight_hint() -> void:
	var status: String = "Big fish!" if _round.big_fish else "Fish on!"
	if _round.tug_grip > 0.0:
		status += "\nTap Space or click quickly!"
		_action.text = "Tap to tug"
	else:
		status += "\nLine is slack. Hold to reel."
		_action.text = "Hold to reel"
	if _hint.text != status:
		_hint.text = status


func _finish() -> void:
	set_process(false)
	_action.disabled = true
	completed.emit(_round)


func _draw_board() -> void:
	if _is_wood():
		_draw_log()
	else:
		_draw_river()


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
	var taut: bool = _round.tug_grip > 0.0
	var bend: float = 1.0 if taut else (0.3 if _reeling else 0.0)
	var rod_tip: Vector2 = GatheringArt.draw_fishing_rod(_surface, bend)
	GatheringArt.draw_fishing_creel(_surface, _fishing == Fishing.DONE)
	if _fishing == Fishing.DONE:
		return
	if _fishing == Fishing.ESCAPE:
		var fish: Vector2 = _fish_bobber() + _fish_offset()
		fish.x = lerpf(fish.x, _surface.size.x + 24.0, _fish_time / ESCAPE_TIME)
		GatheringArt.draw_fishing_fish(_surface, fish, _round.big_fish, false)
		return
	var bobber: Vector2 = _bobber
	if _fishing == Fishing.LAND:
		var leap: float = clampf(_fish_time / LAND_TIME, 0.0, 1.0)
		_draw_ripple(LANDING, 4.0 + 10.0 * leap, 1.0 - leap)
		var lift_off: Vector2 = LANDING + _fish_offset()
		var fish: Vector2 = lift_off.lerp(CREEL, leap) - Vector2(0, sin(leap * PI) * 25.0)
		_surface.draw_line(rod_tip, fish.round(), FOAM)
		GatheringArt.draw_fishing_fish(_surface, fish, _round.big_fish, true,
			1 if leap > 0.85 else 2)
		return
	if _fishing <= Fishing.DRIFT:
		_draw_ripple(Vector2(_ripple_x(), BOARD_HEIGHT * 0.5), 8.0, 0.9)
	match _fishing:
		Fishing.AIM:
			return
		Fishing.CAST:
			var cast: float = clampf(_fish_time / CAST_TIME, 0.0, 1.0)
			bobber = rod_tip.lerp(_cast_target, cast) - Vector2(0, sin(cast * PI) * 16.0)
		Fishing.FIGHT:
			bobber = _fish_bobber()
			if _fish_time < HOOK_SPLASH_TIME:
				var splash: float = _fish_time / HOOK_SPLASH_TIME
				bobber.y += roundf(sin(splash * PI) * 3.0)
				_draw_ripple(_bobber, 4.0 + 8.0 * splash, 1.0 - splash)
			if taut:
				bobber.y += roundf(sin(_fish_time * 27.0) * 2.0)
			var fish: Vector2 = bobber + _fish_offset()
			GatheringArt.draw_fishing_fish(_surface, fish, _round.big_fish, false)
			if taut:
				GatheringArt.draw_tug_splash(_surface, fish, _fish_time, _round.big_fish)
				_draw_tug_meter(fish)
	bobber = bobber.round()
	if taut:
		_surface.draw_line(rod_tip, bobber, Color("f3c696"), 1.0)
	else:
		var sag: Vector2 = Vector2(0, 6.0 if _fishing != Fishing.CAST else 0.0)
		var line: PackedVector2Array = [rod_tip, rod_tip.lerp(bobber, 0.3) + sag * 0.7,
			rod_tip.lerp(bobber, 0.65) + sag, bobber]
		_surface.draw_polyline(line, FOAM, 1.0)
	_surface.draw_rect(Rect2(bobber - Vector2(2, 2), Vector2(5, 5)), UiTheme.INK)
	_surface.draw_rect(Rect2(bobber - Vector2(1, 1), Vector2(3, 3)), Color("b9513c"))
	_surface.draw_rect(Rect2(bobber + Vector2(-1, 1), Vector2(3, 1)), Color("fff4d8"))


func _fish_bobber() -> Vector2:
	return _bobber.lerp(LANDING, _round.reeled / _round.reel_distance()).round()


func _draw_tug_meter(fish: Vector2) -> void:
	var at: Vector2 = Vector2(fish.x - 17.0, maxf(8.0, fish.y - 26.0)).round()
	_surface.draw_rect(Rect2(at, Vector2(34, 7)), UiTheme.INK)
	_surface.draw_rect(Rect2(at + Vector2.ONE, Vector2(32, 5)), Color("fff4d8"), false)
	var fill: Color = Color("f0a674") if _round.tug_grip < 0.3 else Color("e9d177")
	var width: int = ceili(30.0 * _round.tug_grip)
	_surface.draw_rect(Rect2(at + Vector2(2, 2), Vector2(width, 3)), fill)


func _draw_ripple(at: Vector2, radius: float, opacity: float) -> void:
	var ripple: Color = Color(FOAM, opacity)
	_surface.draw_arc(at.round(), radius, 0.18, PI - 0.18, 10, ripple, 1.0)
	_surface.draw_arc(at.round(), radius * 0.65, PI + 0.24, TAU - 0.24, 8, ripple, 1.0)


func _draw_backdrop(backdrop: Control) -> void:
	if _is_wood():
		GatheringArt.wood(backdrop, Vector2.ZERO, backdrop.size.x, BOARD_HEIGHT)
	else:
		GatheringArt.river(backdrop, Vector2.ZERO, backdrop.size.x, BOARD_HEIGHT)


func _add_current_layer() -> void:
	var current: Control = Control.new()
	current.mouse_filter = Control.MOUSE_FILTER_IGNORE
	current.show_behind_parent = true
	_surface.add_child(current)
	current.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	current.draw.connect(_draw_current.bind(current))
	current.resized.connect(current.queue_redraw)
	var clock: Timer = Timer.new()
	clock.wait_time = CURRENT_FRAME_TIME
	clock.autostart = true
	clock.timeout.connect(_advance_current.bind(current))
	add_child(clock)


func _advance_current(current: Control) -> void:
	if is_visible_in_tree():
		_current_frame += 1
		current.queue_redraw()


func _draw_current(current: Control) -> void:
	GatheringArt.draw_river_current(current, current.size.x, _current_frame)


func _ripple_x() -> float:
	return floorf(_surface.size.x * BITE_X_FRACTION) - _fish_offset().x


func _fish_offset() -> Vector2:
	return Vector2(18, 0) if _round.big_fish else Vector2(12, 0)
