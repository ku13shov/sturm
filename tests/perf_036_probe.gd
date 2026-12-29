extends Node
## Проба 036: замер времени по подсистемам на волнах 5/25/50/75/100/125.
## Сценарий: 16 зданий (как в поздней партии пользователя), 17 установленных щитов
## (база + 16 зданий), 8 жуков из плана соответствующей волны; отдельно «без щитов»
## и «монтаж + слом». Замер «камера стоит» и «камера двигается» (смещение entities раз в секунду).
## Запуск (fixed fps, чтобы не ждать реалтайм):
##   Godot_v4.6.3-stable_win64_console.exe --headless --fixed-fps 60 --path . res://tests/perf_036_probe.tscn
## Результат: res://tests/perf_036_result.txt (строки ROW/SEC для таблицы).

const GAME_SCENE: PackedScene = preload("res://scenes/gameplay/graybox_vertical_slice.tscn")
const RESULT_PATH: String = "res://tests/perf_036_result.txt"
const WAVES: Array[int] = [5, 25, 50, 75, 100, 125]
const BUGS_WANTED: int = 8
const SETTLE_FRAMES: int = 75
const SAMPLE_FRAMES: int = 180
const CAMERA_STEP_FRAMES: int = 60
const BUILD_PLAN: Array[Dictionary] = [
	{"id": 151, "level": 1},
	{"id": 175, "level": 1},
	{"id": 163, "level": 0},
	{"id": 163, "level": 1},
	{"id": 163, "level": 2},
	{"id": 163, "level": 1},
	{"id": 163, "level": 0},
	{"id": 157, "level": 0},
	{"id": 157, "level": 1},
	{"id": 157, "level": 0},
	{"id": 157, "level": 1},
	{"id": 153, "level": 1},
	{"id": 153, "level": 2},
	{"id": 167, "level": 1},
	{"id": 169, "level": 1},
	{"id": 159, "level": 0},
]
const SECTION_COLUMNS: Array[String] = [
	"process", "купол щита", "купол отрисовка", "щиты", "жуки", "жуки ИИ", "жуки путь",
	"жуки визуал", "жуки глубина", "башни", "башни визуал", "башни прицел", "башни выстрел",
	"снаряды", "база", "земля", "миникарта", "HUD", "HUD карточка", "метки", "туман",
	"эффекты", "волны", "стройка", "исследования", "отладка", "замеры",
]

var game: GrayboxVerticalSlice = null
var towers_list: Array[GrayboxTower] = []
var result_lines: PackedStringArray = PackedStringArray()
var _cam_origin: Vector2 = Vector2.ZERO
var _moving: bool = false
var _cam_toggle: bool = false
var _frame_counter: int = 0
var _plan_logged: Dictionary = {}

func _log(line: String) -> void:
	print(line)
	result_lines.append(line)
	var f: FileAccess = FileAccess.open(RESULT_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(result_lines) + "\n")
		f.close()

func _process(_delta: float) -> void:
	if is_instance_valid(game) and game.notice_open:
		game._on_notice_confirmed()
	if _moving and is_instance_valid(game):
		_frame_counter += 1
		if _frame_counter % CAMERA_STEP_FRAMES == 0:
			_cam_toggle = not _cam_toggle
		game.entities.position = _cam_origin + (Vector2(48.0, 24.0) if _cam_toggle else Vector2.ZERO)

