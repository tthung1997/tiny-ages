class_name GatheringArt
extends RefCounted
## Procedural pixel-art backdrops for the gathering prototypes (Split the Log and Drift Fishing).
## Matches the Tiny Ages palette and chunky 1px-outlined style using snapped CanvasItem primitives
## so everything stays sharp at integer scales with no labels or dynamic gameplay elements.

# Universal outline and grass / forest-floor palette (from tools/art/lib.js & cave_strip.js).
const OUTLINE: Color = Color("2b2d42")
const GRASS_TOP: Color = Color("a4c35c")
const GRASS_HILITE: Color = Color("9bbb55")
const GRASS_MID: Color = Color("86a94c")
const GRASS_DARK: Color = Color("789a43")
const GRASS_DEEP: Color = Color("6d8f3b")
const GRASS_SHADE: Color = Color("5f8236")
const MOSS_DARK: Color = Color("336544")
const MOSS_MID: Color = Color("3f9a52")
const REED_TIP: Color = Color("c4dc82")
const DIRT_LIGHT: Color = Color("b89a6a")
const DIRT_MID: Color = Color("a98a58")
const DIRT_DARK: Color = Color("8f7447")
const DIRT_SHADE: Color = Color("745b36")
const FLOWER_YELLOW: Color = Color("ffe27a")
const FLOWER_WHITE: Color = Color("ffffff")

# Bark, cut end-grain, weathered timber, and warm split-face wood tones.
const BARK_DEEP: Color = Color("4a2e1b")
const BARK_DARK: Color = Color("6a4326")
const BARK_MID: Color = Color("8a5a36")
const BARK_LIGHT: Color = Color("a6703f")
const BARK_RIM: Color = Color("be854e")
const WOOD_CUT_HI: Color = Color("e8c488")
const WOOD_CUT_MID: Color = Color("d9a566")
const WOOD_HEART: Color = Color("cc9455")
const WOOD_CUT_RING: Color = Color("b67f45")
const STUMP_HI: Color = Color("b89668")
const STUMP_MID: Color = Color("9f7e52")
const STUMP_DARK: Color = Color("856741")
const STUMP_RING: Color = Color("6e5232")
const ALIGNED_BEVEL: Color = Color("f6dc8a")
const ALIGNED_GLINT: Color = Color("fff3c4")
const ALIGNED_WALL: Color = Color("9e5a2e")
const SOFT_SHADOW: Color = Color(0.17, 0.18, 0.26, 0.28)

# Forged iron and gleaming steel tones for the chopping axe and bench tools.
const STEEL_EDGE: Color = Color("eef5f6")
const STEEL_HI: Color = Color("cfdbe0")
const STEEL_MID: Color = Color("9eb0ba")
const STEEL_DARK: Color = Color("6f8190")
const IRON_HI: Color = Color("627080")
const IRON_MID: Color = Color("4a5464")
const IRON_DARK: Color = Color("383f4e")

# Shore sand, pebbles, driftwood, and flowing river water (from cave_strip.js & cave_pages.js).
const SAND_HI: Color = Color("efe3bb")
const SAND: Color = Color("e2d3a6")
const SAND_MID: Color = Color("d8c9a0")
const SAND_PACK: Color = Color("cdbd92")
const SAND_WET: Color = Color("b3a47e")
const BANK_EDGE: Color = Color("5a4630")
const ROCK_LIGHT: Color = Color("a8a5ae")
const ROCK_MID: Color = Color("8d8a93")
const ROCK_DARK: Color = Color("6f6c78")
const DRIFT_LIGHT: Color = Color("d8cbb0")
const DRIFT_MID: Color = Color("b9a88a")
const DRIFT_DARK: Color = Color("9a8a6e")

const WATER_FOAM: Color = Color("eef8fb")
const WATER_GLINT: Color = Color("bfe4ee")
const WATER_SPARKLE: Color = Color("8cc8e8")
const WATER_SHALLOW: Color = Color("7cc0d8")
const WATER_LIGHT: Color = Color("66aad4")
const WATER_MID: Color = Color("4f93c4")
const WATER_DEEP: Color = Color("3b79ad")
const WATER_CORE: Color = Color("336ea4")
const WATER_TROUGH: Color = Color("2f6fa8")
const WATER_SHADOW: Color = Color("25608f")
const WATER_PEBBLE: Color = Color("5a96bc")
const CURRENT_ROWS: Array[int] = [10, 13, 19, 24, 29, 36, 41, 46, 51, 54]
const FRAME_VIGNETTE: Color = Color(0.17, 0.18, 0.26, 0.24)

# Fixed overhead Drift Fishing anchor coordinates (352x64 river board).
const CREEL_CENTER: Vector2 = Vector2(24.0, 46.0)
const ROD_BASE: Vector2 = Vector2(15.0, 56.0)

# Underwater shallows, river-weed, submerged silhouette, woven creel, and gleaming fish tones.
const WATER_SHOAL: Color = Color("89c6cc")
const WATER_SHOAL_MID: Color = Color("6ab1c4")
const WATER_WEED_DARK: Color = Color("2d6d68")
const WATER_WEED_MID: Color = Color("3c8778")
const WATER_SIL_EDGE: Color = Color(0.11, 0.25, 0.39, 0.45)
const WATER_SIL_BODY: Color = Color(0.11, 0.27, 0.40, 0.86)
const WATER_SIL_CORE: Color = Color(0.08, 0.20, 0.32, 0.92)
const WATER_SIL_SHEEN: Color = Color(0.24, 0.48, 0.63, 0.75)

const CREEL_HI: Color = Color("e7c88d")
const CREEL_MID: Color = Color("cfa567")
const CREEL_DARK: Color = Color("a97d45")
const CREEL_SHADE: Color = Color("7d592e")

const FISH_SHEEN: Color = Color("f4fbff")
const FISH_SILVER_HI: Color = Color("d8eaf0")
const FISH_SILVER_MID: Color = Color("9ab8c8")
const FISH_BACK: Color = Color("4f748c")
const FISH_BACK_DARK: Color = Color("36546b")
const FISH_BELLY: Color = Color("f3ead0")
const FISH_FIN_MID: Color = Color("d59656")
const FISH_FIN_DARK: Color = Color("9f6636")
const FISH_TROUT_BACK: Color = Color("3b6f60")
const FISH_TROUT_MID: Color = Color("558d74")
const FISH_TROUT_STRIPE: Color = Color("df7b67")

# Hand-authored 1px river tug splash and tail wake frames (legend: d=shadow, m=mid,
# l=light, s=sparkle, g=glint, f=foam).
const _SPLASH_CYCLE: float = 0.48
const _WAKE_CYCLE: float = 0.40
const _SPLASH_KEYS: String = "dmlsgf"
const _SPLASH_PALETTE: Array[Color] = [
	WATER_SHADOW,
	WATER_MID,
	WATER_LIGHT,
	WATER_SPARKLE,
	WATER_GLINT,
	WATER_FOAM,
]
const _SPLASH_SMALL_OFFSET: Vector2i = Vector2i(-7, -10)
const _SPLASH_BIG_OFFSET: Vector2i = Vector2i(-10, -12)
const _WAKE_SMALL_OFFSET: Vector2i = Vector2i(11, -4)
const _WAKE_BIG_OFFSET: Vector2i = Vector2i(16, -4)

const _SPLASH_SMALL_FRAMES: Array = [
	[
		"............................",
		"............................",
		"............................",
		"...........ff...............",
		"......ff..fggf..f...........",
		".....fggffggggffg...........",
		"....gsssllllsslgf...........",
		"...mllllllssllllm...........",
		"..dmmmllllllllmmmd..........",
		"...dddmmmmmmmmddd...........",
		".....dddddddddd.............",
		"............................",
	],
	[
		"............................",
		"..............ff............",
		".......ff...ffggf...ff......",
		".....ffggfffggggff.fg.......",
		"....fggggffgssssggff...f....",
		"...gssssllllssssllggf.......",
		"..mllllllsssllllllslmm......",
		"..dmmmllllllmmllllllmmmd....",
		"...dddmmmmmmmmmmmmmmddd.....",
		".....ddddddd..dddddd........",
		"........dddd................",
		"............................",
	],
	[
		".................ff.........",
		".....f..........fg.....ff...",
		"..........fff..........gs...",
		".......fffgggff..ff.........",
		".....ffggssssggf..ggf.......",
		"....gsssllllllggf....ff.....",
		"...mllllllmmllslgm....s.....",
		"..dmmmllllllllllmmmd........",
		"...dddmmmmmmmmmmddd....g....",
		"......dddddddddd............",
		"............................",
		"............................",
	],
	[
		"............................",
		"............................",
		".....................ff.....",
		"......................s..f..",
		"...........ff...............",
		"......ff..fgggf....ff.......",
		"....ffggffgsssgg...ggf......",
		"...glllssllllllgg...s...ff..",
		"..dmmmllmmllllllmd......g...",
		"...dddmmddmmmmmmdd...gg.....",
		"......ddddddddddd...........",
		"............................",
	],
	[
		"............................",
		"............................",
		"............................",
		"............................",
		"............................",
		".........fff.....ff.........",
		".....ffggsssgg..fggf....f...",
		"....dmmlllllmmd.dmmgd..gg...",
		".....ddddddddd...ddd........",
		"..........fffg..............",
		"...........dddd.............",
		"............................",
	],
	[
		"............................",
		"............................",
		"............................",
		"............................",
		"............................",
		"............................",
		".......ggff.......ggg.......",
		".....ddssggd.....ddss.......",
		"...gg..ddd.........d........",
		"...dd......fffg.............",
		"............ddd.............",
		"............................",
	],
]

const _SPLASH_BIG_FRAMES: Array = [
	[
		"..................................",
		"..................................",
		"..................................",
		"..................................",
		".............fff..................",
		"........ff..fgggf...ff............",
		"......ffggffgggggffggf............",
		".....gssssllllssssllggf...........",
		"....mllllllssslllllllsmm..........",
		"...dmmmllllllmmllllllmmmd.........",
		"....dddmmmmmmmmmmmmmmddd..........",
		"......ddddddd..ddddddd............",
		".........dddd.....................",
		"..................................",
	],
	[
		"..................................",
		"................fff...............",
		"........ff....ffgggf....ff........",
		"......ffggffffggggggf..fgf........",
		".....fggggffggssssgggfff...ff.....",
		"....gssssllllssssllllggff.........",
		"...mllllllsssllllllssllgmf........",
		"..dmmmllllllmmllllllmmllmmms......",
		"..ddmmmllllmmmmllllllmmmmmd.......",
		"...dddmmmmmmmmmmmmmmmmmmddd.......",
		".....dddddddd..dddddddddd.........",
		"........dddd....dddd..............",
		"..................................",
		"..................................",
	],
	[
		"....................ff............",
		".....ff............fgs.....ff.....",
		"............fff............gs.....",
		"........fffggggff...ff............",
		"......ffggssssgggf..ggf...........",
		".....gssssllllllggf....ff.........",
		"....mllllllmmlllsgmf....gs...f....",
		"...dmmmllllllllllmmmd........s....",
		"....dddmmmmmmmmmmmmmddd...........",
		"......ddddddddddddddd...gg........",
		".........dddd.dddd................",
		"..................................",
		"..................................",
		"..................................",
	],
	[
		"..................................",
		"..................................",
		"........................ff........",
		".........................s....f...",
		".............fff..................",
		".......ff...fgggf.....ff..........",
		".....ffggfffgssssgf...ggf.........",
		"....glllssllllllllgg...s....ff....",
		"...dmmmllmmlllllllmmmd.......g....",
		"....dddmmmddmmmmmmmddd...gg.......",
		".......dddddddddddd.......d.......",
		"..................................",
		"..................................",
		"..................................",
	],
	[
		"..................................",
		"..................................",
		"..................................",
		"..................................",
		"..................................",
		"..................................",
		"...........ffff.....fff...........",
		"......ffgggssssgg..fgggf....ff....",
		".....dmmlllllllmmd.dmmggd..gg.....",
		"......dddddddddd....dddd..........",
		".............ffffg................",
		"..............dddd................",
		"..................................",
		"..................................",
	],
	[
		"..................................",
		"..................................",
		"..................................",
		"..................................",
		"..................................",
		"..................................",
		"..................................",
		".........ggfff.......ggg..........",
		".......ddssgggd.....ddss..........",
		"....gg...dddd........dd...........",
		"....dd..........ggff..............",
		".................ddd..............",
		"..................................",
		"..................................",
	],
]

const _WAKE_FRAMES: Array = [
	[
		"..............",
		"..ffg.........",
		".dssgl........",
		"...dd..gs.....",
		"........d.....",
		"..............",
		"....gs........",
		".....dd.......",
		"..............",
	],
	[
		"..............",
		"....ggf.......",
		"...dssg.......",
		".....dd.......",
		"..gsl.........",
		"..ddd..gs.....",
		"........d.....",
		"..............",
		"..............",
	],
	[
		"..............",
		".......gs.....",
		"........d.....",
		"..............",
		"....gs........",
		"..ffg.d.......",
		".dssgl........",
		"...ddd........",
		"..............",
	],
	[
		"..............",
		"..............",
		"..............",
		"..gs..........",
		"...dd.........",
		".....ggf......",
		"....dssg..g...",
		"......dd......",
		"..............",
	],
]

static var _splash_run_cache: Dictionary = {}


## Draws the overhead woodland chopping station: clearing floor, rustic workbench,
## pile of uncut rounds on the left, weathered chopping stump in the center, and
## timber stacking rails on the right for split firewood.
static func wood(canvas: CanvasItem, at: Vector2, width: float, height: float) -> void:
	if canvas == null or width < 48.0 or height < 24.0:
		return
	var o: Vector2 = at.floor()
	var w: int = floori(width)
	var h: int = floori(height)
	var cx: int = floori(width * 0.5)
	var cy: int = mini(37, h - 18)
	_draw_wood_clearing(canvas, o, w, h, cx, cy)
	_draw_overhead_canopy(canvas, o, w, h)
	if cx - 154 >= 8:
		_draw_overhead_workbench(canvas, o, cx - 154, 15)
	if cx - 106 >= 12:
		_draw_uncut_rounds_pile(canvas, o, cx - 80, 34)
	_draw_split_rack(canvas, o, cx + 50, w)
	_draw_overhead_stump(canvas, o, cx, cy)
	_draw_stump_woodchips(canvas, o, w, h, cx, cy)
	_draw_pixel_frame(canvas, o, w, h)


## Draws up to six freshly split overhead firewood billets stacked to the right of board center.
static func split_wood(canvas: CanvasItem, face_x: int, count: int) -> void:
	if canvas == null or count <= 0:
		return
	var offsets: Array[Vector2i] = [
		Vector2i(53, 44),
		Vector2i(76, 45),
		Vector2i(99, 43),
		Vector2i(59, 32),
		Vector2i(82, 33),
		Vector2i(104, 31),
	]
	var total: int = mini(count, 6)
	for piece: int in range(total):
		var pos: Vector2i = offsets[piece]
		_draw_split_billet(canvas, Vector2(float(face_x + pos.x), float(pos.y)), piece)


