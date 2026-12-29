class_name GrayboxBug
extends CharacterBody2D

const BUG_PROJECTILE_SCRIPT: Script = preload("res://scripts/bug_projectile.gd")
const MOVEMENT_ACCELERATION: float = 150.0
const MOVEMENT_DECELERATION: float = 220.0
## За сколько секунд до удара запускается анимация атаки, чтобы кадр удара совпал с уроном.
const ATTACK_VISUAL_LEAD: float = 0.18

signal health_changed(current_health: float, maximum_health: float)
signal died
## Защита 035: дальний выстрел отменён (цель вне радиуса в момент выстрела или попадания).
signal far_shot_cancelled

@export var enemy_id: int = 70
@export var max_health: float = 30.0
@export var speed: float = 42.0
@export var attack_interval: float = 1.0
@export_range(0.05, 1.0, 0.01) var attack_animation_duration: float = 0.30
@export var temporary_balance_status: String = "TEMPORARY_BALANCE"
## Единый листовой жук на 8 направлений (BugSheetVisual8Dir). Если лист не найден, узел отключается сам.
@export var use_sheet_bug_8dir: bool = true

@onready var health_bar: ProgressBar = $HealthBar
@onready var sheet_bug_8dir: Node2D = get_node_or_null("BugSheetVisual8Dir") as Node2D

## Уровень L из плана волн: ХП +3 за уровень, урон +1 за уровень.
var level: int = 0
## Босс 5-й волны цикла: визуальный масштаб тела ×1.5.
var is_boss: bool = false
const BOSS_VISUAL_SCALE: float = 1.5
var profile: Dictionary = {}
var health: float = 0.0
var source_damage: float = 0.0
## Дальность атаки в клетках: у дальних 2, у ближних 1, у acid_ram случайно 1 или 2 на каждый удар.
var range_cells: int = 1
## Для тестов: если > 0, _roll_range_cells() возвращает это значение.
var range_roll_override: int = 0
var range_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var resistances: Dictionary = {}
var target: Node2D
var target_provider: Callable
## Строит путь по сетке к цели: Callable(global_position, target) -> Array[Vector2] в рамке родителя жука.
## Пустой путь означает идти напрямую.
var path_provider: Callable
## Цель, для которой построен текущий path_points. Если target сменилась, путь строится заново.
var path_target: Node2D
## Не пересчитывать путь чаще, чем раз в это время (мс), чтобы смена цели туда-сюда не грузила процессор.
const PATH_RETARGET_COOLDOWN_MS: int = 400
var _path_retarget_allowed_at_ms: int = 0
## Допустимое отклонение жука от маршрута (единицы карты), после которого путь строится заново.
const PATH_DRIFT_LIMIT: float = 48.0
## Разброс задержки пересчёта при изменении сетки (мс): жуки не должны искать путь все в один кадр.
const PATH_STALE_JITTER_MS: int = 300
## Возвращает текущую версию сетки (MapGrid.version). Нужна, чтобы заметить, что путь мог устареть.
var grid_version_provider: Callable
## Версия сетки на момент построения текущего пути.
var path_grid_version: int = 0
var _stale_repath_at_ms: int = -1
@export var target_detection_radius: float = 150.0
var attack_cooldown: float = 0.0
## Счётчик защиты 035: сколько дальних выстрелов этого жука отменено (на выстреле и на попадании).
var far_shots_cancelled: int = 0
var last_hit_ms: int = -1000000
var attack_animation_remaining: float = 0.0
var paralyzed_until: float = 0.0
var path_points: Array[Vector2] = []
var path_index: int = 0
var registered_with_wave: bool = false
## 031b: группа волны в original_lite. leader_id — instance id лидера (0 — лидер/самостоятельный),
## group_id — номер группы в волне, follow_offset_local — свой разброс точки следования (не в одну точку).
var leader_id: int = 0
var group_id: int = -1
var group_index: int = 0
var follow_offset_local: Vector2 = Vector2.ZERO
## Упреждение последователя по пути лидера: не дальше 1.5 клетки от лидера (см. _group_leader_point_local).
const GROUP_FOLLOW_AHEAD_PX: float = 48.0
## Дистанция до цели следования, с которой последователь тормозит, чтобы не перелетать точку лидера.
const GROUP_FOLLOW_STOP_PX: float = 2.0
## Ближе этого к краю/площадке базы отцепление последователя не строит путь заново к base_goal_cell
## (жук уже прошёл клетку цели и идёт к краю базы напрямую).
const GROUP_DETACH_DIRECT_BASE_PX: float = 72.0
var base_engaged: bool = false
var secondary_target_engaged: bool = false

## ИИ 028-lite (GameBalance.BUG_AI_MODE = "original_lite"). Пока ai_env_provider не задан, жук ведёт себя как classic.
## Состояния: WALK идёт по пути к базе и раз в BugAiLite.SCAN_INTERVAL_SEC смотрит окно 7x7,
## APPROACH идёт к клетке атаки, FIGHT стоит и бьёт 2-4 с, на каждый выстрел выбирая слабейшее здание рядом.
enum AiState { WALK, APPROACH, FIGHT }
## Callable(bug) -> Dictionary: bug_cell, buildings, is_passable, occupied, cell_center_local (см. _bug_ai_env в слое игры).
var ai_env_provider: Callable
## Callable(from_global, attack_cell) -> путь в рамке родителя (Array[Vector2], пустой = прямая видимость) или null, если пути нет.
var ai_attack_path_provider: Callable
var ai_state: int = AiState.WALK
var ai_base: Node2D
var ai_target: Node2D
## Текущая цель — блокирующее здание на пути: бьём именно его, пока идёт бой (или таймер 2-4 с).
var ai_target_is_blocking: bool = false
var ai_attack_cell: Vector2i = BugAiLite.NO_CELL
## Выбранная на спавне клетка цели у базы (original_lite): путь к базе всегда идёт к ней и не прыгает по сторонам.
var base_goal_cell: Vector2i = BugAiLite.NO_CELL
var ai_base_priority: bool = false
var ai_debug_log: bool = false
var ai_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _ai_scan_timer: float = 0.0
var _ai_approach_elapsed: float = 0.0
var _ai_fight_remaining: float = 0.0
var _ai_blocked_timer: float = 0.0
var _ai_approach_reach: int = 1
var _ai_attack_dest_local: Vector2 = Vector2.ZERO
var _ai_ignored_node: Node2D
var _ai_ignore_timer: float = 0.0
## Сколько секунд жук не возвращается к зданию, до которого не дошёл (иначе он зациклился бы на нём).
const AI_IGNORE_SEC: float = 5.0
## Жук считается дошедшим до клетки атаки, когда он в пределах этого отклонения от её центра (единицы карты).
const AI_ARRIVE_TOLERANCE: float = 14.0
## Сколько секунд жук проявляется из прозрачности, когда в бою с базой выбирается из-за неё на передний план.
const BASE_FADE_IN_SEC: float = 0.2
var _base_fade_remaining: float = 0.0

func _apply_profile_stats() -> void:
	profile = GameBalance.ENEMY_PROFILES.get(enemy_id, GameBalance.ENEMY_PROFILES[70]) as Dictionary
	var level_value: float = float(maxi(level, 0))
	max_health = float(profile["max_health"]) + float(profile.get("level_hp_step", 0)) * level_value
	speed = float(profile["speed_px_s"])
	attack_interval = float(profile["attack_interval_ms"]) / 1000.0
	var melee_damage: float = float(profile["melee_damage"])
	var ranged_damage: float = float(profile["ranged_damage"])
	var base_damage: float = melee_damage if melee_damage > 0.0 else ranged_damage
	source_damage = base_damage + float(profile.get("level_damage_step", 0)) * level_value
	resistances = {
		"bullet": float(profile["bullet_resistance"]),
		"energy": float(profile["energy_resistance"]),
		"fire": float(profile["fire_resistance"])
	}

## Бросок радиуса атаки в клетках по профилю. Подменяется в тестах через range_roll_override.
func _roll_range_cells() -> int:
	if range_roll_override > 0:
		return range_roll_override
	var melee_damage: float = float(profile.get("melee_damage", 0.0))
	var ranged_damage: float = float(profile.get("ranged_damage", 0.0))
	if ranged_damage > 0.0 and melee_damage > 0.0:
		return range_rng.randi_range(1, 2)
	if ranged_damage > 0.0:
		return 2
	return 1

