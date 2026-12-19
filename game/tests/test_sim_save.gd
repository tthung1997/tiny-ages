extends McpTestSuite
## Saving and loading a world loses nothing, and the loaded world carries on identically.

const SAVE_PATH: String = "user://test_world_save.tres"


func suite_name() -> String:
	return "sim_save"


func teardown() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


func test_awkward_fractions_survive_a_save_exactly() -> void:
	var sim: Simulation = SimFixture.new_sim()
	for step: int in 80:
		sim.world.add_resource_fraction(&"wood", 0.06)
		sim.world.add_resource_fraction(&"food", 1.0 / 24.0 * 7.0)
		assert_eq(SaveStore.save_world(sim.world, SAVE_PATH), OK)
		var loaded: WorldState = SaveStore.load_world(SAVE_PATH)
		assert_eq(loaded.resource_fraction, sim.world.resource_fraction, "Step %d" % step)
		if loaded.resource_fraction != sim.world.resource_fraction:
			return


func test_a_saved_world_loads_back_the_same() -> void:
	var sim: Simulation = _lived_in_sim()
	assert_eq(SaveStore.save_world(sim.world, SAVE_PATH), OK)
	var loaded: WorldState = SaveStore.load_world(SAVE_PATH)
	assert_true(loaded != null)
	assert_eq(SimFixture.snapshot(loaded), SimFixture.snapshot(sim.world))


func test_a_loaded_world_continues_exactly_like_the_original() -> void:
	var sim: Simulation = _lived_in_sim()
	SaveStore.save_world(sim.world, SAVE_PATH)
	var resumed: Simulation = Simulation.new(
		SaveStore.load_world(SAVE_PATH), sim.config, sim.content
	)
	sim.advance_ticks(SimFixture.TICKS_PER_DAY * 10)
	resumed.advance_ticks(SimFixture.TICKS_PER_DAY * 10)
	assert_eq(SimFixture.snapshot(resumed.world), SimFixture.snapshot(sim.world))


func test_building_upkeep_keeps_its_schedule_across_save_and_catch_up() -> void:
	var sim: Simulation = SimFixture.new_sim()
	var hut: BuildingState = BuildingState.new()
	hut.def_id = &"hut"
	sim.world.buildings.append(hut)
	sim.complete_building(hut)
	var interval: int = sim.config.building_upkeep_days * sim.config.ticks_per_day
	var wood: int = sim.config.comfortable_stock + 5
	sim.world.resources[&"wood"] = wood
	sim.advance_ticks(interval + 1)
	assert_eq(sim.world.resource_amount(&"wood"), wood - 1)
	assert_eq(SaveStore.save_world(sim.world, SAVE_PATH), OK)
	var resumed: Simulation = Simulation.new(
		SaveStore.load_world(SAVE_PATH), sim.config, sim.content
	)
	var seconds: float = sim.config.seconds_per_tick()
	resumed.advance_real_time(SimFixture.START_UNIX + (interval - 2) * seconds)
	assert_eq(resumed.world.resource_amount(&"wood"), wood - 1, "No payment due yet")
	resumed.advance_real_time(SimFixture.START_UNIX + (interval - 1) * seconds)
	sim.advance_ticks(interval - 1)
	assert_eq(sim.world.resource_amount(&"wood"), wood - 2, "Another round of upkeep")
	assert_eq(SimFixture.snapshot(resumed.world), SimFixture.snapshot(sim.world))


func test_missing_save_loads_as_null() -> void:
	assert_true(SaveStore.load_world("user://no_such_save.tres") == null)
	assert_false(SaveStore.exists("user://no_such_save.tres"))


