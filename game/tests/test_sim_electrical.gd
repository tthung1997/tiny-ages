extends McpTestSuite

const TURN: StringName = &"where_shall_the_first_lamp_go"
const INDUSTRIAL: Array[StringName] = [
	&"first_spin", &"part_from_another_bench", &"room_at_the_bench", &"batch_to_compare",
	&"crate_that_finds_its_way", &"power_beyond_the_bench",
]
const MILESTONES: Array[StringName] = [
	&"first_steady_lamp", &"fitting_that_matches", &"one_room_many_hands", &"beyond_engine_wall",
	&"light_in_another_room", &"connection_others_can_use",
]
const EARLY_DAYS: Array[int] = [24, 72, 126, 180, 234, 288]
const COMMON_DAYS: Array[int] = [60, 108, 162, 216, 270, 324]
const PATHS: Array[StringName] = [&"path_light_reading", &"path_light_workbench"]
const LINE_FLAGS: Array[StringName] = [&"line_through_wall", &"line_under_eaves"]


func suite_name() -> String:
	return "sim_electrical"


func test_either_lamp_turns_a_legacy_save_at_the_exact_gate() -> void:
	var answer_lines: Array[String] = []
	for answer: StringName in PATHS:
		var sim: Simulation = SimFixture.new_sim(1, false)
		sim.advance_era(&"industrial")
		var gate: EraSystem = EraSystem.new()
		sim.world.achievements.append_array(INDUSTRIAL)
		sim.world.tick = sim.world.era_started_tick + 8640
		for achievement: StringName in INDUSTRIAL:
			sim.world.achievements.erase(achievement)
			gate.step(sim)
			assert_true(SimFixture.pending_for(sim, TURN) == null, String(achievement))
			sim.world.achievements.append(achievement)
		sim.world.tick -= 1
		gate.step(sim)
		assert_true(SimFixture.pending_for(sim, TURN) == null)
		sim.world.tick += 1
		gate.step(sim)
		var decision: PendingDecision = SimFixture.pending_for(sim, TURN)
		assert_true(decision != null)
		if decision == null:
			return
		assert_true(sim.world.flags.is_empty(), "No story, building, or handoff flag is needed")
		assert_eq(sim.world.era, &"industrial")
		var room_before: int = sim.world.room()
		assert_true(sim.resolve_decision(decision.id, answer))
		assert_eq(sim.world.era, &"electrical")
		assert_eq(sim.world.era_order, 9)
		assert_eq(sim.world.era_started_tick, sim.world.tick)
		assert_eq(sim.world.room(), room_before)
		for path: StringName in PATHS:
			assert_eq(sim.world.has_flag(path), path == answer)
		var entry: JournalEntry = sim.world.journal.back()
		assert_eq(entry.event_id, TURN)
		assert_false(entry.text.is_empty())
		answer_lines.append(entry.text)
	assert_false(answer_lines[0] == answer_lines[1], "The two turns remember different choices")


func test_common_roads_work_without_earlier_choices_and_wait_through_time_away() -> void:
	var sim: Simulation = SimFixture.new_sim(1, false)
	sim.advance_era(&"electrical")
	for i: int in MILESTONES.size():
		var event: EventDef = _road(sim, i, &"common")
		assert_true(event != null, String(MILESTONES[i]))
		if event == null:
			return
		sim.world.tick = sim.world.era_started_tick + COMMON_DAYS[i] * SimFixture.TICKS_PER_DAY
		assert_true(_eligible(sim, event), String(event.id))
		sim.fire_event(event, null)
		if i == 0:
			var report: CatchUpReport = sim.advance_real_time(
				SimFixture.START_UNIX + sim.config.seconds_per_tick() * SimFixture.TICKS_PER_DAY
			)
			assert_eq(report.ticks_simulated, SimFixture.TICKS_PER_DAY)
		var decision: PendingDecision = SimFixture.pending_for(sim, event.id)
		assert_true(decision != null, String(event.id))
		if decision == null:
			return
		assert_true(sim.resolve_decision(decision.id, event.choices[0].id))
		assert_true(sim.world.has_achievement(MILESTONES[i]))
		assert_false(_eligible(sim, event), "A milestone is earned only once")
	assert_true(sim.world.buildings.is_empty())
	assert_true(sim.world.has_flag(&"connection_shared"))
	assert_eq(sim.content.next_era(sim.world.era_order).id, &"communications")