func reroll_range_cells() -> void:
	range_cells = _roll_range_cells()

## Порог остановки: с 2 клеток — радиус атаки башен из BuildingRegistry (Р2 = 150 px),
## ближние остаются на клетке плюс 2 единицы карты (34.0).
func attack_reach() -> float:
	if range_cells >= 2:
		return BuildingRegistry.attack_range_for_radius(float(range_cells))
	return float(range_cells) * MapGrid.CELL_SIZE + 2.0

func is_ranged_attacker() -> bool:
	return float(profile.get("ranged_damage", 0.0)) > 0.0

func _projectile_color() -> Color:
	var value: Variant = profile.get("projectile_color", Color(1, 1, 1))
	if value is Color:
		return value as Color
	return Color(1, 1, 1)

func _apply_visual_profile() -> void:
	if not is_instance_valid(sheet_bug_8dir):
		return
	var tint_value: Variant = profile.get("tint", Color(1, 1, 1))
	var tint_color: Color = Color(1, 1, 1)
	if tint_value is Color:
		tint_color = tint_value as Color
	var visual_scale: float = float(profile.get("visual_scale", 1.0))
	if is_boss:
		visual_scale *= BOSS_VISUAL_SCALE
	sheet_bug_8dir.call("apply_visual_profile", tint_color, visual_scale)

func _ready() -> void:
	if is_instance_valid(sheet_bug_8dir):
		sheet_bug_8dir.call("set_visual_height_px", 26.0)
	_apply_profile_stats()
	range_rng.randomize()
	reroll_range_cells()
	_apply_visual_profile()
	_update_visual_direction()
	# Navigation already routes around rocks. Do not let CharacterBody2D physics
	# re-collide with those rocks, otherwise a corner on one map side can trap
	# or slide a bug away from its route and create a side-dependent delay.
	collision_mask = 0
	safe_margin = 0.0
	add_to_group("graybox_enemies")
	health = max_health
	health_bar.max_value = max_health
	health_bar.value = health
	health_bar.visible = false
	health_changed.emit(health, max_health)

## Появление из прозрачности при выходе из-за базы в бой (короткий fade-in, без новых узлов).
func start_base_fade_in() -> void:
	_base_fade_remaining = BASE_FADE_IN_SEC
	modulate.a = 0.0

## Возврат за базу без анимации: сразу полностью видим (и снова скрыт ею по z).
func cancel_base_fade_in() -> void:
	_base_fade_remaining = 0.0
	modulate.a = 1.0

func _tick_base_fade(delta: float) -> void:
	if _base_fade_remaining <= 0.0:
		return
	_base_fade_remaining = maxf(_base_fade_remaining - delta, 0.0)
	modulate.a = 1.0 - _base_fade_remaining / BASE_FADE_IN_SEC

## Масштаб карты (зум): родитель жука масштабируется, а CharacterBody2D двигается
## в глобальных пикселях. Все скорости и дистанции считаем в единицах карты и
## умножаем на этот коэффициент только при записи velocity.
func map_scale() -> float:
	var parent_node: Node2D = get_parent() as Node2D
	if not is_instance_valid(parent_node):
		return 1.0
	return maxf(absf(parent_node.global_scale.x), 0.01)

func _update_visual_direction() -> void:
	# Направление и анимацию внутри BugSheetVisual8Dir выбирает сам узел по фактической скорости.
	var sheet_active: bool = _sheet_8dir_active()
	if is_instance_valid(sheet_bug_8dir):
		sheet_bug_8dir.visible = sheet_active

func _sheet_8dir_active() -> bool:
	if not use_sheet_bug_8dir or not is_instance_valid(sheet_bug_8dir):
		return false
	return bool(sheet_bug_8dir.get("available"))

func set_target(base: GrayboxBase) -> void:
	target = base

func set_target_provider(provider: Callable) -> void:
	target_provider = provider

func set_path(points: Array[Vector2]) -> void:
	path_points = points.duplicate()
	path_index = 0
	path_target = target
	path_grid_version = _current_grid_version()

func set_path_provider(provider: Callable) -> void:
	path_provider = provider

func set_grid_version_provider(provider: Callable) -> void:
	grid_version_provider = provider
	path_grid_version = _current_grid_version()

func _current_grid_version() -> int:
	if not grid_version_provider.is_valid():
		return 0
	return int(grid_version_provider.call())

## Строит путь заново от текущей позиции к текущей цели через path_provider.
# ---- 031b: группа волны (лидер / последователь) ----

func is_group_follower() -> bool:
	return leader_id != 0

## Живой лидер группы или null (погиб/удалён/уже не жив).
func group_leader_bug() -> GrayboxBug:
	if leader_id == 0:
		return null
	var leader: GrayboxBug = instance_from_id(leader_id) as GrayboxBug
	if leader == null or not is_instance_valid(leader) or leader.is_dying or leader.health <= 0.0:
		return null
	return leader

## Переход в бой (APPROACH/FIGHT): последователь отцепляется и дальше ведёт себя как жук 031a.
func _leave_group_for_combat() -> void:
	leader_id = 0

## Лидер погиб/путь недоступен или лидер перешёл в бой: последователь становится самостоятельным.
## У самой базы (после клетки цели base_goal_cell) путь заново не строим: он повёл бы назад к клетке цели,
## хотя жук уже идёт к краю базы напрямую (разворот у базы). Тогда путь пустой, идём к краю базы напрямую.
func _detach_and_rebuild_path() -> void:
	leader_id = 0
	path_points = []
	path_index = 0
	path_target = null
	_path_retarget_allowed_at_ms = 0
	_stale_repath_at_ms = -1
	if is_instance_valid(ai_base):
		target = ai_base
	if path_provider.is_valid() and is_instance_valid(target):
		if _lite_base_distance_px() <= GROUP_DETACH_DIRECT_BASE_PX or _at_or_past_base_goal_cell():
			path_target = target
			path_grid_version = _current_grid_version()
			return
		_rebuild_path()

## 039: жук уже в клетке цели у базы или ближе к базе, чем её центр. Тогда путь к base_goal_cell
## повёл бы назад (разворот у базы), и отцепление идёт напрямую к краю/площадке базы.
func _at_or_past_base_goal_cell() -> bool:
	if base_goal_cell == BugAiLite.NO_CELL or not is_instance_valid(ai_base):
		return false
	var frame: Node2D = get_parent() as Node2D
	var here_local: Vector2 = frame.to_local(global_position) if frame != null else global_position
	if _cell_of_local_point(here_local) == base_goal_cell:
		return true
	var env: Dictionary = _ai_env()
	var cell_center: Callable = env.get("cell_center_local", Callable()) as Callable
	if not cell_center.is_valid():
		return false
	var goal_local: Vector2 = cell_center.call(base_goal_cell) as Vector2
	var goal_global: Vector2 = frame.to_global(goal_local) if frame != null else goal_local
	var scale_now: float = maxf(map_scale(), 0.01)
	var goal_distance: float = goal_global.distance_to(ai_base.global_position) / scale_now
	if ai_base is GrayboxBase:
		var base_node: GrayboxBase = ai_base as GrayboxBase
		if range_cells < 2 and base_node.has_attack_footprint():
			goal_distance = base_node.attack_footprint_distance_global(goal_global) / scale_now
		elif base_node.attack_edge_set:
			goal_distance = base_node.attack_edge_distance_global(goal_global) / scale_now
	return _lite_base_distance_px() <= goal_distance + 0.5

## 031b: последователь стал лидером группы (прежний лидер погиб). Свой путь к базе строится заново.
func promote_to_group_leader() -> void:
	leader_id = 0
	path_points = []
	path_index = 0
	path_target = null
	ai_target = null
	ai_target_is_blocking = false
	ai_attack_cell = BugAiLite.NO_CELL
	_path_retarget_allowed_at_ms = 0
	_stale_repath_at_ms = -1
	if is_instance_valid(ai_base):
		target = ai_base
	if path_provider.is_valid() and is_instance_valid(target):
		_rebuild_path()

