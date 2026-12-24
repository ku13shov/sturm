class_name SpawnSidePlanner
extends RefCounted

## Стороны спавна волн как в оригинале (C.java:2464-2700 W(), C.java:10431 таблица lb).
## Таблица стадий: {порог цикла ib, число сторон, режим}. ib — номер цикла с нуля.
## Стороны: 0 — верх, 1 — право, 2 — низ, 3 — лево (по часовой стрелке).
## Главная сторона выбирается один раз при старте партии и не меняется до конца игры.
## Открытые стороны не пропадают и не перевыбираются: на стадиях 1-3 стороны накапливаются.
## Режимы 2/-2/3/4 (циклы 16+) делят волну между несколькими сторонами долями из оригинала.

const SIDES_TOTAL: int = 4
const WAVES_PER_CYCLE: int = 5
const DEFAULT_CYCLES: int = 25

## C.java:10431 — lb[][]: {порог цикла ib, число сторон, режим}.
const CYCLE_STAGES: Array = [
	{"cycle": 0, "sides": 1, "mode": 1},
	{"cycle": 3, "sides": 2, "mode": 1},
	{"cycle": 6, "sides": -2, "mode": 1},
	{"cycle": 9, "sides": 3, "mode": 1},
	{"cycle": 12, "sides": 4, "mode": 1},
	{"cycle": 15, "sides": 4, "mode": 2},
	{"cycle": 20, "sides": 4, "mode": -2},
	{"cycle": 22, "sides": 4, "mode": 3},
	{"cycle": 24, "sides": 4, "mode": 4},
]

## Доли бюджета волны по режимам (C.java:9001-9120). Сумма всегда 1.0.
const MODE_SHARES: Dictionary = {
	2: [0.6, 0.4],
	-2: [0.6, 0.4],
	3: [0.5, 0.25, 0.25],
	4: [0.4, 0.2, 0.2, 0.2],
}

var seed_value: int = 0
var main_side: int = 0
## Смещение точки спавна вдоль края стороны от оси базы в клетках, -6..6 (034). Выбирается один раз при старте.
var side_offsets: Array[float] = []
var active_sides: Array[int] = []
var opened_order: Array[int] = []

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _cycle_plans: Array = []

static func stage_for_cycle(cycle_index: int) -> Dictionary:
	var stage: Dictionary = CYCLE_STAGES[0]
	for entry: Dictionary in CYCLE_STAGES:
		if int(entry["cycle"]) <= cycle_index:
			stage = entry
		else:
			break
	return stage

## Строит всё расписание сразу: главную сторону, порядок открытия и стороны каждой волны.
## Один и тот же сид даёт одно и то же расписание.
func setup(seed_value_in: int, cycles: int = DEFAULT_CYCLES) -> void:
	seed_value = seed_value_in
	_rng = RandomNumberGenerator.new()
	_rng.seed = seed_value
	main_side = _rng.randi_range(0, SIDES_TOTAL - 1)
	side_offsets.clear()
	# То же число и порядок вызовов RNG, что и раньше (034): расписание волн не меняется.
	for _side: int in range(SIDES_TOTAL):
		side_offsets.append(_rng.randf_range(-6.0, 6.0))
	active_sides = [main_side]
	opened_order = [main_side]
	_cycle_plans.clear()
	var ec_side: int = -1
	var fc_side: int = -1
	for cycle_index: int in range(maxi(cycles, 0)):
		var stage: Dictionary = stage_for_cycle(cycle_index)
		var opened_side: int = -1
		if cycle_index == 3:
			ec_side = _pick_adjacent(main_side)
			opened_side = ec_side
		elif cycle_index == 9:
			fc_side = _pick_third(main_side, ec_side)
			opened_side = fc_side
		elif cycle_index == 12:
			opened_side = _pick_remaining(main_side, ec_side, fc_side)
		if opened_side >= 0 and not active_sides.has(opened_side):
			active_sides.append(opened_side)
			opened_order.append(opened_side)
		var waves: Array = []
		for _wave: int in range(WAVES_PER_CYCLE):
			waves.append(_build_wave_assignment(stage))
		_cycle_plans.append({
			"cycle": cycle_index,
			"stage": stage.duplicate(true),
			"active_sides": active_sides.duplicate(),
			"opened_side": opened_side,
			"waves": waves,
		})

func cycle_plan(cycle_index: int) -> Dictionary:
	if cycle_index < 0 or cycle_index >= _cycle_plans.size():
		return {}
	return (_cycle_plans[cycle_index] as Dictionary).duplicate(true)

