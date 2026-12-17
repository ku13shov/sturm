class_name BuildingShieldTests
extends Node

const LASER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_laser_tower.tscn")
const SOLDIER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_tower.tscn")
const ENERGY_SCENE: PackedScene = preload("res://scenes/graybox/graybox_energy_station.tscn")
const GAME_SCENE: PackedScene = preload("res://scenes/gameplay/graybox_vertical_slice.tscn")

class FakeStation:
	extends Node
	var powered: bool = true

	func is_powering() -> bool:
		return powered


func _add_station(powered: bool = true) -> FakeStation:
	var station: FakeStation = FakeStation.new()
	station.powered = powered
	station.add_to_group("energy_station")
	get_tree().root.add_child(station)
	return station


func test_mount_takes_five_seconds_and_cancels() -> void:
	var shield: BuildingShield = BuildingShield.new()
	assert(BuildingShield.COST == 1000)
	assert(shield.start_mount())
	assert(shield.is_mounting())
	shield.tick(2.5, false, 1)
	assert(shield.is_mounting())
	assert(not shield.is_installed())
	shield.tick(2.6, false, 1)
	assert(shield.mounted_now)
	assert(shield.is_installed())
	assert(shield.level == 1)
	assert(is_equal_approx(shield.points, 50.0))
	assert(not shield.start_mount())
	var other: BuildingShield = BuildingShield.new()
	assert(other.start_mount())
	other.tick(1.0, false, 1)
	other.cancel_mount()
	assert(not other.is_mounting())
	other.tick(10.0, false, 1)
	assert(not other.is_installed())


func test_mount_uses_research_level_at_completion() -> void:
	var shield: BuildingShield = BuildingShield.new()
	assert(shield.start_mount())
	shield.tick(2.0, false, 2)
	shield.tick(3.1, false, 2)
	assert(shield.level == 2)
	assert(is_equal_approx(shield.capacity, 100.0))
	assert(is_equal_approx(shield.points, 100.0))


func test_absorb_overflow_breaks_shield() -> void:
	var shield: BuildingShield = BuildingShield.new()
	shield.install(1)
	assert(is_equal_approx(shield.absorb(30.0, true), 0.0))
	assert(is_equal_approx(shield.points, 20.0))
	assert(is_equal_approx(shield.recharge_delay, BuildingShield.RECHARGE_DELAY))
	assert(shield.hit_flash > 0.0)
	var overflow: float = shield.absorb(35.0, true)
	assert(is_equal_approx(overflow, 15.0))
	assert(is_equal_approx(shield.points, 0.0))
	assert(shield.broken_now)
	assert(not shield.is_installed())
	assert(shield.level == 0)
	assert(is_equal_approx(shield.capacity, 0.0))


func test_unpowered_preserves_charge_and_takes_full_damage() -> void:
	var shield: BuildingShield = BuildingShield.new()
	shield.install(1)
	shield.points = 30.0
	assert(is_equal_approx(shield.absorb(10.0, false), 10.0))
	assert(is_equal_approx(shield.points, 30.0))
	assert(shield.is_installed())
	shield.tick(20.0, false, 1)
	assert(is_equal_approx(shield.points, 30.0))


func test_recharge_waits_delay_then_five_per_second() -> void:
	var shield: BuildingShield = BuildingShield.new()
	shield.install(1)
	shield.points = 40.0
	assert(is_equal_approx(shield.absorb(35.0, true), 0.0))
	assert(is_equal_approx(shield.points, 5.0))
	shield.tick(2.0, true, 1)
	assert(is_equal_approx(shield.points, 5.0))
	assert(is_equal_approx(shield.recharge_delay, 3.0))
	shield.tick(2.0, true, 1)
	assert(is_equal_approx(shield.points, 5.0))
	shield.tick(1.0, true, 1)
	assert(is_equal_approx(shield.points, 5.0))
	shield.tick(2.0, true, 1)
	assert(is_equal_approx(shield.points, 15.0))
	shield.tick(100.0, true, 1)
	assert(is_equal_approx(shield.points, 50.0))


func test_research_upgrade_installs_new_capacity_with_full_charge() -> void:
	var shield: BuildingShield = BuildingShield.new()
	shield.install(1)
	shield.points = 12.0
	shield.set_research_level(2)
	assert(shield.level == 2)
	assert(is_equal_approx(shield.capacity, 100.0))
	assert(is_equal_approx(shield.points, 100.0))
	shield.points = 33.0
	shield.set_research_level(3)
	assert(shield.level == 3)
	assert(is_equal_approx(shield.capacity, 200.0))
	assert(is_equal_approx(shield.points, 200.0))
	shield.set_research_level(1)
	assert(shield.level == 3)
	var fresh: BuildingShield = BuildingShield.new()
	fresh.set_research_level(3)
	assert(not fresh.is_installed())


