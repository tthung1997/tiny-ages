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


func test_a_missed_cast_earns_nothing_and_a_hooked_fish_needs_slack() -> void:
	var activity: GatheringRound = _new_round(GatheringRound.FOOD, 7)
	assert_false(activity.hook_fish((activity.ripple_lane + 1) % GatheringRound.LANES))
	activity.reel(10.0)
	assert_eq(activity.reeled, 0.0)
	assert_true(activity.hook_fish(activity.ripple_lane))
	activity.reel(10.0)
	assert_true(activity.pulling)
	assert_false(activity.completed)
	var progress: float = activity.reeled
	activity.reel(10.0)
	assert_eq(activity.reeled, progress, "Holding through a tug cannot reel the fish in")
	var pulls: int = 0
	for _exchange: int in 5:
		if activity.pulling:
			pulls += 1
		activity.slacken()
		activity.reel(10.0)
		if activity.completed:
			break
	assert_true(activity.completed)
	assert_eq(pulls, 3 if activity.big_fish else 2)


func test_rounds_can_have_different_ripples_fish_and_log_marks() -> void:
	var lanes: Dictionary[int, bool] = {}
	var fish_sizes: Dictionary[bool, bool] = {}
	var marks: Dictionary[int, bool] = {}
	for rng_seed: int in 24:
		var fishing: GatheringRound = _new_round(GatheringRound.FOOD, rng_seed)
		lanes[fishing.ripple_lane] = true
		fish_sizes[fishing.big_fish] = true
		var wood: GatheringRound = _new_round(GatheringRound.WOOD, rng_seed)
		marks[wood.mark_offset] = true
	assert_true(lanes.size() > 1)
	assert_eq(fish_sizes.size(), 2)
	assert_true(marks.size() > 1)


func _new_round(resource: StringName, rng_seed: int) -> GatheringRound:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = rng_seed
	return GatheringRound.new(resource, rng)
