extends Node
## Headless-симулятор поведения жуков (задание 030). Запускает настоящую сцену игры
## и снимает траектории, состояния, удары и stuck. Игровую логику не меняет:
## только читает состояние сцены и вызывает её же спавн/постройку.
##
## Запуск (из корня проекта; это сцена, а не --script, потому что скрипт наследует Node):
##   godot --headless --fixed-fps 60 --path . res://tools/bug_sim.tscn -- \
##       --side right --bugs 8 --type basic --towers none --mode original_lite --seed 1 --duration 40
## Аргументы можно передать и переменной окружения BUG_SIM_ARGS (через пробел), если командной строки нет.
## Подробнее: docs/bug_sim.md.

const GAME_SCENE_PATH: String = "res://scenes/gameplay/graybox_vertical_slice.tscn"
const SIM_DIR: String = "user://bug_sim"
const SOLDIERS_ID: int = 163
const LASER_TOWER_ID: int = 157
const SAMPLE_INTERVAL_SEC: float = 0.25
const DEFAULT_SPAWN_INTERVAL_SEC: float = 0.4
const STUCK_WINDOW_SEC: float = 2.0
const STUCK_MIN_MOVE_PX: float = 5.0
const SIDE_NAMES: Array[String] = ["top", "right", "bottom", "left"]

var _args: Dictionary = {}
## Тесты выключают автозапуск и вызывают _run_one сами.
var auto_run: bool = true
var ai_debug_sim: bool = OS.has_environment("BUG_SIM_DEBUG")
var _out_prefix: String = ""
var _traj_file: FileAccess
var _events_file: FileAccess
var _summary_lines: Array[String] = []


func _ready() -> void:
	if not auto_run:
		return
	var raw_args: PackedStringArray = OS.get_cmdline_user_args()
	if raw_args.is_empty() and OS.has_environment("BUG_SIM_ARGS"):
		raw_args = OS.get_environment("BUG_SIM_ARGS").split(" ", false)
	_args = _parse_args(raw_args)
	if bool(_args.get("help", false)):
		print(_usage())
		get_tree().quit(0)
		return
	_run_all()


func _usage() -> String:
	return """tools/bug_sim.gd — headless-симулятор ИИ жуков.
Аргументы (после --):
  --side top|right|bottom|left|all   сторона спавна (по умолчанию all)
  --bugs N                           число жуков (по умолчанию 8)
  --type ID|name                     тип жука (70|basic, 71|heavy, 72|eye_shooter, 73|acid_ram...)
  --level N                          уровень жука (по умолчанию 0)
  --boss                             босс (визуальный масштаб)
  --towers none|random|path.json     башни: без, случайные или JSON [{building_id, cell:[x,y], level}]
  --scenario default|column|towers_ring|far_shot|narrow сценарий поля при --towers none
                                     (column: колонна 5 солдат правее базы;
                                     towers_ring (031a): кольцо башен с разной защитой, слабая под перекрёстным огнём;
                                     far_shot (035): зум/камера со стороны спавна, щит базы, по умолчанию eye_shooter ур.20;
                                     narrow (039): стена скал поперёк подхода к базе с проходом в 1 клетку)
  --zoom F                           зум карты для far_shot (0.75..1.5, по умолчанию 1.0)
  --shield                           установить щит на базу в far_shot
  --tower-count N                    сколько случайных башен (по умолчанию 4)
  --tower-ids 163,157                id башен для random (по умолчанию 163)
  --mode original_lite|classic       режим ИИ (по умолчанию original_lite)
  --groups on|off                    031b: группы 1-3 с лидером, вся волна сразу, лимит 30 (только original_lite;
									 по умолчанию off — по одному с --spawn-interval)
  --follow on|off                    выставляет GameBalance.BUG_GROUP_FOLLOW_ENABLED (следование за лидером;
                                     без аргумента остаётся значение по умолчанию из GameBalance)
  --seed N                           сид (по умолчанию 1)
  --duration SEC                     длительность прогона (по умолчанию 45)
  --spawn-interval SEC               интервал спавна (по умолчанию 0.4)
  --out NAME                         префикс файлов в user://bug_sim/ (по умолчанию из параметров)
  --help                             эта справка"""


func _parse_args(raw_args: PackedStringArray) -> Dictionary:
	var parsed: Dictionary = {
		"side": "all",
		"bugs": 8,
		"type": "70",
		"level": 0,
		"boss": false,
		"towers": "none",
		"scenario": "default",
		"zoom": 1.0,
		"shield": false,
		"tower_count": 4,
		"tower_ids": "163",
		"mode": "original_lite",
		"groups": "off",
		"follow": "",
		"seed": 1,
		"duration": 45.0,
		"spawn_interval": DEFAULT_SPAWN_INTERVAL_SEC,
		"out": "",
		"help": false
	}
	var provided: Dictionary = {}
	var index: int = 0
	while index < raw_args.size():
		var token: String = raw_args[index]
		if token == "--help" or token == "-h":
			parsed["help"] = true
			index += 1
			continue
		if not token.begins_with("--"):
			index += 1
			continue
		var key: String = token.substr(2).replace("-", "_")
		provided[key] = true
		if key == "boss" or key == "shield":
			parsed[key] = true
			index += 1
			continue
		if index + 1 >= raw_args.size():
			parsed[key] = "true"
			index += 1
			continue
		var value: String = raw_args[index + 1]
		match key:
			"bugs", "level", "tower_count", "seed":
				parsed[key] = int(value)
			"duration", "spawn_interval", "zoom":
				parsed[key] = float(value)
			_:
				parsed[key] = value
		index += 2
	if str(parsed.get("scenario", "default")).strip_edges().to_lower() == "far_shot":
		# 035: сценарий сам ставит eye_shooter высокого уровня (волна 80+), если тип/уровень не заданы.
		if not provided.has("type"):
			parsed["type"] = "eye_shooter"
		if not provided.has("level"):
			parsed["level"] = 20
	return parsed


func _resolve_bug_id(value: String) -> int:
	if value.is_valid_int():
		return int(value)
	match value.strip_edges().to_lower():
		"basic", "basic_bug":
			return 70
		"heavy", "heavy_bug":
			return 71
		"eye", "eye_shooter":
			return 72
		"acid", "acid_ram":
			return 73
		"flying", "flying_shooter":
			return 74
		"queen":
			return 75
		"venom", "venom_bug":
			return 76
		"hidden", "hidden_bug":
			return 77
		"worm", "sand_worm":
			return 78
	return int(value)


func _parse_sides(side_text: String) -> Array[int]:
	var text: String = side_text.strip_edges().to_lower()
	if text == "all":
		return [0, 1, 2, 3]
	if text.is_valid_int():
		return [clampi(int(text), 0, 3)]
	var found: int = SIDE_NAMES.find(text)
	if found < 0:
		return [0, 1, 2, 3]
	return [found]


func _run_all() -> void:
	var mode_text: String = str(_args.get("mode", "original_lite")).strip_edges()
	if mode_text != GameBalance.BUG_AI_MODE_CLASSIC:
		mode_text = GameBalance.BUG_AI_MODE_LITE
	GameBalance.BUG_AI_MODE = mode_text
	var follow_text: String = str(_args.get("follow", "")).strip_edges().to_lower()
	if follow_text == "on":
		GameBalance.BUG_GROUP_FOLLOW_ENABLED = true
	elif follow_text == "off":
		GameBalance.BUG_GROUP_FOLLOW_ENABLED = false
	var cycle_seed: int = int(_args.get("seed", 1))
	for side_index: int in _parse_sides(str(_args.get("side", "all"))):
		await _run_one(side_index, mode_text, cycle_seed)
	get_tree().quit(0)