## Точка пути лидера в рамке родителя: точка на GROUP_FOLLOW_AHEAD_PX вперёд от лидера по его
## оставшемуся пути (с переходом на следующие точки). Сглаженный путь лидера может держать следующую
## точку далеко: тогда последователь уходил вбок от отталкивания (разброс группы рос до 6+ клеток),
## а у базы перелетал точку и разворачивался. В оригинале точки пути соседние (≈1 клетка), поэтому
## ограничиваем упреждение. 039: при подходе лидера к точке упреждение продолжается по следующему
## отрезку пути, иначе точка замирала на узле, последователь доходил до неё и вставал (walk_stop).
func _group_leader_point_local(leader: GrayboxBug) -> Vector2:
	var frame: Node2D = get_parent() as Node2D
	var leader_local: Vector2 = frame.to_local(leader.global_position) if frame != null else leader.position
	var remaining: float = GROUP_FOLLOW_AHEAD_PX
	var from: Vector2 = leader_local
	var start_index: int = leader.path_index if leader.path_index >= 0 else 0
	var index: int = start_index
	while index < leader.path_points.size():
		var point: Vector2 = leader.path_points[index]
		var segment: Vector2 = point - from
		var segment_length: float = segment.length()
		if segment_length >= remaining:
			return from + segment.normalized() * remaining
		remaining -= segment_length
		from = point
		index += 1
	# Путь кончился, а лидер ещё в WALK и идёт к краю базы: продолжаем упреждение к его точке у базы,
	# иначе последователь доходил до последней клетки пути и замирал (walk_stop у базы).
	var base_walk_global: Vector2 = leader._lite_base_walk_point()
	var base_walk_local: Vector2 = frame.to_local(base_walk_global) if frame != null else base_walk_global
	var tail: Vector2 = base_walk_local - from
	var tail_length: float = tail.length()
	if tail_length >= remaining and tail_length > 0.001:
		return from + tail.normalized() * remaining
	return from

## Точка лидера, к которой идёт последователь (без своего разброса).
func ai_follow_point_global(leader: GrayboxBug) -> Vector2:
	var point_local: Vector2 = _group_leader_point_local(leader)
	var frame: Node2D = get_parent() as Node2D
	return frame.to_global(point_local) if frame != null else point_local

## Куда реально рулит последователь: точка лидера плюс свой детерминированный разброс.
## 039: разброс не ведёт в скалу и не режется скалой: иначе берём точку лидера без разброса,
## а если и она за скалой — текущую позицию лидера.
func ai_follow_destination_global(leader: GrayboxBug, env: Dictionary = {}) -> Vector2:
	var frame: Node2D = get_parent() as Node2D
	var point_local: Vector2 = _group_leader_point_local(leader)
	var offset_local: Vector2 = point_local + follow_offset_local
	var offset_global: Vector2 = frame.to_global(offset_local) if frame != null else offset_local
	if _point_passable(offset_global, env) and _line_passable_to_global(offset_global, env):
		return offset_global
	var point_global: Vector2 = frame.to_global(point_local) if frame != null else point_local
	if _point_passable(point_global, env) and _line_passable_to_global(point_global, env):
		return point_global
	var leader_local: Vector2 = frame.to_local(leader.global_position) if frame != null else leader.position
	return frame.to_global(leader_local) if frame != null else leader_local

func _point_passable(point_global: Vector2, env: Dictionary = {}) -> bool:
	var frame: Node2D = get_parent() as Node2D
	var point_local: Vector2 = frame.to_local(point_global) if frame != null else point_global
	return _point_passable_local(point_local, env)

func _point_passable_local(point_local: Vector2, env: Dictionary = {}) -> bool:
	if env.is_empty():
		env = _ai_env()
	var cell_of: Callable = env.get("cell_of_local", Callable()) as Callable
	var passable: Callable = env.get("is_passable", Callable()) as Callable
	if not cell_of.is_valid() or not passable.is_valid():
		return true
	var cell: Vector2i = cell_of.call(point_local) as Vector2i
	var cell_valid: Callable = env.get("cell_valid", Callable()) as Callable
	if cell_valid.is_valid() and not bool(cell_valid.call(cell)):
		return true
	return bool(passable.call(cell))

## 039: клетка сетки (в рамке родителя) по локальной точке — для пропуска стартовой точки пути.
func _cell_of_local_point(point_local: Vector2) -> Vector2i:
	var origin: float = -float(MapGrid.WIDTH) * MapGrid.CELL_SIZE * 0.5
	return Vector2i(
		floori((point_local.x - origin) / MapGrid.CELL_SIZE),
		floori((point_local.y - origin) / MapGrid.CELL_SIZE)
	)


## Прямая от последователя к лидеру не пересекает скалу (031b: иначе отцепление и свой путь).
func _group_follow_line_passable(leader: GrayboxBug) -> bool:
	return _line_passable_to_global(leader.global_position)

## 039: прямая от жука до точки назначения не пересекает скалу (клетки жука и цели не считаются преградой).
func _line_passable_to_global(dest_global: Vector2, env: Dictionary = {}) -> bool:
	if env.is_empty():
		env = _ai_env()
	if env.is_empty():
		return true
	var cell_of: Callable = env.get("cell_of_local", Callable()) as Callable
	var passable: Callable = env.get("is_passable", Callable()) as Callable
	if not cell_of.is_valid() or not passable.is_valid():
		return true
	var cell_valid: Callable = env.get("cell_valid", Callable()) as Callable
	var frame: Node2D = get_parent() as Node2D
	var here: Vector2 = frame.to_local(global_position) if frame != null else global_position
	var dest_local: Vector2 = frame.to_local(dest_global) if frame != null else dest_global
	var offset: Vector2 = dest_local - here
	var length: float = offset.length()
	if length < 1.0:
		return true
	var start_cell: Vector2i = cell_of.call(here) as Vector2i
	var dest_cell: Vector2i = cell_of.call(dest_local) as Vector2i
	var steps: int = maxi(int(ceil(length / 16.0)), 1)
	for step: int in range(1, steps + 1):
		var point_local: Vector2 = here + offset * (float(step) / float(steps))
		var cell: Vector2i = cell_of.call(point_local) as Vector2i
		# Клетка самого жука/лидера не считается преградой: у скалы жук может стоять в буфере.
		if cell == start_cell or cell == dest_cell:
			continue
		if cell_valid.is_valid() and not bool(cell_valid.call(cell)):
			continue
		if not bool(passable.call(cell)):
			return false
	return true

func _rebuild_path() -> void:
	PerfSection.begin("жуки путь")
	_path_retarget_allowed_at_ms = Time.get_ticks_msec() + PATH_RETARGET_COOLDOWN_MS
	_stale_repath_at_ms = -1
	path_target = target
	path_grid_version = _current_grid_version()
	var result: Variant = path_provider.call(global_position, target)
	var new_points: Array[Vector2] = []
	if result is Array:
		for point_value: Variant in result as Array:
			if point_value is Vector2:
				new_points.append(point_value as Vector2)
	path_points = new_points
	path_index = 0
	# Первая точка пути это центр клетки, в которой стоит жук. Если она позади (дальше от второй точки,
	# чем сам жук), пропускаем её, иначе при каждом перестроении жук делает шаг назад.
	if new_points.size() >= 2:
		var frame: Node2D = get_parent() as Node2D
		var here: Vector2 = frame.to_local(global_position) if frame != null else global_position
		if _should_skip_first_path_point(here, new_points[0], new_points[1]):
			path_index = 1
	PerfSection.end()

## 039: первая точка пути — центр клетки жука. Её пропускаем, если жук уже в этой клетке (в т.ч. когда
## его вытолкнуло в непроходимую клетку и центр позади/сбоку) или он ближе ко второй точке, чем первая.
func _should_skip_first_path_point(here: Vector2, first: Vector2, second: Vector2) -> bool:
	if here.distance_to(second) <= first.distance_to(second):
		return true
	return ai_env_provider.is_valid() and _cell_of_local_point(here) == _cell_of_local_point(first)

## Если цель сменилась (здание вместо базы, база после гибели здания), строит путь по сетке к новой цели.
## При частой смене цели пересчёт откладывается, а жук пока идёт по прежнему пути.
func _refresh_path_for_target() -> void:
	if path_target == target or not path_provider.is_valid():
		return
	if Time.get_ticks_msec() < _path_retarget_allowed_at_ms:
		return
	_rebuild_path()

