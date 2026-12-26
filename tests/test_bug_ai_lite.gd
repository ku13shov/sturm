class_name BugAiLiteTests
extends Node

const BUG_SCENE: PackedScene = preload("res://scenes/graybox/graybox_bug.tscn")
const PROJECTILE_SCRIPT: Script = preload("res://scripts/bug_projectile.gd")
const LASER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_laser_tower.tscn")
const ENERGY_SCENE: PackedScene = preload("res://scenes/graybox/graybox_energy_station.tscn")
const GAME_SCENE: PackedScene = preload("res://scenes/gameplay/graybox_vertical_slice.tscn")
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


func _ea_building(cell: Vector2i, defense: float, ai_class: int = 0, hidden: bool = false, is_base: bool = false) -> Dictionary:
	return {"cell": cell, "cells": [cell], "defense": defense, "damage": 0.0, "ai_class": ai_class, "hidden": hidden, "is_base": is_base}


func test_ea_weak_building_has_higher_weight_when_field14_positive() -> void:
	var bug_cell: Vector2i = Vector2i(10, 10)
	var weak: Dictionary = _ea_building(Vector2i(12, 10), 5.0)
	var strong: Dictionary = _ea_building(Vector2i(8, 10), 20.0)
	var weights: Dictionary = BugAiLite.attack_map(bug_cell, [weak, strong], 3.0, 0.0, 20)
	var weak_weight: int = int(weights[Vector2i(11, 10)])
	var strong_weight: int = int(weights[Vector2i(9, 10)])
	assert(weak_weight > strong_weight)
	assert(weak_weight == 32)
	assert(strong_weight == 17)
	assert(BugAiLite.max_building_defense() == 25)
	# При ai_field14 = 0 защита здания не вычитается.
	var reckless: Dictionary = BugAiLite.attack_map(bug_cell, [weak, strong], 3.0, 0.0, 0)
	assert(int(reckless[Vector2i(11, 10)]) == int(reckless[Vector2i(9, 10)]))
	assert(int(reckless[Vector2i(11, 10)]) == 37)
	# При 10 защита уже учитывается, но опасность и расстояние — как у «безрассудного».
	var middle: Dictionary = BugAiLite.attack_map(bug_cell, [weak, strong], 3.0, 0.0, 10)
	assert(int(middle[Vector2i(11, 10)]) > int(middle[Vector2i(9, 10)]))


func test_ea_danger_penalty_halved_when_field14_below_20() -> void:
	var bug_cell: Vector2i = Vector2i(10, 10)
	var building: Dictionary = _ea_building(Vector2i(10, 8), 5.0)
	var target_cell: Vector2i = Vector2i(10, 9)
	var danger: Dictionary = {target_cell: 20}
	var careful_clear: Dictionary = BugAiLite.attack_map(bug_cell, [building], 3.0, 0.0, 20)
	var careful_fire: Dictionary = BugAiLite.attack_map(bug_cell, [building], 3.0, 0.0, 20, -1, danger)
	var reckless_clear: Dictionary = BugAiLite.attack_map(bug_cell, [building], 3.0, 0.0, 10)
	var reckless_fire: Dictionary = BugAiLite.attack_map(bug_cell, [building], 3.0, 0.0, 10, -1, danger)
	assert(int(careful_fire[target_cell]) < int(careful_clear[target_cell]))
	assert(int(reckless_fire[target_cell]) < int(reckless_clear[target_cell]))
	assert(int(careful_clear[target_cell]) - int(careful_fire[target_cell]) == 20)
	assert(int(reckless_clear[target_cell]) - int(reckless_fire[target_cell]) == 10)


