class_name WoodlandRunField
extends Control
## Scrolls two seamless tiles behind the settlement's villager.

signal trail_finished
signal wood_gathered(count: int)

const TRAIL: Texture2D = preload("res://assets/ui/woodland_trail.svg")
const OBJECTS: Texture2D = preload("res://assets/ui/woodland_objects.svg")
const DEFAULT_RUNNER: Texture2D = preload("res://assets/world/cave/villagers/mira.png")
const FOREST_PALETTE: Shader = preload("res://assets/world/season_palette.gdshader")
const RUNNER_X: float = 46.0
const PATH_Y: float = 52.0
const TILE: Vector2 = Vector2(320, 64)
const CELL: Vector2 = Vector2(24, 16)
const FOOT: Vector2 = Vector2(12, 14)
const BUNDLE_CELL: int = 3
const ACCENTS: Array[Color] = [
	Color("f4d0d5"), Color("e2d38c"), Color("d39451"), Color("edf3f4"),
]
const VERGE_POINTS: Array[Vector2] = [
	Vector2(24, 43), Vector2(53, 61), Vector2(116, 43), Vector2(162, 61),
	Vector2(215, 43), Vector2(247, 62), Vector2(295, 44),
]

var _run: WoodlandRun
var _runner: Texture2D
var _season: int
var _forest: Control = Control.new()


func _init(run: WoodlandRun, season: int, runner: Texture2D) -> void:
	_run = run
	_season = season
	_runner = runner if runner != null else DEFAULT_RUNNER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_forest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_forest.show_behind_parent = true
	var palette: ShaderMaterial = ShaderMaterial.new()
	palette.shader = FOREST_PALETTE
	var colors: Dictionary = SeasonLook.params(season)
	for parameter: String in colors:
		palette.set_shader_parameter(parameter, colors[parameter])
	_forest.material = palette
	add_child(_forest)
	_forest.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_forest.draw.connect(_draw_forest)
	resized.connect(queue_redraw)
	_forest.resized.connect(_forest.queue_redraw)


func _ready() -> void:
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	var before: int = _run.wood
	_run.step(delta)
	_forest.queue_redraw()
	queue_redraw()
	if before != _run.wood:
		wood_gathered.emit(_run.wood)
	if _run.finished:
		set_physics_process(false)
		trail_finished.emit()


func _draw() -> void:
	for stretch: WoodlandRun.Stretch in _run.trail:
		for hurdle: WoodlandRun.Hurdle in stretch.hurdles:
			_draw_object(hurdle.kind, hurdle.x, hurdle.size().x)
		if not stretch.collected:
			_draw_object(BUNDLE_CELL, stretch.bundle_x, 14)
	_draw_runner()


func start() -> void:
	_run.start()
	set_physics_process(true)


func _draw_forest() -> void:
	_draw_layer(0.35, 0.0)
	_draw_layer(1.0, TILE.y)


func _draw_layer(speed: float, row: float) -> void:
	var x: float = -floorf(fposmod(_run.distance * speed, TILE.x))
	while x < size.x:
		_forest.draw_texture_rect_region(TRAIL, Rect2(Vector2(x, 0), TILE),
			Rect2(Vector2(0, row), TILE))
		if row > 0.0:
			var accent: Color = ACCENTS[_season]
			for point: Vector2 in VERGE_POINTS:
				var at: Vector2 = point + Vector2(x, 0)
				var width: int = 7 if _season == Season.WINTER else 2
				_forest.draw_rect(Rect2(at, Vector2(width, 1)), accent)
				_forest.draw_rect(Rect2(at + Vector2.ONE, Vector2(width - 1, 1)), accent)
		x += TILE.x


func _draw_runner() -> void:
	var feet: Vector2 = Vector2(RUNNER_X, PATH_Y - roundf(_run.lift))
	var cell: int = 0
	if _run.started and not _run.finished:
		# The extended walking pose also reads as a tucked hop when the sprite leaves the path.
		cell = 2 if _run.lift > 0.0 else 1 + posmod(floori(_run.distance / 5.0), 4)
	var frame: Rect2 = Rect2(Vector2(cell * WorldLayout.CELL_SIZE.x, 0), WorldLayout.CELL_SIZE)
	_draw_shadow(RUNNER_X, 12 - floori(_run.lift / 5.0))
	draw_texture_rect_region(_runner, Rect2(feet + WorldLayout.FOOT_OFFSET, frame.size), frame)


func _draw_object(cell: int, distance: float, width: int) -> void:
	var x: float = roundf(RUNNER_X + distance - _run.distance)
	if x + FOOT.x < 0.0 or x - FOOT.x >= size.x:
		return
	_draw_shadow(x, width)
	draw_texture_rect_region(OBJECTS, Rect2(Vector2(x, PATH_Y) - FOOT, CELL),
		Rect2(Vector2(cell * CELL.x, 0), CELL))


func _draw_shadow(x: float, width: int) -> void:
	var left: float = x - floorf(width * 0.5)
	draw_rect(Rect2(left - 1, PATH_Y, width + 2, 1), GatheringArt.SOFT_SHADOW)
	draw_rect(Rect2(left + 1, PATH_Y + 1, width - 2, 1), GatheringArt.SOFT_SHADOW)