## Перестраивает путь, если он мог устареть: изменилась сетка (построили или снесли здание)
## или жука снесло с маршрута дальше PATH_DRIFT_LIMIT. Не чаще PATH_RETARGET_COOLDOWN_MS.
func _refresh_path_if_stale() -> void:
	if not path_provider.is_valid() or path_target != target:
		return
	var now_ms: int = Time.get_ticks_msec()
	if now_ms < _path_retarget_allowed_at_ms:
		return
	if grid_version_provider.is_valid() and path_grid_version != _current_grid_version():
		# Сетка изменилась: пересчёт со случайной задержкой, чтобы жуки не искали путь одновременно.
		if _stale_repath_at_ms < 0:
			_stale_repath_at_ms = now_ms + randi_range(0, PATH_STALE_JITTER_MS)
		if now_ms >= _stale_repath_at_ms:
			_rebuild_path()
		return
	if _is_off_route():
		_rebuild_path()

## Отклонение жука от текущего отрезка маршрута больше допустимого. Пока жук идёт к первой точке пути
## (на спавне она может быть за пределами видимой зоны), отклонение не проверяется.
func _is_off_route() -> bool:
	if path_index <= 0 or path_index >= path_points.size():
		return false
	var current: Vector2 = _path_point_to_global(path_index)
	var previous: Vector2 = _path_point_to_global(path_index - 1)
	var closest: Vector2 = Geometry2D.get_closest_point_to_segment(global_position, previous, current)
	return global_position.distance_to(closest) / map_scale() > PATH_DRIFT_LIMIT

func _path_point_to_global(index: int) -> Vector2:
	# path_points live in the grid-local frame of Playfield/Entities (the same
	# frame as the placed base and towers). The bug is a child of that frame, so
	# the point must be converted to global before steering. Comparing a global
	# position against a raw local point rotates the heading by the entities
	# offset, which makes the bug walk away from the base after spawning.
	if index < 0 or index >= path_points.size():
		return global_position
	var frame: Node2D = get_parent() as Node2D
	if frame == null:
		return path_points[index]
	return frame.to_global(path_points[index])

func save_state() -> Dictionary:
	var path_data: Array[Dictionary] = []
	for point: Vector2 in path_points:
		path_data.append({"x": point.x, "y": point.y})
	return {
		"enemy_id": enemy_id,
		"level": level,
		"x": global_position.x,
		"y": global_position.y,
		"health": health,
		"path": path_data,
		"path_index": path_index,
		"attack_cooldown": attack_cooldown,
		"paralyze_remaining": maxf(paralyzed_until - Time.get_ticks_msec() / 1000.0, 0.0),
		"registered_with_wave": registered_with_wave
	}

func restore_saved_state(data: Dictionary) -> void:
	var saved_level: int = maxi(int(data.get("level", 0)), 0)
	if saved_level != level:
		level = saved_level
		_apply_profile_stats()
	health = clampf(float(data.get("health", max_health)), 0.1, max_health)
	health_bar.max_value = max_health
	health_bar.value = health
	health_bar.visible = health < max_health
	attack_cooldown = clampf(float(data.get("attack_cooldown", 0.0)), 0.0, attack_interval)
	paralyze(float(data.get("paralyze_remaining", 0.0)))
	var saved_path: Variant = data.get("path", [])
	var restored_path: Array[Vector2] = []
	if saved_path is Array:
		for point_value: Variant in saved_path as Array:
			if point_value is Dictionary:
				var point_data: Dictionary = point_value as Dictionary
				restored_path.append(Vector2(float(point_data.get("x", 0.0)), float(point_data.get("y", 0.0))))
	path_points = restored_path
	path_index = clampi(int(data.get("path_index", 0)), 0, path_points.size())
	registered_with_wave = bool(data.get("registered_with_wave", false))

func paralyze(duration: float) -> void:
	paralyzed_until = maxf(paralyzed_until, Time.get_ticks_msec() / 1000.0 + duration)
	velocity = Vector2.ZERO

## Куда идти и откуда атаковать: у базы это точка перед её лицевой стороной, у остальных целей их центр.
func _aim_global() -> Vector2:
	if target is GrayboxBase:
		return (target as GrayboxBase).attack_aim_global(get_instance_id())
	return target.global_position

func _target_is_alive() -> bool:
	if not is_instance_valid(target):
		return false
	return float(target.get("health")) > 0.0

func _physics_process(delta: float) -> void:
	PerfSection.begin("жуки")
	_tick_base_fade(delta)
	attack_animation_remaining = maxf(attack_animation_remaining - delta, 0.0)
	if secondary_target_engaged and not _target_is_alive():
		# A destroyed diversion must never leave the bug idle.
		secondary_target_engaged = false
		base_engaged = false
		target = null
		path_points.clear()
		path_index = 0
	if Time.get_ticks_msec() / 1000.0 < paralyzed_until:
		velocity = Vector2.ZERO
		PerfSection.end()
		return
	if ai_env_provider.is_valid():
		_lite_process(delta)
		PerfSection.end()
		return
	if target_provider.is_valid() and not base_engaged and not secondary_target_engaged:
		var fallback_target: Node2D = target if is_instance_valid(target) else null
		var nearby_target: Variant = target_provider.call(global_position, fallback_target, self)
		if nearby_target is Node2D:
			target = nearby_target as Node2D
	if not is_instance_valid(target) or not _target_is_alive():
		velocity = Vector2.ZERO
		PerfSection.end()
		return
	_refresh_path_for_target()
	_refresh_path_if_stale()
	var map_zoom_scale: float = map_scale()
	var aim_position: Vector2 = _aim_global()
	var distance_to_target: float = global_position.distance_to(aim_position) / map_zoom_scale
	attack_cooldown = maxf(attack_cooldown - delta, 0.0)
	if distance_to_target > attack_reach():
		_walk_step(aim_position, delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, MOVEMENT_DECELERATION * map_zoom_scale * delta)
		_update_visual_direction()
		if target is GrayboxBase:
			base_engaged = true
		elif target is GrayboxTower:
			secondary_target_engaged = true
		if _sheet_8dir_active() and attack_cooldown <= ATTACK_VISUAL_LEAD:
			sheet_bug_8dir.call("play_attack", target.global_position - global_position)
		if attack_cooldown <= 0.0:
			if is_ranged_attacker() and range_cells >= 2:
				_fire_projectile(aim_position)
			else:
				target.call("take_damage", source_damage)
			if is_ranged_attacker():
				reroll_range_cells()
			last_hit_ms = Time.get_ticks_msec()
			attack_cooldown = attack_interval
			attack_animation_remaining = attack_animation_duration
	PerfSection.end()

## Один шаг движения к aim_position по path_points (путь по сетке в обход скал строится для любой цели).
## Когда путь закончился или пустой (прямая видимость свободна), идём к цели напрямую.
func _walk_step(aim_position: Vector2, delta: float) -> void:
	var map_zoom_scale: float = map_scale()
	var destination: Vector2 = aim_position
	if path_index < path_points.size():
		destination = _path_point_to_global(path_index)
		if global_position.distance_to(destination) / map_zoom_scale < 8.0:
			path_index += 1
			if path_index < path_points.size():
				destination = _path_point_to_global(path_index)
	_steer_to(destination, delta)

