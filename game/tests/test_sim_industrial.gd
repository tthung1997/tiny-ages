extends McpTestSuite

const TURN: StringName = &"what_shall_it_turn"
const ENLIGHTENMENT: Array[StringName] = [
	&"two_reports", &"rule_that_agrees", &"method_in_other_hands", &"a_fair_trial",
	&"correction_in_the_open", &"pattern_that_travels",
]
const MILESTONES: Array[StringName] = [
	&"first_spin", &"part_from_another_bench", &"room_at_the_bench", &"batch_to_compare",
	&"crate_that_finds_its_way", &"power_beyond_the_bench",
]
const EARLY_DAYS: Array[int] = [24, 72, 126, 180, 234, 288]
const COMMON_DAYS: Array[int] = [60, 108, 162, 216, 270, 324]
const PATHS: Array[StringName] = [&"path_turn_patterns", &"path_turn_fittings"]


func suite_name() -> String:
	return "sim_industrial"


func test_either_answer_turns_on_the_exact_gate_without_the_story_flag() -> void:
	for answer: StringName in PATHS:
		var sim: Simulation = SimFixture.new_sim()
		sim.advance_era(&"enlightenment")
		var gate: EraSystem = EraSystem.new()
		sim.world.tick = sim.world.era_started_tick + 8640
		sim.world.achievements.append_array(ENLIGHTENMENT.slice(0, -1))
		gate.step(sim)
		assert_true(SimFixture.pending_for(sim, TURN) == null, "All six are needed")
		sim.world.achievements.append(ENLIGHTENMENT.back())
		sim.world.tick -= 1
		gate.step(sim)
		assert_true(SimFixture.pending_for(sim, TURN) == null, "Five real days are needed")
		sim.world.tick += 1
		gate.step(sim)
		var decision: PendingDecision = SimFixture.pending_for(sim, TURN)
		assert_true(decision != null)
		if decision == null:
			continue
		assert_false(sim.world.has_flag(&"methods_shared"))
		assert_eq(sim.world.era, &"enlightenment")
		assert_true(sim.resolve_decision(decision.id, answer))
		assert_eq(sim.world.era, &"industrial")
		assert_eq(sim.world.era_started_tick, sim.world.tick)
		for path: StringName in PATHS:
			assert_eq(sim.world.has_flag(path), path == answer)


func test_common_roads_need_no_optional_content_and_wait_through_time_away() -> void:
	var sim: Simulation = SimFixture.new_sim()
	sim.advance_era(&"industrial")
	for i: int in MILESTONES.size():
		var event: EventDef = _road(sim, i, &"common")
		sim.world.tick = sim.world.era_started_tick + COMMON_DAYS[i] * SimFixture.TICKS_PER_DAY - 1
		assert_false(SimCondition.all_met(event.requires, sim.world, sim.config, null))
		sim.world.tick += 1
		assert_true(SimCondition.all_met(event.requires, sim.world, sim.config, null))
		sim.fire_event(event, null)
		if i == 0:
			sim.advance_real_time(
				SimFixture.START_UNIX + sim.config.seconds_per_tick() * SimFixture.TICKS_PER_DAY
			)
		var decision: PendingDecision = SimFixture.pending_for(sim, event.id)
		assert_true(decision != null, String(event.id))
		if decision == null:
			return
		assert_true(sim.resolve_decision(decision.id, event.choices[0].id))
		assert_true(sim.world.has_achievement(MILESTONES[i]))
		assert_eq(sim.world.has_flag(&"power_shared"), i == MILESTONES.size() - 1)
	assert_true(sim.world.buildings.is_empty())
	assert_false(WorldLayout.crossing_open(sim.world))
	assert_eq(sim.content.next_era(sim.world.era_order).id, &"electrical")


func test_every_road_has_two_valid_ways_to_earn_its_milestone() -> void:
	var early_flags: Array[Array] = [
		PATHS, [&"ask_neighbours"], [&"guild_ribbon"], [&"repeat_here"], [&"path_patterns"],
		[&"path_circuit"],
	]
	for i: int in MILESTONES.size():
		var flags: Array[StringName] = [&"common"]
		flags.append_array(early_flags[i])
		for flag: StringName in flags:
			for answer: int in 2:
				var sim: Simulation = SimFixture.new_sim()
				sim.advance_era(&"industrial")
				var event: EventDef = _road(sim, i, flag)
				var is_common: bool = flag == &"common"
				var day: int = COMMON_DAYS[i] if is_common else EARLY_DAYS[i]
				sim.world.tick = sim.world.era_started_tick + day * SimFixture.TICKS_PER_DAY
				if not is_common:
					sim.world.flags[flag] = true
				if i > 0:
					assert_false(SimCondition.all_met(event.requires, sim.world, sim.config, null))
				sim.world.achievements.append_array(MILESTONES.slice(0, i))
				if not is_common:
					sim.world.flags.erase(flag)
					assert_false(SimCondition.all_met(event.requires, sim.world, sim.config, null))
					sim.world.flags[flag] = true
				assert_true(SimCondition.all_met(event.requires, sim.world, sim.config, null))
				sim.fire_event(event, null)
				var decision: PendingDecision = SimFixture.pending_for(sim, event.id)
				assert_true(decision != null)
				if decision == null:
					continue
				assert_true(sim.resolve_decision(decision.id, event.choices[answer].id))
				assert_true(sim.world.has_achievement(MILESTONES[i]))
				assert_eq(sim.world.has_flag(&"power_shared"), i == MILESTONES.size() - 1)


func _road(sim: Simulation, index: int, suffix: StringName) -> EventDef:
	return sim.content.get_event(StringName("industrial_%s_%s" % [MILESTONES[index], suffix]))