## Draws the active overhead cut log round at center, with concentric growth rings, rough bark,
## natural grain fissure at center.x + mark_x, split-apart animation (split 0..1, -1 intact),
## and rise/scale entrance (appearance 0..1).
static func draw_chop_log(
	canvas: CanvasItem,
	center: Vector2,
	mark_x: int,
	tolerance: int,
	aligned: bool,
	split: float,
	appearance: float,
) -> void:
	if canvas == null:
		return
	var c: Vector2 = center.floor()
	var cut_x: int = clampi(mark_x, -12, 12)
	if split >= 0.0:
		_draw_splitting_log(canvas, c, cut_x, split)
		return
	var app: float = clampf(appearance, 0.0, 1.0)
	if app <= 0.01:
		return
	var ease_out: float = 1.0 - pow(1.0 - app, 3.0)
	var scale: float = lerpf(0.62, 1.0, ease_out)
	var rise_y: float = roundf((1.0 - ease_out) * 5.0)
	var alpha: float = clampf(app * 2.2, 0.0, 1.0)
	var rx_bark: float = 22.0 * scale
	var ry_bark: float = 16.0 * scale
	var lc: Vector2 = Vector2(c.x, c.y + rise_y)
	_draw_pixel_ellipse(
		canvas, Vector2.ZERO, lc.x + 2.0, lc.y + 2.0,
		rx_bark + 1.5, ry_bark + 1.0, _fade(SOFT_SHADOW, alpha),
	)
	_draw_log_body(canvas, lc.x, lc.y, rx_bark, ry_bark, 0, cut_x, 0.0, alpha)
	var scaled_mark: int = roundi(float(cut_x) * scale)
	_draw_log_fissure(
		canvas, lc.x, lc.y, rx_bark, ry_bark, scaled_mark, tolerance, aligned, alpha,
	)


## Draws the overhead woodcutter's splitting axe with its cutting blade centered at tip
## and forged iron head and hickory handle extending upward (clipped cleanly at board top y=1).
static func draw_chop_axe(canvas: CanvasItem, tip: Vector2) -> void:
	if canvas == null:
		return
	var tx: int = roundi(tip.x)
	var ty: int = roundi(tip.y)
	_draw_axe_shadow(canvas, tx, ty)
	_draw_axe_handle(canvas, tx, ty)
	_draw_axe_head(canvas, tx, ty)


## Draws the Drift Fishing backdrop: a left-to-right flowing blue river with underwater shallows,
## readable current, grassy sandy banks, and a compact left bank + wooden dock.
static func river(canvas: CanvasItem, at: Vector2, width: float, height: float) -> void:
	if canvas == null or width < 48.0 or height < 24.0:
		return
	var o: Vector2 = Vector2(floorf(at.x), floorf(at.y))
	var w: int = int(floorf(width))
	var h: int = int(floorf(height))
	var water_t: int = 7
	var water_b: int = h - 7
	if water_b <= water_t + 4:
		return

	_draw_river_water(canvas, o, w, water_t, water_b)
	_draw_river_shallows(canvas, o, w, water_t, water_b)
	_draw_river_top_bank(canvas, o, w, water_t)
	_draw_river_bottom_bank(canvas, o, w, h, water_b)
	_draw_river_left_dock(canvas, o, w, h, water_t, water_b)
	_draw_river_edge_corners(canvas, o, w, h, water_t, water_b)
	_draw_pixel_frame(canvas, o, w, h)


## Only the water highlights are redrawn as the current advances.
static func draw_river_current(canvas: CanvasItem, width: float, frame: int) -> void:
	var right: int = floori(width) - 9
	for row: int in CURRENT_ROWS:
		var near_bank: bool = row < 15 or row > 49
		var left: int = 53 if row > 35 else 31
		var span: int = right - left
		var stride: int = 37 if near_bank else 48
		var speed: int = 1 if near_bank else 2
		if span <= 0:
			continue
		for index: int in range(ceili(float(span) / stride)):
			var seed: int = _hash(index * 23, row)
			var length: int = 7 + seed % 14
			var x: int = posmod(index * stride + seed % 19 + frame * (speed + seed % 2), span)
			var y: int = row + int(posmod(frame + seed, 18) >= 9)
			var shade: Color = Color(WATER_SPARKLE, 0.22 if near_bank else 0.44)
			_draw_current_streak(canvas, left, span, x, y, length, shade)
			_draw_current_streak(canvas, left, span, x + 3, y + 1,
				length - 5, Color(WATER_TROUGH, 0.48))
			if seed % 4 == 0:
				_draw_current_streak(canvas, left, span, x + 2, y,
					length / 3, Color(WATER_GLINT, 0.54))


static func _draw_current_streak(
	canvas: CanvasItem, left: int, span: int, x: int, y: int, length: int, shade: Color,
) -> void:
	var offset: int = posmod(x, span)
	var first: int = mini(length, span - offset)
	_px_rect(canvas, Vector2.ZERO, left + offset, y, first, 1, shade)
	if first < length:
		_px_rect(canvas, Vector2.ZERO, left, y, mini(length - first, span), 1, shade)


## Draws the angled wooden fishing rod anchored at ROD_BASE (15, 56), flexing smoothly rightward
## as bend increases from 0.0 (relaxed) to 1.0 (heavy fish pull), and returns the current rod tip
## pixel coordinate where the fishing line attaches.
static func draw_fishing_rod(canvas: CanvasItem, bend: float) -> Vector2:
	var b: float = clampf(bend, 0.0, 1.0)
	var p0: Vector2 = ROD_BASE
	var p1: Vector2 = Vector2(lerpf(19.0, 22.0, b), lerpf(34.0, 25.0, b))
	var arc_lift: float = 4.0 * b * (1.0 - b)
	var p2: Vector2 = Vector2(
		lerpf(34.0, 47.0, b) + 1.5 * arc_lift,
		lerpf(15.0, 29.0, b) - 2.5 * arc_lift,
	)
	var tip: Vector2 = p2.round()
	if canvas == null:
		return tip
	_draw_rod_curve(canvas, p0, p1, p2, tip)
	return tip


## Draws a left-facing river fish centered at `at`: a sleek dark underwater silhouette when
## airborne is false, or a crisp 1px-outlined gleaming fish with wet sheen and distinct palette
## (silvery dace vs speckled prize trout when big is true) when airborne is true.
static func draw_fishing_fish(
	canvas: CanvasItem, at: Vector2, big: bool, airborne: bool, pixel_scale: int = 2,
) -> void:
	if canvas == null:
		return
	canvas.draw_set_transform(at.round(), 0.0, Vector2.ONE * pixel_scale)
	if airborne:
		if big:
			_draw_air_big_fish(canvas, 0, 0)
		else:
			_draw_air_small_fish(canvas, 0, 0)
	else:
		if big:
			_draw_water_big_fish(canvas, 0, 0)
		else:
			_draw_water_small_fish(canvas, 0, 0)
	canvas.draw_set_transform(Vector2.ZERO)


## Hand-drawn pixel-art tug splash: a low asymmetric burst of connected water and jagged foam
## at the fish's flank, outward droplet flick, flattened foam streaks, and a restrained tail wake.
static func draw_tug_splash(canvas: CanvasItem, at: Vector2, time: float, big: bool) -> void:
	if canvas == null:
		return
	var origin: Vector2 = at.round()
	var wake_count: int = _WAKE_FRAMES.size()
	var wake_index: int = int(floorf(fposmod(time, _WAKE_CYCLE) / _WAKE_CYCLE
		* float(wake_count))) % wake_count
	var wake_offset: Vector2i = _WAKE_BIG_OFFSET if big else _WAKE_SMALL_OFFSET
	_draw_pixel_frame_runs(
		canvas,
		origin + Vector2(float(wake_offset.x), float(wake_offset.y)),
		&"wake",
		wake_index,
		_WAKE_FRAMES,
	)
	var frames: Array = _SPLASH_BIG_FRAMES if big else _SPLASH_SMALL_FRAMES
	var splash_count: int = frames.size()
	var splash_index: int = int(floorf(fposmod(time, _SPLASH_CYCLE) / _SPLASH_CYCLE
		* float(splash_count))) % splash_count
	var splash_offset: Vector2i = _SPLASH_BIG_OFFSET if big else _SPLASH_SMALL_OFFSET
	_draw_pixel_frame_runs(
		canvas,
		origin + Vector2(float(splash_offset.x), float(splash_offset.y)),
		&"big" if big else &"small",
		splash_index,
		frames,
	)


static func _draw_pixel_frame_runs(
	canvas: CanvasItem, origin: Vector2, key: StringName, frame_index: int, frames: Array,
) -> void:
	var cache_key: String = "%s:%d" % [key, frame_index]
	var runs: PackedInt32Array
	if _splash_run_cache.has(cache_key):
		runs = _splash_run_cache[cache_key]
	else:
		runs = _compile_pixel_runs(frames[frame_index])
		_splash_run_cache[cache_key] = runs
	var count: int = runs.size()
	var i: int = 0
	while i < count:
		_px_rect(
			canvas,
			origin,
			runs[i],
			runs[i + 1],
			runs[i + 2],
			1,
			_SPLASH_PALETTE[runs[i + 3]],
		)
		i += 4


static func _compile_pixel_runs(rows: Array) -> PackedInt32Array:
	var runs: PackedInt32Array = PackedInt32Array()
	for y: int in rows.size():
		var row: String = rows[y]
		var width: int = row.length()
		var x: int = 0
		while x < width:
			var glyph: String = row[x]
			var color_index: int = _SPLASH_KEYS.find(glyph)
			if color_index < 0:
				x += 1
				continue
			var run_end: int = x + 1
			while run_end < width and row[run_end] == glyph:
				run_end += 1
			runs.append(x)
			runs.append(y)
			runs.append(run_end - x)
			runs.append(color_index)
			x = run_end
	return runs


## Draws the woven willow fishing creel centered at CREEL_CENTER (24, 46) on the left dock.
## Keeps the exact same position whether caught is false (open empty slot) or true (fish tail
## peeking out of the slot). Called by the board above water and other overlays.
static func draw_fishing_creel(canvas: CanvasItem, caught: bool) -> void:
	if canvas == null:
		return
	var cx: int = roundi(CREEL_CENTER.x)
	var cy: int = roundi(CREEL_CENTER.y)
	_draw_creel_body(canvas, cx, cy)
	if caught:
		_draw_creel_caught_tail(canvas, cx, cy)


# ---- Split the Log helpers (overhead chopping station) -----------------------------------------

static func _draw_wood_clearing(
	canvas: CanvasItem, o: Vector2, w: int, h: int, cx: int, cy: int,
) -> void:
	# Overhead mossy meadow border framing the woodland clearing.
	_px_rect(canvas, o, 0, 0, w, h, GRASS_DARK)
	_px_rect(canvas, o, 0, 0, w, 6, GRASS_MID)
	_px_rect(canvas, o, 0, h - 6, w, 6, GRASS_DEEP)
	_px_rect(canvas, o, 0, 0, 10, h, GRASS_DEEP)
	_px_rect(canvas, o, w - 10, 0, 10, h, GRASS_DEEP)

	# Warm trampled-earth work clearing across the center, leaving grass margins.
	var dirt_l: int = 12
	var dirt_w: int = maxi(24, w - 24)
	_px_rect(canvas, o, dirt_l + 6, 5, dirt_w - 12, h - 10, DIRT_DARK)
	_px_rect(canvas, o, dirt_l + 2, 8, dirt_w - 4, h - 16, DIRT_MID)
	_px_rect(canvas, o, dirt_l + 10, 6, dirt_w - 20, h - 12, DIRT_MID)
	_px_rect(canvas, o, dirt_l + 18, 9, dirt_w - 36, h - 18, DIRT_LIGHT)

	# Soft darker workpad around the central stump so the log and axe read crisply.
	_draw_pixel_ellipse(canvas, o, float(cx), float(cy), 52.0, 27.0, DIRT_MID)
	_draw_pixel_ellipse(canvas, o, float(cx), float(cy), 44.0, 24.0, DIRT_DARK)

	# Ordered pixel dither along top and bottom grass-to-dirt edges.
	for x: int in range(dirt_l + 4, dirt_l + dirt_w - 4, 2):
		if _hash(x, 3) % 3 != 0:
			_px_rect(canvas, o, x, 5, 1, 1, GRASS_DARK)
		if _hash(x, 7) % 2 == 0:
			_px_rect(canvas, o, x + 1, 6, 1, 1, DIRT_DARK)
		if _hash(x, 11) % 3 != 0:
			_px_rect(canvas, o, x, h - 6, 1, 1, GRASS_DEEP)
		if _hash(x, 13) % 2 == 0:
			_px_rect(canvas, o, x + 1, h - 7, 1, 1, DIRT_DARK)

	# Grass blades, tiny wildflowers, and mossy pebbles around the perimeter.
	for x: int in range(4, w - 4, 7):
		var ty: int = 1 + (_hash(x, 19) % 3)
		_px_rect(canvas, o, x, ty, 1, 2, GRASS_HILITE if (x % 2 == 0) else GRASS_SHADE)
		var by: int = h - 4 + (_hash(x, 23) % 2)
		_px_rect(canvas, o, x + 1, by, 1, 2, GRASS_HILITE if (x % 3 == 0) else GRASS_SHADE)
		if _hash(x, 29) % 9 == 0 and (x < cx - 34 or x > cx + 34):
			var fy: int = 2 if (x % 2 == 0) else h - 4
			var fcol: Color = FLOWER_YELLOW if (_hash(x, 31) % 2 == 0) else FLOWER_WHITE
			_px_rect(canvas, o, x + 2, fy, 1, 1, fcol)
			_px_rect(canvas, o, x + 2, fy + 1, 1, 1, MOSS_DARK)

	# Subtle earthen pebble flecks in the clearing floor.
	for x: int in range(20, w - 20, 17):
		var py: int = 10 + (_hash(x, 37) % maxi(1, h - 20))
		if absi(x - cx) < 42 and absi(py - cy) < 25:
			continue
		_px_rect(canvas, o, x, py, 2, 1, DIRT_DARK)
		if _hash(x, 41) % 3 == 0:
			_px_rect(canvas, o, x, py, 1, 1, ROCK_MID)


static func _draw_overhead_canopy(canvas: CanvasItem, o: Vector2, w: int, h: int) -> void:
	# Rounded overhead shrub/canopy clusters tucked into the four corners.
	var clusters: Array[Vector3i] = [
		Vector3i(7, 7, 8),
		Vector3i(16, 4, 6),
		Vector3i(6, h - 7, 7),
		Vector3i(w - 8, 7, 8),
		Vector3i(w - 17, 4, 6),
		Vector3i(w - 7, h - 7, 7),
	]
	for cl: Vector3i in clusters:
		var rx: float = float(cl.z)
		var ry: float = float(cl.z) * 0.78
		_draw_pixel_ellipse(canvas, o, float(cl.x) + 2.0, float(cl.y) + 2.0, rx, ry, SOFT_SHADOW)
		_draw_pixel_ellipse(canvas, o, float(cl.x), float(cl.y), rx, ry, OUTLINE)
		_draw_pixel_ellipse(canvas, o, float(cl.x), float(cl.y), rx - 1.0, ry - 1.0, MOSS_DARK)
		_draw_pixel_ellipse(
			canvas, o, float(cl.x) - 1.0, float(cl.y) - 1.0, rx - 2.0, ry - 2.0, MOSS_MID,
		)
		_draw_pixel_ellipse(
			canvas, o, float(cl.x) - 2.0, float(cl.y) - 2.0,
			maxf(1.5, rx * 0.48), maxf(1.2, ry * 0.45), GRASS_TOP,
		)

	# Small mossy stone tucked near the far-right clearing rim.
	if w >= 260:
		var sx: int = w - 23
		var sy: int = 38
		_draw_pixel_ellipse(canvas, o, float(sx) + 1.0, float(sy) + 1.0, 6.0, 4.5, SOFT_SHADOW)
		_draw_pixel_ellipse(canvas, o, float(sx), float(sy), 5.5, 4.0, OUTLINE)
		_draw_pixel_ellipse(canvas, o, float(sx), float(sy), 4.5, 3.0, ROCK_DARK)
		_draw_pixel_ellipse(canvas, o, float(sx) - 0.5, float(sy) - 0.5, 3.5, 2.2, ROCK_MID)
		_px_rect(canvas, o, sx - 2, sy - 2, 3, 1, ROCK_LIGHT)


