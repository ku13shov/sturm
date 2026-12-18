class_name ResearchSystemTests
extends Node

const LASER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_laser_tower.tscn")


func _levels(values: Dictionary) -> Callable:
	return func(id: int) -> int: return int(values.get(id, 0))


func test_requirements_and_unmet_text() -> void:
	var r: ResearchSystem = ResearchSystem.new()
	var none: Callable = _levels({175: 1})
	assert(r.unmet("shield", none).size() == 1)
	assert(r.unmet("attack", none).size() == 1)
	assert(r.unmet("radius", _levels({175: 1, 173: 1})).is_empty())
	assert(r.unmet("armor", _levels({175: 1, 151: 1})).is_empty())
	var levels: Dictionary = {175: 1, 151: 3, 155: 3, 173: 1}
	assert(r.unmet("shield", _levels(levels)).is_empty())
	assert(r.unmet("attack", _levels(levels)).is_empty())


func test_costs_and_times() -> void:
	var r: ResearchSystem = ResearchSystem.new()
	assert(r.next_cost("shield") == 5000)
	assert(is_equal_approx(r.next_time("shield"), 60.0))
	r.done["shield"] = 1
	assert(r.next_cost("shield") == 10000)
	assert(is_equal_approx(r.next_time("shield"), 90.0))
	r.done["shield"] = 2
	assert(r.next_cost("shield") == 15000)
	assert(is_equal_approx(r.next_time("shield"), 150.0))
	assert(not r.is_complete("shield"))
	r.done["shield"] = 3
	assert(r.is_complete("shield"))
	assert(r.next_cost("shield") == 15000)


func test_levels_do_not_sum() -> void:
	var r: ResearchSystem = ResearchSystem.new()
	r.done["armor"] = 1
	assert(r.value("armor") == 2)
	r.done["armor"] = 2
	assert(r.value("armor") == 4)
	r.done["armor"] = 3
	assert(r.value("armor") == 8)
	assert(r.effect_text("armor") == "защита +8")
	r.done["radius"] = 2
	assert(r.value("radius") == 2)
	assert(r.effect_text("radius") == "радиус +2")
	assert(r.effect_text("shield", 200) == "щит 200")


func test_one_at_a_time_tick_cancel_and_interrupt() -> void:
	var r: ResearchSystem = ResearchSystem.new()
	var ready_all: Callable = _levels({175: 3, 151: 3, 155: 3, 173: 1})
	assert(r.start("attack", 20000, ready_all) == 5000)
	assert(r.active == "attack")
	assert(r.start("armor", 20000, ready_all) == 0)
	assert(r.tick(30.0).is_empty())
	assert(is_equal_approx(r.time_left(), 30.0))
	assert(is_equal_approx(r.progress(), 0.5))
	assert(r.tick(30.0) == "attack")
	assert(r.active.is_empty())
	assert(r.level("attack") == 1)
	assert(r.level("armor") == 0)
	assert(r.start("armor", 15000, ready_all) == 5000)
	assert(r.cancel() == 5000)
	assert(r.active.is_empty())
	assert(r.level("armor") == 0)
	assert(r.start("armor", 15000, ready_all) == 5000)
	assert(r.start("shield", 15000, ready_all) == 0)
	r.interrupt()
	assert(r.active.is_empty())
	assert(r.level("armor") == 0)
	assert(r.start("attack", 20000, ready_all) == 10000)
	r.interrupt()


func test_restore_keeps_only_done_levels() -> void:
	var r: ResearchSystem = ResearchSystem.new()
	r.active = "armor"
	r.paid = 5000
	r.restore({"attack": 2, "armor": 99, "bad": 5, "shield": -3})
	assert(r.active.is_empty())
	assert(r.level("attack") == 2)
	assert(r.value("attack") == 2)
	assert(r.level("armor") == 3)
	assert(r.level("shield") == 0)
	assert(not r.done.has("bad"))
	r.restore(null)
	assert(r.level("attack") == 0)


func test_tower_and_base_bonuses() -> void:
	var laser: GrayboxTower = LASER_SCENE.instantiate() as GrayboxTower
	get_tree().root.add_child(laser)
	await get_tree().process_frame
	laser.combat_enabled = false
	var base_damage: float = laser.damage
	var base_radius: float = laser.radius_value
	var base_range: float = laser.attack_range
	var base_defense: float = laser.defense_value
	laser.set_research_bonus(2.0, 3.0, 4.0)
	assert(is_equal_approx(laser.attack_value(), base_damage + 3.0))
	assert(is_equal_approx(laser.range_px(), base_range + BuildingRegistry.attack_range_for_radius(base_radius + 2.0) - BuildingRegistry.attack_range_for_radius(base_radius)))
	assert(is_equal_approx(laser.incoming_damage(20.0), 17.0))
	assert(laser.upgrade(false))
	assert(is_equal_approx(laser.attack_value(), laser.damage + 3.0))
	assert(is_equal_approx(laser.incoming_damage(20.0), 17.0))
	assert(is_equal_approx(laser.defense_value, base_defense))
	laser.queue_free()
	await get_tree().process_frame
	var base: GrayboxBase = GrayboxBase.new()
	get_tree().root.add_child(base)
	await get_tree().process_frame
	base.research_armor_bonus = 8.0
	var health_before: float = base.health
	base.take_damage(10.0)
	assert(is_equal_approx(base.health, health_before - 7.0))
	base.queue_free()
	await get_tree().process_frame
