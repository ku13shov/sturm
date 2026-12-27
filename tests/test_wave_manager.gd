class_name GrayboxWaveManagerTests
extends Node

const WAVE_MANAGER_SCRIPT: Script = preload("res://scripts/graybox_wave_manager.gd")
const GAME_SCENE: PackedScene = preload("res://scenes/gameplay/graybox_vertical_slice.tscn")
const SURVIVAL_ROWS: Array[int] = [0, 1, 2, 3]

func test_start_initializes_first_wave() -> void:
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.wave_counts = [2, 1]
	manager.opening_delay = 0.0
	var started: Array[Dictionary] = []
	manager.wave_started.connect(func(wave_number: int, enemy_count: int) -> void:
		started.append({"wave_number": wave_number, "enemy_count": enemy_count})
	)
	manager.start()
	assert(manager.running)
	assert(not manager.finished)
	assert(manager.wave_number == 1)
	assert(manager.pending_spawns == 2)
	assert(started.size() == 1)
	assert(started[0]["wave_number"] == 1)
	assert(started[0]["enemy_count"] == 2)
	manager.free()

func test_spawn_and_final_wave_completion() -> void:
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.wave_counts = [1]
	manager.opening_delay = 0.0
	manager.spawn_interval = 0.0
	var spawned: Array[int] = []
	var completed: Array[bool] = [false]
	manager.spawn_requested.connect(func(spawn_index: int) -> void:
		spawned.append(spawn_index)
	)
	manager.all_waves_complete.connect(func() -> void:
		completed[0] = true
	)
	manager.start()
	manager._process(0.1)
	assert(spawned == [0])
	assert(manager.pending_spawns == 0)
	assert(manager.active_enemies == 1)
	manager.notify_enemy_died()
	assert(manager.finished)
	assert(not manager.running)
	assert(completed[0])
	manager.free()

func test_request_next_wave_rejects_active_wave_and_starts_intermission_wave() -> void:
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.wave_counts = [1, 1]
	manager.opening_delay = 0.0
	manager.spawn_interval = 0.0
	manager.inter_wave_delay = 5.0
	manager.start()
	manager._process(0.1)
	assert(not manager.request_next_wave())
	manager.notify_enemy_died()
	assert(manager.next_wave_timer == 5.0)
	assert(manager.request_next_wave())
	assert(manager.wave_number == 2)
	assert(manager.pending_spawns == 1)
	assert(manager.next_wave_timer == 0.0)
	manager.free()

func test_build_plan_sets_wave_counts_and_seed() -> void:
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.build_plan(2468, 2, [0, 1, 2, 3])
	assert(manager.wave_seed == 2468)
	assert(manager.wave_plan.size() == 10)
	assert(manager.wave_counts.size() == 10)
	assert(manager.wave_counts[0] == 8)
	assert(manager.wave_counts[4] == 13)
	assert((manager.wave_plan[0] as Array).size() == manager.wave_counts[0])
	manager.free()

func test_current_spawn_entry_follows_plan_and_fallback() -> void:
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.build_plan(1357, 1, [0, 1, 2, 3])
	manager.opening_delay = 0.0
	manager.spawn_interval = 0.0
	var entries: Array[Dictionary] = []
	manager.spawn_requested.connect(func(_spawn_index: int) -> void:
		entries.append(manager.current_spawn_entry())
	)
	manager.start()
	for _spawn: int in range(manager.wave_counts[0]):
		manager._process(0.1)
	assert(entries.size() == 8)
	assert(entries[0] == (manager.wave_plan[0] as Array)[0])
	assert(entries[7] == (manager.wave_plan[0] as Array)[7])
	assert(entries[0]["enemy_id"] == 70)
	assert(entries[0]["level"] == 0)
	manager.free()

	var legacy: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	legacy.wave_counts = [1]
	legacy.opening_delay = 0.0
	legacy.spawn_interval = 0.0
	var legacy_entries: Array[Dictionary] = []
	legacy.spawn_requested.connect(func(_spawn_index: int) -> void:
		legacy_entries.append(legacy.current_spawn_entry())
	)
	legacy.start()
	legacy._process(0.1)
	assert(legacy_entries.size() == 1)
	assert(legacy_entries[0] == {"enemy_id": 70, "level": 0, "boss": false})
	legacy.free()

func test_save_restore_keeps_wave_seed_and_rebuilds_plan() -> void:
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.build_plan(8642, 2, [0, 1, 2, 3])
	manager.opening_delay = 0.0
	manager.start()
	var saved: Dictionary = manager.save_state()
	assert(saved["wave_seed"] == 8642)
	var restored: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	restored.restore_state(saved, 0)
	assert(restored.wave_seed == 8642)
	assert(restored.wave_plan == manager.wave_plan)
	assert(restored.wave_counts == manager.wave_counts)
	assert(restored.wave_number == 1)
	manager.free()
	restored.free()

func test_restore_old_save_without_seed_keeps_manual_wave_counts() -> void:
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.wave_counts = [2, 3]
	manager.restore_state({"wave_number": 2, "pending_spawns": 1, "running": true, "finished": false}, 0)
	assert(manager.wave_seed == 0)
	assert(manager.wave_plan.is_empty())
	assert(manager.wave_counts == [2, 3])
	assert(manager.wave_number == 2)
	assert(manager.pending_spawns == 1)
	manager.free()

