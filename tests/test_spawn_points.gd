class_name SpawnPointsTests
extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/gameplay/graybox_vertical_slice.tscn")
const SURVIVAL_ROWS: Array[int] = [0, 1, 2, 3]
const SIDE_NAMES_RU: Array[String] = ["сверху", "справа", "снизу", "слева"]
const SEEDS: Array[int] = [20261219, 4242, 777, 1]

func _make_game() -> GrayboxVerticalSlice:
	var game: GrayboxVerticalSlice = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	get_tree().root.add_child(game)
	await get_tree().process_frame
	game.wave_manager.set_process(false)
	return game

func _cleanup(game: GrayboxVerticalSlice) -> void:
	game.queue_free()
	await get_tree().process_frame

## Открывает вкладку «Замеры» дебаг-меню, где показывается строка сторон спавна.
func _show_debug_perf_tab(game: GrayboxVerticalSlice) -> void:
	if not game.debug_menu.visible:
		game._on_debug_button_pressed()
	await get_tree().process_frame
	game.debug_menu.select_tab(3)
	await get_tree().process_frame

func test_side_spawn_points_on_base_axes_within_six_cells_and_reachable() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	game.debug_spawn_mode = 0
	var half_extent: float = float(MapGrid.WIDTH) * MapGrid.CELL_SIZE * 0.5
	var edge: float = half_extent + GrayboxVerticalSlice.SPAWN_MARGIN
	var max_shift: float = GrayboxVerticalSlice.SPAWN_AXIS_OFFSET_CELLS * MapGrid.CELL_SIZE
	var axis_x: float = game.base.position.x
	var axis_y: float = game.base.position.y
	for seed_value: int in SEEDS:
		game._setup_spawn_planner(seed_value)
		assert(game.side_spawn_positions.size() == 4)
		var seen_cells: Array[Vector2i] = []
		for side: int in range(4):
			var point: Vector2 = game.side_spawn_positions[side]
			var cell: Vector2i = game._clamped_start_cell(point)
			if side == 0:
				assert(is_equal_approx(point.y, -edge))
				assert(absf(point.x - axis_x) <= max_shift + 0.001)
				assert(cell.y == 0)
			elif side == 1:
				assert(is_equal_approx(point.x, edge))
				assert(absf(point.y - axis_y) <= max_shift + 0.001)
				assert(cell.x == MapGrid.WIDTH - 1)
			elif side == 2:
				assert(is_equal_approx(point.y, edge))
				assert(absf(point.x - axis_x) <= max_shift + 0.001)
				assert(cell.y == MapGrid.HEIGHT - 1)
			else:
				assert(is_equal_approx(point.x, -edge))
				assert(absf(point.y - axis_y) <= max_shift + 0.001)
				assert(cell.x == 0)
			assert(game.grid.is_walkable_ignoring_buildings(cell))
			var goal_cell: Vector2i = game._base_goal_cell_nearest(cell)
			assert(goal_cell != BugAiLite.NO_CELL)
			assert(not game.navigation.find_path(cell, goal_cell, true).is_empty())
			assert(not seen_cells.has(cell))
			seen_cells.append(cell)
		game._update_spawn_marker()
		var minimap: Control = game.get_node("Playfield/MiniMap") as Control
		for side: int in range(game.spawn_side_markers.size()):
			var marker: Label = game.spawn_side_markers[side]
			var max_position: Vector2 = Vector2(maxf(minimap.size.x - marker.size.x, 0.0), maxf(minimap.size.y - marker.size.y, 0.0))
			assert(marker.position.x >= -0.001 and marker.position.x <= max_position.x + 0.001)
			assert(marker.position.y >= -0.001 and marker.position.y <= max_position.y + 0.001)
		game._marker_sides_visible = [true, false, true, false]
		game.attack_alarm_active = true
		game._update_spawn_marker_blink()
		assert(not game.spawn_side_markers[1].visible)
		assert(not game.spawn_side_markers[3].visible)
		# Закрытые стороны не мигают и без тревоги; точки стоят по центрам краёв.
		game.attack_alarm_active = false
		game._update_spawn_marker_blink()
		assert(not game.spawn_side_markers[1].visible)
		assert(not game.spawn_side_markers[3].visible)
		var top: Label = game.spawn_side_markers[0]
		assert(is_equal_approx(top.position.x, (minimap.size.x - top.size.x) * 0.5))
		assert(is_equal_approx(top.position.y, 0.0))
	await _cleanup(game)

