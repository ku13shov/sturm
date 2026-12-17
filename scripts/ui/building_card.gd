class_name BuildingCard
extends Control
## Карточка выбранного здания или базы (UI-1, шаг U4) вместо старой панели «Управление зданием».
## Собирается кодом из темы кита. Игровая логика остаётся в graybox_vertical_slice.gd: карточка получает данные
## через update_data() каждый кадр и сообщает о нажатиях сигналами.
##
## Поведение по утверждённому превью: сравнение «80 → 100» (новое значение зелёным), при нехватке денег цена красная
## и подпись «не хватает N» (нажатие трясёт цену), бар прогресса при стройке и модернизации, крестик 30 px с зоной ~48,
## тап вне карточки закрывает её (это делает игра), появление 0.2 с со сдвигом 14 px, закрытие 0.14 с.

signal upgrade_pressed
## Нажали «ДО УР. N»: прыжок модернизации сразу на открытый уровень.
signal jump_upgrade_pressed
signal repair_pressed
## Нажали «ИССЛЕДОВАНИЯ» (станция 175): игра открывает меню исследований.
signal research_pressed
## Нажали «ЩИТ +N • 1000 $»: игра начинает монтаж щита здания (019).
signal shield_pressed
signal sell_pressed
signal close_requested
## Нажали «МОДЕРНИЗИРОВАТЬ» без денег: игра трясёт плашку денег в HUD.
signal insufficient_funds

const UI_THEME: Theme = preload("res://assets/ui/ui_kit_theme.tres")
const STAT_TOOLTIP: Script = preload("res://scripts/ui/stat_tooltip.gd")
const TEX_MONEY: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_money.png")
const TEX_HEALTH: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_health.png")
const TEX_ARMOR: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_armor.png")
const TEX_ATTACK: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_attack.png")
const TEX_RANGE: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_range.png")
const TEX_ARROW: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_arrow_right.png")
const TEX_CLOSE: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_close.png")
const TEX_PIP_FULL: Texture2D = preload("res://assets/ui/kit/ui_kit/pip_full.png")
const TEX_PIP_EMPTY: Texture2D = preload("res://assets/ui/kit/ui_kit/pip_empty.png")
const TEX_SHIELD: Texture2D = preload("res://assets/sprites/ui/actions/action_super_shield.png")

const PANEL_WIDTH: float = 408.0
const PAD_TOP: float = 56.0
const PAD_SIDE: float = 28.0
const PAD_BOTTOM: float = 40.0
const ICON_BOX: float = 104.0
const BOTTOM_GAP: float = 92.0
const ANIM_IN: float = 0.2
const ANIM_OUT: float = 0.14
const SLIDE_PX: float = 14.0

const COLOR_SAND: Color = Color(0.9608, 0.851, 0.6902, 1.0)
const COLOR_DIM: Color = Color(0.6902, 0.5647, 0.4392, 1.0)
const COLOR_COPPER: Color = Color(0.9098, 0.5725, 0.2275, 1.0)
const COLOR_RED: Color = Color(1.0, 0.353, 0.235, 1.0)
const COLOR_SHORT: Color = Color(1.0, 0.541, 0.424, 1.0)
const COLOR_GREEN: Color = Color(0.498, 0.827, 0.353, 1.0)
const COLOR_SHIELD: Color = Color(0.42, 0.72, 1.0, 1.0)
const STAT_KEYS: Array[String] = ["health", "armor", "attack", "range"]

var is_open: bool = false

var _frame: Panel
var _vbox: VBoxContainer
var _title: Label
var _close_button: UiCloseButton
var _icon: TextureRect
var _level_label: Label
var _pip_row: HBoxContainer
var _pip_count: int = -1
var _pip_filled: int = -1
var _hp_label: Label
var _hp_bar: UiBar
var _shield_box: VBoxContainer
var _shield_bar: UiBar
var _shield_label: Label
var _stat_boxes: Dictionary = {}
var _stat_value: Dictionary = {}
var _stat_arrow: Dictionary = {}
var _stat_next: Dictionary = {}
var _progress_box: VBoxContainer
var _progress_label: Label
var _progress_bar: UiBar
var _upgrade_button: Button
var _cost_row: HBoxContainer
var _cost_label: Label
var _short_label: Label
var _jump_button: Button
var _jump_cost_row: HBoxContainer
var _jump_cost_label: Label
var _jump_short_label: Label
var _can_afford_jump: bool = true
var _jump_hard_disabled: bool = true
var _jump_level: int = 3
var _repair_button: Button
var _research_button: Button
var _shield_button: Button
var _sell_button: Button
var _can_afford_upgrade: bool = true
var _upgrade_hard_disabled: bool = false
var _frame_base: Vector2 = Vector2.ZERO
var _tween: Tween
var _closing: bool = false
var _stat_tooltip
var _last_title: String = ""