func test_restore_state_clamps_runtime_values() -> void:
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.wave_counts = [2, 3]
	manager.spawn_interval = 0.8
	manager.inter_wave_delay = 2.5
	manager.restore_state({
		"wave_number": 99,
		"pending_spawns": 5000,
		"spawn_index": -4,
		"spawn_timer": 12.0,
		"next_wave_timer": -1.0,
		"running": true,
		"finished": false
	}, 3)
	assert(manager.wave_number == 2)
	assert(manager.pending_spawns == 1000)
	assert(manager.active_enemies == 3)
	assert(manager.spawn_index == 0)
	assert(manager.spawn_timer == 0.8)
	assert(manager.next_wave_timer == 0.0)
	assert(manager.running)
	assert(not manager.finished)
	manager.free()

func test_125_wave_plan_completes_on_wave_125() -> void:
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.build_plan(2468, 25, SURVIVAL_ROWS)
	assert(manager.wave_plan.size() == 125)
	assert(manager.wave_counts.size() == 125)
	manager.opening_delay = 0.0
	manager.spawn_interval = 0.0
	manager.inter_wave_delay = 0.0
	var started_waves: Array[int] = []
	var completed: Array[bool] = [false]
	manager.wave_started.connect(func(wave_number: int, _enemy_count: int) -> void:
		started_waves.append(wave_number)
	)
	manager.all_waves_complete.connect(func() -> void:
		completed[0] = true
	)
	manager.start()
	var guard: int = 0
	while not manager.finished and guard < 5000:
		guard += 1
		manager._process(0.0)
		while manager.active_enemies > 0:
			manager.notify_enemy_died()
	assert(manager.finished)
	assert(not manager.running)
	assert(manager.wave_number == 125)
	assert(started_waves.size() == 125)
	assert(started_waves[124] == 125)
	assert(completed[0])
	manager.free()

static func _spawn_side_of(position: Vector2) -> int:
	var limit: float = float(MapGrid.WIDTH) * MapGrid.CELL_SIZE * 0.5 + 48.0
	if position.y <= -limit + 0.5:
		return 0
	if position.x >= limit - 0.5:
		return 1
	if position.y >= limit - 0.5:
		return 2
	return 3

func _make_game() -> GrayboxVerticalSlice:
	var game: GrayboxVerticalSlice = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	get_tree().root.add_child(game)
	await get_tree().process_frame
	game.wave_manager.set_process(false)
	return game

func test_spawn_sides_follow_planner_stages() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	game.debug_spawn_mode = 0
	game._setup_spawn_planner(20261219)
	var main_side: int = game.spawn_planner.main_side
	# Цикл 1 (волны 1-5): одна главная сторона, сторона не меняется между волнами.
	for wave: int in range(1, 6):
		game._on_wave_started(wave, 8)
		assert(game._current_wave_side_plan.size() == 1)
		assert(int(game._current_wave_side_plan[0]["side"]) == main_side)
	# Волна 16 (цикл 4): открыта вторая сторона, в волне только активные стороны.
	game._on_wave_started(16, 8)
	assert(game._current_wave_side_plan.size() == 1)
	var cycle4_sides: Array = game.spawn_planner.cycle_plan(3)["active_sides"] as Array
	assert(cycle4_sides.size() == 2)
	assert(cycle4_sides.has(int(game._current_wave_side_plan[0]["side"])))
	assert(game._marker_sides_visible[int(game.spawn_planner.opened_side_for_cycle(3))])
	# Волна 46 (цикл 10): три стороны; волна 61 (цикл 13): четыре.
	assert((game.spawn_planner.cycle_plan(9)["active_sides"] as Array).size() == 3)
	assert((game.spawn_planner.cycle_plan(12)["active_sides"] as Array).size() == 4)
	# Главная сторона не меняется на границах циклов.
	assert(game.spawn_planner.main_side == main_side)
	assert(game.active_spawn_position == game.side_spawn_positions[main_side])
	game.queue_free()
	await get_tree().process_frame

func test_split_wave_spawns_from_several_sides() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	game.debug_spawn_mode = 0
	game._setup_spawn_planner(20261219)
	game.wave_manager.build_plan(20261219, 25, SURVIVAL_ROWS)
	var wave_number: int = 121
	var count: int = game.wave_manager.wave_counts[wave_number - 1]
	game.wave_manager.wave_number = wave_number
	game.wave_manager.pending_spawns = count
	game.wave_manager.spawn_index = 0
	game._on_wave_started(wave_number, count)
	assert(game._current_wave_side_plan.size() >= 2)
	var sides_used: Array[int] = []
	for i: int in range(count):
		game.wave_manager.pending_spawns -= 1
		game._on_wave_spawn_requested(game.wave_manager.spawn_index)
		game.wave_manager.spawn_index += 1
	var wave_bugs: Array[GrayboxBug] = []
	for child: Node in game.enemies.get_children():
		var bug: GrayboxBug = child as GrayboxBug
		if bug != null and bug.registered_with_wave:
			wave_bugs.append(bug)
	assert(wave_bugs.size() == count)
	for bug: GrayboxBug in wave_bugs:
		var side: int = _spawn_side_of(bug.position)
		if not sides_used.has(side):
			sides_used.append(side)
	assert(sides_used.size() >= 2)
	game.queue_free()
	await get_tree().process_frame

