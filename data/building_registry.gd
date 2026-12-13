class_name BuildingRegistry
extends RefCounted

const ORIGINAL_CONFIRMED: String = "ORIGINAL_CONFIRMED"
const ORIGINAL_INFERRED: String = "ORIGINAL_INFERRED"
const SCREENSHOT_CONFIRMED: String = "SCREENSHOT_CONFIRMED"
const TEMPORARY_BALANCE: String = "TEMPORARY_BALANCE"
const UNRESOLVED: String = "UNRESOLVED"
const USER_OBSERVED: String = "USER_OBSERVED"

const INITIAL_IDS: Array[int] = [163, 151]
## Что показывает меню постройки по клику на карту. Здание с невыполненными "requires" недоступно, пока нужное не построено.
const PALETTE_IDS: Array[int] = [163, 151, 157, 175]
const PLAYABLE_IDS: Array[int] = [151, 153, 163, 157, 167, 169, 159, 175]

## Числа зданий: docs/original (mA из файла original-dec/a).
const BUILDINGS: Dictionary = {
	151: {
		"name": "energy_station", "display_name": "Энергостанция", "help_name": "Энергостанция",
		"requires": [[155, 1]],
		"max_health": 400, "cost": 1500, "prototype_cost": 1500, "defense": 15,
		"construction_time": 25.0, "unique": true,
		"upgrade_cost": 4500, "upgrade_costs": [4500, 8000], "max_upgrade_level": 2,
		"upgrade_time": 35.0, "upgrade_times": [35.0, 50.0], "upgrade_health_bonus": 200,
		"footprint": Vector2i(2, 2), "base_clearance_radius": 140.0,
		"combat_status": "NON_COMBAT", "ui_stats_status": SCREENSHOT_CONFIRMED,
		"status": ORIGINAL_CONFIRMED, "scene_path": "res://scenes/graybox/graybox_energy_station.tscn"
	},
	153: {
		"name": "fire_tower", "display_name": "Огневая башня", "help_name": "Огневая башня",
		"requires": [[175, 1]],
		"max_health": 200, "level_health": [200, 300, 400],
		"cost": 1000, "prototype_cost": 1000,
		"upgrade_cost": 1400, "upgrade_costs": [1400, 1800], "max_upgrade_level": 2,
		"construction_time": 10.0, "upgrade_time": 8.0, "upgrade_times": [8.0, 8.0],
		"defense": 10, "level_damage": [[0, 5, 0], [0, 8, 0], [0, 11, 0]],
		"level_attack": [5, 8, 11], "attack": 5, "radius": 2, "vision": 3,
		"footprint": Vector2i(2, 2), "base_clearance_radius": 110.0,
		"combat_status": UNRESOLVED, "status": ORIGINAL_CONFIRMED,
		"scene_path": "res://scenes/graybox/graybox_tower.tscn"
	},
	155: {
		"name": "central_base", "display_name": "Центральная база", "help_name": "Центральная база",
		"max_health": 750, "level_health": [750, 1000, 1500], "defense": 25, "cost": 2500,
		"combat_status": ORIGINAL_CONFIRMED,
		"upgrade_costs": [7500, 15000],
		"upgrade_time": 50.0, "upgrade_times": [50.0, 100.0],
		"status": ORIGINAL_CONFIRMED, "footprint": Vector2i(1, 1), "scene_path": "res://scenes/graybox/graybox_central_base_template.tscn"
	},
	157: {
		"name": "laser_tower", "display_name": "Лазерная башня", "help_name": "Лазерная башня",
		"requires": [[155, 1], [151, 1]],
		"max_health": 125, "cost": 600, "prototype_cost": 600,
		"defense": 10, "attack": 6, "radius": 3,
		"level_health": [125, 175, 300], "level_attack": [6, 10, 15],
		"max_upgrade_level": 2, "upgrade_cost": 1000, "upgrade_costs": [1000, 1500],
		"construction_time": 8.0, "upgrade_time": 6.0, "upgrade_times": [6.0, 6.0],
		"footprint": Vector2i(1, 1), "base_clearance_radius": 110.0,
		"combat_status": "SPECIAL_ZERO_HP_EFFECT", "status": ORIGINAL_CONFIRMED,
		"scene_path": "res://scenes/graybox/graybox_laser_tower.tscn"
	},
	159: {
		"name": "beacon", "display_name": "Маяк", "help_name": "Маяк",
		"requires": [[155, 2]],
		"max_health": 200, "level_health": [200, 250, 300],
		"cost": 700, "prototype_cost": 700,
		"upgrade_cost": 800, "upgrade_costs": [800, 900], "max_upgrade_level": 2,
		"construction_time": 7.5, "upgrade_time": 4.0, "upgrade_times": [4.0, 4.0],
		"defense": 5, "vision": [4, 5, 6],
		"footprint": Vector2i(2, 2), "base_clearance_radius": 110.0,
		"combat_status": ORIGINAL_CONFIRMED,
		"status": ORIGINAL_CONFIRMED, "scene_path": "res://scenes/graybox/graybox_beacon.tscn"
	},
	161: {
		"name": "assault_gun", "display_name": "Штурмовое орудие", "help_name": "Штурмовое орудие",
		"requires": [[175, 3], [155, 3]],
		"max_health": 175, "level_health": [175, 250, 325],
		"cost": 2500, "prototype_cost": 2500,
		"upgrade_cost": 2800, "upgrade_costs": [2800, 3000], "max_upgrade_level": 2,
		"construction_time": 16.0, "upgrade_time": 11.0, "upgrade_times": [11.0, 11.0],
		"defense": 10, "level_damage": [[0, 1, 7], [0, 2, 10], [0, 4, 14]],
		"level_attack": [8, 12, 18], "attack": 8, "radius": 3, "vision": 4,
		"combat_status": ORIGINAL_CONFIRMED, "status": ORIGINAL_CONFIRMED
	},
	163: {
		"name": "soldiers", "display_name": "Солдаты", "help_name": "Солдаты",
		"requires": [[155, 1]],
		"max_health": 80, "cost": 500, "prototype_cost": 500, "upgrade_cost": 600,
		"upgrade_costs": [600, 1000], "max_upgrade_level": 2,
		"construction_time": 5.0, "upgrade_time": 3.0, "upgrade_times": [3.0, 3.0],
		"defense": 5, "attack": 3, "radius": 2, "upgrade_health_bonus": 20,
		"upgrade_defense_bonus": 5, "upgrade_attack_bonus": 1, "footprint": Vector2i(1, 1),
		"base_clearance_radius": 110.0, "combat_status": "TEMPORARY_GRAYBOX_COMBAT",
		"ui_stats_status": USER_OBSERVED, "upgrade_status": USER_OBSERVED, "status": USER_OBSERVED,
		"scene_path": "res://scenes/graybox/graybox_soldier_defender.tscn"
	},
	165: {
		"name": "minefield", "display_name": "Минное поле", "help_name": "Минное поле",
		"requires": [[151, 1], [175, 2]],
		"max_health": 75, "level_health": [75, 75, 75],
		"cost": 400, "prototype_cost": 400,
		"upgrade_cost": 500, "upgrade_costs": [500, 800], "max_upgrade_level": 2,
		"construction_time": 2.5, "upgrade_time": 2.0, "upgrade_times": [2.0, 2.0],
		"defense": 0, "level_damage": [[0, 10, 40], [0, 30, 70], [10, 40, 150]],
		"level_attack": [50, 100, 200], "attack": 50, "vision": 2,
		"combat_status": UNRESOLVED,
		"status": ORIGINAL_CONFIRMED
	},
	167: {
		"name": "plasma_tower", "display_name": "Плазменная башня", "help_name": "Плазменная башня",
		"requires": [[175, 1], [151, 2]],
		"max_health": 150, "level_health": [150, 200, 250],
		"cost": 1500, "prototype_cost": 1500,
		"upgrade_cost": 1400, "upgrade_costs": [1400, 2100], "max_upgrade_level": 2,
		"construction_time": 12.0, "upgrade_time": 8.0, "upgrade_times": [8.0, 8.0],
		"defense": 5, "level_damage": [[4, 1, 0], [5, 2, 0], [6, 3, 0]],
		"level_attack": [5, 7, 9], "attack": 5, "radius": 4, "vision": 5,
		"footprint": Vector2i(2, 2), "base_clearance_radius": 110.0,
		"combat_status": UNRESOLVED, "status": ORIGINAL_CONFIRMED,
		"scene_path": "res://scenes/graybox/graybox_plasma_tower.tscn"
	},
	169: {
		"name": "radar_tower", "display_name": "Радарная вышка", "help_name": "Радарная вышка",
		"requires": [[173, 1]],
		"max_health": 150, "level_health": [150, 300, 500],
		"cost": 600, "prototype_cost": 600,
		"upgrade_cost": 400, "upgrade_costs": [400, 600], "max_upgrade_level": 2,
		"construction_time": 20.0, "upgrade_time": 15.0, "upgrade_times": [15.0, 15.0],
		"defense": 5, "vision": [4, 6, 8],
		"footprint": Vector2i(2, 2), "base_clearance_radius": 110.0,
		"combat_status": UNRESOLVED, "status": ORIGINAL_CONFIRMED,
		"scene_path": "res://scenes/graybox/graybox_radar_tower.tscn"
	},
	171: {
		"name": "satellite", "display_name": "Сателлит", "help_name": "Сателлит",
		"requires": [[173, 3]],
		"max_health": 100, "level_health": [100, 150, 200],
		"cost": 2500, "prototype_cost": 2500,
		"upgrade_cost": 2500, "upgrade_costs": [2500, 2500], "max_upgrade_level": 2,
		"construction_time": 10.0, "upgrade_time": 8.0, "upgrade_times": [8.0, 8.0],
		"defense": 10, "vision": [17, 26, 64],
		"combat_status": UNRESOLVED,
		"status": ORIGINAL_CONFIRMED
	},
	173: {
		"name": "communication_center", "display_name": "Центр коммуникации", "help_name": "Центр коммуникации",
		"requires": [[155, 3]],
		"max_health": 600, "level_health": [600, 800, 1000],
		"cost": 3000, "prototype_cost": 3000,
		"upgrade_cost": 9000, "upgrade_costs": [9000, 12000], "max_upgrade_level": 2,
		"construction_time": 40.0, "upgrade_time": 50.0, "upgrade_times": [50.0, 75.0],
		"defense": 20, "vision": 4,
		"combat_status": ORIGINAL_CONFIRMED, "status": ORIGINAL_CONFIRMED
	},
	175: {
		"name": "research_station", "display_name": "Станция исследования", "help_name": "Станция исследования",
		"requires": [[155, 2]],
		"max_health": 500, "level_health": [500, 700, 900],
		"cost": 2000, "prototype_cost": 2000,
		"upgrade_cost": 6000, "upgrade_costs": [6000, 10000], "max_upgrade_level": 2,
		"construction_time": 30.0, "unique": true, "upgrade_time": 40.0, "upgrade_times": [40.0, 60.0],
		"defense": 20, "vision": 4,
		"footprint": Vector2i(2, 2), "base_clearance_radius": 110.0,
		"combat_status": "NON_COMBAT", "status": ORIGINAL_CONFIRMED,
		"scene_path": "res://scenes/graybox/graybox_research_station.tscn"
	},
	177: {
		"name": "tesla_tower", "display_name": "Башня Теслы", "help_name": "Башня Теслы",
		"requires": [[175, 2], [151, 3], [155, 3]],
		"max_health": 175, "level_health": [175, 250, 350],
		"cost": 2000, "prototype_cost": 2000,
		"upgrade_cost": 2200, "upgrade_costs": [2200, 3000], "max_upgrade_level": 2,
		"construction_time": 15.0, "upgrade_time": 10.0, "upgrade_times": [10.0, 10.0],
		"defense": 10, "level_damage": [[5, 2, 0], [6, 3, 0], [7, 4, 0]],
		"level_attack": [7, 9, 11], "attack": 7, "radius": 4, "vision": 5,
		"footprint": Vector2i(1, 1), "base_clearance_radius": 110.0,
		"combat_status": UNRESOLVED, "status": ORIGINAL_CONFIRMED
	},
	179: {
		"name": "uav", "display_name": "БПЛА", "help_name": "БПЛА",
		"requires": [[175, 3], [173, 2]],
		"max_health": 150, "level_health": [150, 225, 300],
		"cost": 2500, "prototype_cost": 2500,
		"upgrade_cost": 2800, "upgrade_costs": [2800, 3000], "max_upgrade_level": 2,
		"construction_time": 13.0, "upgrade_time": 9.0, "upgrade_times": [9.0, 9.0],
		"defense": 5, "level_damage": [[0, 0, 6], [0, 0, 9], [0, 0, 12]],
		"level_attack": [6, 9, 12], "attack": 6, "radius": 3, "vision": 5,
		"footprint": Vector2i(1, 1), "base_clearance_radius": 110.0,
		"combat_status": UNRESOLVED, "status": ORIGINAL_CONFIRMED
	}
}

