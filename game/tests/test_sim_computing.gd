extends McpTestSuite

const TURN: StringName = &"how_shall_we_check_the_stack"
const OPENERS: Array[StringName] = [&"path_sorting_rack", &"path_tabulator"]
const INFORMATION_MILESTONES: Array[StringName] = [
	&"two_copies_agree", &"source_with_a_name", &"one_entry_two_room_books",
	&"correction_keeps_its_date", &"visitor_finds_it", &"copy_that_can_travel",
]
const MILESTONES: Array[StringName] = [
	&"one_check_twice", &"every_card_has_a_place", &"a_stack_we_know", &"the_count_has_footnotes",
	&"another_room_runs_it", &"the_correction_can_travel",
]
const COMMON_DAYS: Array[int] = [60, 108, 162, 216, 270, 324]


func suite_name() -> String:
	return "sim_computing"


func test_legacy_information_turn_needs_exactly_six_milestones_and_8640_ticks() -> void:
	var memories: Array[String] = []
	for opener: StringName in OPENERS:
		var sim: Simulation = SimFixture.new_sim(1, false)
		sim.world.tick = 120
		sim.advance_era(&"information")
		sim.world.achievements.assign(INFORMATION_MILESTONES)
		sim.world.resources.clear()
		var gate: EraSystem = EraSystem.new()
		sim.world.tick = sim.world.era_started_tick + 8639
		gate.step(sim)
		assert_true(SimFixture.pending_for(sim, TURN) == null, "One tick too early")
		sim.world.tick += 1
		for missing: StringName in INFORMATION_MILESTONES:
			sim.world.achievements.erase(missing)
			gate.step(sim)
			assert_true(SimFixture.pending_for(sim, TURN) == null, String(missing))
			sim.world.achievements.append(missing)
		assert_false(sim.world.has_flag(&"records_portable"))
		gate.step(sim)
		var turn: PendingDecision = SimFixture.pending_for(sim, TURN)
		assert_true(turn != null, "Legacy saves can turn without the story handoff flag")
		if turn == null:
			return
		assert_eq(sim.world.era, &"information", "The age does not turn until a reply")
		assert_true(sim.resolve_decision(turn.id, opener), String(opener))
		assert_eq(sim.world.era, &"computing")
		assert_eq(sim.world.era_started_tick, sim.world.tick)
		for candidate: StringName in OPENERS:
			assert_eq(sim.world.has_flag(candidate), candidate == opener)
		var entry: JournalEntry = sim.world.journal.back()
		assert_eq(entry.event_id, TURN)
		memories.append(entry.text)
	assert_ne(memories[0], memories[1], "The two tools leave different journal memories")


func test_both_common_answers_reach_the_finale_with_no_flags_stock_or_buildings() -> void:
	for answer: int in 2:
		var sim: Simulation = SimFixture.new_sim(1, false)
		sim.advance_era(&"computing")
		for index: int in MILESTONES.size():
			var event: EventDef = sim.content.get_event(_common_id(index))
			assert_true(event != null, String(MILESTONES[index]))
			if event == null:
				return
			sim.world.flags.clear()
			sim.world.resources.clear()
			sim.world.tick = sim.world.era_started_tick \
					+ COMMON_DAYS[index] * SimFixture.TICKS_PER_DAY
			if index > 0:
				var previous: StringName = MILESTONES[index - 1]
				sim.world.achievements.erase(previous)
				assert_false(_eligible(sim, event), "The preceding milestone is required")
				sim.world.achievements.append(previous)
			sim.world.tick -= 1
			assert_false(_eligible(sim, event), "One tick before the common road")
			sim.world.tick += 1
			assert_true(_eligible(sim, event), String(event.id))
			assert_eq(event.choices.size(), 2)
			if event.choices.size() != 2:
				return
			for choice: ChoiceDef in event.choices:
				assert_true(sim.choice_available(choice, null), String(choice.id))
			sim.fire_event(event, null)
			var pending: PendingDecision = SimFixture.pending_for(sim, event.id)
			assert_true(pending != null, String(event.id))
			if pending == null:
				return
			assert_true(sim.resolve_decision(pending.id, event.choices[answer].id))
			assert_true(sim.world.has_achievement(MILESTONES[index]))
			assert_false(_eligible(sim, event), "An earned milestone cannot be asked again")
			assert_true(sim.world.resources.is_empty())
			assert_true(sim.world.buildings.is_empty())
			assert_eq(sim.world.has_flag(&"checks_repeatable"), index == MILESTONES.size() - 1)
		assert_eq(sim.world.era, &"computing")
		assert_true(sim.content.next_era(sim.world.era_order) == null)


func test_an_open_check_waits_through_catch_up_past_the_next_common_day() -> void:
	var sim: Simulation = SimFixture.new_sim(1, false)
	sim.advance_era(&"computing")
	var id: StringName = _common_id(0)
	var event: EventDef = sim.content.get_event(id)
	assert_true(event != null)
	if event == null:
		return
	sim.world.tick = sim.world.era_started_tick + COMMON_DAYS[0] * SimFixture.TICKS_PER_DAY
	assert_true(_eligible(sim, event))
	sim.fire_event(event, null)
	var pending: PendingDecision = SimFixture.pending_for(sim, id)
	assert_true(pending != null)
	if pending == null:
		return
	var ticks: int = (COMMON_DAYS[1] - COMMON_DAYS[0] + 1) * SimFixture.TICKS_PER_DAY
	var now: float = SimFixture.START_UNIX + sim.config.seconds_per_tick() * ticks
	assert_eq(sim.advance_real_time(now).ticks_simulated, ticks)
	assert_eq(SimFixture.pending_for(sim, id), pending)
	assert_true(SimFixture.pending_for(sim, _common_id(1)) == null)
	assert_true(sim.resolve_decision(pending.id, event.choices[0].id))
	assert_true(sim.world.has_achievement(MILESTONES[0]))


func _common_id(index: int) -> StringName:
	return StringName("computing_%s_common" % MILESTONES[index])


func _eligible(sim: Simulation, event: EventDef) -> bool:
	return SimCondition.all_met(event.requires, sim.world, sim.config, null)