func test_debug_spawn_side_stays_fixed_between_waves() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	game.debug_spawn_mode = 0
	game._on_debug_spawn_pressed()
	assert(game.debug_spawn_mode == 1)
	var fixed_position: Vector2 = game.active_spawn_position
	assert(_spawn_side_of(fixed_position) == 0)
	seed(20261219)
	for wave: int in [1, 5, 16, 31, 46, 61, 125]:
		game._on_wave_started(wave, 8)
		assert(game.active_spawn_position == fixed_position)
	game.queue_free()
	await get_tree().process_frame


func test_wave_spawn_spread_is_deterministic_and_within_half_cell() -> void:
	var game: GrayboxVerticalSlice = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	get_tree().root.add_child(game)
	await get_tree().process_frame
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	game.debug_spawn_mode = 0
	game.wave_manager.set_process(false)
	game.wave_manager.wave_seed = 4242
	for side: int in [0, 1, 2, 3]:
		var origin: Vector2 = game.side_spawn_positions[side]
		for index: int in range(12):
			game.wave_manager.spawn_index = index
			var point: Vector2 = game._wave_spawn_position(side, index)
			assert(absi(game._side_for_spawn_index(index)) >= 0)
			assert(absf(point.x - origin.x) <= GrayboxVerticalSlice.WAVE_SPAWN_SPREAD_PX + 0.001)
			assert(absf(point.y - origin.y) <= GrayboxVerticalSlice.WAVE_SPAWN_SPREAD_PX + 0.001)
			if index == 0:
				game.wave_manager.spawn_index = 0
				assert(game._wave_spawn_position(side, 0) == point)
	game.wave_manager.wave_seed = 777
	game.wave_manager.spawn_index = 0
	assert(game._wave_spawn_position(1, 0) != game._wave_spawn_position(1, 1))
	GameBalance.BUG_AI_MODE = old_mode
	game.queue_free()
	await get_tree().process_frame


func test_classic_wave_spawn_keeps_lane_offsets() -> void:
	var game: GrayboxVerticalSlice = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	get_tree().root.add_child(game)
	await get_tree().process_frame
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_CLASSIC
	game.debug_spawn_mode = 0
	game.wave_manager.set_process(false)
	game.wave_manager.wave_seed = 4242
	var side: int = 1
	var origin: Vector2 = game.side_spawn_positions[side]
	var to_base: Vector2 = game.base.position - origin
	var travel: Vector2 = to_base.normalized()
	var lateral: Vector2 = Vector2(-travel.y, travel.x)
	var points: Array[Vector2] = []
	for index: int in range(7):
		points.append(game._wave_spawn_position(side, index))
	game.wave_manager.spawn_index = 0
	game._spawn_bug(Vector2.ZERO, true, 70, 0, false, side)
	var bug: GrayboxBug = game.enemies.get_child(game.enemies.get_child_count() - 1) as GrayboxBug
	var spawned_position: Vector2 = bug.position
	GameBalance.BUG_AI_MODE = old_mode
	for index: int in range(7):
		var expected: Vector2 = origin + lateral * float((index % 5) - 2) * 30.0
		assert(points[index].is_equal_approx(expected))
	assert(spawned_position.is_equal_approx(points[0]))
	game.queue_free()
	await get_tree().process_frame


func test_lite_base_goal_persists_when_path_rebuilds() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	game.debug_spawn_mode = 0
	game._setup_spawn_planner(20261219)
	game.wave_manager.wave_seed = 4242
	game.wave_manager.spawn_index = 0
	game.wave_manager.wave_number = 1
	game.wave_manager.pending_spawns = 8
	game._on_wave_started(1, 8)
	game._spawn_bug(Vector2.ZERO, true, 70, 0, false, 1)
	var bug: GrayboxBug = game.enemies.get_child(game.enemies.get_child_count() - 1) as GrayboxBug
	var origin: Vector2 = game.side_spawn_positions[1]
	var first_goal: Vector2i = bug.base_goal_cell
	var rect: Rect2i = game._base_block_rect()
	var first_path: Array[Vector2] = game._path_to_base(bug.position, bug)
	var second_path: Array[Vector2] = game._path_to_base(origin + Vector2(40.0, 40.0), bug)
	GameBalance.BUG_AI_MODE = old_mode
	assert(bug.position.distance_to(origin) <= Vector2(16.0, 16.0).length() + 0.001)
	assert(first_goal != BugAiLite.NO_CELL)
	assert(first_goal.x >= rect.end.x)
	assert(bug.base_goal_cell == first_goal)
	assert(game._base_goal_cell_for(bug, Vector2i(0, 0)) == first_goal)
	assert(not first_path.is_empty())
	assert(not second_path.is_empty())
	game.queue_free()
	await get_tree().process_frame