static func requirements(building_id: int) -> Array:
	return profile(building_id).get("requires", []) as Array

static func profile(building_id: int) -> Dictionary:
	return BUILDINGS.get(building_id, {}) as Dictionary

static func display_name(building_id: int) -> String:
	var data: Dictionary = profile(building_id)
	return str(data.get("display_name", data.get("name", "Постройка")))

static func prototype_cost(building_id: int) -> int:
	var data: Dictionary = profile(building_id)
	return int(data.get("prototype_cost", data.get("cost", 0)))

## Дальность в px по отображаемому радиусу: Р2=150, Р3=180, +30 px за каждый шаг.
static func attack_range_for_radius(radius: float) -> float:
	return 90.0 + 30.0 * radius

static func footprint(building_id: int) -> Vector2i:
	var data: Dictionary = profile(building_id)
	return data.get("footprint", Vector2i(2, 2)) as Vector2i

## Время стройки по умолчанию — как в _start_construction (graybox_vertical_slice.gd).
const SMALL_CONSTRUCTION_TIME: float = 2.0
const LARGE_CONSTRUCTION_TIME: float = 3.0
const LARGE_CONSTRUCTION_IDS: Array[int] = [151, 157]
## Шаг улучшения по умолчанию, если в профиле нет цен (как upgrade_cost в graybox_tower.gd).
const DEFAULT_UPGRADE_COST: int = 150
const DEFAULT_MAX_UPGRADE_LEVEL: int = 2