func _ready() -> void:
	theme = UI_THEME
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_build_ui()
	get_viewport().size_changed.connect(_center_frame)


## Показать с анимацией. Повторный вызов при открытой карточке ничего не делает.
func open() -> void:
	if is_open and not _closing:
		return
	is_open = true
	_closing = false
	visible = true
	if _stat_tooltip != null:
		_stat_tooltip.hide_tooltip()
	_fit_frame()
	_kill_tween()
	_frame.modulate.a = 0.0
	_frame.position = _frame_base + Vector2(0.0, SLIDE_PX)
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_frame, "modulate:a", 1.0, ANIM_IN)
	_tween.tween_property(_frame, "position:y", _frame_base.y, ANIM_IN).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Закрыть с анимацией 0.14 с.
func close() -> void:
	if not is_open or _closing:
		return
	_closing = true
	if _stat_tooltip != null:
		_stat_tooltip.hide_tooltip()
	_kill_tween()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_frame, "modulate:a", 0.0, ANIM_OUT)
	_tween.tween_property(_frame, "position:y", _frame_base.y + SLIDE_PX * 0.6, ANIM_OUT)
	_tween.chain().tween_callback(_finish_close)


## Закрыть сразу (смена режима, конец игры).
func close_now() -> void:
	_kill_tween()
	is_open = false
	_closing = false
	visible = false
	if _stat_tooltip != null:
		_stat_tooltip.hide_tooltip()


func contains_point(point: Vector2) -> bool:
	return is_open and visible and _frame != null and _frame.get_global_rect().has_point(point)


## Данные карточки. Ключи:
## title, icon (Texture2D), level (с нуля), max_level, health, max_health,
## stats: Array[{key, value, next(необязательно)}], progress_label и progress (0..1; пустая подпись = скрыт),
## upgrade{visible, enabled, text, cost, money}, repair{visible, enabled, text}, sell{visible, enabled, text}.
func update_data(data: Dictionary) -> void:
	if _frame == null:
		return
	var title: String = str(data.get("title", ""))
	if title != _last_title:
		_last_title = title
		if _stat_tooltip != null:
			_stat_tooltip.hide_tooltip()
	_title.text = title
	_icon.texture = data.get("icon") as Texture2D
	_update_level(int(data.get("level", 0)), int(data.get("max_level", 0)))
	_update_health(float(data.get("health", 0.0)), float(data.get("max_health", 1.0)))
	_update_shield_bar(data)
	_update_stats(data.get("stats", []) as Array)
	var progress_text: String = str(data.get("progress_label", ""))
	_progress_box.visible = not progress_text.is_empty()
	if _progress_box.visible:
		_progress_label.text = progress_text
		_progress_bar.ratio = float(data.get("progress", 0.0))
	_update_buttons(data)


func _build_ui() -> void:
	_frame = Panel.new()
	_frame.name = "Frame"
	_frame.theme_type_variation = &"PanelFrame"
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	_frame.size = Vector2(PANEL_WIDTH, 400.0)
	add_child(_frame)
	_frame.gui_input.connect(_on_frame_input)

	_stat_tooltip = STAT_TOOLTIP.new()
	_frame.add_child(_stat_tooltip)

	_title = _make_label("", 17, COLOR_SAND)
	_title.name = "Title"
	_title.position = Vector2(84.0, 0.0)
	_title.size = Vector2(PANEL_WIDTH - 154.0, 36.0)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_frame.add_child(_title)

	_close_button = UiCloseButton.new()
	_close_button.place_in_frame(PANEL_WIDTH)
	_close_button.pressed.connect(func() -> void: close_requested.emit())
	_frame.add_child(_close_button)

	_vbox = VBoxContainer.new()
	_vbox.name = "Content"
	_vbox.position = Vector2(PAD_SIDE, PAD_TOP)
	_vbox.size = Vector2(PANEL_WIDTH - PAD_SIDE * 2.0, 10.0)
	_vbox.add_theme_constant_override("separation", 8)
	_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	_frame.add_child(_vbox)
	_vbox.minimum_size_changed.connect(_fit_frame)

	_build_header()
	_build_stats()
	_build_progress()
	_build_buttons()