func test_lite_base_goal_is_rechosen_when_blocked() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	game.debug_spawn_mode = 0
	game._setup_spawn_planner(20261219)
	game.wave_manager.wave_seed = 4242
	game.wave_manager.spawn_index = 0
	game.wave_manager.wave_number = 1
	game.wave_manager.pending_spawns = 8
	game._on_wave_started(1, 8)
	game._spawn_bug(Vector2.ZERO, true, 70, 0, false, 1)
	var bug: GrayboxBug = game.enemies.get_child(game.enemies.get_child_count() - 1) as GrayboxBug
	var first_goal: Vector2i = bug.base_goal_cell
	var rect: Rect2i = game._base_block_rect()
	var start_cell: Vector2i = game._clamped_start_cell(bug.position)
	assert(first_goal != BugAiLite.NO_CELL)
	assert(game.grid.is_walkable_ignoring_buildings(first_goal))
	var first_path: Array[Vector2] = game._path_to_base(bug.position, bug)
	assert(not first_path.is_empty())
	# Здание на клетке цели в original_lite не меняет цель: оно станет блокирующим и будет разбито.
	game.grid.set_occupied(first_goal, true)
	assert(game._base_goal_cell_for(bug, start_cell) == first_goal)
	var path_with_building: Array[Vector2] = game._path_to_base(bug.position, bug)
	assert(not path_with_building.is_empty())
	assert(game._cell_from_position(path_with_building[path_with_building.size() - 1]) == first_goal)
	# Скала на клетке цели (ядро или буфер) — повод выбрать новую клетку.
	game.grid.set_occupied(first_goal, false)
	game.grid.set_rock_core(first_goal, true)
	var new_goal: Vector2i = game._base_goal_cell_for(bug, start_cell)
	var new_path: Array[Vector2] = game._path_to_base(bug.position, bug)
	GameBalance.BUG_AI_MODE = old_mode
	assert(new_goal != first_goal)
	assert(bug.base_goal_cell == new_goal)
	assert(game.grid.is_walkable_ignoring_buildings(new_goal))
	assert(not rect.has_point(new_goal))
	assert(not new_path.is_empty())
	assert(game._cell_from_position(new_path[new_path.size() - 1]) == new_goal)
	for point: Vector2 in new_path:
		assert(game._cell_from_position(point) != first_goal)
	game.queue_free()
	await get_tree().process_frame


func _polyline_length(start_point: Vector2, points: Array[Vector2]) -> float:
	var total: float = 0.0
	var previous: Vector2 = start_point
	for point: Vector2 in points:
		total += previous.distance_to(point)
		previous = point
	return total


func test_lite_bug_path_ignores_buildings_while_classic_detours_column() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	var old_mode: String = GameBalance.BUG_AI_MODE
	game._setup_spawn_planner(1)
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	var start_cell: Vector2i = game._clamped_start_cell(game.side_spawn_positions[1])
	var start_world: Vector2 = game._slice_world_from_cell(start_cell)
	var rect: Rect2i = game._base_block_rect()
	var column_x: int = rect.end.x + 4
	var start_y: int = rect.position.y + 1
	var column_cells: Array[Vector2i] = []
	var barrier_cells: Array[Vector2i] = []
	for index: int in 5:
		var column_cell: Vector2i = Vector2i(column_x, start_y + index * 2)
		column_cells.append(column_cell)
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				var blocked_cell: Vector2i = column_cell + Vector2i(dx, dy)
				if game.grid.is_valid_cell(blocked_cell):
					game.grid.set_occupied(blocked_cell, true)
					barrier_cells.append(blocked_cell)
	var goal_cell: Vector2i = game._base_goal_cell_nearest(start_cell)
	assert(goal_cell != BugAiLite.NO_CELL)
	assert(game._bug_path_ignores_buildings())

	var lite_cells: Array[Vector2i] = game.navigation.find_path(start_cell, goal_cell, true)
	var lite_world: Array[Vector2] = []
	for cell: Vector2i in lite_cells:
		lite_world.append(game._slice_world_from_cell(cell))
	var lite_smoothed: Array[Vector2] = game._smooth_world_path(start_world, lite_world, true)
	var lite_length: float = _polyline_length(start_world, lite_smoothed)
	var direct_length: float = start_world.distance_to(game._slice_world_from_cell(goal_cell))
	assert(not lite_cells.is_empty())
	assert(lite_length / direct_length <= 1.15)
	var crosses_column: bool = false
	for barrier_cell: Vector2i in barrier_cells:
		if lite_cells.has(barrier_cell):
			crosses_column = true
			break
	assert(crosses_column)

	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_CLASSIC
	var classic_cells: Array[Vector2i] = game.navigation.find_path(start_cell, goal_cell, false)
	var classic_world: Array[Vector2] = []
	for cell: Vector2i in classic_cells:
		classic_world.append(game._slice_world_from_cell(cell))
	var classic_smoothed: Array[Vector2] = game._smooth_world_path(start_world, classic_world, false)
	var classic_length: float = _polyline_length(start_world, classic_smoothed)
	GameBalance.BUG_AI_MODE = old_mode
	assert(not classic_cells.is_empty())
	assert(classic_length > lite_length + 1.0)
	for column_cell: Vector2i in column_cells:
		assert(not classic_cells.has(column_cell))
	for barrier_cell: Vector2i in barrier_cells:
		assert(not classic_cells.has(barrier_cell))
	game.queue_free()
	await get_tree().process_frame


func test_lite_melee_base_goal_cell_uses_diamond_footprint() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	game.set_process(false)
	# Старт сверху-справа от базы: по ромбу цель смещается к его верхней точке, а не к прямоугольнику арта.
	var start_cell: Vector2i = game._cell_from_position(game.base.position + Vector2(120.0, -283.0))
	var rect: Rect2i = game._base_block_rect()
	var melee_probe: GrayboxBug = GrayboxBug.new()
	melee_probe.range_cells = 1
	var melee_goal: Vector2i = game._base_goal_cell_nearest(start_cell, melee_probe)
	var ranged_goal: Vector2i = game._base_goal_cell_nearest(start_cell, null)
	GameBalance.BUG_AI_MODE = old_mode
	melee_probe.free()
	assert(melee_goal != BugAiLite.NO_CELL)
	assert(melee_goal != ranged_goal)
	assert(not rect.has_point(melee_goal))
	assert(game.grid.is_walkable_ignoring_buildings(melee_goal))
	assert(not game.navigation.find_path(start_cell, melee_goal, true).is_empty())
	game.queue_free()
	await get_tree().process_frame


