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
