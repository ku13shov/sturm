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
const NO_CELL: Vector2i = Vector2i(-1, -1)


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