func test_lite_base_fight_lifts_bug_layer_with_fade() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	game.set_process(false)
	game._spawn_bug(game.side_spawn_positions[0], false, 70, 0, false, 0)
	var bug: GrayboxBug = game.enemies.get_child(game.enemies.get_child_count() - 1) as GrayboxBug
	bug.set_physics_process(false)
	var base: GrayboxBase = game.base
	var scale_y: float = base.get_global_transform().get_scale().y
	bug.global_position = base.global_position + Vector2(0.0, -60.0) * scale_y
	bug.ai_base = base
	bug.ai_state = GrayboxBug.AiState.WALK
	bug.ai_target = null
	bug.modulate.a = 1.0
	game._update_bug_depth_vs_base()
	# WALK за базой: под ней, без прозрачности.
	assert(bug.z_index == GrayboxVerticalSlice.BUG_Z_BEHIND_BASE)
	assert(is_equal_approx(bug.modulate.a, 1.0))
	# FIGHT с базой: выходит на передний план с fade-in 0.2 с.
	bug.ai_state = GrayboxBug.AiState.FIGHT
	bug.ai_target = base
	game._update_bug_depth_vs_base()
	assert(bug.z_index == GrayboxVerticalSlice.BUG_Z_NORMAL)
	assert(bug.modulate.a == 0.0)
	bug._tick_base_fade(0.1)
	assert(is_equal_approx(bug.modulate.a, 0.5))
	bug._tick_base_fade(0.1)
	assert(is_equal_approx(bug.modulate.a, 1.0))
	game._update_bug_depth_vs_base()
	assert(bug.z_index == GrayboxVerticalSlice.BUG_Z_NORMAL)
	assert(is_equal_approx(bug.modulate.a, 1.0))
	# Возврат в WALK: снова под базой, без анимации (даже если fade не доиграл).
	bug.ai_state = GrayboxBug.AiState.FIGHT
	bug.modulate.a = 1.0
	bug.z_index = GrayboxVerticalSlice.BUG_Z_BEHIND_BASE
	game._update_bug_depth_vs_base()
	bug._tick_base_fade(0.05)
	assert(bug.modulate.a > 0.0 and bug.modulate.a < 1.0)
	bug.ai_state = GrayboxBug.AiState.WALK
	bug.ai_target = null
	game._update_bug_depth_vs_base()
	assert(bug.z_index == GrayboxVerticalSlice.BUG_Z_BEHIND_BASE)
	assert(is_equal_approx(bug.modulate.a, 1.0))
	# Победа над базой (цель погибла): слой возвращается вниз.
	bug.ai_state = GrayboxBug.AiState.FIGHT
	bug.ai_target = base
	game._update_bug_depth_vs_base()
	assert(bug.z_index == GrayboxVerticalSlice.BUG_Z_NORMAL)
	base.health = 0.0
	game._update_bug_depth_vs_base()
	assert(bug.z_index == GrayboxVerticalSlice.BUG_Z_BEHIND_BASE)
	assert(is_equal_approx(bug.modulate.a, 1.0))
	base.health = base.max_health
	# Переключился на другое здание: тоже вниз.
	game._update_bug_depth_vs_base()
	assert(bug.z_index == GrayboxVerticalSlice.BUG_Z_NORMAL)
	bug.ai_target = game
	game._update_bug_depth_vs_base()
	assert(bug.z_index == GrayboxVerticalSlice.BUG_Z_BEHIND_BASE)
	# Classic не трогаем: FIGHT с базой за ней не поднимает.
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_CLASSIC
	bug.ai_state = GrayboxBug.AiState.FIGHT
	bug.ai_target = base
	bug.modulate.a = 1.0
	game._update_bug_depth_vs_base()
	assert(bug.z_index == GrayboxVerticalSlice.BUG_Z_BEHIND_BASE)
	assert(is_equal_approx(bug.modulate.a, 1.0))
	GameBalance.BUG_AI_MODE = old_mode
	bug.queue_free()
	game.queue_free()
	await get_tree().process_frame


## 031b: ручной план волны группами (например 45 жуков = 15 групп по 3).
func _manual_group_plan(count: int, max_group_size: int = 3) -> Array:
	var entries: Array = []
	var group_id: int = 0
	var index: int = 0
	while index < count:
		var size: int = mini(max_group_size, count - index)
		for group_index: int in range(size):
			entries.append({
				"enemy_id": 70, "level": 0, "boss": false,
				"group_id": group_id, "group_index": group_index, "group_size": size
			})
		group_id += 1
		index += size
	return entries


func test_lite_wave_spawns_whole_wave_in_one_tick() -> void:
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.build_plan(2468, 1, SURVIVAL_ROWS)
	manager.opening_delay = 0.0
	var spawned: Array[int] = []
	manager.spawn_requested.connect(func(spawn_index: int) -> void:
		spawned.append(spawn_index)
	)
	manager.start()
	manager._process(0.016)
	assert(spawned.size() == 8)
	assert(manager.pending_spawns == 0)
	assert(manager.active_enemies == 8)
	manager.free()
	GameBalance.BUG_AI_MODE = old_mode


