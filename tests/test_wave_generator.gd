class_name WaveGeneratorTests
extends Node

const GENERATOR: Script = preload("res://scripts/wave_generator.gd")
const ROWS: Array[int] = [0, 1, 2, 3]
const ROWS_02: Array[int] = [0, 2]

func test_budgets_first_ten_waves() -> void:
	assert(GENERATOR.wave_budgets(2) == [75, 85, 95, 105, 116, 127, 138, 149, 160, 171])

func test_cycle_one_composition() -> void:
	var waves: Array = GENERATOR.generate(12345, 1, ROWS)
	assert(waves.size() == 5)
	var expected_counts: Array[int] = [8, 9, 10, 11, 13]
	for wave_index: int in range(5):
		var wave: Array = waves[wave_index] as Array
		assert(wave.size() == expected_counts[wave_index])
		var ordinary_count: int = wave.size() - (1 if wave_index == 4 else 0)
		for entry_index: int in range(ordinary_count):
			var entry: Dictionary = wave[entry_index] as Dictionary
			assert(entry["enemy_id"] == 70)
			assert(entry["level"] == 0)
			assert(entry["boss"] == false)
	var boss_wave: Array = waves[4] as Array
	var boss: Dictionary = boss_wave[boss_wave.size() - 1] as Dictionary
	assert(boss["enemy_id"] == 71)
	assert(boss["level"] == 10)
	assert(boss["boss"] == true)

func test_cycle_two_three_and_late_cycles() -> void:
	var waves: Array = GENERATOR.generate(777, 5, ROWS)
	assert(waves.size() == 25)
	for wave_index: int in range(5, 9):
		var wave: Array = waves[wave_index] as Array
		for entry_value: Variant in wave:
			var entry: Dictionary = entry_value as Dictionary
			assert(not bool(entry["boss"]))
			assert(int(entry["enemy_id"]) == 70 or int(entry["enemy_id"]) == 71)
			assert(int(entry["level"]) == 1)
	var cycle_two_boss_wave: Array = waves[9] as Array
	var cycle_two_boss: Dictionary = cycle_two_boss_wave[cycle_two_boss_wave.size() - 1] as Dictionary
	assert(bool(cycle_two_boss["boss"]))
	assert(int(cycle_two_boss["enemy_id"]) == 72)
	assert(int(cycle_two_boss["level"]) == 11)
	for wave_index: int in range(10, 14):
		var wave: Array = waves[wave_index] as Array
		for entry_value: Variant in wave:
			var entry: Dictionary = entry_value as Dictionary
			assert(not bool(entry["boss"]))
			assert(int(entry["enemy_id"]) == 70 or int(entry["enemy_id"]) == 71)
			assert(int(entry["level"]) == 2)
	var cycle_three_boss_wave: Array = waves[14] as Array
	var cycle_three_boss: Dictionary = cycle_three_boss_wave[cycle_three_boss_wave.size() - 1] as Dictionary
	assert(bool(cycle_three_boss["boss"]))
	assert(int(cycle_three_boss["enemy_id"]) == 73)
	assert(int(cycle_three_boss["level"]) == 12)
	for wave_index: int in range(15, 25):
		var wave: Array = waves[wave_index] as Array
		var cycle_offset: int = wave_index - 15
		var expected_level: int = 3 + cycle_offset / 5
		var last: Dictionary = wave[wave.size() - 1] as Dictionary
		var has_boss: bool = wave_index % 5 == 4
		var ordinary_count: int = wave.size() - (1 if has_boss else 0)
		for entry_index: int in range(ordinary_count):
			var entry: Dictionary = wave[entry_index] as Dictionary
			var eid: int = int(entry["enemy_id"])
			assert(not bool(entry["boss"]))
			assert(eid >= 70 and eid <= 72)
			assert(int(entry["level"]) == expected_level)
		if has_boss:
			assert(bool(last["boss"]))
			assert(int(last["enemy_id"]) == 73)
			assert(int(last["level"]) == expected_level + 10)
		else:
			assert(not bool(last["boss"]))

func test_same_seed_is_deterministic_and_different_seeds_differ() -> void:
	var first: Array = GENERATOR.generate(2026, 3, ROWS)
	var second: Array = GENERATOR.generate(2026, 3, ROWS)
	assert(first == second)
	var other: Array = GENERATOR.generate(2027, 3, ROWS)
	var has_difference: bool = false
	for wave_index: int in range(5, first.size()):
		if first[wave_index] != other[wave_index]:
			has_difference = true
			break
	assert(has_difference)

func test_boss_falls_back_to_largest_available_row() -> void:
	var waves: Array = GENERATOR.generate(99, 1, ROWS_02)
	for wave_index: int in range(5):
		var wave: Array = waves[wave_index] as Array
		for entry_value: Variant in wave:
			var entry: Dictionary = entry_value as Dictionary
			if not bool(entry["boss"]):
				assert(int(entry["enemy_id"]) == 70 or int(entry["enemy_id"]) == 72)
	var boss_wave: Array = waves[4] as Array
	var boss: Dictionary = boss_wave[boss_wave.size() - 1] as Dictionary
	assert(int(boss["enemy_id"]) == 72)
	assert(bool(boss["boss"]))

func test_reward_formula() -> void:
	assert(GENERATOR.reward_points(70, 0) == 13)
	assert(GENERATOR.reward_points(70, 3) == 16)
	assert(GENERATOR.reward_points(71, 0) == 25)
	assert(GENERATOR.reward_points(70, 3) * 10 == 160)
	assert(GENERATOR.reward_points(71, 0) * 10 == 250)

func test_survival_25_cycles_plan() -> void:
	var waves: Array = GENERATOR.generate(20261219, 25, ROWS)
	assert(waves.size() == 125)
	var budgets: Array[int] = GENERATOR.wave_budgets(25)
	assert(budgets.size() == 125)
	assert(budgets.slice(0, 5) == [75, 85, 95, 105, 116])
	var seen_ids: Dictionary = {}
	for cycle_index: int in range(25):
		var cycle_number: int = cycle_index + 1
		# Пул строк 0..3: босс берёт строку цикла, если она есть, иначе максимальную (73).
		var expected_boss_row: int = cycle_number if ROWS.has(cycle_number) else 3
		for wave_in_cycle: int in range(5):
			var wave: Array = waves[cycle_index * 5 + wave_in_cycle] as Array
			assert(wave.size() >= 1 and wave.size() <= 30)
			var has_boss: bool = wave_in_cycle == 4
			var ordinary_count: int = wave.size() - (1 if has_boss else 0)
			for entry_index: int in range(ordinary_count):
				var entry: Dictionary = wave[entry_index] as Dictionary
				var enemy_id: int = int(entry["enemy_id"])
				assert(not bool(entry["boss"]))
				assert(enemy_id >= 70 and enemy_id <= 73)
				seen_ids[enemy_id] = true
				var level: int = int(entry["level"])
				assert(level >= 0)
				# L обычных жуков = номер цикла с нуля (cc в оригинале).
				assert(level == cycle_index)
			if has_boss:
				var boss: Dictionary = wave[wave.size() - 1] as Dictionary
				assert(bool(boss["boss"]))
				assert(int(boss["enemy_id"]) == 70 + expected_boss_row)
				assert(int(boss["level"]) == cycle_index + 10)
	assert(seen_ids.size() == 4)