func test_gathering_rewards_have_separate_cooldowns_that_survive_going_away() -> void:
	var sim: Simulation = SimFixture.new_sim()
	var food: int = sim.world.resource_amount(&"food")
	var wood: int = sim.world.resource_amount(&"wood")
	var payout: int = sim.config.fishing_food_reward
	sim.world.pending_food_game = &"food"
	assert_eq(sim.reward_gathering(&"wood", 0), 0)
	assert_true(sim.gathering_available(&"wood"), "An empty round does not start a cooldown")
	assert_eq(sim.reward_gathering(&"wood", 5), 5)
	assert_eq(sim.world.pending_food_game, &"food", "A wood round does not change the food offer")
	assert_eq(sim.world.resource_amount(&"wood"), wood + 5)
	assert_eq(sim.world.resource_amount(&"food"), food)
	assert_eq(sim.reward_gathering(&"wood", 8), 0)
	assert_true(sim.gathering_available(&"food"))
	assert_eq(sim.reward_gathering(&"food", payout), payout)
	assert_eq(sim.world.pending_food_game, &"", "Finishing a food round clears the offer")
	assert_eq(SaveStore.save_world(sim.world, SAVE_PATH), OK)
	var resumed: Simulation = Simulation.new(
		SaveStore.load_world(SAVE_PATH), sim.config, sim.content
	)
	assert_false(resumed.gathering_available(&"wood"))
	assert_false(resumed.gathering_available(&"food"))
	var duration: int = sim.config.gathering_cooldown_days * sim.config.ticks_per_day
	var last_tick: float = SimFixture.START_UNIX + (duration - 1) * sim.config.seconds_per_tick()
	resumed.advance_real_time(last_tick)
	assert_eq(resumed.reward_gathering(&"wood", 3), 0)
	resumed.advance_real_time(last_tick + sim.config.seconds_per_tick())
	assert_eq(resumed.reward_gathering(&"wood", 3), 3)
	assert_true(resumed.gathering_available(&"food"))


func test_gathering_costs_use_the_other_stock_and_fail_when_unaffordable() -> void:
	var sim: Simulation = SimFixture.new_sim()
	sim.world.resources[&"food"] = 3
	sim.world.resources[&"wood"] = 4
	assert_true(sim.pay_gathering_cost(&"wood"))
	assert_eq(sim.world.resource_amount(&"food"), 1)
	assert_eq(sim.world.resource_amount(&"wood"), 4)
	assert_false(sim.pay_gathering_cost(&"wood"))
	assert_true(sim.pay_gathering_cost(&"food"))
	assert_eq(sim.world.resource_amount(&"wood"), 2)
	assert_eq(sim.world.resource_amount(&"food"), 1)
	sim.start_gathering_cooldown(&"food")
	assert_false(sim.pay_gathering_cost(&"food"))
	assert_eq(sim.world.resource_amount(&"wood"), 2, "Cooldown blocks payment as well as play")
	assert_eq(SaveStore.save_world(sim.world, SAVE_PATH), OK)
	var resumed: Simulation = Simulation.new(
		SaveStore.load_world(SAVE_PATH), sim.config, sim.content
	)
	assert_false(resumed.can_start_gathering(&"food"))
	assert_eq(resumed.world.resource_amount(&"wood"), 2)
	assert_true(resumed.gathering_available(&"wood"))


func test_spear_toss_works_in_a_foraging_save_and_shares_the_fishing_cooldown() -> void:
	var sim: Simulation = SimFixture.new_sim()
	sim.world.flags[&"path_foraging"] = true
	sim.world.resources[&"wood"] = sim.config.gathering_entry_cost - 1
	assert_eq(SaveStore.save_world(sim.world, SAVE_PATH), OK)
	sim = Simulation.new(SaveStore.load_world(SAVE_PATH), sim.config, sim.content)
	assert_false(sim.pay_gathering_cost(&"hunt"))
	sim.world.resources[&"wood"] = 6
	var food: int = sim.world.resource_amount(&"food")
	var reward: int = sim.config.hunting_food_reward
	assert_true(sim.pay_gathering_cost(&"hunt"))
	assert_eq(sim.world.resource_amount(&"wood"), 6 - sim.config.gathering_entry_cost)
	assert_eq(sim.reward_gathering(&"hunt", reward), reward)
	assert_eq(sim.world.resource_amount(&"food"), food + reward)
	assert_eq(sim.reward_gathering(&"food", 4), 0, "Cannot claim both food bonuses")
	assert_eq(SaveStore.save_world(sim.world, SAVE_PATH), OK)
	var resumed: Simulation = Simulation.new(
		SaveStore.load_world(SAVE_PATH), sim.config, sim.content
	)
	assert_false(resumed.can_start_gathering(&"hunt"))
	assert_false(resumed.can_start_gathering(&"food"))
	assert_true(resumed.can_start_gathering(&"wood"))
	resumed.world.tick += sim.config.gathering_cooldown_days * sim.config.ticks_per_day
	assert_true(resumed.can_start_gathering(&"hunt"))
	resumed.start_gathering_cooldown(&"food")
	assert_false(resumed.can_start_gathering(&"hunt"), "Fishing also rests the hunt")


