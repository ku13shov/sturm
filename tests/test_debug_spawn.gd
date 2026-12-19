class_name DebugSpawnTests
extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/gameplay/graybox_vertical_slice.tscn")


func _make_game() -> GrayboxVerticalSlice:
	ShieldDome.reset_fit()
	var game: GrayboxVerticalSlice = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	get_tree().root.add_child(game)
	await get_tree().process_frame
	game.wave_manager.set_process(false)
	game._on_debug_button_pressed()
	await get_tree().process_frame
	return game


func _cleanup_game(game: GrayboxVerticalSlice) -> void:
	ShieldDome.reset_fit()
	game.queue_free()
	await get_tree().process_frame


func _find_button(root: Node, text: String) -> Button:
	for child: Node in root.get_children():
		if child is Button and (child as Button).text == text:
			return child as Button
		var found: Button = _find_button(child, text)
		if found != null:
			return found
	return null


func test_bug_list_matches_profiles() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	assert(game.debug_bug_row != null)
	var profile_ids: Array[int] = []
	for key: Variant in GameBalance.ENEMY_PROFILES.keys():
		profile_ids.append(int(key))
	var menu_ids: Array[int] = []
	for label: String in game.debug_bug_row.values:
		var parts: PackedStringArray = label.split(" ")
		assert(parts.size() >= 2)
		menu_ids.append(int(parts[0]))
		var enemy_name: String = String((GameBalance.ENEMY_PROFILES[int(parts[0])] as Dictionary)["name"])
		assert(label.contains(enemy_name))
	assert(menu_ids == profile_ids)
	await _cleanup_game(game)


func test_create_bug_uses_selected_settings() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	game.debug_spawn_mode = 3
	game.debug_bug_row.pressed.emit()
	game.debug_bug_row.pressed.emit()
	assert(GrayboxVerticalSlice.DEBUG_BUG_IDS[game.debug_bug_index] == 72)
	game.debug_level_row.pressed.emit()
	game.debug_level_row.pressed.emit()
	assert(GrayboxVerticalSlice.DEBUG_LEVEL_VALUES[game.debug_level_index] == 10)
	game.debug_boss_row.pressed.emit()
	assert(game.debug_bug_is_boss)
	game.debug_distance_row.pressed.emit()
	assert(is_equal_approx(GrayboxVerticalSlice.DEBUG_DISTANCE_VALUES[game.debug_distance_index], 250.0))
	var before: int = game.enemies.get_child_count()
	var create_button: Button = _find_button(game.debug_menu, "СОЗДАТЬ ЖУКА")
	assert(create_button != null)
	create_button.pressed.emit()
	assert(game.enemies.get_child_count() == before + 1)
	var bug: GrayboxBug = game.enemies.get_child(game.enemies.get_child_count() - 1) as GrayboxBug
	assert(bug != null)
	assert(bug.enemy_id == 72)
	assert(bug.level == 10)
	assert(bug.is_boss)
	assert(not bug.registered_with_wave)
	await _cleanup_game(game)


func test_creating_five_bugs_does_not_change_wave_manager() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	game.debug_spawn_mode = 5
	game.wave_manager.active_enemies = 4
	game.wave_manager.pending_spawns = 6
	game.wave_manager.wave_number = 2
	game.wave_manager.spawn_index = 3
	game.debug_count_row.pressed.emit()
	game.debug_count_row.pressed.emit()
	assert(GrayboxVerticalSlice.DEBUG_COUNT_VALUES[game.debug_count_index] == 5)
	var before: int = game.enemies.get_child_count()
	var create_button: Button = _find_button(game.debug_menu, "СОЗДАТЬ ЖУКА")
	assert(create_button != null)
	create_button.pressed.emit()
	assert(game.enemies.get_child_count() == before + 5)
	assert(game.wave_manager.active_enemies == 4)
	assert(game.wave_manager.pending_spawns == 6)
	assert(game.wave_manager.wave_number == 2)
	assert(game.wave_manager.spawn_index == 3)
	var positions: Array[Vector2] = []
	for index: int in range(before, game.enemies.get_child_count()):
		var bug: GrayboxBug = game.enemies.get_child(index) as GrayboxBug
		assert(bug != null)
		assert(not bug.registered_with_wave)
		assert(not positions.has(bug.position))
		positions.append(bug.position)
	await _cleanup_game(game)
