class_name BugRangedTests
extends Node

const BUG_SCENE: PackedScene = preload("res://scenes/graybox/graybox_bug.tscn")
const SOLDIER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_soldier_defender.tscn")
const PROJECTILE_SCRIPT: Script = preload("res://scripts/bug_projectile.gd")


class DummyTarget:
	extends Node2D

	var health: float = 100.0
	var armor_percent: float = 0.0
	var damage_calls: Array[float] = []

	func take_damage(amount: float) -> void:
		damage_calls.append(amount)
		health = maxf(health - CombatMath.percent_armor(amount, armor_percent), 0.0)


func _spawn_bug(enemy_id: int, position: Vector2, range_override: int = 0) -> GrayboxBug:
	var bug: GrayboxBug = BUG_SCENE.instantiate() as GrayboxBug
	bug.enemy_id = enemy_id
	bug.range_roll_override = range_override
	bug.position = position
	get_tree().root.add_child(bug)
	return bug


func _find_projectile(parent: Node) -> Variant:
	for child: Node in parent.get_children():
		if child.get_script() == PROJECTILE_SCRIPT and not child.is_queued_for_deletion():
			return child
	return null


func _wait_for_projectile(parent: Node, max_frames: int = 90) -> Variant:
	for _i: int in max_frames:
		var found: Variant = _find_projectile(parent)
		if found != null:
			return found
		await get_tree().physics_frame
	return null


func test_attack_reach_by_profile() -> void:
	for enemy_id: int in [70, 71]:
		var melee_bug: GrayboxBug = _spawn_bug(enemy_id, Vector2.ZERO)
		await get_tree().process_frame
		assert(melee_bug.range_cells == 1)
		assert(is_equal_approx(melee_bug.attack_reach(), 34.0))
		assert(not melee_bug.is_ranged_attacker())
		melee_bug.queue_free()
		await get_tree().process_frame

	var eye: GrayboxBug = _spawn_bug(72, Vector2.ZERO)
	await get_tree().process_frame
	assert(eye.range_cells == 2)
	assert(is_equal_approx(eye.attack_reach(), BuildingRegistry.attack_range_for_radius(2.0)))
	assert(is_equal_approx(eye.attack_reach(), 150.0))
	assert(eye.is_ranged_attacker())
	eye.queue_free()
	await get_tree().process_frame

	var acid_near: GrayboxBug = _spawn_bug(73, Vector2.ZERO, 1)
	await get_tree().process_frame
	assert(acid_near.range_cells == 1)
	assert(is_equal_approx(acid_near.attack_reach(), 34.0))
	assert(acid_near.is_ranged_attacker())
	acid_near.queue_free()
	await get_tree().process_frame

	var acid_far: GrayboxBug = _spawn_bug(73, Vector2.ZERO, 2)
	await get_tree().process_frame
	assert(acid_far.range_cells == 2)
	assert(is_equal_approx(acid_far.attack_reach(), BuildingRegistry.attack_range_for_radius(2.0)))
	acid_far.queue_free()
	await get_tree().process_frame


func test_roll_range_cells() -> void:
	var basic: GrayboxBug = _spawn_bug(70, Vector2.ZERO)
	await get_tree().process_frame
	assert(basic._roll_range_cells() == 1)
	basic.queue_free()
	await get_tree().process_frame

	var eye: GrayboxBug = _spawn_bug(72, Vector2.ZERO)
	await get_tree().process_frame
	assert(eye._roll_range_cells() == 2)
	eye.queue_free()
	await get_tree().process_frame

	var acid: GrayboxBug = _spawn_bug(73, Vector2.ZERO)
	await get_tree().process_frame
	acid.range_roll_override = 0
	acid.range_rng.seed = 12345
	var saw_one: bool = false
	var saw_two: bool = false
	for _i: int in 100:
		var rolled: int = acid._roll_range_cells()
		assert(rolled == 1 or rolled == 2)
		if rolled == 1:
			saw_one = true
		else:
			saw_two = true
	assert(saw_one and saw_two)
	acid.range_roll_override = 1
	acid.reroll_range_cells()
	assert(acid.range_cells == 1)
	acid.range_roll_override = 2
	acid.reroll_range_cells()
	assert(acid.range_cells == 2)
	acid.queue_free()
	await get_tree().process_frame


