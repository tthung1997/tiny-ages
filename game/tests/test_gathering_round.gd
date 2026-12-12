extends McpTestSuite


func suite_name() -> String:
	return "gathering_round"


func test_the_wedge_sweeps_both_directions_only_after_start() -> void:
	var activity: GatheringRound = _new_round(GatheringRound.WOOD, 7)
	var start: int = activity.wedge_offset()
	var sweep: float = GatheringRound.WEDGE_TRAVEL / GatheringRound.WEDGE_SPEED
	activity.advance_wood(sweep)
	assert_eq(activity.wedge_offset(), start)
	assert_eq(activity.wood_time_left, GatheringRound.WOOD_ROUND_SECONDS)
	assert_eq(activity.strike(), GatheringRound.Strike.IGNORED)
	activity.start_wood()
	activity.advance_wood(sweep)
	assert_eq(activity.wedge_offset(), GatheringRound.WEDGE_TRAVEL - start)
	activity.advance_wood(sweep)
	assert_eq(activity.wedge_offset(), start)


func test_a_miss_costs_time_and_only_a_hit_splits_the_log_and_changes_the_mark() -> void:
	var activity: GatheringRound = _new_round(GatheringRound.WOOD, 7)
	activity.start_wood()
	var mark: int = activity.mark_offset
	assert_eq(activity.strike(), GatheringRound.Strike.MISS)
	assert_eq(activity.wood_time_left, GatheringRound.WOOD_ROUND_SECONDS - 1.0)
	assert_eq(activity.logs_split, 0)
	assert_eq(activity.mark_offset, mark)
	for score: int in [1, 2]:
		mark = activity.mark_offset
		var distance: int = absi(activity.wedge_offset() - mark)
		activity.advance_wood(distance / activity.wedge_speed())
		assert_eq(activity.strike(), GatheringRound.Strike.HIT)
		assert_eq(activity.logs_split, score)
		assert_true(activity.mark_offset != mark)
	for _miss: int in ceili(activity.wood_time_left):
		assert_eq(activity.strike(), GatheringRound.Strike.MISS)
	assert_true(activity.completed)
	assert_eq(activity.wood_time_left, 0.0)
	assert_eq(activity.strike(), GatheringRound.Strike.IGNORED)
	assert_eq(activity.logs_split, 2)


func test_each_split_speeds_up_the_sweep_and_later_logs_narrow_the_hit_window() -> void:
	var activity: GatheringRound = _new_round(GatheringRound.WOOD, 7)
	activity.start_wood()
	var speed: float = activity.wedge_speed()
	var tolerance: int = activity.hit_tolerance()
	for _log: int in 3:
		var distance: int = absi(activity.wedge_offset() - activity.mark_offset)
		activity.advance_wood(distance / activity.wedge_speed())
		assert_eq(activity.strike(), GatheringRound.Strike.HIT)
		assert_true(activity.wedge_speed() > speed)
		speed = activity.wedge_speed()
	assert_true(activity.hit_tolerance() < tolerance)
	var edge: int = activity.wedge_offset()
	activity.advance_wood(0.1)
	assert_true(absi(activity.wedge_offset() - edge) > roundi(GatheringRound.WEDGE_SPEED * 0.1))


func test_the_clock_keeps_running_through_a_swing_without_moving_the_aim() -> void:
	var activity: GatheringRound = _new_round(GatheringRound.WOOD, 7)
	activity.start_wood()
	var aim: int = activity.wedge_offset()
	activity.advance_wood(0.25, false)
	assert_eq(activity.wedge_offset(), aim)
	assert_eq(activity.wood_time_left, GatheringRound.WOOD_ROUND_SECONDS - 0.25)


func test_the_clock_ends_the_round_even_without_strikes() -> void:
	var activity: GatheringRound = _new_round(GatheringRound.WOOD, 7)
	activity.start_wood()
	activity.advance_wood(GatheringRound.WOOD_ROUND_SECONDS)
	assert_true(activity.completed)
	assert_eq(activity.strike(), GatheringRound.Strike.IGNORED)


func test_reeling_only_moves_a_hooked_fish() -> void:
	var activity: GatheringRound = _new_round(GatheringRound.FOOD, 7)
	activity.advance_fish(10.0, true)
	assert_eq(activity.reeled, 0.0)
	activity.hook_fish()
	activity.advance_fish(0.25, true)
	assert_true(activity.reeled > 0.0)