func test_ea_occupied_cell_is_penalized_and_not_chosen() -> void:
	var bug_cell: Vector2i = Vector2i(10, 10)
	var building: Dictionary = _ea_building(Vector2i(12, 10), 5.0)
	var occupied_cell: Vector2i = Vector2i(11, 10)
	var passable: Callable = Callable(self, "_all_passable")
	var clear_weights: Dictionary = BugAiLite.attack_map(bug_cell, [building], 3.0, 0.0, 20)
	var occupied_weights: Dictionary = BugAiLite.attack_map(bug_cell, [building], 3.0, 0.0, 20, -1, null, [occupied_cell])
	assert(int(occupied_weights[occupied_cell]) == int(clear_weights[occupied_cell]) - BugAiLite.EA_OCCUPIED_PENALTY)
	var choice: Dictionary = BugAiLite.pick_attack_cell_ea(bug_cell, [building], 3.0, 0.0, 20, passable, [occupied_cell])
	assert(not bool(choice.get("to_path", true)))
	assert(choice["cell"] != occupied_cell)
	assert(choice["cell"] != BugAiLite.NO_CELL)
	var occupied: Array[Vector2i] = [occupied_cell]
	assert(BugAiLite.cell_distance(choice["cell"] as Vector2i, building) <= 2)
	assert((occupied as Array).has(choice["cell"]) == false)


func test_ea_all_weights_non_positive_returns_to_path() -> void:
	var bug_cell: Vector2i = Vector2i(10, 10)
	var tough: Dictionary = _ea_building(Vector2i(12, 10), 100.0)
	var passable: Callable = Callable(self, "_all_passable")
	var choice: Dictionary = BugAiLite.pick_attack_cell_ea(bug_cell, [tough], 0.0, 0.0, 20, passable, [])
	assert(bool(choice.get("to_path", false)))
	assert(choice["cell"] == BugAiLite.NO_CELL)
	assert(int(choice["weight"]) <= 0)
	assert(choice["fallback_cell"] != BugAiLite.NO_CELL)
	var empty_choice: Dictionary = BugAiLite.pick_attack_cell_ea(bug_cell, [], 0.0, 0.0, 20, passable, [])
	assert(bool(empty_choice.get("to_path", false)))
	assert(empty_choice["cell"] == BugAiLite.NO_CELL)
	# База не цель EA(), её клетки заняты (−99).
	var base: Dictionary = _ea_building(Vector2i(12, 10), 25.0, 4, false, true)
	var base_choice: Dictionary = BugAiLite.pick_attack_cell_ea(bug_cell, [base], 3.0, 0.0, 20, passable, [])
	assert(bool(base_choice.get("to_path", true)))
	assert(base_choice["cell"] == BugAiLite.NO_CELL)


func test_ea_tie_break_is_deterministic_by_seed() -> void:
	var bug_cell: Vector2i = Vector2i(10, 10)
	var building: Dictionary = _ea_building(Vector2i(13, 10), 5.0)
	var passable: Callable = Callable(self, "_all_passable")
	var rng_a: RandomNumberGenerator = RandomNumberGenerator.new()
	rng_a.seed = 424242
	var rng_b: RandomNumberGenerator = RandomNumberGenerator.new()
	rng_b.seed = 424242
	var first: Dictionary = BugAiLite.pick_attack_cell_ea(bug_cell, [building], 3.0, 0.0, 20, passable, [], null, rng_a)
	var second: Dictionary = BugAiLite.pick_attack_cell_ea(bug_cell, [building], 3.0, 0.0, 20, passable, [], null, rng_b)
	assert(not bool(first.get("to_path", true)))
	assert(first["cell"] == second["cell"])
	assert(int(first["weight"]) == int(second["weight"]))
	var seen_cells: Dictionary = {}
	for seed_value: int in range(1, 12):
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = seed_value
		var picked: Dictionary = BugAiLite.pick_attack_cell_ea(bug_cell, [building], 3.0, 0.0, 20, passable, [], null, rng)
		seen_cells[picked["cell"]] = true
	assert(seen_cells.size() > 1)


func test_ea_hooks_skip_hidden_and_class6_and_air_for_melee() -> void:
	var bug_cell: Vector2i = Vector2i(10, 10)
	var hidden: Dictionary = _ea_building(Vector2i(11, 10), 0.0, 0, true)
	var mine: Dictionary = _ea_building(Vector2i(11, 9), 0.0, 6)
	var air: Dictionary = _ea_building(Vector2i(11, 11), 0.0, 2)
	var weights: Dictionary = BugAiLite.attack_map(bug_cell, [hidden, mine, air], 3.0, 0.0, 20)
	assert(int(weights[Vector2i(11, 10)]) <= 0)
	assert(int(weights[Vector2i(12, 10)]) <= 0)
	# Воздушное здание становится целью только с дальним уроном.
	var ranged_weights: Dictionary = BugAiLite.attack_map(bug_cell, [air], 0.0, 8.0, 20)
	assert(int(ranged_weights[Vector2i(12, 11)]) > 0)


