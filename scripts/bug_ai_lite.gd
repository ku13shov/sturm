class_name BugAiLite
extends RefCounted
## Урезанный ИИ жуков по оригиналу (задание 028-lite). Чистая логика без сцены.
## Здание это Dictionary:
##   "cell": Vector2i центр здания (для окна поиска),
##   "cells": Array[Vector2i] клетки, которые здание занимает на сетке (для расстояния и клеток атаки),
##   "defense": float защита, "damage": float суммарный урон, "is_base": bool (необязательно),
##   "ai_class": int класс здания для EA() (необязательно; 7 маяк, 6 мина, 2 воздушное),
##   "hidden": bool скрытое здание (необязательно),
##   "node": Node2D (необязательно, нужен только игре).
## Что упрощено по сравнению с оригиналом и что нужно для полной версии: docs/original/bugs_ai.md.

const WINDOW_RADIUS_CELLS: int = 3
## EA(): окно карты привлекательности ±5 клеток вокруг жука (11×11).
const EA_WINDOW_RADIUS_CELLS: int = 5
const EA_MIN_WEIGHT: int = -90
const EA_BUILDING_BLOCK: int = -99
const EA_OCCUPIED_PENALTY: int = 50
const FIGHT_MIN_SEC: float = 2.0
const FIGHT_MAX_SEC: float = 4.0
## Как часто жук в режиме WALK проверяет окно (с разбросом на жука, см. scan_jitter).
const SCAN_INTERVAL_SEC: float = 0.25
## Сколько секунд жук идёт к клетке атаки, прежде чем сдаться и вернуться в WALK.
const APPROACH_TIMEOUT_SEC: float = 6.0
## Зазор между ближником и видимым контуром базы, когда он останавливается для удара (единицы карты).
## Точка прицела лежит на 20 px внутри арта, а порог остановки ближника 34 px даёт те же 14 px снаружи.
const BASE_ATTACK_GAP: float = 14.0
const NO_CELL: Vector2i = Vector2i(-1, -1)
## Сколько клеток впереди по пути считаются «перед жуком»: здание на них — обязательная цель.
const BLOCKING_AHEAD_CELLS: int = 2


## Клетка у базы для пути: минимум суммы «старт → клетка + клетка → точка края базы».
## Так жук идёт к ближайшей стороне базы почти по прямой, без крюка к угловой клетке.
static func base_goal_cell(start_cell: Vector2i, start_world: Vector2, edge_world: Vector2, candidates: Array, cell_world: Callable) -> Vector2i:
	var best: Vector2i = NO_CELL
	var best_score: float = INF
	for candidate_value: Variant in candidates:
		var candidate: Vector2i = candidate_value as Vector2i
		var candidate_world: Vector2 = cell_world.call(candidate) as Vector2
		var score: float = start_world.distance_to(candidate_world) + edge_world.distance_to(candidate_world)
		if score < best_score:
			best_score = score
			best = candidate
	return best


## Здания, центр которых лежит в окне bug_cell ± WINDOW_RADIUS_CELLS по обеим осям.
static func scan_window(bug_cell: Vector2i, buildings: Array) -> Array:
	var found: Array = []
	for building_value: Variant in buildings:
		var building: Dictionary = building_value as Dictionary
		var center: Vector2i = building.get("cell", NO_CELL) as Vector2i
		if absi(center.x - bug_cell.x) <= WINDOW_RADIUS_CELLS and absi(center.y - bug_cell.y) <= WINDOW_RADIUS_CELLS:
			found.append(building)
	return found


## Оценка «слабости» здания: защита плюс суммарный урон (меньше значит слабее).
static func weakness_score(building: Dictionary) -> float:
	return float(building.get("defense", 0.0)) + float(building.get("damage", 0.0))


## Расстояние в клетках (Чебышёв) от клетки до ближайшей клетки здания.
static func cell_distance(cell: Vector2i, building: Dictionary) -> int:
	var cells: Array = building.get("cells", []) as Array
	if cells.is_empty():
		cells = [building.get("cell", NO_CELL)]
	var best: int = 1000000
	for building_cell_value: Variant in cells:
		var building_cell: Vector2i = building_cell_value as Vector2i
		best = mini(best, maxi(absi(building_cell.x - cell.x), absi(building_cell.y - cell.y)))
	return best