func test_classic_wave_keeps_spawn_interval_one_by_one() -> void:
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_CLASSIC
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.wave_counts = [3]
	manager.opening_delay = 0.0
	manager.spawn_interval = 0.8
	var spawned: Array[int] = []
	manager.spawn_requested.connect(func(spawn_index: int) -> void:
		spawned.append(spawn_index)
	)
	manager.start()
	manager._process(0.016)
	assert(spawned == [0])
	manager._process(0.79)
	assert(spawned == [0])
	manager._process(0.02)
	assert(spawned == [0, 1])
	manager._process(0.8)
	assert(spawned == [0, 1, 2])
	assert(manager.pending_spawns == 0)
	assert(manager.active_enemies == 3)
	manager.free()
	GameBalance.BUG_AI_MODE = old_mode


func test_lite_limit_30_spawns_45_bugs_in_groups_and_keeps_all() -> void:
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.wave_plan = [_manual_group_plan(45, 3)]
	manager.wave_counts = [45]
	manager.wave_seed = 123
	manager.opening_delay = 0.0
	manager.inter_wave_delay = 0.0
	var spawned: Array[int] = []
	var cleared: Array[int] = []
	var completed: Array[bool] = [false]
	manager.spawn_requested.connect(func(spawn_index: int) -> void:
		spawned.append(spawn_index)
	)
	manager.wave_cleared.connect(func(wave_number: int) -> void:
		cleared.append(wave_number)
	)
	manager.all_waves_complete.connect(func() -> void:
		completed[0] = true
	)
	manager.start()
	manager._process(0.016)
	assert(spawned.size() == GameBalance.BUG_MAX_ALIVE)
	assert(GameBalance.BUG_MAX_ALIVE == 30)
	assert(manager.active_enemies == 30)
	assert(manager.pending_spawns == 15)
	var guard: int = 0
	while not manager.finished and guard < 1000:
		guard += 1
		manager.notify_enemy_died()
		assert(manager.active_enemies <= GameBalance.BUG_MAX_ALIVE)
	assert(manager.finished)
	assert(spawned.size() == 45)
	for index: int in range(45):
		assert(spawned[index] == index)
	assert(manager.pending_spawns == 0)
	assert(manager.active_enemies == 0)
	assert(cleared == [1])
	assert(completed[0])
	manager.free()
	GameBalance.BUG_AI_MODE = old_mode


func test_lite_limit_truncates_group_when_one_slot_is_kept_free() -> void:
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.wave_plan = [_manual_group_plan(45, 3)]
	manager.wave_counts = [45]
	manager.wave_seed = 123
	manager.opening_delay = 0.0
	manager.inter_wave_delay = 0.0
	var entry_log: Array[Dictionary] = []
	manager.spawn_requested.connect(func(spawn_index: int) -> void:
		var entry: Dictionary = manager.current_spawn_entry().duplicate()
		entry_log.append({"index": spawn_index, "group_id": int(entry.get("group_id", -1)), "group_index": int(entry.get("group_index", -1)), "group_size": int(entry.get("group_size", 0))})
	)
	manager.start()
	manager._process(0.016)
	assert(entry_log.size() == 30)
	assert(manager.active_enemies == 30 and manager.pending_spawns == 15)
	# 29 живых: свободен 1 слот — группа не помещается (в R() остаётся 0 после free-1), ждём.
	manager.notify_enemy_died()
	assert(manager.active_enemies == 29)
	assert(manager.pending_spawns == 15)
	assert(entry_log.size() == 30)
	# 28 живых: свободно 2 слота, группа 3 урезается до 1 (free-1) — выходит только лидер группы.
	manager.notify_enemy_died()
	assert(manager.active_enemies == 29)
	assert(manager.pending_spawns == 14)
	assert(entry_log.size() == 31)
	assert(int(entry_log[30]["group_id"]) == 10)
	assert(int(entry_log[30]["group_index"]) == 0)
	assert(int(entry_log[30]["group_size"]) == 3)
	# Ещё одна смерть: свободно 2 слота, остаток той же группы (2 последователя) выходит целиком.
	manager.notify_enemy_died()
	assert(manager.active_enemies == 30)
	assert(manager.pending_spawns == 12)
	assert(entry_log.size() == 33)
	assert(int(entry_log[31]["group_id"]) == 10 and int(entry_log[31]["group_index"]) == 1)
	assert(int(entry_log[32]["group_id"]) == 10 and int(entry_log[32]["group_index"]) == 2)
	manager.free()
	GameBalance.BUG_AI_MODE = old_mode