func _run_one(side: int, mode_text: String, seed_value: int) -> void:
	await get_tree().process_frame
	seed(seed_value)
	# 039: --follow on|off выставляет флаг на прогон (в том числе при прямом вызове _run_one из тестов).
	var follow_text: String = str(_args.get("follow", "")).strip_edges().to_lower()
	if follow_text == "on":
		GameBalance.BUG_GROUP_FOLLOW_ENABLED = true
	elif follow_text == "off":
		GameBalance.BUG_GROUP_FOLLOW_ENABLED = false
	var packed: PackedScene = load(GAME_SCENE_PATH) as PackedScene
	if packed == null:
		push_error("bug_sim: cannot load %s" % GAME_SCENE_PATH)
		return
	var scene: GrayboxVerticalSlice = packed.instantiate() as GrayboxVerticalSlice
	get_tree().root.add_child(scene)
	await get_tree().physics_frame
	await get_tree().physics_frame

	# Сцена готова: отключаем интро (волны не запускаем — жуков спавнит симулятор).
	scene.intro_pending = false
	if is_instance_valid(scene.commander_intro):
		scene.commander_intro.visible = false
	scene.wave_manager.running = false
	scene.wave_manager.wave_seed = seed_value
	scene._setup_spawn_planner(seed_value)

	var towers_placed: int = _place_towers(scene, seed_value)
	_apply_scenario_setup(scene, side)
	var prefix: String = _make_prefix(side, mode_text, seed_value)
	_open_outputs(prefix)

	var bug_id: int = _resolve_bug_id(str(_args.get("type", "70")))
	var bug_level: int = int(_args.get("level", 0))
	var bug_is_boss: bool = bool(_args.get("boss", false))
	var bug_count: int = maxi(int(_args.get("bugs", 8)), 1)
	var duration: float = float(_args.get("duration", 45.0))
	var spawn_interval: float = maxf(float(_args.get("spawn_interval", DEFAULT_SPAWN_INTERVAL_SEC)), 0.01)

	var dt: float = 1.0 / float(Engine.physics_ticks_per_second)
	var sim_time: float = 0.0
	var run: Dictionary = {
		"mode": mode_text,
		"side": side,
		"side_name": SIDE_NAMES[side],
		"seed": seed_value,
		"bug_type": bug_id,
		"bug_count": bug_count,
		"towers_placed": towers_placed,
		"spawn": scene.side_spawn_positions[side] if not scene.side_spawn_positions.is_empty() else scene.base.position,
		"spawn_interval": spawn_interval,
		"scenario": str(_args.get("scenario", "default")),
		"zoom": scene.map_zoom,
		"shield": scene.base.building_shield != null and scene.base.building_shield.is_installed(),
		"far_base_shots": 0,
		"far_shots_cancelled": 0,
		"far_shot_assert": true,
		"bugs": {},
		"next_spawn_index": 0,
		"spawned": 0,
		"dead": 0,
		"first_hit_building": -1.0,
		"first_hit_base": -1.0,
		"hits_by_building": 0,
		"hits_by_base": 0,
		"targeted_buildings": {},
		"targeted_labels": {},
		"attack_cells": {},
		"attack_cell_changes": 0,
		"stuck_events": 0,
		"goal_switches": 0,
		"reversals": 0,
		"events_written": 0,
		"groups": GameBalance.BUG_AI_MODE == GameBalance.BUG_AI_MODE_LITE and str(_args.get("groups", "off")) == "on",
		"follow": GameBalance.BUG_GROUP_FOLLOW_ENABLED,
		"walk_stops": 0,
		"backtracks": 0,
		"next_group_id": 0,
		"max_alive": 0,
		"group_spread_max": 0.0,
		"time_to_clear_wave": -1.0,
		"damage_log": {},
		"bugs_damaged_same_time": 0,
		"physics_ms_total": 0.0,
		"physics_ticks": 0,
		"physics_ms_30_total": 0.0,
		"physics_ticks_30": 0
	}
	var group_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	group_rng.seed = seed_value * 131 + 7
	var building_hp: Dictionary = _snapshot_building_hp(scene)
	var base_hp: float = scene.base.health
	var last_tick_usec: int = Time.get_ticks_usec()
	var tick_count_seen: int = 0

	while sim_time < duration:
		await get_tree().physics_frame
		var tick_now_us: int = Time.get_ticks_usec()
		# Реальное время одного тика headless-симулятора (процесс + физика жуков/сцены).
		# Performance.TIME_PHYSICS_PROCESS под --fixed-fps залипает на одном значении, поэтому меряем сами.
		var tick_ms: float = 0.0
		if tick_count_seen > 0:
			tick_ms = float(tick_now_us - last_tick_usec) / 1000.0
		tick_count_seen += 1
		last_tick_usec = tick_now_us
		sim_time += dt

		# Спавн: по расписанию или группами сразу с лимитом живых (031b).
		if bool(run["groups"]):
			var alive_count: int = 0
			for child: Node in scene.enemies.get_children():
				var alive_bug: GrayboxBug = child as GrayboxBug
				if is_instance_valid(alive_bug) and not alive_bug.is_dying and alive_bug.health > 0.0:
					alive_count += 1
			while int(run["spawned"]) < bug_count and alive_count < GameBalance.BUG_MAX_ALIVE:
				var size: int = group_rng.randi_range(1, GameBalance.BUG_GROUP_MAX_SIZE)
				size = mini(size, mini(bug_count - int(run["spawned"]), GameBalance.BUG_MAX_ALIVE - alive_count))
				for member: int in size:
					_spawn_one(scene, run, side, bug_id, bug_level, bug_is_boss, seed_value, sim_time, int(run["next_group_id"]), member)
					run["spawned"] = int(run["spawned"]) + 1
				run["next_group_id"] = int(run["next_group_id"]) + 1
				alive_count += size
		else:
			while int(run["spawned"]) < bug_count and sim_time >= float(int(run["spawned"])) * spawn_interval:
				_spawn_one(scene, run, side, bug_id, bug_level, bug_is_boss, seed_value, float(int(run["spawned"])) * spawn_interval)
				run["spawned"] = int(run["spawned"]) + 1

		# Наблюдение за живыми жуками.
		var alive_nodes: Array = []
		for child: Node in scene.enemies.get_children():
			var bug: GrayboxBug = child as GrayboxBug
			if is_instance_valid(bug) and not bug.is_dying and bug.health > 0.0:
				alive_nodes.append(bug)
		var seen_keys: Dictionary = {}
		for bug_value: Variant in alive_nodes:
			var bug: GrayboxBug = bug_value as GrayboxBug
			var key: String = str(bug.get_meta("sim_id", bug.name))
			seen_keys[key] = true
			_observe_bug(scene, run, bug, key, sim_time, dt, alive_nodes)
		_observe_group_metrics(run, alive_nodes, sim_time, tick_ms)
		# Смерти/пропажи.
		var records: Dictionary = run["bugs"] as Dictionary
		for key_value: Variant in records.keys():
			var key: String = str(key_value)
			var record: Dictionary = records[key] as Dictionary
			if bool(record.get("alive", true)) and not seen_keys.has(key):
				record["alive"] = false
				record["death_time"] = sim_time
				run["dead"] = int(run["dead"]) + 1
				_write_event(sim_time, key, "died", "hp=0")

		# Урон по зданиям и базе.
		_observe_buildings(scene, run, building_hp, sim_time)
		if scene.base.health < base_hp - 0.001:
			if float(run["first_hit_base"]) < 0.0:
				run["first_hit_base"] = sim_time
			_write_event(sim_time, "base", "hp_drop", "%.1f->%.1f" % [base_hp, scene.base.health])
			base_hp = scene.base.health
		if scene.base.health <= 0.0 or scene.game_over:
			_write_event(sim_time, "run", "base_destroyed", "")
			break
		if int(run["spawned"]) >= bug_count and alive_nodes.is_empty():
			break

	# Добираем финальные позиции в траекторию.
	for key_value: Variant in (run["bugs"] as Dictionary).keys():
		var record: Dictionary = (run["bugs"] as Dictionary)[key_value] as Dictionary
		if bool(record.get("alive", true)):
			_write_traj(sim_time, str(key_value), _state_name(int(record.get("state", 0))), record.get("last_pos", Vector2.ZERO) as Vector2, float(record.get("hp", 0.0)))

	_close_outputs()
	_print_summary(run, sim_time, scene)
	scene.queue_free()
	await get_tree().process_frame


