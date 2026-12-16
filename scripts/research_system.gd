class_name ResearchSystem
extends RefCounted
## Исследования станции 175. Данные: docs/original/research.md.
## Правила оригинала: одно за раз, отмена с полным возвратом, уровень N требует станцию ур.N (HG.java:1641-1683,
## 2786-2806), при продаже/гибели станции идущее пропадает без возврата (C.java:5964, 6138), уровни не суммируются.

const STATION_ID: int = 175
const MAX_LEVEL: int = 3
const COSTS: Array[int] = [5000, 10000, 15000]
const TIMES: Array[float] = [60.0, 90.0, 150.0]
const ORDER: Array[String] = ["shield", "radius", "attack", "armor"]
const BRANCHES: Dictionary = {
	"shield": {"name": "Щитовое прикрытие", "effect": "щит", "values": [50, 100, 200], "requires": [151, 3]},
	"radius": {"name": "Радиус поражения", "effect": "радиус +", "values": [1, 2, 3], "requires": [173, 1]},
	"attack": {"name": "Интенсивность атаки", "effect": "атака +", "values": [1, 2, 3], "requires": [155, 3]},
	"armor": {"name": "Вооружение", "effect": "защита +", "values": [2, 4, 8], "requires": [151, 1]},
}

var done: Dictionary = {}
var active: String = ""
var elapsed: float = 0.0
var paid: int = 0


func level(branch: String) -> int:
	return clampi(int(done.get(branch, 0)), 0, MAX_LEVEL)


## Действующее значение ветки (только старший уровень, не сумма).
func value(branch: String) -> int:
	var current: int = level(branch)
	return 0 if current == 0 else int((BRANCHES[branch]["values"] as Array)[current - 1])


func is_complete(branch: String) -> bool:
	return level(branch) >= MAX_LEVEL


func next_cost(branch: String) -> int:
	return COSTS[mini(level(branch), MAX_LEVEL - 1)]


func next_time(branch: String) -> float:
	return TIMES[mini(level(branch), MAX_LEVEL - 1)]


## Невыполненные требования следующего уровня: пары [id, уровень]. level_of: func(id: int) -> int.
func unmet(branch: String, level_of: Callable) -> Array:
	var result: Array = []
	if is_complete(branch):
		return result
	var station_level: int = level(branch) + 1
	if int(level_of.call(STATION_ID)) < station_level:
		result.append([STATION_ID, station_level])
	var requirement: Array = BRANCHES[branch]["requires"] as Array
	if int(level_of.call(int(requirement[0]))) < int(requirement[1]):
		result.append(requirement)
	return result


func can_start(branch: String, money: int, level_of: Callable) -> bool:
	return active.is_empty() and not is_complete(branch) and unmet(branch, level_of).is_empty() and money >= next_cost(branch)


## Возвращает списанную сумму или 0, если запустить нельзя.
func start(branch: String, money: int, level_of: Callable) -> int:
	if not can_start(branch, money, level_of):
		return 0
	active = branch
	elapsed = 0.0
	paid = next_cost(branch)
	return paid


## Отмена игроком: возвращает деньги.
func cancel() -> int:
	var refund: int = paid
	interrupt()
	return refund


## Потеря станции: без возврата.
func interrupt() -> void:
	active = ""
	elapsed = 0.0
	paid = 0


func progress() -> float:
	return 0.0 if active.is_empty() else clampf(elapsed / next_time(active), 0.0, 1.0)


func time_left() -> float:
	return 0.0 if active.is_empty() else maxf(next_time(active) - elapsed, 0.0)


## Возвращает завершённую ветку или "".
func tick(delta: float) -> String:
	if active.is_empty():
		return ""
	elapsed += delta
	if elapsed < next_time(active):
		return ""
	var branch: String = active
	done[branch] = level(branch) + 1
	interrupt()
	return branch


## Текст эффекта уровня; level_value < 0 — берётся текущий уровень ветки.
func effect_text(branch: String, level_value: int = -1) -> String:
	var v: int = value(branch) if level_value < 0 else level_value
	var effect: String = str(BRANCHES[branch]["effect"])
	if effect == "щит":
		return "щит %d" % v
	if effect == "радиус +":
		return "радиус +%d" % v
	if effect == "атака +":
		return "атака +%d" % v
	return "защита +%d" % v


## Короткая запись прироста для строки «текущее → следующее»: «100», «+2».
func effect_short_text(branch: String, level_value: int = -1) -> String:
	var v: int = value(branch) if level_value < 0 else level_value
	if str(BRANCHES[branch]["effect"]) == "щит":
		return str(v)
	return "+%d" % v


## Загрузка завершённых уровней из сохранения. Идущее исследование не сохраняется.
func restore(saved: Variant) -> void:
	done.clear()
	interrupt()
	if not (saved is Dictionary):
		return
	for branch: Variant in (saved as Dictionary).keys():
		if not BRANCHES.has(str(branch)):
			continue
		done[str(branch)] = clampi(int((saved as Dictionary)[branch]), 0, MAX_LEVEL)