func test_projectile_speed_conversion() -> void:
	assert(is_equal_approx(PROJECTILE_SCRIPT.speed_px_per_second(8192.0), 320.0))
	assert(is_equal_approx(PROJECTILE_SCRIPT.speed_px_per_second(8600.0), 335.9375))
	assert(is_equal_approx(PROJECTILE_SCRIPT.speed_px_per_second(1900.0), 74.21875))


func test_projectile_damage_5_through_tower_and_base_armor() -> void:
	var soldier: GrayboxTower = SOLDIER_SCENE.instantiate() as GrayboxTower
	get_tree().root.add_child(soldier)
	soldier.combat_enabled = false
	await get_tree().process_frame
	soldier.health = 100.0
	# 035: прицел задаёт конец траектории вместе с подъёмом (tower_hit_lift), точка попадания — на земле у цели.
	var tower_projectile: Variant = PROJECTILE_SCRIPT.new()
	tower_projectile.setup(Vector2.ZERO, Vector2(30.0, -GameBalance.bug_shot_tower_hit_lift), soldier, 5.0, 8600.0, Color(1, 1, 1))
	tower_projectile._physics_process(10.0)
	assert(is_equal_approx(soldier.health, 95.0))
	tower_projectile.free()

	var base: GrayboxBase = GrayboxBase.new()
	get_tree().root.add_child(base)
	await get_tree().process_frame
	var base_health_before: float = base.health
	var base_projectile: Variant = PROJECTILE_SCRIPT.new()
	base_projectile.setup(Vector2.ZERO, Vector2(30.0, -GameBalance.bug_shot_base_hit_lift), base, 5.0, 8600.0, Color(1, 1, 1))
	base_projectile._physics_process(10.0)
	assert(is_equal_approx(base.health, base_health_before - 4.0))
	base_projectile.free()

	soldier.queue_free()
	base.queue_free()
	await get_tree().process_frame


func test_projectile_ignores_dead_target_and_hits_once() -> void:
	var target: DummyTarget = DummyTarget.new()
	get_tree().root.add_child(target)
	await get_tree().process_frame

	target.health = 0.0
	var missed: Variant = PROJECTILE_SCRIPT.new()
	missed.setup(Vector2.ZERO, Vector2(20.0, -GameBalance.bug_shot_tower_hit_lift), target, 5.0, 8600.0, Color(1, 1, 1))
	missed._physics_process(10.0)
	assert(target.damage_calls.is_empty())
	assert(missed.has_hit)
	missed.free()

	target.health = 100.0
	var hit: Variant = PROJECTILE_SCRIPT.new()
	hit.setup(Vector2.ZERO, Vector2(20.0, -GameBalance.bug_shot_tower_hit_lift), target, 5.0, 8600.0, Color(1, 1, 1))
	hit._physics_process(10.0)
	hit._physics_process(10.0)
	assert(target.damage_calls.size() == 1)
	assert(is_equal_approx(target.health, 95.0))
	hit.free()

	target.queue_free()
	await get_tree().process_frame


func test_eye_shooter_stops_at_150_fires_projectile_and_snapshots_damage() -> void:
	var target: DummyTarget = DummyTarget.new()
	target.position = Vector2(200.0, 100.0)
	get_tree().root.add_child(target)
	await get_tree().process_frame

	var bug: GrayboxBug = _spawn_bug(72, Vector2(0.0, 100.0))
	await get_tree().process_frame
	bug.target = target
	var projectile: Variant = await _wait_for_projectile(get_tree().root, 180)
	assert(projectile != null)
	var distance_at_shot: float = bug.global_position.distance_to(target.global_position)
	assert(distance_at_shot > 34.0 and distance_at_shot <= 150.5)
	assert(distance_at_shot >= 145.0)
	assert(target.damage_calls.is_empty())
	assert(projectile.get_parent() == bug.get_parent())
	assert(projectile.z_index > bug.z_index)
	assert(is_equal_approx(projectile.damage, bug.source_damage))
	assert(projectile.color.is_equal_approx(Color(1.0, 0.15, 0.1)))

	bug.level = 5
	bug._apply_profile_stats()
	bug.source_damage = 999.0
	projectile._physics_process(10.0)
	assert(target.damage_calls.size() == 1)
	assert(is_equal_approx(target.damage_calls[0], 8.0))
	assert(is_equal_approx(target.health, 92.0))

	bug.queue_free()
	target.queue_free()
	await get_tree().process_frame