static func _draw_overhead_workbench(canvas: CanvasItem, o: Vector2, x: int, y: int) -> void:
	# Chunky overhead timber workbench (36x35) with three planks, dowel pegs, whetstone, and wedge.
	var bw: int = 36
	var bh: int = 35
	_px_rect(canvas, o, x + 2, y + 2, bw, bh, SOFT_SHADOW)
	_px_rect(canvas, o, x, y, bw, bh, OUTLINE)
	_px_rect(canvas, o, x + 1, y + 1, bw - 2, bh - 2, BARK_MID)

	# Three vertical overhead planks with upper-left sunlit bevels and dark plank seams.
	for i: int in range(3):
		var px: int = x + 1 + i * 11
		var pw: int = 10 if i < 2 else 12
		_px_rect(canvas, o, px, y + 1, pw, bh - 2, BARK_LIGHT if i == 0 else BARK_MID)
		_px_rect(canvas, o, px, y + 1, pw, 2, BARK_RIM if i < 2 else BARK_LIGHT)
		_px_rect(canvas, o, px, y + bh - 3, pw, 2, BARK_DARK)
		_px_rect(canvas, o, px + pw - 1, y + 1, 1, bh - 2, BARK_DARK)
		if i < 2:
			_px_rect(canvas, o, px + pw, y + 1, 1, bh - 2, BARK_DEEP)
		# Pegged joinery dowels top and bottom.
		_px_rect(canvas, o, px + 4, y + 4, 2, 2, BARK_DEEP)
		_px_rect(canvas, o, px + 4, y + bh - 6, 2, 2, BARK_DEEP)

	# End-grain cross-cleats peeking subtly on left and right edges.
	_px_rect(canvas, o, x + 1, y + 6, bw - 2, 1, BARK_DARK)
	_px_rect(canvas, o, x + 1, y + bh - 7, bw - 2, 1, BARK_DARK)

	# Overhead grey whetstone resting on the upper-left plank.
	_px_rect(canvas, o, x + 5, y + 9, 11, 7, SOFT_SHADOW)
	_px_rect(canvas, o, x + 4, y + 8, 11, 7, OUTLINE)
	_px_rect(canvas, o, x + 5, y + 9, 9, 5, ROCK_MID)
	_px_rect(canvas, o, x + 5, y + 9, 8, 2, ROCK_LIGHT)
	_px_rect(canvas, o, x + 6, y + 12, 7, 2, ROCK_DARK)
	_px_rect(canvas, o, x + 7, y + 10, 4, 1, STEEL_HI)

	# Small forged iron splitting wedge & coiled cord on the lower half of the bench.
	_px_rect(canvas, o, x + 20, y + 10, 9, 13, SOFT_SHADOW)
	_px_rect(canvas, o, x + 19, y + 9, 9, 13, OUTLINE)
	_px_rect(canvas, o, x + 20, y + 10, 7, 3, IRON_MID)
	_px_rect(canvas, o, x + 20, y + 10, 4, 2, IRON_HI)
	_px_rect(canvas, o, x + 20, y + 13, 7, 5, STEEL_MID)
	_px_rect(canvas, o, x + 20, y + 13, 3, 5, STEEL_HI)
	_px_rect(canvas, o, x + 25, y + 13, 2, 5, STEEL_DARK)
	_px_rect(canvas, o, x + 21, y + 18, 5, 3, STEEL_EDGE)

	# Small coil of pale hemp rope on bottom-left corner of the bench.
	_draw_pixel_ellipse(canvas, o, float(x + 11), float(y + 24), 5.5, 4.5, OUTLINE)
	_draw_pixel_ellipse(canvas, o, float(x + 11), float(y + 24), 4.5, 3.5, SAND_MID)
	_draw_ellipse_ring(canvas, o, float(x + 11), float(y + 24), 3.0, 2.2, SAND_WET)
	_px_rect(canvas, o, x + 10, y + 23, 2, 2, BARK_DARK)

	# Tiny golden wood shavings on the bench surface.
	_px_rect(canvas, o, x + 24, y + 25, 3, 1, WOOD_CUT_HI)
	_px_rect(canvas, o, x + 21, y + 27, 2, 1, WOOD_CUT_MID)
	_px_rect(canvas, o, x + 27, y + 27, 2, 1, WOOD_CUT_HI)


static func _draw_uncut_rounds_pile(canvas: CanvasItem, o: Vector2, cx: int, cy: int) -> void:
	# Decorative overhead cluster of five stacked uncut log rounds on the left staging pad.
	_draw_pixel_ellipse(canvas, o, float(cx), float(cy) + 2.0, 30.0, 21.0, DIRT_DARK)
	# Four base rounds plus one smaller round stacked slightly atop the center.
	_draw_small_overhead_round(canvas, o, cx - 14, cy - 10, 10.5, 8.5)
	_draw_small_overhead_round(canvas, o, cx + 10, cy - 11, 9.5, 7.5)
	_draw_small_overhead_round(canvas, o, cx - 10, cy + 9, 11.5, 8.5)
	_draw_small_overhead_round(canvas, o, cx + 14, cy + 8, 9.5, 7.5)
	_draw_small_overhead_round(canvas, o, cx + 1, cy - 1, 9.0, 7.0)


static func _draw_small_overhead_round(
	canvas: CanvasItem, o: Vector2, cx: int, cy: int, rx: float, ry: float,
) -> void:
	var fcx: float = float(cx)
	var fcy: float = float(cy)
	_draw_pixel_ellipse(canvas, o, fcx + 2.0, fcy + 2.0, rx + 0.5, ry + 0.5, SOFT_SHADOW)
	_draw_pixel_ellipse(canvas, o, fcx, fcy, rx + 1.0, ry + 1.0, OUTLINE)
	_draw_pixel_ellipse(canvas, o, fcx, fcy, rx, ry, BARK_DARK)
	_draw_pixel_ellipse(canvas, o, fcx - 0.5, fcy - 0.5, rx - 0.5, ry - 0.5, BARK_MID)
	_draw_pixel_ellipse(canvas, o, fcx + 0.5, fcy + 0.5, rx - 1.5, ry - 1.3, BARK_DEEP)
	_draw_pixel_ellipse(canvas, o, fcx, fcy, rx - 2.0, ry - 1.8, WOOD_CUT_MID)
	_draw_pixel_ellipse(canvas, o, fcx - 0.8, fcy - 0.6, rx - 3.0, ry - 2.6, WOOD_CUT_HI)
	_draw_ellipse_ring(
		canvas, o, fcx - 0.5, fcy - 0.3, (rx - 2.0) * 0.64, (ry - 1.8) * 0.64, WOOD_CUT_RING,
	)
	_px_rect(canvas, o, cx - 1, cy, 2, 1, BARK_DARK)


static func _draw_split_rack(canvas: CanvasItem, o: Vector2, x0: int, w: int) -> void:
	# Overhead pair of weathered timber sleeper rails with four corner stakes for split firewood.
	var rw: int = mini(78, w - x0 - 16)
	if rw < 34:
		return
	var rail_ys: Array[int] = [30, 43]
	for ry: int in rail_ys:
		_px_rect(canvas, o, x0 + 2, ry + 2, rw, 5, SOFT_SHADOW)
		_px_rect(canvas, o, x0, ry, rw, 5, OUTLINE)
		_px_rect(canvas, o, x0 + 1, ry + 1, rw - 2, 3, BARK_DARK)
		_px_rect(canvas, o, x0 + 1, ry + 1, rw - 2, 1, BARK_MID)
		for sx: int in range(x0 + 8, x0 + rw - 6, 15):
			_px_rect(canvas, o, sx, ry + 2, 4, 1, BARK_DEEP)

	# Four round wooden corner pegs viewed from overhead.
	var pegs: Array[Vector2i] = [
		Vector2i(x0 + 2, 27),
		Vector2i(x0 + rw - 3, 27),
		Vector2i(x0 + 2, 50),
		Vector2i(x0 + rw - 3, 50),
	]
	for p: Vector2i in pegs:
		_draw_pixel_ellipse(canvas, o, float(p.x) + 1.0, float(p.y) + 1.0, 3.0, 3.0, SOFT_SHADOW)
		_draw_pixel_ellipse(canvas, o, float(p.x), float(p.y), 3.0, 3.0, OUTLINE)
		_draw_pixel_ellipse(canvas, o, float(p.x), float(p.y), 2.0, 2.0, WOOD_CUT_MID)
		_px_rect(canvas, o, p.x - 1, p.y - 1, 1, 1, WOOD_CUT_HI)


static func _draw_overhead_stump(canvas: CanvasItem, o: Vector2, cx: int, cy: int) -> void:
	# Massive weathered overhead chopping stump with flared roots, moss patches, and old axe scars.
	var fcx: float = float(cx)
	var fcy: float = float(cy)
	_draw_pixel_ellipse(canvas, o, fcx + 3.0, fcy + 3.0, 37.0, 24.5, SOFT_SHADOW)

	# Six gnarled overhead roots flaring outward (kept clear of top axe path and bottom frame).
	var roots: Array[Vector4] = [
		Vector4(-32.0, -9.0, 8.0, 4.5),
		Vector4(-31.0, 12.0, 9.0, 4.5),
		Vector4(32.0, -8.0, 8.0, 4.5),
		Vector4(31.0, 12.0, 9.0, 4.5),
		Vector4(-10.0, 19.5, 7.5, 3.5),
		Vector4(14.0, 19.5, 7.5, 3.5),
	]
	for r: Vector4 in roots:
		var rx: float = fcx + r.x
		var ry: float = fcy + r.y
		_draw_pixel_ellipse(canvas, o, rx + 2.0, ry + 2.0, r.z, r.w, SOFT_SHADOW)
		_draw_pixel_ellipse(canvas, o, rx, ry, r.z, r.w, OUTLINE)
		_draw_pixel_ellipse(canvas, o, rx, ry, r.z - 1.0, r.w - 1.0, BARK_DARK)
		_draw_pixel_ellipse(canvas, o, rx - 1.0, ry - 1.0, r.z - 2.5, r.w - 2.0, BARK_MID)

	# Main stump body and weathered cut top.
	_draw_pixel_ellipse(canvas, o, fcx, fcy, 35.0, 23.0, OUTLINE)
	_draw_pixel_ellipse(canvas, o, fcx, fcy, 34.0, 22.0, BARK_DEEP)
	_draw_pixel_ellipse(canvas, o, fcx - 0.8, fcy - 0.8, 33.2, 21.2, BARK_DARK)
	_draw_pixel_ellipse(canvas, o, fcx - 1.6, fcy - 1.4, 31.8, 20.0, BARK_MID)

	# Weathered aged wood face (deliberately muted so the fresh active log pops cleanly on top).
	_draw_pixel_ellipse(canvas, o, fcx, fcy, 29.8, 18.8, STUMP_DARK)
	_draw_pixel_ellipse(canvas, o, fcx - 0.8, fcy - 0.6, 28.5, 17.8, STUMP_MID)
	_draw_pixel_ellipse(canvas, o, fcx - 3.0, fcy - 2.2, 21.0, 12.5, STUMP_HI)

	# Subtle weathered stump growth rings and old chopping scars.
	_draw_ellipse_ring(canvas, o, fcx - 1.0, fcy, 25.0, 15.4, STUMP_RING)
	_draw_ellipse_ring(canvas, o, fcx - 1.0, fcy, 18.0, 11.0, STUMP_RING)
	_draw_ellipse_ring(canvas, o, fcx - 1.0, fcy, 10.5, 6.5, STUMP_RING)

	# Old axe gouges across the stump top (visible around the log and revealed on split!).
	_px_rect(canvas, o, cx - 26, cy - 3, 1, 7, STUMP_RING)
	_px_rect(canvas, o, cx + 25, cy - 5, 1, 8, STUMP_RING)
	_px_rect(canvas, o, cx - 7, cy - 15, 1, 5, STUMP_RING)
	_px_rect(canvas, o, cx + 8, cy + 10, 1, 6, STUMP_RING)
	_px_rect(canvas, o, cx - 2, cy - 8, 1, 15, STUMP_RING)
	_px_rect(canvas, o, cx + 3, cy - 5, 1, 11, STUMP_RING)
	_px_rect(canvas, o, cx - 1, cy - 7, 1, 12, STUMP_HI)

	# Tiny moss tufts clinging to the upper-left and lower-left stump bark crevices.
	_px_rect(canvas, o, cx - 32, cy - 9, 4, 2, MOSS_DARK)
	_px_rect(canvas, o, cx - 31, cy - 9, 2, 1, MOSS_MID)
	_px_rect(canvas, o, cx - 28, cy + 13, 5, 2, MOSS_DARK)
	_px_rect(canvas, o, cx - 27, cy + 13, 3, 1, MOSS_MID)
	_px_rect(canvas, o, cx + 26, cy + 12, 4, 2, MOSS_DARK)
	_px_rect(canvas, o, cx + 27, cy + 12, 2, 1, MOSS_MID)


static func _draw_stump_woodchips(
	canvas: CanvasItem, o: Vector2, w: int, h: int, cx: int, cy: int,
) -> void:
	# Scattered woodchips and golden sawdust around the chopping stump.
	var chips: Array[Vector3i] = [
		Vector3i(-43, -15, 0),
		Vector3i(-46, 5, 1),
		Vector3i(-38, 21, 0),
		Vector3i(-24, 23, 2),
		Vector3i(42, -14, 1),
		Vector3i(45, 7, 0),
		Vector3i(37, 21, 2),
		Vector3i(22, 23, 0),
		Vector3i(-35, -21, 1),
		Vector3i(35, -20, 0),
		Vector3i(-51, -4, 2),
		Vector3i(48, -3, 1),
	]
	for ch: Vector3i in chips:
		var px: int = cx + ch.x
		var py: int = cy + ch.y
		if px < 4 or px > w - 6 or py < 4 or py > h - 5:
			continue
		var col: Color = WOOD_CUT_HI if ch.z == 0 else (WOOD_CUT_MID if ch.z == 1 else BARK_LIGHT)
		_px_rect(canvas, o, px, py + 1, 3, 1, DIRT_SHADE)
		_px_rect(canvas, o, px, py, 3, 1, col)