func test_danger_map_radius_and_line_blocking() -> void:
	var danger: BugDangerMap = BugDangerMap.new()
	var blockers: Dictionary = {
		Vector2i(5, 5): 1,
		Vector2i(6, 5): 2
	}
	var rocks: Dictionary = {Vector2i(4, 5): true}
	var center: Vector2 = Vector2(5.5, 5.5) * CELL
	var sources: Array = [{
		"cell": Vector2i(5, 5),
		"center": center,
		"range_px": 3.5 * CELL,
		"power": 7,
		"owner": 1
	}]
	danger.rebuild(
		10,
		10,
		sources,
		func(cell: Vector2i) -> bool: return rocks.has(cell),
		func(cell: Vector2i) -> int: return int(blockers.get(cell, -1))
	)
	# Своя клетка не блокирует луч, клетка в радиусе получает мощь башни.
	assert(danger.danger_at(Vector2i(5, 5)) == 7)
	assert(danger.danger_at(Vector2i(5, 3)) == 7)
	# Другое здание на линии перекрывает клетку за собой.
	assert(danger.danger_at(Vector2i(7, 5)) == 0)
	# Скала (ядро) тоже перекрывает линию.
	assert(danger.danger_at(Vector2i(3, 5)) == 0)
	# Внутри круга 3.5 клетки (по вертикали 3 клетки), вне круга (4 клетки и диагональ (3,3)) — нет.
	assert(danger.danger_at(Vector2i(5, 2)) == 7)
	assert(danger.danger_at(Vector2i(5, 1)) == 0)
	assert(danger.danger_at(Vector2i(7, 7)) == 7)
	assert(danger.danger_at(Vector2i(8, 8)) == 0)
	assert(danger.danger_at(Vector2i(2, 2)) == 0)
	assert(danger.danger_at(Vector2i(9, 5)) == 0)
	assert(danger.danger_at(Vector2i(-1, 0)) == 0)
	# Обесточенная башня (powered == false) опасности не даёт.
	var unpowered: Array = [{
		"cell": Vector2i(5, 5),
		"center": center,
		"range_px": 3.5 * CELL,
		"power": 7,
		"owner": 1,
		"powered": false
	}]
	var version_before: int = danger.version
	danger.rebuild(10, 10, unpowered, func(_cell: Vector2i) -> bool: return false, func(_cell: Vector2i) -> int: return -1)
	assert(danger.danger_at(Vector2i(5, 5)) == 0)
	assert(danger.danger_at(Vector2i(5, 3)) == 0)
	assert(danger.version > version_before)
	# После пересчёта без башен карта пустая.
	version_before = danger.version
	danger.rebuild(10, 10, [], func(_cell: Vector2i) -> bool: return false, func(_cell: Vector2i) -> int: return -1)
	assert(danger.danger_at(Vector2i(5, 5)) == 0)
	assert(danger.version > version_before)


