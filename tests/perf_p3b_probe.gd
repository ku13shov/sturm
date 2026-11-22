extends Node
## Проба P3b: 6 зданий «солдаты» ур.1 и ур.2, ~10 жуков, все режимы СКРЫТЬ выключены.
## Печатает средние draw calls за ~1 с. Для сравнения: до P3b было 462 (ур.1) и 659 (ур.2).
## Запуск: run_scene res://tests/perf_p3b_probe.tscn, duration_ms около 15000.

const GAME_SCENE: PackedScene = preload("res://scenes/gameplay/graybox_vertical_slice.tscn")
const OFFSETS: Array[Vector2] = [
	Vector2(-170, -60), Vector2(-170, 90), Vector2(170, -70),
	Vector2(170, 100), Vector2(0, -190), Vector2(0, 200),
]
const SCENARIOS: Array = [
	["солдаты ур.1 (level 0)", 163, 0],
	["солдаты ур.2 (level 1)", 163, 1],
]
const BUGS_WANTED: int = 10
const SETTLE_MS: int = 400
const SAMPLE_MS: int = 800
const RESULT_PATH: String = "res://tests/perf_p3b_result.txt"

var game: GrayboxVerticalSlice = null
var result_lines: PackedStringArray = PackedStringArray()

func _log(line: String) -> void:
	print(line)
	result_lines.append(line)
	var f: FileAccess = FileAccess.open(RESULT_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(result_lines) + "\n")
		f.close()

func _ready() -> void:
	game = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	add_child(game)
	await get_tree().process_frame
	game.base.health = 1000000.0
	game.credits = 1000000
	game._on_intro_confirmed()
	game.perf_stats_enabled = true
	_log("ПРОБА P3b: viewport %s, метка %s" % [str(get_viewport().get_visible_rect().size), game.PERF_BUILD_TAG])
	for sc: Array in SCENARIOS:
		await _setup_scenario(int(sc[1]), int(sc[2]))
		await _measure(sc[0] as String)
		await _modes_check(sc[0] as String)
		await _cpu_attribution(sc[0] as String)
	_log("ПРОБА ЗАВЕРШЕНА")

func _avg_process_ms() -> float:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 400:
		await get_tree().process_frame
	var sum: float = 0.0
	var frames: int = 0
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1500:
		await get_tree().process_frame
		sum += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		frames += 1
	return sum / float(maxi(frames, 1))

## Делит стоимость кадра на скрипты и обновление отрисовки: process отключаем (скрипты стоят) или прячем (скрипты идут).
func _cpu_attribution(label: String) -> void:
	_top_up_bugs()
	var base: float = await _avg_process_ms()
	_log("  %s: process всё как есть %.2f мс" % [label, base])
	game.towers.process_mode = Node.PROCESS_MODE_DISABLED
	var towers_off: float = await _avg_process_ms()
	game.towers.process_mode = Node.PROCESS_MODE_INHERIT
	_log("  %s: process башни ОТКЛЮЧЕНЫ (скрипты стоят) %.2f мс (скрипты башен ~%.2f)" % [label, towers_off, base - towers_off])
	game.towers.visible = false
	var towers_hidden: float = await _avg_process_ms()
	game.towers.visible = true
	_log("  %s: process башни СПРЯТАНЫ (скрипты идут) %.2f мс (отрисовка башен ~%.2f)" % [label, towers_hidden, base - towers_hidden])
	game.enemies.process_mode = Node.PROCESS_MODE_DISABLED
	var bugs_off: float = await _avg_process_ms()
	game.enemies.process_mode = Node.PROCESS_MODE_INHERIT
	_log("  %s: process жуки ОТКЛЮЧЕНЫ %.2f мс (жуки ~%.2f)" % [label, bugs_off, base - bugs_off])

