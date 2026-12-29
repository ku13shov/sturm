class_name GrayboxLaserTower
extends GrayboxTower
## Лазерная башня: логика от GrayboxTower (HP, ремонт, апгрейд, стрельба), вид рисует LaserTowerVisual.
## Если арта нет (assets_available == false), остаётся старый RetroSprite-вид из сцены.
## Доля HP -> кадры 100 / 60 / 25 %, выстрел -> луч из линзы, смерть -> осколки в родителе башни.

const VISUAL_NAME := "LaserVisual"
## Ширина тумбы в игре. Башня занимает 1x1 клетку, как солдаты (платформа солдат 77–96 px при ромбе клетки 96x48).
const BUILDING_WIDTH_PX := 88.0
## Смещение вида башни вниз от центра клетки, px (основание тумбы ближе к нижней части клетки).
const VISUAL_DROP_PX := 30.0
## Положение центра пятна земли: нижний край пятна совпадает с нижним краем клетки.
const DECAL_DROP_PX := 25.0
## Смещение площадки стройки и модернизации вниз от центра клетки, px.
const SITE_DROP_PX := 15.0
## Высота ключа ремонта относительно высоты здания над основанием.
const REPAIR_FX_HEIGHT_K := 0.8
## За сколько секунд до выстрела башня начинает заряжаться (если есть цель).
const CHARGE_LEAD_S := 0.35
const SCAN_INTERVAL_S := 0.12
const POWER_SCAN_INTERVAL_S := 0.25

var laser_visual: LaserTowerVisual
var _has_target := false
var _scan_t := 0.0
## Есть ли питание от энергостанции. Без неё башня не ищет цели и не стреляет.
var powered := true
var _power_scan_t := 0.0


func _ready() -> void:
	super._ready()
	_apply_profile_level_stats(false)
	_setup_laser_visual()
	_add_laser_decal()
	_refresh_power()


## Характеристики по уровню из профиля: ОЖ и атака заданы массивами, защита/радиус постоянны.
## gain_health = true при модернизации: разница ОЖ добавляется к текущему здоровью.
func _apply_profile_level_stats(gain_health: bool) -> void:
	var level: int = clampi(upgrade_level + 1, 1, 3)
	var healths: Variant = profile.get("level_health", [])
	if healths is Array and (healths as Array).size() >= level:
		var target_max: float = float((healths as Array)[level - 1])
		if target_max > 0.0 and not is_equal_approx(target_max, max_health):
			if gain_health:
				health += maxf(target_max - max_health, 0.0)
			max_health = target_max
			health = clampf(health, 0.0, max_health)
			health_changed.emit(health, max_health)
	var attacks: Variant = profile.get("level_attack", [])
	if attacks is Array and (attacks as Array).size() >= level:
		damage = float((attacks as Array)[level - 1])
	radius_value = float(profile.get("radius", radius_value))
	defense_value = float(profile.get("defense", defense_value))


## Пока в группе энергостанций нет живой построенной станции, башня отключена.
func _refresh_power() -> void:
	var on := false
	for node: Node in get_tree().get_nodes_in_group(GrayboxEnergyStation.POWER_GROUP):
		var station := node as GrayboxEnergyStation
		if station != null and station.is_powering():
			on = true
			break
	if on == powered:
		return
	powered = on
	# 031a-fix: обесточенная башня не даёт опасности в карте V() — пересчитываем её при смене питания.
	_invalidate_bug_danger_map()
	if _visual_active():
		laser_visual.set_powered(on)
		if not on:
			laser_visual.set_charge_hint(0.0)


func _invalidate_bug_danger_map() -> void:
	var node: Node = get_parent()
	while node != null:
		if node.has_method("_invalidate_bug_danger_map"):
			node.call("_invalidate_bug_danger_map")
			return
		node = node.get_parent()

func _find_target() -> GrayboxBug:
	if not powered:
		return null
	return super._find_target()


func _visual_active() -> bool:
	return is_instance_valid(laser_visual) and laser_visual.available


