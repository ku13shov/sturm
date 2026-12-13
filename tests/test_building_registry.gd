class_name BuildingRegistryTests
extends Node

const REGISTRY: Script = preload("res://data/building_registry.gd")

func test_registry_contains_playable_buildings() -> void:
	for building_id: int in REGISTRY.PLAYABLE_IDS:
		var profile: Dictionary = REGISTRY.profile(building_id)
		assert(not profile.is_empty())
		assert(not str(profile.get("display_name", "")).is_empty())
		assert(int(profile.get("prototype_cost", 0)) > 0)
		assert(profile.has("scene_path"))

func test_initial_palette_contains_energy_station_and_soldiers() -> void:
	assert(REGISTRY.INITIAL_IDS == [163, 151])
	for building_id: int in REGISTRY.INITIAL_IDS:
		assert(REGISTRY.PLAYABLE_IDS.has(building_id))

func test_registry_preserves_current_prototype_costs() -> void:
	assert(REGISTRY.prototype_cost(151) == 1500)
	assert(REGISTRY.prototype_cost(153) == 1000)
	assert(REGISTRY.prototype_cost(163) == 500)
	assert(REGISTRY.prototype_cost(157) == 600)

func test_registry_original_prices_153_159_167_169() -> void:
	assert(REGISTRY.prototype_cost(159) == 700)
	assert(REGISTRY.prototype_cost(167) == 1500)
	assert(REGISTRY.prototype_cost(169) == 600)
	assert(REGISTRY.direct_build_cost(153, 1) == 1000)
	assert(REGISTRY.direct_build_cost(153, 2) == 2050)
	assert(REGISTRY.direct_build_cost(153, 3) == 3400)
	assert(REGISTRY.direct_build_cost(159, 2) == 1300)
	assert(REGISTRY.direct_build_cost(159, 3) == 1975)
	assert(REGISTRY.direct_build_cost(167, 2) == 2550)
	assert(REGISTRY.direct_build_cost(167, 3) == 4125)
	assert(REGISTRY.direct_build_cost(169, 2) == 900)
	assert(REGISTRY.direct_build_cost(169, 3) == 1350)

func test_registry_jump_costs_153_159_167_169() -> void:
	assert(REGISTRY.jump_upgrade_cost(153, 1, 2) == 1400)
	assert(REGISTRY.jump_upgrade_cost(153, 2, 3) == 1800)
	assert(REGISTRY.jump_upgrade_cost(153, 1, 3) == 2750)
	assert(REGISTRY.jump_upgrade_cost(159, 1, 3) == 1475)
	assert(REGISTRY.jump_upgrade_cost(167, 1, 3) == 2975)
	assert(REGISTRY.jump_upgrade_cost(169, 1, 3) == 850)

func test_registry_original_times_and_jumps() -> void:
	assert(is_equal_approx(REGISTRY.direct_build_time(163, 1), 5.0))
	assert(is_equal_approx(REGISTRY.direct_build_time(163, 2), 7.25))
	assert(is_equal_approx(REGISTRY.direct_build_time(163, 3), 9.5))
	assert(is_equal_approx(REGISTRY.jump_upgrade_time(163, 1, 3), 5.25))
	assert(is_equal_approx(REGISTRY.direct_build_time(151, 2), 51.25))
	assert(is_equal_approx(REGISTRY.direct_build_time(151, 3), 88.75))
	assert(is_equal_approx(REGISTRY.jump_upgrade_time(151, 1, 3), 72.5))
	assert(is_equal_approx(REGISTRY.jump_upgrade_cost(151, 1, 3), 10500))
	assert(is_equal_approx(REGISTRY.direct_build_time(157, 2), 12.5))
	assert(is_equal_approx(REGISTRY.direct_build_time(157, 3), 17.0))
	assert(is_equal_approx(REGISTRY.jump_upgrade_time(157, 1, 3), 10.5))
	assert(is_equal_approx(REGISTRY.jump_upgrade_cost(157, 1, 3), 2125))

func test_registry_upgrade_time_for_level() -> void:
	assert(is_equal_approx(REGISTRY.upgrade_time_for_level(163, 2), 3.0))
	assert(is_equal_approx(REGISTRY.upgrade_time_for_level(163, 3), 3.0))
	assert(is_equal_approx(REGISTRY.upgrade_time_for_level(151, 2), 35.0))
	assert(is_equal_approx(REGISTRY.upgrade_time_for_level(151, 3), 50.0))
	assert(is_equal_approx(REGISTRY.upgrade_time_for_level(157, 2), 6.0))
	assert(is_equal_approx(REGISTRY.upgrade_time_for_level(157, 3), 6.0))