## Разгон к точке с мягким отталкиванием от других жуков и move_and_slide.
func _steer_to(destination: Vector2, delta: float, env: Dictionary = {}) -> void:
	var map_zoom_scale: float = map_scale()
	var controlled_speed: float = minf(speed, 50.0)
	var separation: Vector2 = Vector2.ZERO
	# original_lite WALK: сильное расталкивание, чтобы группы и соседи не слипались. Кроме курса оно
	# меняет скорость: задний притормаживает, передний ускоряется (иначе колонна не растягивается).
	var lite_walk: bool = ai_env_provider.is_valid() and ai_state == AiState.WALK
	var separation_radius: float = 44.0 if lite_walk else 34.0
	var separation_weight: float = 0.8 if lite_walk else 0.32
	for other_node: Node in get_tree().get_nodes_in_group("graybox_enemies"):
		var other_bug: GrayboxBug = other_node as GrayboxBug
		if not is_instance_valid(other_bug) or other_bug == self:
			continue
		# В original_lite дерущийся жук стоит на месте: не отталкиваем от него идущих, иначе подошедший к базе
		# не может встать рядом с уже дерущимися и отскакивает назад (разворот у края).
		if ai_env_provider.is_valid() and other_bug.ai_state == AiState.FIGHT:
			continue
		# Последователи не толкают своего лидера: иначе идущие впереди/сбоку толпа замедляет лидера,
		# и первый удар по базе происходит позже, чем без групп.
		if other_bug.leader_id == get_instance_id():
			continue
		var offset: Vector2 = global_position - other_bug.global_position
		var distance: float = offset.length() / map_zoom_scale
		if distance > 0.01 and distance < separation_radius:
			separation += offset.normalized() * (separation_radius - distance) / separation_radius
	var desired_direction: Vector2 = global_position.direction_to(destination)
	if separation.length_squared() > 0.01:
		# Use a gentle, damped avoidance vector to prevent left/right oscillation.
		var pushed: Vector2 = (desired_direction + separation.normalized() * separation_weight).normalized()
		# Толчок от соседей не должен вести в скалу: иначе жук упирается в камень и встаёт.
		if not lite_walk or _point_passable(global_position + pushed * 20.0 * map_zoom_scale, env):
			desired_direction = pushed
	# velocity is in global pixels; speeds above are in map units.
	var target_velocity: Vector2 = desired_direction * controlled_speed * map_zoom_scale
	if lite_walk:
		var forward: Vector2 = global_position.direction_to(destination)
		target_velocity *= clampf(1.0 + separation.dot(forward) * 0.6, 0.75, 1.2)
	var acceleration: float = (MOVEMENT_ACCELERATION if velocity.dot(target_velocity) >= 0.0 else MOVEMENT_DECELERATION) * map_zoom_scale
	velocity = velocity.move_toward(target_velocity, acceleration * delta)
	_update_visual_direction()
	move_and_slide()

# ---- ИИ 028-lite: WALK / APPROACH / FIGHT ----

## Включает ИИ original_lite. Вызывать после set_target(base) и set_path_provider.
func enable_ai_lite(env_provider: Callable, attack_path_provider: Callable, base_priority: bool = false, debug_log: bool = false) -> void:
	ai_env_provider = env_provider
	ai_attack_path_provider = attack_path_provider
	ai_base_priority = base_priority
	ai_debug_log = debug_log
	ai_base = target
	ai_target_is_blocking = false
	ai_rng.randomize()
	# Разброс на жука, чтобы проверки окна не совпадали по кадрам.
	_ai_scan_timer = ai_rng.randf() * BugAiLite.SCAN_INTERVAL_SEC
	ai_state = AiState.WALK

func _ai_set_state(new_state: int) -> void:
	if ai_debug_log and new_state != ai_state:
		print("[BugAI] %s: %s -> %s" % [name, AiState.keys()[ai_state], AiState.keys()[new_state]])
	ai_state = new_state

func _ai_env() -> Dictionary:
	if not ai_env_provider.is_valid():
		return {}
	var result: Variant = ai_env_provider.call(self)
	if result is Dictionary:
		return result as Dictionary
	return {}

func _ai_reach_cells() -> int:
	return maxi(range_cells, 1)

## Параметр rA[14] из профиля жука: 0/10 — безрассудный, 20 — осторожный (см. docs/original/bugs_ea.md).
func ai_field14() -> int:
	return int(profile.get("ai_field14", 0))

## Урон жука для весов EA() с учётом уровня волны L.
func ai_melee_damage() -> float:
	var base_damage: float = float(profile.get("melee_damage", 0.0))
	var step: float = float(profile.get("level_damage_step", 0.0))
	return base_damage + step * float(maxi(level, 0)) if base_damage > 0.0 else 0.0

func ai_ranged_damage() -> float:
	var base_damage: float = float(profile.get("ranged_damage", 0.0))
	var step: float = float(profile.get("level_damage_step", 0.0))
	return base_damage + step * float(maxi(level, 0)) if base_damage > 0.0 else 0.0

func _ai_base_alive() -> bool:
	return is_instance_valid(ai_base) and float(ai_base.get("health")) > 0.0

func _ai_target_alive() -> bool:
	return is_instance_valid(ai_target) and float(ai_target.get("health")) > 0.0

func _ai_ignore(node: Node2D) -> void:
	_ai_ignored_node = node
	_ai_ignore_timer = AI_IGNORE_SEC

func _ai_filter_ignored(buildings: Array) -> Array:
	if _ai_ignore_timer <= 0.0 or not is_instance_valid(_ai_ignored_node):
		return buildings
	var kept: Array = []
	for building_value: Variant in buildings:
		var building: Dictionary = building_value as Dictionary
		if building.get("node") != _ai_ignored_node:
			kept.append(building)
	return kept

func _lite_process(delta: float) -> void:
	PerfSection.begin("жуки ИИ")
	attack_cooldown = maxf(attack_cooldown - delta, 0.0)
	_ai_blocked_timer = maxf(_ai_blocked_timer - delta, 0.0)
	if _ai_ignore_timer > 0.0:
		_ai_ignore_timer -= delta
		if _ai_ignore_timer <= 0.0:
			_ai_ignored_node = null
	match ai_state:
		AiState.WALK:
			_lite_walk(delta)
		AiState.APPROACH:
			_lite_approach(delta)
		_:
			_lite_fight(delta)
	PerfSection.end()

## WALK: путь к базе идёт только вокруг скал, здания его не искривляют (слой движения original_lite).
## Раз в 0.25 с: сначала блокирующее здание на пути впереди (обязательная цель), затем окно 7x7.
func _lite_walk(delta: float) -> void:
	if not _ai_base_alive():
		velocity = Vector2.ZERO
		return
	target = ai_base
	if is_group_follower():
		var leader: GrayboxBug = group_leader_bug()
		if leader != null:
			_lite_follow_walk(delta, leader)
			return
		# Лидера нет (погиб/удалён до назначения нового): последователь становится самостоятельным.
		_detach_and_rebuild_path()
	_refresh_path_for_target()
	_refresh_path_if_stale()
	_ai_scan_timer -= delta
	if _ai_scan_timer <= 0.0:
		_ai_scan_timer = BugAiLite.SCAN_INTERVAL_SEC + ai_rng.randf_range(-0.03, 0.03)
		var blocking_result: int = _ai_try_start_blocking()
		if blocking_result == 1:
			return
		if blocking_result == 2:
			velocity = velocity.move_toward(Vector2.ZERO, MOVEMENT_DECELERATION * map_scale() * delta)
			_update_visual_direction()
			return
		if _ai_blocked_timer <= 0.0 and _ai_try_start_approach():
			return
	if _lite_base_in_reach():
		# Дошли до базы: бьём. Ближник стоит у видимого края базы, дальник на своей дистанции от края.
		_ai_begin_fight(ai_base)
		return
	_walk_step(_lite_base_walk_point(), delta)

