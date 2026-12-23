class_name BugAiLiteTests
extends Node

const BUG_SCENE: PackedScene = preload("res://scenes/graybox/graybox_bug.tscn")
const PROJECTILE_SCRIPT: Script = preload("res://scripts/bug_projectile.gd")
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
			"cell_center_local": Callable(self, "center"),
			"cell_of_local": Callable(self, "cell_of")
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


func _spawn_ai_bug(cell: Vector2i, base_dummy: Node2D, fake: FakeEnv, enemy_id: int = 70) -> GrayboxBug:
	var bug: GrayboxBug = BUG_SCENE.instantiate() as GrayboxBug
	bug.enemy_id = enemy_id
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


static func _test_cell_world(cell: Vector2i) -> Vector2:
	return Vector2(cell) * 32.0 + Vector2(16.0, 16.0)


static func _test_cell_of(position: Vector2) -> Vector2i:
	return Vector2i(floori(position.x / 32.0), floori(position.y / 32.0))


func test_blocking_building_on_path_ahead_two_cells() -> void:
	var bug_position: Vector2 = _test_cell_world(Vector2i(5, 5))
	var path_points: Array[Vector2] = [bug_position, _test_cell_world(Vector2i(20, 5))]
	var cell_of: Callable = Callable(self, "_test_cell_of")
	var cell_7: Dictionary = _building(Vector2i(7, 5), 5.0, 4.0)
	var cell_8: Dictionary = _building(Vector2i(8, 5), 5.0, 4.0)
	var off_path: Dictionary = _building(Vector2i(7, 7), 5.0, 4.0)
	var base_on_path: Dictionary = _building(Vector2i(7, 5), 0.0, 0.0, true)
	assert(BugAiLite.blocking_building(bug_position, path_points, 0, [cell_8, cell_7], cell_of) == cell_7)
	assert(BugAiLite.blocking_building(bug_position, path_points, 0, [cell_8], cell_of).is_empty())
	assert(BugAiLite.blocking_building(bug_position, path_points, 0, [off_path], cell_of).is_empty())
	assert(BugAiLite.blocking_building(bug_position, path_points, 0, [base_on_path], cell_of).is_empty())
	# Ближняя клетка впереди: первое здание по ходу пути.
	var cell_6: Dictionary = _building(Vector2i(6, 5), 5.0, 4.0)
	assert(BugAiLite.blocking_building(bug_position, path_points, 0, [cell_7, cell_6], cell_of) == cell_6)


func test_blocking_building_on_path_is_mandatory_target() -> void:
	var fake: FakeEnv = FakeEnv.new()
	var base_dummy: DummyBuilding = _spawn_dummy(fake.center(Vector2i(60, 5)), 1000.0)
	var blocking_tower: DummyBuilding = _spawn_dummy(fake.center(Vector2i(7, 5)), 100.0)
	var weak_tower: DummyBuilding = _spawn_dummy(fake.center(Vector2i(5, 7)), 3.0)
	fake.buildings = [
		{"node": blocking_tower, "cell": Vector2i(7, 5), "cells": [Vector2i(7, 5)], "defense": 50.0, "damage": 10.0, "is_base": false},
		{"node": weak_tower, "cell": Vector2i(5, 7), "cells": [Vector2i(5, 7)], "defense": 0.0, "damage": 0.0, "is_base": false},
		{"node": base_dummy, "cell": Vector2i(60, 5), "cells": [Vector2i(60, 5)], "defense": 25.0, "damage": 0.0, "is_base": true}
	]
	var bug: GrayboxBug = _spawn_ai_bug(Vector2i(5, 5), base_dummy, fake)
	var base_path: Array[Vector2] = [fake.center(Vector2i(5, 5)), fake.center(Vector2i(20, 5))]
	bug.set_path(base_path)
	await get_tree().process_frame
	var approached: bool = await _wait_until(func() -> bool: return bug.ai_state == GrayboxBug.AiState.APPROACH, 80)
	assert(approached)
	assert(bug.ai_target == blocking_tower)
	assert(bug.ai_target_is_blocking)
	var fighting: bool = await _wait_until(func() -> bool: return bug.ai_state == GrayboxBug.AiState.FIGHT, 300)
	assert(fighting)
	var hit: bool = await _wait_until(func() -> bool: return not blocking_tower.damage_calls.is_empty(), 200)
	assert(hit)
	assert(weak_tower.damage_calls.is_empty())
	assert(bug.global_position.x < blocking_tower.global_position.x)
	bug.queue_free()
	blocking_tower.queue_free()
	weak_tower.queue_free()
	base_dummy.queue_free()
	await get_tree().process_frame


