class_name GrayboxBase
extends Node2D

signal health_changed(current_health: float, maximum_health: float)
signal state_changed(state: String)
signal destroyed

const VISUAL_NAME := "BaseVisual"
## Ширина старого арта базы в игре (1020 px * 0.25) — по ней пересчитываем размер вытоптанного пятна под новый вид.
const OLD_ART_WIDTH_PX := 255.0
## Сдвиг вида базы относительно узла: по центру пятна земли по x и немного ниже.
const VISUAL_OFFSET := Vector2(3.0, 10.0)
## Разброс точек атаки жуков перед базой (слотов по x и шаг между ними, px).
const ATTACK_SLOTS := 5
const ATTACK_SLOT_STEP := 34.0

@export var building_id: int = 155
@export var max_health: float = 750.0
@export var defense: float = 25.0
@export var temporary_balance_status: String = "SCREENSHOT_CONFIRMED"
## Где над основанием базы висит ключ ремонта (локальные координаты).
@export var repair_fx_offset := Vector2(0.0, -80.0)

var profile: Dictionary = {}
var health: float = 0.0
var building_state: String = GrayboxBuildingState.BUILT
var shield_points: float = 0.0
## Бонус защиты от исследования «Вооружение» (не накапливается, задаётся сверху).
var research_armor_bonus: float = 0.0
var invulnerability_until: float = 0.0
## Вид базы (основание + модуль). Если арта нет, в сцене остаётся только тень ContactShadow.
var base_visual: BaseVisual
## Щит здания (действие «Щит»); не путать с shield_points — это «Суперщит» (действие 7).
var building_shield: BuildingShield
var shield_dome: ShieldDome

## Ширина и сдвиг вытоптанного пятна под базой, px.
@export var ground_decal_width_px: float = 375.0
@export var ground_decal_offset := Vector2(6.0, 48.0)

func _ready() -> void:
	_setup_base_visual()
	var decal_scale: float = 1.0
	if _visual_active():
		decal_scale = base_visual.game_width_px / OLD_ART_WIDTH_PX
	var decal: GroundDecal = GroundDecal.new()
	decal.width_px = ground_decal_width_px * decal_scale
	decal.position = ground_decal_offset * decal_scale
	add_child(decal)
	move_child(decal, 0)
	add_to_group("graybox_base")
	_setup_shield()
	profile = GameBalance.BUILDINGS.get(building_id, GameBalance.BUILDINGS[155])
	health = max_health
	_set_state(GrayboxBuildingState.ACTIVE)
	health_changed.emit(health, max_health)

func _setup_shield() -> void:
	building_shield = BuildingShield.new()
	shield_dome = ShieldDome.new()
	shield_dome.name = "ShieldDome"
	var width_px: float = 138.0
	if is_instance_valid(base_visual):
		width_px = base_visual.game_width_px
	shield_dome.setup(VISUAL_OFFSET, width_px, building_shield, "base")
	shield_dome.z_index = 5
	add_child(shield_dome)

## Есть ли живая энергостанция, питающая щит (станция на первой стройке ещё не питает).
func _is_energy_powered() -> bool:
	if not is_inside_tree():
		return false
	for node: Node in get_tree().get_nodes_in_group("energy_station"):
		if node.has_method("is_powering") and bool(node.call("is_powering")):
			return true
	return false

func _visual_active() -> bool:
	return is_instance_valid(base_visual) and base_visual.available

func _setup_base_visual() -> void:
	if not BaseVisual.assets_available():
		return
	var v := BaseVisual.new()
	v.name = VISUAL_NAME
	v.z_index = 4 # выше пятен земли (1) и тумбы солдат (3), ниже башен (5)
	v.position = VISUAL_OFFSET
	add_child(v)
	if not v.available:
		remove_child(v)
		v.queue_free()
		return
	base_visual = v
	health_changed.connect(v.set_health)
	var old_shadow := get_node_or_null("ContactShadow") as CanvasItem
	if old_shadow != null:
		old_shadow.visible = false
	repair_fx_offset = base_visual.repair_offset()

## Точка перед базой (локальные координаты), куда подходят жуки, чтобы атаковать с лицевой стороны.
var attack_front_local: Vector2 = Vector2.ZERO
var attack_front_set: bool = false

func set_attack_front(local_point: Vector2) -> void:
	attack_front_local = local_point
	attack_front_set = true