static func _draw_split_billet(canvas: CanvasItem, at: Vector2, variant: int) -> void:
	# Overhead split half-log billet (~20x9) showing bright raw split face and curved bark flank.
	var o: Vector2 = at.floor()
	var flip: bool = (variant % 2 == 1)
	# Soft ground drop shadow.
	_px_rect(canvas, o, 2, -2, 19, 8, SOFT_SHADOW)
	# Crisp 1px rounded billet outline.
	_px_rect(canvas, o, 1, -4, 18, 9, OUTLINE)
	_px_rect(canvas, o, 0, -3, 20, 7, OUTLINE)
	if not flip:
		# Bright split heartwood face on top, dark curved bark along lower edge.
		_px_rect(canvas, o, 1, -3, 18, 4, WOOD_CUT_HI)
		_px_rect(canvas, o, 2, 0, 16, 1, WOOD_CUT_MID)
		_px_rect(canvas, o, 1, 1, 18, 3, BARK_DARK)
		_px_rect(canvas, o, 2, 1, 16, 1, BARK_MID)
		_px_rect(canvas, o, 3, 3, 14, 1, BARK_DEEP)
		_px_rect(canvas, o, 4, -2, 7, 1, WOOD_CUT_RING)
		_px_rect(canvas, o, 12, -1, 5, 1, WOOD_CUT_RING)
	else:
		# Bark ridge along upper edge, bright split face facing lower-left.
		_px_rect(canvas, o, 1, -3, 18, 3, BARK_MID)
		_px_rect(canvas, o, 2, -3, 16, 1, BARK_LIGHT)
		_px_rect(canvas, o, 1, 0, 18, 4, WOOD_CUT_MID)
		_px_rect(canvas, o, 2, 0, 16, 2, WOOD_CUT_HI)
		_px_rect(canvas, o, 5, 2, 8, 1, WOOD_CUT_RING)
		_px_rect(canvas, o, 14, 1, 4, 1, WOOD_CUT_RING)
	# Cut end-grain bevel tips on left and right ends.
	_px_rect(canvas, o, 1, -2, 2, 4, WOOD_CUT_MID)
	_px_rect(canvas, o, 1, -2, 1, 2, WOOD_CUT_HI)
	_px_rect(canvas, o, 17, -2, 2, 4, BARK_DARK)
	_px_rect(canvas, o, 17, -1, 1, 2, WOOD_CUT_RING)


static func _draw_splitting_log(
	canvas: CanvasItem, c: Vector2, cut_x: int, split: float,
) -> void:
	var s: float = clampf(split, 0.0, 1.0)
	if s >= 1.0:
		return
	var ease_out: float = 1.0 - pow(1.0 - s, 2.5)
	var hop: float = sin(minf(s * 1.35, 1.0) * PI)
	var fade: float = 1.0 if s < 0.58 else clampf((1.0 - s) / 0.42, 0.0, 1.0)
	var rx_bark: float = 22.0
	var ry_bark: float = 16.0

	var sep_l: float = 2.0 + ease_out * 23.0
	var sep_r: float = 2.0 + ease_out * 23.0
	var dy_l: float = roundf(-hop * 3.0 + ease_out * 3.0)
	var dy_r: float = roundf(-hop * 2.5 + ease_out * 4.0)
	var tilt: float = 0.13 * ease_out

	var lx: float = roundf(c.x - sep_l)
	var ly: float = c.y + dy_l
	var rx: float = roundf(c.x + sep_r)
	var ry: float = c.y + dy_r

	# Moving shadows beneath each half.
	var shadow_col: Color = _fade(SOFT_SHADOW, fade)
	_draw_split_half_shadow(canvas, lx + 2.0, ly + 2.0, rx_bark, ry_bark, -1, cut_x, shadow_col)
	_draw_split_half_shadow(canvas, rx + 2.0, ry + 2.0, rx_bark, ry_bark, 1, cut_x, shadow_col)

	# Distinct moving log halves cleaved cleanly down the fissure line.
	_draw_log_body(canvas, lx, ly, rx_bark, ry_bark, -1, cut_x, tilt, fade)
	_draw_log_body(canvas, rx, ry, rx_bark, ry_bark, 1, cut_x, -tilt, fade)

	# Brief crisp impact flash right along the initial cleave line.
	if s < 0.24:
		var flash_a: float = clampf(1.0 - s / 0.24, 0.0, 1.0)
		var f_bright: Color = _fade(ALIGNED_GLINT, flash_a)
		var f_warm: Color = _fade(ALIGNED_BEVEL, flash_a * 0.85)
		var fx: int = roundi(c.x) + cut_x
		var cy: int = roundi(c.y)
		for row: int in range(-13, 14, 2):
			var jx: int = fx + _fissure_dx(row, cut_x)
			_px_rect(canvas, Vector2.ZERO, jx, cy + row, 2, 2, f_bright)
		_px_rect(canvas, Vector2.ZERO, fx - 5, cy - 1, 3, 1, f_warm)
		_px_rect(canvas, Vector2.ZERO, fx + 3, cy + 1, 3, 1, f_warm)

	# Flying chunky wood chips and bark splinters arcing out from the cleave.
	if s < 0.88:
		_draw_split_chips(canvas, c.x + float(cut_x), c.y, s)


static func _draw_split_half_shadow(
	canvas: CanvasItem,
	cx: float,
	cy: float,
	rx_bark: float,
	ry_bark: float,
	side: int,
	cut_x: int,
	color: Color,
) -> void:
	var rx_s: float = rx_bark + 1.0
	var ry_s: float = ry_bark + 1.0
	var y_lim: int = ceili(ry_s)
	var icx: int = roundi(cx)
	var icy: int = roundi(cy)
	for row_y: int in range(-y_lim, y_lim + 1):
		var dy: float = (float(row_y) + 0.5) / ry_s
		if dy * dy > 1.0:
			continue
		var hw: int = floori(rx_s * sqrt(1.0 - dy * dy) + 0.5)
		var seam: int = cut_x + _fissure_dx(row_y, cut_x)
		var xl: int = -hw if side < 0 else maxi(-hw, seam + 1)
		var xr: int = mini(hw, seam) if side < 0 else hw
		if xr >= xl:
			_px_rect(canvas, Vector2.ZERO, icx + xl, icy + row_y, xr - xl + 1, 1, color)


static func _draw_split_chips(canvas: CanvasItem, ox: float, oy: float, s: float) -> void:
	var chip_fade: float = 1.0 if s < 0.52 else clampf((0.88 - s) / 0.36, 0.0, 1.0)
	# Deterministic motion (vx, vy, y0, unused) and shape (w, h, palette_idx) per splinter.
	var motion: Array[Vector3] = [
		Vector3(-28.0, -24.0, -4.0),
		Vector3(26.0, -22.0, -3.0),
		Vector3(-36.0, -14.0, 2.0),
		Vector3(34.0, -16.0, 3.0),
		Vector3(-18.0, -30.0, -7.0),
		Vector3(19.0, -28.0, -6.0),
		Vector3(-22.0, -8.0, 8.0),
		Vector3(24.0, -10.0, 7.0),
	]
	var shapes: Array[Vector3i] = [
		Vector3i(3, 2, 0),
		Vector3i(3, 2, 0),
		Vector3i(2, 2, 1),
		Vector3i(2, 2, 1),
		Vector3i(2, 1, 0),
		Vector3i(2, 1, 2),
		Vector3i(3, 1, 2),
		Vector3i(3, 1, 1),
	]
	var grav: float = 54.0
	for i: int in range(motion.size()):
		var m: Vector3 = motion[i]
		var sh: Vector3i = shapes[i]
		var px: int = roundi(ox + m.x * s)
		var py: int = clampi(roundi(oy + m.z + m.y * s + 0.5 * grav * s * s), 2, 60)
		var col: Color = WOOD_CUT_HI if sh.z == 0 else (WOOD_CUT_MID if sh.z == 1 else BARK_MID)
		var out_col: Color = _fade(OUTLINE, chip_fade * 0.7)
		_px_rect(canvas, Vector2.ZERO, px - 1, py - 1, sh.x + 2, sh.y + 2, out_col)
		_px_rect(canvas, Vector2.ZERO, px, py, sh.x, sh.y, _fade(col, chip_fade))


static func _draw_log_body(
	canvas: CanvasItem,
	cx: float,
	cy: float,
	rx_bark: float,
	ry_bark: float,
	side: int,
	cut_x: int,
	tilt: float,
	alpha: float,
) -> void:
	# Scanline-snapped overhead log round (side: 0=intact, -1=left half, 1=right half).
	var rx_out: float = rx_bark + 1.0
	var ry_out: float = ry_bark + 1.0
	var rx_face: float = maxf(4.0, rx_bark - 2.5)
	var ry_face: float = maxf(3.0, ry_bark - 2.2)
	var y_lim: int = ceili(ry_out)
	var icx: int = roundi(cx)
	var icy: int = roundi(cy)

	var col_out: Color = _fade(OUTLINE, alpha)
	var col_bdeep: Color = _fade(BARK_DEEP, alpha)
	var col_bdark: Color = _fade(BARK_DARK, alpha)
	var col_bmid: Color = _fade(BARK_MID, alpha)
	var col_blight: Color = _fade(BARK_LIGHT, alpha)
	var col_wmid: Color = _fade(WOOD_CUT_MID, alpha)
	var col_whi: Color = _fade(WOOD_CUT_HI, alpha)
	var col_heart: Color = _fade(WOOD_HEART, alpha)
	var col_ring: Color = _fade(WOOD_CUT_RING, alpha)

	var pith_x: float = -1.0 * (rx_face / 19.5)
	var pith_y: float = -0.5 * (ry_face / 13.8)

	for row_y: int in range(-y_lim, y_lim + 1):
		var dy_out: float = (float(row_y) + 0.5) / ry_out
		if dy_out * dy_out > 1.0:
			continue
		var shift_x: int = roundi(float(row_y) * tilt) if side != 0 else 0
		var bump_l: int = _bark_bump(row_y, 0) if absi(row_y) <= floori(ry_bark) - 2 else 0
		var bump_r: int = _bark_bump(row_y, 1) if absi(row_y) <= floori(ry_bark) - 2 else 0
		var hw_out: int = floori(rx_out * sqrt(1.0 - dy_out * dy_out) + 0.5)
		var out_l: int = -hw_out - bump_l
		var out_r: int = hw_out + bump_r

		var seam: int = cut_x + _fissure_dx(row_y, cut_x)
		var clip_l: int = out_l if side <= 0 else maxi(out_l, seam)
		var clip_r: int = out_r if side >= 0 else mini(out_r, seam + 1)
		if clip_r < clip_l:
			continue
		var py: int = icy + row_y
		var bx: int = icx + shift_x

		# 1. Outer 1px #2b2d42 outline.
		_px_rect(canvas, Vector2.ZERO, bx + clip_l, py, clip_r - clip_l + 1, 1, col_out)

		# 2. Rough bark collar with upper-left highlight and lower-right shade.
		var dy_bark: float = (float(row_y) + 0.5) / ry_bark
		if dy_bark * dy_bark > 1.0:
			continue
		var hw_bark: int = floori(rx_bark * sqrt(1.0 - dy_bark * dy_bark) + 0.5)
		var bark_l: int = -hw_bark - bump_l
		var bark_r: int = hw_bark + bump_r
		var bl: int = bark_l if side <= 0 else maxi(bark_l, seam + 1)
		var br: int = bark_r if side >= 0 else mini(bark_r, seam)
		if br >= bl:
			_px_rect(canvas, Vector2.ZERO, bx + bl, py, br - bl + 1, 1, col_bdark)
			if row_y <= 3:
				var lit_r: int = mini(br, 4)
				if lit_r >= bl:
					_px_rect(canvas, Vector2.ZERO, bx + bl, py, lit_r - bl + 1, 1, col_bmid)
				if row_y < 0 and side <= 0:
					var rim_r: int = mini(br, bl + 1)
					_px_rect(canvas, Vector2.ZERO, bx + bl, py, rim_r - bl + 1, 1, col_blight)
			if row_y >= 2:
				var sh_l: int = maxi(bl, 2)
				if br >= sh_l:
					_px_rect(canvas, Vector2.ZERO, bx + sh_l, py, br - sh_l + 1, 1, col_bdeep)
			if row_y >= floori(ry_bark) - 2:
				_px_rect(canvas, Vector2.ZERO, bx + bl, py, br - bl + 1, 1, col_bdeep)
			if (row_y + 18) % 5 == 0 and br - bl >= 4:
				_px_rect(canvas, Vector2.ZERO, bx + bl + 1, py, 1, 1, col_bdeep)
				_px_rect(canvas, Vector2.ZERO, bx + br - 1, py, 1, 1, col_bdeep)

		# 3. Cut end-grain wood face (sapwood, sunlit crescent, heartwood core).
		var dy_face: float = (float(row_y) + 0.5) / ry_face
		if dy_face * dy_face > 1.0:
			continue
		var hw_face: int = floori(rx_face * sqrt(1.0 - dy_face * dy_face) + 0.5)
		var face_l: int = -hw_face
		var face_r: int = hw_face
		var fl: int = face_l if side <= 0 else maxi(face_l, seam + 1)
		var fr: int = face_r if side >= 0 else mini(face_r, seam)
		if fr < fl:
			continue
		_px_rect(canvas, Vector2.ZERO, bx + fl, py, fr - fl + 1, 1, col_wmid)

		# Sunlit upper-left sapwood sheen.
		if row_y <= 5:
			var hi_r: int = mini(fr, 6 - row_y)
			if hi_r >= fl:
				_px_rect(canvas, Vector2.ZERO, bx + fl, py, hi_r - fl + 1, 1, col_whi)

		# Slightly richer heartwood inner disk around the eccentric pith.
		var dy_heart: float = (float(row_y) + 0.5 - pith_y) / (ry_face * 0.45)
		if dy_heart * dy_heart <= 1.0:
			var hw_h: int = floori(rx_face * 0.45 * sqrt(1.0 - dy_heart * dy_heart) + 0.5)
			var hl: int = maxi(fl, roundi(pith_x) - hw_h)
			var hr: int = mini(fr, roundi(pith_x) + hw_h)
			if hr >= hl:
				_px_rect(canvas, Vector2.ZERO, bx + hl, py, hr - hl + 1, 1, col_heart)

		# Continuous gap-free concentric growth rings clipped cleanly to this half.
		var ipith_x: int = roundi(pith_x)
		for r_frac: float in [0.80, 0.56, 0.32]:
			var rrx: float = rx_face * r_frac
			var rry: float = ry_face * r_frac
			var rdy: float = (float(row_y) + 0.5 - pith_y) / rry
			if rdy * rdy > 1.0:
				continue
			var rhw: int = floori(rrx * sqrt(1.0 - rdy * rdy) + 0.5)
			var rl: int = ipith_x - rhw
			var rr: int = ipith_x + rhw
			var step_dir: int = 1 if (float(row_y) + 0.5 >= pith_y) else -1
			var ndy: float = (float(row_y + step_dir) + 0.5 - pith_y) / rry
			if ndy * ndy > 1.0:
				var cl: int = maxi(fl, rl)
				var cr: int = mini(fr, rr)
				if cr >= cl:
					_px_rect(canvas, Vector2.ZERO, bx + cl, py, cr - cl + 1, 1, col_ring)
			else:
				var next_hw: int = floori(rrx * sqrt(1.0 - ndy * ndy) + 0.5)
				var span: int = maxi(1, rhw - next_hw)
				var ll: int = maxi(fl, rl)
				var lr: int = mini(fr, rl + span - 1)
				if lr >= ll:
					_px_rect(canvas, Vector2.ZERO, bx + ll, py, lr - ll + 1, 1, col_ring)
				var r_start: int = maxi(fl, rr - span + 1)
				var r_end: int = mini(fr, rr)
				if r_end >= r_start:
					_px_rect(
						canvas, Vector2.ZERO, bx + r_start, py, r_end - r_start + 1, 1, col_ring,
					)

		# Small dark heartwood pith dot on the center row.
		if row_y == roundi(pith_y):
			var px_pith: int = roundi(pith_x)
			if px_pith >= fl and px_pith + 1 <= fr:
				_px_rect(canvas, Vector2.ZERO, bx + px_pith, py, 2, 1, col_bdark)

		# Fresh pale splintered wood edge along the cleaved fracture when split.
		if side < 0 and seam >= fl and seam <= fr:
			var edge_l: int = maxi(fl, seam - 2)
			_px_rect(canvas, Vector2.ZERO, bx + edge_l, py, seam - edge_l + 1, 1, col_whi)
			if _hash(row_y, 91) % 3 == 0 and seam - 1 >= fl:
				_px_rect(canvas, Vector2.ZERO, bx + seam - 1, py, 1, 1, col_wmid)
		elif side > 0 and seam + 1 >= fl and seam + 1 <= fr:
			var edge_r: int = mini(fr, seam + 3)
			_px_rect(canvas, Vector2.ZERO, bx + seam + 1, py, edge_r - seam, 1, col_whi)
			if _hash(row_y, 97) % 3 == 0 and seam + 2 <= fr:
				_px_rect(canvas, Vector2.ZERO, bx + seam + 2, py, 1, 1, col_wmid)