func test_side_spawn_point_shifts_along_edge_around_rock() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	game.debug_spawn_mode = 0
	game._setup_spawn_planner(20261219)
	var side: int = 0
	var offset: float = float(game.spawn_planner.side_offsets[side])
	var original: Vector2 = game.side_spawn_positions[side]
	var cell: Vector2i = game._clamped_start_cell(original)
	game.grid.set_rock_core(cell, true)
	var shifted: Vector2 = game._edge_spawn_for_side(side, offset)
	var shifted_cell: Vector2i = game._clamped_start_cell(shifted)
	var max_shift: float = GrayboxVerticalSlice.SPAWN_AXIS_OFFSET_CELLS * MapGrid.CELL_SIZE
	assert(shifted_cell != cell)
	assert(shifted_cell.y == 0)
	assert(absi(shifted_cell.x - cell.x) == 1)
	assert(absf(shifted.x - game.base.position.x) <= max_shift + 0.001)
	assert(game.grid.is_walkable_ignoring_buildings(shifted_cell))
	var goal_cell: Vector2i = game._base_goal_cell_nearest(shifted_cell)
	assert(goal_cell != BugAiLite.NO_CELL)
	assert(not game.navigation.find_path(shifted_cell, goal_cell, true).is_empty())
	await _cleanup(game)

func test_wave_start_hud_and_debug_spawn_sides_counts() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	game.debug_spawn_mode = 0
	game._setup_spawn_planner(20261219)
	game.wave_manager.build_plan(20261219, 25, SURVIVAL_ROWS)
	var wave_number: int = 76
	var count: int = int(game.wave_manager.wave_counts[wave_number - 1])
	game.wave_manager.wave_number = wave_number
	game.wave_manager.pending_spawns = count
	game.wave_manager.spawn_index = 0
	game._on_wave_started(wave_number, count)
	var plan: Array = game._current_wave_side_plan
	assert(plan.size() >= 2)
	var expected_debug_parts: Array[String] = []
	for index: int in range(plan.size()):
		var side: int = int((plan[index] as Dictionary)["side"])
		var percent: int = roundi(float((plan[index] as Dictionary)["share"]) * 100.0)
		var planned: int = int(game._current_wave_side_counts[index])
		expected_debug_parts.append("%s %d%% (0/%d)" % [SIDE_NAMES_RU[side], percent, planned])
	# Игрок не видит стороны и доли.
	assert(game.status_label.text == "Атака %d" % wave_number)
	# Отдельной видимой плашки сторон в HUD нет (по решению пользователя): только «Замеры» дебаг-меню.
	assert(game.get_node_or_null("Playfield/WaveSidesPlate") == null)
	assert(game.debug_spawn_sides_label != null)
	assert(game.debug_spawn_sides_label.text.begins_with("спавн: стороны и счётчики по волне: %s" % ", ".join(expected_debug_parts)))
	await _show_debug_perf_tab(game)
	assert(game.debug_spawn_sides_label.is_visible_in_tree())
	for i: int in range(count):
		game.wave_manager.pending_spawns -= 1
		game._on_wave_spawn_requested(game.wave_manager.spawn_index)
		game.wave_manager.spawn_index += 1
	var expected_done_parts: Array[String] = []
	for index: int in range(plan.size()):
		var side: int = int((plan[index] as Dictionary)["side"])
		var percent: int = roundi(float((plan[index] as Dictionary)["share"]) * 100.0)
		var planned: int = int(game._current_wave_side_counts[index])
		expected_done_parts.append("%s %d%% (%d/%d)" % [SIDE_NAMES_RU[side], percent, planned, planned])
	assert(game.debug_spawn_sides_label.text.begins_with("спавн: стороны и счётчики по волне: %s" % ", ".join(expected_done_parts)))
	assert(game.debug_spawn_sides_label.is_visible_in_tree())
	var total_spawned: int = 0
	for value: int in game._current_wave_spawned_counts:
		total_spawned += value
	assert(total_spawned == count)
	# Волна 16 (открытие второй стороны): строка атаки и реплика командира в статусе, доли в «Замерах».
	game._setup_spawn_planner(20261219)
	game._on_wave_started(16, 8)
	assert(game.status_label.text.begins_with("Атака 16 • "))
	assert(not game.status_label.text.contains("%"))
	assert(game.status_label.text.contains(GrayboxVerticalSlice.COMMANDER_NEW_SIDE_LINE))
	# Новое направление: окно командира, игра стоит до подтверждения.
	assert(game.commander_intro.visible and game.intro_pending and get_tree().paused)
	game._on_intro_confirmed()
	assert(not game.commander_intro.visible and not game.intro_pending and not get_tree().paused)
	assert(game.debug_spawn_sides_label.text.contains("100%"))
	assert(game.debug_spawn_sides_label.is_visible_in_tree())
	await _cleanup(game)