static func _default_construction_time(building_id: int) -> float:
	return LARGE_CONSTRUCTION_TIME if LARGE_CONSTRUCTION_IDS.has(building_id) else SMALL_CONSTRUCTION_TIME

static func _construction_time(building_id: int) -> float:
	return float(profile(building_id).get("construction_time", _default_construction_time(building_id)))

static func _upgrade_time(building_id: int) -> float:
	return float(profile(building_id).get("upgrade_time", _default_construction_time(building_id)))

## Время модернизации НА уровень L (2 или 3) из upgrade_times; иначе upgrade_time.
static func upgrade_time_for_level(building_id: int, level: int) -> float:
	level = clampi(level, 2, 3)
	var times: Variant = profile(building_id).get("upgrade_times", [])
	if times is Array and (times as Array).size() >= level - 1:
		return float((times as Array)[level - 2])
	return _upgrade_time(building_id)

static func _upgrade_costs(building_id: int) -> Array:
	var data: Dictionary = profile(building_id)
	var costs: Variant = data.get("upgrade_costs", [])
	if costs is Array and not (costs as Array).is_empty():
		return costs
	var single: int = int(data.get("upgrade_cost", 0))
	if single > 0:
		return [single]
	var max_level: int = int(data.get("max_upgrade_level", DEFAULT_MAX_UPGRADE_LEVEL))
	if max_level > 0:
		return [DEFAULT_UPGRADE_COST, DEFAULT_UPGRADE_COST]
	return []