static func _draw_log_fissure(
	canvas: CanvasItem,
	cx: float,
	cy: float,
	rx_bark: float,
	ry_bark: float,
	mark_x: int,
	tolerance: int,
	aligned: bool,
	alpha: float,
) -> void:
	# Natural irregular dark grain fissure running top-to-bottom across the cut face at cx + mark_x.
	var rx_face: float = maxf(4.0, rx_bark - 2.5)
	var ry_face: float = maxf(3.0, ry_bark - 2.2)
	var nx_bark: float = float(mark_x) / maxf(1.0, rx_bark)
	if nx_bark * nx_bark >= 0.96:
		return
	var y_bark_max: int = floori(ry_bark * sqrt(1.0 - nx_bark * nx_bark))
	var nx_face: float = float(mark_x) / maxf(1.0, rx_face)
	var y_face_max: int = floori(ry_face * sqrt(maxf(0.0, 1.0 - nx_face * nx_face)))

	var icx: int = roundi(cx)
	var icy: int = roundi(cy)
	var core_col: Color = _fade(OUTLINE if aligned else BARK_DEEP, alpha)
	var wall_col: Color = _fade(ALIGNED_WALL if aligned else BARK_DARK, alpha)
	var bevel_col: Color = _fade(ALIGNED_BEVEL if aligned else WOOD_CUT_HI, alpha)
	var stress_col: Color = _fade(ALIGNED_BEVEL if aligned else WOOD_CUT_RING, alpha)
	var glint_col: Color = _fade(ALIGNED_GLINT, alpha)

	# Subtle natural bark V-notch at the top & bottom rims where the grain split meets the bark.
	var notch_spread: int = clampi(tolerance >> 1, 1, 2)
	var top_y: int = icy - y_bark_max
	var bot_y: int = icy + y_bark_max
	var notch_x: int = icx + mark_x - notch_spread
	_px_rect(canvas, Vector2.ZERO, notch_x, top_y, notch_spread * 2 + 1, 2, core_col)
	if aligned:
		_px_rect(canvas, Vector2.ZERO, notch_x - 1, top_y + 1, 1, 1, bevel_col)
		_px_rect(canvas, Vector2.ZERO, icx + mark_x + notch_spread + 1, top_y + 1, 1, 1, bevel_col)
		_px_rect(canvas, Vector2.ZERO, icx + mark_x, top_y + 1, 1, 1, glint_col)
	_px_rect(canvas, Vector2.ZERO, icx + mark_x - 1, bot_y - 1, 3, 2, core_col)

	# Irregular jagged grain fissure running down the cut face through center.y.
	var y_start: int = -maxi(y_face_max, y_bark_max - 1)
	var y_end: int = maxi(y_face_max, y_bark_max - 1)
	for row_y: int in range(y_start, y_end + 1):
		var fx: int = icx + mark_x + _fissure_dx(row_y, mark_x)
		var py: int = icy + row_y
		var wide: bool = absi(row_y) <= 4 or row_y <= y_start + 2
		# Left sunlit bevel edge catches warm gold emphasis when aligned.
		_px_rect(canvas, Vector2.ZERO, fx - 1, py, 1, 1, bevel_col)
		# Dark natural crack core (2px wide near center and top entry, 1px toward ends).
		_px_rect(canvas, Vector2.ZERO, fx, py, 1, 1, core_col)
		if wide:
			var mid_col: Color = core_col if absi(row_y) <= 2 else wall_col
			_px_rect(canvas, Vector2.ZERO, fx + 1, py, 1, 1, mid_col)
			_px_rect(canvas, Vector2.ZERO, fx + 2, py, 1, 1, wall_col)
		else:
			_px_rect(canvas, Vector2.ZERO, fx + 1, py, 1, 1, wall_col)

	# Delicate organic side-checking hairlines reflecting subtle tolerance zone width.
	var room: int = maxi(1, floori(rx_face) - absi(mark_x) - 2)
	var branch_span: int = mini(clampi(tolerance, 1, 4), room)
	if branch_span >= 2:
		_px_rect(canvas, Vector2.ZERO, icx + mark_x - branch_span, icy - 4, 2, 1, stress_col)
		_px_rect(canvas, Vector2.ZERO, icx + mark_x + mini(branch_span, 3), icy + 3, 2, 1, stress_col)
	if aligned:
		_px_rect(canvas, Vector2.ZERO, icx + mark_x - 1, icy, 1, 2, glint_col)


static func _fissure_dx(row_y: int, mark_x: int) -> int:
	# Deterministic organic +/-1px crack meander, anchored at 0 near center and top rim.
	if absi(row_y) <= 1 or row_y <= -12:
		return 0
	var band: int = floori(float(row_y + 18) / 3.0)
	var h: int = _hash(band + 13, mark_x + 41) % 3
	return h - 1


static func _bark_bump(row_y: int, side: int) -> int:
	var h: int = _hash(row_y * 3 + 17, side * 19 + 5) % 5
	return 1 if h == 0 else 0


static func _draw_axe_shadow(canvas: CanvasItem, tx: int, ty: int) -> void:
	# Compact lower-right drop shadow under the steel axe head and handle neck.
	_px_rect_top_clip(canvas, tx - 3, ty - 2, 10, 4, SOFT_SHADOW)
	_px_rect_top_clip(canvas, tx - 2, ty - 7, 8, 5, SOFT_SHADOW)
	_px_rect_top_clip(canvas, tx, ty - 21, 4, 14, SOFT_SHADOW)


static func _draw_axe_handle(canvas: CanvasItem, tx: int, ty: int) -> void:
	# Hickory axe handle rising upward from the iron eye (dy = -9 .. -23) with leather grip.
	# Pommel cap (dy = -23 .. -21).
	_px_rect_top_clip(canvas, tx - 2, ty - 23, 5, 1, OUTLINE)
	_px_rect_top_clip(canvas, tx - 3, ty - 22, 7, 2, OUTLINE)
	_px_rect_top_clip(canvas, tx - 2, ty - 22, 2, 1, WOOD_CUT_HI)
	_px_rect_top_clip(canvas, tx, ty - 22, 2, 1, WOOD_CUT_MID)
	_px_rect_top_clip(canvas, tx + 2, ty - 22, 1, 1, WOOD_CUT_RING)
	_px_rect_top_clip(canvas, tx - 2, ty - 21, 2, 1, BARK_MID)
	_px_rect_top_clip(canvas, tx, ty - 21, 2, 1, BARK_DARK)
	_px_rect_top_clip(canvas, tx + 2, ty - 21, 1, 1, BARK_DEEP)

	# Main hickory shaft (dy = -20 .. -10).
	_px_rect_top_clip(canvas, tx - 2, ty - 20, 5, 11, OUTLINE)
	_px_rect_top_clip(canvas, tx - 1, ty - 20, 1, 11, WOOD_CUT_HI)
	_px_rect_top_clip(canvas, tx, ty - 20, 1, 11, WOOD_CUT_MID)
	_px_rect_top_clip(canvas, tx + 1, ty - 20, 1, 11, WOOD_CUT_RING)

	# Stitched leather grip bands (dy = -19 .. -18) and grain notches.
	_px_rect_top_clip(canvas, tx - 1, ty - 19, 1, 2, BARK_MID)
	_px_rect_top_clip(canvas, tx, ty - 19, 1, 2, BARK_DARK)
	_px_rect_top_clip(canvas, tx + 1, ty - 19, 1, 2, BARK_DEEP)
	_px_rect_top_clip(canvas, tx, ty - 14, 1, 1, WOOD_CUT_RING)
	_px_rect_top_clip(canvas, tx - 1, ty - 11, 1, 1, WOOD_CUT_MID)

	# Leather neck collar where the handle enters the forged iron eye (dy = -9).
	_px_rect_top_clip(canvas, tx - 3, ty - 9, 7, 1, OUTLINE)
	_px_rect_top_clip(canvas, tx - 2, ty - 9, 1, 1, BARK_LIGHT)
	_px_rect_top_clip(canvas, tx - 1, ty - 9, 2, 1, BARK_MID)
	_px_rect_top_clip(canvas, tx + 1, ty - 9, 2, 1, BARK_DARK)


static func _draw_axe_head(canvas: CanvasItem, tx: int, ty: int) -> void:
	# Chunky forged woodcutter's splitting axe head (dy = -8 .. +1), gleaming blade edge at ty.
	# Outer 1px #2b2d42 silhouette with classic hourglass waist and curved flared steel bit.
	_px_rect_top_clip(canvas, tx - 4, ty - 8, 9, 1, OUTLINE)
	_px_rect_top_clip(canvas, tx - 5, ty - 7, 11, 2, OUTLINE)
	_px_rect_top_clip(canvas, tx - 4, ty - 5, 9, 1, OUTLINE)
	_px_rect_top_clip(canvas, tx - 5, ty - 4, 11, 1, OUTLINE)
	_px_rect_top_clip(canvas, tx - 6, ty - 3, 13, 2, OUTLINE)
	_px_rect_top_clip(canvas, tx - 5, ty - 1, 11, 1, OUTLINE)
	_px_rect_top_clip(canvas, tx - 4, ty, 9, 1, OUTLINE)
	_px_rect_top_clip(canvas, tx - 3, ty + 1, 7, 1, OUTLINE)

	# Handle neck enters the top of the iron eye cleanly without a hard break.
	_px_rect_top_clip(canvas, tx - 1, ty - 8, 3, 1, BARK_DARK)

	# Forged iron poll / eye (dy = -7 .. -6).
	_px_rect_top_clip(canvas, tx - 4, ty - 7, 3, 2, IRON_HI)
	_px_rect_top_clip(canvas, tx - 1, ty - 7, 3, 2, IRON_MID)
	_px_rect_top_clip(canvas, tx + 2, ty - 7, 3, 2, IRON_DARK)
	_px_rect_top_clip(canvas, tx, ty - 7, 1, 1, WOOD_CUT_MID)

	# Pinched iron waist (dy = -5).
	_px_rect_top_clip(canvas, tx - 3, ty - 5, 2, 1, IRON_HI)
	_px_rect_top_clip(canvas, tx - 1, ty - 5, 3, 1, IRON_MID)
	_px_rect_top_clip(canvas, tx + 2, ty - 5, 2, 1, IRON_DARK)

	# Flared forged steel cheeks (dy = -4 .. -3).
	_px_rect_top_clip(canvas, tx - 4, ty - 4, 3, 1, STEEL_HI)
	_px_rect_top_clip(canvas, tx - 1, ty - 4, 3, 1, STEEL_MID)
	_px_rect_top_clip(canvas, tx + 2, ty - 4, 3, 1, STEEL_DARK)

	_px_rect_top_clip(canvas, tx - 5, ty - 3, 4, 1, STEEL_HI)
	_px_rect_top_clip(canvas, tx - 1, ty - 3, 3, 1, STEEL_MID)
	_px_rect_top_clip(canvas, tx + 2, ty - 3, 4, 1, STEEL_DARK)

	# Wide honed blade bevels (dy = -2 .. -1).
	_px_rect_top_clip(canvas, tx - 5, ty - 2, 3, 1, STEEL_EDGE)
	_px_rect_top_clip(canvas, tx - 2, ty - 2, 3, 1, STEEL_HI)
	_px_rect_top_clip(canvas, tx + 1, ty - 2, 3, 1, STEEL_MID)
	_px_rect_top_clip(canvas, tx + 4, ty - 2, 2, 1, STEEL_DARK)

	_px_rect_top_clip(canvas, tx - 4, ty - 1, 5, 1, STEEL_EDGE)
	_px_rect_top_clip(canvas, tx + 1, ty - 1, 3, 1, STEEL_HI)
	_px_rect_top_clip(canvas, tx + 4, ty - 1, 1, 1, STEEL_MID)

	# Gleaming curved steel cutting edge centered right on (tx, ty).
	_px_rect_top_clip(canvas, tx - 3, ty, 5, 1, STEEL_EDGE)
	_px_rect_top_clip(canvas, tx + 2, ty, 2, 1, STEEL_HI)
	# Crisp center bevel spine accent so tip.x reads to the exact pixel.
	_px_rect_top_clip(canvas, tx, ty - 4, 1, 2, STEEL_HI)
	_px_rect_top_clip(canvas, tx, ty - 2, 1, 2, STEEL_EDGE)


static func _px_rect_top_clip(
	canvas: CanvasItem, x: int, y: int, w: int, h: int, color: Color,
) -> void:
	if w <= 0 or h <= 0:
		return
	var top: int = maxi(1, y)
	var bot: int = y + h
	if bot <= top:
		return
	canvas.draw_rect(Rect2(float(x), float(top), float(w), float(bot - top)), color, true)


static func _fade(col: Color, alpha: float) -> Color:
	if alpha >= 0.999:
		return col
	return Color(col.r, col.g, col.b, col.a * alpha)


# ---- Drift Fishing helpers ---------------------------------------------------------------------

