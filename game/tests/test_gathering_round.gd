extends McpTestSuite


func suite_name() -> String:
	return "gathering_round"


func test_winter_maps_vary_and_both_types_have_a_complete_route_to_the_camp() -> void:
	var shapes: Array[String] = []
	var saw_loop: bool = false
	var saw_open: bool = false
	for seed_value: int in 24:
		var run: WinterSupplyRound = _new_round(GatheringRound.WINTER_SUPPLY, seed_value).winter_supply
		var odd: Array[int] = []
		var pass_throughs: int = 0
		var forks: int = 0
		for node: int in run.positions.size():
			var degree: int = run.degree(node)
			if degree % 2 == 1:
				odd.append(node)
			if degree == 2:
				pass_throughs += 1
			elif degree > 2:
				forks += 1
		assert_true(forks >= pass_throughs, "Maps have at least as many forks as forced stops")
		assert_true(odd.size() in [0, 2])
		assert_true(odd.is_empty() or run.camp in odd)
		assert_true(run.degree(run.camp) > 0)
		saw_loop = saw_loop or odd.is_empty()
		saw_open = saw_open or odd.size() == 2
		var shape: String = str(run.trails)
		if not shapes.has(shape):
			shapes.append(shape)
		var start: int = run.camp
		if odd.size() == 2:
			start = odd[1] if odd[0] == run.camp else odd[0]
		var route: Array[int] = _euler_edges(run.trails, start)
		run.started = true
		assert_true(run.choose_start(start))
		assert_false(run.can_bank(), "Starting at camp pays nothing")
		for i: int in route.size():
			var edge: int = route[i]
			assert_true(run.traverse(edge))
			assert_false(run.traverse(edge), "Cannot backtrack down a spent edge")
		assert_eq(run.covered, run.trails.size(), "Every generated trail is reachable")
		assert_true(run.finished and run.returned)
		assert_eq(run.current, run.camp)
		assert_false(run.bank(), "A finished round cannot bank again")
	assert_true(saw_loop and saw_open)
	assert_true(shapes.size() > 2, "Maps vary within each topology")


func test_an_open_winter_map_can_strand_a_player_who_starts_at_camp() -> void:
	for seed_value: int in 24:
		var run: WinterSupplyRound = _new_round(GatheringRound.WINTER_SUPPLY, seed_value).winter_supply
		if run.degree(run.camp) % 2 == 0:
			continue
		var route: Array[int] = _euler_edges(run.trails, run.camp)
		run.started = true
		assert_true(run.choose_start(run.camp))
		for edge: int in route:
			if run.finished:
				break
			assert_true(run.traverse(edge))
		assert_true(run.finished and not run.returned)
		assert_false(run.bank())
		return
	assert_true(false, "Expected an open winter map")


func test_winter_supply_rewards_trail_count_not_map_percentage() -> void:
	var sim: Simulation = SimFixture.new_sim()
	var wood_before: int = sim.world.resource_amount(&"wood")
	var food_before: int = sim.world.resource_amount(&"food")
	assert_eq(sim.collect_winter_supplies(5, 12), Vector2i(1, 0))
	assert_eq(sim.collect_winter_supplies(6, 12), Vector2i(1, 1))
	assert_eq(sim.collect_winter_supplies(12, 12), Vector2i(2, 1))
	assert_eq(sim.collect_winter_supplies(12, 23), Vector2i(2, 1))
	assert_eq(sim.collect_winter_supplies(18, 18), Vector2i(2, 2))
	assert_eq(sim.collect_winter_supplies(20, 23), Vector2i(2, 2))
	var cap: Vector2i = sim.collect_winter_supplies(21, 23)
	assert_eq(cap, Vector2i(3, 2))
	assert_eq(cap.x + cap.y, Simulation.FLOOD_DEBRIS_WOOD)
	assert_eq(sim.collect_winter_supplies(30, 30), cap)
	assert_eq(sim.world.resource_amount(&"wood"), wood_before + 16)
	assert_eq(sim.world.resource_amount(&"food"), food_before + 11)


func _euler_edges(trails: Array[Vector2i], start: int) -> Array[int]:
	var used: Array[int] = []
	var route: Array[int] = []
	_walk_euler(trails, start, used, route)
	route.reverse()
	return route


func _walk_euler(
	trails: Array[Vector2i], node: int, used: Array[int], route: Array[int]
) -> void:
	for i: int in trails.size():
		var edge: Vector2i = trails[i]
		if i not in used and (edge.x == node or edge.y == node):
			used.append(i)
			_walk_euler(trails, edge.y if edge.x == node else edge.x, used, route)
			route.append(i)


