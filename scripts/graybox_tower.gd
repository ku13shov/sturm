class_name GrayboxTower
extends Node2D

signal health_changed(current_health: float, maximum_health: float)
signal state_changed(state: String)
signal destroyed

@export var building_id: int = 153
@export var max_health: float = 300.0
@export var upgrade_cost: int = 150
@export var upgrade_level: int = 0
@export var max_upgrade_level: int = 2
@export var attack_range: float = 260.0
@export var damage: float = 8.0
@export_enum("bullet", "energy", "fire") var damage_channel: String = "energy"
@export var fire_interval: float = 0.75
@export var combat_enabled: bool = true
@export var use_new_soldier_visual: bool = false
@export var use_legacy_tracer: bool = false
@export var temporary_balance_status: String = "TEMPORARY_BALANCE"
## Где над основанием башни висит ключ ремонта (локальные координаты). Для башни выше/ниже поменять в инспекторе.
@export var repair_fx_offset := Vector2(0.0, -64.0)

var profile: Dictionary = {}
var upgrade_costs: Array[int] = []
## Сколько денег реально вложено в здание: постройка + оплаченные модернизации (со скидками).
var invested_cost: int = 0
var defense_value: float = 0.0
var radius_value: float = 0.0
var health: float = 0.0
var building_state: String = GrayboxBuildingState.BUILT
var cooldown: float = 0.0
var shot_timer: float = 0.0
## Бонусы исследований лежат отдельно от базовых характеристик и не накапливаются.
var research_radius_bonus: float = 0.0
var research_attack_bonus: float = 0.0
var research_armor_bonus: float = 0.0

## Щит здания (действие «Щит») и его купол.
var shield: BuildingShield
var shield_dome: ShieldDome

func set_research_bonus(radius: float, attack: float, armor: float) -> void:
	var radius_changed: bool = radius != research_radius_bonus
	research_radius_bonus = radius
	research_attack_bonus = attack
	research_armor_bonus = armor
	if radius_changed and range_visible:
		set_range_visible(true)

func attack_value() -> float:
	return damage + research_attack_bonus

func range_px() -> float:
	if research_radius_bonus <= 0.0:
		return attack_range
	return attack_range + BuildingRegistry.attack_range_for_radius(radius_value + research_radius_bonus) - BuildingRegistry.attack_range_for_radius(radius_value)

## Урон после процентной брони здания (защита + исследование «Вооружение»), как в оригинале.
func incoming_damage(amount: float) -> float:
	return CombatMath.percent_armor(amount, defense_value + research_armor_bonus)

const RANGE_FILL_COLOR: Color = Color(0.25, 0.85, 1.0, 0.2)
var range_visible: bool = false

@onready var shot_line: Line2D = $ShotLine
@onready var range_indicator: Polygon2D = $RangeIndicator
@onready var upgrade_accent: Polygon2D = $UpgradeAccent
@onready var new_soldier_visual: Node = get_node_or_null("SoldierVisual")
@onready var legacy_soldier_sprite: CanvasItem = get_node_or_null("SoldierSprite") as CanvasItem

## Тёмное вытоптанное пятно земли под башней солдат; появляется вместе со стройкой.
var ground_decal: GroundDecal
## Ширина пятна относительно ширины клетки башни.
const GROUND_DECAL_WIDTH_OF_CELL: float = 1.45

func _add_ground_decal() -> void:
	ground_decal = GroundDecal.new()
	var cell_width: float = 96.0
	if is_instance_valid(new_soldier_visual):
		var visual_width: Variant = new_soldier_visual.get("cell_diamond_width_px")
		if visual_width is float:
			cell_width = visual_width
	ground_decal.width_px = cell_width * GROUND_DECAL_WIDTH_OF_CELL
	ground_decal.position = Vector2(0.0, 4.0)
	ground_decal.z_index = -4
	add_child(ground_decal)
	move_child(ground_decal, 0)

func _ready() -> void:
	if use_new_soldier_visual:
		_add_ground_decal()
		_hide_legacy_runtime_sprites()
	if use_new_soldier_visual and is_instance_valid(legacy_soldier_sprite):
		legacy_soldier_sprite.visible = false
	if is_instance_valid(new_soldier_visual):
		new_soldier_visual.visible = use_new_soldier_visual
	if use_new_soldier_visual and not use_legacy_tracer:
		shot_line.visible = false
	if use_new_soldier_visual and is_instance_valid(new_soldier_visual):
		new_soldier_visual.call("set_target", global_position + Vector2.DOWN)
	profile = GameBalance.BUILDINGS.get(building_id, GameBalance.BUILDINGS[153])
	max_upgrade_level = int(profile.get("max_upgrade_level", max_upgrade_level))
	var configured_upgrade_costs: Variant = profile.get("upgrade_costs", [])
	if configured_upgrade_costs is Array:
		for cost_value: Variant in configured_upgrade_costs as Array:
			upgrade_costs.append(int(cost_value))
	if not upgrade_costs.is_empty():
		upgrade_cost = upgrade_costs[0]
	defense_value = float(profile.get("defense", 0.0))
	if profile.has("radius"):
		radius_value = float(profile["radius"])
		attack_range = BuildingRegistry.attack_range_for_radius(radius_value)
	else:
		radius_value = attack_range
	var circle_points: PackedVector2Array = PackedVector2Array()
	for index: int in range(32):
		var angle: float = TAU * float(index) / 32.0
		circle_points.append(Vector2(cos(angle), sin(angle)) * attack_range)
	range_indicator.polygon = circle_points
	range_indicator.visible = false
	health = max_health
	health_changed.connect(_forward_health_to_visual)
	_setup_shield()
	_set_state(GrayboxBuildingState.ACTIVE)
	health_changed.emit(health, max_health)

