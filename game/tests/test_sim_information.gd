extends McpTestSuite

const TURN: StringName = &"where_shall_the_books_open"
const COMMUNICATIONS_MILESTONES: Array[StringName] = [
	&"first_reply", &"reply_means_received", &"line_labels_match", &"message_set_right",
	&"visitors_try_the_line", &"record_others_can_read",
]
const PATHS: Array[StringName] = [&"path_compare_copies", &"path_index_books"]
const MILESTONES: Array[StringName] = [
	&"two_copies_agree", &"source_with_a_name", &"one_entry_two_room_books",
	&"correction_keeps_its_date", &"visitor_finds_it", &"copy_that_can_travel",
]
const EARLY_DAYS: Array[int] = [24, 72, 126, 180, 234, 288]
const EQUIPMENT: Array[StringName] = [&"path_call_bell", &"path_speaking_line"]
const COMMON_DAYS: Array[int] = [60, 108, 162, 216, 270, 324]


func suite_name() -> String:
	return "sim_information"


func test_both_openers_turn_a_legacy_communications_world_at_the_exact_gate() -> void:
	var journal_lines: Array[String] = []
	for path: StringName in PATHS:
		var sim: Simulation = SimFixture.new_sim(1, false)
		sim.world.tick = 120
		sim.advance_era(&"communications")
		sim.world.achievements.assign(COMMUNICATIONS_MILESTONES)
		sim.world.resources.clear()
		sim.world.tick = sim.world.era_started_tick + 8640
		var gate: EraSystem = EraSystem.new()
		for missing: StringName in COMMUNICATIONS_MILESTONES:
			sim.world.achievements.erase(missing)
			gate.step(sim)
			assert_true(SimFixture.pending_for(sim, TURN) == null, String(missing))
			sim.world.achievements.append(missing)
		sim.world.tick -= 1
		gate.step(sim)
		assert_true(SimFixture.pending_for(sim, TURN) == null, "One tick too early")
		sim.world.tick += 1
		gate.step(sim)
		var turn: PendingDecision = SimFixture.pending_for(sim, TURN)
		assert_true(turn != null, "Every milestone, without records_shared or buildings")
		if turn == null:
			return
		assert_eq(sim.world.era, &"communications")
		assert_true(sim.world.flags.is_empty())
		assert_true(sim.resolve_decision(turn.id, path))
		assert_eq(sim.world.era, &"information")
		assert_eq(sim.world.era_order, 11)
		assert_eq(sim.world.era_started_tick, sim.world.tick)
		for candidate: StringName in PATHS:
			assert_eq(sim.world.has_flag(candidate), candidate == path)
		var entry: JournalEntry = sim.world.journal.back()
		assert_eq(entry.event_id, TURN)
		journal_lines.append(entry.text)
	assert_ne(journal_lines[0], journal_lines[1], "The two ways in leave distinct memories")


func test_both_free_answers_on_each_common_road_leave_the_same_computing_handoff() -> void:
	for answer: int in 2:
		var sim: Simulation = SimFixture.new_sim(1, false)
		sim.advance_era(&"information")
		for index: int in MILESTONES.size():
			var event: EventDef = sim.content.get_event(_road_id(index))
			assert_true(event != null, String(MILESTONES[index]))
			if event == null:
				return
			sim.world.flags.clear()
			sim.world.resources.clear()
			sim.world.tick = sim.world.era_started_tick + COMMON_DAYS[index] \
					* SimFixture.TICKS_PER_DAY
			if index > 0:
				var previous: StringName = MILESTONES[index - 1]
				sim.world.achievements.erase(previous)
				assert_false(_eligible(sim, event), "The previous milestone is required")
				sim.world.achievements.append(previous)
			sim.world.tick -= 1
			assert_false(_eligible(sim, event), "One tick too early")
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
			assert_eq(sim.world.has_flag(&"records_portable"), index == MILESTONES.size() - 1)
		assert_true(sim.world.buildings.is_empty())
		assert_eq(sim.world.era, &"information")
		var successor: EraDef = sim.content.next_era(sim.world.era_order)
		assert_true(successor != null and successor.id == &"computing")


