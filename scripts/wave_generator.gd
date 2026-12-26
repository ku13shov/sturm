class_name WaveGenerator
extends RefCounted

## Генератор волн как в оригинале (C.java:4110-4216, R()/FA()).
## Цикл = 5 волн, босс на 5-й; zB = 0 (урон по зданиям в бюджет не входит).
## Режим выживания: 25 циклов = 125 волн (победа после 125-й).
const WAVES_PER_CYCLE: int = 5
const START_BUDGET: int = 75
const MAX_BUG_SLOTS: int = 30
const BASE_BUG_ID: int = 70
## rA[row][1] — отдельное слагаемое стоимости жука S(row, L).
const ROW_FIELD_1: Array[int] = [2, 2, 0, 0, 3, 2, 1, 0]
const DEFAULT_ENTRY: Dictionary = {"enemy_id": 70, "level": 0, "boss": false}

static func open_types_for_cycle(cycle_number: int) -> int:
	if cycle_number <= 1:
		return 1
	if cycle_number <= 3:
		return 2
	if cycle_number <= 6:
		return 3
	return 4 + maxi(cycle_number - 7, 0) / 4

static func bug_cost(row: int, level: int) -> int:
	var profile: Dictionary = GameBalance.ENEMY_PROFILES.get(BASE_BUG_ID + row, GameBalance.ENEMY_PROFILES[BASE_BUG_ID]) as Dictionary
	var field_1: int = ROW_FIELD_1[row] if row >= 0 and row < ROW_FIELD_1.size() else 0
	return field_1 + int(profile["max_health"]) + 5 * level + int(profile["melee_damage"]) + int(profile["ranged_damage"])

## Очки за убийство: rA[10] + rA[10]*9*L/100 (целочисленно), деньги = очки * 10.
static func reward_points(enemy_id: int, level: int) -> int:
	var profile: Dictionary = GameBalance.ENEMY_PROFILES.get(enemy_id, GameBalance.ENEMY_PROFILES[BASE_BUG_ID]) as Dictionary
	var base: int = int(profile.get("reward", 0))
	var lvl: int = maxi(level, 0)
	return base + base * 9 * lvl / 100

static func _next_budget(xB: int, yB: int, zB: int) -> int:
	var next_budget: int = 3 * (xB + yB - zB) / 2
	var max_budget: int = 10 + xB * 101 / 100
	if next_budget > max_budget:
		next_budget = max_budget
	elif next_budget < xB:
		next_budget = xB
	return next_budget

static func wave_budgets(cycles: int) -> Array[int]:
	var budgets: Array[int] = []
	if cycles <= 0:
		return budgets
	var budget: int = START_BUDGET
	var xB: int = 0
	var yB: int = 0
	var zB: int = 0
	for _cycle: int in range(cycles):
		for _wave: int in range(WAVES_PER_CYCLE):
			budgets.append(budget)
			xB = budget
			budget = _next_budget(xB, yB, zB)
			yB = zB
			zB = 0
	return budgets

static func generate(seed_value: int, cycles: int, available_rows: Array[int]) -> Array:
	var waves: Array = []
	if cycles <= 0:
		return waves
	var rows_pool: Array[int] = []
	for row_value: int in available_rows:
		if row_value >= 0 and row_value < ROW_FIELD_1.size() and not rows_pool.has(row_value):
			rows_pool.append(row_value)
	if rows_pool.is_empty():
		return waves
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var budgets: Array[int] = wave_budgets(cycles)
	var wave_index: int = 0
	var gc: int = 0
	for cycle_index: int in range(cycles):
		var cycle_number: int = cycle_index + 1
		var cc: int = cycle_index
		var ib: int = cycle_index
		var open_count: int = mini(open_types_for_cycle(cycle_number), rows_pool.size())
		for wave_in_cycle: int in range(1, WAVES_PER_CYCLE + 1):
			var budget: int = budgets[wave_index]
			wave_index += 1
			var wave: Array = []
			var has_boss: bool = wave_in_cycle == WAVES_PER_CYCLE
			var bc: int = 0
			var group_counter: int = 0
			var boss_entry: Dictionary = {}
			if has_boss:
				var boss_row: int = cycle_number
				# Временное поведение: если строки цикла нет в пуле (у нас пул 0..3),
				# босс берёт максимальную доступную строку (acid_ram).
				if not rows_pool.has(boss_row):
					boss_row = int(rows_pool.max())
				boss_entry = {"enemy_id": BASE_BUG_ID + boss_row, "level": gc + 10, "boss": true}
				bc = 1
			gc = 0
			var spent: int = 0
			while spent < budget:
				var level_var: int = cc
				var cost_estimate: int = bug_cost(0, cc)
				var row_index: int = rng.randi_range(0, open_count - 1)
				var row: int = rows_pool[row_index]
				var group_size: int = MAX_BUG_SLOTS - bc - 1
				while group_size * cost_estimate < budget - spent:
					level_var += 1
					cost_estimate = bug_cost(0, level_var)
					if level_var >= cc + ib + 3:
						break
				cost_estimate = bug_cost(row, level_var)
				group_size = (budget - spent) / cost_estimate
				if group_size + 1 >= MAX_BUG_SLOTS - bc:
					group_size = MAX_BUG_SLOTS - bc - 2
				if group_size + 1 > GameBalance.BUG_GROUP_MAX_SIZE:
					group_size = GameBalance.BUG_GROUP_MAX_SIZE - 1
				group_size = rng.randi_range(group_size / 2 + 1, group_size + 1)
				if bc + group_size >= MAX_BUG_SLOTS:
					group_size = MAX_BUG_SLOTS - bc - 1
					if group_size == 0:
						break
				if level_var > gc:
					gc = level_var
				# 031b: группа 1-3 жука одного типа/уровня, первый жук — лидер. Размер уже выбран сидом выше,
				# состав и последовательность RNG не меняются. Босс ниже — отдельная группа из 1.
				var this_group_id: int = group_counter
				group_counter += 1
				for bug_index: int in range(group_size):
					wave.append({
						"enemy_id": BASE_BUG_ID + row,
						"level": level_var,
						"boss": false,
						"group_id": this_group_id,
						"group_index": bug_index,
						"group_size": group_size
					})
				bc += group_size
				spent += group_size * cost_estimate
			if has_boss:
				wave.append({
					"enemy_id": int(boss_entry.get("enemy_id", BASE_BUG_ID)),
					"level": int(boss_entry.get("level", 0)),
					"boss": true,
					"group_id": group_counter,
					"group_index": 0,
					"group_size": 1
				})
				group_counter += 1
			waves.append(wave)
	return waves
