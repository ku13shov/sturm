class_name LaserStatsTests
extends Node

const LASER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_laser_tower.tscn")

func test_laser_stats_by_level() -> void:
	var laser: GrayboxTower = LASER_SCENE.instantiate() as GrayboxTower
	get_tree().root.add_child(laser)
	await get_tree().process_frame
	laser.combat_enabled = false
	assert(is_equal_approx(laser.max_health, 125.0))
	assert(is_equal_approx(laser.health, 125.0))
	assert(is_equal_approx(laser.defense_value, 10.0))
	assert(is_equal_approx(laser.damage, 6.0))
	assert(is_equal_approx(laser.radius_value, 3.0))
	assert(is_equal_approx(laser.attack_range, 180.0))
	assert(laser.upgrade(false))
	assert(is_equal_approx(laser.max_health, 175.0))
	assert(is_equal_approx(laser.health, 175.0))
	assert(is_equal_approx(laser.defense_value, 10.0))
	assert(is_equal_approx(laser.damage, 10.0))
	assert(is_equal_approx(laser.radius_value, 3.0))
	assert(is_equal_approx(laser.attack_range, 180.0))
	assert(laser.upgrade(false))
	assert(is_equal_approx(laser.max_health, 300.0))
	assert(is_equal_approx(laser.health, 300.0))
	assert(is_equal_approx(laser.defense_value, 10.0))
	assert(is_equal_approx(laser.damage, 15.0))
	assert(is_equal_approx(laser.radius_value, 3.0))
	assert(is_equal_approx(laser.attack_range, 180.0))
	assert(not laser.upgrade(false))
	laser.queue_free()
	await get_tree().process_frame
