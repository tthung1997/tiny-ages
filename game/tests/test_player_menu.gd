extends McpTestSuite
## The player's way into the details the strip does not show: the right-click menu, the stores
## panel and the settings panel (docs/gameplay.md P2), and the window settings they change.

const SETTINGS_PATH: String = "user://test_settings.cfg"
const FOOD_GAME_SAVE_PATH: String = "user://test_food_game_offer.tres"
const WOOD_GAME_SAVE_PATH: String = "user://test_wood_game_offer.tres"


class GatheringGame extends Game:
	func _fit_window() -> void:
		pass


func suite_name() -> String:
	return "player_menu"


func teardown() -> void:
	for path: String in [SETTINGS_PATH, FOOD_GAME_SAVE_PATH, WOOD_GAME_SAVE_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _buttons(panel: PanelHost) -> Array[Button]:
	var found: Array[Button] = []
	for node: Node in panel.find_children("*", "Button", true, false):
		var button: Button = node as Button
		if button.visible and button.text != "x":
			found.append(button)
	return found


func _button(panel: PanelHost, text: String) -> Button:
	for button: Button in _buttons(panel):
		if button.text == text:
			return button
	return null


func _texts(panel: PanelHost) -> PackedStringArray:
	var texts: PackedStringArray = PackedStringArray()
	for node: Node in panel.find_children("*", "Label", true, false):
		texts.append((node as Label).text)
	return texts


# ---- UserSettings ---------------------------------------------------------------------------

func test_the_defaults_match_a_fresh_window() -> void:
	var settings: UserSettings = UserSettings.new()
	var window: DesktopWindow = DesktopWindow.new()
	assert_eq(settings.window_mode(), window.mode)
	assert_eq(settings.pixel_scale, window.pixel_scale)
	assert_eq(settings.always_on_top, window.always_on_top)
	window.free()


func test_settings_round_trip_through_their_file() -> void:
	var settings: UserSettings = UserSettings.new()
	settings.mode = &"corner"
	settings.pixel_scale = 3
	settings.always_on_top = false
	assert_true(settings.save_to(SETTINGS_PATH))
	var loaded: UserSettings = UserSettings.load_from(SETTINGS_PATH)
	assert_eq(loaded.mode, &"corner")
	assert_eq(loaded.pixel_scale, 3)
	assert_false(loaded.always_on_top)


func test_a_missing_or_odd_file_falls_back_to_the_defaults() -> void:
	var missing: UserSettings = UserSettings.load_from("user://no_such_settings.cfg")
	assert_eq(missing.mode, &"strip")
	assert_eq(missing.pixel_scale, 2)
	var file: ConfigFile = ConfigFile.new()
	file.set_value("window", "mode", "sideways")
	file.set_value("window", "scale", 99)
	file.save(SETTINGS_PATH)
	var odd: UserSettings = UserSettings.load_from(SETTINGS_PATH)
	assert_eq(odd.mode, &"strip", "An unknown mode is ignored")
	assert_eq(odd.pixel_scale, DesktopWindow.MAX_SCALE, "A silly size is clamped")


func test_settings_are_applied_to_a_window_and_read_back() -> void:
	var window: DesktopWindow = DesktopWindow.new()
	var settings: UserSettings = UserSettings.new()
	settings.mode = &"window"
	settings.pixel_scale = 4
	settings.always_on_top = false
	settings.apply_to(window)
	assert_eq(window.mode, DesktopWindow.Mode.WINDOW)
	assert_eq(window.pixel_scale, 4)
	assert_false(window.always_on_top)
	var back: UserSettings = UserSettings.from_window(window)
	assert_eq(back.mode, &"window")
	assert_eq(back.pixel_scale, 4)
	assert_false(back.always_on_top)
	window.free()


func test_each_window_mode_maps_to_its_name_and_back() -> void:
	for index: int in UserSettings.MODES.size():
		var settings: UserSettings = UserSettings.new()
		settings.mode = UserSettings.MODES[index]
		assert_eq(int(settings.window_mode()), index)
	assert_eq(UserSettings.MODES, [&"strip", &"corner", &"window"] as Array[StringName])


func test_picking_an_action_changes_one_setting_and_leaves_the_original_alone() -> void:
	var settings: UserSettings = UserSettings.new()
	assert_eq(settings.changed_by(&"mode:window").mode, &"window")
	assert_eq(settings.changed_by(&"scale:up").pixel_scale, 3)
	assert_eq(settings.changed_by(&"scale:down").pixel_scale, 1)
	assert_false(settings.changed_by(&"ontop:off").always_on_top)
	assert_true(settings.changed_by(&"ontop:on").always_on_top)
	assert_eq(settings.mode, &"strip", "The original is untouched")
	assert_eq(settings.pixel_scale, 2)


func test_the_size_stays_between_the_smallest_and_the_largest() -> void:
	var settings: UserSettings = UserSettings.new()
	settings.pixel_scale = DesktopWindow.MAX_SCALE
	assert_eq(settings.changed_by(&"scale:up").pixel_scale, DesktopWindow.MAX_SCALE)
	settings.pixel_scale = DesktopWindow.MIN_SCALE
	assert_eq(settings.changed_by(&"scale:down").pixel_scale, DesktopWindow.MIN_SCALE)


func test_an_unknown_action_changes_nothing() -> void:
	var settings: UserSettings = UserSettings.new()
	for action: StringName in [&"", &"mode:sideways", &"scale:sideways", &"ontop:maybe", &"nope"]:
		var same: UserSettings = settings.changed_by(action)
		assert_eq(same.mode, &"strip", "%s" % action)
		assert_eq(same.pixel_scale, 2, "%s" % action)
		assert_true(same.always_on_top, "%s" % action)


# ---- MenuPresenter --------------------------------------------------------------------------

func test_the_menu_offers_the_journal_the_villagers_the_stores_settings_and_quit() -> void:
	var actions: Array[StringName] = []
	for item: Array in MenuPresenter.MENU_ITEMS:
		actions.append(item[1])
	assert_eq(
		actions,
		[
			&"journal", &"villagers", &"achievements", &"stores", &"settings", &"quit",
		] as Array[StringName],
	)


func test_the_settings_rows_mark_what_is_chosen_now() -> void:
	var settings: UserSettings = UserSettings.new()
	settings.mode = &"corner"
	settings.pixel_scale = 3
	settings.always_on_top = false
	var rows: Array[MenuPresenter.Row] = MenuPresenter.settings_rows(settings, 1)
	assert_eq(rows.size(), 4, "No screen row with one screen")
	var chosen: Array[String] = []
	for option: MenuPresenter.Option in rows[0].options:
		if option.selected:
			chosen.append(option.text)
	assert_eq(chosen, ["Corner"] as Array[String])
	assert_eq(rows[1].options[1].text, "x3", "The size is shown")
	assert_eq(rows[1].options[1].action, &"", "...but is a label, not a button")
	assert_false(rows[2].options[0].selected, "On is not chosen")
	assert_true(rows[2].options[1].selected, "Off is")
	assert_eq(rows[3].options[0].action, &"shortcuts")
	assert_eq(MenuPresenter.settings_rows(settings, 2).size(), 5, "A second screen adds a row")


func test_the_stores_say_where_the_settlement_is_and_what_it_holds() -> void:
	var sim: Simulation = SimFixture.new_sim()
	sim.world.resources[&"wood"] = 12
	sim.world.resources[&"food"] = 0
	sim.world.resources[&"flint"] = 5
	var view: MenuPresenter.Stores = MenuPresenter.stores(sim.world, sim.config, sim.content)
	assert_eq(view.heading, "Cave Age - day 1")
	var keys: Array[StringName] = []
	for row: MenuPresenter.StockRow in view.stock:
		keys.append(row.key)
	assert_eq(keys, [&"wood", &"food", &"flint"] as Array[StringName], "The usual two first, empty or not")
	assert_eq(view.stock[0].amount, 12)


func test_other_stock_only_shows_once_there_is_some() -> void:
	var sim: Simulation = SimFixture.new_sim()
	sim.world.resources[&"flint"] = 0
	var view: MenuPresenter.Stores = MenuPresenter.stores(sim.world, sim.config, sim.content)
	for row: MenuPresenter.StockRow in view.stock:
		assert_true(row.key != &"flint")


# ---- The panel ------------------------------------------------------------------------------

func test_the_menu_panel_reports_the_button_picked() -> void:
	var panel: PanelHost = PanelHost.new()
	var picked: Array[StringName] = []
	panel.action_picked.connect(func(action: StringName) -> void: picked.append(action))
	panel.show_menu()
	assert_eq(panel.mode(), &"menu")
	assert_eq(panel.current_height(), PanelHost.height_for(&"menu"))
	for text: String in ["Journal", "Villagers", "Achievements", "Stores", "Settings", "Quit"]:
		assert_true(_button(panel, text) != null, "%s button" % text)
		_button(panel, text).pressed.emit()
	assert_eq(
		picked,
		[
			&"journal", &"villagers", &"achievements", &"stores", &"settings", &"quit",
		] as Array[StringName],
	)
	panel.free()


func test_the_menu_is_a_short_panel_and_the_details_are_full_ones() -> void:
	assert_true(PanelHost.height_for(&"menu") < PanelHost.HEIGHT)
	assert_eq(PanelHost.height_for(&"stores"), PanelHost.HEIGHT)
	assert_eq(PanelHost.height_for(&"villagers"), PanelHost.HEIGHT)
	assert_eq(PanelHost.height_for(&"settings"), PanelHost.HEIGHT)


func test_the_stores_panel_shows_the_numbers_the_strip_never_does() -> void:
	var sim: Simulation = SimFixture.new_sim()
	sim.world.resources[&"wood"] = 17
	var panel: PanelHost = PanelHost.new()
	var picked: Array[StringName] = []
	panel.action_picked.connect(func(action: StringName) -> void: picked.append(action))
	panel.show_stores(sim)
	assert_eq(panel.mode(), &"stores")
	var texts: PackedStringArray = _texts(panel)
	assert_true(texts.has("Cave Age - day 1"))
	assert_true(texts.has("17"), "The wood count")
	assert_eq(_buttons(panel).size(), 1, "Only Back; minigames launch from the strip")
	_button(panel, "Back").pressed.emit()
	assert_eq(picked, [&"menu"] as Array[StringName], "Back returns to the menu")
	panel.free()


func test_the_log_panel_reports_the_score_once_when_time_runs_out() -> void:
	var panel: PanelHost = PanelHost.new()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var activity: GatheringRound = GatheringRound.new(GatheringRound.WOOD, rng)
	var completed: Array[int] = []
	panel.gathering_completed.connect(
		func(result: GatheringRound) -> void: completed.append(result.logs_split)
	)
	panel.show_gathering(activity, 2)
	panel.gathering_start_requested.connect(func(_resource: StringName) -> void:
		panel.start_gathering()
	)
	var start: Button = _button(panel, "Start −2")
	assert_eq((start.icon as AtlasTexture).region, panel.skin().icon_regions[&"food"])
	var scroll: ScrollContainer = panel.get("_scroll")
	assert_eq(scroll.vertical_scroll_mode, ScrollContainer.SCROLL_MODE_DISABLED)
	var panel_height: int = panel.current_height()
	start.pressed.emit()
	assert_eq(panel.current_height(), panel_height)
	var swing: Button = _button(panel, "Strike")
	assert_true(swing.icon == null, "Only starting the round costs food")
	var board: GatheringBoard = panel.get("_gathering_board")
	var distance: int = absi(activity.wedge_offset() - activity.mark_offset)
	board._process(distance / GatheringRound.WEDGE_SPEED)
	swing.pressed.emit()
	assert_eq(activity.logs_split, 1)
	swing.pressed.emit()
	assert_eq(activity.logs_split, 1, "A second press during the swing does not count")
	assert_true(completed.is_empty(), "A single log doesn't pay out before the round ends")
	board._process(GatheringBoard.CHOP_RECOVER)
	var remaining: float = activity.wood_time_left
	board._process(remaining - 0.01)
	assert_true(completed.is_empty(), "The round stays open until the clock expires")
	board._process(0.02)
	swing.pressed.emit()
	assert_true(swing.disabled)
	assert_eq(completed, [1] as Array[int])
	panel.finish_gathering(1)
	assert_true(_texts(panel).has("Brought home 1 wood."))
	panel.show_stores(SimFixture.new_sim())
	assert_eq(scroll.vertical_scroll_mode, ScrollContainer.SCROLL_MODE_AUTO)
	panel.free()


func test_fishing_escape_ends_the_round_without_payout_or_recast() -> void:
	var panel: PanelHost = PanelHost.new()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var activity: GatheringRound = GatheringRound.new(GatheringRound.FOOD, rng)
	var sim: Simulation = SimFixture.new_sim()
	sim.world.resources[&"wood"] = 3
	var landed: Array[GatheringRound] = []
	panel.gathering_completed.connect(func(result: GatheringRound) -> void: landed.append(result))
	panel.gathering_start_requested.connect(func(resource: StringName) -> void:
		if sim.pay_gathering_cost(resource):
			panel.start_gathering()
	)
	panel.gathering_fish_lost.connect(sim.start_gathering_cooldown.bind(&"food"))
	panel.show_gathering(activity, sim.config.gathering_entry_cost)
	var board: GatheringBoard = panel.get("_gathering_board")
	var water: Control = board.get("_surface")
	water.size.x = 352.0
	var action: Button = _button(panel, "Cast −2")
	assert_eq(sim.world.resource_amount(&"wood"), 3, "Opening the panel is free")
	action.button_down.emit()
	assert_eq(sim.world.resource_amount(&"wood"), 1, "Casting spends two wood")
	board._process(0.3)
	board._process(3.0)
	action.button_down.emit()
	board._process(4.0)
	assert_true(activity.fish_escaped)
	assert_false(sim.gathering_available(&"food"), "Cooldown begins as soon as the line snaps")
	board._process(0.6)
	assert_true(action.disabled)
	assert_eq(action.text, "Resting")
	action.button_down.emit()
	assert_eq(sim.world.resource_amount(&"wood"), 1, "The ending cannot start another cast")
	assert_true(landed.is_empty(), "Escaping emits no completion or payout")
	panel.free()


func test_fishing_switches_from_cast_to_reel_and_pays_out_after_landing() -> void:
	var panel: PanelHost = PanelHost.new()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var activity: GatheringRound = GatheringRound.new(GatheringRound.FOOD, rng)
	var landed: Array[GatheringRound] = []
	panel.gathering_completed.connect(func(result: GatheringRound) -> void: landed.append(result))
	panel.show_gathering(activity, 2)
	panel.gathering_start_requested.connect(func(_resource: StringName) -> void:
		panel.start_gathering()
	)
	var board: GatheringBoard = panel.get("_gathering_board")
	var water: Control = board.get("_surface")
	water.size.x = 352.0
	var action: Button = _button(panel, "Cast −2")
	assert_eq((action.icon as AtlasTexture).region, panel.skin().icon_regions[&"wood"])
	action.button_down.emit()
	assert_true(action.icon == null, "The cost icon goes away after casting")
	assert_true(action.disabled, "Cast starts the drift without any input on the river")
	board._process(0.3)
	assert_false(activity.hooked, "The fish isn't hooked before the float reaches the ripple")
	var cast_position: Vector2 = board.get("_bobber")
	assert_eq(cast_position.y, GatheringBoard.BOARD_HEIGHT / 2.0, "Cast down the river center")
	board._process(3.0)
	assert_true(activity.hooked, "The float reaching the ripple hooks the fish automatically")
	var bite: Vector2 = board.get("_bobber")
	assert_eq(bite.y, cast_position.y, "Keep the bite centered vertically")
	assert_true(bite.x > water.size.x * 0.7, "Start the fight downstream on the right")
	assert_eq(action.text, "Hold to reel")
	assert_false(action.disabled)
	board._process(5.0)
	assert_true(activity.hooked, "The fish waits for the player without a countdown")
	assert_eq(activity.reeled, 0.0, "Reeling still requires input")
	for _exchange: int in 4:
		action.button_down.emit()
		for _frame: int in 240:
			board._process(1.0 / 60.0)
			if activity.completed or activity.tug_grip > 0.0:
				break
		action.button_up.emit()
		if activity.completed:
			break
		assert_eq(action.text, "Tap to tug")
		for _tap: int in 16:
			action.button_down.emit()
			action.button_up.emit()
			if activity.tug_grip == 0.0:
				break
			board._process(0.16)
		assert_eq(action.text, "Hold to reel")
	assert_true(activity.completed)
	assert_true(landed.is_empty(), "Pay out after the fish reaches the creel")
	board._process(0.7)
	assert_eq(landed, [activity] as Array[GatheringRound])
	panel.free()


func test_the_food_icon_randomly_opens_both_games_from_the_start_without_charging() -> void:
	var game: GatheringGame = GatheringGame.new()
	game._autosave = false
	game.sim = SimFixture.new_sim(1, false)
	game.sim.world.resources[&"wood"] = 6
	game._gathering_rng.seed = 7
	var panel: PanelHost = game.get("_panel")
	var icons: StripIcons = game.get("_icons")
	var tooltip: WorldTooltip = game.get("_tooltip")
	game.add_child(panel)
	game.add_child(icons)
	game.add_child(tooltip)
	icons.gathering_requested.connect(game._on_gathering_requested)

	var opened: Dictionary[StringName, bool] = {}
	var cooldown: int = game.sim.config.gathering_cooldown_days * game.sim.config.ticks_per_day
	for _click: int in 24:
		icons.gathering_requested.emit(&"food")
		assert_eq(panel.mode(), &"gathering", "Opens a game directly, with no picker")
		var board: GatheringBoard = panel.get("_gathering_board")
		if board == null:
			break
		var kind: StringName = board.resource()
		opened[kind] = true
		icons.gathering_requested.emit(&"food")
		assert_eq(panel.get("_gathering_board"), board, "Do not replace an open round")
		panel.close_panel()
		if opened.size() == 2:
			break
		game.sim.start_gathering_cooldown(kind)
		game.sim.world.tick += cooldown
	assert_true(opened.has(&"food") and opened.has(&"hunt"), "Both games can come up")
	assert_eq(game.sim.world.resource_amount(&"wood"), 6, "Opening is free")
	game.sim.start_gathering_cooldown(&"food")
	icons.gathering_requested.emit(&"food")
	assert_false(panel.is_open(), "The shared cooldown still blocks the food icon")
	game.free()


func test_a_food_game_offer_survives_reloading_and_leaving_without_finishing() -> void:
	var game: GatheringGame = GatheringGame.new()
	game._save_path = FOOD_GAME_SAVE_PATH
	game.sim = SimFixture.new_sim()
	game.sim.world.resources[&"wood"] = 6
	game._gathering_rng.seed = 7
	var panel: PanelHost = game.get("_panel")
	game.add_child(panel)
	game.add_child(game.get("_icons"))
	game.add_child(game.get("_tooltip"))
	game._on_gathering_requested(GatheringRound.FOOD)
	var board: GatheringBoard = panel.get("_gathering_board")
	var offered: StringName = board.resource()
	panel.close_panel()
	var saved: WorldState = SaveStore.load_world(FOOD_GAME_SAVE_PATH)
	assert_true(saved != null, "The first preview saves its choice without waiting for autosave")
	if saved != null:
		assert_eq(saved.pending_food_game, offered)
		game.sim = Simulation.new(saved, game.sim.config, game.sim.content)
	for _click: int in 8:
		game._on_gathering_requested(GatheringRound.FOOD)
		assert_true(panel.shows_gathering(offered), "Reopening cannot reroll the offer")
		panel.close_panel()
	assert_eq(game.sim.world.resource_amount(&"wood"), 6, "Previewing is still free")
	game._on_gathering_requested(GatheringRound.FOOD)
	game._on_gathering_start_requested(offered)
	assert_eq(game.sim.world.resource_amount(&"wood"), 6 - game.sim.config.gathering_entry_cost)
	panel.close_panel()
	game._on_gathering_requested(GatheringRound.FOOD)
	assert_true(panel.shows_gathering(offered), "Abandoning a paid round does not reroll it")
	game.free()


func test_the_wood_icon_picks_both_games_and_keeps_each_offer_until_its_cooldown() -> void:
	var game: GatheringGame = GatheringGame.new()
	game._save_path = WOOD_GAME_SAVE_PATH
	game.sim = SimFixture.new_sim(1, false)
	game.sim.world.resources[&"food"] = 6
	game._gathering_rng.seed = 7
	var panel: PanelHost = game.get("_panel")
	var icons: StripIcons = game.get("_icons")
	game.add_child(panel)
	game.add_child(icons)
	game.add_child(game.get("_tooltip"))
	icons.gathering_requested.connect(game._on_gathering_requested)

	var opened: Dictionary[StringName, bool] = {}
	var cooldown: int = game.sim.config.gathering_cooldown_days * game.sim.config.ticks_per_day
	for _click: int in 24:
		icons.gathering_requested.emit(&"wood")
		assert_eq(panel.mode(), &"gathering")
		var board: GatheringBoard = panel.get("_gathering_board")
		if board == null:
			break
		var kind: StringName = board.resource()
		opened[kind] = true
		icons.gathering_requested.emit(&"wood")
		assert_eq(panel.get("_gathering_board"), board, "Do not replace an open round")
		panel.close_panel()
		var saved: WorldState = SaveStore.load_world(WOOD_GAME_SAVE_PATH)
		assert_true(saved != null, "Previewing saves the offer immediately")
		if saved == null:
			break
		assert_eq(saved.pending_wood_game, kind)
		game.sim = Simulation.new(saved, game.sim.config, game.sim.content)
		icons.gathering_requested.emit(&"wood")
		assert_true(panel.shows_gathering(kind), "Reloading and reopening cannot reroll the offer")
		panel.close_panel()
		game.sim.start_gathering_cooldown(kind)
		assert_eq(game.sim.world.pending_wood_game, &"")
		icons.gathering_requested.emit(&"wood")
		assert_false(panel.is_open(), "The other wood game is not available during the cooldown")
		if opened.size() == 2:
			break
		game.sim.world.tick += cooldown
	assert_true(opened.has(&"wood") and opened.has(&"woodland_run"))
	assert_eq(game.sim.world.resource_amount(&"food"), 6, "Previewing is free")
	game.free()


func test_woodland_run_returns_partial_wood_and_rests_even_on_an_empty_finish() -> void:
	var game: GatheringGame = GatheringGame.new()
	game._autosave = false
	game.sim = SimFixture.new_sim()
	game.sim.world.resources[&"food"] = 6
	game.sim.world.resources[&"wood"] = 5
	var panel: PanelHost = game.get("_panel")
	game.add_child(panel)
	game.add_child(game.get("_icons"))
	game.add_child(game.get("_tooltip"))
	panel.gathering_start_requested.connect(game._on_gathering_start_requested)
	panel.gathering_completed.connect(game._on_gathering_completed)
	var kind: StringName = GatheringRound.WOODLAND_RUN
	var cooldown: int = game.sim.config.gathering_cooldown_days * game.sim.config.ticks_per_day
	for has_jump: bool in [true, false]:
		game.sim.world.pending_wood_game = kind
		game._on_gathering_requested(GatheringRound.WOOD)
		var before_food: int = game.sim.world.resource_amount(&"food")
		var before_wood: int = game.sim.world.resource_amount(&"wood")
		var board: GatheringBoard = panel.get("_gathering_board")
		var field: WoodlandRunField = board.get("_woodland_field")
		var run: WoodlandRun = field.get("_run")
		var action: Button = _button(panel, "Start −2")
		assert_eq((action.icon as AtlasTexture).region, panel.skin().icon_regions[&"food"])
		action.pressed.emit()
		assert_eq(action.text, "Jump")
		assert_eq(game.sim.world.resource_amount(&"food"), before_food - 2)
		var jumped: bool = false
		var takeoff: float = run.trail[0].hurdles[0].x - run.speed() * WoodlandRun.TIME_TO_APEX
		for _frame: int in 300:
			if has_jump and not jumped and run.distance >= takeoff:
				action.pressed.emit()
				jumped = true
			field._physics_process(1.0 / 60.0)
			if run.finished:
				break
		assert_true(run.stumbled)
		assert_eq(game.sim.world.resource_amount(&"wood"), before_wood + int(has_jump))
		assert_true(action.disabled)
		assert_false(game.sim.can_start_gathering(GatheringRound.WOOD))
		assert_false(game.sim.can_start_gathering(kind))
		assert_eq(game.sim.world.pending_wood_game, &"")
		game.sim.set_weather(&"rain")
		assert_false(game.sim.can_start_gathering(GatheringRound.FLOOD_DEBRIS))
		assert_true(game.sim.can_start_gathering(GatheringRound.FOOD))
		panel.close_panel()
		game.sim.world.tick += cooldown
	game.free()


func test_the_season_icon_opens_flood_debris_in_rain_and_stores_when_unavailable() -> void:
	var game: GatheringGame = GatheringGame.new()
	game._autosave = false
	game.sim = SimFixture.new_sim()
	game.sim.world.resources[&"food"] = game.sim.config.gathering_entry_cost
	game.sim.world.resources[&"wood"] = Simulation.FLOOD_DEBRIS_WOOD
	var panel: PanelHost = game.get("_panel")
	var icons: StripIcons = game.get("_icons")
	game.add_child(panel)
	game.add_child(icons)
	game.add_child(game.get("_tooltip"))
	icons.season_pressed.connect(game._on_season_pressed)
	icons.gathering_requested.connect(game._on_gathering_requested)
	panel.gathering_start_requested.connect(game._on_gathering_start_requested)
	panel.gathering_completed.connect(game._on_gathering_completed)

	icons._glyph.pressed.emit()
	assert_eq(panel.mode(), &"stores", "With no rain, the season icon opens Stores")
	game.sim.set_weather(&"rain")
	game.sim.world.pending_wood_game = GatheringRound.WOOD
	game._refresh_gathering_icons()
	icons.wood_gauge().pressed.emit()
	assert_true(panel.shows_gathering(GatheringRound.WOOD), "Wood still opens chopping")
	assert_eq(_button(panel, "Flood Debris"), null, "Chopping does not link to Flood Debris")
	game.sim.world.resources[&"food"] = 0
	game._refresh_gathering_icons()
	assert_true(icons.wood_gauge().disabled, "Rain does not activate the wood icon")
	icons._glyph.pressed.emit()
	assert_true(panel.shows_gathering(GatheringRound.FLOOD_DEBRIS), "Ordinary rain is enough")
	var begin: Button = _button(panel, "Begin")
	game.sim.clear_weather()
	game._refresh_gathering_icons()
	assert_true(begin.disabled, "A preview cannot start once the rain stops")
	game.sim.set_weather(&"rain")
	game._refresh_gathering_icons()
	_begin_debris_as(game, begin, false)
	game.sim.clear_weather()
	var board: GatheringBoard = panel.get("_gathering_board")
	var field: FloodDebrisField = board.get("_debris_field")
	var wave: FloodDebrisRound = field.get("_wave")
	assert_false(wave.rescue)
	wave.branches.assign([FloodDebrisRound.Branch.new(
		wave.basket.x - 1.0, Vector2(wave.basket.y, wave.basket.y), 64.0, 0.0, 36.0)])
	var before: int = game.sim.world.resource_amount(&"wood")
	for _step: int in 20:
		if not field.is_physics_processing():
			break
		field._physics_process(1.0 / 60.0)
	assert_eq(game.sim.world.resource_amount(&"wood"), before + 1)
	assert_false(game.sim.gathering_available(GatheringRound.WOOD))
	panel.close_panel()
	game.sim.set_weather(&"rain")
	game._refresh_gathering_icons()
	icons._glyph.pressed.emit()
	assert_eq(panel.mode(), &"stores", "The season icon returns to Stores during cooldown")
	game.free()


func test_a_hidden_rescue_commits_wood_at_begin_and_leaving_keeps_only_the_catch() -> void:
	var game: GatheringGame = GatheringGame.new()
	game._autosave = false
	game.sim = SimFixture.new_sim()
	game.sim.world.resources[&"wood"] = Simulation.FLOOD_DEBRIS_WOOD
	game.sim.set_weather(&"rain")
	var panel: PanelHost = game.get("_panel")
	game.add_child(panel)
	game.add_child(game.get("_icons"))
	game.add_child(game.get("_tooltip"))
	panel.gathering_start_requested.connect(game._on_gathering_start_requested)
	panel.gathering_wood_rescued.connect(game._credit_flood_debris)

	game._open_gathering(GatheringRound.FLOOD_DEBRIS)
	assert_true("Play to gain or lose up to 5 wood.\nDrag the tether or use the arrow keys." \
		in _texts(panel), "The preview warns of the stakes without revealing the mode")
	panel.close_panel()
	assert_eq(game.sim.world.resource_amount(&"wood"), 5, "Not starting costs nothing")
	assert_true(game.sim.gathering_available(GatheringRound.WOOD))

	game._open_gathering(GatheringRound.FLOOD_DEBRIS)
	_begin_debris_as(game, _button(panel, "Begin"), true)
	assert_true("Rescue: Each miss costs 1 wood.\nWood saved: 0" in _texts(panel))
	assert_eq(game.sim.world.resource_amount(&"wood"), 0, "Begin commits the entire bundle")
	var board: GatheringBoard = panel.get("_gathering_board")
	var field: FloodDebrisField = board.get("_debris_field")
	var wave: FloodDebrisRound = field.get("_wave")
	wave.branches[0].position = wave.basket + Vector2(-1, 0)
	wave.branches[0].flow = Vector2(wave.basket.y, wave.basket.y)
	field._physics_process(1.0 / 60.0)
	panel.close_panel()
	assert_eq(game.sim.world.resource_amount(&"wood"), 1, "The uncaught wood stays lost")
	assert_false(game.sim.gathering_available(GatheringRound.WOOD), "Leaving cannot clear the rest")
	game.free()


func test_winter_supply_traces_one_edge_and_banks_a_partial_haul_at_camp() -> void:
	var game: GatheringGame = GatheringGame.new()
	game._autosave = false
	game.sim = SimFixture.new_sim()
	game.sim.world.resources[&"food"] = game.sim.config.gathering_entry_cost
	game.sim.world.resources[&"wood"] = 0
	game._gathering_rng.seed = 7
	var panel: PanelHost = game.get("_panel")
	var icons: StripIcons = game.get("_icons")
	game.add_child(panel)
	game.add_child(icons)
	game.add_child(game.get("_tooltip"))
	icons.season_pressed.connect(game._on_season_pressed)
	panel.gathering_start_requested.connect(game._on_gathering_start_requested)
	panel.gathering_completed.connect(game._on_gathering_completed)

	game._dev_season("winter")
	game.sim.clear_weather()
	icons._glyph.pressed.emit()
	assert_true(panel.shows_gathering(GatheringRound.WINTER_SUPPLY), "No snowfall required")
	var board: GatheringBoard = panel.get("_gathering_board")
	var field: WinterSupplyField = board.get("_winter_field")
	var run: WinterSupplyRound = field.get("_round")
	assert_false(run.started)
	assert_eq(game.sim.world.resource_amount(&"food"), game.sim.config.gathering_entry_cost)
	var begin: Button = board.get("_action")
	begin.pressed.emit()
	assert_true(run.started)
	assert_eq(game.sim.world.resource_amount(&"food"), 0)
	assert_false(game.sim.gathering_available(GatheringRound.WOOD))

	var neighbor: int = -1
	for edge: Vector2i in run.trails:
		if run.camp in [edge.x, edge.y]:
			neighbor = edge.y if edge.x == run.camp else edge.x
			break
	assert_true(neighbor >= 0)
	var origin: Vector2 = field._at(neighbor)
	var camp: Vector2 = field._at(run.camp)
	assert_eq(field._get_tooltip(camp), "Supply Camp")
	assert_eq(field._get_tooltip(origin), "")
	var halfway: Vector2 = origin.lerp(camp, 0.5)
	_winter_press(field, origin, true)
	_winter_move(field, halfway)
	_winter_press(field, halfway, false)
	assert_eq(run.covered, 0, "Releasing midway does not consume the trail")
	_winter_press(field, origin, true)
	_winter_move(field, halfway)
	_winter_move(field, halfway + (camp - origin).normalized().orthogonal() * 14)
	_winter_move(field, camp)
	assert_eq(run.covered, 0, "Leaving the trail cannot be used to jump to the next junction")
	_winter_press(field, camp, false)
	_winter_press(field, origin, true)
	_winter_move(field, camp)
	assert_eq(run.covered, 1, "The stroke locks before the mouse is released")
	_winter_move(field, origin)
	_winter_press(field, origin, false)
	assert_eq(run.current, run.camp)
	assert_true(run.can_bank(), "Camp can bank without covering the full map")
	assert_eq(game.sim.world.resource_amount(&"wood"), 0)
	begin.pressed.emit()
	assert_eq(game.sim.world.resource_amount(&"wood"), 1)
	assert_eq(game.sim.world.resource_amount(&"food"), 0)
	assert_true("1/%d trails. Back at camp.\nBrought home 1 wood." % run.trails.size() in _texts(panel))
	begin.pressed.emit()
	assert_eq(game.sim.world.resource_amount(&"wood"), 1, "Cannot bank a second time")
	panel.close_panel()
	icons._glyph.pressed.emit()
	assert_eq(panel.mode(), &"stores", "The winter game goes on cooldown")
	game.free()


func test_winter_drag_can_cross_multiple_junctions_before_releasing() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var run: WinterSupplyRound = WinterSupplyRound.new(rng)
	run.trails.assign([
		Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 3), Vector2i(3, 4), Vector2i(0, 4),
	])
	run.positions = PackedVector2Array([
		Vector2(50, 14), Vector2(90, 14), Vector2(130, 14), Vector2(130, 52), Vector2(50, 52),
	])
	run.camp = 0
	var field: WinterSupplyField = WinterSupplyField.new(run, null)
	field.size = Vector2(320, 64)
	field.start()

	_winter_press(field, field._at(0), true)
	_winter_move(field, field._at(2))
	assert_eq(run.current, 2, "A single mouse motion can pass two junctions")
	assert_true(run.used(0) and run.used(1))
	var halfway: Vector2 = field._at(2).lerp(field._at(3), 0.5)
	_winter_move(field, halfway)
	assert_eq(field._runner_feet(), halfway, "Villager follows the drag before committing")
	assert_false(run.used(2))
	_winter_press(field, halfway, false)
	assert_eq(run.covered, 2)
	assert_eq(run.current, 2, "Releasing midway leaves the walker at the last junction")
	assert_eq(field._runner_feet(), field._at(2), "Villager snaps back to the junction")
	assert_false(run.used(2))
	_winter_move(field, field._at(3))
	assert_eq(run.current, 2, "Hovering after release cannot spend another trail")

	var head: Vector2 = Vector2(0, -13)
	_winter_press(field, field._at(2) + head, true)
	for node: int in [3, 4, 0]:
		_winter_move(field, field._at(node) + head)
	assert_eq(run.covered, 5, "One held drag can also continue around bends")
	assert_true(run.finished and run.returned)
	field.free()


