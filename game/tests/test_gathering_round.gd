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