func test_each_equipment_road_offers_two_free_early_answers_and_the_same_handoff() -> void:
	for answer: int in 2:
		var sim: Simulation = SimFixture.new_sim(1, false)
		sim.advance_era(&"information")
		for index: int in MILESTONES.size():
			var path: StringName = EQUIPMENT[index % 2]
			var other_path: StringName = EQUIPMENT[1 - index % 2]
			var event: EventDef = sim.content.get_event(_road_id(index, path))
			var common: EventDef = sim.content.get_event(_road_id(index))
			assert_true(event != null and common != null, String(MILESTONES[index]))
			if event == null or common == null:
				return
			sim.world.flags.clear()
			sim.world.resources.clear()
			sim.world.tick = sim.world.era_started_tick + EARLY_DAYS[index] \
					* SimFixture.TICKS_PER_DAY
			assert_false(_eligible(sim, event), "Without prior equipment")
			for opener: StringName in PATHS:
				sim.world.flags[opener] = true
			sim.world.flags[&"records_shared"] = true
			sim.world.flags[other_path] = true
			assert_false(_eligible(sim, event), "Other story flags cannot open the early road")
			sim.world.flags.clear()
			sim.world.flags[path] = true
			sim.world.tick -= 1
			assert_false(_eligible(sim, event), "One tick before the early road")
			sim.world.tick += 1
			assert_true(_eligible(sim, event), String(event.id))
			assert_false(_eligible(sim, common), "Equipment does not speed the common road")
			assert_eq(event.choices.size(), 2)
			if event.choices.size() != 2:
				return
			sim.fire_event(event, null)
			var pending: PendingDecision = SimFixture.pending_for(sim, event.id)
			assert_true(pending != null, String(event.id))
			if pending == null:
				return
			assert_true(sim.resolve_decision(pending.id, event.choices[answer].id))
			assert_true(sim.world.has_achievement(MILESTONES[index]))
			assert_true(sim.world.resources.is_empty())
			assert_eq(sim.world.has_flag(&"records_portable"), index == MILESTONES.size() - 1)
			sim.world.tick = sim.world.era_started_tick + COMMON_DAYS[index] \
					* SimFixture.TICKS_PER_DAY
			assert_false(_eligible(sim, common), "The early answer completes the same milestone")
		assert_eq(sim.world.era, &"information")


func test_the_first_fork_waits_while_away_even_past_the_next_fork_day() -> void:
	var sim: Simulation = SimFixture.new_sim(1, false)
	sim.advance_era(&"information")
	var id: StringName = _road_id(0)
	sim.world.tick = sim.world.era_started_tick + COMMON_DAYS[0] * SimFixture.TICKS_PER_DAY
	var event: EventDef = sim.content.get_event(id)
	assert_true(_eligible(sim, event), "The first fork is eligible at its common day")
	sim.fire_event(event, null)
	var pending: PendingDecision = SimFixture.pending_for(sim, id)
	assert_true(pending != null, "The first fork opens")
	if pending == null:
		return
	var ticks_away: int = (COMMON_DAYS[1] - COMMON_DAYS[0] + 1) * SimFixture.TICKS_PER_DAY
	var report: CatchUpReport = sim.advance_real_time(
		SimFixture.START_UNIX + sim.config.seconds_per_tick() * ticks_away
	)
	assert_eq(report.ticks_simulated, ticks_away)
	assert_eq(SimFixture.pending_for(sim, id), pending, "The same fork is still waiting")
	assert_false(sim.world.has_achievement(MILESTONES[0]))
	assert_true(SimFixture.pending_for(sim, _road_id(1)) == null, "No automatic progression")
	assert_true(sim.resolve_decision(pending.id, event.choices[1].id), "The reply is still open")
	assert_true(sim.world.has_achievement(MILESTONES[0]))


func _road_id(index: int, suffix: StringName = &"common") -> StringName:
	return StringName("information_%s_%s" % [MILESTONES[index], suffix])


func _eligible(sim: Simulation, event: EventDef) -> bool:
	return SimCondition.all_met(event.requires, sim.world, sim.config, null)