func _modes_check(label: String) -> void:
	for mode: int in [0, 10, 11, 12]:
		game._restore_debug_hidden()
		game.debug_hide_mode = mode
		game._apply_debug_hide()
		var hidden: int = game.debug_hidden_nodes.size()
		var dc: float = await _avg_dc()
		_log("  %s: режим %d «%s» | скрыто узлов %d | draw calls %.0f" % [label, mode, game.DEBUG_HIDE_LABELS[mode], hidden, dc])
	game._restore_debug_hidden()
	game.debug_hide_mode = 0

## Скрывает по одной категории узлов во всех башнях и печатает, сколько draw calls она давала.
func _breakdown(label: String) -> void:
	var base: float = await _avg_dc()
	var cats: Array = [
		["SheetBody", "тела солдат"], ["SheetGlow", "свечения солдат"], ["SheetFlash", "слой вспышки"],
		["Pad", "вся тумба"], ["GroundShadow", "тень земли"], ["GroundWear", "износ земли"],
		["BarrierShadows", "тени барьеров (CanvasGroup)"],
	]
	for c: Array in cats:
		var nodes: Array = []
		for t: Node in game.towers.get_children():
			if (c[0] as String) == "Pad" or (c[0] as String) == "GroundShadow" or (c[0] as String) == "GroundWear":
				var n: Node = t.get_node_or_null(c[0] as String)
				if n != null:
					nodes.append(n)
			else:
				nodes.append_array(t.find_children(c[0] as String, "", true, false))
		for n: Node in nodes:
			n.visible = false
		var dc: float = await _avg_dc()
		for n: Node in nodes:
			n.visible = true
		_log("  %s: без «%s» %.0f (минус %.0f, узлов %d)" % [label, c[1], dc, base - dc, nodes.size()])

func _avg_dc() -> float:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 250:
		await get_tree().process_frame
	var sum: float = 0.0
	var frames: int = 0
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 500:
		await get_tree().process_frame
		sum += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		frames += 1
	return sum / float(maxi(frames, 1))

func _process(_delta: float) -> void:
	if is_instance_valid(game) and game.notice_open:
		game._on_notice_confirmed()

func _setup_scenario(building_id: int, level: int) -> void:
	game._restore_debug_hidden()
	game.debug_hide_mode = 0
	game._clear_saved_buildings()
	for e: Node in game.enemies.get_children():
		e.queue_free()
	await get_tree().process_frame
	var base_pos: Vector2 = game.base.position
	for off: Vector2 in OFFSETS:
		var cell: Vector2i = game._cell_from_position(base_pos + off)
		game._restore_building({"building_id": building_id, "cell_x": cell.x, "cell_y": cell.y, "health": 1000000.0, "upgrade_level": level})
	for t: Node in game.towers.get_children():
		if t.get_node_or_null("GroundWear") == null:
			var gw: GroundWear = GroundWear.new()
			gw.name = "GroundWear"
			t.add_child(gw)
	for i: int in range(25):
		await get_tree().process_frame

func _top_up_bugs() -> void:
	var base_pos: Vector2 = game.base.position
	var n: int = game.enemies.get_child_count()
	var k: int = 0
	while n < BUGS_WANTED:
		var ang: float = TAU * float(k) / float(BUGS_WANTED) + 0.3
		game._spawn_bug(game.entities.to_global(base_pos + Vector2.RIGHT.rotated(ang) * 300.0), false)
		n += 1
		k += 1

func _measure(label: String) -> void:
	_top_up_bugs()
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < SETTLE_MS:
		await get_tree().process_frame
	var dc_sum: float = 0.0
	var obj_sum: float = 0.0
	var frames: int = 0
	var dc_max: int = 0
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < SAMPLE_MS:
		await get_tree().process_frame
		var dc: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		dc_sum += float(dc)
		dc_max = maxi(dc_max, dc)
		obj_sum += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		frames += 1
	var f: float = float(maxi(frames, 1))
	_log("%s | draw calls %.0f (макс %d) | объекты %.0f | жуки %d | здания %d" % [
		label, dc_sum / f, dc_max, obj_sum / f, game.enemies.get_child_count(), game.towers.get_child_count()])