func _shield_building_width() -> float:
	match building_id:
		151:
			return 120.0
		157:
			return 88.0
		175:
			return 124.0
	if is_instance_valid(new_soldier_visual):
		var visual_width: Variant = new_soldier_visual.get("cell_diamond_width_px")
		if visual_width is float:
			return visual_width
	return 96.0

func _setup_shield() -> void:
	shield = BuildingShield.new()
	shield_dome = ShieldDome.new()
	shield_dome.name = "ShieldDome"
	var center: Vector2 = Vector2.ZERO
	var group: String = "tower"
	match building_id:
		151:
			# Энергостанция: центр купола на 4 px выше основания.
			center = Vector2(0.0, -4.0)
			group = "large"
		157:
			# Лазерная башня: её вид опущен на 30 px от центра клетки.
			center = Vector2(0.0, 30.0)
			group = "laser"
		175:
			group = "large"
	shield_dome.setup(center, _shield_building_width(), shield, group)
	shield_dome.z_index = 3
	add_child(shield_dome)

## Есть ли живая энергостанция, питающая щит (станция на первой стройке ещё не питает).
func _is_energy_powered() -> bool:
	if not is_inside_tree():
		return false
	for node: Node in get_tree().get_nodes_in_group("energy_station"):
		if node.has_method("is_powering") and bool(node.call("is_powering")):
			return true
	return false

## Радиус атаки виден только у выбранной башни: полупрозрачная заливка, пересчитанная по текущему attack_range.
func set_range_visible(shown: bool) -> void:
	range_visible = shown and combat_enabled
	range_indicator.visible = range_visible
	if not range_visible:
		return
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in range(64):
		var angle: float = TAU * float(index) / 64.0
		points.append(Vector2(cos(angle), sin(angle)) * range_px())
	range_indicator.polygon = points
	range_indicator.color = Color.WHITE
	range_indicator.modulate = RANGE_FILL_COLOR

func _forward_health_to_visual(current_health: float, maximum_health: float) -> void:
	if use_new_soldier_visual and is_instance_valid(new_soldier_visual) and new_soldier_visual.has_method("set_health"):
		new_soldier_visual.call("set_health", current_health, maximum_health)

func _hide_legacy_runtime_sprites() -> void:
	for child: Node in get_children():
		if child is Sprite2D and child.name.begins_with("Sprite2D"):
			(child as Sprite2D).visible = false

func _process(delta: float) -> void:
	PerfSection.begin("башни")
	if not combat_enabled:
		PerfSection.end()
		return
	# 036: цель ищем один раз за кадр (было два вызова _find_target() при готовом выстреле).
	var target: GrayboxBug = null
	var target_found: bool = false
	if use_new_soldier_visual and is_instance_valid(new_soldier_visual):
		target = _find_target()
		target_found = true
		new_soldier_visual.call("set_target", target.global_position if is_instance_valid(target) else global_position + Vector2.DOWN)
	cooldown = maxf(cooldown - delta, 0.0)
	shot_timer = maxf(shot_timer - delta, 0.0)
	if shot_timer <= 0.0:
		shot_line.visible = false
	if cooldown > 0.0:
		PerfSection.end()
		return
	if not target_found:
		target = _find_target()
	if not is_instance_valid(target):
		if use_new_soldier_visual and is_instance_valid(new_soldier_visual):
			new_soldier_visual.call("set_target", global_position + Vector2.DOWN)
		PerfSection.end()
		return
	if use_new_soldier_visual and is_instance_valid(new_soldier_visual):
		new_soldier_visual.call("set_target", target.global_position)
	PerfSection.begin("башни выстрел")
	target.take_typed_damage(attack_value(), damage_channel)
	cooldown = fire_interval
	shot_timer = 0.08
	if use_new_soldier_visual and not use_legacy_tracer and is_instance_valid(new_soldier_visual):
		new_soldier_visual.call("play_shot", target.global_position)
	if not use_new_soldier_visual or use_legacy_tracer:
		shot_line.points = PackedVector2Array([Vector2.ZERO, to_local(target.global_position)])
		shot_line.visible = true
	PerfSection.end()
	PerfSection.end()