## Сценарий narrow (039): поперёк подхода от стороны спавна к базе ставится стена скал (ядро на сетке)
## с проходом в 1 клетку. Проверка остановок в узком проходе.
func _apply_narrow_scenario(scene: GrayboxVerticalSlice, side: int) -> void:
	var base_cell: Vector2i = scene._cell_from_position(scene.base.position)
	var directions: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
	var forward: Vector2i = directions[clampi(side, 0, directions.size() - 1)]
	var spawn_cell: Vector2i = scene._cell_from_position(scene.side_spawn_positions[clampi(side, 0, scene.side_spawn_positions.size() - 1)])
	# Стена поперёк направления к спавну: при forward по X стена вертикальная (x = wall_center.x),
	# при forward по Y — горизонтальная (y = wall_center.y). Проход в 1 клетку на линии спавна.
	var wall_center: Vector2i = base_cell + forward * 10
	var gap: Vector2i = wall_center
	if forward.x != 0:
		gap.y = clampi(spawn_cell.y, 2, MapGrid.HEIGHT - 3)
		for y: int in MapGrid.HEIGHT:
			if y != gap.y:
				scene.grid.set_rock_core(Vector2i(wall_center.x, y), true)
	else:
		gap.x = clampi(spawn_cell.x, 2, MapGrid.WIDTH - 3)
		for x: int in MapGrid.WIDTH:
			if x != gap.x:
				scene.grid.set_rock_core(Vector2i(x, wall_center.y), true)
	for offset: Vector2i in [Vector2i.ZERO, -forward, forward]:
		var cell: Vector2i = gap + offset
		scene.grid.set_rock_core(cell, false)
		scene.grid.set_rock_buffer(cell, false)
	print("[bug_sim] narrow: wall=%s gap=%s forward=%s" % [str(wall_center), str(gap), str(forward)])


## Сценарий far_shot (035): зум и камера как у игрока на другой стороне, база по желанию со щитом.
func _apply_scenario_setup(scene: GrayboxVerticalSlice, side: int) -> void:
	var scenario: String = str(_args.get("scenario", "default")).strip_edges().to_lower()
	if scenario == "narrow":
		_apply_narrow_scenario(scene, side)
		return
	if scenario != "far_shot":
		return
	var zoom: float = clampf(float(_args.get("zoom", 1.0)), scene.MIN_MAP_ZOOM, scene.MAX_MAP_ZOOM)
	var focus: Vector2 = scene.base.global_position
	if side >= 0 and side < scene.side_spawn_positions.size():
		focus = scene.entities.to_global(scene.side_spawn_positions[side])
	scene._set_map_zoom(zoom, focus)
	if bool(_args.get("shield", false)) and scene.base.building_shield != null:
		scene.base.building_shield.install(1)
		print("[bug_sim] far_shot: side=%s zoom=%.2f shield=%s focus=(%.0f,%.0f)" % [SIDE_NAMES[side], scene.map_zoom, str(scene.base.building_shield != null and scene.base.building_shield.is_installed()), focus.x, focus.y])


func _scenario_placements(scene: GrayboxVerticalSlice) -> Array:
	var scenario: String = str(_args.get("scenario", "default")).strip_edges().to_lower()
	var base_cell: Vector2i = scene._cell_from_position(scene.base.position)
	if scenario == "column":
		var column_x: int = base_cell.x + 7
		var start_y: int = base_cell.y - 3
		var placements: Array = []
		for index: int in 5:
			placements.append({"building_id": SOLDIERS_ID, "cell": [column_x, start_y + index * 2], "level": 1})
		return placements
	if scenario != "towers_ring":
		return []
	# 031a: кольцо из 4 башен вокруг центра между базой и спавном. Слабая по защите (солдаты ур.1,
	# О=5, радиус 2) — ближняя к спавну точка кольца; остальные три сильные (лазерные ур.3, О=10,
	# радиус 3). Верхняя и нижняя лазерные башни простреливают клетки вокруг слабой — перекрёстный огонь.
	var side_text: String = str(_args.get("side", "right")).strip_edges().to_lower()
	var side_index: int = SIDE_NAMES.find(side_text)
	if side_index < 0:
		side_index = 1
	var directions: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
	var forward: Vector2i = directions[side_index]
	var perp: Vector2i = Vector2i(-forward.y, forward.x)
	var weak_offset: Vector2i = forward * 2
	var ring_offsets: Array[Vector2i] = [weak_offset, perp * 2, -perp * 2, -forward * 2]
	var ring_centers: Array[Vector2i] = []
	for shift: int in range(6, 12):
		ring_centers.append(base_cell + forward * shift)
		ring_centers.append(base_cell + forward * shift + perp)
		ring_centers.append(base_cell + forward * shift - perp)
	var chosen_center: Vector2i = base_cell + forward * 8
	for center_value: Vector2i in ring_centers:
		var all_free: bool = true
		for offset: Vector2i in ring_offsets:
			var cell: Vector2i = center_value + offset
			if not scene.grid.is_valid_cell(cell) or not scene.grid.is_buildable(cell):
				all_free = false
				break
		if all_free:
			chosen_center = center_value
			break
	var placements: Array = []
	for offset: Vector2i in ring_offsets:
		var cell: Vector2i = chosen_center + offset
		var is_weak: bool = offset == weak_offset
		placements.append({
			"building_id": SOLDIERS_ID if is_weak else LASER_TOWER_ID,
			"cell": [cell.x, cell.y],
			"level": 1 if is_weak else 3
		})
	return placements


func _place_towers(scene: GrayboxVerticalSlice, seed_value: int) -> int:
	var spec: String = str(_args.get("towers", "none")).strip_edges()
	var placements: Array = []
	if spec == "none" or spec.is_empty():
		placements = _scenario_placements(scene)
		if placements.is_empty():
			return 0
		if str(_args.get("scenario", "default")).strip_edges().to_lower() == "towers_ring":
			print("[bug_sim] towers_ring placements: %s" % str(placements))
	elif spec == "random":
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = seed_value
		var ids: Array[int] = []
		for token: String in str(_args.get("tower_ids", "163")).split(","):
			if token.strip_edges().is_valid_int():
				ids.append(int(token.strip_edges()))
		if ids.is_empty():
			ids.append(SOLDIERS_ID)
		var count: int = int(_args.get("tower_count", 4))
		var base_cell: Vector2i = scene._cell_from_position(scene.base.position)
		var attempts: int = 0
		while placements.size() < count and attempts < 500:
			attempts += 1
			var cell: Vector2i = Vector2i(rng.randi_range(2, MapGrid.WIDTH - 3), rng.randi_range(2, MapGrid.HEIGHT - 3))
			if Vector2(cell).distance_to(Vector2(base_cell)) < 6.0:
				continue
			placements.append({"building_id": ids[rng.randi_range(0, ids.size() - 1)], "cell": [cell.x, cell.y], "level": 1})
	else:
		var json_text: String = spec
		if FileAccess.file_exists(spec):
			json_text = FileAccess.get_file_as_string(spec)
		elif FileAccess.file_exists("res://" + spec):
			json_text = FileAccess.get_file_as_string("res://" + spec)
		var parsed: Variant = JSON.parse_string(json_text)
		if parsed is Array:
			for item_value: Variant in parsed as Array:
				if item_value is Dictionary:
					placements.append(item_value as Dictionary)
	var placed: int = 0
	for item_value: Variant in placements:
		var item: Dictionary = item_value as Dictionary
		var id: int = int(item.get("building_id", SOLDIERS_ID))
		var cell_array: Variant = item.get("cell", [0, 0])
		var cell: Vector2i = Vector2i.ZERO
		if cell_array is Array and (cell_array as Array).size() >= 2:
			cell = Vector2i(int((cell_array as Array)[0]), int((cell_array as Array)[1]))
		var level: int = int(item.get("level", 1))
		if _place_tower(scene, id, cell, level):
			placed += 1
		else:
			print("[bug_sim] tower rejected: id=%d cell=%s" % [id, str(cell)])
	return placed


