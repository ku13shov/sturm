class_name BugSimTests
extends Node

const SIM_SCRIPT: Script = preload("res://tools/bug_sim.gd")
const SMOKE_PREFIX: String = "test_bug_sim_smoke"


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
	for path: String in [trajectory_path, events_path, summary_path]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	sim.queue_free()
	await get_tree().process_frame