## Клетки пути в пределах ahead_cells впереди жука, по порядку следования (клетка старта не входит).
## Путь в path_points сглажен, поэтому отрезки от текущей позиции до точек пути разбиваются на клетки.
static func path_cells_ahead(start_position: Vector2, path_points: Array, path_index: int, cell_of: Callable, ahead_cells: int = BLOCKING_AHEAD_CELLS) -> Array:
	var result: Array = []
	if not cell_of.is_valid() or ahead_cells <= 0:
		return result
	var start_cell: Vector2i = cell_of.call(start_position) as Vector2i
	var seen: Dictionary = {start_cell: true}
	var cursor: Vector2 = start_position
	var sample_step: float = float(MapGrid.CELL_SIZE) * 0.5
	for index: int in range(maxi(path_index, 0), path_points.size()):
		var point_value: Variant = path_points[index]
		if not (point_value is Vector2):
			continue
		var point: Vector2 = point_value as Vector2
		var step: Vector2 = point - cursor
		var length: float = step.length()
		var samples: int = maxi(int(ceil(length / maxf(sample_step, 1.0))), 1)
		for sample: int in range(1, samples + 1):
			var sample_point: Vector2 = cursor + step * (float(sample) / float(samples))
			var cell: Vector2i = cell_of.call(sample_point) as Vector2i
			if seen.has(cell):
				continue
			if result.size() >= ahead_cells:
				return result
			seen[cell] = true
			result.append(cell)
		cursor = point
	return result


## Здание на клетках пути в пределах BLOCKING_AHEAD_CELLS впереди жука: обязательная цель, сквозь него не пройти.
## Берётся здание на самой ранней клетке пути; база не считается (её жук бьёт в конце пути).
static func blocking_building(bug_position: Vector2, path_points: Array, path_index: int, buildings: Array, cell_of: Callable, ahead_cells: int = BLOCKING_AHEAD_CELLS) -> Dictionary:
	var ahead: Array = path_cells_ahead(bug_position, path_points, path_index, cell_of, ahead_cells)
	for ahead_value: Variant in ahead:
		var ahead_cell: Vector2i = ahead_value as Vector2i
		for building_value: Variant in buildings:
			var building: Dictionary = building_value as Dictionary
			if bool(building.get("is_base", false)):
				continue
			var cells: Array = building.get("cells", []) as Array
			if cells.is_empty():
				cells = [building.get("cell", NO_CELL)]
			if cells.has(ahead_cell):
				return building
	return {}


static func _center_distance_sq(cell: Vector2i, building: Dictionary) -> int:
	var center: Vector2i = building.get("cell", NO_CELL) as Vector2i
	var delta: Vector2i = center - cell
	return delta.x * delta.x + delta.y * delta.y


## true, если здание a выбирается раньше b: база (при base_priority), меньшая «защита + урон», ближе к жуку.
static func _is_better(a: Dictionary, b: Dictionary, bug_cell: Vector2i, base_priority: bool) -> bool:
	if base_priority:
		var a_base: bool = bool(a.get("is_base", false))
		var b_base: bool = bool(b.get("is_base", false))
		if a_base != b_base:
			return a_base
	var score_a: float = weakness_score(a)
	var score_b: float = weakness_score(b)
	if not is_equal_approx(score_a, score_b):
		return score_a < score_b
	var dist_a: int = _center_distance_sq(bug_cell, a)
	var dist_b: int = _center_distance_sq(bug_cell, b)
	if dist_a != dist_b:
		return dist_a < dist_b
	var cell_a: Vector2i = a.get("cell", NO_CELL) as Vector2i
	var cell_b: Vector2i = b.get("cell", NO_CELL) as Vector2i
	if cell_a.x != cell_b.x:
		return cell_a.x < cell_b.x
	return cell_a.y < cell_b.y


## Самое слабое здание среди кандидатов (минимум «защита + урон», при равенстве ближайшее к жуку).
## Пустой Dictionary, если кандидатов нет.
static func pick_weakest(candidates: Array, bug_cell: Vector2i, base_priority: bool = false) -> Dictionary:
	var best: Dictionary = {}
	for candidate_value: Variant in candidates:
		var candidate: Dictionary = candidate_value as Dictionary
		if best.is_empty() or _is_better(candidate, best, bug_cell, base_priority):
			best = candidate
	return best


## Кандидаты от самого слабого к самому сильному.
static func rank_candidates(candidates: Array, bug_cell: Vector2i, base_priority: bool = false) -> Array:
	var ranked: Array = candidates.duplicate()
	ranked.sort_custom(func(a: Variant, b: Variant) -> bool:
		return BugAiLite._is_better(a as Dictionary, b as Dictionary, bug_cell, base_priority))
	return ranked