func _place_tower(scene: GrayboxVerticalSlice, building_id: int, cell: Vector2i, level: int) -> bool:
	for footprint_cell: Vector2i in scene._footprint_cells(cell, building_id):
		if not scene.grid.is_valid_cell(footprint_cell) or not scene.grid.is_buildable(footprint_cell):
			return false
	var building_scene: PackedScene = scene._scene_for_building(building_id)
	var tower: GrayboxTower = building_scene.instantiate() as GrayboxTower
	tower.building_id = building_id
	tower.position = scene._building_world_position(cell, building_id)
	tower.z_index = 5
	scene.towers.add_child(tower)
	scene._apply_research_bonus_to_tower(tower)
	tower.destroyed.connect(scene._on_tower_destroyed.bind(tower))
	scene.tower_cells[tower] = cell
	var clearance: Array[Vector2i] = scene._clearance_cells(cell, building_id)
	scene.tower_footprints[tower] = clearance
	for footprint_cell: Vector2i in clearance:
		if scene.grid.is_valid_cell(footprint_cell):
			scene.grid.set_occupied(footprint_cell, true)
	for _step: int in range(maxi(level, 1) - 1):
		tower.upgrade(false)
	tower.add_to_group("sim_tower")
	scene._invalidate_bug_danger_map()
	return true


func _spawn_one(scene: GrayboxVerticalSlice, run: Dictionary, side: int, bug_id: int, level: int, is_boss: bool, seed_value: int, spawn_time: float, group_id: int = -1, group_index: int = 0) -> void:
	var index: int = int(run["spawned"])
	# Та же точка, что у волны: сторона плюс детерминированный разброс ±0.5 клетки по обеим осям.
	var spawn_position: Vector2 = scene._wave_spawn_position(side, index)
	var before_count: int = scene.enemies.get_child_count()
	scene._spawn_bug(spawn_position, false, bug_id, level, is_boss, -1, group_id, group_index)
	var bug: GrayboxBug = null
	if scene.enemies.get_child_count() > before_count:
		bug = scene.enemies.get_child(scene.enemies.get_child_count() - 1) as GrayboxBug
	if bug == null:
		return
	var key: String = "b%d" % index
	bug.name = key
	bug.set_meta("sim_id", key)
	# Детерминированные генераторы на жука: _ready делает randomize().
	bug.range_rng.seed = seed_value * 31 + index * 7919 + 17
	bug.reroll_range_cells()
	bug.ai_rng.seed = seed_value * 61 + index * 104729 + 23
	if bug.ai_env_provider.is_valid():
		bug._ai_scan_timer = bug.ai_rng.randf() * BugAiLite.SCAN_INTERVAL_SEC
	var start_cell: Vector2i = _clamp_cell(scene._cell_from_position(spawn_position))
	var goal_cell: Vector2i = scene._base_front_goal_cell()
	if GameBalance.BUG_AI_MODE == GameBalance.BUG_AI_MODE_LITE and bug.base_goal_cell != BugAiLite.NO_CELL:
		goal_cell = bug.base_goal_cell
	var shortest: float = _shortest_grid_distance(scene, spawn_position, start_cell, goal_cell)
	(run["bugs"] as Dictionary)[key] = {
		"id": key,
		"spawn_time": spawn_time,
		"spawn_pos": spawn_position,
		"hp": bug.health,
		"state": bug.ai_state,
		"last_state": -1,
		"last_hit_ms": bug.last_hit_ms,
		"alive": true,
		"last_pos": spawn_position,
		"path_length": 0.0,
		"shortest_length": shortest,
		"last_sample_time": -100.0,
		"hit_building_count": 0,
		"hit_base_count": 0,
		"stuck": false,
		"stuck_since": -1.0,
		"stuck_anchor": spawn_position,
		"stuck_anchor_time": spawn_time,
		"state_changes": 0,
		"first_hit_time": -1.0,
		"attack_cell_changes": 0,
		"last_attack_cell": BugAiLite.NO_CELL,
		"fight_started": false,
		"first_target_label": "",
		"first_attack_cell": "",
		# 039: события остановок и откатов от базы.
		"observe_pos": spawn_position,
		"stop_time": 0.0,
		"stop_reported": false,
		"base_dist_min": INF,
		"backtrack_active": false,
		"backtracks": 0,
		"ever_leader": false,
		"ever_follower": false
	}
	_write_event(spawn_time, key, "spawn", "pos=(%.1f,%.1f)" % [spawn_position.x, spawn_position.y])


func _clamp_cell(cell: Vector2i) -> Vector2i:
	return Vector2i(clampi(cell.x, 0, MapGrid.WIDTH - 1), clampi(cell.y, 0, MapGrid.HEIGHT - 1))


func _shortest_grid_distance(scene: GrayboxVerticalSlice, spawn_position: Vector2, start_cell: Vector2i, goal_cell: Vector2i) -> float:
	var ignore_buildings: bool = scene._bug_path_ignores_buildings()
	var cells: Array[Vector2i] = scene.navigation.find_path(start_cell, goal_cell, ignore_buildings)
	if cells.is_empty():
		return spawn_position.distance_to(scene.base.position)
	var world_path: Array[Vector2] = []
	for cell: Vector2i in cells:
		world_path.append(scene._slice_world_from_cell(cell))
	# Та же выпрямлялка, что у пути жука: эталон — кратчайший сглаженный маршрут к своей цели, а не ломаная по клеткам.
	var smoothed: Array[Vector2] = scene._smooth_world_path(spawn_position, world_path, ignore_buildings)
	if smoothed.is_empty():
		return 0.0
	var total: float = spawn_position.distance_to(smoothed[0])
	for index: int in range(1, smoothed.size()):
		total += smoothed[index - 1].distance_to(smoothed[index])
	return total


func _state_name(state: int) -> String:
	if state >= 0 and state < GrayboxBug.AiState.keys().size():
		return str(GrayboxBug.AiState.keys()[state])
	return "classic"