func test_base_goal_cell_picks_nearest_visible_edge_side() -> void:
	var center: Vector2 = _test_cell_world(Vector2i(20, 20))
	var candidates: Array = []
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if dx != 0 or dy != 0:
				candidates.append(Vector2i(20 + dx, 20 + dy))
	var cell_world: Callable = Callable(self, "_test_cell_world")
	var right: Vector2i = BugAiLite.base_goal_cell(Vector2i(30, 20), _test_cell_world(Vector2i(30, 20)), center + Vector2(40.0, 0.0), candidates, cell_world)
	var left: Vector2i = BugAiLite.base_goal_cell(Vector2i(10, 20), _test_cell_world(Vector2i(10, 20)), center + Vector2(-40.0, 0.0), candidates, cell_world)
	var top: Vector2i = BugAiLite.base_goal_cell(Vector2i(20, 10), _test_cell_world(Vector2i(20, 10)), center + Vector2(0.0, -40.0), candidates, cell_world)
	var bottom: Vector2i = BugAiLite.base_goal_cell(Vector2i(20, 30), _test_cell_world(Vector2i(20, 30)), center + Vector2(0.0, 40.0), candidates, cell_world)
	assert(right == Vector2i(21, 20))
	assert(left == Vector2i(19, 20))
	assert(top == Vector2i(20, 19))
	assert(bottom == Vector2i(20, 21))
	assert(BugAiLite.base_goal_cell(Vector2i(30, 20), center, center, [], cell_world) == BugAiLite.NO_CELL)


func test_base_attack_edge_geometry() -> void:
	var base: GrayboxBase = GrayboxBase.new()
	base.position = Vector2(200.0, 300.0)
	base.set_attack_edge_rect(Rect2(-40.0, -30.0, 80.0, 60.0))
	assert(base.attack_edge_set)
	assert(base.attack_edge_point_global(Vector2(400.0, 300.0)) == Vector2(240.0, 300.0))
	assert(base.attack_edge_point_global(Vector2(0.0, 0.0)) == Vector2(160.0, 270.0))
	assert(is_equal_approx(base.attack_edge_distance_global(Vector2(390.0, 300.0)), 150.0))
	assert(is_equal_approx(base.attack_edge_distance_global(Vector2(0.0, 0.0)), Vector2(160.0, 270.0).distance_to(Vector2(0.0, 0.0))))
	assert(is_equal_approx(base.attack_edge_distance_global(Vector2(210.0, 300.0)), 0.0))
	base.free()


func test_base_attack_edge_polygon_cuts_empty_corners() -> void:
	var base: GrayboxBase = GrayboxBase.new()
	base.position = Vector2.ZERO
	base.set_attack_edge_rect(Rect2(-40.0, -60.0, 80.0, 90.0))
	base.set_attack_edge_polygon(PackedVector2Array([Vector2(-10.0, -60.0), Vector2(10.0, -60.0), Vector2(40.0, -20.0), Vector2(40.0, 30.0), Vector2(-40.0, 30.0), Vector2(-40.0, -20.0)]))
	# Точка над левым верхним углом прямоугольника: по прямоугольнику это 0 px, по контуру купол далеко.
	var corner_point: Vector2 = Vector2(-38.0, -58.0)
	assert(base.attack_edge_distance_global(corner_point) > 10.0)
	assert(base.attack_edge_distance_global(Vector2(0.0, 0.0)) == 0.0)
	assert(base.attack_edge_distance_global(Vector2(0.0, -74.0)) > 13.9 and base.attack_edge_distance_global(Vector2(0.0, -74.0)) < 14.1)
	assert(base.attack_edge_point_global(Vector2(0.0, -74.0)).is_equal_approx(Vector2(0.0, -60.0)))
	base.free()


func test_far_point_on_ray_through_vertex_is_outside_base_hull() -> void:
	var base: GrayboxBase = GrayboxBase.new()
	base.position = Vector2.ZERO
	var hull: PackedVector2Array = PackedVector2Array()
	var slice_script: GDScript = load("res://scripts/graybox_vertical_slice.gd")
	for point: Vector2 in slice_script.get_script_constant_map()["BASE_VISIBLE_HULL"]:
		hull.append(point + GrayboxBase.VISUAL_OFFSET)
	base.set_attack_edge_rect(Rect2(-70.0, -142.0, 140.0, 193.0))
	base.set_attack_edge_polygon(Geometry2D.convex_hull(hull))
	# Далёкая точка, которую Geometry2D.is_point_in_polygon считал внутренней (035).
	var far_point: Vector2 = Vector2(-70.0, -444.0)
	assert(base.attack_edge_distance_global(far_point) > 250.0)
	assert(base.attack_edge_point_global(far_point) != far_point)
	assert(is_equal_approx(base.attack_edge_distance_global(GrayboxBase.VISUAL_OFFSET), 0.0))
	base.free()