## Здания, до которых от клетки не больше reach_cells клеток (бой: цель выбирается на каждый выстрел).
static func buildings_in_reach(bug_cell: Vector2i, buildings: Array, reach_cells: int) -> Array:
	var found: Array = []
	for building_value: Variant in buildings:
		var building: Dictionary = building_value as Dictionary
		if cell_distance(bug_cell, building) <= maxi(reach_cells, 1):
			found.append(building)
	return found


## Свободная проходимая клетка на расстоянии 1..reach_cells от клеток здания, ближайшая к жуку.
## Клетки здания и клетки из occupied (другие жуки и их цели) исключены. Нет клетки: NO_CELL.
static func pick_attack_cell(bug_cell: Vector2i, target: Dictionary, reach_cells: int, is_passable: Callable, occupied: Array, blocked: Array = []) -> Vector2i:
	var reach: int = maxi(reach_cells, 1)
	var cells: Array = target.get("cells", []) as Array
	if cells.is_empty():
		cells = [target.get("cell", NO_CELL)]
	# Клетки зазора вокруг здания на сетке заняты, но жук по ним ходит (как в classic): ими можно встать вплотную к корпусу.
	var ring: Array = target.get("ring", []) as Array
	var footprint: Dictionary = {}
	var min_cell: Vector2i = cells[0] as Vector2i
	var max_cell: Vector2i = min_cell
	for cell_value: Variant in cells:
		var cell: Vector2i = cell_value as Vector2i
		footprint[cell] = true
		min_cell = Vector2i(mini(min_cell.x, cell.x), mini(min_cell.y, cell.y))
		max_cell = Vector2i(maxi(max_cell.x, cell.x), maxi(max_cell.y, cell.y))
	var best: Vector2i = NO_CELL
	var best_score: int = 1000000000
	for y: int in range(min_cell.y - reach, max_cell.y + reach + 1):
		for x: int in range(min_cell.x - reach, max_cell.x + reach + 1):
			var candidate: Vector2i = Vector2i(x, y)
			if footprint.has(candidate):
				continue
			if cell_distance(candidate, target) > reach:
				continue
			if occupied.has(candidate) or blocked.has(candidate):
				continue
			if is_passable.is_valid() and not bool(is_passable.call(candidate)) and not ring.has(candidate):
				continue
			var delta: Vector2i = candidate - bug_cell
			var score: int = delta.x * delta.x + delta.y * delta.y
			if score < best_score:
				best_score = score
				best = candidate
	return best


## Максимум базовой защиты среди типов зданий (lc из оригинального EA(), IA()).
## Считается по BuildingRegistry, чтобы не хардкодить потолок веса.
static func max_building_defense() -> int:
	var maximum: int = 0
	for profile_value: Variant in BuildingRegistry.BUILDINGS.values():
		var profile: Dictionary = profile_value as Dictionary
		maximum = maxi(maximum, int(round(float(profile.get("defense", 0)))))
	return maximum


static func _building_ai_class(building: Dictionary) -> int:
	return int(building.get("ai_class", 0))


static func _building_cells(building: Dictionary) -> Array:
	var cells: Array = building.get("cells", []) as Array
	if cells.is_empty():
		cells = [building.get("cell", NO_CELL)]
	return cells


## Подходит ли здание как цель EA(): не скрытое, не мина (класс 6),
## воздушное (класс 2) — только если у жука есть дальний урон. База в EA() не цель.
static func _ea_building_eligible(building: Dictionary, ranged_damage: float) -> bool:
	if bool(building.get("is_base", false)):
		return false
	if bool(building.get("hidden", false)):
		return false
	var ai_class: int = _building_ai_class(building)
	if ai_class == 6:
		return false
	if ai_class == 2 and ranged_damage <= 0.0:
		return false
	return true


## Клетки зданий, которые блокируют выбор клетки атаки (−99).
## Мины и воздушные здания клетку не занимают; скрытые — хук на будущее (031c).
static func _ea_blocked_cells(buildings: Array) -> Dictionary:
	var blocked: Dictionary = {}
	for building_value: Variant in buildings:
		var building: Dictionary = building_value as Dictionary
		if bool(building.get("hidden", false)):
			# Хук 031c: скрытые здания в оригинале не перекрывают клетку в EA().
			continue
		var ai_class: int = _building_ai_class(building)
		if ai_class == 2 or ai_class == 6:
			# Хуки: воздушные здания и мины (классы 2/6) клетку не блокируют.
			continue
		for cell_value: Variant in _building_cells(building):
			if cell_value is Vector2i:
				blocked[cell_value as Vector2i] = true
	return blocked


