extends McpTestSuite

const TURN: StringName = &"what_shall_the_line_carry"
const ELECTRICAL: Array[StringName] = [
	&"first_steady_lamp", &"fitting_that_matches", &"one_room_many_hands", &"beyond_engine_wall",
	&"light_in_another_room", &"connection_others_can_use",
]
const PATHS: Array[StringName] = [&"path_call_bell", &"path_speaking_line"]
const MILESTONES: Array[StringName] = [
	&"first_reply", &"reply_means_received", &"line_labels_match", &"message_set_right",
	&"visitors_try_the_line", &"record_others_can_read",
]
const EARLY_DAYS: Array[int] = [24, 72, 126, 180, 234, 288]
const COMMON_DAYS: Array[int] = [60, 108, 162, 216, 270, 324]


func suite_name() -> String:
	return "sim_communications"


func test_both_openers_turn_a_legacy_electrical_world_at_the_exact_gate() -> void:
	var journal_lines: Array[String] = []
	for path: StringName in PATHS:
		var sim: Simulation = SimFixture.new_sim(1, false)
		sim.advance_era(&"electrical")
		sim.world.achievements.assign(ELECTRICAL)
		sim.world.tick = sim.world.era_started_tick + 8640
		var gate: EraSystem = EraSystem.new()
		for missing: StringName in ELECTRICAL:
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
		assert_true(turn != null, "Every milestone, without connection_shared or buildings")
		if turn == null:
			return
		assert_eq(sim.world.era, &"electrical")
		assert_true(sim.world.flags.is_empty())
		assert_true(sim.resolve_decision(turn.id, path))
		assert_eq(sim.world.era, &"communications")
		assert_eq(sim.world.era_started_tick, sim.world.tick)
		for candidate: StringName in PATHS:
			assert_eq(sim.world.has_flag(candidate), candidate == path)
		var entry: JournalEntry = sim.world.journal.back()
		assert_eq(entry.event_id, TURN)
		journal_lines.append(entry.text)
	assert_ne(journal_lines[0], journal_lines[1], "The two fittings leave distinct memories")


func test_every_common_road_is_free_and_the_finale_sets_up_information() -> void:
	for answer: int in 2:
		var sim: Simulation = SimFixture.new_sim(1, false)
		sim.advance_era(&"communications")
		for i: int in MILESTONES.size():
			var event: EventDef = _road(sim, i, &"common")
			assert_true(event != null, String(MILESTONES[i]))
			if event == null:
				return
			sim.world.flags.clear()
			sim.world.resources.clear()
			_set_day(sim, COMMON_DAYS[i])
			if i > 0:
				sim.world.achievements.erase(MILESTONES[i - 1])
				assert_false(_eligible(sim, event), "The previous milestone is required")
				sim.world.achievements.append(MILESTONES[i - 1])
			sim.world.tick -= 1
			assert_false(_eligible(sim, event), "One tick too early")
			sim.world.tick += 1
			assert_true(_eligible(sim, event), String(event.id))
			assert_true(_answer(sim, event, answer), String(event.id))
			assert_true(sim.world.has_achievement(MILESTONES[i]))
			assert_false(_eligible(sim, event), "An earned milestone cannot be asked again")
			assert_true(sim.world.resources.is_empty())
			assert_eq(sim.world.has_flag(&"records_shared"), i == MILESTONES.size() - 1)
		assert_true(sim.world.buildings.is_empty())
		assert_false(WorldLayout.crossing_open(sim.world))
		assert_eq(sim.world.era, &"communications")
		var successor: EraDef = sim.content.next_era(sim.world.era_order)
		assert_true(successor != null and successor.id == &"information")


func test_route_specific_reply_stays_open_past_the_common_route_while_away() -> void:
	for path: StringName in PATHS:
		var sim: Simulation = SimFixture.new_sim(1, false)
		sim.advance_era(&"communications")
		_set_day(sim, EARLY_DAYS[0])
		var event: EventDef = _road(sim, 0, path)
		assert_true(event != null, String(path))
		if event == null:
			return
		assert_false(_eligible(sim, event), "An early road needs its own opening choice")
		sim.world.flags[path] = true
		assert_true(_eligible(sim, event))
		assert_false(_eligible(sim, _road(sim, 0, &"common")))
		sim.fire_event(event, null)
		_set_day(sim, COMMON_DAYS[0])
		var report: CatchUpReport = sim.advance_real_time(
			SimFixture.START_UNIX + sim.config.seconds_per_tick() * SimFixture.TICKS_PER_DAY
		)
		assert_eq(report.ticks_simulated, SimFixture.TICKS_PER_DAY)
		var pending: PendingDecision = SimFixture.pending_for(sim, event.id)
		assert_true(pending != null, "The early decision does not expire")
		if pending == null:
			return
		assert_true(sim.resolve_decision(pending.id, event.choices[1].id))
		assert_false(_eligible(sim, _road(sim, 0, &"common")))


func test_early_roads_have_two_free_answers_and_keep_the_same_handoff() -> void:
	for i: int in MILESTONES.size():
		var paths: Array[StringName] = []
		if i == 0:
			paths.assign(PATHS)
		else:
			paths.append(PATHS[0 if i % 2 == 1 else 1])
		for path: StringName in paths:
			for answer: int in 2:
				var sim: Simulation = SimFixture.new_sim(1, false)
				sim.advance_era(&"communications")
				sim.world.flags[path] = true
				if i > 0:
					sim.world.achievements.append(MILESTONES[i - 1])
				_set_day(sim, EARLY_DAYS[i])
				sim.world.resources.clear()
				var event: EventDef = _road(sim, i, path)
				assert_true(event != null, "%s %s" % [MILESTONES[i], path])
				if event == null:
					continue
				assert_true(_eligible(sim, event))
				assert_true(_answer(sim, event, answer))
				assert_true(sim.world.has_achievement(MILESTONES[i]))
				assert_true(sim.world.resources.is_empty())
				assert_eq(sim.world.has_flag(&"records_shared"), i == MILESTONES.size() - 1)


func _road(sim: Simulation, index: int, suffix: StringName) -> EventDef:
	return sim.content.get_event(StringName("communications_%s_%s" % [MILESTONES[index], suffix]))


func _eligible(sim: Simulation, event: EventDef) -> bool:
	return SimCondition.all_met(event.requires, sim.world, sim.config, null)


func _set_day(sim: Simulation, day: int) -> void:
	sim.world.tick = sim.world.era_started_tick + day * SimFixture.TICKS_PER_DAY


func _answer(sim: Simulation, event: EventDef, index: int) -> bool:
	assert_eq(event.choices.size(), 2)
	sim.fire_event(event, null)
	var pending: PendingDecision = SimFixture.pending_for(sim, event.id)
	return pending != null and index < event.choices.size() \
			and sim.resolve_decision(pending.id, event.choices[index].id)
