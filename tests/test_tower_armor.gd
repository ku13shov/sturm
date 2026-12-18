class_name TowerArmorTests
extends Node

const LASER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_laser_tower.tscn")
const SOLDIER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_soldier_defender.tscn")
const BUG_SCENE: PackedScene = preload("res://scenes/graybox/graybox_bug.tscn")

class FakeStation:
	extends Node

	func is_powering() -> bool:
		return true


func _spawn_scene(scene: PackedScene) -> GrayboxTower:
	var tower: GrayboxTower = scene.instantiate() as GrayboxTower
	get_tree().root.add_child(tower)
	tower.combat_enabled = false
	return tower


func test_own_armor_reduces_incoming_damage() -> void:
	var laser: GrayboxTower = _spawn_scene(LASER_SCENE)
	await get_tree().process_frame
	assert(is_equal_approx(laser.defense_value, 10.0))
	laser.health = 100.0
	laser.take_damage(25.0)
	assert(is_equal_approx(laser.health, 78.0))
	laser.queue_free()
	await get_tree().process_frame


func test_research_armor_adds_to_own_armor() -> void:
	var laser: GrayboxTower = _spawn_scene(LASER_SCENE)
	await get_tree().process_frame
	laser.set_research_bonus(0.0, 0.0, 4.0)
	laser.health = 100.0
	laser.take_damage(25.0)
	assert(is_equal_approx(laser.health, 79.0))
	laser.queue_free()
	await get_tree().process_frame


func test_armor_rounds_half_up_and_keeps_minimum_one() -> void:
	var laser: GrayboxTower = _spawn_scene(LASER_SCENE)
	await get_tree().process_frame
	laser.health = 100.0
	laser.take_damage(5.0)
	assert(is_equal_approx(laser.health, 96.0))
	laser.health = 100.0
	laser.take_damage(1.0)
	assert(is_equal_approx(laser.health, 99.0))
	laser.queue_free()
	await get_tree().process_frame


func test_upgrade_grows_own_armor() -> void:
	var soldier: GrayboxTower = _spawn_scene(SOLDIER_SCENE)
	await get_tree().process_frame
	assert(is_equal_approx(soldier.defense_value, 5.0))
	soldier.health = 100.0
	soldier.take_damage(25.0)
	assert(is_equal_approx(soldier.health, 76.0))
	assert(soldier.upgrade(false))
	assert(is_equal_approx(soldier.defense_value, 10.0))
	soldier.health = 100.0
	soldier.take_damage(25.0)
	assert(is_equal_approx(soldier.health, 78.0))
	soldier.queue_free()
	await get_tree().process_frame


func test_armor_applied_before_shield() -> void:
	var station: FakeStation = FakeStation.new()
	station.add_to_group("energy_station")
	get_tree().root.add_child(station)
	var laser: GrayboxTower = _spawn_scene(LASER_SCENE)
	await get_tree().process_frame
	laser.health = 100.0
	laser.shield.install(1)
	assert(is_equal_approx(laser.shield.points, 50.0))
	laser.take_damage(25.0)
	assert(is_equal_approx(laser.health, 100.0))
	assert(is_equal_approx(laser.shield.points, 28.0))
	laser.take_damage(60.0)
	assert(is_equal_approx(laser.health, 74.0))
	assert(not laser.shield.is_installed())
	laser.queue_free()
	station.queue_free()
	await get_tree().process_frame


func test_basic_bug_profile_and_building_damage() -> void:
	assert(int(GameBalance.ENEMY_PROFILES[70]["max_health"]) == 5)
	assert(int(GameBalance.ENEMY_PROFILES[70]["melee_damage"]) == 3)
	assert(int(GameBalance.ENEMY_PROFILES[70]["attack_interval_ms"]) == 700)
	assert(int(GameBalance.ENEMY_PROFILES[70]["speed_px_s"]) == 50)
	var bug: GrayboxBug = BUG_SCENE.instantiate() as GrayboxBug
	get_tree().root.add_child(bug)
	await get_tree().process_frame
	assert(is_equal_approx(bug.max_health, 5.0))
	assert(is_equal_approx(bug.health, 5.0))
	assert(is_equal_approx(bug.speed, 50.0))
	assert(is_equal_approx(bug.attack_interval, 0.7))
	assert(is_equal_approx(bug.source_damage, 3.0))
	bug.queue_free()
	var soldier: GrayboxTower = _spawn_scene(SOLDIER_SCENE)
	var laser: GrayboxTower = _spawn_scene(LASER_SCENE)
	var base: GrayboxBase = GrayboxBase.new()
	get_tree().root.add_child(base)
	await get_tree().process_frame
	soldier.health = 100.0
	soldier.take_damage(3.0)
	assert(is_equal_approx(soldier.health, 97.0))
	laser.health = 100.0
	laser.take_damage(3.0)
	assert(is_equal_approx(laser.health, 97.0))
	var base_health_before: float = base.health
	base.take_damage(3.0)
	assert(is_equal_approx(base.health, base_health_before - 2.0))
	soldier.queue_free()
	laser.queue_free()
	base.queue_free()
	await get_tree().process_frame