func test_base_footprint_diamond_differs_from_hull_and_falls_back() -> void:
	var base: GrayboxBase = GrayboxBase.new()
	base.position = Vector2(200.0, 300.0)
	assert(not base.has_attack_footprint())
	var hull: PackedVector2Array = PackedVector2Array([Vector2(0.0, -142.0), Vector2(60.0, 40.0), Vector2(-60.0, 40.0)])
	base.set_attack_edge_rect(Rect2(-60.0, -142.0, 120.0, 182.0))
	base.set_attack_edge_polygon(hull)
	# Без ромба фолбэк на контур арта.
	assert(is_equal_approx(base.attack_footprint_distance_global(Vector2(200.0, 100.0)), base.attack_edge_distance_global(Vector2(200.0, 100.0))))
	assert(base.attack_footprint_point_global(Vector2(200.0, 100.0)).is_equal_approx(base.attack_edge_point_global(Vector2(200.0, 100.0))))
	base.set_attack_footprint_polygon(PackedVector2Array([Vector2(0.0, -34.0), Vector2(66.0, 8.0), Vector2(0.0, 50.0), Vector2(-66.0, 8.0)]))
	assert(base.has_attack_footprint())
	# Сверху ромб (задний край на -34) дальше от точки, чем верхушка купола (-142).
	var above: Vector2 = Vector2(200.0, 100.0)
	assert(is_equal_approx(base.attack_footprint_distance_global(above), 166.0))
	assert(is_equal_approx(base.attack_edge_distance_global(above), 58.0))
	assert(base.attack_footprint_distance_global(above) > base.attack_edge_distance_global(above) + 100.0)
	assert(base.attack_footprint_point_global(above).is_equal_approx(Vector2(200.0, 266.0)))
	# Внутри ромба расстояние 0, ближайшая точка — сама точка.
	var inside: Vector2 = Vector2(210.0, 305.0)
	assert(is_equal_approx(base.attack_footprint_distance_global(inside), 0.0))
	assert(base.attack_footprint_point_global(inside) == inside)
	assert(is_equal_approx(base.attack_footprint_distance_global(Vector2(200.0, 350.0)), 0.0))
	# Сбоку — боковой угол ромба.
	var right: Vector2 = Vector2(400.0, 308.0)
	assert(base.attack_footprint_point_global(right).is_equal_approx(Vector2(266.0, 308.0)))
	assert(is_equal_approx(base.attack_footprint_distance_global(right), 134.0))
	base.free()


func test_melee_base_uses_footprint_and_ranged_keeps_hull() -> void:
	var fake: FakeEnv = FakeEnv.new()
	var base: GrayboxBase = GrayboxBase.new()
	base.position = Vector2(500.0, 500.0)
	base.set_attack_edge_rect(Rect2(-40.0, -60.0, 80.0, 90.0))
	base.set_attack_edge_polygon(PackedVector2Array([Vector2(0.0, -60.0), Vector2(40.0, 30.0), Vector2(-40.0, 30.0)]))
	base.set_attack_footprint_polygon(PackedVector2Array([Vector2(0.0, -34.0), Vector2(66.0, 8.0), Vector2(0.0, 50.0), Vector2(-66.0, 8.0)]))
	var diamond_top: Vector2 = Vector2(500.0, 466.0)
	var melee: GrayboxBug = _spawn_ai_bug(Vector2i(0, 0), base, fake)
	melee.target = base
	assert(melee.range_cells == 1)
	# Точка внутри контура купола (до края арта 0 px), но в 14 px над ромбом: ближник уже достаёт.
	melee.global_position = diamond_top + Vector2(0.0, -14.0)
	assert(is_equal_approx(base.attack_edge_distance_global(melee.global_position), 0.0))
	assert(melee._lite_base_in_reach())
	assert(melee._lite_base_aim_global().is_equal_approx(diamond_top))
	assert(melee._lite_base_walk_point().is_equal_approx(diamond_top))
	# 15 px над ромбом: порог 14 px не пройден, хотя до края арта всё ещё 0 px.
	melee.global_position = diamond_top + Vector2(0.0, -15.0)
	assert(not melee._lite_base_in_reach())
	# Сбоку ближник меряет до бокового угла ромба (566,508).
	var diamond_right: Vector2 = Vector2(566.0, 508.0)
	melee.global_position = diamond_right + Vector2(13.0, 0.0)
	assert(melee._lite_base_in_reach())
	assert(melee._lite_base_aim_global().is_equal_approx(diamond_right))

	var eye: GrayboxBug = _spawn_ai_bug(Vector2i(0, 0), base, fake, 72)
	eye.target = base
	assert(eye.range_cells == 2)
	# Дальник по-прежнему от контура арта: верхушка купола (500,440), дистанция 150 px.
	var hull_top: Vector2 = Vector2(500.0, 440.0)
	eye.global_position = hull_top + Vector2(0.0, -149.0)
	assert(eye._lite_base_in_reach())
	assert(eye._lite_base_aim_global().is_equal_approx(hull_top))
	eye.global_position = hull_top + Vector2(0.0, -151.0)
	assert(not eye._lite_base_in_reach())

	melee.queue_free()
	eye.queue_free()
	await get_tree().process_frame
	base.free()