func test_tower_damage_goes_through_shield_only_when_powered() -> void:
	var station: FakeStation = _add_station(true)
	var laser: GrayboxTower = LASER_SCENE.instantiate() as GrayboxTower
	get_tree().root.add_child(laser)
	await get_tree().process_frame
	laser.combat_enabled = false
	laser.health = 100.0
	laser.shield.install(1)
	var health_before: float = laser.health
	laser.take_damage(20.0)
	assert(is_equal_approx(laser.health, health_before))
	assert(is_equal_approx(laser.shield.points, 30.0))
	station.powered = false
	laser.take_damage(20.0)
	assert(is_equal_approx(laser.health, health_before - 20.0))
	assert(is_equal_approx(laser.shield.points, 30.0))
	station.powered = true
	laser.shield.points = 10.0
	laser.take_damage(25.0)
	assert(is_equal_approx(laser.health, health_before - 35.0))
	assert(not laser.shield.is_installed())
	assert(laser.shield.broken_now)
	laser.queue_free()
	station.queue_free()
	await get_tree().process_frame


func test_base_shield_keeps_super_shield_separate() -> void:
	var station: FakeStation = _add_station(true)
	var base: GrayboxBase = GrayboxBase.new()
	get_tree().root.add_child(base)
	await get_tree().process_frame
	base.building_shield.install(1)
	base.set_shield(5.0)
	var health_before: float = base.health
	base.take_damage(10.0)
	assert(is_equal_approx(base.health, health_before))
	assert(is_equal_approx(base.building_shield.points, 49.0))
	assert(is_equal_approx(base.shield_points, 5.0))
	base.building_shield.points = 0.5
	base.take_damage(105.0)
	assert(not base.building_shield.is_installed())
	assert(is_equal_approx(base.building_shield.capacity, 0.0))
	assert(is_equal_approx(base.shield_points, 0.0))
	assert(is_equal_approx(base.health, health_before - 74.5))
	station.queue_free()
	base.queue_free()
	await get_tree().process_frame


func test_slice_mount_site_blocking_research_and_sale() -> void:
	var station: FakeStation = _add_station(true)
	var game: GrayboxVerticalSlice = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	get_tree().root.add_child(game)
	await get_tree().process_frame
	game.wave_manager.set_process(false)
	for child: Node in game.enemies.get_children():
		game.enemies.remove_child(child)
		child.free()
	var tower: GrayboxTower = LASER_SCENE.instantiate() as GrayboxTower
	game.towers.add_child(tower)
	await get_tree().process_frame
	tower.combat_enabled = true
	game.research.done["shield"] = 1
	game._apply_research_bonuses()
	game.credits = 2500
	assert(game._start_shield_mount(tower))
	assert(game.credits == 1500)
	assert(tower.shield.is_mounting())
	assert(tower.shield.mount_progress() > 0.0 or tower.shield.mount_elapsed == 0.0)
	assert(not _has_site_child(tower))
	assert(tower.combat_enabled)
	game._process_building_shields(2.5)
	assert(tower.shield.is_mounting())
	assert(not tower.shield.is_installed())
	assert(tower.combat_enabled)
	assert(not _has_site_child(tower))
	game._process_building_shields(2.6)
	assert(tower.shield.is_installed())
	assert(tower.combat_enabled)
	assert(tower.shield.level == 1)
	assert(is_equal_approx(tower.shield.points, 50.0))
	game.research.done["shield"] = 2
	game._apply_research_bonuses()
	assert(tower.shield.level == 2)
	assert(is_equal_approx(tower.shield.points, 100.0))
	game.selected_tower = tower
	game._refresh_building_card(true, false, 0, 0, false, false)
	assert(game.building_card._shield_box.visible)
	assert(game.building_card._shield_label.text.contains("100 / 100"))
	station.powered = false
	game._refresh_building_card(true, false, 0, 0, false, false)
	assert(game.building_card._shield_box.modulate.a < 1.0)
	station.powered = true
	# Модернизация запрещена, пока идёт монтаж нового щита (второе здание).
	var tower2: GrayboxTower = LASER_SCENE.instantiate() as GrayboxTower
	game.towers.add_child(tower2)
	await get_tree().process_frame
	tower2.combat_enabled = false
	tower2.add_investment(300)
	game.credits = 1000
	assert(game._start_shield_mount(tower2))
	assert(game.credits == 0)
	game.selected_tower = tower2
	game._upgrade_first_tower()
	assert(tower2.upgrade_level == 0)
	assert(not game.construction_states.has(tower2))
	game._sell_selected_tower()
	assert(game.credits == 150)
	assert(not tower2.shield.is_mounting())
	game.queue_free()
	station.queue_free()
	await get_tree().process_frame