func test_acid_ram_roll_two_keeps_distance_and_roll_one_approaches() -> void:
	var target: DummyTarget = DummyTarget.new()
	target.position = Vector2(300.0, 100.0)
	get_tree().root.add_child(target)
	await get_tree().process_frame

	var far_bug: GrayboxBug = _spawn_bug(73, Vector2(260.0, 100.0), 2)
	await get_tree().process_frame
	far_bug.target = target
	var far_projectile: Variant = await _wait_for_projectile(get_tree().root, 30)
	assert(far_projectile != null)
	var far_distance: float = far_bug.global_position.distance_to(target.global_position)
	assert(far_distance > 34.0 and far_distance <= 150.5)
	assert(far_projectile.color.is_equal_approx(Color(0.5, 1.0, 0.3)))
	far_projectile._physics_process(10.0)
	assert(target.damage_calls.size() == 1)
	far_bug.queue_free()
	await get_tree().process_frame

	target.damage_calls.clear()
	target.health = 100.0
	var near_bug: GrayboxBug = _spawn_bug(73, Vector2(340.0, 100.0), 1)
	await get_tree().process_frame
	near_bug.target = target
	for _i: int in 90:
		if not target.damage_calls.is_empty():
			break
		await get_tree().physics_frame
	assert(target.damage_calls.size() == 1)
	assert(is_equal_approx(target.damage_calls[0], near_bug.source_damage))
	var near_distance: float = near_bug.global_position.distance_to(target.global_position)
	assert(near_distance <= 34.5)
	assert(_find_projectile(get_tree().root) == null)
	near_bug.queue_free()
	target.queue_free()
	await get_tree().process_frame


func test_acid_ram_reroll_to_one_keeps_building_shot_from_range_two() -> void:
	var bug: GrayboxBug = _spawn_bug(73, Vector2(100.0, 100.0), 1)
	await get_tree().process_frame
	bug.set_physics_process(false)
	var target: DummyTarget = DummyTarget.new()
	get_tree().root.add_child(target)
	target.global_position = bug.global_position + Vector2(64.0 * bug.map_scale(), 0.0)
	assert(bug.range_cells == 1)
	assert(bug._ai_shot_target_in_reach(target))
	target.global_position = bug.global_position + Vector2(400.0 * bug.map_scale(), 0.0)
	assert(not bug._ai_shot_target_in_reach(target))
	bug.queue_free()
	target.queue_free()
	await get_tree().process_frame


func test_enemy_profiles_shot_style() -> void:
	assert(String(GameBalance.ENEMY_PROFILES[72]["shot_style"]) == "beam")
	assert(String(GameBalance.ENEMY_PROFILES[73]["shot_style"]) == "bolt")
	for enemy_id: int in GameBalance.ENEMY_PROFILES.keys():
		if enemy_id != 72:
			assert(String(GameBalance.ENEMY_PROFILES[enemy_id].get("shot_style", "bolt")) == "bolt")


