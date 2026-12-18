class_name DebugMenuTests
extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/gameplay/graybox_vertical_slice.tscn")
const DEBUG_MENU_TYPE: Script = preload("res://scripts/ui/debug_menu.gd")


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


func _collect_buttons(root: Node, out: Array[Button]) -> void:
	for child: Node in root.get_children():
		if child is Button:
			out.append(child as Button)
		_collect_buttons(child, out)


func test_tabs_switch_one_visible_at_a_time() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	assert(game.debug_menu.visible)
	assert(game.debug_menu.tabs.size() == 5)
	for index: int in range(5):
		game.debug_menu.select_tab(index)
		await get_tree().process_frame
		assert(game.debug_menu.active_tab == index)
		var visible_count: int = 0
		for tab: VBoxContainer in game.debug_menu.tabs:
			if tab.is_visible_in_tree():
				visible_count += 1
		assert(visible_count == 1)
		assert(game.debug_menu.tabs[index].is_visible_in_tree())
	await _cleanup_game(game)


func test_shield_reset_restores_defaults_and_sliders() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	game.debug_menu.select_tab(2)
	await get_tree().process_frame
	var sliders: Array[HSlider] = game.debug_menu.shield_sliders
	assert(sliders.size() == 12)
	sliders[3].value = 1.5
	sliders[9].value = 1.2
	assert(not is_equal_approx(float(ShieldDome.get_fit("tower")["width"]), 1.12))
	var reset_button: Button = _find_button(game.debug_menu, "Сбросить")
	assert(reset_button != null)
	reset_button.pressed.emit()
	var index: int = 0
	for group: String in ShieldDome.FIT_GROUPS:
		var cfg: Dictionary = ShieldDome.get_fit(group)
		var expected: Dictionary = ShieldDome.FIT_DEFAULTS[group] as Dictionary
		for key: String in ["width", "height", "y"]:
			assert(is_equal_approx(float(cfg[key]), float(expected[key])))
			assert(is_equal_approx(sliders[index].value, float(expected[key])))
			index += 1
	await _cleanup_game(game)


func test_menu_stays_between_top_and_debug_button() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	for index: int in range(5):
		game.debug_menu.select_tab(index)
		await get_tree().process_frame
		var top: float = game.debug_menu.position.y
		var bottom: float = game.debug_menu.position.y + game.debug_menu.size.y
		assert(top >= 40.0 - 0.5)
		assert(bottom <= game.debug_button.position.y - 10.0 + 1.0)
	await _cleanup_game(game)


func test_menu_button_and_row_heights() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	var buttons: Array[Button] = []
	_collect_buttons(game.debug_menu, buttons)
	assert(buttons.size() > 10)
	for button: Button in buttons:
		assert(button.size.y <= 26.0)
	await _cleanup_game(game)


func test_fast_build_toggle_updates_state_and_indicator() -> void:
	var game: GrayboxVerticalSlice = await _make_game()
	assert(not game.debug_fast_build)
	game.debug_menu.select_tab(1)
	await get_tree().process_frame
	var row: DEBUG_MENU_TYPE.DebugToggleRow = _find_button(game.debug_menu, "Мгновенная стройка") as DEBUG_MENU_TYPE.DebugToggleRow
	assert(row != null)
	assert(not row.is_on)
	row.pressed.emit()
	assert(game.debug_fast_build)
	assert(row.is_on)
	assert(row.indicator.color.is_equal_approx(Color(0.30, 0.85, 0.40, 1.0)))
	await _cleanup_game(game)