func wave_plan(wave_index: int) -> Array:
	if wave_index < 0:
		return []
	var cycle_index: int = wave_index / WAVES_PER_CYCLE
	var wave_in_cycle: int = wave_index % WAVES_PER_CYCLE
	if cycle_index < 0 or cycle_index >= _cycle_plans.size():
		return []
	var waves: Array = (_cycle_plans[cycle_index] as Dictionary)["waves"] as Array
	return (waves[wave_in_cycle] as Array).duplicate(true)

func wave_plan_for_wave_number(wave_number: int) -> Array:
	return wave_plan(wave_number - 1)

func opened_side_for_cycle(cycle_index: int) -> int:
	var plan: Dictionary = cycle_plan(cycle_index)
	return int(plan.get("opened_side", -1))

## Делит число жуков волны по долям сторон (метод наибольших остатков).
static func distribute_counts(total: int, assignment: Array) -> Array[int]:
	var counts: Array[int] = []
	if total <= 0 or assignment.is_empty():
		return counts
	var fractions: Array[float] = []
	var assigned: int = 0
	for item: Dictionary in assignment:
		var raw: float = float(total) * float(item.get("share", 0.0))
		var whole: int = floori(raw)
		counts.append(whole)
		fractions.append(raw - float(whole))
		assigned += whole
	var order: Array[int] = []
	for index: int in range(assignment.size()):
		order.append(index)
	order.sort_custom(func(a: int, b: int) -> bool:
		if not is_equal_approx(fractions[a], fractions[b]):
			return fractions[a] > fractions[b]
		return a < b
	)
	var remainder: int = total - assigned
	for step: int in range(remainder):
		counts[order[step % order.size()]] += 1
	return counts

func _build_wave_assignment(stage: Dictionary) -> Array:
	var mode: int = int(stage["mode"])
	if mode == 1:
		var side_index: int = _rng.randi_range(0, active_sides.size() - 1)
		return [{"side": active_sides[side_index], "share": 1.0}]
	var shares: Array = MODE_SHARES[mode] as Array
	var sides: Array[int] = _split_sides(mode, shares.size())
	var assignment: Array = []
	for index: int in range(shares.size()):
		assignment.append({"side": sides[index], "share": float(shares[index])})
	return assignment

func _split_sides(mode: int, count: int) -> Array[int]:
	var sides: Array[int] = [main_side]
	match mode:
		2:
			var delta: int = -1 if _rng.randi_range(0, 1) == 0 else 1
			sides.append(_wrap(main_side + delta))
		-2:
			var delta: int = 2 if _rng.randi_range(0, 1) == 0 else 1
			sides.append(_wrap(main_side + delta))
		3:
			var variant: int = _rng.randi_range(0, 2)
			match variant:
				0:
					sides.append(_wrap(main_side - 2))
					sides.append(_wrap(main_side - 1))
				1:
					sides.append(_wrap(main_side - 1))
					sides.append(_wrap(main_side + 1))
				_:
					sides.append(_wrap(main_side + 2))
					sides.append(_wrap(main_side + 1))
		_:
			for step: int in range(1, count):
				sides.append(_wrap(main_side + step))
	return sides

func _pick_adjacent(anchor: int) -> int:
	var delta: int = -1 if _rng.randi_range(0, 1) == 0 else 1
	return _wrap(anchor + delta)

func _pick_third(anchor: int, adjacent_side: int) -> int:
	var variant: int = _rng.randi_range(0, 2)
	var preferred: Array[int] = [
		_wrap(anchor - 1),
		_wrap(anchor + 1),
		_wrap(anchor + 2),
	]
	var candidate: int = preferred[variant]
	if candidate != anchor and candidate != adjacent_side:
		return candidate
	var fallback: Array[int] = [
		_wrap(anchor - 1),
		_wrap(anchor + 1),
		_wrap(anchor + 2),
		_wrap(anchor - 2),
	]
	for side: int in fallback:
		if side != anchor and side != adjacent_side:
			return side
	return candidate

func _pick_remaining(anchor: int, first_extra: int, second_extra: int) -> int:
	for step: int in range(1, SIDES_TOTAL):
		var side: int = _wrap(anchor + step)
		if side != first_extra and side != second_extra:
			return side
	return anchor

static func _wrap(side: int) -> int:
	return ((side % SIDES_TOTAL) + SIDES_TOTAL) % SIDES_TOTAL
