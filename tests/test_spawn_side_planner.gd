class_name SpawnSidePlannerTests
extends Node

const PLANNER_SCRIPT: Script = preload("res://scripts/spawn_side_planner.gd")

func _make_planner(seed_value: int) -> RefCounted:
	var planner = PLANNER_SCRIPT.new()
	planner.setup(seed_value, 25)
	return planner

static func _side_distance(a: int, b: int) -> int:
	var diff: int = absi(a - b)
	return mini(diff, 4 - diff)

func _used_sides(planner, cycles: Array[int]) -> Array[int]:
	var used: Array[int] = []
	for cycle_index: int in cycles:
		var plan: Dictionary = planner.cycle_plan(cycle_index)
		for wave: Array in plan["waves"] as Array:
			for item: Dictionary in wave:
				var side: int = int(item["side"])
				if not used.has(side):
					used.append(side)
	return used

func test_cycles_1_to_3_have_single_main_side() -> void:
	var planner = _make_planner(20261219)
	for cycle_index: int in range(0, 3):
		var plan: Dictionary = planner.cycle_plan(cycle_index)
		assert((plan["active_sides"] as Array).size() == 1)
		for wave: Array in plan["waves"] as Array:
			assert(wave.size() == 1)
			assert(int((wave[0] as Dictionary)["side"]) == planner.main_side)

func test_cycles_4_to_6_have_two_sides_and_both_used() -> void:
	var planner = _make_planner(20261219)
	for cycle_index: int in range(3, 6):
		var plan: Dictionary = planner.cycle_plan(cycle_index)
		assert((plan["active_sides"] as Array).size() == 2)
	var used: Array[int] = _used_sides(planner, [3, 4, 5])
	assert(used.size() == 2)
	assert(used.has(planner.main_side))

func test_opened_ec_is_adjacent_for_stage_3_2_1() -> void:
	var planner = _make_planner(4242)
	var plan: Dictionary = planner.cycle_plan(3)
	var active: Array = plan["active_sides"] as Array
	assert(active.size() == 2)
	var ec_side: int = int(active[1])
	assert(_side_distance(planner.main_side, ec_side) == 1)

func test_cycles_10_to_12_have_three_sides() -> void:
	var planner = _make_planner(777)
	for cycle_index: int in range(9, 12):
		var plan: Dictionary = planner.cycle_plan(cycle_index)
		assert((plan["active_sides"] as Array).size() == 3)
		for wave: Array in plan["waves"] as Array:
			assert(wave.size() == 1)

func test_cycles_13_to_15_have_four_sides() -> void:
	var planner = _make_planner(777)
	for cycle_index: int in range(12, 15):
		var plan: Dictionary = planner.cycle_plan(cycle_index)
		assert((plan["active_sides"] as Array).size() == 4)
		for wave: Array in plan["waves"] as Array:
			assert(wave.size() == 1)

func test_stage_one_side_is_constant_within_cycle() -> void:
	var planner = _make_planner(999)
	for cycle_index: int in [0, 1, 2]:
		var plan: Dictionary = planner.cycle_plan(cycle_index)
		for wave: Array in plan["waves"] as Array:
			assert(int((wave[0] as Dictionary)["side"]) == planner.main_side)

func test_split_cycles_shares_sum_to_one_and_no_duplicates() -> void:
	var planner = _make_planner(1357)
	for cycle_index: int in [15, 16, 20, 22, 24]:
		var plan: Dictionary = planner.cycle_plan(cycle_index)
		for wave: Array in plan["waves"] as Array:
			assert(wave.size() >= 2)
			var total: float = 0.0
			var seen: Array[int] = []
			for item: Dictionary in wave:
				total += float(item["share"])
				var side: int = int(item["side"])
				assert(not seen.has(side))
				seen.append(side)
			assert(absf(total - 1.0) < 0.0001)
			# Первая сторона волны — главная (с неё идёт босс в R()).
			assert(int((wave[0] as Dictionary)["side"]) == planner.main_side)

func test_split_modes_have_expected_side_counts() -> void:
	var planner = _make_planner(31415)
	var expected: Dictionary = {15: 2, 20: 2, 22: 3, 24: 4}
	for cycle_index: int in expected.keys():
		var plan: Dictionary = planner.cycle_plan(cycle_index)
		for wave: Array in plan["waves"] as Array:
			assert(wave.size() == int(expected[cycle_index]))

func test_distribute_counts_keeps_total() -> void:
	var assignment: Array = [
		{"side": 0, "share": 0.5},
		{"side": 1, "share": 0.25},
		{"side": 2, "share": 0.25},
	]
	for total: int in [0, 1, 2, 3, 7, 10, 13]:
		var counts: Array[int] = PLANNER_SCRIPT.distribute_counts(total, assignment)
		if total == 0:
			assert(counts.is_empty())
			continue
		var sum: int = 0
		for count: int in counts:
			sum += count
		assert(sum == total)
		assert(counts.size() == 3)

func test_main_side_fixed_and_opened_sides_never_disappear() -> void:
	var planner = _make_planner(555)
	var main_side: int = planner.main_side
	var all_opened: Array[int] = [main_side]
	var previous_count: int = 1
	for cycle_index: int in range(25):
		var plan: Dictionary = planner.cycle_plan(cycle_index)
		assert(planner.main_side == main_side)
		var active: Array = plan["active_sides"] as Array
		assert(active.has(main_side))
		for side: int in all_opened:
			assert(active.has(side))
		assert(active.size() >= previous_count)
		previous_count = active.size()
		var opened: int = int(plan["opened_side"])
		if opened >= 0 and not all_opened.has(opened):
			all_opened.append(opened)
	assert(all_opened.size() == 4)

func test_opened_sides_only_added_at_cycles_4_10_13() -> void:
	var planner = _make_planner(2468)
	var opened_cycles: Array[int] = []
	for cycle_index: int in range(25):
		if int(planner.opened_side_for_cycle(cycle_index)) >= 0:
			opened_cycles.append(cycle_index)
	assert(opened_cycles == [3, 9, 12])

func test_same_seed_gives_same_schedule() -> void:
	var first = _make_planner(8642)
	var second = _make_planner(8642)
	assert(first.main_side == second.main_side)
	assert(first.side_offsets == second.side_offsets)
	for cycle_index: int in range(25):
		assert(JSON.stringify(first.cycle_plan(cycle_index)) == JSON.stringify(second.cycle_plan(cycle_index)))

func test_different_seed_changes_schedule() -> void:
	var first = _make_planner(1)
	var second = _make_planner(2)
	assert(JSON.stringify(first.cycle_plan(0)) != JSON.stringify(second.cycle_plan(0)) or first.main_side != second.main_side)