func _build_header() -> void:
	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	header.mouse_filter = Control.MOUSE_FILTER_PASS
	_vbox.add_child(header)

	var back: StyleBoxFlat = StyleBoxFlat.new()
	back.bg_color = Color(0.125, 0.102, 0.082, 1.0)
	back.border_color = Color(0.353, 0.227, 0.125, 1.0)
	back.set_border_width_all(2)
	var icon_panel: Panel = Panel.new()
	icon_panel.add_theme_stylebox_override("panel", back)
	icon_panel.custom_minimum_size = Vector2(ICON_BOX, ICON_BOX)
	icon_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(icon_panel)
	_icon = TextureRect.new()
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	_icon.offset_left = 4.0
	_icon.offset_top = 4.0
	_icon.offset_right = -4.0
	_icon.offset_bottom = -4.0
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_panel.add_child(_icon)

	var info: VBoxContainer = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 6)
	info.mouse_filter = Control.MOUSE_FILTER_PASS
	header.add_child(info)

	_level_label = _make_label("", 16, COLOR_COPPER)
	info.add_child(_level_label)
	_pip_row = HBoxContainer.new()
	_pip_row.add_theme_constant_override("separation", 4)
	info.add_child(_pip_row)

	var hp_row: HBoxContainer = HBoxContainer.new()
	hp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(hp_row)
	var hp_hit: HBoxContainer = HBoxContainer.new()
	hp_hit.name = "HealthHit"
	hp_hit.add_theme_constant_override("separation", 6)
	hp_row.add_child(hp_hit)
	hp_hit.add_child(_make_icon(TEX_HEALTH, 22.0))
	_hp_label = _make_label("", 18, COLOR_SAND)
	hp_hit.add_child(_hp_label)
	_stat_tooltip.bind(hp_hit, "health")

	_hp_bar = UiBar.new()
	_hp_bar.kind = UiBar.Kind.HP
	_hp_bar.custom_minimum_size = Vector2(0.0, 20.0)
	info.add_child(_hp_bar)

	_shield_box = VBoxContainer.new()
	_shield_box.add_theme_constant_override("separation", 3)
	_shield_box.visible = false
	info.add_child(_shield_box)
	_shield_bar = UiBar.new()
	_shield_bar.kind = UiBar.Kind.SHIELD
	_shield_bar.custom_minimum_size = Vector2(0.0, 16.0)
	_shield_box.add_child(_shield_bar)
	_shield_label = _make_label("", 14, COLOR_SHIELD)
	_shield_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_shield_box.add_child(_shield_label)


func _build_stats() -> void:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 4)
	grid.mouse_filter = Control.MOUSE_FILTER_PASS
	_vbox.add_child(grid)
	var icons: Dictionary = {"health": TEX_HEALTH, "armor": TEX_ARMOR, "attack": TEX_ATTACK, "range": TEX_RANGE}
	for key: String in STAT_KEYS:
		var box: HBoxContainer = HBoxContainer.new()
		box.custom_minimum_size = Vector2(172.0, 30.0)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var hit: HBoxContainer = HBoxContainer.new()
		hit.name = "Stat_" + key
		hit.add_theme_constant_override("separation", 6)
		box.add_child(hit)
		hit.add_child(_make_icon(icons[key] as Texture2D, 24.0))
		var value: Label = _make_label("0", 20, COLOR_SAND)
		hit.add_child(value)
		var arrow: TextureRect = _make_icon(TEX_ARROW, 16.0)
		hit.add_child(arrow)
		var next: Label = _make_label("0", 20, COLOR_GREEN)
		hit.add_child(next)
		grid.add_child(box)
		_stat_boxes[key] = box
		_stat_value[key] = value
		_stat_arrow[key] = arrow
		_stat_next[key] = next
		_stat_tooltip.bind(hit, key)


func _build_progress() -> void:
	_progress_box = VBoxContainer.new()
	_progress_box.add_theme_constant_override("separation", 4)
	_progress_box.visible = false
	_vbox.add_child(_progress_box)
	_progress_label = _make_label("", 16, COLOR_COPPER)
	_progress_box.add_child(_progress_label)
	_progress_bar = UiBar.new()
	_progress_bar.kind = UiBar.Kind.PROGRESS
	_progress_bar.custom_minimum_size = Vector2(0.0, 20.0)
	_progress_box.add_child(_progress_bar)