func test_rapid_taps_win_a_tug_and_let_you_reel_again() -> void:
	var activity: GatheringRound = _hooked_fish(7)
	_reel_to_tug(activity)
	var progress: float = activity.reeled
	for _tap: int in 4:
		activity.tap_tug()
		activity.advance_fish(0.16, false)
	assert_true(activity.tug_grip > 0.0, "Four quick taps do not finish the tug")
	_win_tug(activity)
	assert_eq(activity.reeled, progress)
	assert_eq(activity.tug_grip, 0.0)
	activity.advance_fish(0.1, true)
	assert_true(activity.reeled > progress)


func test_holding_or_tapping_too_slowly_lets_the_fish_escape() -> void:
	for holding: bool in [true, false]:
		var activity: GatheringRound = _hooked_fish(7)
		_reel_to_tug(activity)
		for _tap: int in 32:
			activity.advance_fish(0.4, holding)
			if not holding:
				activity.tap_tug()
		assert_true(activity.fish_escaped)
		assert_false(activity.hooked)
		assert_false(activity.completed)


func test_big_fish_have_more_and_stronger_tugs_and_both_sizes_can_be_landed() -> void:
	var tug_counts: Dictionary[bool, int] = {}
	var first_tug_taps: Dictionary[bool, int] = {}
	for rng_seed: int in 24:
		var activity: GatheringRound = _hooked_fish(rng_seed)
		if tug_counts.has(activity.big_fish):
			continue
		var tugs: int = 0
		for _exchange: int in 5:
			_reel_to_tug(activity)
			if activity.completed:
				break
			var taps: int = _win_tug(activity)
			if tugs == 0:
				first_tug_taps[activity.big_fish] = taps
			tugs += 1
		assert_true(activity.completed)
		tug_counts[activity.big_fish] = tugs
	assert_eq(tug_counts.get(false), 2)
	assert_eq(tug_counts.get(true), 3)
	var small_taps: int = first_tug_taps.get(false, 0)
	var big_taps: int = first_tug_taps.get(true, 0)
	assert_true(small_taps > 0 and big_taps >= small_taps * 2,
		"At the same pace, the first big tug takes at least twice as many taps")


func test_rounds_can_have_different_fish_and_log_marks() -> void:
	var fish_sizes: Dictionary[bool, bool] = {}
	var marks: Dictionary[int, bool] = {}
	for rng_seed: int in 24:
		var fishing: GatheringRound = _new_round(GatheringRound.FOOD, rng_seed)
		fish_sizes[fishing.big_fish] = true
		var wood: GatheringRound = _new_round(GatheringRound.WOOD, rng_seed)
		marks[wood.mark_offset] = true
	assert_eq(fish_sizes.size(), 2)
	assert_true(marks.size() > 1)


func test_hunt_wind_requires_aiming_farther_left_wind_and_shorter_right_wind() -> void:
	for target_x: int in [HuntShot.NEAR_TARGET_X, 205, HuntShot.FAR_TARGET_X]:
		for loft: float in [-HuntShot.MAX_PULL.y, 0.0, HuntShot.MAX_PULL.y]:
			var pull: Vector2 = Vector2(roundf((target_x - HuntShot.ORIGIN.x) / 6.0), loft)
			for wind: int in [-64, -44, -24, 24, 44, 64]:
				var shot: HuntShot = _new_round(GatheringRound.HUNT, 7).hunt
				shot.target.x = target_x
				shot.wind = wind
				var guide: Vector2 = HuntShot.aim_position(pull, 1.0)
				assert_eq(guide.y, HuntShot.GROUND_Y)
				assert_true(shot.release(pull))
				assert_false(shot.hit, "Following the ground marker misses in wind %d" % wind)
				assert_eq(shot.ground_position().x, guide.x + wind)
				var corrected: HuntShot = _new_round(GatheringRound.HUNT, 7).hunt
				corrected.target = shot.target
				corrected.wind = wind
				var adjusted: Vector2 = pull - Vector2(roundf(wind / 6.0), 0)
				assert_true(corrected.release(adjusted))
				assert_true(corrected.hit, "Correcting the range hits in wind %d" % wind)