## WALK последователя (031b): своего пути нет, идёт по текущей точке пути лидера со своим разбросом.
## Отцепляется и бьёт как самостоятельный жук 031a, когда заметил здание (блокирующее на пути лидера или
## окно ±3), дошёл до базы, лидер погиб/пропал или прямая к точке лидера перекрыта скалой.
func _lite_follow_walk(delta: float, leader: GrayboxBug) -> void:
	# Лидер уже не идёт к базе (подошёл к зданию/базе и выбрал бой или подход): последователь отцепляется
	# и дальше ведёт себя как самостоятельный жук 031a. Иначе он парковался у остановившегося лидера
	# в паре пикселей от края базы (stuck) и не входил в дистанцию удара.
	if leader.ai_state != AiState.WALK:
		_detach_and_rebuild_path()
		return
	# Для проверки блокирующего здания впереди берём путь лидера (свой путь не строится и не меняется).
	path_points = leader.path_points
	path_index = leader.path_index
	_ai_scan_timer -= delta
	if _ai_scan_timer <= 0.0:
		_ai_scan_timer = BugAiLite.SCAN_INTERVAL_SEC + ai_rng.randf_range(-0.03, 0.03)
		if not _group_follow_line_passable(leader):
			_detach_and_rebuild_path()
			return
		var blocking_result: int = _ai_try_start_blocking()
		if blocking_result == 1:
			_leave_group_for_combat()
			return
		if blocking_result == 2:
			velocity = velocity.move_toward(Vector2.ZERO, MOVEMENT_DECELERATION * map_scale() * delta)
			_update_visual_direction()
			return
		if _ai_blocked_timer <= 0.0 and _ai_try_start_approach():
			_leave_group_for_combat()
			return
	if _lite_base_in_reach():
		_leave_group_for_combat()
		_ai_begin_fight(ai_base)
		return
	# 039: окружение берём один раз на кадр (проверки точки и луча не должны пересобирать env по 2-3 раза).
	var env: Dictionary = _ai_env()
	var destination: Vector2 = ai_follow_destination_global(leader, env)
	# 039: не идём за лидером в непроходимую клетку (его вытолкнуло в скалу) — отцепляемся.
	if not _point_passable(destination, env):
		_detach_and_rebuild_path()
		return
	var map_zoom_scale: float = map_scale()
	if global_position.distance_to(destination) / map_zoom_scale <= GROUP_FOLLOW_STOP_PX:
		# Догнал точку следования (лидер стоит или путь кончился): тормозим, а не перелетаем и не разворачиваемся.
		velocity = velocity.move_toward(Vector2.ZERO, MOVEMENT_DECELERATION * map_zoom_scale * delta)
		_update_visual_direction()
		return
	_steer_to(destination, delta, env)

## Точка прицела лежит внутри арта у лицевой стороны, и жук с боковой стороны шёл бы поперёк базы.
## Поэтому в original_lite все жуки идут к ближайшей точке края базы; classic остаётся на attack_aim_global.
func _lite_base_edge_active() -> bool:
	return is_instance_valid(ai_base) and (ai_base is GrayboxBase) and (ai_base as GrayboxBase).attack_edge_set

## Ромб площадки под базой: ближники меряют дистанцию удара и точку подхода по нему.
func _lite_base_footprint_active() -> bool:
	return is_instance_valid(ai_base) and (ai_base is GrayboxBase) and (ai_base as GrayboxBase).has_attack_footprint()

## Точка, к которой жук идёт после конца пути к базе: ближник к ромбу площадки, дальник к видимому краю арта.
func _lite_base_walk_point() -> Vector2:
	if range_cells < 2 and _lite_base_footprint_active():
		return (ai_base as GrayboxBase).attack_footprint_point_global(global_position)
	if _lite_base_edge_active():
		return (ai_base as GrayboxBase).attack_edge_point_global(global_position)
	return _aim_global()

## Точка прицела выстрела/удара по базе: ближник бьёт по ромбу площадки, дальник — по краю арта с его стороны.
func _lite_base_aim_global() -> Vector2:
	if range_cells < 2 and _lite_base_footprint_active():
		return (ai_base as GrayboxBase).attack_footprint_point_global(global_position)
	if _lite_base_edge_active():
		return (ai_base as GrayboxBase).attack_edge_point_global(global_position)
	return _aim_global()

## Расстояние до базы в единицах карты: ближник меряет до ромба площадки, дальник — до края арта.
func _lite_base_distance_px() -> float:
	if not is_instance_valid(ai_base):
		return INF
	if range_cells < 2 and _lite_base_footprint_active():
		return (ai_base as GrayboxBase).attack_footprint_distance_global(global_position) / map_scale()
	if _lite_base_edge_active():
		return (ai_base as GrayboxBase).attack_edge_distance_global(global_position) / map_scale()
	return global_position.distance_to(ai_base.global_position) / map_scale()

## Жук достаёт базу: ближник (range_cells < 2) на расстоянии BASE_ATTACK_GAP от ромба площадки,
## остальные на attack_reach от видимого края арта.
func _lite_base_in_reach() -> bool:
	if not is_instance_valid(ai_base):
		return false
	if range_cells < 2 and _lite_base_footprint_active():
		return (ai_base as GrayboxBase).attack_footprint_distance_global(global_position) / map_scale() <= BugAiLite.BASE_ATTACK_GAP
	if _lite_base_edge_active():
		var edge_distance: float = (ai_base as GrayboxBase).attack_edge_distance_global(global_position) / map_scale()
		if range_cells < 2:
			return edge_distance <= BugAiLite.BASE_ATTACK_GAP
		return edge_distance <= attack_reach()
	return global_position.distance_to(ai_base.global_position) / map_scale() <= attack_reach()

## Дальник в текущем броске радиуса: останавливается и стреляет с attack_reach() от здания.
func _ai_is_ranged_now() -> bool:
	return is_ranged_attacker() and range_cells >= 2

## Блокирующее здание на клетках пути впереди.
## 0 — нет, 1 — перешли в APPROACH к нему, 2 — оно есть, но подойти нельзя (стоим, сквозь не идём).
func _ai_try_start_blocking() -> int:
	if path_points.is_empty():
		return 0
	var env: Dictionary = _ai_env()
	if env.is_empty():
		return 0
	var cell_of: Callable = env.get("cell_of_local", Callable()) as Callable
	if not cell_of.is_valid():
		return 0
	var buildings: Array = env.get("buildings", []) as Array
	var blocking: Dictionary = BugAiLite.blocking_building(position, path_points, path_index, buildings, cell_of)
	if blocking.is_empty():
		return 0
	if _ai_start_building_approach(blocking, env, true):
		return 1
	return 2

## Выбирает здание и клетку атаки в окне. true, если жук перешёл в APPROACH.
## 031a: после обнаружения здания окном ±3 клетка выбирается по карте привлекательности EA().
func _ai_try_start_approach() -> bool:
	var env: Dictionary = _ai_env()
	if env.is_empty():
		return false
	var buildings: Array = _ai_filter_ignored(env.get("buildings", []) as Array)
	var occupied: Array = env.get("occupied", []) as Array
	var standing: Array = env.get("standing", occupied) as Array
	var bug_cell: Vector2i = env.get("bug_cell", BugAiLite.NO_CELL) as Vector2i
	var passable: Callable = env.get("is_passable", Callable()) as Callable
	# Обнаружение не меняем: здание должно попасть в окно ±3 (scan_window), иначе EA() не запускаем.
	var detected: bool = false
	for candidate_value: Variant in BugAiLite.scan_window(bug_cell, buildings):
		var candidate: Dictionary = candidate_value as Dictionary
		if not bool(candidate.get("is_base", false)) and not bool(candidate.get("hidden", false)):
			detected = true
			break
	if not detected:
		return false
	var danger_map: Variant = env.get("danger_map", env.get("danger_at", null))
	var choice: Dictionary = BugAiLite.pick_attack_cell_ea(
		bug_cell,
		buildings,
		ai_melee_damage(),
		ai_ranged_damage(),
		ai_field14(),
		passable,
		occupied,
		danger_map,
		ai_rng,
		-1,
		standing
	)
	if choice.is_empty() or bool(choice.get("to_path", true)):
		# Вес всех клеток ≤ 0: как в оригинале, возвращаемся к движению по пути к базе.
		return false
	var building: Dictionary = choice.get("building", {}) as Dictionary
	if building.is_empty() or bool(building.get("is_base", false)):
		return false
	var attack_cell: Vector2i = choice.get("cell", BugAiLite.NO_CELL) as Vector2i
	if attack_cell == BugAiLite.NO_CELL:
		return false
	return _ai_start_building_approach(building, env, false, attack_cell)

