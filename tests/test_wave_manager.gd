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