## 031b: макс. живых, разброс группы в WALK (клетки), время зачистки, физика мс/тик и
## число разных жуков, получивших урон за последнюю секунду (замена «башни стреляют по разным жукам»).
func _observe_group_metrics(run: Dictionary, alive_nodes: Array, sim_time: float, tick_ms: float) -> void:
	run["max_alive"] = maxi(int(run["max_alive"]), alive_nodes.size())
	var damage_log: Dictionary = run["damage_log"] as Dictionary
	for bug_value: Variant in alive_nodes:
		var bug: GrayboxBug = bug_value as GrayboxBug
		if bug.has_meta("sim_hp") and bug.health < float(bug.get_meta("sim_hp")):
			damage_log[bug.get_instance_id()] = sim_time
		bug.set_meta("sim_hp", bug.health)
		var leader: GrayboxBug = bug.group_leader_bug()
		if leader != null and bug.ai_state == GrayboxBug.AiState.WALK:
			run["group_spread_max"] = maxf(float(run["group_spread_max"]), bug.position.distance_to(leader.position) / 32.0)
	for id: Variant in damage_log.keys():
		if sim_time - float(damage_log[id]) > 1.0:
			damage_log.erase(id)
	run["bugs_damaged_same_time"] = maxi(int(run["bugs_damaged_same_time"]), damage_log.size())
	if tick_ms > 0.0:
		run["physics_ms_total"] = float(run["physics_ms_total"]) + tick_ms
		run["physics_ticks"] = int(run["physics_ticks"]) + 1
		if alive_nodes.size() >= GameBalance.BUG_MAX_ALIVE:
			run["physics_ms_30_total"] = float(run["physics_ms_30_total"]) + tick_ms
			run["physics_ticks_30"] = int(run["physics_ticks_30"]) + 1
	if alive_nodes.is_empty() and int(run["spawned"]) >= int(run["bug_count"]) and float(run["time_to_clear_wave"]) < 0.0:
		run["time_to_clear_wave"] = sim_time


func _observe_bug(scene: GrayboxVerticalSlice, run: Dictionary, bug: GrayboxBug, key: String, sim_time: float, dt: float, alive_nodes: Array = []) -> void:
	var records: Dictionary = run["bugs"] as Dictionary
	if not records.has(key):
		return
	var record: Dictionary = records[key] as Dictionary
	var state_now: int = bug.ai_state if bug.ai_env_provider.is_valid() else -1
	var state_label: String = _state_name(state_now) if state_now >= 0 else "classic"
	# 039: роль в группе на спавне (лидер/последователь/одиночка) для событий и сводки.
	if bug.group_id >= 0 and bug.group_index == 0:
		record["ever_leader"] = true
	if bug.group_id >= 0 and bug.group_index > 0:
		record["ever_follower"] = true
	# 039: walk_stops — скорость < 20% нормальной дольше 0.5 с вне FIGHT.
	var map_scale_now: float = maxf(bug.map_scale(), 0.01)
	var obs_pos: Vector2 = bug.position
	var prev_obs_pos: Vector2 = record.get("observe_pos", obs_pos) as Vector2
	record["observe_pos"] = obs_pos
	var current_speed: float = obs_pos.distance_to(prev_obs_pos) / map_scale_now / maxf(dt, 0.0001)
	var normal_speed: float = maxf(bug.speed, 1.0)
	var fighting_now: bool = state_now == GrayboxBug.AiState.FIGHT
	if fighting_now:
		record["stop_time"] = 0.0
		record["stop_reported"] = false
	elif current_speed < normal_speed * 0.2:
		var stop_time: float = float(record.get("stop_time", 0.0)) + dt
		record["stop_time"] = stop_time
		if stop_time >= 0.5 and not bool(record.get("stop_reported", false)):
			record["stop_reported"] = true
			run["walk_stops"] = int(run["walk_stops"]) + 1
			record["walk_stops"] = int(record.get("walk_stops", 0)) + 1
			var stop_base_dist: float = _sim_base_distance_map(scene, bug)
			_write_event(sim_time, key, "walk_stop", "state=%s pos=(%.1f,%.1f) speed=%.1f/%.1f %s" % [state_label, bug.position.x, bug.position.y, current_speed, normal_speed, _sim_bug_context(scene, bug, key, alive_nodes, stop_base_dist, state_now)])
	else:
		record["stop_time"] = 0.0
		record["stop_reported"] = false
	# 039: backtracks — расстояние до базы выросло больше чем на клетку после минимума.
	var base_dist: float = _sim_base_distance_map(scene, bug)
	var base_dist_min: float = float(record.get("base_dist_min", INF))
	if base_dist < base_dist_min:
		record["base_dist_min"] = base_dist
		record["backtrack_active"] = false
	elif base_dist > base_dist_min + float(MapGrid.CELL_SIZE) and not bool(record.get("backtrack_active", false)):
		record["backtrack_active"] = true
		record["backtracks"] = int(record.get("backtracks", 0)) + 1
		run["backtracks"] = int(run["backtracks"]) + 1
		_write_event(sim_time, key, "backtrack", "state=%s pos=(%.1f,%.1f) base_d=%.1f min_d=%.1f rise=%.1f %s" % [state_label, bug.position.x, bug.position.y, base_dist, base_dist_min, base_dist - base_dist_min, _sim_bug_context(scene, bug, key, alive_nodes, base_dist, state_now)])
	# Переходы состояний.
	if state_now != int(record.get("last_state", -1)):
		if state_now >= 0 and ai_debug_sim:
			print("[sim state] t=%.2f %s %s->%s pos_local=%s aim_local=%s dist=%.2f reach=%.2f map_scale=%.3f" % [sim_time, key, _state_name(int(record.get("last_state", -1))), state_label, str(bug.position), str(bug.get_parent().to_local(bug._aim_global()) if is_instance_valid(bug.target) else Vector2.ZERO), bug.global_position.distance_to(bug._aim_global()) if is_instance_valid(bug.target) else -1.0, bug.attack_reach(), bug.map_scale()])
		if int(record.get("last_state", -1)) >= 0:
			_write_event(sim_time, key, "state", "%s->%s" % [_state_name(int(record["last_state"])), state_label])
			record["state_changes"] = int(record.get("state_changes", 0)) + 1
		record["last_state"] = state_now
		# Разворот после боя/подхода — штатный поворот к новой цели, а не метание: направление сравниваем заново.
		record["sample_dir"] = Vector2.ZERO
	record["state"] = state_now if state_now >= 0 else 0
	record["hp"] = bug.health
	# 031a: сколько раз жук менял клетку атаки до начала боя (ожидание: не растёт).
	# Сброс клетки при возврате в WALK не считается сменой: сравниваем только выбранные клетки.
	var attack_cell_now: Vector2i = bug.ai_attack_cell
	if not bool(record.get("fight_started", false)):
		if state_now == GrayboxBug.AiState.FIGHT:
			record["fight_started"] = true
		elif attack_cell_now != BugAiLite.NO_CELL:
			var previous_attack_cell: Vector2i = record.get("last_attack_cell", BugAiLite.NO_CELL)
			if previous_attack_cell != BugAiLite.NO_CELL and attack_cell_now != previous_attack_cell:
				record["attack_cell_changes"] = int(record.get("attack_cell_changes", 0)) + 1
				run["attack_cell_changes"] = int(run["attack_cell_changes"]) + 1
				_write_event(sim_time, key, "attack_cell", "%s->%s" % [str(previous_attack_cell), str(attack_cell_now)])
			record["last_attack_cell"] = attack_cell_now
			var attack_cell_key: String = str(attack_cell_now)
			(run["attack_cells"] as Dictionary)[attack_cell_key] = true
			if str(record.get("first_attack_cell", "")).is_empty():
				record["first_attack_cell"] = attack_cell_key
	# Защита 035: отменённые дальние выстрелы этого жука.
	var cancelled_now: int = bug.far_shots_cancelled
	var cancelled_before: int = int(record.get("far_shots_cancelled", 0))
	if cancelled_now > cancelled_before:
		record["far_shots_cancelled"] = cancelled_now
		run["far_shots_cancelled"] = int(run["far_shots_cancelled"]) + cancelled_now - cancelled_before
		_write_event(sim_time, key, "far_shot_cancelled", "total=%d" % cancelled_now)
	# Какие здания становились целью жуков (уникальные экземпляры).
	var targeted_node: Node2D = null
	if is_instance_valid(bug.ai_target):
		targeted_node = bug.ai_target
	elif is_instance_valid(bug.target) and not (bug.target is GrayboxBase):
		targeted_node = bug.target
	if targeted_node is GrayboxTower:
		(run["targeted_buildings"] as Dictionary)[targeted_node.get_instance_id()] = true
		var targeted_label: String = _target_label(scene, targeted_node, bug)
		(run["targeted_labels"] as Dictionary)[targeted_label] = true
		if str(record.get("first_target_label", "")).is_empty():
			record["first_target_label"] = targeted_label
			_write_event(sim_time, key, "target", targeted_label)
	# Переключение цели пути к базе: последняя точка пути в WALK к базе не должна прыгать между сторонами базы.
	if state_now <= 0 and not bug.path_points.is_empty() and bug.path_target == scene.base and bug.target == scene.base:
		var goal_point: Vector2 = bug.path_points[bug.path_points.size() - 1]
		if record.has("goal") and (record["goal"] as Vector2).distance_to(goal_point) > 1.0:
			record["goal_switches"] = int(record.get("goal_switches", 0)) + 1
			run["goal_switches"] = int(run["goal_switches"]) + 1
			_write_event(sim_time, key, "goal_switch", "(%.0f,%.0f)->(%.0f,%.0f)" % [(record["goal"] as Vector2).x, (record["goal"] as Vector2).y, goal_point.x, goal_point.y])
		record["goal"] = goal_point
	# Пройденный путь.
	var last_pos: Vector2 = record.get("last_pos", bug.position) as Vector2
	var moved: float = last_pos.distance_to(bug.position)
	if moved < 50.0:
		record["path_length"] = float(record.get("path_length", 0.0)) + moved
	record["last_pos"] = bug.position
	# Удар (last_hit_ms обновляется в момент выстрела/удара).
	if bug.last_hit_ms != int(record.get("last_hit_ms", -1000000)):
		record["last_hit_ms"] = bug.last_hit_ms
		var target_node: Variant = null
		if is_instance_valid(bug.target):
			target_node = bug.target
		elif is_instance_valid(bug.ai_target):
			target_node = bug.ai_target
		var target_label: String = _target_label(scene, target_node, bug)
		var is_base_hit: bool = target_label == "base"
		if is_base_hit:
			record["hit_base_count"] = int(record.get("hit_base_count", 0)) + 1
			run["hits_by_base"] = int(run["hits_by_base"]) + 1
			if float(run["first_hit_base"]) < 0.0:
				run["first_hit_base"] = sim_time
		else:
			record["hit_building_count"] = int(record.get("hit_building_count", 0)) + 1
			run["hits_by_building"] = int(run["hits_by_building"]) + 1
			if target_node is GrayboxTower:
				(run["targeted_buildings"] as Dictionary)[(target_node as GrayboxTower).get_instance_id()] = true
			if float(run["first_hit_building"]) < 0.0:
				run["first_hit_building"] = sim_time
		if float(record.get("first_hit_time", -1.0)) < 0.0:
			record["first_hit_time"] = sim_time
		var hit_detail: String = "%s at %s" % [target_label, state_label]
		if is_base_hit and is_instance_valid(bug.ai_base if bug.ai_base != null else bug.target):
			var hit_base: GrayboxBase = (bug.ai_base if bug.ai_base != null else bug.target) as GrayboxBase
			if hit_base != null:
				var base_distance: float = hit_base.attack_footprint_distance_global(bug.global_position) if bug.range_cells < 2 else hit_base.attack_edge_distance_global(bug.global_position)
				var edge_map: float = base_distance / bug.map_scale()
				hit_detail += " edge_d=%.1f" % edge_map
				var far_limit: float = bug.attack_reach() + 2.0
				if edge_map > far_limit:
					# 035: ни один выстрел по базе не дальше радиуса удара (+2 на погрешность).
					run["far_base_shots"] = int(run["far_base_shots"]) + 1
					run["far_shot_assert"] = false
					push_error("[bug_sim] дальний выстрел по базе: %s edge_d=%.1f limit=%.1f side=%s zoom=%.2f" % [key, edge_map, far_limit, SIDE_NAMES[int(run["side"])], float(run.get("zoom", 1.0))])
		_write_event(sim_time, key, "hit", hit_detail)
	# Stuck: не в бою, не бьёт, почти не двигается STUCK_WINDOW_SEC.
	var fighting: bool = state_now == GrayboxBug.AiState.FIGHT
	var recently_hit: bool = bug.last_hit_ms > 0 and Time.get_ticks_msec() - bug.last_hit_ms < int(STUCK_WINDOW_SEC * 1000.0)
	if fighting or recently_hit:
		record["stuck_anchor"] = bug.position
		record["stuck_anchor_time"] = sim_time
	else:
		var anchor: Vector2 = record.get("stuck_anchor", bug.position) as Vector2
		var anchor_time: float = float(record.get("stuck_anchor_time", sim_time))
		if anchor.distance_to(bug.position) > STUCK_MIN_MOVE_PX:
			record["stuck_anchor"] = bug.position
			record["stuck_anchor_time"] = sim_time
			record["stuck"] = false
		elif sim_time - anchor_time >= STUCK_WINDOW_SEC:
			if not bool(record.get("stuck", false)):
				record["stuck"] = true
				run["stuck_events"] = int(run["stuck_events"]) + 1
				_write_event(sim_time, key, "stuck", "state=%s pos=(%.1f,%.1f)" % [state_label, bug.position.x, bug.position.y])
	# Траектория раз в 0.25 с.
	if sim_time - float(record.get("last_sample_time", -100.0)) >= SAMPLE_INTERVAL_SEC - 0.0001:
		record["last_sample_time"] = sim_time
		_write_traj(sim_time, key, state_label, bug.position, bug.health)
		var sample_pos: Vector2 = record.get("sample_pos", bug.position) as Vector2
		var step_vec: Vector2 = bug.position - sample_pos
		if step_vec.length() > 3.0 and step_vec.length() < 50.0:
			var previous_vec: Vector2 = record.get("sample_dir", Vector2.ZERO) as Vector2
			if previous_vec.length() > 3.0 and absf(previous_vec.angle_to(step_vec)) > deg_to_rad(100.0):
				record["reversals"] = int(record.get("reversals", 0)) + 1
				run["reversals"] = int(run["reversals"]) + 1
				_write_event(sim_time, key, "reversal", "%s pos=(%.0f,%.0f)" % [state_label, bug.position.x, bug.position.y])
			record["sample_dir"] = step_vec
		record["sample_pos"] = bug.position