## 031a-fix: радиус опасности — круг по range_px() башни от центра здания, а не клетки radius_value.
func test_danger_map_circle_matches_tower_range_px() -> void:
	var tower: GrayboxTower = LASER_SCENE.instantiate() as GrayboxTower
	get_tree().root.add_child(tower)
	await get_tree().process_frame
	tower.combat_enabled = false
	var range_px: float = tower.range_px()
	assert(is_equal_approx(range_px, 180.0))
	var danger: BugDangerMap = BugDangerMap.new()
	var center: Vector2 = Vector2(10.5, 10.5) * CELL
	var sources: Array = [{
		"cell": Vector2i(10, 10),
		"center": center,
		"range_px": range_px,
		"power": 5,
		"owner": 1
	}]
	var no_rock: Callable = func(_cell: Vector2i) -> bool: return false
	var no_building: Callable = func(_cell: Vector2i) -> int: return -1
	danger.rebuild(32, 32, sources, no_rock, no_building)
	# 5 клеток = 160 px <= 180, 6 клеток = 192 px > 180.
	assert(danger.danger_at(Vector2i(15, 10)) == 5)
	assert(danger.danger_at(Vector2i(16, 10)) == 0)
	# Круг, а не квадрат: диагональ (3,3) клетки = 135.8 px в круге, (4,4) = 181.0 px уже вне.
	assert(danger.danger_at(Vector2i(13, 13)) == 5)
	assert(danger.danger_at(Vector2i(14, 14)) == 0)
	# Бонус радиуса увеличивает range_px(), и карта следует за ним.
	tower.set_research_bonus(1.0, 0.0, 0.0)
	var widened: float = tower.range_px()
	assert(is_equal_approx(widened, 210.0))
	sources[0]["range_px"] = widened
	danger.rebuild(32, 32, sources, no_rock, no_building)
	assert(danger.danger_at(Vector2i(16, 10)) == 5)
	assert(danger.danger_at(Vector2i(17, 10)) == 0)
	tower.queue_free()
	await get_tree().process_frame


## 031a-fix: здание 2x2 в EA() весит по расстоянию от края footprint, а не от левой верхней клетки.
func test_ea_two_by_two_building_weight_from_footprint_edge() -> void:
	var big_cells: Array = [Vector2i(10, 10), Vector2i(11, 10), Vector2i(10, 11), Vector2i(11, 11)]
	var big: Dictionary = {"cell": Vector2i(10, 10), "cells": big_cells, "defense": 5.0, "damage": 0.0}
	# 1 клетка от края: ближний И дальний бонус (берётся максимум), 2 клетки: только дальний.
	for side_cell: Vector2i in [Vector2i(9, 10), Vector2i(12, 10), Vector2i(10, 9), Vector2i(10, 12)]:
		assert(BugAiLite.cell_distance(side_cell, big) == 1)
		assert(BugAiLite._building_cell_weight(big, side_cell, 25, 10.0, 2.0, 20) == 60)
	for outer_cell: Vector2i in [Vector2i(8, 10), Vector2i(13, 10), Vector2i(10, 8), Vector2i(10, 13)]:
		assert(BugAiLite.cell_distance(outer_cell, big) == 2)
		assert(BugAiLite._building_cell_weight(big, outer_cell, 25, 10.0, 2.0, 20) == 28)
	# Дальнобойный жук (ближний урон 0) тоже получает дальний бонус на клетке в 1 клетке от края.
	assert(BugAiLite._building_cell_weight(big, Vector2i(9, 10), 25, 0.0, 8.0, 20) == 52)
	assert(BugAiLite._building_cell_weight(big, Vector2i(12, 10), 25, 0.0, 8.0, 20) == 52)
	assert(BugAiLite._building_cell_weight(big, Vector2i(13, 10), 25, 0.0, 8.0, 20) == 52)
	# attack_map обходит footprint 2x2: клетки справа и снизу на расстоянии 2 получают дальний бонус.
	var weights: Dictionary = BugAiLite.attack_map(Vector2i(10, 10), [big], 10.0, 2.0, 20)
	assert(int(weights[Vector2i(8, 10)]) == 28)
	assert(int(weights[Vector2i(13, 10)]) == 27)  # 28 - штраф расстояния от жука (9 >> 3)
	assert(int(weights[Vector2i(10, 13)]) == 27)
	assert(int(weights[Vector2i(13, 11)]) == 27)
	# Со всех четырёх сторон жук выбирает соседнюю с footprint клетку с одинаковым весом.
	var passable: Callable = Callable(self, "_all_passable")
	var starts: Array[Vector2i] = [Vector2i(8, 10), Vector2i(13, 10), Vector2i(10, 8), Vector2i(10, 13)]
	var expected_weights: Array[int] = []
	for start: Vector2i in starts:
		var choice: Dictionary = BugAiLite.pick_attack_cell_ea(start, [big], 3.0, 0.0, 20, passable, [])
		assert(not bool(choice.get("to_path", true)))
		assert(choice.get("building") == big)
		assert(BugAiLite.cell_distance(choice["cell"] as Vector2i, big) == 1)
		assert(int(choice["weight"]) == 32)
		expected_weights.append(int(choice["weight"]))
	for weight: int in expected_weights:
		assert(weight == expected_weights[0])