func test_slice_mount_keeps_tower_visible_and_shooting() -> void:
	var game: GrayboxVerticalSlice = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	get_tree().root.add_child(game)
	await get_tree().process_frame
	game.wave_manager.set_process(false)
	var tower: GrayboxTower = SOLDIER_SCENE.instantiate() as GrayboxTower
	game.towers.add_child(tower)
	await get_tree().process_frame
	tower.combat_enabled = true
	game.research.done["shield"] = 1
	game._apply_research_bonuses()
	game.credits = 1000
	var sprite: CanvasItem = tower.get_node_or_null("RetroSprite") as CanvasItem
	var sprite_was_visible: bool = sprite != null and sprite.visible
	assert(game._start_shield_mount(tower))
	assert(tower.combat_enabled)
	assert(not _has_site_child(tower))
	if sprite_was_visible:
		assert(sprite.visible)
	game._process_building_shields(2.5)
	assert(tower.combat_enabled)
	if sprite_was_visible:
		assert(sprite.visible)
	game._process_building_shields(2.6)
	assert(tower.shield.is_installed())
	assert(tower.combat_enabled)
	if sprite_was_visible:
		assert(sprite.visible)
	game.queue_free()
	await get_tree().process_frame


func test_energy_station_keeps_powering_during_own_shield_mount() -> void:
	var game: GrayboxVerticalSlice = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	get_tree().root.add_child(game)
	await get_tree().process_frame
	game.wave_manager.set_process(false)
	var station: GrayboxEnergyStation = ENERGY_SCENE.instantiate() as GrayboxEnergyStation
	game.towers.add_child(station)
	await get_tree().process_frame
	station.first_build_pending = false
	assert(station.is_powering())
	game.research.done["shield"] = 1
	game._apply_research_bonuses()
	game.credits = 1000
	var combat_before: bool = station.combat_enabled
	assert(game._start_shield_mount(station))
	assert(station.first_build_pending == false)
	assert(station.is_powering())
	assert(station.combat_enabled == combat_before)
	assert(not _has_site_child(station))
	game._process_building_shields(2.5)
	assert(station.is_powering())
	game._process_building_shields(2.6)
	assert(station.shield.is_installed())
	assert(station.is_powering())
	assert(station.combat_enabled == combat_before)
	game.queue_free()
	await get_tree().process_frame


func _has_site_child(target: Node) -> bool:
	for child: Node in target.get_children():
		if child is ConstructionSiteV2:
			return true
	return false


func test_debug_shield_menu_sliders_update_domes() -> void:
	ShieldDome.reset_fit()
	var game: GrayboxVerticalSlice = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	get_tree().root.add_child(game)
	await get_tree().process_frame
	game.wave_manager.set_process(false)
	assert(game.base != null and game.base.shield_dome != null)
	game._on_debug_button_pressed()
	var open_shield: Button = null
	for child: Node in game.debug_buildings_menu.get_children():
		if child is Button and (child as Button).text.begins_with("ЩИТ"):
			open_shield = child as Button
	assert(open_shield != null)
	open_shield.pressed.emit()
	var sliders: Array[HSlider] = []
	for child: Node in game.debug_shield_menu.get_children():
		if child is HSlider:
			sliders.append(child as HSlider)
	assert(sliders.size() == 12)
	assert(game.debug_shield_menu.visible)
	var tower: GrayboxTower = SOLDIER_SCENE.instantiate() as GrayboxTower
	game.towers.add_child(tower)
	await get_tree().process_frame
	assert(tower.shield_dome.fit_group == "tower")
	sliders[3].value = 1.4
	assert(is_equal_approx(float(ShieldDome.get_fit("tower")["width"]), 1.4))
	assert(is_equal_approx(tower.shield_dome.ellipse_width, tower.shield_dome.building_width * 1.4))
	assert(is_equal_approx(game.base.shield_dome.ellipse_width, game.base.shield_dome.building_width * 1.35))
	sliders[9].value = 1.2
	assert(is_equal_approx(game.base.shield_dome.ellipse_width, game.base.shield_dome.building_width * 1.2))
	assert(is_equal_approx(tower.shield_dome.ellipse_width, tower.shield_dome.building_width * 1.4))
	ShieldDome.reset_fit()
	tower.shield_dome.refresh_fit()
	game.base.shield_dome.refresh_fit()
	game.queue_free()
	await get_tree().process_frame


