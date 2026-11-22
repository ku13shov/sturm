extends Node
## Проба P3: запускает игру вживую, ставит 6 зданий одного типа и уровня, держит ~10 жуков и по очереди
## включает режимы кнопки «СКРЫТЬ» (graybox_vertical_slice.gd). Для каждого режима печатает средние
## draw calls, объекты рендера, FPS и process за ~1 с. Запуск: run_scene res://tests/perf_modes_probe.tscn,
## duration_ms около 70000. Draw calls на ПК близки к телефону, FPS и мс нет (ПК быстрее в 5-10 раз).
## В саму игру ничего не добавляет.

const GAME_SCENE: PackedScene = preload("res://scenes/gameplay/graybox_vertical_slice.tscn")
const OFFSETS: Array[Vector2] = [
	Vector2(-170, -60), Vector2(-170, 90), Vector2(170, -70),
	Vector2(170, 100), Vector2(0, -190), Vector2(0, 200),
]
## [название, id здания, upgrade_level]
const SCENARIOS: Array = [
	["солдаты ур.1 (level 0)", 163, 0],
	["солдаты ур.2 (level 1)", 163, 1],
	["бункер ур.3 (level 2)", 163, 2],
]
const BUGS_WANTED: int = 10
const SETTLE_MS: int = 250
const SAMPLE_MS: int = 600
## Какой сценарий прогнать за запуск (run_scene ждёт не больше ~30 с).
const RUN_SCENARIO: int = 2

var game: GrayboxVerticalSlice = null
var result_lines: PackedStringArray = PackedStringArray()

const RESULT_PATH: String = "res://tests/perf_modes_result.txt"

func _log(line: String) -> void:
	print(line)
	result_lines.append(line)
	var f: FileAccess = FileAccess.open(RESULT_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(result_lines) + "\n")
		f.close()

func _ready() -> void:
	game = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	add_child(game)
	await get_tree().process_frame
	game.base.health = 1000000.0
	game.credits = 1000000
	game._on_intro_confirmed()
	game.perf_stats_enabled = true
	_log("ПРОБА: viewport %s, метка сборки %s" % [str(get_viewport().get_visible_rect().size), game.PERF_BUILD_TAG])
	_log("сценарий | режим | draw calls | объекты рендера | FPS | process мс | жуки | здания")
	var sc: Array = SCENARIOS[RUN_SCENARIO]
	await _setup_scenario(int(sc[1]), int(sc[2]))
	for mode: int in range(game.DEBUG_HIDE_LABELS.size()):
		await _measure(sc[0] as String, mode)
	game._restore_debug_hidden()
	game.debug_hide_mode = 0
	_log("ПРОБА ЗАВЕРШЕНА")

func _process(_delta: float) -> void:
	if is_instance_valid(game) and game.notice_open:
		game._on_notice_confirmed()

func _setup_scenario(building_id: int, level: int) -> void:
	game._restore_debug_hidden()
	game.debug_hide_mode = 0
	game._clear_saved_buildings()
	for e: Node in game.enemies.get_children():
		e.queue_free()
	await get_tree().process_frame
	var base_pos: Vector2 = game.base.position
	for off: Vector2 in OFFSETS:
		var cell: Vector2i = game._cell_from_position(base_pos + off)
		game._restore_building({"building_id": building_id, "cell_x": cell.x, "cell_y": cell.y, "health": 1000000.0, "upgrade_level": level})
	for t: Node in game.towers.get_children():
		if t.get_node_or_null("GroundWear") == null:
			var gw: GroundWear = GroundWear.new()
			gw.name = "GroundWear"
			t.add_child(gw)
	for i: int in range(25):
		await get_tree().process_frame

func _top_up_bugs() -> void:
	var base_pos: Vector2 = game.base.position
	var n: int = game.enemies.get_child_count()
	var k: int = 0
	while n < BUGS_WANTED:
		var ang: float = TAU * float(k) / float(BUGS_WANTED) + 0.3
		game._spawn_bug(game.entities.to_global(base_pos + Vector2.RIGHT.rotated(ang) * 300.0), false)
		n += 1
		k += 1

func _measure(label: String, mode: int) -> void:
	game._restore_debug_hidden()
	game.debug_hide_mode = (mode + game.DEBUG_HIDE_LABELS.size() - 1) % game.DEBUG_HIDE_LABELS.size()
	game._on_debug_groups_pressed()
	_top_up_bugs()
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < SETTLE_MS:
		await get_tree().process_frame
	var dc_sum: float = 0.0
	var obj_sum: float = 0.0
	var fps_sum: float = 0.0
	var proc_sum: float = 0.0
	var frames: int = 0
	var dc_max: int = 0
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < SAMPLE_MS:
		await get_tree().process_frame
		var dc: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		dc_sum += float(dc)
		dc_max = maxi(dc_max, dc)
		obj_sum += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		fps_sum += Engine.get_frames_per_second()
		proc_sum += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		frames += 1
	var f: float = float(maxi(frames, 1))
	_log("%s | %s | %.0f (макс %d) | %.0f | %.0f | %.1f | %d | %d" % [
		label, game.DEBUG_HIDE_LABELS[mode], dc_sum / f, dc_max, obj_sum / f, fps_sum / f, proc_sum / f,
		game.enemies.get_child_count(), game.towers.get_child_count()])
