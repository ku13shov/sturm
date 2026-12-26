class_name BugSimTests
extends Node

const SIM_SCRIPT: Script = preload("res://tools/bug_sim.gd")
const SMOKE_PREFIX: String = "test_bug_sim_smoke"
const FAR_SHOT_PREFIX: String = "test_bug_sim_far_shot"
const SIDE_NAMES: Array[String] = ["top", "right", "bottom", "left"]


func _sim_file(suffix: String) -> String:
	return "user://bug_sim/%s_%s.csv" % [SMOKE_PREFIX, suffix]


func test_parse_args_and_side_names() -> void:
	var sim: Node = SIM_SCRIPT.new()
	var parsed: Dictionary = sim._parse_args(PackedStringArray([
		"--side", "right", "--bugs", "3", "--type", "eye_shooter", "--towers", "none",
		"--mode", "classic", "--seed", "42", "--duration", "1.5", "--boss", "--out", "x"
	]))
	assert(parsed["side"] == "right")
	assert(parsed["bugs"] == 3)
	assert(parsed["mode"] == "classic")
	assert(parsed["seed"] == 42)
	assert(is_equal_approx(float(parsed["duration"]), 1.5))
	assert(bool(parsed["boss"]))
	assert(parsed["out"] == "x")
	assert(sim._parse_sides("all") == [0, 1, 2, 3])
	assert(sim._parse_sides("right") == [1])
	assert(sim._resolve_bug_id("eye_shooter") == 72)
	assert(sim._state_name(GrayboxBug.AiState.FIGHT) == "FIGHT")
	# 035: сценарий far_shot сам ставит eye_shooter 20 уровня, явные параметры сохраняются.
	var far_defaults: Dictionary = sim._parse_args(PackedStringArray(["--scenario", "far_shot"]))
	assert(sim._resolve_bug_id(str(far_defaults["type"])) == 72)
	assert(int(far_defaults["level"]) == 20)
	assert(far_defaults["shield"] == false)
	assert(is_equal_approx(float(far_defaults["zoom"]), 1.0))
	var far_explicit: Dictionary = sim._parse_args(PackedStringArray(["--scenario", "far_shot", "--type", "basic", "--level", "3", "--zoom", "0.75", "--shield"]))
	assert(sim._resolve_bug_id(str(far_explicit["type"])) == 70)
	assert(int(far_explicit["level"]) == 3)
	assert(bool(far_explicit["shield"]))
	assert(is_equal_approx(float(far_explicit["zoom"]), 0.75))
	sim.free()


func test_simulator_runs_and_writes_csv() -> void:
	var sim: Node = SIM_SCRIPT.new()
	sim.auto_run = false
	get_tree().root.add_child(sim)
	sim._args = sim._parse_args(PackedStringArray([
		"--side", "right", "--bugs", "1", "--type", "basic", "--towers", "none",
		"--mode", "original_lite", "--seed", "7", "--duration", "0.6",
		"--spawn-interval", "0.1", "--out", SMOKE_PREFIX
	]))
	await sim._run_one(1, GameBalance.BUG_AI_MODE_LITE, 7)
	var trajectory_path: String = _sim_file("trajectory")
	var events_path: String = _sim_file("events")
	var summary_path: String = _sim_file("summary")
	assert(FileAccess.file_exists(trajectory_path))
	assert(FileAccess.file_exists(events_path))
	assert(FileAccess.file_exists(summary_path))
	var trajectory_text: String = FileAccess.get_file_as_string(trajectory_path)
	var events_text: String = FileAccess.get_file_as_string(events_path)
	var summary_text: String = FileAccess.get_file_as_string(summary_path)
	assert(trajectory_text.begins_with("time,bug,state,x,y,hp"))
	assert(trajectory_text.find("b0") >= 0)
	assert(events_text.begins_with("time,bug,event,detail"))
	assert(events_text.find(",spawn,") >= 0)
	assert(summary_text.find("mode,original_lite") >= 0)
	assert(summary_text.find("side,right") >= 0)
	assert(summary_text.find("attack_cell_changes,") >= 0)
	assert(summary_text.find("targeted_labels,") >= 0)
	for path: String in [trajectory_path, events_path, summary_path]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	sim.queue_free()
	await get_tree().process_frame


## 031a: сценарий towers_ring ставит кольцо из 4 башен: слабая солдат ур.1 и 3 сильных лазерных ур.3.
func test_towers_ring_scenario_places_ring_towers() -> void:
	var sim: Node = SIM_SCRIPT.new()
	sim.auto_run = false
	sim._args = sim._parse_args(PackedStringArray(["--scenario", "towers_ring", "--side", "right"]))
	var packed: PackedScene = load("res://scenes/gameplay/graybox_vertical_slice.tscn") as PackedScene
	var scene: GrayboxVerticalSlice = packed.instantiate() as GrayboxVerticalSlice
	get_tree().root.add_child(scene)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var placements: Array = sim._scenario_placements(scene)
	assert(placements.size() == 4)
	var weak_count: int = 0
	var strong_count: int = 0
	var cells: Dictionary = {}
	for item_value: Variant in placements:
		var item: Dictionary = item_value as Dictionary
		var cell_data: Array = item["cell"] as Array
		var cell: Vector2i = Vector2i(int(cell_data[0]), int(cell_data[1]))
		assert(not cells.has(cell))
		cells[cell] = true
		if int(item["building_id"]) == 163 and int(item["level"]) == 1:
			weak_count += 1
		elif int(item["building_id"]) == 157 and int(item["level"]) == 3:
			strong_count += 1
	assert(weak_count == 1)
	assert(strong_count == 3)
	scene.queue_free()
	sim.free()
	await get_tree().process_frame