func test_projectile_points_apply_lifts() -> void:
	GameBalance.reset_bug_shot_heights()
	var frame := Node2D.new()
	frame.position = Vector2(50.0, 70.0)
	get_tree().root.add_child(frame)
	var bug: GrayboxBug = BUG_SCENE.instantiate() as GrayboxBug
	bug.enemy_id = 72
	bug.position = Vector2(100.0, 200.0)
	frame.add_child(bug)
	await get_tree().process_frame
	bug.set_physics_process(false)
	assert(is_equal_approx(bug.map_scale(), 1.0))
	var origin: Vector2 = bug.projectile_origin_global()
	assert(is_equal_approx(origin.x, bug.global_position.x))
	assert(is_equal_approx(origin.y, bug.global_position.y - GameBalance.BUG_SHOT_EYE_LIFT * bug.map_scale()))

	var base: GrayboxBase = GrayboxBase.new()
	get_tree().root.add_child(base)
	await get_tree().process_frame
	base.position = Vector2(300.0, 260.0)
	base.set_attack_front(Vector2(0.0, 20.0))
	bug.target = base
	var base_aim: Vector2 = base.attack_aim_global(bug.get_instance_id())
	var base_end: Vector2 = bug.projectile_end_global(base_aim)
	assert(is_equal_approx(base_end.x, base_aim.x))
	assert(is_equal_approx(base_end.y, base_aim.y - GameBalance.BUG_SHOT_BASE_HIT_LIFT_DEFAULT))
	assert(is_equal_approx(base_end.y, base_aim.y - GameBalance.bug_shot_base_hit_lift * bug.map_scale()))
	GameBalance.bug_shot_base_hit_lift = 85.0
	assert(is_equal_approx(bug.projectile_end_global(base_aim).y, base_aim.y - 85.0 * bug.map_scale()))

	var soldier: GrayboxTower = SOLDIER_SCENE.instantiate() as GrayboxTower
	get_tree().root.add_child(soldier)
	await get_tree().process_frame
	soldier.combat_enabled = false
	soldier.position = Vector2(400.0, 300.0)
	bug.target = soldier
	var tower_aim: Vector2 = soldier.global_position
	var tower_end: Vector2 = bug.projectile_end_global(tower_aim)
	assert(is_equal_approx(tower_end.x, tower_aim.x))
	assert(is_equal_approx(tower_end.y, tower_aim.y - GameBalance.BUG_SHOT_TOWER_HIT_LIFT_DEFAULT))
	assert(is_equal_approx(tower_end.y, tower_aim.y - GameBalance.bug_shot_tower_hit_lift * bug.map_scale()))
	GameBalance.bug_shot_tower_hit_lift = 40.0
	assert(is_equal_approx(bug.projectile_end_global(tower_aim).y, tower_aim.y - 40.0 * bug.map_scale()))

	frame.scale = Vector2(0.5, 0.5)
	await get_tree().process_frame
	assert(is_equal_approx(bug.map_scale(), 0.5))
	origin = bug.projectile_origin_global()
	assert(is_equal_approx(origin.y, bug.global_position.y - GameBalance.BUG_SHOT_EYE_LIFT * 0.5))
	assert(is_equal_approx(bug.projectile_end_global(tower_aim).y, tower_aim.y - 40.0 * 0.5))

	GameBalance.reset_bug_shot_heights()
	assert(is_equal_approx(GameBalance.bug_shot_base_hit_lift, GameBalance.BUG_SHOT_BASE_HIT_LIFT_DEFAULT))
	assert(is_equal_approx(GameBalance.bug_shot_tower_hit_lift, GameBalance.BUG_SHOT_TOWER_HIT_LIFT_DEFAULT))
	bug.queue_free()
	frame.queue_free()
	base.queue_free()
	soldier.queue_free()
	await get_tree().process_frame


func test_beam_projectile_delays_damage_and_ignores_dead_target() -> void:
	var target: DummyTarget = DummyTarget.new()
	get_tree().root.add_child(target)
	await get_tree().process_frame

	var beam: Variant = PROJECTILE_SCRIPT.new()
	beam.setup(Vector2.ZERO, Vector2(30.0, -GameBalance.bug_shot_tower_hit_lift), target, 8.0, 8600.0, Color(1.0, 0.15, 0.1), "beam")
	assert(beam.style == "beam")
	beam._physics_process(0.04)
	assert(target.damage_calls.is_empty())
	beam._physics_process(0.03)
	assert(target.damage_calls.is_empty())
	beam._physics_process(0.02)
	assert(target.damage_calls.size() == 1)
	assert(is_equal_approx(target.damage_calls[0], 8.0))
	assert(beam.has_hit)
	beam._physics_process(0.5)
	assert(target.damage_calls.size() == 1)
	beam.free()

	target.damage_calls.clear()
	target.health = 0.0
	var missed: Variant = PROJECTILE_SCRIPT.new()
	missed.setup(Vector2.ZERO, Vector2(30.0, -GameBalance.bug_shot_tower_hit_lift), target, 8.0, 8600.0, Color(1.0, 0.15, 0.1), "beam")
	for _i: int in 20:
		missed._physics_process(0.01)
	assert(target.damage_calls.is_empty())
	assert(missed.has_hit)
	missed.free()

	target.health = 100.0
	target.damage_calls.clear()
	var timed: Variant = PROJECTILE_SCRIPT.new()
	timed.setup(Vector2.ZERO, Vector2(30.0, -GameBalance.bug_shot_tower_hit_lift), target, 8.0, 8600.0, Color(1.0, 0.15, 0.1), "beam")
	for _i: int in 20:
		if not target.damage_calls.is_empty():
			break
		timed._physics_process(0.01)
	assert(target.damage_calls.size() == 1)
	timed.free()

	target.health = 100.0
	target.damage_calls.clear()
	var bolt: Variant = PROJECTILE_SCRIPT.new()
	bolt.setup(Vector2.ZERO, Vector2(30.0, -GameBalance.bug_shot_tower_hit_lift), target, 8.0, 8600.0, Color(0.5, 1.0, 0.3))
	assert(bolt.style == "bolt")
	bolt._physics_process(0.01)
	assert(target.damage_calls.is_empty())
	bolt._physics_process(10.0)
	assert(target.damage_calls.size() == 1)
	bolt.free()

	target.queue_free()
	await get_tree().process_frame


