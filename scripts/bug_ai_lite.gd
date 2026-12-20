class_name BugAiLite
extends RefCounted
## Урезанный ИИ жуков по оригиналу (задание 028-lite). Чистая логика без сцены.
## Здание это Dictionary:
##   "cell": Vector2i центр здания (для окна поиска),
##   "cells": Array[Vector2i] клетки, которые здание занимает на сетке (для расстояния и клеток атаки),
##   "defense": float защита, "damage": float суммарный урон, "is_base": bool (необязательно),
##   "node": Node2D (необязательно, нужен только игре).
## Что упрощено по сравнению с оригиналом и что нужно для полной версии: docs/original/bugs_ai.md.

const WINDOW_RADIUS_CELLS: int = 3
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