static func _danger_at(danger_map: Variant, cell: Vector2i) -> int:
	if danger_map == null:
		return 0
	if danger_map is Callable:
		var callback: Callable = danger_map as Callable
		if callback.is_valid():
			return int(callback.call(cell))
		return 0
	if danger_map is Dictionary:
		return int((danger_map as Dictionary).get(cell, 0))
	if danger_map is Object and (danger_map as Object).has_method("danger_at"):
		return int((danger_map as Object).call("danger_at", cell))
	return 0


## Вес клетки от здания по расстоянию до края его footprint (Чебышёв до ближайшей клетки здания):
## 1 клетка — max(ближний, дальний бонус), как вложенные квадраты ±1 и ±2 в оригинале;
## 2 клетки — только дальний бонус. У 1x1 это прежние ±1/±2 вокруг центра, у 2x2 — со всех четырёх сторон.
static func _building_cell_weight(building: Dictionary, cell: Vector2i, lc: int, melee_damage: float, ranged_damage: float, ai_field14: int) -> int:
	var distance: int = cell_distance(cell, building)
	if distance > 2:
		return -1000000
	var defense: int = 0
	if ai_field14 > 0:
		defense = int(round(float(building.get("defense", 0.0))))
	var weight: int = lc - defense
	var ranged_bonus: int = int(round(4.0 * ranged_damage))
	if distance <= 1:
		var melee_bonus: int = int(round(4.0 * melee_damage))
		return weight + maxi(melee_bonus, ranged_bonus)
	return weight + ranged_bonus


## Карта привлекательности EA() (оригинал C.java:4855-5128):
## локальное окно 11×11 вокруг жука -> Dictionary { Vector2i: int вес }.
## meal/ranged damage — урон жука с учётом уровня; ai_field14 — параметр rA[14]
## (0/10 — безрассудный: защита не вычитается у 0, опасность >>1, d²<<1;
## 20 — осторожный: защита вычитается, полная опасность и обычный штраф расстояния).
## danger_map: BugDangerMap, Callable(cell)->int или Dictionary {cell: int}.
static func attack_map(bug_cell: Vector2i, buildings: Array, melee_damage: float, ranged_damage: float, ai_field14: int, lc: int = -1, danger_map: Variant = null, occupied: Array = []) -> Dictionary:
	var ceiling: int = lc if lc >= 0 else max_building_defense()
	var weights: Dictionary = {}
	for dy: int in range(-EA_WINDOW_RADIUS_CELLS, EA_WINDOW_RADIUS_CELLS + 1):
		for dx: int in range(-EA_WINDOW_RADIUS_CELLS, EA_WINDOW_RADIUS_CELLS + 1):
			weights[bug_cell + Vector2i(dx, dy)] = EA_MIN_WEIGHT
	for building_value: Variant in buildings:
		var building: Dictionary = building_value as Dictionary
		if not _ea_building_eligible(building, ranged_damage):
			continue
		# Хук 031a: маяк (класс 7) в оригинале добавляет приманку силе·(R²−d²); маяков в игре нет.
		var footprint: Array = _building_cells(building)
		var min_cell: Vector2i = footprint[0] as Vector2i
		var max_cell: Vector2i = min_cell
		for footprint_value: Variant in footprint:
			if footprint_value is Vector2i:
				var footprint_cell: Vector2i = footprint_value as Vector2i
				min_cell = Vector2i(mini(min_cell.x, footprint_cell.x), mini(min_cell.y, footprint_cell.y))
				max_cell = Vector2i(maxi(max_cell.x, footprint_cell.x), maxi(max_cell.y, footprint_cell.y))
		for y: int in range(min_cell.y - 2, max_cell.y + 3):
			for x: int in range(min_cell.x - 2, max_cell.x + 3):
				var cell: Vector2i = Vector2i(x, y)
				if not weights.has(cell):
					continue
				var candidate: int = _building_cell_weight(building, cell, ceiling, melee_damage, ranged_damage, ai_field14)
				if candidate > int(weights[cell]):
					weights[cell] = candidate
	var blocked: Dictionary = _ea_blocked_cells(buildings)
	for cell_value: Variant in blocked.keys():
		var blocked_cell: Vector2i = cell_value as Vector2i
		if weights.has(blocked_cell):
			weights[blocked_cell] = EA_BUILDING_BLOCK
	for cell_value: Variant in weights.keys():
		var cell: Vector2i = cell_value as Vector2i
		if blocked.has(cell):
			continue
		var value: int = int(weights[cell])
		var danger: int = _danger_at(danger_map, cell)
		if ai_field14 < 20:
			danger >>= 1
		value -= danger
		var delta: Vector2i = cell - bug_cell
		var distance_sq: int = delta.x * delta.x + delta.y * delta.y
		if ai_field14 < 20:
			distance_sq <<= 1
		value -= distance_sq >> 3
		weights[cell] = value
	# Штраф занятых клеток (чужие жуки и их назначения) — после опасности и расстояния, как в оригинале.
	for occupied_value: Variant in occupied:
		if occupied_value is Vector2i:
			var occupied_cell: Vector2i = occupied_value as Vector2i
			if weights.has(occupied_cell):
				weights[occupied_cell] = int(weights[occupied_cell]) - EA_OCCUPIED_PENALTY
	return weights