func test_woodland_run_waits_then_stops_on_a_missed_jump() -> void:
	var run: WoodlandRun = _new_round(GatheringRound.WOODLAND_RUN, 7).woodland_run
	run.jump()
	run.step(1.0 / 60.0)
	assert_eq(run.distance, 0.0, "The preview neither moves nor queues a jump")
	run.start()
	for _frame: int in 180:
		run.step(1.0 / 60.0)
		if run.finished:
			break
	assert_true(run.stumbled)
	assert_eq(run.wood, 0)
	var stopped_at: float = run.distance
	run.jump()
	run.step(1.0 / 60.0)
	assert_eq(run.distance, stopped_at, "An ended round cannot get past the obstacle")


func test_each_woodland_obstacle_can_be_cleared_and_bundles_collected_at_top_speed() -> void:
	for seed_value: int in range(1, 9):
		var run: WoodlandRun = _new_round(GatheringRound.WOODLAND_RUN, seed_value).woodland_run
		run.start()
		var frames: int = 0
		for stretch: WoodlandRun.Stretch in run.trail:
			for hurdle: WoodlandRun.Hurdle in stretch.hurdles:
				frames += _hop_woodland_hurdle(run, hurdle)
			while run.distance <= stretch.bundle_x + WoodlandRun.BUNDLE_REACH and not run.finished:
				run.step(1.0 / 60.0)
				frames += 1
			assert_true(stretch.collected, "Clear each hurdle, then pick up the bundle on foot")
		assert_true(run.finished)
		assert_false(run.stumbled)
		assert_eq(run.wood, WoodlandRun.WOOD_CAP)
		assert_true(frames <= 480, "A clean run should finish within eight seconds")


func test_woodland_run_needs_a_second_jump_as_soon_as_the_second_bundle() -> void:
	var run: WoodlandRun = _new_round(GatheringRound.WOODLAND_RUN, 7).woodland_run
	run.start()
	_hop_woodland_hurdle(run, run.trail[0].hurdles[0])
	while run.distance < run.trail[0].bundle_x and not run.finished:
		run.step(1.0 / 60.0)
	assert_eq(run.wood, 1)
	var second: WoodlandRun.Stretch = run.trail[1]
	_hop_woodland_hurdle(run, second.hurdles[0])
	var second_hurdle: float = second.hurdles[1].x
	while run.distance < second_hurdle and not run.finished:
		run.step(1.0 / 60.0)
	assert_true(run.stumbled, "The first jump does not clear both hurdles")
	assert_false(second.collected)
	assert_eq(run.wood, 1, "The stumble does not take away the first bundle")


func test_woodland_run_gives_less_time_between_hops_after_each_bundle() -> void:
	var run: WoodlandRun = _new_round(GatheringRound.WOODLAND_RUN, 7).woodland_run
	run.start()
	var previous_gap: float = 0.71
	for index: int in run.trail.size():
		var stretch: WoodlandRun.Stretch = run.trail[index]
		if index > 0:
			var gap: float = (stretch.hurdles[1].x - stretch.hurdles[0].x) / run.speed()
			assert_true(gap < previous_gap, "The pairs start briskly and get tighter")
			previous_gap = gap
		for hurdle: WoodlandRun.Hurdle in stretch.hurdles:
			_hop_woodland_hurdle(run, hurdle)
		while run.distance < stretch.bundle_x and not run.finished:
			run.step(1.0 / 60.0)
	assert_true(previous_gap <= 0.60, "The last pair is barely more than a jump apart")
	assert_eq(run.wood, WoodlandRun.WOOD_CAP)


func _hop_woodland_hurdle(run: WoodlandRun, hurdle: WoodlandRun.Hurdle) -> int:
	var takeoff: float = hurdle.x - run.speed() * WoodlandRun.TIME_TO_APEX
	var frames: int = 0
	while run.distance < takeoff and not run.finished:
		run.step(1.0 / 60.0)
		frames += 1
	run.jump()
	return frames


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


func test_a_basket_leads_a_branch_deflected_by_a_rock() -> void:
	var wave: FloodDebrisRound = _debris_near_rock()
	wave.steer(Vector2(95, 33))
	wave.advance(1.0 / 60.0)
	assert_gt(wave.basket.distance_to(wave.handle), 50.0, "The basket does not snap to the tether")
	for _step: int in 70:
		wave.advance(1.0 / 60.0)
	assert_eq(wave.caught, 1, "Leading into the deflected path catches the branch")
	assert_true(wave.branches.is_empty())