func _winter_press(field: WinterSupplyField, at: Vector2, pressed: bool) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.device = InputEvent.DEVICE_ID_MOUSE
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = at
	event.pressed = pressed
	field._gui_input(event)


func _winter_move(field: WinterSupplyField, at: Vector2) -> void:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.device = InputEvent.DEVICE_ID_MOUSE
	event.position = at
	field._gui_input(event)


func _begin_debris_as(game: GatheringGame, begin: Button, rescue: bool) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	for rng_seed: int in 32:
		rng.seed = rng_seed
		if (rng.randf() < 0.5) == rescue:
			game._gathering_rng.seed = rng_seed
			begin.pressed.emit()
			return
	assert_true(false, "Did not find a seed for the requested Flood Debris mode")


func test_hunting_reports_one_completed_toss() -> void:
	var sim: Simulation = SimFixture.new_sim()
	sim.world.resources[&"wood"] = 6
	var panel: PanelHost = PanelHost.new()
	var activity: GatheringRound = GatheringRound.new(&"hunt", RandomNumberGenerator.new())
	panel.show_gathering(activity, sim.config.gathering_entry_cost)
	panel.gathering_start_requested.connect(func(resource: StringName) -> void:
		if sim.pay_gathering_cost(resource):
			panel.start_gathering()
	)
	var landed: Array[GatheringRound] = []
	panel.gathering_completed.connect(func(result: GatheringRound) -> void: landed.append(result))
	var begin: Button = _button(panel, "Begin −2")
	assert_eq((begin.icon as AtlasTexture).region, panel.skin().icon_regions[&"wood"])
	assert_eq(sim.world.resource_amount(&"wood"), 6, "Preview is free")
	begin.pressed.emit()
	assert_eq(sim.world.resource_amount(&"wood"), 4)
	assert_false(begin.visible, "Begin is not a repeatable action")
	begin.pressed.emit()
	assert_eq(sim.world.resource_amount(&"wood"), 4, "Cannot charge again after starting")
	var board: GatheringBoard = panel.get("_gathering_board")
	var glade: HuntField = board.get("_hunt_field")
	glade._process(2.0)
	assert_false(activity.hunt.released, "Wind animation does not start the toss")
	assert_true(landed.is_empty(), "Aiming still has no countdown")
	assert_true(activity.hunt.release(Vector2(HuntShot.MIN_PULL, 0)), "Valid toss that falls short")
	glade._process(0.3)
	assert_true(landed.is_empty(), "Wait for the animation")
	glade._process(1.0)
	assert_eq(landed, [activity] as Array[GatheringRound])
	assert_false(activity.hunt.release(Vector2(20, 0)), "The round cannot start a second flight")
	assert_false(glade.is_processing())
	panel.finish_gathering(0)
	assert_true(_texts(panel).has("The deer slipped away.\nNo food this time."))
	panel.free()


