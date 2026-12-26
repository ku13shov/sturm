class_name GameBalance
extends RefCounted

const ORIGINAL_CONFIRMED: String = "ORIGINAL_CONFIRMED"
const ORIGINAL_INFERRED: String = "ORIGINAL_INFERRED"
const TEMPORARY_BALANCE: String = "TEMPORARY_BALANCE"

const GRAYBOX: Dictionary = {
	"status": TEMPORARY_BALANCE,
	"starting_credits": 2500,
	"tower_cost": 100,
	"wave_spawn_interval": 0.4,
	"inter_wave_delay": 2.5
}

const ENEMIES: Dictionary = {
	70: {"name": "basic_bug", "status": ORIGINAL_CONFIRMED, "scene": "res://scenes/units/basic_bug_2d.tscn"},
	71: {"name": "heavy_bug", "status": ORIGINAL_CONFIRMED},
	72: {"name": "eye_shooter", "status": ORIGINAL_CONFIRMED},
	73: {"name": "acid_ram", "status": ORIGINAL_CONFIRMED},
	74: {"name": "flying_shooter", "status": ORIGINAL_CONFIRMED},
	75: {"name": "queen", "status": ORIGINAL_CONFIRMED},
	76: {"name": "venom_bug", "status": ORIGINAL_CONFIRMED},
	77: {"name": "hidden_bug", "status": ORIGINAL_CONFIRMED},
	78: {"name": "sand_worm", "status": ORIGINAL_CONFIRMED}
}

const ENEMY_PROFILES: Dictionary = {
	70: {"name": "basic_bug", "row": 0, "sprite_index": 75, "max_health": 5, "melee_damage": 3, "ranged_damage": 0, "range_cells": 1, "speed_px_s": 50, "attack_interval_ms": 700, "projectile_speed": 2400, "projectile_type": 5, "reward": 13, "energy_resistance": 25, "fire_resistance": 0, "bullet_resistance": 50, "flying": false, "ai_field14": 0, "level_hp_step": 3, "level_damage_step": 1, "tint": Color(1, 1, 1), "visual_scale": 1.0, "projectile_color": Color(1, 1, 1), "shot_style": "bolt", "status": ORIGINAL_CONFIRMED},
	71: {"name": "heavy_bug", "row": 1, "sprite_index": 74, "max_health": 25, "melee_damage": 6, "ranged_damage": 0, "range_cells": 1, "speed_px_s": 40, "attack_interval_ms": 900, "projectile_speed": 3500, "projectile_type": 5, "reward": 25, "energy_resistance": 0, "fire_resistance": 25, "bullet_resistance": 50, "flying": false, "ai_field14": 0, "level_hp_step": 3, "level_damage_step": 1, "tint": Color(1.0, 0.62, 0.55), "visual_scale": 1.3, "projectile_color": Color(1, 1, 1), "shot_style": "bolt", "status": ORIGINAL_CONFIRMED},
	72: {"name": "eye_shooter", "row": 2, "sprite_index": 72, "max_health": 45, "melee_damage": 0, "ranged_damage": 8, "range_cells": 2, "speed_px_s": 60, "attack_interval_ms": 1200, "projectile_speed": 8600, "projectile_type": 1, "reward": 35, "energy_resistance": 25, "fire_resistance": 50, "bullet_resistance": 0, "flying": false, "ai_field14": 10, "level_hp_step": 3, "level_damage_step": 1, "tint": Color(1.0, 0.95, 0.5), "visual_scale": 0.9, "projectile_color": Color(1.0, 0.15, 0.1), "shot_style": "beam", "status": ORIGINAL_CONFIRMED},
	73: {"name": "acid_ram", "row": 3, "sprite_index": 77, "max_health": 80, "melee_damage": 12, "ranged_damage": 12, "range_cells": "random_1_or_2", "speed_px_s": 40, "attack_interval_ms": 1300, "projectile_speed": 1900, "projectile_type": 7, "reward": 55, "energy_resistance": 50, "fire_resistance": 25, "bullet_resistance": 0, "flying": false, "ai_field14": 20, "level_hp_step": 3, "level_damage_step": 1, "tint": Color(0.65, 1.0, 0.5), "visual_scale": 1.2, "projectile_color": Color(0.5, 1.0, 0.3), "shot_style": "bolt", "status": ORIGINAL_CONFIRMED},
	74: {"name": "flying_shooter", "row": 4, "sprite_index": 73, "max_health": 120, "melee_damage": 0, "ranged_damage": 10, "range_cells": 2, "speed_px_s": 60, "attack_interval_ms": 1500, "projectile_speed": 2700, "projectile_type": 8, "reward": 45, "energy_resistance": 0, "fire_resistance": 50, "bullet_resistance": 25, "flying": true, "ai_field14": 0, "level_hp_step": 3, "level_damage_step": 1, "tint": Color(1, 1, 1), "visual_scale": 1.0, "projectile_color": Color(1, 1, 1), "shot_style": "bolt", "status": ORIGINAL_CONFIRMED},
	75: {"name": "queen", "row": 5, "sprite_index": 76, "max_health": 125, "melee_damage": 15, "ranged_damage": 0, "range_cells": 1, "speed_px_s": 50, "attack_interval_ms": 1200, "projectile_speed": 2600, "projectile_type": 5, "reward": 65, "energy_resistance": 25, "fire_resistance": 0, "bullet_resistance": 50, "flying": false, "ai_field14": 20, "level_hp_step": 3, "level_damage_step": 1, "tint": Color(1, 1, 1), "visual_scale": 1.0, "projectile_color": Color(1, 1, 1), "shot_style": "bolt", "status": ORIGINAL_CONFIRMED},
	76: {"name": "venom_bug", "row": 6, "sprite_index": 71, "max_health": 150, "melee_damage": 0, "ranged_damage": 25, "range_cells": 2, "speed_px_s": 60, "attack_interval_ms": 1000, "projectile_speed": 2400, "projectile_type": 2, "reward": 65, "energy_resistance": 0, "fire_resistance": 50, "bullet_resistance": 25, "flying": true, "ai_field14": 10, "level_hp_step": 3, "level_damage_step": 1, "tint": Color(1, 1, 1), "visual_scale": 1.0, "projectile_color": Color(1, 1, 1), "shot_style": "bolt", "status": ORIGINAL_CONFIRMED},
	77: {"name": "hidden_bug", "row": 7, "sprite_index": 70, "max_health": 200, "melee_damage": 25, "ranged_damage": 0, "range_cells": 1, "speed_px_s": 50, "attack_interval_ms": 1300, "projectile_speed": 2600, "projectile_type": 5, "reward": 95, "energy_resistance": 50, "fire_resistance": 0, "bullet_resistance": 25, "flying": false, "ai_field14": 20, "hidden": true, "level_hp_step": 3, "level_damage_step": 1, "tint": Color(1, 1, 1), "visual_scale": 1.0, "projectile_color": Color(1, 1, 1), "shot_style": "bolt", "status": ORIGINAL_CONFIRMED},
	78: {"name": "sand_worm", "row": 8, "sprite_index": 78, "max_health": 250, "melee_damage": 30, "ranged_damage": 0, "range_cells": 1, "speed_px_s": 80, "attack_interval_ms": 1200, "projectile_speed": 2300, "projectile_type": 5, "reward": 125, "energy_resistance": 25, "fire_resistance": 50, "bullet_resistance": 0, "flying": false, "ai_field14": 0, "underground": true, "level_hp_step": 3, "level_damage_step": 1, "tint": Color(1, 1, 1), "visual_scale": 1.0, "projectile_color": Color(1, 1, 1), "shot_style": "bolt", "status": ORIGINAL_CONFIRMED}
}