func _ready() -> void:
	result_lines.clear()
	_log("=== ПРОБА 036 (%s) ===" % Time.get_datetime_string_from_system())
	_log("движок %s | headless=%s | fixed_fps=%d" % [Engine.get_version_info().get("string", "?"), str(DisplayServer.get_name() == "headless"), Engine.max_fps])
	seed(20261227)
	game = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	add_child(game)
	await get_tree().process_frame
	game._on_intro_confirmed()
	game.base.max_health = 1000000.0
	game.base.health = 1000000.0
	game.base.health_changed.emit(game.base.health, game.base.max_health)
	game.credits = 100000000
	game.perf_stats_enabled = true
	PerfSection.set_enabled(true)
	_cam_origin = game.entities.position
	_log("метка сборки: %s | viewport %s | карта %dx%d клеток" % [game.PERF_BUILD_TAG, str(get_viewport().get_visible_rect().size), MapGrid.WIDTH, MapGrid.HEIGHT])
	await _place_towers()
	_log("зданий размещено: %d (план %d)" % [towers_list.size(), BUILD_PLAN.size()])
	# Таблица по волнам: без щитов (для сравнения), щиты + камера стоит, щиты + камера двигается.
	for wave: int in WAVES:
		_set_shields(false)
		await _run_wave(wave, "без щитов", "none")
		_set_shields(true)
		await _run_wave(wave, "камера стоит", "still")
		await _run_wave(wave, "камера двигается", "moving")
	# Переходный режим щитов (033): 2 монтажа + 1 слом на волне 50.
	await _run_transient_shields(50)
	_log("=== ПРОБА 036 ЗАВЕРШЕНА ===")
	get_tree().quit(0)

func _find_placement(base_cell: Vector2i, building_id: int, blocked: Dictionary) -> Vector2i:
	for ring: int in range(4, 22):
		for dx: int in range(-ring, ring + 1):
			for dy: int in range(-ring, ring + 1):
				if maxi(absi(dx), absi(dy)) != ring:
					continue
				var anchor: Vector2i = base_cell + Vector2i(dx, dy)
				if blocked.has(anchor):
					continue
				var cells: Array[Vector2i] = game._footprint_cells(anchor, building_id)
				var ok: bool = true
				for c: Vector2i in cells:
					if not game.grid.is_valid_cell(c) or not game.grid.is_buildable(c) or blocked.has(c):
						ok = false
						break
				if ok:
					return anchor
	return Vector2i(-1, -1)

func _block(blocked: Dictionary, cells: Array[Vector2i]) -> void:
	for c: Vector2i in cells:
		blocked[c] = true
		for ny: int in range(-1, 2):
			for nx: int in range(-1, 2):
				blocked[c + Vector2i(nx, ny)] = true

func _place_towers() -> void:
	var base_cell: Vector2i = game._cell_from_position(game.base.position)
	var blocked: Dictionary = {}
	var base_cells: Array[Vector2i] = game._footprint_cells(base_cell, 155)
	_block(blocked, base_cells)
	# Не ставим здания вплотную к базе.
	for dx: int in range(-3, 4):
		for dy: int in range(-3, 4):
			blocked[base_cell + Vector2i(dx, dy)] = true
	for def: Dictionary in BUILD_PLAN:
		var building_id: int = int(def["id"])
		var level: int = int(def["level"])
		var anchor: Vector2i = _find_placement(base_cell, building_id, blocked)
		if anchor == Vector2i(-1, -1):
			_log("  ! не найдено место для здания id %d" % building_id)
			continue
		var before_count: int = game.towers.get_child_count()
		game._restore_building({"building_id": building_id, "cell_x": anchor.x, "cell_y": anchor.y, "health": 1000000.0, "upgrade_level": level})
		if game.towers.get_child_count() <= before_count:
			_log("  ! не удалось создать здание id %d в клетке %s" % [building_id, str(anchor)])
			continue
		var tower: GrayboxTower = game.towers.get_child(before_count) as GrayboxTower
		var cells: Array[Vector2i] = game._footprint_cells(anchor, building_id)
		for c: Vector2i in cells:
			game.grid.set_occupied(c, true)
		game.tower_footprints[tower] = cells
		_block(blocked, cells)
		tower.max_health = 1000000.0
		tower.health = 1000000.0
		if tower is GrayboxEnergyStation:
			(tower as GrayboxEnergyStation).first_build_pending = false
		var wear: GroundWear = GroundWear.new()
		wear.name = "GroundWear"
		tower.add_child(wear)
		towers_list.append(tower)
		await get_tree().process_frame

func _set_shields(installed: bool) -> void:
	for tower: GrayboxTower in towers_list:
		if tower.shield == null:
			continue
		if installed:
			tower.shield.install(1)
		else:
			tower.shield.level = 0
			tower.shield.capacity = 0.0
			tower.shield.points = 0.0
			tower.shield.recharge_delay = 0.0
			tower.shield.mount_elapsed = -1.0
	if game.base.building_shield != null:
		if installed:
			game.base.building_shield.install(1)
		else:
			game.base.building_shield.level = 0
			game.base.building_shield.capacity = 0.0
			game.base.building_shield.points = 0.0
			game.base.building_shield.recharge_delay = 0.0
			game.base.building_shield.mount_elapsed = -1.0