func test_shield_dome_stage_and_brightness() -> void:
	assert(ShieldDome.stage_for_ratio(1.0) == ShieldDome.STAGE_FULL)
	assert(ShieldDome.stage_for_ratio(0.61) == ShieldDome.STAGE_FULL)
	assert(ShieldDome.stage_for_ratio(0.6) == ShieldDome.STAGE_60)
	assert(ShieldDome.stage_for_ratio(0.26) == ShieldDome.STAGE_60)
	assert(ShieldDome.stage_for_ratio(0.25) == ShieldDome.STAGE_25)
	assert(ShieldDome.stage_for_ratio(0.0) == ShieldDome.STAGE_25)
	assert(is_equal_approx(ShieldDome.compute_brightness(0.0, 0.0), 0.8 * 0.35))
	assert(is_equal_approx(ShieldDome.compute_brightness(1.0, 0.0), 0.8))
	assert(is_equal_approx(ShieldDome.compute_brightness(0.5, 0.0), 0.8 * (0.35 + 0.65 * 0.5)))


func test_shield_dome_fit_defaults_and_hex_cells() -> void:
	ShieldDome.reset_fit()
	for group: String in ShieldDome.FIT_GROUPS:
		var cfg: Dictionary = ShieldDome.get_fit(group)
		var expected: Dictionary = ShieldDome.FIT_DEFAULTS[group] as Dictionary
		assert(is_equal_approx(float(cfg["width"]), float(expected["width"])))
		assert(is_equal_approx(float(cfg["height"]), float(expected["height"])))
		assert(is_equal_approx(float(cfg["y"]), float(expected["y"])))
	ShieldDome.set_fit_value("tower", "width", 1.3)
	assert(is_equal_approx(float(ShieldDome.get_fit("tower")["width"]), 1.3))
	assert(is_equal_approx(float(ShieldDome.get_fit("large")["width"]), 1.12))
	ShieldDome.reset_fit()
	var cells: Array[Dictionary] = ShieldDome.get_hex_cells()
	assert(cells.size() > 5)
	assert(cells.size() < 49)
	for cell: Dictionary in cells:
		var verts: PackedVector2Array = cell["vertices"] as PackedVector2Array
		assert(verts.size() == 6)
		var center: Vector2 = cell["center"] as Vector2
		assert(is_equal_approx(verts[0].y, center.y))
		assert(verts[5].y < center.y and is_equal_approx(verts[5].y, verts[4].y))
		var order: float = float(cell["order"])
		assert(order >= -0.2 and order <= 1.0)


func test_shield_dome_uses_building_width_and_fit() -> void:
	ShieldDome.reset_fit()
	ShieldDome.set_fit_value("laser", "width", 1.2)
	ShieldDome.set_fit_value("laser", "height", 1.1)
	ShieldDome.set_fit_value("laser", "y", 5.0)
	var station: FakeStation = _add_station(true)
	var laser: GrayboxTower = LASER_SCENE.instantiate() as GrayboxTower
	get_tree().root.add_child(laser)
	await get_tree().process_frame
	assert(laser.shield_dome.fit_group == "laser")
	assert(is_equal_approx(laser.shield_dome.building_width, 88.0))
	assert(is_equal_approx(laser.shield_dome.ellipse_width, 88.0 * 1.2))
	assert(is_equal_approx(laser.shield_dome.position.y, 30.0 + 5.0))
	laser.queue_free()
	var energy: GrayboxTower = ENERGY_SCENE.instantiate() as GrayboxTower
	get_tree().root.add_child(energy)
	await get_tree().process_frame
	assert(energy.shield_dome.fit_group == "large")
	assert(is_equal_approx(energy.shield_dome.building_width, 120.0))
	assert(is_equal_approx(energy.shield_dome.ellipse_width, 120.0 * 1.12))
	assert(is_equal_approx(energy.shield_dome.position.y, -2.0))
	energy.queue_free()
	station.queue_free()
	ShieldDome.reset_fit()
	await get_tree().process_frame
