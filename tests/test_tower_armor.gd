class_name TowerArmorTests
extends Node

const LASER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_laser_tower.tscn")
const SOLDIER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_soldier_defender.tscn")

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
	assert(is_equal_approx(laser.health, 85.0))
	laser.queue_free()
	await get_tree().process_frame


func test_research_armor_adds_to_own_armor() -> void:
	var laser: GrayboxTower = _spawn_scene(LASER_SCENE)
	await get_tree().process_frame
	laser.set_research_bonus(0.0, 0.0, 4.0)
	laser.health = 100.0
	laser.take_damage(25.0)
	assert(is_equal_approx(laser.health, 89.0))
	laser.queue_free()
	await get_tree().process_frame


func test_minimum_damage_is_one() -> void:
	var laser: GrayboxTower = _spawn_scene(LASER_SCENE)
	await get_tree().process_frame
	laser.health = 100.0
	laser.take_damage(5.0)
	assert(is_equal_approx(laser.health, 99.0))
	laser.queue_free()
	await get_tree().process_frame


func test_upgrade_grows_own_armor() -> void:
	var soldier: GrayboxTower = _spawn_scene(SOLDIER_SCENE)
	await get_tree().process_frame
	assert(is_equal_approx(soldier.defense_value, 5.0))
	soldier.health = 100.0
	soldier.take_damage(25.0)
	assert(is_equal_approx(soldier.health, 80.0))
	assert(soldier.upgrade(false))
	assert(is_equal_approx(soldier.defense_value, 10.0))
	soldier.health = 100.0
	soldier.take_damage(25.0)
	assert(is_equal_approx(soldier.health, 85.0))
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
	assert(is_equal_approx(laser.shield.points, 35.0))
	laser.take_damage(60.0)
	assert(is_equal_approx(laser.health, 85.0))
	assert(not laser.shield.is_installed())
	laser.queue_free()
	station.queue_free()
	await get_tree().process_frame