## 031b: --groups on — вся очередь сразу, но не больше BUG_MAX_ALIVE живых.
func test_groups_on_respects_alive_limit() -> void:
	var previous_mode: String = GameBalance.BUG_AI_MODE
	GameBalance.BUG_AI_MODE = GameBalance.BUG_AI_MODE_LITE
	var sim: Node = SIM_SCRIPT.new()
	sim.auto_run = false
	get_tree().root.add_child(sim)
	sim._args = sim._parse_args(PackedStringArray([
		"--side", "right", "--bugs", "45", "--groups", "on", "--seed", "3", "--duration", "2", "--out", "test_bug_sim_groups"
	]))
	await sim._run_one(1, GameBalance.BUG_AI_MODE_LITE, 3)
	var prefix: String = "user://bug_sim/test_bug_sim_groups"
	var summary_text: String = FileAccess.get_file_as_string(prefix + "_summary.csv")
	for suffix: String in ["_summary.csv", "_events.csv", "_trajectory.csv"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(prefix + suffix))
	sim.queue_free()
	GameBalance.BUG_AI_MODE = previous_mode
	await get_tree().process_frame
	assert(_summary_value(summary_text, "max_alive") == str(GameBalance.BUG_MAX_ALIVE))
	assert(_summary_value(summary_text, "spawned") == str(GameBalance.BUG_MAX_ALIVE))


func _summary_value(summary_text: String, key: String) -> String:
	for line: String in summary_text.split("\n"):
		var parts: PackedStringArray = line.split(",")
		if parts.size() >= 2 and parts[0] == key:
			return parts[1]
	return ""


## 035: сценарий far_shot — eye_shooter 20 ур. с другой стороны, разный зум/камера, база со щитом и без;
## ни один выстрел по базе не дальше attack_reach()+2, и выстрелы по базе вообще были.
func test_far_shot_scenario_never_reaches_base_from_afar() -> void:
	# Сторона right на сиде 5 — самый короткий заход (первое попадание ~15.4 с), чтобы тест шёл быстро.
	var cases: Array = [
		{"side": 1, "zoom": "1.5", "shield": true, "suffix": "right_z1_5_shield"},
		{"side": 1, "zoom": "0.75", "shield": false, "suffix": "right_z0_75_noshield"},
	]
	# Ускоряем физику только на время прогонов (симулятор считает время по числу тиков), чтобы тест шёл секунды, а не минуту.
	var previous_time_scale: float = Engine.time_scale
	Engine.time_scale = 6.0
	var results: Array = []
	for case_value: Variant in cases:
		var case_data: Dictionary = case_value as Dictionary
		var side: int = int(case_data["side"])
		var prefix: String = "%s_%s" % [FAR_SHOT_PREFIX, str(case_data["suffix"])]
		var args: PackedStringArray = PackedStringArray([
			"--side", SIDE_NAMES[side], "--bugs", "3", "--scenario", "far_shot",
			"--zoom", str(case_data["zoom"]), "--duration", "24", "--spawn-interval", "0.3",
			"--mode", GameBalance.BUG_AI_MODE_LITE, "--seed", "5", "--out", prefix
		])
		if bool(case_data["shield"]):
			args.append("--shield")
		var sim: Node = SIM_SCRIPT.new()
		sim.auto_run = false
		get_tree().root.add_child(sim)
		sim._args = sim._parse_args(args)
		await sim._run_one(side, GameBalance.BUG_AI_MODE_LITE, 5)
		var summary_path: String = "user://bug_sim/%s_summary.csv" % prefix
		var events_path: String = "user://bug_sim/%s_events.csv" % prefix
		var trajectory_path: String = "user://bug_sim/%s_trajectory.csv" % prefix
		var result: Dictionary = {
			"suffix": str(case_data["suffix"]),
			"summary_exists": FileAccess.file_exists(summary_path),
			"summary": FileAccess.get_file_as_string(summary_path) if FileAccess.file_exists(summary_path) else "",
			"events": FileAccess.get_file_as_string(events_path) if FileAccess.file_exists(events_path) else ""
		}
		results.append(result)
		for path: String in [summary_path, events_path, trajectory_path]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		sim.queue_free()
		await get_tree().process_frame
	Engine.time_scale = previous_time_scale
	for result_value: Variant in results:
		var result: Dictionary = result_value as Dictionary
		var summary_text: String = str(result["summary"])
		assert(bool(result["summary_exists"]))
		assert(_summary_value(summary_text, "scenario") == "far_shot")
		assert(_summary_value(summary_text, "far_base_shots") == "0")
		assert(_summary_value(summary_text, "far_shot_assert") == "ok")
		assert(_summary_value(summary_text, "hits_by_base").to_int() > 0)
		var base_hits: int = 0
		for line: String in str(result["events"]).split("\n"):
			if line.find(",hit,base") < 0:
				continue
			base_hits += 1
			var edge_index: int = line.find("edge_d=")
			assert(edge_index >= 0)
			var edge_text: String = line.substr(edge_index + 7).split(",")[0]
			assert(edge_text.to_float() <= 152.0)
		assert(base_hits > 0)