## 031a-fix: если у лучшей клетки нет доступной цели (building пустой), берётся следующая по весу.
func test_ea_best_cell_without_target_falls_to_next_weight() -> void:
	var passable_fake: FakeEnv = FakeEnv.new()
	var high: Dictionary = _ea_building(Vector2i(12, 10), 5.0)
	var low: Dictionary = _ea_building(Vector2i(10, 12), 20.0)
	# Вокруг сильного по весу здания все клетки на расстоянии 1 непроходимы: остаются только клетки ±2
	# с весом 20, но ближний жук с них ударить не может.
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			passable_fake.blocked[Vector2i(12 + dx, 10 + dy)] = true
	var choice: Dictionary = BugAiLite.pick_attack_cell_ea(
		Vector2i(10, 10), [high, low], 3.0, 0.0, 20, Callable(passable_fake, "passable"), []
	)
	assert(not bool(choice.get("to_path", true)))
	assert(choice.get("building") == low)
	assert(BugAiLite.cell_distance(choice["cell"] as Vector2i, low) <= 1)
	# Клетка (10,11) рядом с low одновременно лежит на расстоянии 2 от high, поэтому вес карты 20, а не 17.
	assert(int(choice["weight"]) == 20)


## 031a-fix: интеграция со срезом — обесточенный лазер не даёт опасности и имеет урон/атаку 0.
func test_unpowered_laser_has_no_danger_and_zero_damage() -> void:
	var scene: GrayboxVerticalSlice = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	get_tree().root.add_child(scene)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var base_cell: Vector2i = scene._cell_from_position(scene.base.position)
	var cell: Vector2i = Vector2i(-1, -1)
	for offset: Vector2i in [Vector2i(5, 0), Vector2i(-5, 0), Vector2i(0, 5), Vector2i(0, -5)]:
		var candidate: Vector2i = base_cell + offset
		if scene.grid.is_buildable(candidate):
			cell = candidate
			break
	assert(cell.x >= 0)
	var laser: GrayboxLaserTower = LASER_SCENE.instantiate() as GrayboxLaserTower
	laser.building_id = 157
	laser.position = scene._building_world_position(cell, 157)
	scene.towers.add_child(laser)
	await get_tree().physics_frame
	assert(not laser.powered)
	scene._invalidate_bug_danger_map()
	var danger_map: BugDangerMap = scene._bug_ai_danger_map()
	assert(danger_map.danger_at(cell) == 0)
	assert(danger_map.danger_at(cell + Vector2i(1, 0)) == 0)
	var buildings: Array = scene._bug_ai_buildings()
	var laser_entry: Dictionary = _building_entry_for_node(buildings, laser)
	assert(not laser_entry.is_empty())
	assert(is_equal_approx(float(laser_entry.get("damage", -1.0)), 0.0))
	assert(is_equal_approx(float(laser_entry.get("attack", -1.0)), 0.0))
	# Живая энергостанция включает лазер: _refresh_power() помечает карту грязной, опасность и урон возвращаются.
	var station: GrayboxEnergyStation = ENERGY_SCENE.instantiate() as GrayboxEnergyStation
	station.building_id = 151
	station.position = scene._building_world_position(Vector2i(5, 5), 151)
	scene.towers.add_child(station)
	await get_tree().physics_frame
	laser._refresh_power()
	assert(laser.powered)
	assert(scene._bug_danger_dirty)
	assert(scene._bug_ai_danger_map().danger_at(cell) > 0)
	await get_tree().physics_frame
	buildings = scene._bug_ai_buildings()
	laser_entry = _building_entry_for_node(buildings, laser)
	assert(float(laser_entry.get("damage", 0.0)) > 0.0)
	assert(float(laser_entry.get("attack", 0.0)) > 0.0)
	# Питание пропало (станция обнулена): _refresh_power() снова помечает карту грязной и убирает опасность.
	station.health = 0.0
	laser._refresh_power()
	assert(not laser.powered)
	assert(scene._bug_danger_dirty)
	assert(scene._bug_ai_danger_map().danger_at(cell) == 0)
	scene.queue_free()
	await get_tree().process_frame