func _build_buttons() -> void:
	_upgrade_button = Button.new()
	_upgrade_button.theme_type_variation = &"PrimaryButton"
	_upgrade_button.focus_mode = Control.FOCUS_NONE
	_upgrade_button.custom_minimum_size = Vector2(0.0, 58.0)
	_upgrade_button.pressed.connect(_on_upgrade_pressed)
	_vbox.add_child(_upgrade_button)

	_cost_row = HBoxContainer.new()
	_cost_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_cost_row.add_theme_constant_override("separation", 6)
	_vbox.add_child(_cost_row)
	_cost_row.add_child(_make_icon(TEX_MONEY, 20.0))
	_cost_label = _make_label("0", 20, COLOR_COPPER)
	_cost_row.add_child(_cost_label)
	_short_label = _make_label("", 14, COLOR_SHORT)
	_cost_row.add_child(_short_label)

	_jump_button = Button.new()
	_jump_button.theme_type_variation = &"SecondaryButton"
	_jump_button.focus_mode = Control.FOCUS_NONE
	_jump_button.custom_minimum_size = Vector2(0.0, 52.0)
	_jump_button.add_theme_font_size_override("font_size", 17)
	_jump_button.visible = false
	_jump_button.pressed.connect(_on_jump_pressed)
	_vbox.add_child(_jump_button)

	_jump_cost_row = HBoxContainer.new()
	_jump_cost_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_jump_cost_row.add_theme_constant_override("separation", 6)
	_jump_cost_row.visible = false
	_vbox.add_child(_jump_cost_row)
	_jump_cost_row.add_child(_make_icon(TEX_MONEY, 20.0))
	_jump_cost_label = _make_label("0", 20, COLOR_COPPER)
	_jump_cost_row.add_child(_jump_cost_label)
	_jump_short_label = _make_label("", 14, COLOR_SHORT)
	_jump_cost_row.add_child(_jump_short_label)

	_research_button = Button.new()
	_research_button.theme_type_variation = &"SecondaryButton"
	_research_button.focus_mode = Control.FOCUS_NONE
	_research_button.custom_minimum_size = Vector2(0.0, 52.0)
	_research_button.add_theme_font_size_override("font_size", 17)
	_research_button.visible = false
	_research_button.pressed.connect(func() -> void: research_pressed.emit())
	_vbox.add_child(_research_button)

	_shield_button = Button.new()
	_shield_button.theme_type_variation = &"SecondaryButton"
	_shield_button.focus_mode = Control.FOCUS_NONE
	_shield_button.custom_minimum_size = Vector2(0.0, 48.0)
	_shield_button.add_theme_font_size_override("font_size", 17)
	_shield_button.icon = TEX_SHIELD
	_shield_button.add_theme_constant_override("icon_max_width", 26)
	_shield_button.visible = false
	_shield_button.pressed.connect(func() -> void: shield_pressed.emit())
	_vbox.add_child(_shield_button)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_vbox.add_child(row)
	_repair_button = Button.new()
	_repair_button.theme_type_variation = &"SecondaryButton"
	_repair_button.focus_mode = Control.FOCUS_NONE
	_repair_button.custom_minimum_size = Vector2(0.0, 52.0)
	_repair_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_repair_button.add_theme_font_size_override("font_size", 17)
	_repair_button.pressed.connect(func() -> void: repair_pressed.emit())
	row.add_child(_repair_button)
	_sell_button = Button.new()
	_sell_button.theme_type_variation = &"DangerButton"
	_sell_button.focus_mode = Control.FOCUS_NONE
	_sell_button.custom_minimum_size = Vector2(0.0, 52.0)
	_sell_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sell_button.add_theme_font_size_override("font_size", 17)
	_sell_button.pressed.connect(func() -> void: sell_pressed.emit())
	row.add_child(_sell_button)