func test_wave_80_boss_split_sides_debug_line() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	game.debug_spawn_mode = 0
	game._setup_spawn_planner(20261219)
	game.wave_manager.build_plan(20261219, 25, SURVIVAL_ROWS)
	var wave_number: int = 80
	var count: int = int(game.wave_manager.wave_counts[wave_number - 1])
	game.wave_manager.wave_number = wave_number
	game.wave_manager.pending_spawns = count
	game.wave_manager.spawn_index = 0
	game._on_wave_started(wave_number, count)
	var main_side: int = game.spawn_planner.main_side
	var plan: Array = game._current_wave_side_plan
	assert(plan.size() == 2)
	assert(game._current_wave_boss_side == main_side)
	assert(int((plan[0] as Dictionary)["side"]) == main_side)
	var other_side: int = int((plan[1] as Dictionary)["side"])
	assert(other_side != main_side)
	# Доли считаются от enemy_count - 1, босс добавляется главной стороне.
	var regular_counts: Array[int] = game._current_wave_side_counts
	assert(regular_counts.size() == 2)
	assert(regular_counts[0] + regular_counts[1] == count - 1)
	assert(game.status_label.text == "Атака 80")
	var expected_debug: String = "спавн: стороны и счётчики по волне: %s 60%% + босс (0/%d), %s 40%% (0/%d) (создано/план)" % [
		SIDE_NAMES_RU[main_side], regular_counts[0] + 1, SIDE_NAMES_RU[other_side], regular_counts[1]
	]
	assert(game.debug_spawn_sides_label.text == expected_debug)
	await _show_debug_perf_tab(game)
	assert(game.debug_spawn_sides_label.is_visible_in_tree())
	for i: int in range(count):
		game.wave_manager.pending_spawns -= 1
		game._on_wave_spawn_requested(game.wave_manager.spawn_index)
		game.wave_manager.spawn_index += 1
	assert(game._current_wave_spawned_counts[main_side] == regular_counts[0] + 1)
	assert(game._current_wave_spawned_counts[other_side] == regular_counts[1])
	var expected_done: String = "спавн: стороны и счётчики по волне: %s 60%% + босс (%d/%d), %s 40%% (%d/%d) (создано/план)" % [
		SIDE_NAMES_RU[main_side], regular_counts[0] + 1, regular_counts[0] + 1,
		SIDE_NAMES_RU[other_side], regular_counts[1], regular_counts[1]
	]
	assert(game.debug_spawn_sides_label.text == expected_done)
	await _cleanup(game)

func test_boss_wave_with_non_main_sides_spawns_boss_on_main() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	game.debug_spawn_mode = 0
	game._setup_spawn_planner(20261219)
	game.wave_manager.build_plan(20261219, 25, SURVIVAL_ROWS)
	var wave_number: int = 50
	var count: int = int(game.wave_manager.wave_counts[wave_number - 1])
	var main_side: int = game.spawn_planner.main_side
	game.wave_manager.wave_number = wave_number
	game.wave_manager.pending_spawns = count
	game.wave_manager.spawn_index = 0
	game._on_wave_started(wave_number, count)
	var plan: Array = game._current_wave_side_plan
	assert(plan.size() == 1)
	var regular_side: int = int((plan[0] as Dictionary)["side"])
	assert(regular_side != main_side)
	assert(game._current_wave_boss_side == main_side)
	assert(game._current_wave_side_counts[0] == count - 1)
	assert(game._marker_sides_visible[regular_side])
	assert(game._marker_sides_visible[main_side])
	assert(game.status_label.text == "Атака 50")
	assert(game.debug_spawn_sides_label.text.begins_with(
		"спавн: стороны и счётчики по волне: %s 100%% (0/%d), %s босс (0/1)" % [SIDE_NAMES_RU[regular_side], count - 1, SIDE_NAMES_RU[main_side]]))
	await _show_debug_perf_tab(game)
	assert(game.debug_spawn_sides_label.is_visible_in_tree())
	# Первый обычный жук волны идёт с неглавной стороны.
	game.wave_manager.pending_spawns -= 1
	game._on_wave_spawn_requested(game.wave_manager.spawn_index)
	game.wave_manager.spawn_index += 1
	assert(game._current_wave_spawned_counts[regular_side] == 1)
	assert(game._current_wave_spawned_counts[main_side] == 0)
	# Босс (последняя запись волны) уходит на главную сторону и считается там.
	game.wave_manager.pending_spawns = 0
	assert(bool((game.wave_manager.current_spawn_entry() as Dictionary).get("boss", false)))
	game._on_wave_spawn_requested(game.wave_manager.spawn_index)
	game.wave_manager.spawn_index += 1
	assert(game._current_wave_spawned_counts[main_side] == 1)
	assert(game._current_wave_spawned_counts[regular_side] == 1)
	assert(game.debug_spawn_sides_label.text.begins_with(
		"спавн: стороны и счётчики по волне: %s 100%% (1/%d), %s босс (1/1)" % [SIDE_NAMES_RU[regular_side], count - 1, SIDE_NAMES_RU[main_side]]))
	assert(game.debug_spawn_sides_label.is_visible_in_tree())
	await _cleanup(game)

func test_debug_spawn_mode_defaults_to_zero_and_not_in_save() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	assert(game.debug_spawn_mode == 0)
	assert(GrayboxVerticalSlice.DEBUG_SPAWN_LABELS[game.debug_spawn_mode] == "СЛУЧАЙНО")
	var save_data: Dictionary = game._capture_save_data()
	assert(not save_data.has("debug_spawn_mode"))
	game.debug_spawn_mode = 3
	var save_data_after_change: Dictionary = game._capture_save_data()
	assert(not save_data_after_change.has("debug_spawn_mode"))
	await _cleanup(game)
	var next_party: GrayboxVerticalSlice = await _make_game()
	assert(next_party.debug_spawn_mode == 0)
	await _cleanup(next_party)