## 035: в момент попадания конец траектории обязан быть в радиусе попадания от цели, иначе урона нет.
func test_projectile_cancels_damage_when_destination_far_from_target() -> void:
	GameBalance.reset_bug_shot_heights()
	var target: DummyTarget = DummyTarget.new()
	target.position = Vector2(400.0, 0.0)
	get_tree().root.add_child(target)
	await get_tree().process_frame

	var bolt: Variant = PROJECTILE_SCRIPT.new()
	bolt.setup(Vector2.ZERO, Vector2(30.0, -GameBalance.bug_shot_tower_hit_lift), target, 8.0, 8600.0, Color(0.5, 1.0, 0.3))
	var bolt_cancelled: Array[int] = [0]
	bolt.far_shot_cancelled.connect(func() -> void: bolt_cancelled[0] += 1)
	bolt._physics_process(10.0)
	assert(target.damage_calls.is_empty())
	assert(bolt.has_hit)
	assert(bolt_cancelled[0] == 1)
	bolt.free()

	var beam: Variant = PROJECTILE_SCRIPT.new()
	beam.setup(Vector2.ZERO, Vector2(30.0, -GameBalance.bug_shot_tower_hit_lift), target, 8.0, 8600.0, Color(1.0, 0.15, 0.1), "beam")
	var beam_cancelled: Array[int] = [0]
	beam.far_shot_cancelled.connect(func() -> void: beam_cancelled[0] += 1)
	for _i: int in 30:
		beam._physics_process(0.01)
	assert(target.damage_calls.is_empty())
	assert(beam_cancelled[0] == 1)
	beam.free()

	# База: точка далеко от её арта — урона нет (подъём базы 60).
	var base: GrayboxBase = GrayboxBase.new()
	get_tree().root.add_child(base)
	await get_tree().process_frame
	base.position = Vector2(400.0, 0.0)
	var base_health_before: float = base.health
	var base_shot: Variant = PROJECTILE_SCRIPT.new()
	base_shot.setup(Vector2.ZERO, Vector2(30.0, 0.0), base, 8.0, 8600.0, Color(1, 1, 1))
	base_shot._physics_process(10.0)
	assert(is_equal_approx(base.health, base_health_before))
	base_shot.free()

	# Контроль: тот же выстрел с прицелом по цели (с подъёмом) урон наносит.
	target.position = Vector2(30.0, 0.0)
	var near_shot: Variant = PROJECTILE_SCRIPT.new()
	near_shot.setup(Vector2.ZERO, Vector2(30.0, -GameBalance.bug_shot_tower_hit_lift), target, 8.0, 8600.0, Color(0.5, 1.0, 0.3))
	near_shot._physics_process(10.0)
	assert(target.damage_calls.size() == 1)
	near_shot.free()

	target.queue_free()
	base.queue_free()
	await get_tree().process_frame


func test_eye_shooter_fires_beam_from_eye_level() -> void:
	var target: DummyTarget = DummyTarget.new()
	target.position = Vector2(200.0, 100.0)
	get_tree().root.add_child(target)
	await get_tree().process_frame
	var bug: GrayboxBug = _spawn_bug(72, Vector2(50.0, 100.0))
	await get_tree().process_frame
	bug.target = target
	var projectile: Variant = await _wait_for_projectile(get_tree().root, 180)
	assert(projectile != null)
	assert(projectile.style == "beam")
	assert(projectile.has_method("setup"))
	assert(is_equal_approx(projectile.position.y, bug.global_position.y - GameBalance.BUG_SHOT_EYE_LIFT * bug.map_scale()))
	var expected_end: Vector2 = bug.projectile_end_global(target.global_position)
	assert(absf(projectile._destination.y - expected_end.y) <= 8.001)
	assert(absf(projectile._destination.x - expected_end.x) <= 8.001)
	projectile.free()
	bug.queue_free()
	target.queue_free()
	await get_tree().process_frame