func _wave_entries(wave: int) -> Array:
	if wave >= 1 and wave <= game.wave_manager.wave_plan.size():
		var plan_value: Variant = game.wave_manager.wave_plan[wave - 1]
		if plan_value is Array:
			return plan_value as Array
	return []

func _spawn_wave_bugs(wave: int) -> void:
	for child: Node in game.enemies.get_children():
		child.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	var entries: Array = _wave_entries(wave)
	if not _plan_logged.has(wave):
		_plan_logged[wave] = true
		_log("план волны %d: жуков в плане %d (в пробе %d)" % [wave, entries.size(), BUGS_WANTED])
	for i: int in range(BUGS_WANTED):
		var entry: Dictionary = {"enemy_id": 70, "level": 0, "boss": false}
		if not entries.is_empty():
			var raw: Variant = entries[i % entries.size()]
			if raw is Dictionary:
				entry = raw as Dictionary
		var enemy_id: int = int(entry.get("enemy_id", 70))
		var level: int = int(entry.get("level", 0))
		var is_boss: bool = bool(entry.get("boss", false))
		var angle: float = TAU * float(i) / float(BUGS_WANTED) + 0.3
		var pos: Vector2 = game.base.position + Vector2.RIGHT.rotated(angle) * (230.0 + 24.0 * float(i % 3))
		game._spawn_bug(pos, false, enemy_id, level, is_boss)
		var bug: GrayboxBug = game.enemies.get_child(game.enemies.get_child_count() - 1) as GrayboxBug
		if bug != null:
			bug.max_health = 1000000000.0
			bug.health = 1000000000.0
	game.wave_manager.running = true
	game.wave_manager.finished = false
	game.wave_manager.wave_number = wave
	game.wave_manager.pending_spawns = 0
	game.wave_manager.active_enemies = BUGS_WANTED
	game.wave_manager.next_wave_timer = 0.0
	game.wave_manager.opening_timer = 0.0

func _run_wave(wave: int, label: String, mode: String = "still") -> void:
	await _spawn_wave_bugs(wave)
	await _measure(wave, mode, label)

func _run_transient_shields(wave: int) -> void:
	_set_shields(true)
	await _spawn_wave_bugs(wave)
	# 2 здания в монтаже: сбрасываем установленный щит и запускаем монтаж заново.
	for idx: int in [2, 3]:
		if idx >= towers_list.size():
			continue
		var tower: GrayboxTower = towers_list[idx]
		if tower.shield == null:
			continue
		tower.shield.level = 0
		tower.shield.capacity = 0.0
		tower.shield.points = 0.0
		tower.shield.recharge_delay = 0.0
		tower.shield.mount_elapsed = -1.0
		tower.shield.start_mount(8.0)
	# 1 здание со срывом щита (запускает анимацию слома купола).
	if towers_list.size() > 4:
		var broken: GrayboxTower = towers_list[4]
		if broken.shield != null:
			broken.shield.absorb(9999999.0, true)
			broken.shield.broken_now = false
	await _measure(wave, "transient", "2 монтаж + 1 слом", 20)
	_set_shields(true)

func _collect_sections() -> Dictionary:
	var out: Dictionary = {}
	for name: String in SECTION_COLUMNS:
		out[name] = PerfSection.avg_ms(name)
	return out

