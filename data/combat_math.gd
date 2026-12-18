class_name CombatMath
extends RefCounted

## Округление половины вверх при вычислении процента: amount * percent / 100,
## остаток >= 50 добавляет единицу (как в оригинале, целые числа).
static func round_half_up_percent(amount: int, percent: int) -> int:
	var product: int = amount * percent
	var result: int = product / 100
	if product % 100 >= 50:
		result += 1
	return result

## Урон по зданию после процентной брони: max(raw - round_half_up(raw * O / 100), 1).
static func percent_armor(amount: float, armor: float) -> float:
	var raw: int = roundi(amount)
	var armor_percent: int = roundi(armor)
	return float(maxi(raw - round_half_up_percent(raw, armor_percent), 1))

## Урон по жуку в одном канале после резиста: max(round(d) - round_half_up(round(d) * R / 100), 0).
## Минимума 1 здесь нет — он на сумме каналов (см. resisted_damage).
static func percent_resist(amount: float, resist: float) -> float:
	var raw: int = roundi(amount)
	var resist_percent: int = roundi(resist)
	return float(maxi(raw - round_half_up_percent(raw, resist_percent), 0))

## Урон по жуку при одном канале: та же формула, но не меньше 1.
static func resisted_damage(amount: float, resist: float) -> float:
	return maxf(percent_resist(amount, resist), 1.0)
