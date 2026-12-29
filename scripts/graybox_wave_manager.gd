class_name GrayboxWaveManager
extends Node

const WAVE_GENERATOR_SCRIPT: Script = preload("res://scripts/wave_generator.gd")

signal wave_started(wave_number: int, enemy_count: int)
signal wave_cleared(wave_number: int)
signal all_waves_complete
signal spawn_requested(spawn_index: int)
signal intermission_started(wave_number: int)
signal wave_start_requested

@export var wave_counts: Array[int] = [2, 3, 4]
@export var spawn_interval: float = 0.8
@export var inter_wave_delay: float = 2.5
@export var opening_delay: float = 12.0
@export var temporary_balance_status: String = "TEMPORARY_BALANCE"

var wave_plan: Array = []
var wave_seed: int = 0
var _plan_cycles: int = 0
var _plan_available_rows: Array[int] = []

func build_plan(seed_value: int, cycles: int, available_rows: Array[int]) -> void:
	wave_seed = seed_value
	_plan_cycles = cycles
	_plan_available_rows = available_rows.duplicate()
	wave_plan = WAVE_GENERATOR_SCRIPT.generate(seed_value, cycles, available_rows)
	var counts: Array[int] = []
	for wave_value: Variant in wave_plan:
		if wave_value is Array:
			counts.append((wave_value as Array).size())
		else:
			counts.append(0)
	wave_counts = counts

func current_spawn_entry(offset: int = 0) -> Dictionary:
	var fallback: Dictionary = {"enemy_id": 70, "level": 0, "boss": false}
	if wave_number < 1 or wave_number > wave_plan.size():
		return fallback
	var wave_value: Variant = wave_plan[wave_number - 1]
	if not wave_value is Array:
		return fallback
	var wave: Array = wave_value as Array
	var total: int = wave.size()
	if wave_number - 1 < wave_counts.size():
		total = wave_counts[wave_number - 1]
	var index_in_wave: int = total - pending_spawns - 1 + offset
	if index_in_wave < 0 or index_in_wave >= wave.size():
		return fallback
	var entry_value: Variant = wave[index_in_wave]
	if entry_value is Dictionary:
		return entry_value as Dictionary
	return fallback

var wave_number: int = 0
var pending_spawns: int = 0
var active_enemies: int = 0
var spawn_index: int = 0
var spawn_timer: float = 0.0
var next_wave_timer: float = 0.0
var opening_timer: float = 0.0
var running: bool = false
var finished: bool = false

func start() -> void:
	wave_number = 0
	pending_spawns = 0
	active_enemies = 0
	spawn_index = 0
	spawn_timer = 0.0
	next_wave_timer = 0.0
	opening_timer = opening_delay
	running = true
	finished = false
	_start_next_wave()

func _process(delta: float) -> void:
	PerfSection.begin("волны")
	if not running or finished:
		PerfSection.end()
		return
	if opening_timer > 0.0:
		opening_timer = maxf(opening_timer - delta, 0.0)
		PerfSection.end()
		return
	if pending_spawns > 0:
		if _group_spawn_enabled():
			# 031b: в original_lite вся волна выходит группами в один тик, лимит BUG_MAX_ALIVE.
			_spawn_wave_groups()
			PerfSection.end()
			return
		spawn_timer = maxf(spawn_timer - delta, 0.0)
		if spawn_timer <= 0.0:
			pending_spawns -= 1
			active_enemies += 1
			spawn_requested.emit(spawn_index)
			spawn_index += 1
			spawn_timer = spawn_interval
		PerfSection.end()
		return
	if active_enemies > 0:
		PerfSection.end()
		return
	if next_wave_timer > 0.0:
		next_wave_timer = maxf(next_wave_timer - delta, 0.0)
		if next_wave_timer <= 0.0:
			_start_next_wave()
		PerfSection.end()
		return
	_start_next_wave()
	PerfSection.end()

func _group_spawn_enabled() -> bool:
	return GameBalance.BUG_AI_MODE == GameBalance.BUG_AI_MODE_LITE