func _update_level(level: int, max_level: int) -> void:
	var count: int = maxi(max_level + 1, 1)
	var filled: int = clampi(level + 1, 1, count)
	_level_label.text = "УРОВЕНЬ %d / %d" % [filled, count]
	if count == _pip_count and filled == _pip_filled:
		return
	_pip_count = count
	_pip_filled = filled
	for child: Node in _pip_row.get_children():
		_pip_row.remove_child(child)
		child.queue_free()
	for index: int in range(count):
		_pip_row.add_child(_make_icon(TEX_PIP_FULL if index < filled else TEX_PIP_EMPTY, 22.0))


func _update_health(health: float, max_health: float) -> void:
	_hp_label.text = "%.0f / %.0f" % [maxf(health, 0.0), max_health]
	_hp_bar.ratio = clampf(health / maxf(max_health, 1.0), 0.0, 1.0)


## Вторая полоска под ОЖ: только у установленного щита. Без питания энергостанции — тусклая.
func _update_shield_bar(data: Dictionary) -> void:
	var installed: bool = bool(data.get("shield_installed", false))
	_shield_box.visible = installed
	if not installed:
		return
	var points: float = maxf(float(data.get("shield_points", 0.0)), 0.0)
	var capacity: float = maxf(float(data.get("shield_capacity", 0.0)), 1.0)
	_shield_bar.ratio = clampf(points / capacity, 0.0, 1.0)
	_shield_label.text = "ЩИТ  %.0f / %.0f" % [points, capacity]
	_shield_box.modulate = Color.WHITE if bool(data.get("shield_powered", false)) else Color(1.0, 1.0, 1.0, 0.55)


func _update_stats(stats: Array) -> void:
	var present: Dictionary = {}
	for entry_value: Variant in stats:
		var entry: Dictionary = entry_value as Dictionary
		var key: String = str(entry.get("key", ""))
		if not _stat_boxes.has(key):
			continue
		present[key] = true
		var value: float = float(entry.get("value", 0.0))
		(_stat_value[key] as Label).text = "%.0f" % value
		var has_next: bool = entry.has("next") and not is_equal_approx(float(entry["next"]), value)
		(_stat_arrow[key] as Control).visible = has_next
		(_stat_next[key] as Label).visible = has_next
		if has_next:
			(_stat_next[key] as Label).text = "%.0f" % float(entry["next"])
	for key: String in STAT_KEYS:
		(_stat_boxes[key] as Control).visible = present.has(key)
	if _stat_tooltip != null and _stat_tooltip.is_showing() and not present.has(_stat_tooltip.current_key()):
		_stat_tooltip.hide_tooltip()


func _update_buttons(data: Dictionary) -> void:
	var upgrade: Dictionary = data.get("upgrade", {}) as Dictionary
	var repair: Dictionary = data.get("repair", {}) as Dictionary
	var sell: Dictionary = data.get("sell", {}) as Dictionary
	_upgrade_button.visible = bool(upgrade.get("visible", false))
	_upgrade_button.text = str(upgrade.get("text", "МОДЕРНИЗИРОВАТЬ"))
	_upgrade_hard_disabled = not bool(upgrade.get("enabled", false))
	var cost: int = int(upgrade.get("cost", 0))
	var money: int = int(upgrade.get("money", 0))
	var show_cost: bool = _upgrade_button.visible and cost > 0 and not _upgrade_hard_disabled
	_can_afford_upgrade = money >= cost
	_cost_row.visible = show_cost
	if show_cost:
		var shortage: int = cost - money
		_cost_label.text = str(cost)
		var cost_color: Color = COLOR_RED if shortage > 0 else COLOR_COPPER
		if _cost_label.get_theme_color("font_color") != cost_color:
			_cost_label.add_theme_color_override("font_color", cost_color)
		_short_label.text = "не хватает %d" % shortage if shortage > 0 else ""
	_upgrade_button.disabled = _upgrade_hard_disabled
	_upgrade_button.modulate = Color(0.8, 0.74, 0.7, 1.0) if (show_cost and not _can_afford_upgrade) else Color.WHITE
	var can_jump: bool = bool(data.get("can_jump", false))
	_jump_level = int(data.get("jump_level", 3))
	_jump_hard_disabled = not can_jump
	var jump_cost: int = int(data.get("jump_cost", 0))
	var show_jump: bool = can_jump and jump_cost > 0
	_jump_button.visible = can_jump
	_jump_button.disabled = _jump_hard_disabled
	_jump_button.text = "ДО УР. %d" % _jump_level
	_can_afford_jump = money >= jump_cost
	_jump_cost_row.visible = show_jump
	if show_jump:
		var jump_shortage: int = jump_cost - money
		_jump_cost_label.text = str(jump_cost)
		var jump_color: Color = COLOR_RED if jump_shortage > 0 else COLOR_COPPER
		if _jump_cost_label.get_theme_color("font_color") != jump_color:
			_jump_cost_label.add_theme_color_override("font_color", jump_color)
		_jump_short_label.text = "не хватает %d" % jump_shortage if jump_shortage > 0 else ""
	_jump_button.modulate = Color(0.8, 0.74, 0.7, 1.0) if (show_jump and not _can_afford_jump) else Color.WHITE
	var research: Dictionary = data.get("research", {}) as Dictionary
	_research_button.visible = bool(research.get("visible", false))
	_research_button.disabled = not bool(research.get("enabled", false))
	_research_button.text = str(research.get("text", "ИССЛЕДОВАНИЯ"))
	var shield: Dictionary = data.get("shield", {}) as Dictionary
	_shield_button.visible = bool(shield.get("visible", false))
	_shield_button.disabled = not bool(shield.get("enabled", false))
	_shield_button.text = str(shield.get("text", "ЩИТ"))
	_repair_button.visible = bool(repair.get("visible", false))
	_repair_button.disabled = not bool(repair.get("enabled", false))
	_repair_button.text = str(repair.get("text", "РЕМОНТ"))
	_sell_button.visible = bool(sell.get("visible", false))
	_sell_button.disabled = not bool(sell.get("enabled", false))
	_sell_button.text = str(sell.get("text", "СНЕСТИ"))
	_repair_button.get_parent().visible = _repair_button.visible or _sell_button.visible