## 039: расстояние до базы в единицах карты по площадке/контуру (не зависит от броска range_cells).
func _sim_base_distance_map(scene: GrayboxVerticalSlice, bug: GrayboxBug) -> float:
	var base_node: GrayboxBase = null
	if is_instance_valid(bug.ai_base) and bug.ai_base is GrayboxBase:
		base_node = bug.ai_base as GrayboxBase
	elif is_instance_valid(scene.base):
		base_node = scene.base
	if base_node == null:
		return INF
	var map_scale_now: float = maxf(bug.map_scale(), 0.01)
	if base_node.has_attack_footprint():
		return base_node.attack_footprint_distance_global(bug.global_position) / map_scale_now
	if base_node.attack_edge_set:
		return base_node.attack_edge_distance_global(bug.global_position) / map_scale_now
	return bug.global_position.distance_to(base_node.global_position) / map_scale_now


## 039: снимок окружения жука для события: роль в группе, соседи в радиусе расталкивания, причина.
func _sim_bug_context(scene: GrayboxVerticalSlice, bug: GrayboxBug, key: String, alive_nodes: Array, base_dist: float, state_now: int) -> String:
	var role: String = "solo"
	if bug.is_group_follower():
		role = "follower"
	elif bug.group_id >= 0:
		role = "leader"
	else:
		for other_value: Variant in alive_nodes:
			var other_bug: GrayboxBug = other_value as GrayboxBug
			if other_bug != null and other_bug != bug and other_bug.leader_id == bug.get_instance_id():
				role = "leader"
				break
	var leader_distance: float = -1.0
	if bug.is_group_follower():
		var leader: GrayboxBug = bug.group_leader_bug()
		if leader != null:
			leader_distance = bug.position.distance_to(leader.position)
	var neighbors: int = 0
	var near_walk: int = 0
	var near_fight: int = 0
	var nearest_dist: float = INF
	var nearest_key: String = "-"
	var nearest_state: String = "-"
	for other_value: Variant in alive_nodes:
		var other: GrayboxBug = other_value as GrayboxBug
		if other == null or other == bug or not is_instance_valid(other):
			continue
		var distance: float = bug.position.distance_to(other.position)
		if distance < 44.0:
			neighbors += 1
			if other.ai_env_provider.is_valid() and other.ai_state == GrayboxBug.AiState.FIGHT:
				near_fight += 1
			else:
				near_walk += 1
			if distance < nearest_dist:
				nearest_dist = distance
				nearest_key = str(other.get_meta("sim_id", other.name))
				nearest_state = _state_name(other.ai_state) if other.ai_env_provider.is_valid() else "classic"
	var nearest_text: String = "%.1f" % nearest_dist if neighbors > 0 else "-1.0"
	var reason: String = _sim_stop_reason(scene, bug, role, state_now, neighbors, nearest_dist, base_dist)
	return "role=%s group=%d leader_d=%.1f neighbors=%d(walk=%d,fight=%d) nearest=%s:%s/%s base_d=%.1f reason=%s" % [
		role, bug.group_id, leader_distance, neighbors, near_walk, near_fight, nearest_key, nearest_text, nearest_state, base_dist, reason
	]