func take_damage(amount: float) -> void:
	if amount <= 0.0 or health <= 0.0:
		return
	var damage: float = incoming_damage(amount)
	if shield != null and shield.is_installed():
		damage = shield.absorb(damage, _is_energy_powered())
		if damage <= 0.0:
			return
	health = maxf(health - damage, 0.0)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		_set_state(GrayboxBuildingState.DESTROYED)
		if use_new_soldier_visual and is_instance_valid(new_soldier_visual) and new_soldier_visual.has_method("spawn_death_fx") and is_instance_valid(get_parent()):
			new_soldier_visual.call("spawn_death_fx", get_parent())
		destroyed.emit()
		queue_free()
	else:
		_set_state(GrayboxBuildingState.DAMAGED)
		if use_new_soldier_visual and is_instance_valid(new_soldier_visual) and new_soldier_visual.has_method("on_hit"):
			new_soldier_visual.call("on_hit")

var _restoring := false

func restore_saved_state(saved_health: float, saved_upgrade_level: int) -> void:
	_restoring = true
	while upgrade_level < clampi(saved_upgrade_level, 0, max_upgrade_level):
		if not upgrade():
			break
	_restoring = false
	health = clampf(saved_health, 0.0, max_health)
	health_changed.emit(health, max_health)
	if health < max_health and health > 0.0:
		_set_state(GrayboxBuildingState.DAMAGED)

## Учесть оплаченные деньги (постройка, модернизация, прыжок) для возврата при продаже.
func add_investment(amount: int) -> void:
	if amount > 0:
		invested_cost += amount

func repair_by(amount: float) -> void:
	if amount <= 0.0 or health <= 0.0:
		return
	health = minf(health + amount, max_health)
	RepairFx.pulse(self, repair_fx_offset)
	if use_new_soldier_visual and is_instance_valid(new_soldier_visual) and new_soldier_visual.has_method("on_repair"):
		new_soldier_visual.call("on_repair")
	if health >= max_health:
		_set_state(GrayboxBuildingState.ACTIVE)
	health_changed.emit(health, max_health)

func repair_full() -> void:
	if health <= 0.0:
		return
	repair_by(max_health - health)

func _set_state(next_state: String) -> void:
	if building_state == next_state:
		return
	building_state = next_state
	state_changed.emit(building_state)
	if next_state == GrayboxBuildingState.DAMAGED:
		modulate = Color.WHITE if use_new_soldier_visual else Color(1.0, 0.55, 0.55, 1.0)
	elif next_state == GrayboxBuildingState.ACTIVE:
		modulate = Color.WHITE
	elif next_state == GrayboxBuildingState.UPGRADED:
		modulate = Color.WHITE if use_new_soldier_visual else Color(0.65, 0.9, 1.0, 1.0)

## animate_visual = false: вид нового уровня включается сразу, без собственной анимации появления
## (используется, когда смену скрывает площадка модернизации).
func upgrade(animate_visual: bool = true) -> bool:
	if health <= 0.0 or upgrade_level >= max_upgrade_level:
		return false
	upgrade_level += 1
	var health_bonus: float = float(profile.get("upgrade_health_bonus", 0.0))
	var defense_bonus: float = float(profile.get("upgrade_defense_bonus", 0.0))
	var attack_bonus: float = float(profile.get("upgrade_attack_bonus", 0.0))
	if health_bonus > 0.0:
		max_health += health_bonus
		health += health_bonus
	if defense_bonus > 0.0:
		defense_value += defense_bonus
	if attack_bonus > 0.0:
		damage += attack_bonus
	else:
		damage *= 1.5
	fire_interval *= 0.8
	if upgrade_level < upgrade_costs.size():
		upgrade_cost = upgrade_costs[upgrade_level]
	if range_visible:
		set_range_visible(true)
	upgrade_accent.visible = not use_new_soldier_visual
	_set_state(GrayboxBuildingState.UPGRADED)
	if use_new_soldier_visual and is_instance_valid(new_soldier_visual) and new_soldier_visual.has_method("set_upgrade_level"):
		new_soldier_visual.call("set_upgrade_level", upgrade_level, animate_visual and not _restoring)
	return true

func _find_target() -> GrayboxBug:
	PerfSection.begin("башни прицел")
	var best_target: GrayboxBug
	var best_distance: float = range_px()
	var parent_node: Node2D = get_parent() as Node2D
	var map_scale: float = maxf(absf(parent_node.global_scale.x), 0.01) if is_instance_valid(parent_node) else 1.0
	for candidate_node: Node in get_tree().get_nodes_in_group("graybox_enemies"):
		var candidate: GrayboxBug = candidate_node as GrayboxBug
		if not is_instance_valid(candidate):
			continue
		var distance: float = global_position.distance_to(candidate.global_position) / map_scale
		if distance <= best_distance:
			best_distance = distance
			best_target = candidate
	PerfSection.end()
	return best_target
