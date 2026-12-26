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

## 031b: группы волны. Возвращает [{id, size, enemy_id, level, boss, indices}] в порядке волны;
## заодно проверяет непрерывность группы, индексы 0..size-1 и один тип/уровень на группу.
func _collect_groups(wave: Array) -> Array:
	var groups: Array = []
	var current_id: int = -1
	for entry_value: Variant in wave:
		var entry: Dictionary = entry_value as Dictionary
		assert(entry.has("group_id"))
		assert(entry.has("group_index"))
		assert(entry.has("group_size"))
		var gid: int = int(entry["group_id"])
		var gsize: int = int(entry["group_size"])
		var gindex: int = int(entry["group_index"])
		assert(gsize >= 1 and gsize <= GameBalance.BUG_GROUP_MAX_SIZE)
		assert(gindex >= 0 and gindex < gsize)
		if gid != current_id:
			assert(gid == groups.size())
			groups.append({
				"id": gid,
				"size": gsize,
				"enemy_id": int(entry["enemy_id"]),
				"level": int(entry["level"]),
				"boss": bool(entry["boss"]),
				"indices": [gindex]
			})
			current_id = gid
		else:
			var group: Dictionary = groups[groups.size() - 1] as Dictionary
			assert(int(group["size"]) == gsize)
			assert(int(group["enemy_id"]) == int(entry["enemy_id"]))
			assert(int(group["level"]) == int(entry["level"]))
			assert(bool(group["boss"]) == bool(entry["boss"]))
			var indices: Array = group["indices"] as Array
			assert(gindex == indices.size())
			indices.append(gindex)
	for group_value: Variant in groups:
		assert(((group_value as Dictionary)["indices"] as Array).size() == int((group_value as Dictionary)["size"]))
	return groups


func _group_sizes_signature(wave: Array) -> Array[int]:
	var signature: Array[int] = []
	for group_value: Variant in _collect_groups(wave):
		signature.append(int((group_value as Dictionary)["size"]))
	return signature


func test_wave_groups_sizes_and_one_type_level_per_group() -> void:
	var seen_sizes: Dictionary = {}
	for seed_value: int in [1, 2, 3, 777, 2026, 20261219]:
		var waves: Array = GENERATOR.generate(seed_value, 5, ROWS)
		for wave_value: Variant in waves:
			var wave: Array = wave_value as Array
			var groups: Array = _collect_groups(wave)
			var total: int = 0
			for group_value: Variant in groups:
				var group: Dictionary = group_value as Dictionary
				var size: int = int(group["size"])
				assert(size >= 1 and size <= GameBalance.BUG_GROUP_MAX_SIZE)
				total += size
				seen_sizes[size] = true
			assert(total == wave.size())
	# В плане есть группы всех размеров 1..3.
	assert(seen_sizes.has(1) and seen_sizes.has(2) and seen_sizes.has(3))
	assert(GameBalance.BUG_GROUP_MAX_SIZE == 3)


func test_boss_is_separate_single_group() -> void:
	var waves: Array = GENERATOR.generate(2468, 5, ROWS)
	for cycle_index: int in range(waves.size()):
		var wave: Array = waves[cycle_index] as Array
		var groups: Array = _collect_groups(wave)
		if cycle_index % 5 != 4:
			for group_value: Variant in groups:
				assert(not bool((group_value as Dictionary)["boss"]))
			continue
		var boss_group: Dictionary = groups[groups.size() - 1] as Dictionary
		assert(bool(boss_group["boss"]))
		assert(int(boss_group["size"]) == 1)
		var cycle_number: int = cycle_index / 5 + 1
		var expected_boss_row: int = cycle_number if ROWS.has(cycle_number) else 3
		assert(int(boss_group["enemy_id"]) == 70 + expected_boss_row)
		assert(int(boss_group["level"]) >= cycle_number + 9)
		var boss_entry: Dictionary = wave[wave.size() - 1] as Dictionary
		assert(bool(boss_entry["boss"]))
		assert(int(boss_entry["group_index"]) == 0)
		assert(int(boss_entry["group_size"]) == 1)
		assert(int(boss_entry["group_id"]) == int(boss_group["id"]))
		for group_index: int in range(groups.size() - 1):
			assert(not bool(((groups[group_index] as Dictionary)["boss"])))


func test_wave_groups_deterministic_by_seed() -> void:
	var first: Array = GENERATOR.generate(2026, 3, ROWS)
	var second: Array = GENERATOR.generate(2026, 3, ROWS)
	assert(first.size() == second.size())
	var has_size_two_or_three: bool = false
	for wave_index: int in range(first.size()):
		var first_wave: Array = first[wave_index] as Array
		var second_wave: Array = second[wave_index] as Array
		assert(_collect_groups(first_wave) == _collect_groups(second_wave))
		for size: int in _group_sizes_signature(first_wave):
			if size >= 2:
				has_size_two_or_three = true
	assert(has_size_two_or_three)
	var other: Array = GENERATOR.generate(2027, 3, ROWS)
	var differs: bool = false
	for wave_index: int in range(first.size()):
		if _group_sizes_signature(first[wave_index] as Array) != _group_sizes_signature(other[wave_index] as Array):
			differs = true
			break
	assert(differs)