## Дальность удара для выбора цели возле выбранной клетки: 2 у жуков с дальним уроном, 1 у чисто ближних.
## Клетка ±2 у ближнего жука остаётся в карте EA(), но целью для подхода не считается:
## бить с неё он не может, и жук зря уходил бы на кольцо и разворачивался (лишние развороты).
static func _ea_attack_reach(ranged_damage: float) -> int:
	return 2 if ranged_damage > 0.0 else 1


static func _target_building_for_cell(cell: Vector2i, buildings: Array, lc: int, melee_damage: float, ranged_damage: float, ai_field14: int) -> Dictionary:
	var best: Dictionary = {}
	var best_weight: int = -1000000
	var best_weakness: float = INF
	var reach: int = _ea_attack_reach(ranged_damage)
	for building_value: Variant in buildings:
		var building: Dictionary = building_value as Dictionary
		if not _ea_building_eligible(building, ranged_damage):
			continue
		if cell_distance(cell, building) > reach:
			continue
		var candidate_weight: int = _building_cell_weight(building, cell, lc, melee_damage, ranged_damage, ai_field14)
		if candidate_weight <= -1000000:
			continue
		var candidate_weakness: float = weakness_score(building)
		if candidate_weight > best_weight or (candidate_weight == best_weight and candidate_weakness < best_weakness):
			best_weight = candidate_weight
			best_weakness = candidate_weakness
			best = building
	return best


static func _fallback_near_last_building(buildings: Array, ranged_damage: float, is_passable: Callable, occupied_set: Dictionary, blocked: Dictionary, rng: RandomNumberGenerator) -> Vector2i:
	var last_suitable: Dictionary = {}
	for building_value: Variant in buildings:
		var building: Dictionary = building_value as Dictionary
		if _ea_building_eligible(building, ranged_damage):
			last_suitable = building
	if last_suitable.is_empty():
		return NO_CELL
	var center: Vector2i = last_suitable.get("cell", NO_CELL) as Vector2i
	for radius: int in range(0, 9):
		var candidates: Array[Vector2i] = []
		for dy: int in range(-radius, radius + 1):
			for dx: int in range(-radius, radius + 1):
				if radius > 0 and maxi(absi(dx), absi(dy)) != radius:
					continue
				var cell: Vector2i = center + Vector2i(dx, dy)
				if blocked.has(cell) or occupied_set.has(cell):
					continue
				if is_passable.is_valid() and not bool(is_passable.call(cell)):
					continue
				candidates.append(cell)
		if not candidates.is_empty():
			if rng != null and candidates.size() > 1:
				return candidates[rng.randi_range(0, candidates.size() - 1)]
			return candidates[0]
	return NO_CELL