func test_lite_limit_30_and_victory_after_125_with_large_last_wave() -> void:
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	var manager: GrayboxWaveManager = WAVE_MANAGER_SCRIPT.new() as GrayboxWaveManager
	manager.build_plan(2468, 25, SURVIVAL_ROWS)
	var expected_counts: Array[int] = manager.wave_counts.duplicate()
	manager.wave_plan[124] = _manual_group_plan(45, 3)
	manager.wave_counts[124] = 45
	expected_counts[124] = 45
	manager.opening_delay = 0.0
	manager.spawn_timer = 0.0
	manager.inter_wave_delay = 0.0
	var started_waves: Array[int] = []
	var cleared_counts: Array[int] = []
	var spawned_in_wave: Array[int] = [0]
	var completed: Array[bool] = [false]
	manager.wave_started.connect(func(wave_number: int, _enemy_count: int) -> void:
		started_waves.append(wave_number)
		spawned_in_wave[0] = 0
	)
	manager.spawn_requested.connect(func(_spawn_index: int) -> void:
		spawned_in_wave[0] = int(spawned_in_wave[0]) + 1
	)
	manager.wave_cleared.connect(func(_wave_number: int) -> void:
		cleared_counts.append(int(spawned_in_wave[0]))
	)
	manager.all_waves_complete.connect(func() -> void:
		completed[0] = true
	)
	manager.start()
	var guard: int = 0
	while not manager.finished and guard < 100000:
		guard += 1
		manager._process(0.0)
		while manager.active_enemies > 0:
			assert(manager.active_enemies <= GameBalance.BUG_MAX_ALIVE)
			manager.notify_enemy_died()
	assert(manager.finished)
	assert(not manager.running)
	assert(manager.wave_number == 125)
	assert(started_waves.size() == 125)
	assert(started_waves[124] == 125)
	assert(cleared_counts.size() == 125)
	assert(cleared_counts == expected_counts)
	assert(cleared_counts[124] == 45)
	assert(completed[0])
	manager.free()
	GameBalance.BUG_AI_MODE = old_mode


func test_lite_group_spawn_leader_followers_and_deterministic_offsets() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	game.debug_spawn_mode = 1
	game._setup_spawn_planner(20261219)
	game.active_spawn_position = game.side_spawn_positions[1]
	GameBalance.BUG_GROUP_FOLLOW_ENABLED = true
	game.wave_manager.wave_plan = [_manual_group_plan(6, 3)]
	game.wave_manager.wave_counts = [6]
	game.wave_manager.wave_seed = 4242
	game.wave_manager.opening_delay = 0.0
	game.wave_manager.start()
	game.wave_manager._process(0.016)
	assert(game.wave_manager.active_enemies == 6)
	assert(game.wave_manager.pending_spawns == 0)
	var bugs: Array[GrayboxBug] = []
	for child: Node in game.enemies.get_children():
		var candidate: GrayboxBug = child as GrayboxBug
		if candidate != null and candidate.registered_with_wave:
			bugs.append(candidate)
	assert(bugs.size() == 6)
	for bug: GrayboxBug in bugs:
		bug.set_physics_process(false)
	var leader_a: GrayboxBug = bugs[0]
	var follower_1: GrayboxBug = bugs[1]
	var follower_2: GrayboxBug = bugs[2]
	var leader_b: GrayboxBug = bugs[3]
	assert(not leader_a.is_group_follower())
	assert(not leader_b.is_group_follower())
	assert(leader_a.group_id == 0 and leader_b.group_id == 1)
	assert(follower_1.group_id == 0 and follower_1.group_index == 1)
	assert(follower_2.group_id == 0 and follower_2.group_index == 2)
	assert(follower_1.leader_id == leader_a.get_instance_id())
	assert(follower_2.leader_id == leader_a.get_instance_id())
	assert(bugs[4].leader_id == leader_b.get_instance_id())
	# Путь к базе строит один лидер; у последователей своего пути нет.
	assert(not leader_a.path_points.is_empty())
	assert(leader_a.path_target == game.base)
	assert(follower_1.path_points.is_empty())
	assert(follower_1.path_target == null)
	assert(follower_2.path_points.is_empty())
	assert(follower_1.base_goal_cell == leader_a.base_goal_cell)
	assert(follower_2.base_goal_cell == leader_a.base_goal_cell)
	# Последователь берёт текущую точку пути лидера, но не дальше GROUP_FOLLOW_AHEAD_PX от лидера
	# (сглаженный путь даёт точки через много клеток); свой разброс детерминирован по сиду и ≤10 px.
	var leader_point_global: Vector2 = leader_a.get_parent().to_global(leader_a.path_points[leader_a.path_index])
	var clipped_local: Vector2 = leader_a.position + (leader_a.path_points[leader_a.path_index] - leader_a.position).normalized() * GrayboxBug.GROUP_FOLLOW_AHEAD_PX
	var clipped_global: Vector2 = leader_a.get_parent().to_global(clipped_local)
	assert(not follower_1.ai_follow_point_global(leader_a).is_equal_approx(leader_point_global))
	assert(follower_1.ai_follow_point_global(leader_a).is_equal_approx(clipped_global))
	var offset_1: Vector2 = follower_1.follow_offset_local
	assert(offset_1.length() > 0.0)
	assert(offset_1.length() <= GrayboxVerticalSlice.WAVE_FOLLOW_SPREAD_PX + 0.001)
	assert(offset_1.length() >= GrayboxVerticalSlice.WAVE_FOLLOW_SPREAD_PX * 0.35 - 0.001)
	assert(follower_1.follow_offset_local == game._wave_follow_offset(0, 1))
	assert(follower_1.follow_offset_local != follower_2.follow_offset_local)
	assert(follower_1.follow_offset_local != bugs[4].follow_offset_local)
	var expected_destination: Vector2 = follower_1.get_parent().to_global(clipped_local + offset_1)
	assert(follower_1.ai_follow_destination_global(leader_a).is_equal_approx(expected_destination))
	var saved_seed: int = game.wave_manager.wave_seed
	game.wave_manager.wave_seed = 9999
	assert(game._wave_follow_offset(0, 1) != offset_1)
	game.wave_manager.wave_seed = saved_seed
	# Движение: последователь идёт по точкам пути лидера (индекс лидера), а не по своему пути.
	leader_a.set_physics_process(true)
	follower_1.set_physics_process(true)
	var start_position: Vector2 = follower_1.position
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert(follower_1.leader_id == leader_a.get_instance_id())
	assert(follower_1.path_points == leader_a.path_points)
	assert(follower_1.path_index == leader_a.path_index)
	assert(follower_1.position != start_position)
	# 039: упреждение продолжается по следующему отрезку пути, а не замирает на узле (walk_stop у последователя).
	leader_a.set_physics_process(false)
	follower_1.set_physics_process(false)
	leader_a.path_points = [leader_a.position + Vector2(20.0, 0.0), leader_a.position + Vector2(120.0, 0.0)]
	leader_a.path_index = 0
	var across_corner: Vector2 = follower_1.ai_follow_point_global(leader_a)
	var expected_corner: Vector2 = leader_a.get_parent().to_global(leader_a.position + Vector2(GrayboxBug.GROUP_FOLLOW_AHEAD_PX, 0.0))
	assert(across_corner.is_equal_approx(expected_corner))
	GameBalance.BUG_GROUP_FOLLOW_ENABLED = false
	GameBalance.BUG_AI_MODE = old_mode
	game.queue_free()
	await get_tree().process_frame