const SCREENSHOT_CONFIRMED_UI: Dictionary = {
	"central_base_level_1": {"display_name": "Центральная база", "hp": 750, "defense": 25, "status": ORIGINAL_CONFIRMED},
	"laser_tower_level_1": {"display_name": "Лазерная башня", "cost": 600, "hp": 125, "defense": 10, "attack": 6, "radius": 3, "status": ORIGINAL_CONFIRMED},
	# 76 на скриншоте панели — текущее ХП повреждённых солдат; максимум ур.2 по mA = 100.
	"soldiers_display": {"display_name": "Солдаты", "hp": 100, "defense": 10, "attack": 4, "radius": 2, "status": ORIGINAL_CONFIRMED}
}

const BUILDING_REGISTRY: Script = preload("res://data/building_registry.gd")
const BUILDINGS: Dictionary = BUILDING_REGISTRY.BUILDINGS

## Время монтажа щита, с. Отклонение от оригинала (там 5 с), docs/original/shield.md.
const SHIELD_MOUNT_SEC: float = 8.0

## Выстрел жука (027d): высоты в единицах карты, умножаются на map_scale() при переводе в глобальные px.
## eye_lift — подъём вылета над ногами жука; base/tower_hit_lift — подъём точки попадания над точкой прицела.
const BUG_SHOT_EYE_LIFT: float = 14.0
const BUG_SHOT_BASE_HIT_LIFT_DEFAULT: float = 60.0
const BUG_SHOT_TOWER_HIT_LIFT_DEFAULT: float = 24.0
static var bug_shot_base_hit_lift: float = 60.0
static var bug_shot_tower_hit_lift: float = 24.0

## ИИ жуков (028-lite). "classic": прежнее поведение (цель из _target_for_bug). "original_lite": состояния
## WALK / APPROACH / FIGHT из scripts/bug_ai_lite.gd. Откат на старое поведение: поставить "classic".
const BUG_AI_MODE_CLASSIC: String = "classic"
const BUG_AI_MODE_LITE: String = "original_lite"
## static var (а не const), чтобы tools/bug_sim.gd мог сравнить classic и original_lite на одном сиде.
## Откат на старое поведение: поставить "classic". По умолчанию "original_lite".
static var BUG_AI_MODE: String = "original_lite"
## true: база выбирается первой, если она в окне 7x7 вокруг жука. В оригинале приоритета нет (false).
const BASE_PRIORITY_IN_WINDOW: bool = false
## true: print по переходам состояний жука.
const BUG_AI_DEBUG_LOG: bool = false
## 031b: группы жуков 1-3 с лидером и лимит одновременно живых (C.java R()/B()).
## Действуют только при BUG_AI_MODE == original_lite; classic не тронут.
## Следование за лидером в группе (031b). Выключено по просьбе пользователя: каждый жук идёт сам.
static var BUG_GROUP_FOLLOW_ENABLED: bool = false
const BUG_GROUP_MAX_SIZE: int = 3
const BUG_MAX_ALIVE: int = 30

static func reset_bug_shot_heights() -> void:
	bug_shot_base_hit_lift = BUG_SHOT_BASE_HIT_LIFT_DEFAULT
	bug_shot_tower_hit_lift = BUG_SHOT_TOWER_HIT_LIFT_DEFAULT
