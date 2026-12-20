class_name BugAiLiteTests
extends Node

const BUG_SCENE: PackedScene = preload("res://scenes/graybox/graybox_bug.tscn")
const CELL: float = 32.0


class DummyBuilding:
	extends Node2D

	var health: float = 100.0
	var damage_calls: Array[float] = []

	func take_damage(amount: float) -> void:
		damage_calls.append(amount)
		health = maxf(health - amount, 0.0)


## Подмена слоя игры: клетки 32 px, рамка родителя совпадает с глобальной.
class FakeEnv:
	extends RefCounted

	var buildings: Array = []
	var blocked: Dictionary = {}
	var occupied: Array[Vector2i] = []

	func env(bug: GrayboxBug) -> Dictionary:
		var alive: Array = []
		for building_value: Variant in buildings:
			var building: Dictionary = building_value as Dictionary
			var node: Node2D = building["node"] as Node2D
			if is_instance_valid(node) and float(node.get("health")) > 0.0:
				alive.append(building)
		return {
			"bug_cell": cell_of(bug.global_position),
			"buildings": alive,
			"occupied": occupied,
			"is_passable": Callable(self, "passable"),
			"cell_center_local": Callable(self, "center")
		}

	func passable(cell: Vector2i) -> bool:
		return not blocked.has(cell)

	func center(cell: Vector2i) -> Vector2:
		return Vector2(cell) * 32.0 + Vector2(16.0, 16.0)

	func cell_of(position: Vector2) -> Vector2i:
		return Vector2i(floori(position.x / 32.0), floori(position.y / 32.0))

	func path(_from_global: Vector2, _cell: Vector2i) -> Variant:
		var empty: Array[Vector2] = []
		return empty


func _building(cell: Vector2i, defense: float, damage: float, is_base: bool = false) -> Dictionary:
	return {"cell": cell, "cells": [cell], "defense": defense, "damage": damage, "is_base": is_base}


func _all_passable(_cell: Vector2i) -> bool:
	return true


func test_scan_window_edges() -> void:
	var bug_cell: Vector2i = Vector2i(10, 10)
	var inside_corner: Dictionary = _building(Vector2i(13, 13), 0.0, 0.0)
	var inside_negative: Dictionary = _building(Vector2i(7, 7), 0.0, 0.0)
	var outside_x: Dictionary = _building(Vector2i(14, 10), 0.0, 0.0)
	var outside_y: Dictionary = _building(Vector2i(10, 6), 0.0, 0.0)
	var found: Array = BugAiLite.scan_window(bug_cell, [inside_corner, inside_negative, outside_x, outside_y])
	assert(found.size() == 2)
	assert(found.has(inside_corner))
	assert(found.has(inside_negative))
	assert(not found.has(outside_x))
	assert(not found.has(outside_y))
	assert(BugAiLite.WINDOW_RADIUS_CELLS == 3)


func test_pick_weakest_by_defense_plus_damage_then_distance() -> void:
	var bug_cell: Vector2i = Vector2i(10, 10)
	var strong: Dictionary = _building(Vector2i(11, 10), 25.0, 0.0)
	var weak: Dictionary = _building(Vector2i(13, 10), 10.0, 4.0)
	var middle: Dictionary = _building(Vector2i(12, 10), 10.0, 8.0)
	assert(BugAiLite.pick_weakest([strong, weak, middle], bug_cell) == weak)
	assert(BugAiLite.pick_weakest([], bug_cell).is_empty())
	# Равные суммы: ближе к жуку.
	var near_equal: Dictionary = _building(Vector2i(11, 12), 10.0, 4.0)
	var far_equal: Dictionary = _building(Vector2i(13, 12), 10.0, 4.0)
	assert(BugAiLite.pick_weakest([far_equal, near_equal], bug_cell) == near_equal)
	# Приоритет базы выключен по умолчанию и включается параметром.
	var base_building: Dictionary = _building(Vector2i(12, 12), 25.0, 0.0, true)
	assert(BugAiLite.pick_weakest([base_building, weak], bug_cell) == weak)
	assert(BugAiLite.pick_weakest([base_building, weak], bug_cell, true) == base_building)