func _sim_stop_reason(scene: GrayboxVerticalSlice, bug: GrayboxBug, role: String, state_now: int, neighbors: int, nearest_dist: float, base_dist: float) -> String:
	if role == "follower":
		var leader: GrayboxBug = bug.group_leader_bug()
		if leader == null:
			return "follower_no_leader"
		if leader.ai_state != GrayboxBug.AiState.WALK:
			return "leader_not_walk"
		var dest: Vector2 = bug.ai_follow_destination_global(leader)
		var dest_dist: float = bug.global_position.distance_to(dest) / maxf(bug.map_scale(), 0.01)
		if dest_dist <= bug.GROUP_FOLLOW_STOP_PX + 4.0:
			return "follow_stop"
		if not bug._group_follow_line_passable(leader):
			return "follow_rock_line"
		if neighbors > 0:
			return "crowd_push"
		return "follow_steer"
	if state_now == GrayboxBug.AiState.APPROACH:
		return "crowd_push" if neighbors > 0 else "approach"
	if state_now == GrayboxBug.AiState.WALK:
		if bug._ai_blocked_timer > 0.0:
			return "blocked_building"
		if base_dist <= 40.0:
			return "near_base"
		if neighbors > 0:
			return "crowd_push"
		return "walk_steer"
	if neighbors > 0:
		return "crowd_push"
	return "other"


func _target_label(scene: GrayboxVerticalSlice, node: Variant, bug: GrayboxBug) -> String:
	if not (node is Node) or not is_instance_valid(node as Node):
		return "none"
	var node2d: Node2D = node as Node2D
	if node2d is GrayboxBase or node2d == scene.base or (is_instance_valid(bug.ai_base) and node2d == bug.ai_base):
		return "base"
	if node2d is GrayboxTower:
		var tower: GrayboxTower = node2d as GrayboxTower
		var cell: Vector2i = scene._cell_from_position(scene.entities.to_local(tower.global_position))
		return "tower:%d@%s" % [tower.building_id, str(cell)]
	if node2d != null:
		return node2d.name
	return "none"


func _snapshot_building_hp(scene: GrayboxVerticalSlice) -> Dictionary:
	var snapshot: Dictionary = {}
	for child: Node in scene.towers.get_children():
		var tower: GrayboxTower = child as GrayboxTower
		if is_instance_valid(tower):
			snapshot[tower.get_instance_id()] = tower.health
	return snapshot


func _observe_buildings(scene: GrayboxVerticalSlice, run: Dictionary, snapshot: Dictionary, sim_time: float) -> void:
	for child: Node in scene.towers.get_children():
		var tower: GrayboxTower = child as GrayboxTower
		if not is_instance_valid(tower):
			continue
		var id: int = tower.get_instance_id()
		var previous: float = float(snapshot.get(id, tower.health))
		if tower.health < previous - 0.001:
			snapshot[id] = tower.health
			_write_event(sim_time, _tower_label(scene, tower), "hp_drop", "%.1f->%.1f" % [previous, tower.health])
		elif tower.health > previous:
			snapshot[id] = tower.health


func _tower_label(scene: GrayboxVerticalSlice, tower: GrayboxTower) -> String:
	var cell: Vector2i = scene._cell_from_position(scene.entities.to_local(tower.global_position))
	return "tower:%d@%s" % [tower.building_id, str(cell)]


func _make_prefix(side: int, mode_text: String, seed_value: int) -> String:
	var custom: String = str(_args.get("out", "")).strip_edges()
	if not custom.is_empty():
		return custom
	if str(_args.get("scenario", "default")).strip_edges().to_lower() == "far_shot":
		var zoom: float = clampf(float(_args.get("zoom", 1.0)), 0.75, 1.5)
		return "sim_far_shot_%s_z%.2f_%s_seed%d" % [SIDE_NAMES[side], zoom, "shield" if bool(_args.get("shield", false)) else "noshield", seed_value]
	return "sim_%s_%s_seed%d" % [mode_text, SIDE_NAMES[side], seed_value]


func _open_outputs(prefix: String) -> void:
	_out_prefix = prefix
	var dir_path: String = ProjectSettings.globalize_path(SIM_DIR)
	DirAccess.make_dir_recursive_absolute(dir_path)
	_traj_file = FileAccess.open("%s/%s_trajectory.csv" % [SIM_DIR, prefix], FileAccess.WRITE)
	_events_file = FileAccess.open("%s/%s_events.csv" % [SIM_DIR, prefix], FileAccess.WRITE)
	if _traj_file != null:
		_traj_file.store_line("time,bug,state,x,y,hp")
	if _events_file != null:
		_events_file.store_line("time,bug,event,detail")


func _close_outputs() -> void:
	if _traj_file != null:
		_traj_file.close()
		_traj_file = null
	if _events_file != null:
		_events_file.close()
		_events_file = null


func _write_traj(time_value: float, bug_id: String, state_label: String, position: Vector2, hp: float) -> void:
	if _traj_file != null:
		_traj_file.store_line("%.2f,%s,%s,%.1f,%.1f,%.1f" % [time_value, bug_id, state_label, position.x, position.y, hp])


func _write_event(time_value: float, bug_id: String, event: String, detail: String) -> void:
	if _events_file != null:
		_events_file.store_line("%.2f,%s,%s,%s" % [time_value, bug_id, event, detail])


func _joined_keys(source: Dictionary) -> String:
	var keys: Array[String] = []
	for key_value: Variant in source.keys():
		keys.append(str(key_value))
	keys.sort()
	return ";".join(keys)