## APPROACH к зданию: путь к клетке атаки у ближника или к центру здания у дальника (останавливается на attack_reach).
## forced = true для блокирующего здания: оно приоритетнее окна, а дальник не занимает клетку атаки.
func _ai_start_building_approach(building: Dictionary, env: Dictionary, forced: bool, chosen_attack_cell: Vector2i = BugAiLite.NO_CELL) -> bool:
	var node: Node2D = building.get("node") as Node2D
	if not is_instance_valid(node):
		return false
	var ranged_now: bool = _ai_is_ranged_now()
	var attack_cell: Vector2i = chosen_attack_cell
	var path_goal_cell: Vector2i = BugAiLite.NO_CELL
	if attack_cell != BugAiLite.NO_CELL:
		# 031a: клетка выбрана по EA() — идём в её центр и для ближнего, и для дальнего/смешанного жука.
		path_goal_cell = attack_cell
	elif ranged_now:
		# Принудительная цель (блокирующее здание) у дальника: идём к зданию и бьём с attack_reach.
		path_goal_cell = building.get("cell", BugAiLite.NO_CELL) as Vector2i
		if path_goal_cell == BugAiLite.NO_CELL:
			return false
	else:
		var bug_cell: Vector2i = env.get("bug_cell", BugAiLite.NO_CELL) as Vector2i
		var passable: Callable = env.get("is_passable", Callable()) as Callable
		var reach: int = _ai_reach_cells()
		var occupied: Array = env.get("occupied", []) as Array
		var bodies: Array = []
		for other_value: Variant in env.get("buildings", []) as Array:
			bodies.append_array((other_value as Dictionary).get("cells", []) as Array)
		attack_cell = BugAiLite.pick_attack_cell(bug_cell, building, reach, passable, occupied, bodies)
		if attack_cell == BugAiLite.NO_CELL and forced:
			attack_cell = BugAiLite.pick_attack_cell(bug_cell, building, reach, passable, [], bodies)
		if attack_cell == BugAiLite.NO_CELL:
			return false
		path_goal_cell = attack_cell
	var path_result: Variant = []
	if ai_attack_path_provider.is_valid():
		path_result = ai_attack_path_provider.call(global_position, path_goal_cell)
	if not (path_result is Array):
		# Пути к клетке нет: не дёргаем поиск пути каждые 0.25 с.
		_ai_blocked_timer = 1.0
		return false
	var new_points: Array[Vector2] = []
	for point_value: Variant in path_result as Array:
		if point_value is Vector2:
			new_points.append(point_value as Vector2)
	path_points = new_points
	path_index = 0
	path_target = null
	_ai_skip_path_start_if_behind()
	var cell_center: Callable = env.get("cell_center_local", Callable()) as Callable
	if cell_center.is_valid():
		_ai_attack_dest_local = cell_center.call(path_goal_cell) as Vector2
	elif not new_points.is_empty():
		_ai_attack_dest_local = new_points[new_points.size() - 1]
	ai_target = node
	ai_attack_cell = attack_cell
	ai_target_is_blocking = forced
	var approach_reach: int = _ai_reach_cells()
	if attack_cell != BugAiLite.NO_CELL and is_ranged_attacker():
		# Смешанный acid_ram может подойти на клетку в 2 клетках от здания, даже если сейчас выпал радиус 1.
		approach_reach = maxi(approach_reach, BugAiLite.cell_distance(attack_cell, building))
	_ai_approach_reach = approach_reach
	_ai_approach_elapsed = 0.0
	_ai_scan_timer = BugAiLite.SCAN_INTERVAL_SEC
	_ai_set_state(AiState.APPROACH)
	return true

## Первая точка пути это центр клетки жука. Если она позади, пропускаем её, чтобы не делать шаг назад.
func _ai_skip_path_start_if_behind() -> void:
	if path_points.size() < 2:
		return
	var frame: Node2D = get_parent() as Node2D
	var here: Vector2 = frame.to_local(global_position) if frame != null else global_position
	if _should_skip_first_path_point(here, path_points[0], path_points[1]):
		path_index = 1

## APPROACH: идём к клетке атаки (ближник) или на дистанцию attack_reach (дальник).
## Цель погибла, клетку заняли или вышло время: назад в WALK с повторной проверкой окна.
## Если на пути впереди появилось другое блокирующее здание — переключаемся на него.
func _lite_approach(delta: float) -> void:
	if not _ai_target_alive():
		_ai_return_to_walk(true)
		return
	_ai_approach_elapsed += delta
	if _ai_approach_elapsed > BugAiLite.APPROACH_TIMEOUT_SEC:
		_ai_ignore(ai_target)
		_ai_return_to_walk(true)
		return
	_ai_scan_timer -= delta
	if _ai_scan_timer <= 0.0:
		_ai_scan_timer = BugAiLite.SCAN_INTERVAL_SEC
		var env: Dictionary = _ai_env()
		if not env.is_empty():
			var cell_of: Callable = env.get("cell_of_local", Callable()) as Callable
			if cell_of.is_valid() and not path_points.is_empty():
				var blocking: Dictionary = BugAiLite.blocking_building(position, path_points, path_index, env.get("buildings", []) as Array, cell_of)
				if not blocking.is_empty():
					var blocking_node: Node2D = blocking.get("node") as Node2D
					if is_instance_valid(blocking_node) and blocking_node != ai_target:
						if _ai_start_building_approach(blocking, env, true):
							return
						velocity = velocity.move_toward(Vector2.ZERO, MOVEMENT_DECELERATION * map_scale() * delta)
						_update_visual_direction()
						return
			if ai_attack_cell != BugAiLite.NO_CELL:
				# Жёстко заняты только клетки, где другой жук стоит сейчас; чужие назначения дают лишь −50 в EA().
				var standing: Array = env.get("standing", env.get("occupied", [])) as Array
				if standing.has(ai_attack_cell):
					_ai_return_to_walk(true)
					return
	var frame: Node2D = get_parent() as Node2D
	# 031a: если клетка атаки выбрана по EA(), жук доходит именно до неё; по расстоянию к зданию
	# останавливается только принудительная цель-блокировка у дальника (ai_attack_cell == NO_CELL).
	var ranged_building: bool = _ai_is_ranged_now() and not (ai_target is GrayboxBase) and ai_attack_cell == BugAiLite.NO_CELL
	if ranged_building:
		if global_position.distance_to(ai_target.global_position) / map_scale() <= attack_reach():
			_ai_begin_fight(ai_target)
			return
	else:
		var here_local: Vector2 = frame.to_local(global_position) if frame != null else global_position
		var offset: Vector2 = here_local - _ai_attack_dest_local
		if maxf(absf(offset.x), absf(offset.y)) <= AI_ARRIVE_TOLERANCE:
			_ai_begin_fight(ai_target)
			return
	var dest_global: Vector2 = frame.to_global(_ai_attack_dest_local) if frame != null else _ai_attack_dest_local
	if ranged_building:
		dest_global = ai_target.global_position
	var destination: Vector2 = dest_global
	if path_index < path_points.size():
		destination = _path_point_to_global(path_index)
		if global_position.distance_to(destination) / map_scale() < 8.0:
			path_index += 1
			destination = _path_point_to_global(path_index) if path_index < path_points.size() else dest_global
	_steer_to(destination, delta)

func _ai_begin_fight(node: Node2D) -> void:
	ai_target = node
	if node == ai_base:
		ai_target_is_blocking = false
	_ai_fight_remaining = BugAiLite.roll_fight_duration(ai_rng)
	_ai_set_state(AiState.FIGHT)

## FIGHT: стоим и бьём 2-4 секунды, цель выбирается заново на каждый выстрел.
func _lite_fight(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, MOVEMENT_DECELERATION * map_scale() * delta)
	_update_visual_direction()
	_ai_fight_remaining -= delta
	if _sheet_8dir_active() and is_instance_valid(ai_target) and attack_cooldown <= ATTACK_VISUAL_LEAD:
		sheet_bug_8dir.call("play_attack", ai_target.global_position - global_position)
	if _ai_fight_remaining > 0.0 and attack_cooldown <= 0.0:
		_lite_fight_shot()
	if _ai_fight_remaining <= 0.0:
		_ai_after_fight()