## Глобальная точка атаки для жука: общий фронт перед базой плюс свой слот по x, чтобы жуки не стояли в одной точке.
func attack_aim_global(bug_id: int) -> Vector2:
	if not attack_front_set:
		return global_position
	var slot: int = absi(bug_id) % ATTACK_SLOTS - ATTACK_SLOTS / 2
	return to_global(attack_front_local + Vector2(float(slot) * ATTACK_SLOT_STEP, 0.0))

## Видимый контур базы в локальных координатах (арт без прозрачных полей): по нему ближники встают к краю.
var attack_edge_rect_local: Rect2 = Rect2()
var attack_edge_set: bool = false

func set_attack_edge_rect(local_rect: Rect2) -> void:
	attack_edge_rect_local = local_rect
	attack_edge_set = true

## Выпуклый контур видимого арта (купол + основание) в локальных координатах. Прямоугольник attack_edge_rect_local
## имеет пустые углы (купол сверху узкий), и жуки сверху останавливались далеко от базы; если контур задан, считаем по нему.
var attack_edge_polygon_local: PackedVector2Array = PackedVector2Array()

func set_attack_edge_polygon(local_polygon: PackedVector2Array) -> void:
	attack_edge_polygon_local = local_polygon

## Ромб площадки (земли под базой) в локальных координатах: ближники меряют дистанцию удара до него, а не до купола арта.
## Если не задан, attack_footprint_* считают по видимому контуру арта.
var attack_footprint_polygon_local: PackedVector2Array = PackedVector2Array()

func set_attack_footprint_polygon(local_polygon: PackedVector2Array) -> void:
	attack_footprint_polygon_local = local_polygon

func has_attack_footprint() -> bool:
	return attack_footprint_polygon_local.size() >= 3

## Точка внутри выпуклого контура: по всем рёбрам одна и та же сторона (нулевые рёбра не в счёт).
## Geometry2D.is_point_in_polygon считает пересечения луча и на луче через вершину даёт ложное «внутри» (035).
func _is_inside_convex(point: Vector2, polygon: PackedVector2Array) -> bool:
	var side: float = 0.0
	var count: int = polygon.size()
	for index: int in count:
		var from: Vector2 = polygon[index]
		var cross: float = (polygon[(index + 1) % count] - from).cross(point - from)
		if is_zero_approx(cross):
			continue
		if side != 0.0 and signf(cross) != side:
			return false
		side = signf(cross)
	return side != 0.0

## Ближайшая точка выпуклого контура (локальные координаты): внутри — сама точка, иначе ближайшая точка отрезков.
## Без контура (меньше 3 точек) — зажим в прямоугольник.
func _convex_nearest_local(local_point: Vector2, polygon: PackedVector2Array, fallback_rect: Rect2) -> Vector2:
	if polygon.size() >= 3:
		if _is_inside_convex(local_point, polygon):
			return local_point
		var best: Vector2 = polygon[0]
		var best_distance: float = INF
		var count: int = polygon.size()
		for index: int in count:
			var candidate: Vector2 = Geometry2D.get_closest_point_to_segment(local_point, polygon[index], polygon[(index + 1) % count])
			var distance: float = local_point.distance_squared_to(candidate)
			if distance < best_distance:
				best_distance = distance
				best = candidate
		return best
	return Vector2(
		clampf(local_point.x, fallback_rect.position.x, fallback_rect.end.x),
		clampf(local_point.y, fallback_rect.position.y, fallback_rect.end.y)
	)

## Ближайшая точка видимого края (локальные координаты): по контуру, если он задан, иначе по прямоугольнику.
func _attack_edge_nearest_local(local_point: Vector2) -> Vector2:
	return _convex_nearest_local(local_point, attack_edge_polygon_local, attack_edge_rect_local)

## Ближайшая точка ромба площадки (локальные координаты); без ромба — видимый край арта.
func _attack_footprint_nearest_local(local_point: Vector2) -> Vector2:
	if not has_attack_footprint():
		return _attack_edge_nearest_local(local_point)
	return _convex_nearest_local(local_point, attack_footprint_polygon_local, attack_edge_rect_local)

## Ближайшая точка видимого края базы к позиции жука (глобальные координаты).
func attack_edge_point_global(from_global: Vector2) -> Vector2:
	if not attack_edge_set:
		return to_global(attack_front_local) if attack_front_set else global_position
	return to_global(_attack_edge_nearest_local(to_local(from_global)))