## Значения по уровням [УР.1, УР.2, УР.3] для шага цены.
static func _level_costs(building_id: int) -> Array:
	var costs: Array = _upgrade_costs(building_id)
	var values: Array = [prototype_cost(building_id)]
	for index: int in range(2):
		values.append(int(costs[index]) if index < costs.size() else 0)
	return values

## Значения по уровням [УР.1, УР.2, УР.3] для времени шага, в целых мс.
static func _level_times_ms(building_id: int) -> Array:
	return [
		roundi(_construction_time(building_id) * 1000.0),
		roundi(upgrade_time_for_level(building_id, 2) * 1000.0),
		roundi(upgrade_time_for_level(building_id, 3) * 1000.0),
	]

## Сумма перехода A -> B как в оригинале (C.java:2179): первый шаг полностью,
## каждый следующий 3*x/4 целочисленно вниз.
static func _transition_sum(values: Array, from_level: int, to_level: int) -> int:
	var total: int = 0
	var first: bool = true
	for level: int in range(from_level + 1, to_level + 1):
		var index: int = level - 1
		var value: int = int(values[index]) if index >= 0 and index < values.size() else 0
		if first:
			total += value
			first = false
		else:
			total += floori(3.0 * float(value) / 4.0)
	return total

## Цена постройки сразу на уровне L (1..3) по формуле оригинала.
static func direct_build_cost(building_id: int, level: int) -> int:
	level = clampi(level, 1, 3)
	if level <= 1:
		return prototype_cost(building_id)
	var override: Variant = profile(building_id).get("direct_build_costs", [])
	if override is Array and (override as Array).size() >= level - 1:
		return int((override as Array)[level - 2])
	return _transition_sum(_level_costs(building_id), 0, level)