## 031b: выдача очереди волны группами (C.java R()/B()): группа выходит целиком, если в лимите
## BUG_MAX_ALIVE хватает мест; иначе урезается как в R() (var15 = vA.length - bc - 1) или ждёт слота.
func _spawn_wave_groups() -> void:
	var max_alive: int = maxi(GameBalance.BUG_MAX_ALIVE, 1)
	while pending_spawns > 0:
		if active_enemies >= max_alive:
			break
		var entry: Dictionary = current_spawn_entry(1)
		var group_size: int = maxi(int(entry.get("group_size", 1)), 1)
		var group_index: int = clampi(int(entry.get("group_index", 0)), 0, group_size)
		var group_remaining: int = maxi(group_size - group_index, 1)
		group_remaining = mini(group_remaining, pending_spawns)
		var free_slots: int = max_alive - active_enemies
		var count: int = group_remaining
		if count > free_slots:
			count = free_slots - 1
			if count <= 0:
				break
		for _i: int in range(count):
			pending_spawns -= 1
			active_enemies += 1
			spawn_requested.emit(spawn_index)
			spawn_index += 1

func save_state() -> Dictionary:
	return {
		"wave_number": wave_number,
		"pending_spawns": pending_spawns,
		"active_enemies": active_enemies,
		"spawn_index": spawn_index,
		"spawn_timer": spawn_timer,
		"next_wave_timer": next_wave_timer,
		"running": running,
		"finished": finished,
		"wave_seed": wave_seed,
		"wave_cycles": _plan_cycles,
		"wave_available_rows": _plan_available_rows
	}

func restore_state(data: Dictionary, restored_enemy_count: int) -> void:
	if data.has("wave_seed"):
		var restored_seed: int = int(data.get("wave_seed", 0))
		var restored_cycles: int = int(data.get("wave_cycles", _plan_cycles))
		if restored_cycles <= 0:
			restored_cycles = 5
		var restored_rows: Array[int] = []
		var saved_rows: Variant = data.get("wave_available_rows", [])
		if saved_rows is Array and not (saved_rows as Array).is_empty():
			for row_value: Variant in saved_rows as Array:
				restored_rows.append(int(row_value))
		else:
			restored_rows = _plan_available_rows.duplicate()
		if restored_rows.is_empty():
			restored_rows = [0, 1, 2, 3]
		build_plan(restored_seed, restored_cycles, restored_rows)
	wave_number = clampi(int(data.get("wave_number", 0)), 0, wave_counts.size())
	pending_spawns = clampi(int(data.get("pending_spawns", 0)), 0, 1000)
	active_enemies = maxi(restored_enemy_count, 0)
	spawn_index = maxi(int(data.get("spawn_index", 0)), 0)
	spawn_timer = clampf(float(data.get("spawn_timer", 0.0)), 0.0, spawn_interval)
	next_wave_timer = clampf(float(data.get("next_wave_timer", 0.0)), 0.0, inter_wave_delay)
	finished = bool(data.get("finished", false))
	running = bool(data.get("running", true)) and not finished
	if pending_spawns == 0 and active_enemies == 0 and wave_number > 0 and not finished and wave_number < wave_counts.size():
		next_wave_timer = maxf(next_wave_timer, 0.25)
		intermission_started.emit(wave_number + 1)

func notify_enemy_died() -> void:
	active_enemies = maxi(active_enemies - 1, 0)
	if _group_spawn_enabled() and pending_spawns > 0:
		_spawn_wave_groups()
	if pending_spawns == 0 and active_enemies == 0:
		wave_cleared.emit(wave_number)
		if wave_number >= wave_counts.size():
			finished = true
			running = false
			all_waves_complete.emit()
			return
		next_wave_timer = inter_wave_delay
		intermission_started.emit(wave_number + 1)

func request_next_wave() -> bool:
	if not running or finished or pending_spawns > 0 or active_enemies > 0 or wave_number >= wave_counts.size():
		return false
	if next_wave_timer > 0.0:
		next_wave_timer = 0.0
	wave_start_requested.emit()
	_start_next_wave()
	return true

func _start_next_wave() -> void:
	if wave_number >= wave_counts.size():
		return
	next_wave_timer = 0.0
	wave_number += 1
	pending_spawns = wave_counts[wave_number - 1]
	spawn_timer = 0.0
	wave_started.emit(wave_number, pending_spawns)
