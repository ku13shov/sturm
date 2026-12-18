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

func test_percent_resist() -> void:
	assert(is_equal_approx(CombatMath.percent_resist(25, 25), 19.0))
	assert(is_equal_approx(CombatMath.percent_resist(10, 50), 5.0))
	assert(is_equal_approx(CombatMath.percent_resist(3, 50), 1.0))
	assert(is_equal_approx(CombatMath.percent_resist(5, 0), 5.0))
	assert(is_equal_approx(CombatMath.percent_resist(1, 50), 0.0))

func test_resisted_damage() -> void:
	assert(is_equal_approx(CombatMath.resisted_damage(25, 25), 19.0))
	assert(is_equal_approx(CombatMath.resisted_damage(1, 50), 1.0))
	assert(is_equal_approx(CombatMath.resisted_damage(6.4, 25), 4.0))
	assert(is_equal_approx(CombatMath.resisted_damage(6.5, 25), 5.0))
	assert(is_equal_approx(CombatMath.resisted_damage(999, 50), 499.0))