static func _draw_river_water(
	canvas: CanvasItem, o: Vector2, w: int, water_t: int, water_b: int,
) -> void:
	var wh: int = water_b - water_t + 1
	# Base river mid-blue across the full span (x=0..w, y=water_t..water_b).
	_px_rect(canvas, o, 0, water_t, w, wh, WATER_MID)

	# Upper shallow shelf & top-bank cast shadow (light from upper-left).
	_px_rect(canvas, o, 0, water_t, w, 1, WATER_SHADOW)
	_draw_dither_row(canvas, o, 0, w, water_t + 1, WATER_TROUGH, WATER_LIGHT)
	_px_rect(canvas, o, 0, water_t + 2, w, 3, WATER_LIGHT)
	_draw_dither_row(canvas, o, 0, w, water_t + 5, WATER_LIGHT, WATER_MID)

	# Deeper central current channel with crisp pixel-dithered seams.
	var deep_t: int = water_t + maxi(8, int(float(wh) * 0.22))
	var deep_b: int = water_b - maxi(8, int(float(wh) * 0.22))
	if deep_b > deep_t + 2:
		_px_rect(canvas, o, 0, deep_t, w, deep_b - deep_t + 1, WATER_DEEP)
		_draw_dither_row(canvas, o, 0, w, deep_t, WATER_MID, WATER_DEEP)
		_draw_dither_row(canvas, o, 0, w, deep_b, WATER_MID, WATER_DEEP)

	var core_t: int = deep_t + maxi(4, int(float(deep_b - deep_t) * 0.26))
	var core_b: int = deep_b - maxi(4, int(float(deep_b - deep_t) * 0.26))
	if core_b > core_t + 1:
		_px_rect(canvas, o, 0, core_t, w, core_b - core_t + 1, WATER_CORE)
		_draw_dither_row(canvas, o, 0, w, core_t, WATER_DEEP, WATER_CORE)
		_draw_dither_row(canvas, o, 0, w, core_b, WATER_DEEP, WATER_CORE)

	# Lower sunlit shallow shelf & pale lapping edge right against the bottom bank.
	_px_rect(canvas, o, 0, water_b - 4, w, 3, WATER_LIGHT)
	_draw_dither_row(canvas, o, 0, w, water_b - 5, WATER_MID, WATER_LIGHT)
	_px_rect(canvas, o, 0, water_b - 1, w, 2, WATER_SHALLOW)
	_draw_dither_row(canvas, o, 0, w, water_b - 2, WATER_LIGHT, WATER_SHALLOW)

	# Broken 1px bright lapping-water glints and tiny foam crests along the sunlit bottom shallows.
	for x: int in range(44, w - 12, 15):
		var gw: int = mini(3 + (_hash(x, 61) % 6), w - 9 - x)
		_px_rect(canvas, o, x, water_b, gw, 1, WATER_GLINT)
		if _hash(x, 63) % 3 == 0 and gw >= 4:
			_px_rect(canvas, o, x + 1, water_b, gw - 2, 1, WATER_FOAM)


static func _draw_river_shallows(
	canvas: CanvasItem, o: Vector2, w: int, water_t: int, water_b: int,
) -> void:
	# Soft underwater sandbars, submerged pebbles, and river-weed in the shallow shelves
	# Hug the banks and leave the main current open.
	if w >= 64:
		# Sandy underwater shelf sloping gently off the left bank & wooden dock into the current.
		_draw_pixel_ellipse(canvas, o, 24.0, 25.0, 21.0, 14.0, WATER_SHOAL_MID)
		_draw_pixel_ellipse(canvas, o, 17.0, 23.0, 14.0, 10.0, WATER_SHOAL)
		_draw_pixel_ellipse(canvas, o, 33.0, 46.0, 19.0, 12.0, WATER_SHOAL_MID)
		_draw_pixel_ellipse(canvas, o, 30.0, 47.0, 14.0, 9.0, WATER_SHOAL)
		# Crisp 1px dithered water-edge transitions along the shelf at x=45..50.
		for y: int in range(water_t + 4, water_b - 2, 2):
			var sx: int = 44 + (_hash(y, 131) % 5)
			if y >= 33:
				_px_rect(canvas, o, sx, y, 2, 1, WATER_SHALLOW)
		# Submerged stones resting on the sandy dock apron (x=42..49, clear of x>=53).
		_px_rect(canvas, o, 43, 41, 4, 2, WATER_PEBBLE)
		_px_rect(canvas, o, 44, 41, 2, 1, WATER_SHOAL)
		_px_rect(canvas, o, 45, 52, 3, 2, WATER_PEBBLE)

	# Warm shallow underwater sandbars hugging the top (y=8..10) and bottom (y=54..56) shelves.
	for x: int in range(58, w - 26, 52):
		var ox: int = x + (_hash(x, 137) % 14)
		var bar_w: int = mini(14 + (_hash(x, 139) % 10), w - 12 - ox)
		if bar_w >= 8:
			_px_rect(canvas, o, ox, water_b - 3, bar_w, 2, WATER_SHOAL_MID)
			_px_rect(canvas, o, ox + 2, water_b - 2, bar_w - 4, 1, WATER_SHOAL)
			var tx: int = mini(ox + 18, w - 24)
			_px_rect(canvas, o, tx, water_t + 2, mini(10, w - 12 - tx), 2, WATER_SHOAL_MID)

	# Submerged river stones along the upper and lower shallow shelves.
	for x: int in range(54, w - 20, 36):
		var sx: int = x + (_hash(x, 67) % 10)
		_px_rect(canvas, o, sx, water_b - 3, 4, 2, WATER_PEBBLE)
		_px_rect(canvas, o, sx + 1, water_b - 3, 2, 1, WATER_SHOAL)
		if sx + 18 < w - 14:
			_px_rect(canvas, o, sx + 18, water_t + 2, 3, 2, WATER_PEBBLE)

	# Downstream-streaming submerged river-weed ribbons tucked right along the shallow margins.
	var top_weeds: Array[int] = [66, 148, 238, 304]
	for wx: int in top_weeds:
		if wx + 10 < w - 10:
			_px_rect(canvas, o, wx, water_t + 1, 5, 1, WATER_WEED_DARK)
			_px_rect(canvas, o, wx + 3, water_t + 2, 6, 1, WATER_WEED_MID)
			_px_rect(canvas, o, wx + 7, water_t + 3, 3, 1, WATER_WEED_DARK)
	var bot_weeds: Array[int] = [88, 182, 268]
	for wx: int in bot_weeds:
		if wx + 10 < w - 10:
			_px_rect(canvas, o, wx, water_b - 2, 6, 1, WATER_WEED_DARK)
			_px_rect(canvas, o, wx + 4, water_b - 3, 5, 1, WATER_WEED_MID)
			_px_rect(canvas, o, wx + 8, water_b - 2, 3, 1, WATER_WEED_DARK)


static func _draw_river_top_bank(
	canvas: CanvasItem, o: Vector2, w: int, water_t: int,
) -> void:
	# Top bank fills y = 0..water_t-1 (0..6): meadow grass -> warm sand rim -> wet bank lip.
	_px_rect(canvas, o, 0, 0, w, 2, GRASS_TOP)
	_px_rect(canvas, o, 0, 2, w, 2, GRASS_MID)
	_px_rect(canvas, o, 0, 4, w, 1, SAND)
	_px_rect(canvas, o, 0, 5, w, 1, SAND_WET)
	_px_rect(canvas, o, 0, water_t - 1, w, 1, BANK_EDGE)

	# Organic 1px meandering grass overhang and sand coves strictly within y = 1..5.
	for x: int in range(0, w, 4):
		var wave: int = _hash(x / 4, 71) % 3
		if wave == 0:
			_px_rect(canvas, o, x, 3, 4, 1, GRASS_DARK)
			_px_rect(canvas, o, x, 4, 3, 1, GRASS_MID)
			_px_rect(canvas, o, x, 5, 4, 1, SAND_MID)
		elif wave == 1:
			_px_rect(canvas, o, x, 3, 4, 1, SAND_HI)
			_px_rect(canvas, o, x, 4, 4, 1, SAND_PACK)
		else:
			_px_rect(canvas, o, x, 2, 4, 1, GRASS_DARK)
			_px_rect(canvas, o, x + 1, 4, 2, 1, SAND_HI)

	# Grass tufts and tiny wildflowers along the top bank.
	for x: int in range(6, w - 6, 9):
		var col: Color = GRASS_HILITE if (_hash(x, 73) % 2 == 0) else GRASS_SHADE
		_px_rect(canvas, o, x, 1, 1, 2, col)
		if _hash(x, 79) % 7 == 0:
			_px_rect(canvas, o, x + 3, 1, 1, 1, FLOWER_YELLOW if (x % 2 == 0) else FLOWER_WHITE)
			_px_rect(canvas, o, x + 3, 2, 1, 1, MOSS_DARK)

	# Smooth riverside pebbles along the top sand strip.
	for x: int in range(28, w - 18, 46):
		var px: int = x + (_hash(x, 83) % 12)
		_px_rect(canvas, o, px, 4, 4, 2, ROCK_MID)
		_px_rect(canvas, o, px, 4, 2, 1, ROCK_LIGHT)
		_px_rect(canvas, o, px + 3, 5, 1, 1, ROCK_DARK)

	# Compact reed / cattail tufts nestled along the top bank (y = 0..5).
	var reed_xs: Array[int] = [56, 134, 224, 306]
	for rx: int in reed_xs:
		if rx + 8 < w - 8:
			_draw_bank_reeds(canvas, o, rx, 0)


static func _draw_river_bottom_bank(
	canvas: CanvasItem, o: Vector2, w: int, h: int, water_b: int,
) -> void:
	# Bottom bank fills y = water_b+1..h-1 (58..63 at h=64), leaving y=water_b open water.
	var bt: int = water_b + 1
	var bh: int = h - bt
	if bh <= 0:
		return
	_px_rect(canvas, o, 0, bt, w, 1, SAND_MID)
	if bh >= 2:
		_px_rect(canvas, o, 0, bt + 1, w, 1, SAND)
	if bh >= 3:
		_px_rect(canvas, o, 0, bt + 2, w, 1, GRASS_TOP)
		_draw_dither_row(canvas, o, 0, w, bt + 2, SAND_MID, GRASS_TOP)
	if bh >= 4:
		_px_rect(canvas, o, 0, bt + 3, w, bh - 3, GRASS_MID)
	if bh >= 5:
		_px_rect(canvas, o, 0, h - 2, w, 2, GRASS_DARK)

	# Organic 1px meandering sand-and-grass shore contour strictly inside y = bt..h-2.
	for x: int in range(0, w, 4):
		var wave: int = _hash(x / 4, 89) % 3
		if wave == 0 and bh >= 3:
			_px_rect(canvas, o, x, bt, 4, 1, SAND_HI)
			_px_rect(canvas, o, x + 1, bt + 1, 3, 1, SAND_PACK)
		elif wave == 1 and bh >= 4:
			_px_rect(canvas, o, x, bt + 1, 3, 1, GRASS_TOP)
			_px_rect(canvas, o, x, bt + 2, 4, 1, GRASS_MID)

	# Foreground grass tufts, wildflowers, pebbles, and a small bleached driftwood twig.
	for x: int in range(8, w - 8, 10):
		var col: Color = GRASS_HILITE if (_hash(x, 97) % 2 == 0) else GRASS_SHADE
		_px_rect(canvas, o, x, h - 3, 1, 2, col)
		if _hash(x, 101) % 8 == 0 and bh >= 4:
			_px_rect(canvas, o, x + 4, h - 3, 1, 1, FLOWER_WHITE if (x % 2 == 0) else FLOWER_YELLOW)
			_px_rect(canvas, o, x + 4, h - 2, 1, 1, MOSS_DARK)

	# Smooth stones on the bottom sandy bank.
	for x: int in range(56, w - 24, 58):
		var px: int = x + (_hash(x, 103) % 10)
		_px_rect(canvas, o, px, bt, 4, 2, ROCK_MID)
		_px_rect(canvas, o, px + 1, bt, 2, 1, ROCK_LIGHT)
		_px_rect(canvas, o, px + 3, bt + 1, 1, 1, ROCK_DARK)

	# Small bleached driftwood resting on the sunlit bottom sand.
	var drift_x: int = clampi(int(float(w) * 0.48), 54, w - 24)
	_px_rect(canvas, o, drift_x, bt, 11, 2, DRIFT_MID)
	_px_rect(canvas, o, drift_x, bt, 10, 1, DRIFT_LIGHT)
	_px_rect(canvas, o, drift_x + 7, bt + 1, 3, 1, DRIFT_DARK)


static func _draw_river_left_dock(
	canvas: CanvasItem, o: Vector2, w: int, h: int, water_t: int, water_b: int,
) -> void:
	# Compact grassy/sandy left river shore (x=1..18) and overhead wooden fishing dock
	# (x=8..40, y=36..58) hosting CREEL_CENTER (24,46) and ROD_BASE (15,56), strictly clear of
	# the drift zone (x>=53). Creel itself is drawn dynamically via draw_fishing_creel().
	if w < 64 or h < 54:
		return

	# Blend the top-left and bottom-left grassy corners seamlessly into the top/bottom banks.
	_px_rect(canvas, o, 1, 4, 15, 2, GRASS_MID)
	_px_rect(canvas, o, 1, 6, 13, 1, GRASS_DARK)
	_px_rect(canvas, o, 14, 6, 3, 1, SAND_MID)
	_px_rect(canvas, o, 17, 6, 2, 1, SAND_WET)
	if water_b + 2 < h:
		_px_rect(canvas, o, 1, water_b + 1, 10, 2, GRASS_MID)

	# Curved grassy-and-sandy left bank along the water span (y=water_t..water_b).
	for y: int in range(water_t, water_b + 1):
		var shore_x: int = 9
		if y <= water_t + 4:
			shore_x = maxi(10, 18 - (y - water_t) * 2)
		elif y <= 34:
			shore_x = 8 + (1 if ((y / 5) % 2 == 0) else 0)
		else:
			shore_x = 11
		var grass_x: int = maxi(4, shore_x - 3)
		_px_rect(canvas, o, 1, y, grass_x, 1, GRASS_MID if (y % 3 != 0) else GRASS_DARK)
		if y <= 16 or y >= 52:
			_px_rect(canvas, o, 2, y, maxi(2, grass_x - 2), 1, GRASS_TOP)
		_px_rect(canvas, o, grass_x + 1, y, 2, 1, SAND if (y > 30) else SAND_MID)
		_px_rect(canvas, o, grass_x + 3, y, 1, 1, SAND_WET)
		_px_rect(canvas, o, grass_x + 4, y, 1, 1, BANK_EDGE)
		_px_rect(canvas, o, grass_x + 5, y, 1, 1, WATER_SHADOW if y < 35 else WATER_GLINT)

	# Upper-left mossy shore boulder, tufts, wildflowers, and bank reeds (strictly x<=18).
	_px_rect(canvas, o, 3, 4, 1, 2, GRASS_HILITE)
	_px_rect(canvas, o, 6, 3, 1, 1, FLOWER_YELLOW)
	_px_rect(canvas, o, 5, 29, 1, 1, FLOWER_WHITE)
	_px_rect(canvas, o, 11, 8, 6, 4, ROCK_DARK)
	_px_rect(canvas, o, 11, 8, 5, 3, ROCK_MID)
	_px_rect(canvas, o, 12, 8, 3, 1, ROCK_LIGHT)
	_draw_bank_reeds(canvas, o, 3, 16)
	_draw_bank_reeds(canvas, o, 2, 23)

	# Packed dirt approach pad leading from the left meadow onto the timber dock.
	_px_rect(canvas, o, 2, 42, 7, 11, DIRT_DARK)
	_px_rect(canvas, o, 3, 43, 6, 9, DIRT_MID)
	_px_rect(canvas, o, 3, 43, 5, 3, DIRT_LIGHT)

	# Overhead rustic wooden fishing dock (x=8..40, y=36..58; 33x23 px).
	var dx: int = 8
	var dy: int = 36
	var dw: int = 33
	var dh: int = 23

	# Water cast shadow under the dock overhang and lapping pale aqua foam along the pier nose.
	_px_rect(canvas, o, dx + 2, dy + 2, dw + 1, dh, SOFT_SHADOW)
	_px_rect(canvas, o, dx + dw, dy + 1, 2, dh - 2, WATER_SHADOW)
	_px_rect(canvas, o, dx + dw + 1, dy + 2, 1, 5, WATER_GLINT)
	_px_rect(canvas, o, dx + dw + 1, dy + 10, 1, 4, WATER_FOAM)
	_px_rect(canvas, o, dx + dw + 1, dy + 17, 1, 4, WATER_GLINT)

	# Crisp 1px #2b2d42 outline around the dock deck.
	_px_rect(canvas, o, dx, dy, dw, dh, OUTLINE)

	# Five horizontal weathered timber planks with subtle varied end lengths & water-peek gaps.
	var plank_ys: Array[int] = [37, 42, 46, 50, 54]
	var plank_hs: Array[int] = [4, 3, 3, 3, 4]
	var plank_ws: Array[int] = [31, 30, 31, 30, 31]
	for i: int in range(plank_ys.size()):
		var py: int = plank_ys[i]
		var ph: int = plank_hs[i]
		var pw: int = plank_ws[i]
		var base_col: Color = BARK_MID if (i % 2 == 0) else STUMP_MID
		var top_col: Color = BARK_RIM if (i == 0 or i == 2) else BARK_LIGHT
		_px_rect(canvas, o, dx + 1, py, pw, ph, base_col)
		_px_rect(canvas, o, dx + 1, py, pw, 1, top_col)
		_px_rect(canvas, o, dx + 1, py + ph - 1, pw, 1, BARK_DARK)
		# Subtle sunlit wood-grain highlight & darker grain scratch.
		_px_rect(canvas, o, dx + 5 + (i * 5) % 13, py + 1, 4, 1, STUMP_HI)
		_px_rect(canvas, o, dx + 16 + (i * 3) % 9, py + ph - 2, 5, 1, BARK_DARK)
		# Rightmost water-beaten end-grain bevel.
		_px_rect(canvas, o, dx + pw, py, 1, ph, BARK_DEEP)
		# Paired iron nail / wooden peg dowels fastening each plank to the underlying stringers.
		_px_rect(canvas, o, dx + 5, py + 1, 1, 1, BARK_DEEP)
		_px_rect(canvas, o, dx + 27, py + 1, 1, 1, BARK_DEEP)
		# Dark plank gap below (with tiny dark water slivers peeking through on the pier side).
		if i < plank_ys.size() - 1:
			var gap_y: int = py + ph
			_px_rect(canvas, o, dx + 1, gap_y, dw - 2, 1, BARK_DEEP)
			_px_rect(canvas, o, dx + 19, gap_y, 7, 1, WATER_SHADOW)
			_px_rect(canvas, o, dx + 29, gap_y, 3, 1, WATER_SHADOW)

	# Four sturdy round wooden corner pilings anchoring the pier.
	_draw_dock_piling(canvas, o, 10, 38)
	_draw_dock_piling(canvas, o, 38, 38)
	_draw_dock_piling(canvas, o, 10, 56)
	_draw_dock_piling(canvas, o, 38, 56)

	# Neatly coiled hemp mooring rope looped beside the upper-right piling (clear of creel/rod).
	_px_rect(canvas, o, 34, 39, 3, 3, OUTLINE)
	_px_rect(canvas, o, 35, 39, 2, 2, SAND_MID)
	_px_rect(canvas, o, 35, 39, 1, 1, SAND_HI)