func _building_entry_for_node(buildings: Array, node: Node) -> Dictionary:
	for building_value: Variant in buildings:
		var building: Dictionary = building_value as Dictionary
		if building.get("node") == node:
			return building
	return {}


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


## 031b: пара «лидер — последователь» для проверки группы без волнового менеджера.
## Лидер обездвижен (свой путь задаётся тестом), последователь идёт по его точке.
func _empty_path(_from_global: Vector2, _target: Node2D) -> Variant:
	var empty: Array[Vector2] = []
	return empty


func _spawn_follower_pair(fake: FakeEnv, base_dummy: Node2D, leader_cell: Vector2i, follower_cell: Vector2i) -> Array[GrayboxBug]:
	var leader: GrayboxBug = _spawn_ai_bug(leader_cell, base_dummy, fake)
	var follower: GrayboxBug = _spawn_ai_bug(follower_cell, base_dummy, fake)
	leader.set_physics_process(false)
	leader.set_path_provider(Callable(self, "_empty_path"))
	follower.set_path_provider(Callable(self, "_empty_path"))
	leader.group_id = 3
	leader.group_index = 0
	follower.group_id = 3
	follower.group_index = 1
	follower.leader_id = leader.get_instance_id()
	follower.follow_offset_local = Vector2(4.0, -3.0)
	return [leader, follower]


func test_group_follower_detaches_when_building_in_window() -> void:
	var fake: FakeEnv = FakeEnv.new()
	var base_dummy: DummyBuilding = _spawn_dummy(fake.center(Vector2i(60, 5)), 1000.0)
	var tower: DummyBuilding = _spawn_dummy(fake.center(Vector2i(8, 5)), 100.0)
	fake.buildings = [
		{"node": tower, "cell": Vector2i(8, 5), "cells": [Vector2i(8, 5)], "defense": 5.0, "damage": 4.0, "is_base": false},
		{"node": base_dummy, "cell": Vector2i(60, 5), "cells": [Vector2i(60, 5)], "defense": 25.0, "damage": 0.0, "is_base": true}
	]
	var pair: Array[GrayboxBug] = _spawn_follower_pair(fake, base_dummy, Vector2i(0, 5), Vector2i(5, 5))
	var leader: GrayboxBug = pair[0]
	var follower: GrayboxBug = pair[1]
	var leader_path: Array[Vector2] = [fake.center(Vector2i(0, 5)), fake.center(Vector2i(20, 5))]
	leader.set_path(leader_path)
	await get_tree().process_frame
	var detached: bool = await _wait_until(func() -> bool: return follower.leader_id == 0, 80)
	assert(detached)
	assert(follower.ai_state != GrayboxBug.AiState.WALK)
	assert(follower.ai_target == tower)
	# Отцепленный последователь строит свой путь к зданию (клетка атаки из EA()), а не идёт за лидером.
	assert(follower.ai_attack_cell != BugAiLite.NO_CELL)
	leader.queue_free()
	follower.queue_free()
	tower.queue_free()
	base_dummy.queue_free()
	await get_tree().process_frame


func test_group_follower_detaches_when_leader_died_without_new_leader() -> void:
	var fake: FakeEnv = FakeEnv.new()
	var base_dummy: DummyBuilding = _spawn_dummy(fake.center(Vector2i(60, 5)), 1000.0)
	fake.buildings = [
		{"node": base_dummy, "cell": Vector2i(60, 5), "cells": [Vector2i(60, 5)], "defense": 25.0, "damage": 0.0, "is_base": true}
	]
	var pair: Array[GrayboxBug] = _spawn_follower_pair(fake, base_dummy, Vector2i(10, 5), Vector2i(5, 5))
	var leader: GrayboxBug = pair[0]
	var follower: GrayboxBug = pair[1]
	leader.set_path([fake.center(Vector2i(10, 5)), fake.center(Vector2i(20, 5))])
	await get_tree().process_frame
	assert(follower.leader_id == leader.get_instance_id())
	# Лидер погиб, нового не назначили: последователь становится самостоятельным и строит свой путь.
	leader.health = 0.0
	var detached: bool = await _wait_until(func() -> bool: return follower.leader_id == 0, 30)
	assert(detached)
	assert(follower.ai_state == GrayboxBug.AiState.WALK)
	assert(follower.path_target == base_dummy)
	leader.queue_free()
	follower.queue_free()
	base_dummy.queue_free()
	await get_tree().process_frame


