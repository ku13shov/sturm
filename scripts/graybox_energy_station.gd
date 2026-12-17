class_name GrayboxEnergyStation
extends GrayboxTower
## Энергостанция: логика от GrayboxTower (HP, ремонт, апгрейд, стройка), вид рисует PowerStationVisual.
## Если арта нет (assets_available == false), остаётся старый RetroSprite из сцены.
## Доля HP -> кадр корпуса (<=0.6 подбитое, <=0.25 разрушенное), смерть -> 20 осколков в родителе башни.

const VISUAL_NAME := "PowerVisual"
## Группа узлов энергостанций: лазерные башни ищут в ней питание (см. is_powering()).
const POWER_GROUP := "energy_station"
## Ширина основания в игре. Квадрат зазора 4x4 клетки = 128 px, 144 из конфига для footprint 2 выходило за него по бокам.
const BUILDING_WIDTH_PX := 120.0
## Высота ключа ремонта относительно высоты здания над основанием.
const REPAIR_FX_HEIGHT_K := 0.8

var power_visual: PowerStationVisual
## Первая стройка ещё идёт: станция пока не питает лазерные башни. Модернизация питание не отключает.
var first_build_pending := false


func _ready() -> void:
	super._ready()
	add_to_group(POWER_GROUP)
	_setup_power_visual()
	_add_energy_decal()


## Станция питает лазерные башни: построена, жива и не разрушена.
func is_powering() -> bool:
	return not first_build_pending and health > 0.0 and building_state != GrayboxBuildingState.DESTROYED and not is_queued_for_deletion()


## Тёмное пятно земли (assets/map/dark_earth_patch.webp). Стройка сама вызывает ground_decal.appear().
## Ширина: ширина здания (144 px для 2x2) * тот же коэффициент, что у башен солдат.
func _add_energy_decal() -> void:
	if is_instance_valid(ground_decal):
		return
	var building_width: float = 144.0
	var center := Vector2.ZERO
	if _visual_active():
		building_width = power_visual.game_width_px
		center = power_visual.offset_game_px
	ground_decal = GroundDecal.new()
	ground_decal.width_px = building_width * GROUND_DECAL_WIDTH_OF_CELL
	ground_decal.position = center + Vector2(0.0, 4.0)
	ground_decal.z_index = -4
	add_child(ground_decal)
	move_child(ground_decal, 0)


func _process(_delta: float) -> void:
	# Energy/economy role is confirmed; an attack consumer is not.
	# Do not invent income or combat semantics until the original runtime path is closed.
	return


func _visual_active() -> bool:
	return is_instance_valid(power_visual) and power_visual.available


func _setup_power_visual() -> void:
	var level: int = upgrade_level + 1
	if not PowerStationVisual.assets_available(level):
		return
	var v := PowerStationVisual.new()
	v.name = VISUAL_NAME
	v.z_index = 1 # как у RetroSprite
	v.use_site_config = false # ширина своя, общий конфиг для footprint 2 не трогаем
	v.game_width_px = BUILDING_WIDTH_PX
	v.offset_game_px = Vector2.ZERO
	v.set_level(level)
	add_child(v)
	if not v.available:
		remove_child(v)
		v.queue_free()
		return
	power_visual = v
	power_visual.set_health(health, max_health)
	health_changed.connect(power_visual.set_health)
	var retro := get_node_or_null("RetroSprite") as CanvasItem
	if retro != null:
		retro.visible = false
	repair_fx_offset = Vector2(0.0, -power_visual.top_offset_px() * REPAIR_FX_HEIGHT_K)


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
		power_visual.detach_and_destroy(get_parent())
	else:
		power_visual.on_hit()


func repair_by(amount: float) -> void:
	var before: float = health
	super.repair_by(amount)
	if health > before and _visual_active():
		power_visual.on_repair()


## Уровень модернизации 0..2 -> вид 1..3. Стройка вызывает upgrade() в начале финала, пока здание скрыто.
func upgrade(animate_visual: bool = true) -> bool:
	var ok: bool = super.upgrade(animate_visual)
	if ok and _visual_active():
		power_visual.set_level(upgrade_level + 1)
		upgrade_accent.visible = false
		repair_fx_offset = Vector2(0.0, -power_visual.top_offset_px() * REPAIR_FX_HEIGHT_K)
	return ok