func _lite_fight_shot() -> void:
	var env: Dictionary = _ai_env()
	var bug_cell: Vector2i = env.get("bug_cell", BugAiLite.NO_CELL) as Vector2i
	var buildings: Array = env.get("buildings", []) as Array
	var reach: int = maxi(_ai_approach_reach, _ai_reach_cells())
	var ranged_now: bool = _ai_is_ranged_now()
	var node: Node2D = null
	var cells_away: int = 1
	if ai_target_is_blocking:
		if is_instance_valid(ai_target) and float(ai_target.get("health")) > 0.0:
			node = ai_target
			for building_value: Variant in buildings:
				var building: Dictionary = building_value as Dictionary
				if building.get("node") == ai_target:
					cells_away = BugAiLite.cell_distance(bug_cell, building)
					break
		else:
			ai_target_is_blocking = false
	if not is_instance_valid(node):
		var chosen: Dictionary = {}
		if ranged_now:
			var ranged_in_reach: Array = []
			for building_value: Variant in buildings:
				var building: Dictionary = building_value as Dictionary
				if bool(building.get("is_base", false)):
					if _lite_base_in_reach():
						ranged_in_reach.append(building)
					continue
				var building_node: Node2D = building.get("node") as Node2D
				if is_instance_valid(building_node) and global_position.distance_to(building_node.global_position) / map_scale() <= attack_reach():
					ranged_in_reach.append(building)
			chosen = BugAiLite.pick_weakest(ranged_in_reach, bug_cell, ai_base_priority)
			cells_away = 2
		else:
			var in_reach: Array = []
			for building_value: Variant in BugAiLite.buildings_in_reach(bug_cell, buildings, reach):
				var building: Dictionary = building_value as Dictionary
				if bool(building.get("is_base", false)) and not _lite_base_in_reach():
					continue
				in_reach.append(building)
			chosen = BugAiLite.pick_weakest(in_reach, bug_cell, ai_base_priority)
			if not chosen.is_empty():
				cells_away = BugAiLite.cell_distance(bug_cell, chosen)
		if not chosen.is_empty():
			node = chosen.get("node") as Node2D
	if not is_instance_valid(node) and _ai_base_alive() and _lite_base_in_reach():
		# Страховка для базы: по клеткам не достаём, но по расстоянию до края/точки прицела в радиусе удара.
		node = ai_base
	if not is_instance_valid(node):
		_ai_fight_remaining = 0.0
		return
	ai_target = node
	target = node
	var aim_position: Vector2 = _lite_base_aim_global() if node is GrayboxBase else _aim_global()
	if is_ranged_attacker() and (range_cells >= 2 or cells_away > 1):
		if not _ai_shot_target_in_reach(node):
			if node != ai_base:
				_ai_ignore(node)
			_register_far_shot_cancelled(node, _ai_shot_distance_map(node))
			_ai_return_to_walk(true)
			return
		_fire_projectile(aim_position)
	else:
		node.call("take_damage", source_damage)
	if is_ranged_attacker():
		reroll_range_cells()
	last_hit_ms = Time.get_ticks_msec()
	attack_cooldown = attack_interval
	attack_animation_remaining = attack_animation_duration

## Защита 035: дальник стреляет, только если цель в радиусе удара в момент выстрела (запас на движение цели 0).
func _ai_shot_target_in_reach(node: Node2D) -> bool:
	if not is_instance_valid(node) or float(node.get("health")) <= 0.0:
		return false
	if node == ai_base:
		return _lite_base_in_reach()
	# Смешанный жук после переброса дальности в 1 добивает здание, к которому подошёл с дальностью 2 (035).
	return global_position.distance_to(node.global_position) / map_scale() <= BuildingRegistry.attack_range_for_radius(float(maxi(range_cells, 2)))

## Расстояние до цели в единицах карты (для лога защиты 035): до контура базы или до центра здания.
func _ai_shot_distance_map(node: Node2D) -> float:
	if not is_instance_valid(node):
		return -1.0
	var base_node: GrayboxBase = node as GrayboxBase
	if base_node != null and base_node.attack_edge_set:
		if range_cells < 2 and base_node.has_attack_footprint():
			return base_node.attack_footprint_distance_global(global_position) / map_scale()
		return base_node.attack_edge_distance_global(global_position) / map_scale()
	return global_position.distance_to(node.global_position) / map_scale()

func _register_far_shot_cancelled(node: Node2D, distance_map: float) -> void:
	far_shots_cancelled += 1
	print("[BugAI] %s: дальний выстрел отменён: цель %s в %.1f ед. карты, радиус %.1f" % [name, str(node.name) if is_instance_valid(node) else "нет", distance_map, attack_reach()])
	far_shot_cancelled.emit()

func _on_projectile_far_shot_cancelled() -> void:
	_register_far_shot_cancelled(target, _ai_shot_distance_map(target))

## Бой закончился: если в окне есть здание, идём к нему, иначе продолжаем путь к базе.
func _ai_after_fight() -> void:
	if _ai_try_start_approach():
		return
	_ai_return_to_walk(false)

func _ai_return_to_walk(rescan_now: bool) -> void:
	ai_target = null
	ai_target_is_blocking = false
	ai_attack_cell = BugAiLite.NO_CELL
	target = ai_base
	# Путь к базе, по которому жук пришёл, остаётся: после боя у базы его не пересчитываем (цель пути не прыгает).
	# После подхода к зданию путь был заменён на путь к клетке атаки, тогда строим новый путь к базе.
	if path_target != ai_base:
		path_target = null
	_path_retarget_allowed_at_ms = 0
	_ai_scan_timer = 0.0 if rescan_now else BugAiLite.SCAN_INTERVAL_SEC
	_ai_set_state(AiState.WALK)

func projectile_shot_style() -> String:
	return String(profile.get("shot_style", "bolt"))

## Точка вылета выстрела: над ногами жука на eye_lift (единицы карты × map_scale).
func projectile_origin_global() -> Vector2:
	return global_position + Vector2(0.0, -GameBalance.BUG_SHOT_EYE_LIFT * map_scale())

## Точка попадания: база — над attack_aim_global на base_hit_lift, остальные здания — над global_position на tower_hit_lift.
func projectile_end_global(aim_global: Vector2) -> Vector2:
	var lift: float = GameBalance.bug_shot_base_hit_lift if target is GrayboxBase else GameBalance.bug_shot_tower_hit_lift
	return aim_global + Vector2(0.0, -lift * map_scale())

## Дальний удар: снаряд летит к точке цели на момент выстрела с уроном-снимком source_damage.
func _fire_projectile(aim_global: Vector2) -> void:
	if not is_inside_tree():
		return
	var parent_node: Node = get_parent()
	if not is_instance_valid(parent_node):
		return
	var frame: Node2D = parent_node as Node2D
	var origin_global: Vector2 = projectile_origin_global()
	var end_global: Vector2 = projectile_end_global(aim_global)
	var origin_local: Vector2 = frame.to_local(origin_global) if frame != null else origin_global
	var aim_local: Vector2 = frame.to_local(end_global) if frame != null else end_global
	var projectile: Variant = BUG_PROJECTILE_SCRIPT.new()
	projectile.call("setup", origin_local, aim_local, target, source_damage, float(profile.get("projectile_speed", 2400.0)), _projectile_color(), projectile_shot_style())
	projectile.connect("far_shot_cancelled", Callable(self, "_on_projectile_far_shot_cancelled"))
	parent_node.add_child(projectile as Node)

## Урон по жуку: резист процентный, целые числа, минимум 1 (один канал башни).
func take_typed_damage(raw_amount: float, channel: String) -> void:
	if raw_amount <= 0.0 or health <= 0.0:
		return
	var resistance_percent: float = float(resistances.get(channel, 0.0))
	var effective_amount: float = CombatMath.resisted_damage(raw_amount, resistance_percent)
	health = maxf(health - effective_amount, 0.0)
	health_bar.value = health
	if _sheet_8dir_active() and sheet_bug_8dir.visible:
		sheet_bug_8dir.call("on_hit")
	health_bar.visible = true
	health_changed.emit(health, max_health)
	if health <= 0.0:
		died.emit()
		_begin_death()

## Жук уже мёртв для игры (не цель, не сохраняется), но ещё доигрывает анимацию.
var is_dying: bool = false

func _begin_death() -> void:
	if is_dying:
		return
	if not (_sheet_8dir_active() and bool(sheet_bug_8dir.get("has_death"))):
		queue_free()
		return
	is_dying = true
	set_physics_process(false)
	velocity = Vector2.ZERO
	collision_layer = 0
	collision_mask = 0
	remove_from_group("graybox_enemies")
	health_bar.visible = false
	sheet_bug_8dir.visible = true
	sheet_bug_8dir.connect("death_finished", queue_free, CONNECT_ONE_SHOT)
	sheet_bug_8dir.call("play_death")
