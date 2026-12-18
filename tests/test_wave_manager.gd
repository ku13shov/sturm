class_name GrayboxWaveManagerTests
extends Node

const WAVE_MANAGER_SCRIPT: Script = preload("res://scripts/graybox_wave_manager.gd")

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