func test_the_uncaught_wave_washes_past_without_awarding_wood() -> void:
	var wave: FloodDebrisRound = _debris_near_rock()
	wave.steer(Vector2(102, 13))
	for _step: int in 300:
		wave.advance(1.0 / 60.0)
	assert_true(wave.branches.is_empty(), "An uncaught branch leaves the channel")
	assert_eq(wave.caught, 0)


func test_a_stationary_basket_cannot_catch_more_than_three_branches() -> void:
	for rng_seed: int in range(1, 7):
		var wave: FloodDebrisRound = _new_round(GatheringRound.FLOOD_DEBRIS, rng_seed).flood_debris
		var bands: Array[Vector2] = []
		for branch: FloodDebrisRound.Branch in wave.branches:
			var band: Vector2 = Vector2(branch.position.y, branch.position.y)
			for _step: int in 240:
				if branch.position.x > FloodDebrisRound.SIZE.x + 10.0:
					break
				branch.advance(1.0 / 60.0)
				band = Vector2(minf(band.x, branch.position.y), maxf(band.y, branch.position.y))
			bands.append(band)
		# The overlap of reachable Y ranges bounds the catch at any fixed X, even fractional ones.
		var radius: float = FloodDebrisRound.CATCH_RADIUS
		for band: Vector2 in bands:
			var basket_y: float = band.x - radius
			var reachable: int = 0
			for other: Vector2 in bands:
				if basket_y >= other.x - radius and basket_y <= other.y + radius:
					reachable += 1
			assert_true(reachable <= 3, "Seed %d: fixed basket can reach %d branches" % [
				rng_seed, reachable,
			])


func test_a_fast_surge_brings_branches_down_both_banks_at_once() -> void:
	for rng_seed: int in range(1, 7):
		var wave: FloodDebrisRound = _new_round(GatheringRound.FLOOD_DEBRIS, rng_seed).flood_debris
		for _step: int in 50:
			wave.advance(1.0 / 60.0)
		var up: bool = false
		var down: bool = false
		for branch: FloodDebrisRound.Branch in wave.branches:
			if branch.position.x >= 40.0:
				up = up or branch.position.y < 24.0
				down = down or branch.position.y > 40.0
		assert_true(up and down, "Seed %d: both banks are already in play" % rng_seed)


func test_the_surge_pushes_a_held_basket_downstream_and_sideways() -> void:
	var middle: FloodDebrisRound = _new_round(GatheringRound.FLOOD_DEBRIS, 7).flood_debris
	var bank: FloodDebrisRound = _new_round(GatheringRound.FLOOD_DEBRIS, 7).flood_debris
	middle.steer(Vector2(90, 32))
	bank.steer(Vector2(90, 13))
	middle.basket = middle.handle
	bank.basket = bank.handle
	for _step: int in 49:
		middle.advance(1.0 / 60.0)
		bank.advance(1.0 / 60.0)
	var before_surge: float = middle.basket.x
	for _step: int in 36:
		middle.advance(1.0 / 60.0)
		bank.advance(1.0 / 60.0)
	assert_gt(middle.basket.x, before_surge + 4.0, "A surge carries the held basket farther")
	assert_gt(middle.basket.x, bank.basket.x + 4.0, "The bank current pulls less strongly")
	assert_gt(absf(middle.basket.y - middle.handle.y), 2.5, "The surge also pushes sideways")


func test_chasing_one_branch_at_a_time_loses_wood_but_anticipating_still_works() -> void:
	assert_true(_chase_debris(12) <= 3, "Steering again only after each glance misses branches")
	assert_eq(_chase_debris(1), 5, "Reading and leading branches can still catch them all")


func _chase_debris(reaction_steps: int) -> int:
	var wave: FloodDebrisRound = _new_round(GatheringRound.FLOOD_DEBRIS, 7).flood_debris
	for step: int in 240:
		if wave.branches.is_empty():
			break
		if step % reaction_steps == 0:
			var lead: FloodDebrisRound.Branch = wave.branches[0]
			for branch: FloodDebrisRound.Branch in wave.branches:
				if branch.position.x > lead.position.x:
					lead = branch
			var interception: Vector2 = lead.position + lead.velocity * 0.22
			wave.steer(interception - Vector2(24, 0))
		wave.advance(1.0 / 60.0)
	return wave.caught


func _debris_near_rock() -> FloodDebrisRound:
	var wave: FloodDebrisRound = _new_round(GatheringRound.FLOOD_DEBRIS, 7).flood_debris
	var branch: FloodDebrisRound.Branch = FloodDebrisRound.Branch.new(
		75.0, Vector2(25, 36), 64.0, -PI * 0.5 - 0.94, 100.0)
	wave.branches.assign([branch])
	return wave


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
