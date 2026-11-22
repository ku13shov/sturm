extends Node
## Проба застрявших жуков: живая волна, несколько зданий, лог жуков, которые не продвигаются.
## Запуск: run_scene res://tests/stuck_probe.tscn. Результат: tests/stuck_result.txt.

const GAME_SCENE: PackedScene = preload("res://scenes/gameplay/graybox_vertical_slice.tscn")
const OFFSETS: Array[Vector2] = [
	Vector2(-170, -60), Vector2(170, -70), Vector2(0, -190), Vector2(0, 200),
	Vector2(-300, 40), Vector2(300, 50), Vector2(-150, 300), Vector2(160, -320),
	Vector2(-330, -260), Vector2(340, 280), Vector2(-60, -420), Vector2(70, 430),
]
const RESULT_PATH: String = "res://tests/stuck_result.txt"
const STUCK_MS: int = 3000
const STUCK_RADIUS_UNITS: float = 25.0
const TIME_SCALE: float = 3.0

var game: GrayboxVerticalSlice = null
var lines: PackedStringArray = PackedStringArray()
var tracked: Dictionary = {}
var reported: Dictionary = {}
var tick: float = 0.0
var spawn_timer: float = 0.0
var flip_state: Dictionary = {}
var flip_reported: Dictionary = {}
var switch_logged: int = 0

func _log(line: String) -> void:
	print(line)
	lines.append(line)
	var f: FileAccess = FileAccess.open(RESULT_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(lines) + "\n")
		f.close()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	add_child(game)
	await get_tree().process_frame
	game.base.health = 1000000.0
	game.credits = 1000000
	game._on_intro_confirmed()
	var base_pos: Vector2 = game.base.position
	for off: Vector2 in OFFSETS:
		var cell: Vector2i = game._cell_from_position(base_pos + off)
		game._restore_building({"building_id": 163, "cell_x": cell.x, "cell_y": cell.y, "health": 1000000.0, "upgrade_level": 0})
	Engine.time_scale = TIME_SCALE
	_log("СТАРТ пробы застрявших жуков, time_scale %.0f" % TIME_SCALE)

func _process(delta: float) -> void:
	if not is_instance_valid(game):
		return
	if game.notice_open:
		game._on_notice_confirmed()
	tick += delta
	spawn_timer += delta
	if spawn_timer >= 0.4 and game.enemies.get_child_count() < 30:
		spawn_timer = 0.0
		game._spawn_bug(Vector2.ZERO, true)
	if tick < 0.25:
		return
	tick = 0.0
	var now: int = Time.get_ticks_msec()
	for node: Node in game.enemies.get_children():
		var bug: GrayboxBug = node as GrayboxBug
		if not is_instance_valid(bug) or bug.is_dying:
			continue
		var id: int = bug.get_instance_id()
		var unit: float = maxf(bug.map_scale(), 0.001)
		var cur_target: int = bug.target.get_instance_id() if is_instance_valid(bug.target) else 0
		var flips: Dictionary = flip_state.get(id, {"t": cur_target, "n": 0, "since": now})
		if int(flips["t"]) != cur_target:
			if switch_logged < 60:
				switch_logged += 1
				var bpos: Vector2 = game.entities.to_local(bug.global_position)
				var base_map: Vector2 = game.entities.to_local(game.base.global_position)
				var tname: String = "нет"
				var t_to_base: float = -1.0
				var b_to_t: float = -1.0
				if is_instance_valid(bug.target):
					tname = "БАЗА" if bug.target == game.base else str(bug.target.name)
					var tmap: Vector2 = game.entities.to_local(bug.target.global_position)
					t_to_base = tmap.distance_to(base_map)
					b_to_t = bpos.distance_to(tmap)
				_log("  смена цели t=%.1f жук %d: -> %s | жук-база %.0f, жук-цель %.0f, цель-база %.0f, путь %d/%d" % [
					game.play_time, id % 100000, tname, bpos.distance_to(base_map), b_to_t, t_to_base, bug.path_index, bug.path_points.size()])
			flips["t"] = cur_target
			flips["n"] = int(flips["n"]) + 1
		if now - int(flips["since"]) > 4000:
			if int(flips["n"]) >= 3 and not flip_reported.has(id):
				flip_reported[id] = true
				_log("ПЕРЕКЛЮЧЕНИЯ ЦЕЛИ: жук %d сменил цель %d раз за ~4 с, поз %s, цель %s" % [id, int(flips["n"]), str(bug.global_position.snapped(Vector2(1, 1))), str(bug.target.name) if is_instance_valid(bug.target) else "нет"])
			flips["n"] = 0
			flips["since"] = now
		flip_state[id] = flips
		var info: Dictionary = tracked.get(id, {})
		if info.is_empty() or bug.global_position.distance_to(info["anchor"] as Vector2) / unit > STUCK_RADIUS_UNITS or Time.get_ticks_msec() / 1000.0 < bug.paralyzed_until:
			tracked[id] = {"anchor": bug.global_position, "ms": now}
			continue
		var dist: float = -1.0
		if is_instance_valid(bug.target):
			dist = bug.global_position.distance_to(bug.target.global_position) / unit
		if dist >= 0.0 and dist <= 34.0:
			tracked[id]["ms"] = now
			continue
		if now - int(info["ms"]) >= STUCK_MS and not reported.has(id):
			reported[id] = true
			_report(bug, dist, unit)

func _report(bug: GrayboxBug, dist: float, unit: float) -> void:
	var dest: Vector2 = bug.target.global_position if is_instance_valid(bug.target) else bug.global_position
	var dest_kind: String = "цель"
	if bug.path_index < bug.path_points.size():
		dest = bug._path_point_to_global(bug.path_index)
		dest_kind = "точка пути %d/%d" % [bug.path_index, bug.path_points.size()]
	var s: String = "ЗАСТРЯЛ t=%.0f с: поз %s, цель %s (%s), до цели %.0f, %s, до неё %.1f, скорость %.1f, на полу %s, слой %d маска %d" % [
		game.play_time, str(bug.global_position.snapped(Vector2(1, 1))), str(bug.target.name) if is_instance_valid(bug.target) else "нет",
		bug.target.get_class() if is_instance_valid(bug.target) else "-", dist, dest_kind, bug.global_position.distance_to(dest) / unit,
		bug.velocity.length() / unit, str(bug.is_on_floor()), bug.collision_layer, bug.collision_mask]
	_log(s)
	var cnt: int = bug.get_slide_collision_count()
	_log("  столкновений в последнем move_and_slide: %d" % cnt)
	for i: int in range(mini(cnt, 4)):
		var c: KinematicCollision2D = bug.get_slide_collision(i)
		var col: Object = c.get_collider()
		_log("  - %s (%s) нормаль %s" % [str(col), col.get_class() if col != null else "-", str(c.get_normal())])
	var near: int = 0
	for other: Node in game.enemies.get_children():
		if other != bug and other is Node2D and (other as Node2D).global_position.distance_to(bug.global_position) / unit < 40.0:
			near += 1
	_log("  жуков рядом (<40): %d; путь: %d точек; версия сетки %d/%d" % [near, bug.path_points.size(), bug.path_grid_version, bug._current_grid_version()])
	if bug.path_index < bug.path_points.size():
		var cell_ok: String = ""
		if game.has_method("_cell_from_position"):
			var cell: Vector2i = game._cell_from_position(dest)
			cell_ok = "клетка точки %s" % str(cell)
		_log("  " + cell_ok)