func test_pick_attack_cell_rules() -> void:
	var target: Dictionary = _building(Vector2i(10, 10), 0.0, 0.0)
	var bug_cell: Vector2i = Vector2i(5, 10)
	var passable: Callable = Callable(self, "_all_passable")
	var melee_cell: Vector2i = BugAiLite.pick_attack_cell(bug_cell, target, 1, passable, [])
	assert(melee_cell == Vector2i(9, 10))
	assert(BugAiLite.cell_distance(melee_cell, target) == 1)

	var ranged_cell: Vector2i = BugAiLite.pick_attack_cell(bug_cell, target, 2, passable, [])
	assert(ranged_cell == Vector2i(8, 10))
	var ranged_distance: int = BugAiLite.cell_distance(ranged_cell, target)
	assert(ranged_distance >= 1 and ranged_distance <= 2)

	# Занятые клетки обходятся.
	var occupied: Array[Vector2i] = [Vector2i(9, 10)]
	var other_cell: Vector2i = BugAiLite.pick_attack_cell(bug_cell, target, 1, passable, occupied)
	assert(other_cell != Vector2i(9, 10) and other_cell != BugAiLite.NO_CELL)
	assert(BugAiLite.cell_distance(other_cell, target) == 1)

	# Все 8 соседей заняты: для ближнего нет клетки.
	var all_neighbours: Array[Vector2i] = []
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if dx != 0 or dy != 0:
				all_neighbours.append(Vector2i(10 + dx, 10 + dy))
	assert(BugAiLite.pick_attack_cell(bug_cell, target, 1, passable, all_neighbours) == BugAiLite.NO_CELL)
	# Для дальнего остаётся кольцо на расстоянии 2.
	var far_cell: Vector2i = BugAiLite.pick_attack_cell(bug_cell, target, 2, passable, all_neighbours)
	assert(far_cell != BugAiLite.NO_CELL)
	assert(BugAiLite.cell_distance(far_cell, target) == 2)

	# Непроходимые клетки не берутся; если проходимых нет, результат (-1, -1).
	var fake: FakeEnv = FakeEnv.new()
	for dy: int in range(-2, 3):
		for dx: int in range(-2, 3):
			fake.blocked[Vector2i(10 + dx, 10 + dy)] = true
	assert(BugAiLite.pick_attack_cell(bug_cell, target, 2, Callable(fake, "passable"), []) == BugAiLite.NO_CELL)
	# Клетки самого здания не выдаются, даже если проходимы.
	var big: Dictionary = {"cell": Vector2i(10, 10), "cells": [Vector2i(10, 10), Vector2i(11, 10), Vector2i(10, 11), Vector2i(11, 11)], "defense": 0.0, "damage": 0.0}
	var big_cell: Vector2i = BugAiLite.pick_attack_cell(Vector2i(10, 10), big, 1, passable, [])
	assert(not (big["cells"] as Array).has(big_cell))
	assert(BugAiLite.cell_distance(big_cell, big) == 1)


func test_melee_stands_on_clearance_ring_next_to_body() -> void:
	var ring: Array[Vector2i] = []
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			ring.append(Vector2i(10 + dx, 10 + dy))
	var target: Dictionary = {"cell": Vector2i(10, 10), "cells": [Vector2i(10, 10)], "ring": ring, "defense": 0.0, "damage": 0.0}
	var fake: FakeEnv = FakeEnv.new()
	for cell: Vector2i in ring:
		fake.blocked[cell] = true
	# Зазор непроходим на сетке, но вплотную к корпусу встать можно.
	var cell_next_to_body: Vector2i = BugAiLite.pick_attack_cell(Vector2i(5, 10), target, 1, Callable(fake, "passable"), [])
	assert(cell_next_to_body == Vector2i(9, 10))
	# Клетка зазора, на которой стоит корпус другого здания, не берётся.
	var other_body: Dictionary = {"cell": Vector2i(9, 10), "cells": [Vector2i(9, 10)], "defense": 0.0, "damage": 0.0}
	var choice: Dictionary = BugAiLite.choose_target(Vector2i(7, 10), [target, other_body], 1, Callable(fake, "passable"), [])
	assert(not choice.is_empty())
	assert((choice["cell"] as Vector2i) != Vector2i(9, 10))