func test_flood_debris_requires_rain_and_five_wood_but_salvage_does_not_spend_it() -> void:
	var sim: Simulation = SimFixture.new_sim()
	var debris: StringName = GatheringRound.FLOOD_DEBRIS
	sim.world.resources[&"food"] = 0
	sim.world.resources[&"wood"] = Simulation.FLOOD_DEBRIS_WOOD
	for dry_weather: StringName in [&"", &"snow", &"drought", &"debris"]:
		sim.world.weather = dry_weather
		assert_false(sim.can_start_gathering(debris))
	for wet_weather: StringName in [&"rain", &"storm", &"flood"]:
		sim.world.weather = wet_weather
		assert_true(sim.can_start_gathering(debris))
	sim.world.resources[&"wood"] -= 1
	assert_false(sim.can_start_gathering(debris))
	sim.world.resources[&"wood"] += 1
	assert_true(sim.pay_gathering_cost(debris))
	assert_eq(sim.world.resource_amount(&"wood"), 5)
	assert_eq(sim.world.resource_amount(&"food"), 0)
	assert_false(sim.pay_gathering_cost(debris), "Even salvage cannot be rerolled after Begin")
	assert_false(sim.gathering_available(GatheringRound.WOOD), "Both wood games share the rest")


func test_a_rescue_saves_only_recovered_wood_even_if_the_game_exits_early() -> void:
	var sim: Simulation = SimFixture.new_sim()
	sim.world.resources[&"wood"] = 8
	sim.set_weather(&"rain")
	assert_true(sim.pay_gathering_cost(GatheringRound.FLOOD_DEBRIS, true))
	sim.collect_flood_debris_wood(2)
	assert_eq(SaveStore.save_world(sim.world, SAVE_PATH), OK)
	var world: WorldState = SaveStore.load_world(SAVE_PATH)
	assert_eq(world.resource_amount(&"wood"), 5, "Two caught, three lost")
	var resumed: Simulation = Simulation.new(world, sim.config, sim.content)
	assert_false(resumed.can_start_gathering(GatheringRound.FLOOD_DEBRIS))


## A world with history: a finished building, a pending decision and a trip in progress.
func _lived_in_sim() -> Simulation:
	var sim: Simulation = SimFixture.new_sim(21)
	sim.world.resources[&"wood"] = 10
	sim.fire_event(sim.content.get_event(&"building_opportunity"), null)
	var decision: PendingDecision = SimFixture.pending_for(sim, &"building_opportunity")
	sim.resolve_decision(decision.id, &"build_lookout")
	SimFixture.advance_until_built(sim, &"lookout", SimFixture.TICKS_PER_DAY * 6)
	SimFixture.jump_to_day(sim, 216)
	SimFixture.advance_until_asked(sim, &"curious_explorer", SimFixture.TICKS_PER_DAY * 20)
	var ask: PendingDecision = SimFixture.pending_for(sim, &"curious_explorer")
	sim.resolve_decision(ask.id, &"encourage")
	sim.advance_ticks(SimFixture.TICKS_PER_DAY)
	return sim
