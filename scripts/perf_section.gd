class_name PerfSection
extends RefCounted
## Лёгкий замер времени подсистем (036): секции begin("имя")/end() на Time.get_ticks_usec().
## Полностью выключен, пока не открыта панель «Замеры» (или пока проба не включит enabled = true).
## Замеры копятся за кадр и раз в WINDOW_FRAMES кадров усредняются в мс/кадр.

const WINDOW_FRAMES: int = 30

static var enabled: bool = false
static var _stack_name: Array[String] = []
static var _stack_start: Array[int] = []
static var _frame_us: Dictionary = {}
static var _sum_us: Dictionary = {}
static var _avg_us: Dictionary = {}
static var _window_frames: int = 0

static func set_enabled(value: bool) -> void:
	if enabled == value:
		return
	enabled = value
	reset()

static func reset() -> void:
	_stack_name.clear()
	_stack_start.clear()
	_frame_us.clear()
	_sum_us.clear()
	_avg_us.clear()
	_window_frames = 0

static func begin(name: String) -> void:
	if not enabled:
		return
	_stack_name.append(name)
	_stack_start.append(Time.get_ticks_usec())

static func end() -> void:
	if not enabled:
		return
	var count: int = _stack_name.size()
	if count == 0:
		return
	var now: int = Time.get_ticks_usec()
	var idx: int = count - 1
	var name: String = _stack_name[idx]
	var start: int = _stack_start[idx]
	_stack_name.resize(idx)
	_stack_start.resize(idx)
	_frame_us[name] = int(_frame_us.get(name, 0)) + (now - start)

## Вызывается в начале кадра (graybox_vertical_slice._process): закрывает прошлый кадр в окно средних.
static func new_frame() -> void:
	if not enabled:
		return
	for key: Variant in _frame_us:
		var name: String = key as String
		_sum_us[name] = int(_sum_us.get(name, 0)) + int(_frame_us[key])
	_frame_us.clear()
	_window_frames += 1
	if _window_frames < WINDOW_FRAMES:
		return
	_avg_us.clear()
	var frames: float = float(_window_frames)
	for key: Variant in _sum_us:
		var name: String = key as String
		_avg_us[name] = float(int(_sum_us[key])) / frames
	_sum_us.clear()
	_window_frames = 0

static func avg_ms(name: String) -> float:
	return float(_avg_us.get(name, 0.0)) / 1000.0

static func has_section(name: String) -> bool:
	return _avg_us.has(name)

static func section_names() -> Array:
	return _avg_us.keys()

## Топ секций по среднему времени за окно: [{name, ms}], по убыванию.
static func top(count: int, exclude: Array = []) -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for key: Variant in _avg_us:
		var name: String = key as String
		if exclude.has(name):
			continue
		items.append({"name": name, "ms": float(_avg_us[key]) / 1000.0})
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["ms"]) > float(b["ms"]))
	if items.size() > count:
		items.resize(count)
	return items
