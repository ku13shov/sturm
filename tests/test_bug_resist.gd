class_name BugResistTests
extends Node

const BUG_SCENE: PackedScene = preload("res://scenes/graybox/graybox_bug.tscn")

func _spawn_bug(enemy_id: int, level: int = 0, is_boss: bool = false) -> GrayboxBug:
	var bug: GrayboxBug = BUG_SCENE.instantiate() as GrayboxBug
	bug.enemy_id = enemy_id
	bug.level = level
	bug.is_boss = is_boss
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


func test_bug_level_stats() -> void:
	var basic: GrayboxBug = _spawn_bug(70, 2)
	await get_tree().process_frame
	assert(is_equal_approx(basic.max_health, 11.0))
	assert(is_equal_approx(basic.source_damage, 5.0))
	basic.queue_free()
	await get_tree().process_frame

	var heavy: GrayboxBug = _spawn_bug(71, 10)
	await get_tree().process_frame
	assert(is_equal_approx(heavy.max_health, 55.0))
	assert(is_equal_approx(heavy.source_damage, 16.0))
	heavy.queue_free()
	await get_tree().process_frame

	var acid: GrayboxBug = _spawn_bug(73, 1)
	await get_tree().process_frame
	assert(is_equal_approx(acid.max_health, 83.0))
	assert(is_equal_approx(acid.source_damage, 13.0))
	acid.queue_free()
	await get_tree().process_frame


func test_bug_visual_profile_tint_scale_and_boss() -> void:
	var basic: GrayboxBug = _spawn_bug(70)
	await get_tree().process_frame
	var basic_sheet: Node = basic.sheet_bug_8dir
	var basic_sprite: AnimatedSprite2D = basic_sheet.get("animated_sprite") as AnimatedSprite2D
	var basic_glow: AnimatedSprite2D = basic_sheet.get("glow_sprite") as AnimatedSprite2D
	var base_scale: float = basic_glow.scale.x
	assert(absf(basic_sprite.scale.x / base_scale - 1.0) < 0.01)
	basic.queue_free()
	await get_tree().process_frame

	var heavy: GrayboxBug = _spawn_bug(71)
	await get_tree().process_frame
	var heavy_sheet: Node = heavy.sheet_bug_8dir
	var heavy_sprite: AnimatedSprite2D = heavy_sheet.get("animated_sprite") as AnimatedSprite2D
	var heavy_glow: AnimatedSprite2D = heavy_sheet.get("glow_sprite") as AnimatedSprite2D
	assert(absf(heavy_sprite.scale.x / heavy_glow.scale.x - 1.3) < 0.01)
	var heavy_material: ShaderMaterial = heavy_sprite.material as ShaderMaterial
	assert(heavy_material != null)
	var tint: Color = heavy_material.get_shader_parameter("tint") as Color
	assert(absf(tint.r - 1.0) < 0.01)
	assert(absf(tint.g - 0.62) < 0.01)
	assert(absf(tint.b - 0.55) < 0.01)
	heavy_sheet.call("on_hit")
	await get_tree().process_frame
	var tint_after_hit: Color = heavy_material.get_shader_parameter("tint") as Color
	assert(tint_after_hit.is_equal_approx(tint))
	heavy.queue_free()
	await get_tree().process_frame

	var boss: GrayboxBug = _spawn_bug(71, 0, true)
	await get_tree().process_frame
	var boss_sheet: Node = boss.sheet_bug_8dir
	var boss_sprite: AnimatedSprite2D = boss_sheet.get("animated_sprite") as AnimatedSprite2D
	var boss_glow: AnimatedSprite2D = boss_sheet.get("glow_sprite") as AnimatedSprite2D
	assert(absf(boss_sprite.scale.x / boss_glow.scale.x - 1.95) < 0.01)
	boss.queue_free()
	await get_tree().process_frame


func test_restore_legacy_enemy_without_level_clamps_health() -> void:
	var bug: GrayboxBug = _spawn_bug(70)
	await get_tree().process_frame
	bug.restore_saved_state({"health": 17.0})
	assert(bug.level == 0)
	assert(is_equal_approx(bug.max_health, 5.0))
	assert(is_equal_approx(bug.health, 5.0))
	bug.queue_free()
	await get_tree().process_frame
