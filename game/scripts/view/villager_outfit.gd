class_name VillagerOutfit
extends RefCounted
## What the villagers wear (docs/ages.md B8, "Clothes, one look per age"): an outfit for the turn of
## each age and a finer one at a milestone of its own. Pure and derived from the world, so there
## is nothing to save, and the outfit only follows what has been earned (the age gate stays hidden).

const FUR: StringName = &"fur"
const FIELD: StringName = &"field"
const WOVEN: StringName = &"woven"
const TOWN: StringName = &"town"
const BRONZE: StringName = &"bronze"
const CHECKED: StringName = &"checked"
const IRON: StringName = &"iron"
const LINEN: StringName = &"linen"
const CIVIC: StringName = &"civic"
const HOOD: StringName = &"hood"
const GUILD: StringName = &"guild"
const DOUBLET: StringName = &"doublet"
const SHOW_COAT: StringName = &"show_coat"
const WAISTCOAT: StringName = &"waistcoat"
const WORK_COAT: StringName = &"work_coat"
const WORK_JACKET: StringName = &"work_jacket"
const ROLLED_JACKET: StringName = &"rolled_jacket"
const WORK_VEST: StringName = &"work_vest"
const BENCH_APRON: StringName = &"bench_apron"
const COLLARED_SHIRT: StringName = &"collared_shirt"
const TOWN_COAT: StringName = &"town_coat"
const CARDIGAN: StringName = &"cardigan"
const ARCHIVE_COAT: StringName = &"archive_coat"
const BENCH_JACKET: StringName = &"bench_jacket"
const CHECKER_APRON: StringName = &"checker_apron"

## Every outfit, simplest first: each falls back to the one before it if its art is missing.
const ORDER: Array[StringName] = [
	FUR, FIELD, WOVEN, TOWN, BRONZE, CHECKED, IRON, LINEN, CIVIC, HOOD, GUILD, DOUBLET, SHOW_COAT,
	WAISTCOAT, WORK_COAT, WORK_JACKET, ROLLED_JACKET, WORK_VEST, BENCH_APRON,
	COLLARED_SHIRT, TOWN_COAT, CARDIGAN, ARCHIVE_COAT,
	BENCH_JACKET, CHECKER_APRON,
]

const SETTLED_ERA: int = 1
const BRONZE_ERA: int = 2
const IRON_ERA: int = 3
const CLASSICAL_ERA: int = 4
const MEDIEVAL_ERA: int = 5
const RENAISSANCE_ERA: int = 6
const ENLIGHTENMENT_ERA: int = 7
const INDUSTRIAL_ERA: int = 8
const ELECTRICAL_ERA: int = 9
const COMMUNICATIONS_ERA: int = 10
const INFORMATION_ERA: int = 11
const COMPUTING_ERA: int = 12
const WOVEN_ACHIEVEMENT: StringName = &"woven_cloth"
const BRONZE_ACHIEVEMENT: StringName = &"first_casting"
const IRON_ACHIEVEMENT: StringName = &"first_bloom"
const CIVIC_ACHIEVEMENT: StringName = &"the_square"
const GUILD_ACHIEVEMENT: StringName = &"guild_bench"