func _measure(wave: int, mode: String, label: String, settle_frames: int = SETTLE_FRAMES) -> void:
	var wall_start_ms: int = Time.get_ticks_msec()
	for _i: int in range(settle_frames):
		await get_tree().process_frame
	_cam_toggle = false
	_frame_counter = 0
	_moving = mode == "moving"
	# Сброс после прогрева: переходные анимации (срыв купола и т.п.) не попадают в окно замера.
	PerfSection.reset()
	var proc_values: Array[float] = []
	var section_sums: Dictionary = {}
	for name: String in SECTION_COLUMNS:
		section_sums[name] = 0.0
	for _i: int in range(SAMPLE_FRAMES):
		await get_tree().process_frame
		proc_values.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		for name: String in SECTION_COLUMNS:
			section_sums[name] = float(section_sums[name]) + PerfSection.avg_ms(name)
	_moving = false
	game.entities.position = _cam_origin
	var frames: float = float(SAMPLE_FRAMES)
	var sum_proc: float = 0.0
	for v: float in proc_values:
		sum_proc += v
	var sorted_proc: Array[float] = proc_values.duplicate()
	sorted_proc.sort()
	var p99_idx: int = clampi(int(ceil(frames * 0.99)) - 1, 0, SAMPLE_FRAMES - 1)
	var proc_avg: float = sum_proc / frames
	var proc_p99: float = sorted_proc[p99_idx]
	var proc_max: float = sorted_proc[SAMPLE_FRAMES - 1]
	var sections: Dictionary = {}
	for name: String in SECTION_COLUMNS:
		sections[name] = float(section_sums[name]) / frames
	var counters: Dictionary = game._perf_counters()
	var row: PackedStringArray = PackedStringArray()
	row.append("ROW")
	row.append("wave=%d" % wave)
	row.append("mode=%s" % mode)
	row.append("label=\"%s\"" % label)
	row.append("process_avg=%.3f" % proc_avg)
	row.append("process_p99=%.3f" % proc_p99)
	row.append("process_max=%.3f" % proc_max)
	var top_level: Array[String] = ["process", "купол щита", "купол отрисовка", "жуки", "жуки визуал", "башни", "башни визуал", "снаряды", "база", "земля", "эффекты", "волны"]
	var cpu_total: float = 0.0
	for top_name: String in top_level:
		cpu_total += float(sections.get(top_name, 0.0))
	row.append("cpu_ms=%.3f" % cpu_total)
	row.append("wall_ms=%d" % (Time.get_ticks_msec() - wall_start_ms))
	row.append("nodes=%d" % int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
	row.append("objects=%d" % int(Performance.get_monitor(Performance.OBJECT_COUNT)))
	row.append("resources=%d" % int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)))
	row.append("orphans=%d" % int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)))
	row.append("draw_calls=%d" % int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	row.append("render_objects=%d" % int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)))
	row.append("bugs=%d" % int(counters.get("жуки", 0)))
	row.append("projectiles=%d" % int(counters.get("снаряды", 0)))
	row.append("effects=%d" % int(counters.get("эффекты", 0)))
	row.append("particles=%d" % int(counters.get("частицы", 0)))
	row.append("decals=%d" % int(counters.get("декали", 0)))
	row.append("tweens=%d" % int(counters.get("твины", 0)))
	row.append("signals=%d" % int(counters.get("сигналы", 0)))
	row.append("shields_installed=%d" % int(counters.get("щиты_установлено", 0)))
	row.append("shields_mounting=%d" % int(counters.get("щиты_монтаж", 0)))
	row.append("domes=%d" % int(counters.get("купола", 0)))
	row.append("towers=%d" % game.towers.get_child_count())
	_log(";".join(row))
	var sec_row: PackedStringArray = PackedStringArray()
	sec_row.append("SEC")
	sec_row.append("wave=%d" % wave)
	sec_row.append("mode=%s" % mode)
	for name: String in SECTION_COLUMNS:
		sec_row.append("%s=%.3f" % [name, float(sections[name])])
	_log(";".join(sec_row))
	# Краткая строка для чтения глазами.
	var top_text: String = ""
	for name: String in ["купол щита", "купол отрисовка", "щиты", "жуки", "жуки ИИ", "жуки путь", "жуки визуал", "башни", "башни визуал", "башни прицел", "снаряды", "база", "земля", "миникарта", "HUD", "метки", "туман", "эффекты", "волны", "замеры"]:
		top_text += "%s %.2f | " % [name, float(sections[name])]
	_log("  в%s (%s): process ср %.2f, p99 %.2f, макс %.2f мс; nodes %d, objects %d, res %d; %s" % [
		str(wave), label, proc_avg, proc_p99, proc_max,
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		top_text])