func _on_upgrade_pressed() -> void:
	if _upgrade_hard_disabled:
		return
	if not _can_afford_upgrade:
		insufficient_funds.emit()
		_shake(_cost_row)
		return
	upgrade_pressed.emit()


func _on_jump_pressed() -> void:
	if _jump_hard_disabled:
		return
	if not _can_afford_jump:
		insufficient_funds.emit()
		_shake(_jump_cost_row)
		return
	jump_upgrade_pressed.emit()


## Тряска узла (поворот на пару градусов): работает и внутри контейнеров.
func _shake(node: Control) -> void:
	node.pivot_offset = node.size * 0.5
	var shake: Tween = create_tween()
	for angle: float in [-2.5, 2.5, -2.0, 2.0, -1.0, 0.0]:
		shake.tween_property(node, "rotation_degrees", angle, 0.06)


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _make_icon(texture: Texture2D, side: float) -> TextureRect:
	var icon: TextureRect = TextureRect.new()
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(side, side)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _finish_close() -> void:
	is_open = false
	_closing = false
	visible = false


## Тап мимо тултипа внутри карточки скрывает его; кнопки и характеристики гасят тап сами.
func _on_frame_input(event: InputEvent) -> void:
	if not _is_tap(event) or _stat_tooltip == null or not _stat_tooltip.is_showing():
		return
	if _stat_tooltip.get_rect().has_point(_event_position(event)):
		return
	_stat_tooltip.hide_tooltip()


func _event_position(event: InputEvent) -> Vector2:
	if event is InputEventMouseButton:
		return (event as InputEventMouseButton).position
	if event is InputEventScreenTouch:
		return (event as InputEventScreenTouch).position
	return Vector2.ZERO


func _is_tap(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		return mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT
	if event is InputEventScreenTouch:
		return (event as InputEventScreenTouch).pressed
	return false


func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null


func _fit_frame() -> void:
	if _frame == null or _vbox == null:
		return
	_frame.size = Vector2(PANEL_WIDTH, PAD_TOP + _vbox.get_combined_minimum_size().y + PAD_BOTTOM)
	_center_frame()


## Карточка стоит внизу по центру над рядом кнопок HUD; считается от размера экрана, а не узла.
func _center_frame() -> void:
	if _frame == null:
		return
	var screen: Vector2 = get_viewport_rect().size
	var insets: Vector4 = UiSafeArea.insets(get_viewport())
	var origin: Vector2 = get_global_transform_with_canvas().origin
	var target: Vector2 = Vector2((screen.x - _frame.size.x) * 0.5, screen.y - _frame.size.y - BOTTOM_GAP - insets.w)
	_frame_base = (target - origin).round()
	if _tween == null or not _tween.is_running():
		_frame.position = _frame_base