static func _draw_dock_piling(canvas: CanvasItem, o: Vector2, cx: int, cy: int) -> void:
	# Compact 5x5 overhead round timber piling with sunlit end-grain and crisp 1px outline.
	_px_rect(canvas, o, cx - 1, cy - 2, 3, 5, OUTLINE)
	_px_rect(canvas, o, cx - 2, cy - 1, 5, 3, OUTLINE)
	_px_rect(canvas, o, cx - 1, cy - 1, 3, 3, BARK_DARK)
	_px_rect(canvas, o, cx - 1, cy - 1, 2, 2, WOOD_CUT_MID)
	_px_rect(canvas, o, cx - 1, cy - 1, 1, 1, WOOD_CUT_HI)


static func _draw_river_edge_corners(
	canvas: CanvasItem, o: Vector2, w: int, h: int, water_t: int, water_b: int,
) -> void:
	# Subtle river-exit edge vignette and right-corner stones/reeds outside the drift zone.
	_px_rect(canvas, o, w - 3, water_t, 2, water_b - water_t + 1, FRAME_VIGNETTE)

	# Right-side bank corner stones tucked strictly inside x=w-7..w-2.
	_px_rect(canvas, o, w - 7, water_t - 2, 6, 4, ROCK_DARK)
	_px_rect(canvas, o, w - 6, water_t - 2, 5, 3, ROCK_MID)
	_px_rect(canvas, o, w - 5, water_t - 2, 3, 1, ROCK_LIGHT)

	_px_rect(canvas, o, w - 7, water_b - 1, 6, 4, ROCK_DARK)
	_px_rect(canvas, o, w - 6, water_b - 1, 5, 3, ROCK_MID)
	_px_rect(canvas, o, w - 5, water_b - 1, 3, 1, ROCK_LIGHT)

	# Tiny framing reed blades in far bottom-right bank corner.
	_px_rect(canvas, o, w - 4, h - 6, 1, 5, GRASS_HILITE)
	_px_rect(canvas, o, w - 6, h - 5, 1, 4, REED_TIP)


static func _draw_bank_reeds(canvas: CanvasItem, o: Vector2, x: int, y: int) -> void:
	_px_rect(canvas, o, x, y + 2, 1, 3, GRASS_MID)
	_px_rect(canvas, o, x + 2, y, 1, 5, GRASS_HILITE)
	_px_rect(canvas, o, x + 2, y, 1, 2, BARK_MID)
	_px_rect(canvas, o, x + 4, y + 1, 1, 4, REED_TIP)
	_px_rect(canvas, o, x + 6, y, 1, 5, GRASS_MID)
	_px_rect(canvas, o, x + 6, y + 1, 1, 2, BARK_DARK)


static func _quad_bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	var inv: float = 1.0 - t
	return (inv * inv) * p0 + (2.0 * inv * t) * p1 + (t * t) * p2


static func _draw_rod_curve(
	canvas: CanvasItem, p0: Vector2, p1: Vector2, p2: Vector2, tip: Vector2,
) -> void:
	var steps: int = 64
	# Pass 1: soft floating drop shadow over dock and water.
	for i: int in range(steps + 1):
		var t: float = float(i) / float(steps)
		var pt: Vector2 = _quad_bezier(p0, p1, p2, t)
		var rx: int = roundi(pt.x)
		var ry: int = roundi(pt.y)
		var sw: int = 2 if t < 0.55 else 1
		_px_rect(canvas, Vector2.ZERO, rx + 2, ry + 3, sw, sw, SOFT_SHADOW)

	# Pass 2: crisp 1px #2b2d42 outline along grip, tapered cane shaft, and flexible tip.
	for i: int in range(steps + 1):
		var t: float = float(i) / float(steps)
		var pt: Vector2 = _quad_bezier(p0, p1, p2, t)
		var rx: int = roundi(pt.x)
		var ry: int = roundi(pt.y)
		if t <= 0.20:
			_px_rect(canvas, Vector2.ZERO, rx - 1, ry - 2, 3, 5, OUTLINE)
			_px_rect(canvas, Vector2.ZERO, rx - 2, ry - 1, 5, 3, OUTLINE)
		elif t <= 0.62:
			_px_rect(canvas, Vector2.ZERO, rx - 1, ry - 2, 3, 4, OUTLINE)
			_px_rect(canvas, Vector2.ZERO, rx - 2, ry - 1, 4, 3, OUTLINE)
		else:
			_px_rect(canvas, Vector2.ZERO, rx, ry - 1, 1, 3, OUTLINE)
			_px_rect(canvas, Vector2.ZERO, rx - 1, ry, 3, 1, OUTLINE)

	# Small wooden line-spool reel tucked cleanly beside the grip collar (t=0.19).
	var reel_pt: Vector2 = _quad_bezier(p0, p1, p2, 0.19)
	var rlx: int = roundi(reel_pt.x) + 2
	var rly: int = roundi(reel_pt.y) + 1
	_px_rect(canvas, Vector2.ZERO, rlx - 1, rly - 2, 3, 5, OUTLINE)
	_px_rect(canvas, Vector2.ZERO, rlx - 2, rly - 1, 5, 3, OUTLINE)
	_px_rect(canvas, Vector2.ZERO, rlx - 1, rly - 1, 3, 3, IRON_MID)
	_px_rect(canvas, Vector2.ZERO, rlx - 1, rly - 1, 2, 1, IRON_HI)
	_px_rect(canvas, Vector2.ZERO, rlx, rly, 1, 1, WOOD_CUT_HI)

	# Pass 3: warm leather grip, sunlit tapered ash/bamboo shaft, and dark binding joints.
	for i: int in range(steps + 1):
		var t: float = float(i) / float(steps)
		var pt: Vector2 = _quad_bezier(p0, p1, p2, t)
		var rx: int = roundi(pt.x)
		var ry: int = roundi(pt.y)
		if t <= 0.20:
			_px_rect(canvas, Vector2.ZERO, rx - 1, ry - 1, 3, 3, BARK_DARK)
			_px_rect(canvas, Vector2.ZERO, rx - 1, ry - 1, 2, 2, BARK_MID)
			_px_rect(canvas, Vector2.ZERO, rx - 1, ry - 1, 1, 1, BARK_LIGHT)
		elif t <= 0.62:
			_px_rect(canvas, Vector2.ZERO, rx - 1, ry - 1, 2, 2, BARK_LIGHT)
			_px_rect(canvas, Vector2.ZERO, rx - 1, ry - 1, 1, 2, WOOD_CUT_MID)
			_px_rect(canvas, Vector2.ZERO, rx - 1, ry - 1, 1, 1, WOOD_CUT_HI)
		else:
			var tip_col: Color = WOOD_CUT_HI if (i % 3 != 0) else WOOD_CUT_MID
			_px_rect(canvas, Vector2.ZERO, rx, ry, 1, 1, tip_col)

	# Brass butt cap at fixed ROD_BASE and dark cane ferrule bindings along the shaft.
	var bx: int = roundi(p0.x)
	var by: int = roundi(p0.y)
	_px_rect(canvas, Vector2.ZERO, bx - 1, by, 3, 1, BARK_DEEP)
	_px_rect(canvas, Vector2.ZERO, bx, by, 1, 1, ALIGNED_BEVEL)

	for joint_t: float in [0.21, 0.44, 0.64]:
		var jp: Vector2 = _quad_bezier(p0, p1, p2, joint_t)
		var jx: int = roundi(jp.x)
		var jy: int = roundi(jp.y)
		_px_rect(canvas, Vector2.ZERO, jx - 1, jy, 2, 1, BARK_DEEP)
		_px_rect(canvas, Vector2.ZERO, jx, jy - 1, 1, 1, IRON_HI)

	# Pass 4: gleaming steel tip-top eyelet centered right on the returned tip pixel.
	var tx: int = roundi(tip.x)
	var ty: int = roundi(tip.y)
	_px_rect(canvas, Vector2.ZERO, tx, ty - 1, 1, 3, OUTLINE)
	_px_rect(canvas, Vector2.ZERO, tx - 1, ty, 3, 1, OUTLINE)
	_px_rect(canvas, Vector2.ZERO, tx, ty, 1, 1, STEEL_EDGE)


static func _draw_water_small_fish(canvas: CanvasItem, cx: int, cy: int) -> void:
	# Sleek left-facing submerged small fish silhouette (13x7) beneath the river surface.
	var o: Vector2 = Vector2(float(cx), float(cy))
	_px_rect(canvas, o, -6, -1, 10, 3, WATER_SIL_EDGE)
	_px_rect(canvas, o, -4, -2, 7, 5, WATER_SIL_EDGE)
	_px_rect(canvas, o, 4, -3, 3, 2, WATER_SIL_EDGE)
	_px_rect(canvas, o, 4, 2, 3, 2, WATER_SIL_EDGE)

	_px_rect(canvas, o, -6, 0, 1, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, -5, -1, 2, 3, WATER_SIL_BODY)
	_px_rect(canvas, o, -3, -2, 5, 5, WATER_SIL_BODY)
	_px_rect(canvas, o, 2, -1, 3, 3, WATER_SIL_BODY)
	_px_rect(canvas, o, -1, -3, 3, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, -1, 3, 2, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, 4, -2, 2, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, 5, -3, 2, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, 4, 2, 2, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, 5, 3, 2, 1, WATER_SIL_BODY)

	_px_rect(canvas, o, -3, -1, 5, 2, WATER_SIL_CORE)
	_px_rect(canvas, o, -4, -2, 4, 1, WATER_SIL_SHEEN)


static func _draw_water_big_fish(canvas: CanvasItem, cx: int, cy: int) -> void:
	# Bold left-facing submerged trophy fish silhouette (19x9) gliding under the current.
	var o: Vector2 = Vector2(float(cx), float(cy))
	_px_rect(canvas, o, -9, -1, 15, 3, WATER_SIL_EDGE)
	_px_rect(canvas, o, -7, -2, 12, 5, WATER_SIL_EDGE)
	_px_rect(canvas, o, -5, -3, 9, 7, WATER_SIL_EDGE)
	_px_rect(canvas, o, 6, -4, 4, 3, WATER_SIL_EDGE)
	_px_rect(canvas, o, 6, 2, 4, 3, WATER_SIL_EDGE)

	_px_rect(canvas, o, -9, 0, 1, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, -8, -1, 3, 3, WATER_SIL_BODY)
	_px_rect(canvas, o, -6, -2, 11, 5, WATER_SIL_BODY)
	_px_rect(canvas, o, -5, -3, 9, 7, WATER_SIL_BODY)
	_px_rect(canvas, o, 5, -1, 3, 3, WATER_SIL_BODY)
	_px_rect(canvas, o, -2, -4, 4, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, -2, 4, 3, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, 6, -2, 3, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, 7, -3, 3, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, 8, -4, 2, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, 6, 2, 3, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, 7, 3, 3, 1, WATER_SIL_BODY)
	_px_rect(canvas, o, 8, 4, 2, 1, WATER_SIL_BODY)

	_px_rect(canvas, o, -5, -1, 9, 3, WATER_SIL_CORE)
	_px_rect(canvas, o, -6, -2, 8, 1, WATER_SIL_SHEEN)