func test_hunt_one_range_setting_cannot_hit_in_both_light_and_strong_winds() -> void:
	for target_x: int in [HuntShot.NEAR_TARGET_X, 205, HuntShot.FAR_TARGET_X]:
		for direction: int in [-1, 1]:
			var light_hits: bool = false
			var strong_hits: bool = false
			for strength: int in range(6, int(HuntShot.MAX_PULL.x) + 1):
				var light: HuntShot = _new_round(GatheringRound.HUNT, 7).hunt
				var strong: HuntShot = _new_round(GatheringRound.HUNT, 7).hunt
				light.target.x = target_x
				strong.target = light.target
				light.wind = direction * HuntShot.WIND_MIN
				strong.wind = direction * HuntShot.WIND_MAX
				assert_true(light.release(Vector2(strength, 0)))
				assert_true(strong.release(Vector2(strength, 0)))
				light_hits = light_hits or light.hit
				strong_hits = strong_hits or strong.hit
				assert_false(light.hit and strong.hit, "Power %d cannot hit in both winds" % strength)
			assert_true(light_hits and strong_hits, "Each wind has a usable range")


func test_hunt_touches_the_deer_then_follows_the_arc_to_the_ground() -> void:
	var shot: HuntShot = _new_round(GatheringRound.HUNT, 7).hunt
	shot.target = Vector2(232, 43)
	shot.wind = 0
	var pull: Vector2 = Vector2(30, -14)
	var far_edge: float = shot.target.x + HuntShot.HIT_BOX.x * 0.5
	assert_gt(HuntShot.aim_position(pull, 1.0).x, far_edge)
	assert_true(shot.release(pull))
	assert_true(shot.hit, "Crossing the deer counts even when the end of the arc misses")
	assert_true(shot.contact_progress < 1.0, "The spear touches the deer before the ground")
	var contact: Vector2 = shot.position_at(shot.contact_progress)
	assert_true(contact.x <= far_edge and contact.y < HuntShot.GROUND_Y)
	assert_gt(shot.ground_position().x, contact.x, "The spear keeps moving forward as it lands")
	assert_eq(shot.ground_position().y, HuntShot.GROUND_Y)
	var angle: float = shot.direction_at(1.0)
	assert_true(angle > 0.0 and angle < 1.3, "The resting spear keeps a diagonal angle")
	assert_true(absf(angle - shot.direction_at(0.99)) < 0.04, "No sudden rotation at landing")


func test_hunt_waits_for_a_real_pull_and_cannot_be_played_twice() -> void:
	var shot: HuntShot = _new_round(GatheringRound.HUNT, 7).hunt
	shot.target = Vector2(200, 43)
	assert_false(shot.release(Vector2(2, 14)), "A click or a short pull is not a toss")
	assert_false(shot.released)
	var pull: Vector2 = Vector2(40, 12)
	shot.wind = -HuntShot.WIND_MAX
	var landing: Vector2 = HuntShot.aim_position(pull, 1.0) + Vector2(shot.wind, 0)
	assert_true(shot.release(pull))
	assert_false(shot.hit, "An overshoot misses")
	assert_false(shot.release(Vector2(30, 0)), "Only the first valid toss counts")
	assert_eq(shot.position_at(1.0), landing)
	assert_eq(shot.position_at(2.0), landing, "A late frame cannot send the tip underground")
	for dot: int in range(1, 10):
		assert_true(shot.position_at(dot / 10.0).y < HuntShot.GROUND_Y)


func test_hunt_flying_over_the_deer_does_not_count_as_contact() -> void:
	var shot: HuntShot = _new_round(GatheringRound.HUNT, 7).hunt
	shot.target = Vector2(232, 43)
	shot.wind = 0
	assert_true(shot.release(Vector2(42, 0)))
	assert_false(shot.hit)
	assert_eq(shot.contact_progress, 1.0)


func _new_round(resource: StringName, rng_seed: int) -> GatheringRound:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = rng_seed
	return GatheringRound.new(resource, rng)


func _hooked_fish(rng_seed: int) -> GatheringRound:
	var activity: GatheringRound = _new_round(GatheringRound.FOOD, rng_seed)
	activity.hook_fish()
	return activity


func _reel_to_tug(activity: GatheringRound) -> void:
	for _frame: int in 480:
		activity.advance_fish(1.0 / 60.0, true)
		if activity.completed or activity.tug_grip > 0.0:
			return


func _win_tug(activity: GatheringRound) -> int:
	for taps: int in range(1, 17):
		activity.tap_tug()
		if activity.tug_grip == 0.0:
			return taps
		activity.advance_fish(0.16, false)
	return 0