## Выбор клетки атаки по карте EA(). Возвращает Dictionary:
##   "cell": Vector2i лучшая свободная проходимая клетка (NO_CELL, если вес ≤ 0),
##   "weight": int её вес, "building": Dictionary цель рядом с клеткой,
##   "to_path": bool (вес ≤ 0 — вернуться к движению по пути),
##   "fallback_cell": Vector2i случайная проходимая клетка у последнего подходящего здания.
## occupied — клетки чужих жуков и их назначения (штраф −50 в attack_map);
## standing — клетки, где чужие жуки стоят сейчас (их нельзя выбирать; если пусто, берётся occupied).
## При равенстве весов клетка выбирается случайно через rng (сид волны/симулятора).
static func pick_attack_cell_ea(bug_cell: Vector2i, buildings: Array, melee_damage: float, ranged_damage: float, ai_field14: int, is_passable: Callable, occupied: Array, danger_map: Variant = null, rng: RandomNumberGenerator = null, lc: int = -1, standing: Array = []) -> Dictionary:
	var ceiling: int = lc if lc >= 0 else max_building_defense()
	var blocked: Dictionary = _ea_blocked_cells(buildings)
	var occupied_set: Dictionary = {}
	for occupied_value: Variant in occupied:
		if occupied_value is Vector2i:
			occupied_set[occupied_value as Vector2i] = true
	var standing_set: Dictionary = {}
	var standing_source: Array = standing if not standing.is_empty() else occupied
	for standing_value: Variant in standing_source:
		if standing_value is Vector2i:
			standing_set[standing_value as Vector2i] = true
	var weights: Dictionary = attack_map(bug_cell, buildings, melee_damage, ranged_damage, ai_field14, ceiling, danger_map, occupied)
	var best_weight: int = -1000000000
	var has_candidate: bool = false
	# Клетки с весом > 0 по уровням веса: если у лучшей клетки нет доступной цели,
	# пробуем следующую по весу, а не бросаем атаку (031a-fix).
	var buckets: Dictionary = {}
	for dy: int in range(-EA_WINDOW_RADIUS_CELLS, EA_WINDOW_RADIUS_CELLS + 1):
		for dx: int in range(-EA_WINDOW_RADIUS_CELLS, EA_WINDOW_RADIUS_CELLS + 1):
			var cell: Vector2i = bug_cell + Vector2i(dx, dy)
			if blocked.has(cell) or standing_set.has(cell):
				continue
			if is_passable.is_valid() and not bool(is_passable.call(cell)):
				continue
			has_candidate = true
			var weight: int = int(weights.get(cell, EA_MIN_WEIGHT))
			if weight > best_weight:
				best_weight = weight
			if weight > 0:
				if not buckets.has(weight):
					buckets[weight] = []
				(buckets[weight] as Array).append(cell)
	if not has_candidate:
		return {"cell": NO_CELL, "weight": best_weight, "building": {}, "to_path": true, "fallback_cell": NO_CELL}
	if not buckets.is_empty():
		var weight_levels: Array = buckets.keys()
		weight_levels.sort()
		weight_levels.reverse()
		for weight_value: Variant in weight_levels:
			var group: Array = buckets[weight_value] as Array
			while not group.is_empty():
				var pick_index: int = 0
				if group.size() > 1 and rng != null:
					pick_index = rng.randi_range(0, group.size() - 1)
				var chosen: Vector2i = group[pick_index] as Vector2i
				group.remove_at(pick_index)
				var building: Dictionary = _target_building_for_cell(chosen, buildings, ceiling, melee_damage, ranged_damage, ai_field14)
				if building.is_empty():
					continue
				return {"cell": chosen, "weight": int(weight_value), "building": building, "to_path": false, "fallback_cell": NO_CELL}
	var fallback: Vector2i = _fallback_near_last_building(buildings, ranged_damage, is_passable, occupied_set, blocked, rng)
	return {"cell": NO_CELL, "weight": best_weight, "building": {}, "to_path": true, "fallback_cell": fallback}


## Выбор цели и клетки атаки: слабейшее здание окна, у которого нашлась свободная клетка;
## если у самого слабого свободной клетки нет, пробуем следующее по слабости.
## Возвращает {"building": Dictionary, "cell": Vector2i} или пустой Dictionary.
static func choose_target(bug_cell: Vector2i, buildings: Array, reach_cells: int, is_passable: Callable, occupied: Array, base_priority: bool = false) -> Dictionary:
	var window: Array = scan_window(bug_cell, buildings)
	var bodies: Array = []
	for other_value: Variant in buildings:
		bodies.append_array((other_value as Dictionary).get("cells", []) as Array)
	for building_value: Variant in rank_candidates(window, bug_cell, base_priority):
		var building: Dictionary = building_value as Dictionary
		var attack_cell: Vector2i = pick_attack_cell(bug_cell, building, reach_cells, is_passable, occupied, bodies)
		if attack_cell != NO_CELL:
			return {"building": building, "cell": attack_cell}
	return {}


static func roll_fight_duration(rng: RandomNumberGenerator) -> float:
	return rng.randf_range(FIGHT_MIN_SEC, FIGHT_MAX_SEC)