static func _draw_air_small_fish(canvas: CanvasItem, cx: int, cy: int) -> void:
	# Distinct left-facing gleaming silver river dace (15x9 w/ crisp 1px #2b2d42 outline).
	var o: Vector2 = Vector2(float(cx), float(cy))
	# Crisp 1px silhouette outline with open V-notch at the forked tail.
	_px_rect(canvas, o, -1, -4, 3, 1, OUTLINE)
	_px_rect(canvas, o, 5, -4, 2, 1, OUTLINE)
	_px_rect(canvas, o, -3, -3, 5, 1, OUTLINE)
	_px_rect(canvas, o, 4, -3, 4, 1, OUTLINE)
	_px_rect(canvas, o, -5, -2, 8, 1, OUTLINE)
	_px_rect(canvas, o, 3, -2, 4, 1, OUTLINE)
	_px_rect(canvas, o, -6, -1, 12, 1, OUTLINE)
	_px_rect(canvas, o, -7, 0, 13, 1, OUTLINE)
	_px_rect(canvas, o, -6, 1, 12, 1, OUTLINE)
	_px_rect(canvas, o, -5, 2, 8, 1, OUTLINE)
	_px_rect(canvas, o, 3, 2, 4, 1, OUTLINE)
	_px_rect(canvas, o, -3, 3, 5, 1, OUTLINE)
	_px_rect(canvas, o, 4, 3, 4, 1, OUTLINE)
	_px_rect(canvas, o, -1, 4, 2, 1, OUTLINE)
	_px_rect(canvas, o, 5, 4, 2, 1, OUTLINE)

	# Warm amber fins & forked tail.
	_px_rect(canvas, o, -1, -3, 3, 1, FISH_FIN_MID)
	_px_rect(canvas, o, 1, -3, 1, 1, FISH_FIN_DARK)
	_px_rect(canvas, o, -1, 3, 2, 1, FISH_FIN_DARK)
	_px_rect(canvas, o, 4, -1, 1, 3, FISH_FIN_MID)
	_px_rect(canvas, o, 4, -2, 2, 1, FISH_FIN_MID)
	_px_rect(canvas, o, 5, -3, 2, 1, FISH_FIN_DARK)
	_px_rect(canvas, o, 4, 2, 2, 1, FISH_FIN_MID)
	_px_rect(canvas, o, 5, 3, 2, 1, FISH_FIN_DARK)

	# Sleek silver body with deep slate back, bright wet sheen, and warm cream belly.
	_px_rect(canvas, o, -3, -2, 5, 1, FISH_BACK)
	_px_rect(canvas, o, -1, -2, 2, 1, FISH_BACK_DARK)
	_px_rect(canvas, o, -5, -1, 8, 1, FISH_SILVER_HI)
	_px_rect(canvas, o, -2, -1, 4, 1, FISH_SHEEN)
	_px_rect(canvas, o, -6, 0, 10, 1, FISH_SILVER_MID)
	_px_rect(canvas, o, -6, 0, 1, 1, FISH_BACK)
	_px_rect(canvas, o, 3, 0, 1, 1, FISH_BACK)
	_px_rect(canvas, o, -5, 1, 8, 1, FISH_SILVER_HI)
	_px_rect(canvas, o, -3, 1, 5, 1, FISH_BELLY)
	_px_rect(canvas, o, -3, 2, 5, 1, FISH_BELLY)

	# Eye and curved gill accent on the left head.
	_px_rect(canvas, o, -4, -1, 1, 1, OUTLINE)
	_px_rect(canvas, o, -5, -1, 1, 1, FISH_SHEEN)
	_px_rect(canvas, o, -3, 0, 1, 2, FISH_BACK_DARK)


static func _draw_air_big_fish(canvas: CanvasItem, cx: int, cy: int) -> void:
	# Prize left-facing speckled river trout (21x11 w/ crisp 1px outline, coral stripe & sheen).
	var o: Vector2 = Vector2(float(cx), float(cy))
	# Crisp 1px silhouette outline with open forked-tail V-notch.
	_px_rect(canvas, o, -2, -5, 4, 1, OUTLINE)
	_px_rect(canvas, o, 8, -5, 2, 1, OUTLINE)
	_px_rect(canvas, o, -5, -4, 9, 1, OUTLINE)
	_px_rect(canvas, o, 7, -4, 4, 1, OUTLINE)
	_px_rect(canvas, o, -6, -3, 11, 1, OUTLINE)
	_px_rect(canvas, o, 6, -3, 5, 1, OUTLINE)
	_px_rect(canvas, o, -8, -2, 18, 1, OUTLINE)
	_px_rect(canvas, o, -9, -1, 18, 1, OUTLINE)
	_px_rect(canvas, o, -10, 0, 19, 1, OUTLINE)
	_px_rect(canvas, o, -9, 1, 18, 1, OUTLINE)
	_px_rect(canvas, o, -8, 2, 18, 1, OUTLINE)
	_px_rect(canvas, o, -6, 3, 11, 1, OUTLINE)
	_px_rect(canvas, o, 6, 3, 5, 1, OUTLINE)
	_px_rect(canvas, o, -5, 4, 9, 1, OUTLINE)
	_px_rect(canvas, o, 7, 4, 4, 1, OUTLINE)
	_px_rect(canvas, o, -2, 5, 3, 1, OUTLINE)
	_px_rect(canvas, o, 8, 5, 2, 1, OUTLINE)

	# Copper-amber dorsal, belly, and sweeping forked tail fins.
	_px_rect(canvas, o, -2, -4, 4, 1, FISH_FIN_MID)
	_px_rect(canvas, o, -1, -4, 1, 1, FISH_FIN_DARK)
	_px_rect(canvas, o, 1, -4, 1, 1, FISH_FIN_DARK)
	_px_rect(canvas, o, -2, 4, 3, 1, FISH_FIN_DARK)
	_px_rect(canvas, o, -2, 4, 1, 1, FISH_FIN_MID)
	_px_rect(canvas, o, 7, -1, 1, 3, FISH_FIN_MID)
	_px_rect(canvas, o, 6, -2, 3, 1, FISH_FIN_MID)
	_px_rect(canvas, o, 7, -3, 3, 1, FISH_FIN_MID)
	_px_rect(canvas, o, 8, -4, 2, 1, FISH_FIN_DARK)
	_px_rect(canvas, o, 9, -3, 1, 1, FISH_FIN_DARK)
	_px_rect(canvas, o, 6, 2, 3, 1, FISH_FIN_MID)
	_px_rect(canvas, o, 7, 3, 3, 1, FISH_FIN_MID)
	_px_rect(canvas, o, 8, 4, 2, 1, FISH_FIN_DARK)
	_px_rect(canvas, o, 9, 3, 1, 1, FISH_FIN_DARK)

	# Speckled brook-teal back, gleaming wet highlight, rose-coral trout stripe & pearl belly.
	_px_rect(canvas, o, -5, -3, 9, 1, FISH_TROUT_BACK)
	_px_rect(canvas, o, -6, -2, 11, 1, FISH_TROUT_MID)
	_px_rect(canvas, o, -3, -2, 5, 1, FISH_SHEEN)
	_px_rect(canvas, o, -8, -1, 15, 1, FISH_SILVER_HI)
	_px_rect(canvas, o, -8, -1, 3, 1, FISH_TROUT_MID)
	_px_rect(canvas, o, -4, -1, 4, 1, FISH_SHEEN)
	_px_rect(canvas, o, -9, 0, 16, 1, FISH_SILVER_MID)
	_px_rect(canvas, o, -9, 0, 2, 1, FISH_TROUT_BACK)
	_px_rect(canvas, o, -4, 0, 8, 1, FISH_TROUT_STRIPE)
	_px_rect(canvas, o, -8, 1, 15, 1, FISH_SILVER_HI)
	_px_rect(canvas, o, -5, 1, 9, 1, FISH_BELLY)
	_px_rect(canvas, o, -3, 1, 2, 1, FISH_FIN_MID)
	_px_rect(canvas, o, -6, 2, 11, 1, FISH_BELLY)
	_px_rect(canvas, o, -5, 3, 9, 1, FISH_BELLY)
	_px_rect(canvas, o, -3, 3, 6, 1, FISH_SILVER_MID)

	# Trout speckles along upper back, crisp eye + glint, jaw, and curved gill plate.
	_px_rect(canvas, o, -2, -3, 1, 1, OUTLINE)
	_px_rect(canvas, o, 2, -3, 1, 1, OUTLINE)
	_px_rect(canvas, o, 3, -2, 1, 1, FISH_TROUT_BACK)
	_px_rect(canvas, o, -7, -1, 1, 1, OUTLINE)
	_px_rect(canvas, o, -8, -1, 1, 1, FISH_SHEEN)
	_px_rect(canvas, o, -8, 0, 1, 1, OUTLINE)
	_px_rect(canvas, o, -5, -1, 1, 3, FISH_BACK_DARK)


static func _draw_creel_body(canvas: CanvasItem, cx: int, cy: int) -> void:
	# Rounded woven willow fisherman's creel (13x11) centered strictly at (cx, cy).
	var o: Vector2 = Vector2(float(cx), float(cy))
	# Soft drop shadow resting on the wooden dock planks.
	_px_rect(canvas, o, -5, -3, 13, 10, SOFT_SHADOW)

	# Outer 1px #2b2d42 rounded-oval basket outline.
	_px_rect(canvas, o, -4, -5, 9, 1, OUTLINE)
	_px_rect(canvas, o, -5, -4, 11, 1, OUTLINE)
	_px_rect(canvas, o, -6, -3, 13, 7, OUTLINE)
	_px_rect(canvas, o, -5, 4, 11, 1, OUTLINE)
	_px_rect(canvas, o, -4, 5, 9, 1, OUTLINE)

	# Sunlit woven wicker lid (dy = -4..+1) and curved darker wicker belly (dy = +2..+4).
	_px_rect(canvas, o, -4, -4, 9, 1, CREEL_HI)
	_px_rect(canvas, o, 2, -4, 3, 1, CREEL_MID)
	_px_rect(canvas, o, -5, -3, 11, 5, CREEL_MID)
	_px_rect(canvas, o, -5, -3, 6, 1, CREEL_HI)
	_px_rect(canvas, o, -5, 2, 11, 2, CREEL_DARK)
	_px_rect(canvas, o, -4, 4, 9, 1, CREEL_SHADE)

	# Crisp alternating wicker weave texture on lid and front basket rim.
	for row: int in [-3, -2, -1, 0, 1, 2, 3]:
		var dark_col: Color = CREEL_DARK if row <= 1 else CREEL_SHADE
		var hi_col: Color = CREEL_HI if row <= 1 else CREEL_MID
		for wx: int in range(-4 + (row & 1), 5, 3):
			_px_rect(canvas, o, wx, row, 1, 1, dark_col)
			if wx + 1 <= 4:
				_px_rect(canvas, o, wx + 1, row, 1, 1, hi_col)

	# Lid rim seam, leather back hinges, and front leather clasp with tiny brass pin.
	_px_rect(canvas, o, -5, 1, 11, 1, CREEL_SHADE)
	_px_rect(canvas, o, -4, -4, 2, 2, BARK_DARK)
	_px_rect(canvas, o, 3, -4, 2, 2, BARK_DARK)
	_px_rect(canvas, o, -1, 1, 3, 3, BARK_DEEP)
	_px_rect(canvas, o, -1, 1, 2, 2, BARK_DARK)
	_px_rect(canvas, o, 0, 2, 1, 1, ALIGNED_BEVEL)

	# Open centered fish-drop slot in the creel lid.
	_px_rect(canvas, o, -3, -2, 7, 2, OUTLINE)
	_px_rect(canvas, o, -2, -1, 5, 1, BARK_DEEP)


static func _draw_creel_caught_tail(canvas: CanvasItem, cx: int, cy: int) -> void:
	# Gleaming caught fish tail peeking cheekily up-right out of the creel lid slot.
	var o: Vector2 = Vector2(float(cx), float(cy))
	# Crisp 1px outline around the emerging silver flank & fanned forked tail.
	_px_rect(canvas, o, 2, -6, 3, 1, OUTLINE)
	_px_rect(canvas, o, 1, -5, 5, 1, OUTLINE)
	_px_rect(canvas, o, 0, -4, 6, 1, OUTLINE)
	_px_rect(canvas, o, -1, -3, 6, 1, OUTLINE)
	_px_rect(canvas, o, -2, -2, 6, 2, OUTLINE)

	# Silver fish wrist emerging from inside the open creel slot.
	_px_rect(canvas, o, -1, -2, 3, 1, FISH_SILVER_HI)
	_px_rect(canvas, o, -1, -1, 2, 1, FISH_SILVER_MID)
	_px_rect(canvas, o, 0, -2, 1, 1, FISH_SHEEN)
	# Warm copper-amber forked tail fin fanning out above the wicker lid.
	_px_rect(canvas, o, 1, -3, 3, 1, FISH_FIN_MID)
	_px_rect(canvas, o, 1, -4, 4, 1, FISH_FIN_MID)
	_px_rect(canvas, o, 2, -5, 2, 1, FISH_FIN_DARK)
	_px_rect(canvas, o, 4, -4, 1, 1, FISH_FIN_DARK)
	# Tiny wet water sparkle on the wicker rim beside the catch.
	_px_rect(canvas, o, -2, -3, 1, 1, WATER_FOAM)


# ---- Shared crisp pixel-art drawing primitives -------------------------------------------------

static func _draw_pixel_frame(canvas: CanvasItem, o: Vector2, w: int, h: int) -> void:
	# Clean 1px #2b2d42 frame around the illustration card so it seats crisply on any panel skin.
	_px_rect(canvas, o, 0, 0, w, 1, OUTLINE)
	_px_rect(canvas, o, 0, h - 1, w, 1, OUTLINE)
	_px_rect(canvas, o, 0, 0, 1, h, OUTLINE)
	_px_rect(canvas, o, w - 1, 0, 1, h, OUTLINE)


static func _draw_dither_row(
	canvas: CanvasItem, o: Vector2, x0: int, x1: int, y: int, col_a: Color, col_b: Color,
) -> void:
	_px_rect(canvas, o, x0, y, x1 - x0, 1, col_b)
	var start: int = x0 + (y & 1)
	for x: int in range(start, x1, 2):
		_px_rect(canvas, o, x, y, 1, 1, col_a)


static func _draw_pixel_ellipse(
	canvas: CanvasItem, o: Vector2, cx: float, cy: float, rx: float, ry: float, color: Color,
) -> void:
	if rx <= 0.5 or ry <= 0.5:
		return
	var y0: int = int(floorf(cy - ry))
	var y1: int = int(ceilf(cy + ry))
	for y: int in range(y0, y1 + 1):
		var dy: float = (float(y) + 0.5 - cy) / ry
		if dy * dy > 1.0:
			continue
		var half_w: float = rx * sqrt(1.0 - dy * dy)
		var x0: int = int(floorf(cx - half_w + 0.5))
		var x1: int = int(floorf(cx + half_w + 0.5))
		if x1 > x0:
			_px_rect(canvas, o, x0, y, x1 - x0, 1, color)


static func _draw_ellipse_ring(
	canvas: CanvasItem, o: Vector2, cx: float, cy: float, rx: float, ry: float, color: Color,
) -> void:
	if rx <= 1.0 or ry <= 1.0:
		return
	var y0: int = int(floorf(cy - ry))
	var y1: int = int(ceilf(cy + ry))
	var prev_l: int = -1
	var prev_r: int = -1
	for y: int in range(y0, y1 + 1):
		var dy: float = (float(y) + 0.5 - cy) / ry
		if dy * dy > 1.0:
			continue
		var half_w: float = rx * sqrt(1.0 - dy * dy)
		var xl: int = int(floorf(cx - half_w + 0.5))
		var xr: int = int(floorf(cx + half_w - 0.5))
		if xr < xl:
			continue
		if y == y0 or y == y1 or prev_l == -1:
			_px_rect(canvas, o, xl, y, xr - xl + 1, 1, color)
		else:
			var l_span: int = maxi(1, absi(xl - prev_l))
			var r_span: int = maxi(1, absi(xr - prev_r))
			_px_rect(canvas, o, mini(xl, prev_l), y, l_span, 1, color)
			_px_rect(canvas, o, mini(xr, prev_r), y, r_span, 1, color)
		prev_l = xl
		prev_r = xr


static func _px_rect(
	canvas: CanvasItem, o: Vector2, x: int, y: int, w: int, h: int, color: Color,
) -> void:
	if w <= 0 or h <= 0:
		return
	canvas.draw_rect(Rect2(o.x + float(x), o.y + float(y), float(w), float(h)), color, true)


static func _hash(a: int, b: int) -> int:
	var n: int = (a * 374761393 + b * 668265263) & 0x7fffffff
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
	return n ^ (n >> 16)
