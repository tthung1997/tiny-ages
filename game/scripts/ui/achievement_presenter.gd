class_name AchievementPresenter
extends RefCounted
## Only what the group has earned, grouped by the age the badge belongs to and oldest first
## within each age. No empty slots, counts or progress (docs/gameplay.md P2, P12).

## The icon cell in `ICONS_PATH` for each achievement, left to right. Mirrored by
## `tools/art/ui_achievements.js`; append new ones at the end.
const ICON_ORDER: Array[StringName] = [
	&"fire", &"stone_tools", &"reliable_food", &"shared_stories", &"bigger_group",
	&"unexpected_garden", &"first_roof", &"first_harvest", &"fired_clay", &"woven_cloth",
	&"a_village", &"green_stone", &"the_first_field", &"a_place_to_stay", &"rare_visitor",
	&"first_casting", &"bronze_alloy", &"mud_brick_walls", &"wheel_and_road", &"a_town",
	&"beyond_the_water", &"first_bloom", &"fuller_harvest", &"the_hill_fort", &"silver_by_weight",
	&"written_word", &"name_abroad", &"paved_streets", &"water_from_afar", &"written_law",
	&"the_square", &"lamp_and_stage", &"wider_world",
	&"water_in_trust", &"guild_bench", &"charter_kept", &"common_book", &"fair_on_the_road",
	&"round_of_towns",
	&"first_impression", &"common_measure", &"wayfinder_sheet", &"open_demonstration",
	&"fair_of_pages", &"notebook_of_questions",
	&"two_reports", &"rule_that_agrees", &"method_in_other_hands", &"a_fair_trial",
	&"correction_in_the_open", &"pattern_that_travels",
	&"first_spin", &"part_from_another_bench", &"room_at_the_bench", &"batch_to_compare",
	&"crate_that_finds_its_way", &"power_beyond_the_bench",
	&"first_steady_lamp", &"fitting_that_matches", &"one_room_many_hands", &"beyond_engine_wall",
	&"light_in_another_room", &"connection_others_can_use",
	&"first_reply", &"reply_means_received", &"line_labels_match", &"message_set_right",
	&"visitors_try_the_line", &"record_others_can_read",
	&"two_copies_agree", &"source_with_a_name", &"one_entry_two_room_books",
	&"correction_keeps_its_date", &"visitor_finds_it", &"copy_that_can_travel",
	&"one_check_twice", &"every_card_has_a_place", &"a_stack_we_know", &"the_count_has_footnotes",
	&"another_room_runs_it", &"the_correction_can_travel",
]
const ICONS_PATH: String = "res://assets/ui/achievements.png"
const CELL: Vector2i = Vector2i(20, 20)
## Shown for an achievement with no icon of its own: the cell after the last one in `ICON_ORDER`.
const GENERIC_ICON: int = 81
## One-offs and the newest milestones, which are not listed in a later age's gate.
const EXTRA_AGES: Dictionary[StringName, StringName] = {
	&"rare_visitor": &"cave",
	&"the_first_field": &"settled",
	&"a_place_to_stay": &"settled",
	&"one_check_twice": &"computing",
	&"every_card_has_a_place": &"computing",
	&"a_stack_we_know": &"computing",
	&"the_count_has_footnotes": &"computing",
	&"another_room_runs_it": &"computing",
	&"the_correction_can_travel": &"computing",
}


## Only ages with earned badges, newest first. Collect keys without building badges for other pages.
static func pages(world: WorldState, content: ContentLibrary) -> Array[Page]:
	var ages: Array[EraDef] = content.eras.duplicate()
	ages.sort_custom(func(a: EraDef, b: EraDef) -> bool: return a.order > b.order)
	var age_by_badge: Dictionary[StringName, StringName] = EXTRA_AGES.duplicate()
	var by_age: Dictionary[StringName, Page] = {}
	for index: int in ages.size():
		var age: EraDef = ages[index]
		by_age[age.id] = Page.new(age.display_name)
		if index + 1 < ages.size():
			for key: StringName in age.required_achievements:
				age_by_badge[key] = ages[index + 1].id
	var other: Page = Page.new("Other achievements")
	for key: StringName in world.achievements:
		var age_id: StringName = age_by_badge.get(key, &"")
		var page: Page = by_age.get(age_id, other)
		page.keys.append(key)
	var result: Array[Page] = []
	for age: EraDef in ages:
		var page: Page = by_age[age.id]
		if not page.keys.is_empty():
			result.append(page)
	if not other.keys.is_empty():
		result.append(other)
	return result


static func badges(
	world: WorldState, content: ContentLibrary, keys: Array[StringName]
) -> Array[Badge]:
	var result: Array[Badge] = []
	for key: StringName in keys:
		var badge: Badge = Badge.new()
		badge.title = title_for(key, world, content)
		badge.icon = icon_for(key)
		result.append(badge)
	return result


## The title it was earned under; for an older save that did not keep it, the content's title,
## and failing that the key spelled out ("first_roof" -> "First Roof").
static func title_for(key: StringName, world: WorldState, content: ContentLibrary) -> String:
	var title: String = world.achievement_titles.get(key, "")
	if title.is_empty() and content != null:
		title = content.achievement_title(key)
	if title.is_empty():
		title = String(key).replace("_", " ").capitalize()
	return title


static func icon_for(key: StringName) -> int:
	var index: int = ICON_ORDER.find(key)
	return index if index >= 0 else GENERIC_ICON


class Page:
	extends RefCounted
	var label: String
	var keys: Array[StringName] = []

	func _init(page_label: String) -> void:
		label = page_label


class Badge:
	extends RefCounted
	var title: String = ""
	## The cell in the icon sheet.
	var icon: int = GENERIC_ICON
