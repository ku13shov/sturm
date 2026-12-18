class_name CombatMathTests
extends Node

func test_round_half_up_percent() -> void:
	assert(CombatMath.round_half_up_percent(25, 10) == 3)
	assert(CombatMath.round_half_up_percent(25, 5) == 1)
	assert(CombatMath.round_half_up_percent(105, 25) == 26)

func test_percent_armor() -> void:
	assert(is_equal_approx(CombatMath.percent_armor(5, 10), 4.0))
	assert(is_equal_approx(CombatMath.percent_armor(1, 25), 1.0))
	assert(is_equal_approx(CombatMath.percent_armor(3, 25), 2.0))
	assert(is_equal_approx(CombatMath.percent_armor(3, 10), 3.0))
	assert(is_equal_approx(CombatMath.percent_armor(3, 5), 3.0))