## Where each outfit's sheets live, `<look>.png` inside. The woven tunic keeps its original path.
const DIRS: Dictionary = {
	FUR: "res://assets/world/cave/villagers/",
	FIELD: "res://assets/world/settled/villagers/field/",
	WOVEN: "res://assets/world/settled/villagers/",
	TOWN: "res://assets/world/bronze/villagers/town/",
	BRONZE: "res://assets/world/bronze/villagers/fittings/",
	CHECKED: "res://assets/world/iron/villagers/checked/",
	IRON: "res://assets/world/iron/villagers/fittings/",
	LINEN: "res://assets/world/classical/villagers/linen/",
	CIVIC: "res://assets/world/classical/villagers/civic/",
	HOOD: "res://assets/world/medieval/villagers/hood/",
	GUILD: "res://assets/world/medieval/villagers/guild/",
	DOUBLET: "res://assets/world/renaissance/villagers/doublet/",
	SHOW_COAT: "res://assets/world/renaissance/villagers/show_coat/",
	WAISTCOAT: "res://assets/world/enlightenment/villagers/waistcoat/",
	WORK_COAT: "res://assets/world/enlightenment/villagers/work_coat/",
	WORK_JACKET: "res://assets/world/industrial/villagers/work_jacket/",
	ROLLED_JACKET: "res://assets/world/industrial/villagers/rolled_jacket/",
	WORK_VEST: "res://assets/world/electrical/villagers/work_vest/",
	BENCH_APRON: "res://assets/world/electrical/villagers/bench_apron/",
	COLLARED_SHIRT: "res://assets/world/communications/villagers/collared_shirt/",
	TOWN_COAT: "res://assets/world/communications/villagers/town_coat/",
	CARDIGAN: "res://assets/world/information/villagers/cardigan/",
	ARCHIVE_COAT: "res://assets/world/information/villagers/archive_coat/",
	BENCH_JACKET: "res://assets/world/computing/villagers/bench_jacket/",
	CHECKER_APRON: "res://assets/world/computing/villagers/checker_apron/",
}


## The finest outfit the world has earned: bench jackets and checker aprons in Computing;
## cardigans and archive coats in Information;
## shirts and coats in Communications;
## vests and aprons in Electrical; jackets in Industrial;
## long coats in Enlightenment;
## a doublet or show coat in the Renaissance;
## the hood or guild cape in the Medieval Age; a mantle
## once the Square is earned in the
## Classical Age, linen from the turn of that age, iron fittings once the first bloom is earned in
## the Iron Age, checked wool from the turn of that age, bronze fittings once the first casting is
## earned in the Bronze Age or later, town clothes from the turn of the Bronze Age, woven tunics once
## the cloth is woven in the Settled Age or later, field clothes from the turn of the Settled Age,
## else furs.
static func for_world(world: WorldState) -> StringName:
	if world.era_order >= COMPUTING_ERA:
		return CHECKER_APRON if world.has_achievement(&"a_stack_we_know") else BENCH_JACKET
	if world.era_order >= INFORMATION_ERA:
		return ARCHIVE_COAT if world.has_achievement(&"one_entry_two_room_books") else CARDIGAN
	if world.era_order >= COMMUNICATIONS_ERA:
		return TOWN_COAT if world.has_achievement(&"line_labels_match") else COLLARED_SHIRT
	if world.era_order >= ELECTRICAL_ERA:
		return BENCH_APRON if world.has_achievement(&"one_room_many_hands") else WORK_VEST
	if world.era_order >= INDUSTRIAL_ERA:
		return ROLLED_JACKET if world.has_achievement(&"room_at_the_bench") else WORK_JACKET
	if world.era_order >= ENLIGHTENMENT_ERA:
		return WORK_COAT if world.has_achievement(&"method_in_other_hands") else WAISTCOAT
	if world.era_order >= RENAISSANCE_ERA:
		return SHOW_COAT if world.has_achievement(&"open_demonstration") else DOUBLET
	if world.era_order >= MEDIEVAL_ERA:
		return GUILD if world.has_achievement(GUILD_ACHIEVEMENT) else HOOD
	if world.era_order >= CLASSICAL_ERA:
		if world.has_achievement(CIVIC_ACHIEVEMENT):
			return CIVIC
		return LINEN
	if world.era_order >= IRON_ERA:
		if world.has_achievement(IRON_ACHIEVEMENT):
			return IRON
		return CHECKED
	if world.era_order >= BRONZE_ERA:
		if world.has_achievement(BRONZE_ACHIEVEMENT):
			return BRONZE
		return TOWN
	if world.era_order >= SETTLED_ERA:
		if world.has_achievement(WOVEN_ACHIEVEMENT):
			return WOVEN
		return FIELD
	return FUR


## The sheet for `look` in `outfit`: `res://.../<look>.png`, or "" if there is no art.
static func sheet_path(outfit: StringName, look: StringName) -> String:
	var dir: String = DIRS.get(outfit, "")
	if dir.is_empty():
		return ""
	var path: String = "%s%s.png" % [dir, look]
	return path if ResourceLoader.exists(path) else ""