func test_a_hit_waits_for_the_spear_to_follow_through_to_the_ground() -> void:
	var panel: PanelHost = PanelHost.new()
	var activity: GatheringRound = GatheringRound.new(&"hunt", RandomNumberGenerator.new())
	activity.hunt.target = Vector2(232, 43)
	activity.hunt.wind = 0
	panel.show_gathering(activity, 2)
	panel.start_gathering()
	var board: GatheringBoard = panel.get("_gathering_board")
	var glade: HuntField = board.get("_hunt_field")
	assert_true(activity.hunt.release(Vector2(30, -14)))
	assert_true(activity.hunt.hit)
	var contact: float = activity.hunt.contact_progress * HuntField.FLIGHT_SECONDS
	glade._process(contact)
	assert_false(activity.completed, "The spear still has to land after contact")
	glade._process(HuntField.FLIGHT_SECONDS - contact)
	assert_false(activity.completed, "Wait for ground impact feedback")
	glade._process(HuntField.FLEE_SECONDS + 0.01)
	assert_true(activity.completed)
	panel.free()


func test_the_villager_list_shows_everyone_and_opens_the_one_picked() -> void:
	var sim: Simulation = SimFixture.new_sim()
	sim.world.villagers[0].display_name = "Mira"
	sim.world.villagers[0].traits.assign([VillagerState.TRAIT_SOCIAL])
	sim.world.villagers[0].profession = &"scout"
	var panel: PanelHost = PanelHost.new()
	var picked: Array[StringName] = []
	panel.action_picked.connect(func(action: StringName) -> void: picked.append(action))
	panel.show_villagers(sim)
	assert_eq(panel.mode(), &"villagers")
	assert_eq(panel.current_height(), PanelHost.HEIGHT)
	var texts: PackedStringArray = _texts(panel)
	assert_true(texts.has("Mira"))
	assert_true(texts.has("Social - Scout"), "Traits and profession under the name")
	var rows: Array[Button] = []
	for button: Button in _buttons(panel):
		if button.text.is_empty():
			rows.append(button)
	assert_eq(rows.size(), sim.world.villagers.size(), "One row each")
	for index: int in rows.size():
		var pictures: int = rows[index].find_children("*", "TextureRect", true, false).size()
		var role_art: bool = not WorldLayout.role_sheet_path(
			sim.world.villagers[index].profession
		).is_empty()
		assert_eq(pictures, 2 if role_art else 1, "...with a portrait, and the role's overlay")
	rows[0].pressed.emit()
	assert_eq(picked, [PanelHost.villager_action(sim.world.villagers[0].id)] as Array[StringName])
	_button(panel, "Back").pressed.emit()
	assert_eq(picked[1], &"menu", "Back returns to the menu")
	panel.free()