func test_choose_target_falls_through_to_next_weakest() -> void:
	var bug_cell: Vector2i = Vector2i(10, 10)
	var weak: Dictionary = _building(Vector2i(12, 10), 1.0, 1.0)
	var strong: Dictionary = _building(Vector2i(10, 12), 20.0, 5.0)
	var fake: FakeEnv = FakeEnv.new()
	# У самого слабого все соседние клетки непроходимы.
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			fake.blocked[Vector2i(12 + dx, 10 + dy)] = true
	var choice: Dictionary = BugAiLite.choose_target(bug_cell, [weak, strong], 1, Callable(fake, "passable"), [])
	assert(not choice.is_empty())
	assert(choice["building"] == strong)
	assert(BugAiLite.cell_distance(choice["cell"] as Vector2i, strong) == 1)
	assert(BugAiLite.choose_target(Vector2i(30, 30), [weak, strong], 1, Callable(fake, "passable"), []).is_empty())


func test_roll_fight_duration_range_and_mean() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 20281219
	var total: float = 0.0
	for _i: int in 1000:
		var value: float = BugAiLite.roll_fight_duration(rng)
		assert(value >= 2.0 and value <= 4.0)
		total += value
	var mean: float = total / 1000.0
	assert(mean > 2.85 and mean < 3.15)


func _spawn_dummy(position: Vector2, health: float) -> DummyBuilding:
	var dummy: DummyBuilding = DummyBuilding.new()
	dummy.position = position
	dummy.health = health
	get_tree().root.add_child(dummy)
	return dummy


func _spawn_ai_bug(cell: Vector2i, base_dummy: Node2D, fake: FakeEnv) -> GrayboxBug:
	var bug: GrayboxBug = BUG_SCENE.instantiate() as GrayboxBug
	bug.enemy_id = 70
	bug.position = fake.center(cell)
	get_tree().root.add_child(bug)
	bug.target = base_dummy
	bug.enable_ai_lite(Callable(fake, "env"), Callable(fake, "path"))
	return bug


func _wait_until(condition: Callable, max_frames: int) -> bool:
	for _i: int in max_frames:
		if bool(condition.call()):
			return true
		await get_tree().physics_frame
	return bool(condition.call())


func test_classic_bug_has_no_lite_ai() -> void:
	var bug: GrayboxBug = BUG_SCENE.instantiate() as GrayboxBug
	get_tree().root.add_child(bug)
	await get_tree().process_frame
	assert(not bug.ai_env_provider.is_valid())
	assert(bug.ai_state == GrayboxBug.AiState.WALK)
	bug.queue_free()
	await get_tree().process_frame


func test_bug_passes_tower_outside_window_without_turning() -> void:
	var fake: FakeEnv = FakeEnv.new()
	var base_dummy: DummyBuilding = _spawn_dummy(fake.center(Vector2i(40, 5)), 1000.0)
	var far_tower: DummyBuilding = _spawn_dummy(fake.center(Vector2i(5, 12)), 100.0)
	fake.buildings = [
		{"node": far_tower, "cell": Vector2i(5, 12), "cells": [Vector2i(5, 12)], "defense": 5.0, "damage": 4.0, "is_base": false},
		{"node": base_dummy, "cell": Vector2i(40, 5), "cells": [Vector2i(40, 5)], "defense": 25.0, "damage": 0.0, "is_base": true}
	]
	var bug: GrayboxBug = _spawn_ai_bug(Vector2i(5, 5), base_dummy, fake)
	await get_tree().process_frame
	var start: Vector2 = bug.global_position
	for _i: int in 90:
		await get_tree().physics_frame
	assert(bug.ai_state == GrayboxBug.AiState.WALK)
	assert(absf(bug.global_position.y - start.y) < 4.0)
	assert(bug.global_position.x > start.x + 10.0)
	assert(far_tower.damage_calls.is_empty())
	bug.queue_free()
	far_tower.queue_free()
	base_dummy.queue_free()
	await get_tree().process_frame