func _print_summary(run: Dictionary, sim_time: float, scene: GrayboxVerticalSlice) -> void:
	var records: Dictionary = run["bugs"] as Dictionary
	var total_path: float = 0.0
	var total_shortest: float = 0.0
	var total_path_alive: float = 0.0
	var count_path: int = 0
	for key_value: Variant in records.keys():
		var record: Dictionary = records[key_value] as Dictionary
		var path_length: float = float(record.get("path_length", 0.0))
		var shortest: float = float(record.get("shortest_length", 0.0))
		total_path += path_length
		total_shortest += shortest
		count_path += 1
	var ratio: float = total_path / total_shortest if total_shortest > 0.0 else 0.0
	print("=== bug_sim summary ===")
	print("mode=%s side=%s(%d) seed=%d type=%d count=%d towers=%d sim_time=%.1f" % [run["mode"], run["side_name"], int(run["side"]), int(run["seed"]), int(run["bug_type"]), int(run["bug_count"]), int(run["towers_placed"]), sim_time])
	print("spawned=%d dead=%d base_hp=%.1f base_destroyed=%s" % [int(run["spawned"]), int(run["dead"]), scene.base.health, str(scene.base.health <= 0.0 or scene.game_over)])
	print("first_hit_building_s=%.2f first_hit_base_s=%.2f" % [float(run["first_hit_building"]), float(run["first_hit_base"])])
	var targeted_count: int = (run["targeted_buildings"] as Dictionary).size()
	print("hits_by_building=%d hits_by_base=%d buildings_targeted=%d stuck=%d goal_switches=%d reversals=%d" % [int(run["hits_by_building"]), int(run["hits_by_base"]), targeted_count, int(run["stuck_events"]), int(run["goal_switches"]), int(run["reversals"])])
	print("attack_cell_changes=%d targeted_labels=[%s] attack_cells=[%s]" % [int(run["attack_cell_changes"]), _joined_keys(run["targeted_labels"] as Dictionary), _joined_keys(run["attack_cells"] as Dictionary)])
	print("far_base_shots=%d far_shots_cancelled=%d far_shot_assert=%s" % [int(run["far_base_shots"]), int(run["far_shots_cancelled"]), "ok" if bool(run["far_shot_assert"]) else "FAIL"])
	var physics_ms: float = float(run["physics_ms_total"]) / maxf(float(run["physics_ticks"]), 1.0)
	var physics_ms_30: float = float(run["physics_ms_30_total"]) / float(run["physics_ticks_30"]) if int(run["physics_ticks_30"]) > 0 else -1.0
	print("groups=%s max_alive=%d group_spread_max=%.2f time_to_clear_wave=%.2f bugs_damaged_same_time=%d physics_ms=%.3f physics_ms_30=%.3f" % ["on" if bool(run["groups"]) else "off", int(run["max_alive"]), float(run["group_spread_max"]), float(run["time_to_clear_wave"]), int(run["bugs_damaged_same_time"]), physics_ms, physics_ms_30])
	var leaders_total: int = 0
	var followers_total: int = 0
	var state_changes_total: int = 0
	for record_value: Variant in records.values():
		var record_data: Dictionary = record_value as Dictionary
		state_changes_total += int(record_data.get("state_changes", 0))
		if bool(record_data.get("ever_leader", false)):
			leaders_total += 1
		if bool(record_data.get("ever_follower", false)):
			followers_total += 1
	print("follow=%s leaders=%d followers=%d walk_stops=%d backtracks=%d" % ["on" if bool(run.get("follow", false)) else "off", leaders_total, followers_total, int(run["walk_stops"]), int(run["backtracks"])])
	print("state_changes=%d (на жука %.1f) base_edge_dist_at_hit: см. events.csv" % [state_changes_total, float(state_changes_total) / maxf(float(records.size()), 1.0)])
	print("avg_path_len=%.1f avg_shortest=%.1f path_ratio=%.2f" % [total_path / maxf(float(count_path), 1.0), total_shortest / maxf(float(count_path), 1.0), ratio])
	for key_value: Variant in records.keys():
		var record: Dictionary = records[key_value] as Dictionary
		var shortest: float = float(record.get("shortest_length", 0.0))
		var path_length: float = float(record.get("path_length", 0.0))
		print("  %s spawn_t=%.2f alive=%s state=%s hp=%.1f path=%.0f shortest=%.0f ratio=%.2f hits=%d(base %d) stuck=%s first_hit=%.2f target=%s cell=%s changes=%d" % [
			str(key_value), float(record.get("spawn_time", 0.0)), str(record.get("alive", false)), _state_name(int(record.get("state", 0))),
			float(record.get("hp", 0.0)), path_length, shortest, path_length / shortest if shortest > 0.0 else 0.0,
			int(record.get("hit_building_count", 0)) + int(record.get("hit_base_count", 0)), int(record.get("hit_base_count", 0)),
			str(record.get("stuck", false)), float(record.get("first_hit_time", -1.0)),
			str(record.get("first_target_label", "")), str(record.get("first_attack_cell", "")), int(record.get("attack_cell_changes", 0))
		])
	print("csv_dir=%s/%s_{trajectory,events}.csv" % [ProjectSettings.globalize_path(SIM_DIR), _out_prefix])
	# Краткая сводка рядом с CSV — для сравнения «до/после».
	var summary_path: String = "%s/%s_summary.csv" % [SIM_DIR, _out_prefix]
	var summary_file: FileAccess = FileAccess.open(summary_path, FileAccess.WRITE)
	if summary_file != null:
		summary_file.store_line("key,value")
		var summary: Dictionary = {
			"mode": run["mode"],
			"side": run["side_name"],
			"seed": int(run["seed"]),
			"bug_type": int(run["bug_type"]),
			"bug_count": int(run["bug_count"]),
			"towers_placed": int(run["towers_placed"]),
			"sim_time": "%.2f" % sim_time,
			"spawned": int(run["spawned"]),
			"dead": int(run["dead"]),
			"base_hp": "%.1f" % scene.base.health,
			"first_hit_building_s": "%.2f" % float(run["first_hit_building"]),
			"first_hit_base_s": "%.2f" % float(run["first_hit_base"]),
			"hits_by_building": int(run["hits_by_building"]),
			"hits_by_base": int(run["hits_by_base"]),
			"far_base_shots": int(run["far_base_shots"]),
			"far_shots_cancelled": int(run["far_shots_cancelled"]),
			"far_shot_assert": "ok" if bool(run["far_shot_assert"]) else "FAIL",
			"scenario": run["scenario"],
			"zoom": "%.2f" % float(run["zoom"]),
			"shield": int(bool(run["shield"])),
			"buildings_targeted": targeted_count,
			"targeted_labels": _joined_keys(run["targeted_labels"] as Dictionary),
			"attack_cells": _joined_keys(run["attack_cells"] as Dictionary),
			"attack_cell_changes": int(run["attack_cell_changes"]),
			"stuck": int(run["stuck_events"]),
			"goal_switches": int(run["goal_switches"]),
			"reversals": int(run["reversals"]),
			"state_changes": state_changes_total,
			"avg_path_len": "%.1f" % (total_path / maxf(float(count_path), 1.0)),
			"avg_shortest": "%.1f" % (total_shortest / maxf(float(count_path), 1.0)),
			"max_alive": int(run["max_alive"]),
			"follow": "on" if bool(run.get("follow", false)) else "off",
			"leaders": leaders_total,
			"followers": followers_total,
			"walk_stops": int(run["walk_stops"]),
			"backtracks": int(run["backtracks"]),
			"group_spread_max": "%.2f" % float(run["group_spread_max"]),
			"time_to_clear_wave": "%.2f" % float(run["time_to_clear_wave"]),
			"bugs_damaged_same_time": int(run["bugs_damaged_same_time"]),
			"physics_ms": "%.3f" % physics_ms,
			"physics_ms_30": "%.3f" % physics_ms_30,
			"path_ratio": "%.2f" % ratio
		}
		for key: String in summary.keys():
			summary_file.store_line("%s,%s" % [key, str(summary[key])])
		summary_file.close()