func test_registry_untouched_costs() -> void:
	assert(REGISTRY.direct_build_cost(163, 1) == 500)
	assert(REGISTRY.direct_build_cost(163, 2) == 950)
	assert(REGISTRY.direct_build_cost(163, 3) == 1700)
	assert(REGISTRY.direct_build_cost(151, 3) == 10875)
	assert(REGISTRY.direct_build_cost(157, 3) == 2475)
	assert(REGISTRY.profile(155)["cost"] == 2500)
	assert(not REGISTRY.profile(155).has("static_effect_damage"))
	assert(not REGISTRY.profile(161).has("static_effect_damage"))
	assert(not REGISTRY.profile(173).has("static_effect_damage"))

func test_registry_central_base_upgrades() -> void:
	assert(REGISTRY.profile(155)["level_health"] == [750, 1000, 1500])
	assert(REGISTRY.jump_upgrade_cost(155, 1, 2) == 7500)
	assert(REGISTRY.jump_upgrade_cost(155, 2, 3) == 15000)
	assert(is_equal_approx(REGISTRY.upgrade_time_for_level(155, 2), 50.0))
	assert(is_equal_approx(REGISTRY.upgrade_time_for_level(155, 3), 100.0))

func test_registry_provides_energy_station_construction_time() -> void:
	var profile: Dictionary = REGISTRY.profile(151)
	assert(is_equal_approx(float(profile["construction_time"]), 25.0))
	assert(bool(profile["unique"]))

func test_registry_allows_unique_energy_station_rebuild_after_removal() -> void:
	assert(bool(REGISTRY.profile(151)["unique"]))

func test_registry_provides_soldier_construction_times() -> void:
	var profile: Dictionary = REGISTRY.profile(163)
	assert(is_equal_approx(float(profile["construction_time"]), 5.0))
	assert(is_equal_approx(float(profile["upgrade_time"]), 3.0))

func test_registry_building_requirements() -> void:
	assert(REGISTRY.requirements(155).is_empty())
	assert(REGISTRY.requirements(151) == [[155, 1]])
	assert(REGISTRY.requirements(163) == [[155, 1]])
	assert(REGISTRY.requirements(157) == [[155, 1], [151, 1]])
	assert(REGISTRY.requirements(167) == [[175, 1], [151, 2]])
	assert(REGISTRY.requirements(175) == [[155, 2]])
	assert(REGISTRY.requirements(177) == [[175, 2], [151, 3], [155, 3]])
	assert(REGISTRY.requirements(179) == [[175, 3], [173, 2]])
	assert(not REGISTRY.profile(157).has("requires_building"))

func test_registry_new_profiles_175_177_179() -> void:
	var research: Dictionary = REGISTRY.profile(175)
	assert(research["display_name"] == "Станция исследования")
	assert(research["level_health"] == [500, 700, 900])
	assert(bool(research["unique"]))
	assert(REGISTRY.footprint(175) == Vector2i(2, 2))
	var tesla: Dictionary = REGISTRY.profile(177)
	assert(tesla["level_health"] == [175, 250, 350])
	assert(tesla["level_attack"] == [7, 9, 11])
	assert(tesla["radius"] == 4)
	assert(REGISTRY.footprint(177) == Vector2i(1, 1))
	var uav: Dictionary = REGISTRY.profile(179)
	assert(uav["level_health"] == [150, 225, 300])
	assert(uav["level_attack"] == [6, 9, 12])
	assert(REGISTRY.footprint(179) == Vector2i(1, 1))
	assert(REGISTRY.PALETTE_IDS.has(175))
	assert(REGISTRY.PLAYABLE_IDS.has(175))
	assert(not REGISTRY.PLAYABLE_IDS.has(177))
	assert(not REGISTRY.INITIAL_IDS.has(179))

func test_registry_provides_current_footprints() -> void:
	assert(REGISTRY.footprint(151) == Vector2i(2, 2))
	assert(REGISTRY.footprint(163) == Vector2i(1, 1))
	assert(REGISTRY.footprint(153) == Vector2i(2, 2))