func test_group_follower_detaches_when_leader_line_blocked_by_rock() -> void:
	var fake: FakeEnv = FakeEnv.new()
	var base_dummy: DummyBuilding = _spawn_dummy(fake.center(Vector2i(60, 5)), 1000.0)
	fake.buildings = [
		{"node": base_dummy, "cell": Vector2i(60, 5), "cells": [Vector2i(60, 5)], "defense": 25.0, "damage": 0.0, "is_base": true}
	]
	var pair: Array[GrayboxBug] = _spawn_follower_pair(fake, base_dummy, Vector2i(10, 5), Vector2i(5, 5))
	var leader: GrayboxBug = pair[0]
	var follower: GrayboxBug = pair[1]
	leader.set_path([fake.center(Vector2i(10, 5)), fake.center(Vector2i(20, 5))])
	fake.blocked[Vector2i(7, 5)] = true
	await get_tree().process_frame
	assert(not follower._group_follow_line_passable(leader))
	var detached: bool = await _wait_until(func() -> bool: return follower.leader_id == 0, 80)
	assert(detached)
	assert(follower.ai_state == GrayboxBug.AiState.WALK)
	assert(follower.path_target == base_dummy)
	# Без скалы на прямой последователь остаётся в группе.
	fake.blocked.erase(Vector2i(7, 5))
	assert(follower._group_follow_line_passable(leader))
	leader.queue_free()
	follower.queue_free()
	base_dummy.queue_free()
	await get_tree().process_frame


func test_group_follower_blocking_building_is_mandatory_target() -> void:
	var fake: FakeEnv = FakeEnv.new()
	var base_dummy: DummyBuilding = _spawn_dummy(fake.center(Vector2i(60, 5)), 1000.0)
	var blocking_tower: DummyBuilding = _spawn_dummy(fake.center(Vector2i(7, 5)), 100.0)
	var weak_tower: DummyBuilding = _spawn_dummy(fake.center(Vector2i(5, 7)), 3.0)
	fake.buildings = [
		{"node": blocking_tower, "cell": Vector2i(7, 5), "cells": [Vector2i(7, 5)], "defense": 50.0, "damage": 10.0, "is_base": false},
		{"node": weak_tower, "cell": Vector2i(5, 7), "cells": [Vector2i(5, 7)], "defense": 0.0, "damage": 0.0, "is_base": false},
		{"node": base_dummy, "cell": Vector2i(60, 5), "cells": [Vector2i(60, 5)], "defense": 25.0, "damage": 0.0, "is_base": true}
	]
	var pair: Array[GrayboxBug] = _spawn_follower_pair(fake, base_dummy, Vector2i(10, 5), Vector2i(5, 5))
	var leader: GrayboxBug = pair[0]
	var follower: GrayboxBug = pair[1]
	leader.set_path([fake.center(Vector2i(10, 5)), fake.center(Vector2i(20, 5))])
	await get_tree().process_frame
	var detached: bool = await _wait_until(func() -> bool: return follower.leader_id == 0, 80)
	assert(detached)
	assert(follower.ai_target == blocking_tower)
	assert(follower.ai_target_is_blocking)
	assert(follower.ai_state == GrayboxBug.AiState.APPROACH or follower.ai_state == GrayboxBug.AiState.FIGHT)
	leader.queue_free()
	follower.queue_free()
	blocking_tower.queue_free()
	weak_tower.queue_free()
	base_dummy.queue_free()
	await get_tree().process_frame