func _has_projectile(parent: Node) -> bool:
	for child: Node in parent.get_children():
		if child.get_script() == PROJECTILE_SCRIPT and not child.is_queued_for_deletion():
			return true
	return false


## 035: если цель-база в FIGHT оказалась дальше радиуса удара, выстрел отменён, жук возвращается в WALK.
func test_far_base_shot_is_cancelled_and_bug_returns_to_walk() -> void:
	var fake: FakeEnv = FakeEnv.new()
	var base_dummy: DummyBuilding = _spawn_dummy(fake.center(Vector2i(40, 20)), 1000.0)
	fake.buildings = [
		{"node": base_dummy, "cell": Vector2i(40, 20), "cells": [Vector2i(40, 20)], "defense": 25.0, "damage": 0.0, "is_base": true}
	]
	var eye: GrayboxBug = _spawn_ai_bug(Vector2i(5, 20), base_dummy, fake, 72)
	await get_tree().process_frame
	eye.set_physics_process(false)
	assert(eye.range_cells == 2)
	var far_distance: float = eye.global_position.distance_to(base_dummy.global_position) / eye.map_scale()
	assert(far_distance > eye.attack_reach() + 100.0)
	var far_signals: Array[int] = [0]
	eye.far_shot_cancelled.connect(func() -> void: far_signals[0] += 1)
	# Принудительно ставим сбойную ситуацию: FIGHT с базой-целью, когда до неё далеко.
	eye.ai_target = base_dummy
	eye.ai_target_is_blocking = true
	eye.target = base_dummy
	eye._ai_fight_remaining = 2.0
	eye.attack_cooldown = 0.0
	eye.ai_state = GrayboxBug.AiState.FIGHT
	eye._lite_fight_shot()
	assert(eye.far_shots_cancelled == 1)
	assert(far_signals[0] == 1)
	assert(eye.ai_state == GrayboxBug.AiState.WALK)
	assert(eye.target == base_dummy)
	assert(eye.ai_target == null)
	assert(not eye.ai_target_is_blocking)
	assert(base_dummy.damage_calls.is_empty())
	assert(is_equal_approx(base_dummy.health, 1000.0))
	assert(not _has_projectile(eye.get_parent()))
	# Жук снова в WALK и не стреляет.
	for _i: int in 30:
		await get_tree().physics_frame
	assert(base_dummy.damage_calls.is_empty())
	assert(not _has_projectile(eye.get_parent()))
	assert(eye.far_shots_cancelled == 1)
	eye.queue_free()
	base_dummy.queue_free()
	await get_tree().process_frame


func test_lite_base_reach_from_visible_edge_for_melee_and_ranged() -> void:
	var fake: FakeEnv = FakeEnv.new()
	var base: GrayboxBase = GrayboxBase.new()
	base.position = Vector2(500.0, 500.0)
	base.set_attack_edge_rect(Rect2(-40.0, -30.0, 80.0, 60.0))
	var edge_right: Vector2 = base.attack_edge_point_global(Vector2(900.0, 500.0))
	var melee: GrayboxBug = _spawn_ai_bug(Vector2i(0, 0), base, fake)
	melee.target = base
	assert(melee.range_cells == 1)
	melee.global_position = edge_right + Vector2(13.0, 0.0)
	assert(melee._lite_base_in_reach())
	assert(melee._lite_base_aim_global() == edge_right)
	melee.global_position = edge_right + Vector2(15.0, 0.0)
	assert(not melee._lite_base_in_reach())

	var eye: GrayboxBug = _spawn_ai_bug(Vector2i(0, 0), base, fake, 72)
	eye.target = base
	assert(eye.range_cells == 2)
	assert(is_equal_approx(eye.attack_reach(), 150.0))
	eye.global_position = edge_right + Vector2(149.0, 0.0)
	assert(eye._lite_base_in_reach())
	assert(eye._lite_base_aim_global() == edge_right)
	eye.global_position = edge_right + Vector2(151.0, 0.0)
	assert(not eye._lite_base_in_reach())

	melee.queue_free()
	eye.queue_free()
	await get_tree().process_frame
	base.free()
