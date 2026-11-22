extends Node
## Проба P3b: разбор draw calls по категориям узлов у зданий солдат/бункера. Ставит 6 зданий (без жуков),
## по очереди прячет каждую категорию узлов (класс + имя родителя + имя узла + признак материала) во всех
## зданиях и пишет, на сколько упали draw calls. Запуск: run_scene res://tests/perf_ablate_probe.tscn,
## duration_ms ~25000, результат в res://tests/perf_ablate_result.txt. Сценарий выбирает RUN_SCENARIO.

const GAME_SCENE: PackedScene = preload("res://scenes/gameplay/graybox_vertical_slice.tscn")
const OFFSETS: Array[Vector2] = [
	Vector2(-170, -60), Vector2(-170, 90), Vector2(170, -70),
	Vector2(170, 100), Vector2(0, -190), Vector2(0, 200),
]
const SCENARIOS: Array = [
	["солдаты ур.1 (level 0)", 163, 0],
	["солдаты ур.2 (level 1)", 163, 1],
	["бункер ур.3 (level 2)", 163, 2],
]
const RUN_SCENARIO: int = 0
const RESULT_PATH: String = "res://tests/perf_ablate_result.txt"

var game: GrayboxVerticalSlice = null
var lines: PackedStringArray = PackedStringArray()

func _log(s: String) -> void:
	print(s)
	lines.append(s)
	var f: FileAccess = FileAccess.open(RESULT_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(lines) + "\n")
		f.close()

func _process(_delta: float) -> void:
	if is_instance_valid(game) and game.notice_open:
		game._on_notice_confirmed()

func _strip(n: String) -> String:
	var out: String = ""
	for ch: String in n:
		if not (ch >= "0" and ch <= "9"):
			out += ch
	return out.replace("@", "")

func _ready() -> void:
	game = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	add_child(game)
	await get_tree().process_frame
	game.base.health = 1000000.0
	game.credits = 1000000
	game._on_intro_confirmed()
	var sc: Array = SCENARIOS[RUN_SCENARIO]
	game._clear_saved_buildings()
	await get_tree().process_frame
	var base_pos: Vector2 = game.base.position
	for off: Vector2 in OFFSETS:
		var cell: Vector2i = game._cell_from_position(base_pos + off)
		game._restore_building({"building_id": int(sc[1]), "cell_x": cell.x, "cell_y": cell.y, "health": 1000000.0, "upgrade_level": int(sc[2])})
	for t: Node in game.towers.get_children():
		if t.get_node_or_null("GroundWear") == null:
			var gw: GroundWear = GroundWear.new()
			gw.name = "GroundWear"
			t.add_child(gw)
	for i: int in range(90):
		await get_tree().process_frame
	_log("ПРОБА РАЗБОРА: %s, зданий %d" % [sc[0], game.towers.get_child_count()])
	var base_dc: float = await _dc()
	_log("базовый draw calls (все видно): %.1f" % base_dc)
	# собрать категории
	var cats: Dictionary = {}
	for t: Node in game.towers.get_children():
		_collect(t, cats)
	var keys: Array = cats.keys()
	keys.sort()
	_log("категория | узлов | draw calls снимает при скрытии")
	var total_removed: float = 0.0
	for k: String in keys:
		var items: Array = cats[k]
		for it: CanvasItem in items:
			if is_instance_valid(it):
				it.visible = false
		var dc: float = await _dc()
		for it: CanvasItem in items:
			if is_instance_valid(it):
				it.visible = true
		var drop: float = base_dc - dc
		total_removed += drop
		_log("%s | %d | %.1f" % [k, items.size(), drop])
	_log("сумма по категориям %.1f (может отличаться от базы из-за перекрытия и порядка батчей)" % total_removed)
	_log("ГОТОВО")

func _dc() -> float:
	for i: int in range(6):
		await get_tree().process_frame
	var sum: float = 0.0
	for i: int in range(12):
		await get_tree().process_frame
		sum += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	return sum / 12.0

func _collect(n: Node, cats: Dictionary) -> void:
	if n is CanvasItem:
		var ci: CanvasItem = n as CanvasItem
		if ci.is_visible_in_tree():
			var is_drawer: bool = ci is Sprite2D or ci is AnimatedSprite2D or ci is Polygon2D or ci is Line2D or ci is CPUParticles2D or ci is GPUParticles2D or ci.get_script() != null
			if is_drawer:
				var mat: String = ""
				if ci.material != null:
					mat = " mat=" + ci.material.get_class()
					if ci.material is CanvasItemMaterial:
						mat += "/blend" + str((ci.material as CanvasItemMaterial).blend_mode)
					elif ci.material is ShaderMaterial and (ci.material as ShaderMaterial).shader != null:
						mat += "/" + (ci.material as ShaderMaterial).shader.resource_path.get_file()
				var parent_name: String = _strip(str(n.get_parent().name)) if n.get_parent() != null else ""
				var key: String = "%s %s/%s%s%s" % [ci.get_class(), parent_name, _strip(str(n.name)), mat, (" (+%d детей)" % n.get_child_count()) if n.get_child_count() > 0 else ""]
				if not cats.has(key):
					cats[key] = []
				(cats[key] as Array).append(ci)
	for c: Node in n.get_children():
		_collect(c, cats)