func test_both_answers_on_every_road_earn_the_milestone_without_spending() -> void:
	var early_flags: Array[Array] = [
		PATHS, [&"ask_neighbours"], [&"guild_ribbon"], [&"repeat_here"], [&"path_light_reading"],
		[&"path_circuit"],
	]
	for i: int in MILESTONES.size():
		var roads: Array[StringName] = [&"common"]
		roads.append_array(early_flags[i])
		for road: StringName in roads:
			for answer: int in 2:
				var sim: Simulation = SimFixture.new_sim(1, false)
				sim.advance_era(&"electrical")
				var event: EventDef = _road(sim, i, road)
				assert_true(event != null, "%s %s" % [MILESTONES[i], road])
				if event == null:
					continue
				var common: bool = road == &"common"
				var day: int = COMMON_DAYS[i] if common else EARLY_DAYS[i]
				sim.world.tick = sim.world.era_started_tick + day * SimFixture.TICKS_PER_DAY
				if not common:
					sim.world.flags[road] = true
				if i > 0:
					assert_false(_eligible(sim, event), "The previous milestone is required")
					sim.world.achievements.append(MILESTONES[i - 1])
				if not common:
					sim.world.flags.erase(road)
					assert_false(_eligible(sim, event), "An early road requires its own flag")
					sim.world.flags[road] = true
				sim.world.tick -= 1
				assert_false(_eligible(sim, event), "A road cannot open before its day")
				sim.world.tick += 1
				assert_true(_eligible(sim, event), String(event.id))
				sim.world.resources.clear()
				assert_eq(event.choices.size(), 2)
				sim.fire_event(event, null)
				var decision: PendingDecision = SimFixture.pending_for(sim, event.id)
				if decision == null or event.choices.size() != 2:
					assert_true(decision != null)
					continue
				assert_true(sim.resolve_decision(decision.id, event.choices[answer].id))
				assert_true(sim.world.has_achievement(MILESTONES[i]))
				assert_true(sim.world.resources.is_empty())
				for route: int in LINE_FLAGS.size():
					assert_eq(sim.world.has_flag(LINE_FLAGS[route]), i == 3 and route == answer)
				assert_eq(sim.world.has_flag(&"connection_shared"), i == MILESTONES.size() - 1)


func test_optional_room_story_is_remembered_by_the_answer_given() -> void:
	var sim: Simulation = SimFixture.new_sim(1, false)
	sim.advance_era(&"electrical")
	sim.world.tick = sim.world.era_started_tick + 200 * SimFixture.TICKS_PER_DAY
	var story: EventDef = sim.content.get_event(&"electrical_the_evening_table")
	var memory: EventDef = sim.content.get_event(&"electrical_remembered_evening_scrapbook")
	var other_memory: EventDef = sim.content.get_event(&"electrical_remembered_evening_puzzle")
	assert_true(story != null and memory != null and other_memory != null)
	if story == null or memory == null or other_memory == null:
		return
	assert_false(_eligible(sim, story))
	sim.world.achievements.append(&"one_room_many_hands")
	assert_true(_eligible(sim, story))
	assert_false(_eligible(sim, memory))
	sim.fire_event(story, null)
	var decision: PendingDecision = SimFixture.pending_for(sim, story.id)
	assert_true(decision != null)
	if decision == null:
		return
	assert_true(sim.resolve_decision(decision.id, &"evening_scrapbook"))
	assert_true(_eligible(sim, memory))
	assert_false(_eligible(sim, other_memory))
	sim.fire_event(memory, null)
	var entry: JournalEntry = sim.world.journal.back()
	assert_eq(entry.event_id, memory.id)


func _road(sim: Simulation, index: int, suffix: StringName) -> EventDef:
	return sim.content.get_event(StringName("electrical_%s_%s" % [MILESTONES[index], suffix]))


func _eligible(sim: Simulation, event: EventDef) -> bool:
	return SimCondition.all_met(event.requires, sim.world, sim.config, null)
