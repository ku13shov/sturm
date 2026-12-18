class_name BugResistTests
extends Node

const BUG_SCENE: PackedScene = preload("res://scenes/graybox/graybox_bug.tscn")

func _spawn_bug(enemy_id: int) -> GrayboxBug:
	var bug: GrayboxBug = BUG_SCENE.instantiate() as GrayboxBug
	bug.enemy_id = enemy_id
	get_tree().root.add_child(bug)
	return bug


func test_basic_bug_resists() -> void:
	var bug: GrayboxBug = _spawn_bug(70)
	await get_tree().process_frame
	assert(is_equal_approx(bug.max_health, 5.0))
	assert(is_equal_approx(bug.health, 5.0))
	bug.take_typed_damage(6.0, "energy")
	assert(is_equal_approx(bug.health, 1.0))
	bug.take_typed_damage(6.0, "energy")
	assert(is_equal_approx(bug.health, 0.0))
	bug.queue_free()
	await get_tree().process_frame

	var other: GrayboxBug = _spawn_bug(70)
	await get_tree().process_frame
	other.take_typed_damage(3.0, "bullet")
	assert(is_equal_approx(other.health, 4.0))
	other.queue_free()
	await get_tree().process_frame


func test_heavy_bug_resists() -> void:
	var bug: GrayboxBug = _spawn_bug(71)
	await get_tree().process_frame
	assert(is_equal_approx(bug.max_health, 25.0))
	bug.take_typed_damage(6.0, "energy")
	assert(is_equal_approx(bug.health, 19.0))
	bug.take_typed_damage(5.0, "fire")
	assert(is_equal_approx(bug.health, 15.0))
	bug.queue_free()
	await get_tree().process_frame


func test_debug_bullet_kills_basic_bug() -> void:
	var bug: GrayboxBug = _spawn_bug(70)
	await get_tree().process_frame
	bug.take_typed_damage(999.0, "bullet")
	assert(is_equal_approx(bug.health, 0.0))
	bug.queue_free()
	await get_tree().process_frame