## Вложено в здание уровня L без скидок: цена УР.1 + все шаги улучшений до L.
## Для зданий, созданных без оплаты (восстановление, сцена, тесты).
static func invested_cost_for_level(building_id: int, level: int) -> int:
	level = clampi(level, 1, 3)
	var total: int = prototype_cost(building_id)
	var costs: Array = _upgrade_costs(building_id)
	for index: int in range(level - 1):
		if index < costs.size():
			total += int(costs[index])
	return total

## Время постройки сразу на уровне L (1..3) в секундах по формуле оригинала.
static func direct_build_time(building_id: int, level: int) -> float:
	level = clampi(level, 1, 3)
	if level <= 1:
		return _construction_time(building_id)
	var override: Variant = profile(building_id).get("direct_build_times", [])
	if override is Array and (override as Array).size() >= level - 1:
		return float((override as Array)[level - 2])
	return float(_transition_sum(_level_times_ms(building_id), 0, level)) / 1000.0

## Прыжок существующего здания с A на B по формуле оригинала.
static func jump_upgrade_cost(building_id: int, from_level: int, to_level: int) -> int:
	from_level = clampi(from_level, 1, 3)
	to_level = clampi(to_level, 1, 3)
	if to_level <= from_level:
		return 0
	var jump_override: Variant = profile(building_id).get("jump_upgrade_costs", {})
	if jump_override is Dictionary:
		var key: String = "%d>%d" % [from_level, to_level]
		if (jump_override as Dictionary).has(key):
			return int((jump_override as Dictionary)[key])
	return _transition_sum(_level_costs(building_id), from_level, to_level)

## Время прыжка существующего здания A -> B в секундах по формуле оригинала.
static func jump_upgrade_time(building_id: int, from_level: int, to_level: int) -> float:
	from_level = clampi(from_level, 1, 3)
	to_level = clampi(to_level, 1, 3)
	if to_level <= from_level:
		return 0.0
	return float(_transition_sum(_level_times_ms(building_id), from_level, to_level)) / 1000.0