func _setup_laser_visual() -> void:
	var level: int = upgrade_level + 1
	if not LaserTowerVisual.assets_available(level):
		return
	var v := LaserTowerVisual.new()
	v.name = VISUAL_NAME
	v.z_index = 1
	v.position = Vector2(0.0, VISUAL_DROP_PX)
	v.game_width_px = BUILDING_WIDTH_PX
	v.set_level(level)
	add_child(v)
	if not v.available:
		remove_child(v)
		v.queue_free()
		return
	laser_visual = v
	laser_visual.set_health(health, max_health)
	health_changed.connect(laser_visual.set_health)
	for old_name: String in ["BaseSprite", "TurretSprite"]:
		var old := get_node_or_null(old_name) as CanvasItem
		if old != null:
			old.visible = false
	shot_line.visible = false
	repair_fx_offset = Vector2(0.0, VISUAL_DROP_PX - laser_visual.top_offset_px() * REPAIR_FX_HEIGHT_K)


## Тёмное пятно земли под тумбой, как у энергостанции. Стройка сама вызывает ground_decal.appear().
func _add_laser_decal() -> void:
	if is_instance_valid(ground_decal):
		return
	var building_width: float = BUILDING_WIDTH_PX
	if _visual_active():
		building_width = laser_visual.game_width_px
	ground_decal = GroundDecal.new()
	ground_decal.width_px = building_width * GROUND_DECAL_WIDTH_OF_CELL
	ground_decal.position = Vector2(0.0, DECAL_DROP_PX)
	ground_decal.z_index = -4
	add_child(ground_decal)
	move_child(ground_decal, 0)


func _process(delta: float) -> void:
	PerfSection.begin("башни")
	_power_scan_t -= delta
	if _power_scan_t <= 0.0:
		_power_scan_t = POWER_SCAN_INTERVAL_S
		_refresh_power()
	PerfSection.end()
	var cooldown_before: float = cooldown
	super._process(delta)
	if not _visual_active():
		return
	PerfSection.begin("башни")
	# Выстрел случился в этом кадре: база выставила cooldown = fire_interval и показала ShotLine.
	if cooldown > cooldown_before and shot_line.points.size() >= 2:
		laser_visual.play_shot(to_global(shot_line.points[1]))
	shot_line.visible = false
	# Заряд перед выстрелом: смотрим на цель только в последние CHARGE_LEAD_S до выстрела, не каждый кадр.
	_scan_t -= delta
	if _scan_t <= 0.0:
		_scan_t = SCAN_INTERVAL_S
		_has_target = combat_enabled and cooldown <= CHARGE_LEAD_S and is_instance_valid(_find_target())
	var hint := 0.0
	if _has_target and cooldown <= CHARGE_LEAD_S:
		hint = clampf(1.0 - cooldown / CHARGE_LEAD_S, 0.0, 1.0)
	laser_visual.set_charge_hint(hint)
	PerfSection.end()


## Базовый _set_state красит всю башню (красный при повреждении, голубой при апгрейде): для нового вида это не нужно.
func _set_state(next_state: String) -> void:
	super._set_state(next_state)
	if _visual_active():
		modulate = Color.WHITE


func take_damage(amount: float) -> void:
	if amount <= 0.0 or health <= 0.0:
		return
	var health_before: float = health
	super.take_damage(amount)
	if health >= health_before or not _visual_active():
		return
	if health <= 0.0 and is_instance_valid(get_parent()):
		# Визуал переезжает в родителя башни и рассыпается на осколки; саму башню удаляет базовый класс.
		laser_visual.detach_and_destroy(get_parent())
	else:
		laser_visual.on_hit()


func repair_by(amount: float) -> void:
	var before: float = health
	super.repair_by(amount)
	if health > before and _visual_active():
		laser_visual.on_repair()


## Уровень модернизации 0..2 -> вид 1..3. Стройка вызывает upgrade() в начале финала, пока здание скрыто.
func upgrade(animate_visual: bool = true) -> bool:
	var ok: bool = super.upgrade(animate_visual)
	if ok:
		_apply_profile_level_stats(true)
		if _visual_active():
			laser_visual.set_level(upgrade_level + 1)
			upgrade_accent.visible = false
			repair_fx_offset = Vector2(0.0, VISUAL_DROP_PX - laser_visual.top_offset_px() * REPAIR_FX_HEIGHT_K)
	return ok