func _spawn_lite_group_in_game(game: GrayboxVerticalSlice, count: int) -> Array[GrayboxBug]:
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	game.debug_spawn_mode = 1
	game._setup_spawn_planner(20261219)
	game.active_spawn_position = game.side_spawn_positions[1]
	game.wave_manager.wave_plan = [_manual_group_plan(count, 3)]
	game.wave_manager.wave_counts = [count]
	game.wave_manager.wave_seed = 4242
	game.wave_manager.opening_delay = 0.0
	game.wave_manager.start()
	game.wave_manager._process(0.016)
	GameBalance.BUG_AI_MODE = old_mode
	var bugs: Array[GrayboxBug] = []
	for child: Node in game.enemies.get_children():
		var candidate: GrayboxBug = child as GrayboxBug
		if candidate != null and candidate.registered_with_wave:
			bugs.append(candidate)
	return bugs


func test_lite_group_leader_death_promotes_next_member() -> void:
	GameBalance.BUG_GROUP_FOLLOW_ENABLED = true
	var game: GrayboxVerticalSlice = await _make_game()
	var old_mode: String = GameBalance.BUG_AI_MODE
	var bugs: Array[GrayboxBug] = _spawn_lite_group_in_game(game, 3)
	assert(bugs.size() == 3)
	for bug: GrayboxBug in bugs:
		bug.set_physics_process(false)
	var leader: GrayboxBug = bugs[0]
	var second: GrayboxBug = bugs[1]
	var third: GrayboxBug = bugs[2]
	assert(second.leader_id == leader.get_instance_id())
	assert(third.leader_id == leader.get_instance_id())
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	# Лидер погиб: следующий по group_index становится лидером и строит свой путь к базе.
	leader.health = 0.0
	game._on_bug_died(false, leader)
	assert(second.leader_id == 0)
	assert(not second.is_group_follower())
	assert(second.group_index == 0)
	assert(third.leader_id == second.get_instance_id())
	assert(game._wave_group_leaders.get(leader.group_id) == second)
	assert(second.path_target == game.base)
	assert(not second.path_points.is_empty())
	# Гибель нового лидера: лидером становится третий.
	second.health = 0.0
	game._on_bug_died(false, second)
	assert(third.leader_id == 0)
	assert(third.group_index == 0)
	assert(game._wave_group_leaders.get(leader.group_id) == third)
	assert(third.path_target == game.base)
	assert(not third.path_points.is_empty())
	# Гибель последнего: группа снимается с учёта.
	third.health = 0.0
	game._on_bug_died(false, third)
	assert(game._wave_group_leaders.get(leader.group_id) == null)
	GameBalance.BUG_GROUP_FOLLOW_ENABLED = false
	GameBalance.BUG_AI_MODE = old_mode
	game.queue_free()
	await get_tree().process_frame


func test_classic_spawn_ignores_group_fields() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	var old_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	game.debug_spawn_mode = 1
	game._setup_spawn_planner(20261219)
	game.active_spawn_position = game.side_spawn_positions[1]
	game.wave_manager.wave_plan = [_manual_group_plan(3, 3)]
	game.wave_manager.wave_counts = [3]
	game.wave_manager.wave_seed = 4242
	game.wave_manager.opening_delay = 0.0
	game.wave_manager.spawn_interval = 0.0
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_CLASSIC
	game.wave_manager.start()
	for _tick: int in range(3):
		game.wave_manager._process(0.016)
	var bugs: Array[GrayboxBug] = []
	for child: Node in game.enemies.get_children():
		var candidate: GrayboxBug = child as GrayboxBug
		if candidate != null and candidate.registered_with_wave:
			bugs.append(candidate)
	assert(bugs.size() == 3)
	for bug: GrayboxBug in bugs:
		bug.set_physics_process(false)
		assert(bug.group_id == -1)
		assert(bug.leader_id == 0)
		assert(not bug.is_group_follower())
		assert(not bug.ai_env_provider.is_valid())
		assert(bug.path_target == game.base)
		assert(not bug.path_points.is_empty())
	game.queue_free()
	await get_tree().process_frame
	GameBalance.BUG_AI_MODE = old_mode