## Расстояние от точки до видимого края базы в глобальных пикселях (0 внутри контура).
func attack_edge_distance_global(point_global: Vector2) -> float:
	if not attack_edge_set:
		return point_global.distance_to(to_global(attack_front_local)) if attack_front_set else point_global.distance_to(global_position)
	var local_point: Vector2 = to_local(point_global)
	return to_global(local_point).distance_to(to_global(_attack_edge_nearest_local(local_point)))

## Ближайшая точка ромба площадки к позиции жука (глобальные координаты). Без ромба — край арта.
func attack_footprint_point_global(from_global: Vector2) -> Vector2:
	if not has_attack_footprint():
		return attack_edge_point_global(from_global)
	return to_global(_attack_footprint_nearest_local(to_local(from_global)))

## Расстояние от точки до ромба площадки в глобальных пикселях (0 внутри ромба). Без ромба — до края арта.
func attack_footprint_distance_global(point_global: Vector2) -> float:
	if not has_attack_footprint():
		return attack_edge_distance_global(point_global)
	var local_point: Vector2 = to_local(point_global)
	return to_global(local_point).distance_to(to_global(_attack_footprint_nearest_local(local_point)))

func take_damage(amount: float) -> void:
	if amount <= 0.0 or health <= 0.0:
		return
	if Time.get_ticks_msec() / 1000.0 < invulnerability_until:
		return
	var mitigated_damage: float = CombatMath.percent_armor(amount, defense + research_armor_bonus)
	if building_shield != null and building_shield.is_installed():
		mitigated_damage = building_shield.absorb(mitigated_damage, _is_energy_powered())
		if mitigated_damage <= 0.0:
			return
	if shield_points > 0.0:
		var absorbed: float = minf(shield_points, mitigated_damage)
		shield_points -= absorbed
		mitigated_damage -= absorbed
	if mitigated_damage <= 0.0:
		return
	health = maxf(health - mitigated_damage, 0.0)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		if _visual_active():
			base_visual.set_health(0.0, max_health)
			base_visual.destroy()
		_set_state(GrayboxBuildingState.DESTROYED)
		destroyed.emit()
	else:
		if _visual_active():
			base_visual.set_health(health, max_health)
			base_visual.on_hit()
		_set_state(GrayboxBuildingState.DAMAGED)

func set_shield(amount: float) -> void:
	shield_points = maxf(amount, 0.0)

func set_invulnerable(duration: float) -> void:
	invulnerability_until = Time.get_ticks_msec() / 1000.0 + maxf(duration, 0.0)

func get_invulnerability_remaining() -> float:
	return maxf(invulnerability_until - Time.get_ticks_msec() / 1000.0, 0.0)

func repair_by(amount: float) -> void:
	if amount <= 0.0 or health <= 0.0:
		return
	health = minf(health + amount, max_health)
	RepairFx.pulse(self, repair_fx_offset)
	if health >= max_health:
		_set_state(GrayboxBuildingState.ACTIVE)
	health_changed.emit(health, max_health)
	if _visual_active():
		base_visual.set_health(health, max_health)

func repair_full() -> void:
	if health <= 0.0:
		return
	repair_by(max_health - health)

func _set_state(next_state: String) -> void:
	if building_state == next_state:
		return
	building_state = next_state
	state_changed.emit(building_state)


# ---------------------------------------------------------------- вид: уровень, посадка, модернизация

## Уровень базы -> арт основания (1..3, четвёртый уровень остаётся с артом третьего).
func set_visual_level(base_level: int) -> void:
	if _visual_active():
		base_visual.set_level(base_level)

## Новая игра: модуль скрыт до посадки.
func visual_hold_module() -> void:
	if _visual_active():
		base_visual.hold_module()

func visual_play_landing() -> void:
	if _visual_active():
		base_visual.play_landing()

## Загрузка сохранения: модуль уже стоит на базе.
func visual_set_landed() -> void:
	if _visual_active():
		base_visual.set_landed()

func visual_begin_upgrade() -> void:
	if _visual_active():
		base_visual.begin_upgrade()

func visual_upgrade_progress(p: float, duration: float, grow: float) -> void:
	if _visual_active():
		base_visual.set_upgrade_progress(p, duration, grow)

func visual_end_upgrade() -> void:
	if _visual_active():
		base_visual.end_upgrade()

## Дебаг: красные индикаторы в режиме «атакуют».
func visual_set_attacked(value: bool) -> void:
	if _visual_active():
		base_visual.debug_attacked = value

func visual_is_dying() -> bool:
	return _visual_active() and base_visual.is_dying()