func test_bug_approaches_fights_and_returns_to_walk_after_tower_dies() -> void:
	var fake: FakeEnv = FakeEnv.new()
	var base_dummy: DummyBuilding = _spawn_dummy(fake.center(Vector2i(60, 5)), 1000.0)
	var tower: DummyBuilding = _spawn_dummy(fake.center(Vector2i(8, 5)), 9.0)
	fake.buildings = [
		{"node": tower, "cell": Vector2i(8, 5), "cells": [Vector2i(8, 5)], "defense": 5.0, "damage": 4.0, "is_base": false},
		{"node": base_dummy, "cell": Vector2i(60, 5), "cells": [Vector2i(60, 5)], "defense": 25.0, "damage": 0.0, "is_base": true}
	]
	var bug: GrayboxBug = _spawn_ai_bug(Vector2i(5, 5), base_dummy, fake)
	await get_tree().process_frame

	var approached: bool = await _wait_until(func() -> bool: return bug.ai_state == GrayboxBug.AiState.APPROACH, 40)
	assert(approached)
	assert(bug.ai_target == tower)
	assert(BugAiLite.cell_distance(bug.ai_attack_cell, fake.buildings[0] as Dictionary) == 1)

	var fighting: bool = await _wait_until(func() -> bool: return bug.ai_state == GrayboxBug.AiState.FIGHT, 300)
	assert(fighting)

	var hit: bool = await _wait_until(func() -> bool: return not tower.damage_calls.is_empty(), 200)
	assert(hit)

	var back_to_walk: bool = await _wait_until(func() -> bool: return tower.health <= 0.0 and bug.ai_state == GrayboxBug.AiState.WALK, 900)
	assert(back_to_walk)
	assert(bug.target == base_dummy)
	assert(bug.ai_attack_cell == BugAiLite.NO_CELL)
	assert(is_instance_valid(bug))

	var x_after_kill: float = bug.global_position.x
	for _i: int in 60:
		await get_tree().physics_frame
	assert(bug.global_position.x > x_after_kill + 5.0)

	bug.queue_free()
	tower.queue_free()
	base_dummy.queue_free()
	await get_tree().process_frame


func test_bug_does_not_take_cell_occupied_by_another_bug() -> void:
	var fake: FakeEnv = FakeEnv.new()
	var base_dummy: DummyBuilding = _spawn_dummy(fake.center(Vector2i(60, 5)), 1000.0)
	var tower: DummyBuilding = _spawn_dummy(fake.center(Vector2i(8, 5)), 100.0)
	fake.buildings = [
		{"node": tower, "cell": Vector2i(8, 5), "cells": [Vector2i(8, 5)], "defense": 5.0, "damage": 4.0, "is_base": false}
	]
	fake.occupied = [Vector2i(7, 5)]
	var bug: GrayboxBug = _spawn_ai_bug(Vector2i(5, 5), base_dummy, fake)
	await get_tree().process_frame
	var approached: bool = await _wait_until(func() -> bool: return bug.ai_state == GrayboxBug.AiState.APPROACH, 40)
	assert(approached)
	assert(bug.ai_attack_cell != Vector2i(7, 5))
	assert(BugAiLite.cell_distance(bug.ai_attack_cell, fake.buildings[0] as Dictionary) == 1)
	bug.queue_free()
	tower.queue_free()
	base_dummy.queue_free()
	await get_tree().process_frame