func test_the_settings_panel_shows_the_choices_and_reports_each_pick() -> void:
	var settings: UserSettings = UserSettings.new()
	var panel: PanelHost = PanelHost.new()
	var picked: Array[StringName] = []
	panel.action_picked.connect(func(action: StringName) -> void: picked.append(action))
	panel.show_settings(settings, 2)
	assert_eq(panel.mode(), &"settings")
	assert_true(_button(panel, "Strip").button_pressed, "The current mode is drawn pressed in")
	assert_false(_button(panel, "Window").button_pressed)
	assert_true(_button(panel, "On").button_pressed)
	assert_true(_texts(panel).has("x2"), "The size")
	for pair: Array in [
		["Window", &"mode:window"], ["Corner", &"mode:corner"], ["+", &"scale:up"],
		["-", &"scale:down"], ["Off", &"ontop:off"], ["Next screen", &"screen:next"],
	]:
		picked.clear()
		_button(panel, pair[0]).pressed.emit()
		assert_eq(picked, [pair[1]] as Array[StringName], "%s" % pair[0])
	assert_true(_button(panel, "Next screen") != null)
	panel.show_settings(settings, 1)
	assert_true(_button(panel, "Next screen") == null, "One screen, nothing to move to")
	panel.free()


# ---- The right click ------------------------------------------------------------------------

func _mouse(button_index: MouseButton, at: Vector2) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button_index
	event.pressed = true
	event.position = at
	return event


func test_a_right_click_on_the_strip_asks_for_the_menu() -> void:
	var view: WorldView = WorldView.new()
	var window: DesktopWindow = DesktopWindow.new()
	view.setup(SimFixture.new_sim(), window)
	var asked: Array[int] = []
	view.menu_requested.connect(func() -> void: asked.append(1))
	view._unhandled_input(_mouse(MOUSE_BUTTON_RIGHT, Vector2(50, 40)))
	assert_eq(asked.size(), 1)
	view._unhandled_input(_mouse(MOUSE_BUTTON_RIGHT, Vector2(-30, 40)))
	assert_eq(asked.size(), 1, "A right click off the strip does nothing")
	view._unhandled_input(_mouse(MOUSE_BUTTON_LEFT, Vector2(50, 40)))
	assert_eq(asked.size(), 1, "A left click is not the menu")
	view.free()
	window.free()
