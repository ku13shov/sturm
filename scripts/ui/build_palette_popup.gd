class_name BuildPalettePopup
extends Control
## Выбор постройки карточками (UI-1, шаг U3) вместо выпадающего списка.
## Интерфейс собирается кодом из темы кита. Игровая логика остаётся в graybox_vertical_slice.gd:
## попап только показывает данные (open) и сообщает о выборе сигналами.
##
## Поведение по утверждённому превью: выбранная карточка оранжевая, закрытая серая с замком и причиной,
## при нехватке денег карточка притушена, цена красная, подпись «не хватает N», на «ПОСТРОИТЬ» плашка денег
## и цена трясутся; тап вне панели закрывает окно; окно появляется за 0.2 с, закрывается за 0.14 с.

signal building_chosen(building_id: int)
signal confirmed(building_id: int)
signal cancelled
## Нажали «ПОСТРОИТЬ» без денег: игра трясёт плашку денег в HUD.
signal insufficient_funds

const UI_THEME: Theme = preload("res://assets/ui/ui_kit_theme.tres")
const MARQUEE_LABEL: Script = preload("res://scripts/ui/marquee_label.gd")
const STAT_TOOLTIP: Script = preload("res://scripts/ui/stat_tooltip.gd")
const TEX_MONEY: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_money.png")
const TEX_LOCK: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_lock.png")
const TEX_HEALTH: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_health.png")
const TEX_ARMOR: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_armor.png")
const TEX_ATTACK: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_attack.png")
const TEX_RANGE: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_range.png")

const PANEL_WIDTH: float = 408.0
const PAD_TOP: float = 56.0
const PAD_SIDE: float = 28.0
const PAD_BOTTOM: float = 40.0
const CARD_SIZE: Vector2 = Vector2(112.0, 178.0)
const ICON_BOX: float = 80.0
## Высота окна карточек: карточка + горизонтальная полоса и запас.
const SCROLL_HEIGHT: float = 198.0
const ANIM_IN: float = 0.2
const ANIM_OUT: float = 0.14
const SLIDE_PX: float = 14.0

const COLOR_SAND: Color = Color(0.9608, 0.851, 0.6902, 1.0)
const COLOR_DIM: Color = Color(0.6902, 0.5647, 0.4392, 1.0)
const COLOR_COPPER: Color = Color(0.9098, 0.5725, 0.2275, 1.0)
const COLOR_RED: Color = Color(1.0, 0.353, 0.235, 1.0)
const COLOR_SHORT: Color = Color(1.0, 0.541, 0.424, 1.0)
const STAT_KEYS: Array[String] = ["health", "armor", "attack", "range"]

var selected_id: int = -1
## Выбранный уровень будущего здания (1..3). Слайс читает его после confirmed.
var selected_level: int = 1

var _money: int = 0
var _closing: bool = false
var _entries: Array[Dictionary] = []
var _cards: Dictionary = {}
var _group: ButtonGroup = ButtonGroup.new()
var _dim: ColorRect
var _frame: Panel
var _vbox: VBoxContainer
var _money_plate: PanelContainer
var _money_label: Label
var _card_row: HBoxContainer
var _cards_scroll: ScrollContainer
var _touch_scroll: UiTouchScroll
var _stat_boxes: Dictionary = {}
var _stat_labels: Dictionary = {}
var _cost_row: HBoxContainer
var _cost_label: Label
var _level_row: HBoxContainer
var _level_buttons: Array[Button] = []
var _confirm_button: Button
var _cancel_button: Button
var _frame_base: Vector2 = Vector2.ZERO
var _tween: Tween
var _hint_panel: PanelContainer
var _hint_box: VBoxContainer
var _hint_visible: bool = false
var _stat_tooltip


## Карточка постройки: кнопка с выбором (toggle) и содержимым из обычных узлов.
class BuildCard extends Button:
	var building_id: int = -1
	var cost: int = 0
	var locked: bool = false
	var status_text: String = ""
	var requirements: Array = []
	var unlocked_level: int = 1
	var level_costs: Array = []
	var price_label: Label
	var shortage_label: Label
	var icon_box: Control
	var name_label

	func _init() -> void:
		theme_type_variation = &"CardButton"
		toggle_mode = true
		focus_mode = Control.FOCUS_NONE
		custom_minimum_size = Vector2(112.0, 178.0)


func _ready() -> void:
	theme = UI_THEME
	_build_ui()
	visibility_changed.connect(_on_visibility_changed)
	resized.connect(_center_frame)
	get_viewport().size_changed.connect(_center_frame)


## Показать окно: entries = [{id, name, cost, icon, locked_reason, stats{health, armor, attack, range}}].
func open(entries: Array[Dictionary], money: int) -> void:
	_entries = entries
	_money = money
	_closing = false
	selected_level = 1
	_hide_hint()
	if _stat_tooltip != null:
		_stat_tooltip.hide_tooltip()
	_rebuild_level_row(null)
	_rebuild_cards()
	_select_default()
	_refresh_money_state()
	visible = true
	call_deferred("_scroll_to_selected")


func refresh_money(money: int) -> void:
	_money = money
	_refresh_money_state()


func _build_ui() -> void:
	_dim = ColorRect.new()
	_dim.name = "Dim"
	_dim.color = Color(0.0, 0.0, 0.0, 0.65)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(_on_dim_input)
	add_child(_dim)

	_frame = Panel.new()
	_frame.name = "Frame"
	_frame.theme_type_variation = &"PanelFrame"
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	_frame.size = Vector2(PANEL_WIDTH, 500.0)
	add_child(_frame)
	_frame.gui_input.connect(_on_frame_input)

	_stat_tooltip = STAT_TOOLTIP.new()
	_frame.add_child(_stat_tooltip)
	_stat_tooltip.shown.connect(_hide_hint)

	var title: Label = _make_label("ВЫБОР ПОСТРОЙКИ", 17, COLOR_SAND)
	title.name = "Title"
	title.position = Vector2(84.0, 0.0)
	title.size = Vector2(PANEL_WIDTH - 154.0, 36.0)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_frame.add_child(title)

	var close_button: UiCloseButton = UiCloseButton.new()
	close_button.place_in_frame(PANEL_WIDTH)
	close_button.pressed.connect(close_animated)
	_frame.add_child(close_button)

	_vbox = VBoxContainer.new()
	_vbox.name = "Content"
	_vbox.position = Vector2(PAD_SIDE, PAD_TOP)
	_vbox.size = Vector2(PANEL_WIDTH - PAD_SIDE * 2.0, 10.0)
	_vbox.add_theme_constant_override("separation", 8)
	_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	_frame.add_child(_vbox)
	_vbox.minimum_size_changed.connect(_fit_frame)

	var money_row: HBoxContainer = HBoxContainer.new()
	money_row.alignment = BoxContainer.ALIGNMENT_END
	_vbox.add_child(money_row)
	_money_plate = PanelContainer.new()
	_money_plate.theme_type_variation = &"InfoPlate"
	_money_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	money_row.add_child(_money_plate)
	var money_box: HBoxContainer = HBoxContainer.new()
	money_box.add_theme_constant_override("separation", 6)
	money_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_money_plate.add_child(money_box)
	money_box.add_child(_make_icon(TEX_MONEY, 24.0))
	_money_label = _make_label("0", 22, COLOR_COPPER)
	money_box.add_child(_money_label)

	_card_row = HBoxContainer.new()
	_card_row.add_theme_constant_override("separation", 8)
	_card_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_card_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_scroll = ScrollContainer.new()
	_cards_scroll.name = "CardsScroll"
	_cards_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_cards_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiScrollStyle.apply_h(_cards_scroll.get_h_scroll_bar())
	_touch_scroll = UiTouchScroll.new()
	_touch_scroll.name = "CardsTouch"
	_vbox.add_child(_touch_scroll)
	_touch_scroll.setup_horizontal(_cards_scroll, SCROLL_HEIGHT)
	_touch_scroll.tapped.connect(_on_cards_tapped)
	_cards_scroll.add_child(_card_row)

	var stats_row: HBoxContainer = HBoxContainer.new()
	stats_row.add_theme_constant_override("separation", 18)
	stats_row.custom_minimum_size = Vector2(0.0, 30.0)
	stats_row.mouse_filter = Control.MOUSE_FILTER_PASS
	_vbox.add_child(stats_row)
	var stat_icons: Dictionary = {"health": TEX_HEALTH, "armor": TEX_ARMOR, "attack": TEX_ATTACK, "range": TEX_RANGE}
	for key: String in STAT_KEYS:
		var box: HBoxContainer = HBoxContainer.new()
		box.add_theme_constant_override("separation", 6)
		box.add_child(_make_icon(stat_icons[key] as Texture2D, 24.0))
		var value_label: Label = _make_label("0", 20, COLOR_SAND)
		box.add_child(value_label)
		stats_row.add_child(box)
		_stat_boxes[key] = box
		_stat_labels[key] = value_label
		_stat_tooltip.bind(box, key)

	_level_row = HBoxContainer.new()
	_level_row.name = "LevelRow"
	_level_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_level_row.add_theme_constant_override("separation", 8)
	_level_row.visible = false
	_vbox.add_child(_level_row)

	_cost_row = HBoxContainer.new()
	_cost_row.add_theme_constant_override("separation", 8)
	_vbox.add_child(_cost_row)
	_cost_row.add_child(_make_icon(TEX_MONEY, 26.0))
	_cost_label = _make_label("0", 24, COLOR_COPPER)
	_cost_row.add_child(_cost_label)

	_confirm_button = Button.new()
	_confirm_button.theme_type_variation = &"PrimaryButton"
	_confirm_button.text = "ПОСТРОИТЬ"
	_confirm_button.focus_mode = Control.FOCUS_NONE
	_confirm_button.custom_minimum_size = Vector2(0.0, 58.0)
	_confirm_button.pressed.connect(_on_confirm_pressed)
	_vbox.add_child(_confirm_button)

	_cancel_button = Button.new()
	_cancel_button.theme_type_variation = &"SecondaryButton"
	_cancel_button.text = "ОТМЕНА"
	_cancel_button.focus_mode = Control.FOCUS_NONE
	_cancel_button.custom_minimum_size = Vector2(0.0, 52.0)
	_cancel_button.pressed.connect(close_animated)
	_vbox.add_child(_cancel_button)

	var hint: Label = _make_label("Не подтверждённые цены и параметры отмечены как временные.", 14, COLOR_DIM)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(PANEL_WIDTH - PAD_SIDE * 2.0, 40.0)
	_vbox.add_child(hint)

	_build_hint_panel()


## Всплывающая подсказка о требованиях: без значков и эмодзи, невыполненные пары красные,
## выполненные приглушены. Показывается по нажатию на закрытую карточку.
func _build_hint_panel() -> void:
	_hint_panel = PanelContainer.new()
	_hint_panel.name = "RequirementHint"
	_hint_panel.theme_type_variation = &"InfoPlate"
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_hint_panel.z_index = 20
	_hint_panel.visible = false
	_frame.add_child(_hint_panel)
	_hint_box = VBoxContainer.new()
	_hint_box.add_theme_constant_override("separation", 2)
	_hint_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_child(_hint_box)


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


func _rebuild_cards() -> void:
	for child: Node in _card_row.get_children():
		_card_row.remove_child(child)
		child.queue_free()
	_cards.clear()
	for entry: Dictionary in _entries:
		var card: BuildCard = _make_card(entry)
		_card_row.add_child(card)
		_cards[card.building_id] = card


func _make_card(entry: Dictionary) -> BuildCard:
	var card: BuildCard = BuildCard.new()
	card.building_id = int(entry.get("id", -1))
	card.cost = int(entry.get("cost", 0))
	card.unlocked_level = int(entry.get("unlocked_level", 1))
	var cost_values: Variant = entry.get("level_costs", [])
	if cost_values is Array:
		card.level_costs = cost_values as Array
	var reason: String = str(entry.get("locked_reason", ""))
	card.locked = bool(entry.get("locked", not reason.is_empty()))
	card.status_text = str(entry.get("status", ""))
	var requirement_values: Variant = entry.get("requirements", [])
	if requirement_values is Array:
		card.requirements = requirement_values as Array
	card.button_group = _group

	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 8.0
	box.offset_top = 14.0
	box.offset_right = -8.0
	box.offset_bottom = -8.0
	box.add_theme_constant_override("separation", 4)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(box)

	var back: StyleBoxFlat = StyleBoxFlat.new()
	back.bg_color = Color(0.125, 0.102, 0.082, 1.0)
	back.border_color = Color(0.353, 0.227, 0.125, 1.0)
	back.set_border_width_all(2)
	var icon_panel: Panel = Panel.new()
	icon_panel.add_theme_stylebox_override("panel", back)
	icon_panel.custom_minimum_size = Vector2(ICON_BOX, ICON_BOX)
	icon_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(icon_panel)
	var icon: TextureRect = TextureRect.new()
	icon.texture = entry.get("icon") as Texture2D
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = 4.0
	icon.offset_top = 4.0
	icon.offset_right = -4.0
	icon.offset_bottom = -4.0
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_panel.add_child(icon)
	card.icon_box = icon_panel

	var name_label = MARQUEE_LABEL.new()
	name_label.setup(15, COLOR_SAND, HORIZONTAL_ALIGNMENT_CENTER)
	name_label.set_text(str(entry.get("name", "")))
	name_label.custom_minimum_size = Vector2(0.0, 20.0)
	box.add_child(name_label)
	card.name_label = name_label

	if card.locked:
		icon_panel.modulate.a = 0.35
		if not card.status_text.is_empty():
			var status_label: Label = _make_label(card.status_text, 12, COLOR_DIM)
			status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			box.add_child(status_label)
		var locked_price_row: HBoxContainer = HBoxContainer.new()
		locked_price_row.alignment = BoxContainer.ALIGNMENT_CENTER
		locked_price_row.add_theme_constant_override("separation", 4)
		locked_price_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(locked_price_row)
		locked_price_row.add_child(_make_icon(TEX_MONEY, 18.0))
		card.price_label = _make_label(str(card.cost), 16, COLOR_DIM)
		locked_price_row.add_child(card.price_label)
		var lock: TextureRect = _make_icon(TEX_LOCK, 22.0)
		lock.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		lock.offset_left = -30.0
		lock.offset_top = 8.0
		lock.offset_right = -8.0
		lock.offset_bottom = 30.0
		card.add_child(lock)
	else:
		var price_row: HBoxContainer = HBoxContainer.new()
		price_row.alignment = BoxContainer.ALIGNMENT_CENTER
		price_row.add_theme_constant_override("separation", 4)
		price_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(price_row)
		price_row.add_child(_make_icon(TEX_MONEY, 18.0))
		card.price_label = _make_label(str(card.cost), 16, COLOR_COPPER)
		price_row.add_child(card.price_label)
		card.shortage_label = _make_label(" ", 13, COLOR_SHORT)
		card.shortage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(card.shortage_label)
	card.toggled.connect(_on_card_toggled.bind(card.building_id))
	return card


func _select_default() -> void:
	# Первая доступная и по деньгам, иначе первая открытая; закрытые не выбираются.
	var pick: int = -1
	for entry: Dictionary in _entries:
		var card: BuildCard = _cards.get(int(entry.get("id", -1))) as BuildCard
		if card == null or card.locked:
			continue
		if pick < 0:
			pick = card.building_id
		if card.cost <= _money:
			pick = card.building_id
			break
	if pick >= 0:
		(_cards[pick] as BuildCard).set_pressed_no_signal(true)
		_set_selected(pick)


## Короткое касание списка карточек: выбрать карточку под пальцем (протяжку обрабатывает UiTouchScroll).
## Повторное нажатие на выбранную карточку закрывает подсказку требований.
func _on_cards_tapped(global_point: Vector2) -> void:
	for entry: Dictionary in _entries:
		var card: BuildCard = _cards.get(int(entry.get("id", -1))) as BuildCard
		if card == null:
			continue
		if not card.get_global_rect().has_point(global_point):
			continue
		if card.building_id == selected_id:
			card.set_pressed_no_signal(true)
			if _hint_visible:
				_hide_hint()
			elif card.locked and not card.requirements.is_empty():
				_show_hint(card)
			return
		card.button_pressed = true
		return


## Прокрутить к карточке, выбранной по умолчанию.
func _scroll_to_selected() -> void:
	if _cards_scroll == null or not is_instance_valid(_cards_scroll):
		return
	var card: BuildCard = _cards.get(selected_id) as BuildCard
	if card != null:
		_cards_scroll.ensure_control_visible(card)


func _on_card_toggled(pressed: bool, building_id: int) -> void:
	# Снятие с прошлой карточки делает ButtonGroup: обратно её не нажимаем, иначе подсветка залипает.
	if pressed:
		_set_selected(building_id)


func _set_selected(building_id: int) -> void:
	selected_id = building_id
	selected_level = 1
	if _stat_tooltip != null:
		_stat_tooltip.hide_tooltip()
	var selected_card: BuildCard = _cards.get(building_id) as BuildCard
	_rebuild_level_row(selected_card)
	for card_value: Variant in _cards.values():
		var card: BuildCard = card_value as BuildCard
		if card.name_label != null:
			card.name_label.set_selected_state(card.building_id == building_id)
	var stats: Dictionary = {}
	for entry: Dictionary in _entries:
		if int(entry.get("id", -1)) == building_id:
			stats = entry.get("stats", {}) as Dictionary
	for key: String in STAT_KEYS:
		(_stat_boxes[key] as Control).visible = stats.has(key)
		if stats.has(key):
			(_stat_labels[key] as Label).text = "%.0f" % float(stats[key])
	_refresh_money_state()
	if selected_card != null and selected_card.locked and not selected_card.requirements.is_empty():
		_show_hint(selected_card)
	else:
		_hide_hint()
	building_chosen.emit(building_id)


## Кнопки «УР. N» под карточками: только доступные уровни, выбранная оранжевая как выбранная карточка.
func _rebuild_level_row(card: BuildCard) -> void:
	for child: Node in _level_row.get_children():
		_level_row.remove_child(child)
		child.queue_free()
	_level_buttons.clear()
	var max_level: int = card.unlocked_level if card != null else 1
	_level_row.visible = card != null and not card.locked and max_level >= 2
	if not _level_row.visible:
		if visible:
			call_deferred("_fit_frame")
		return
	selected_level = clampi(selected_level, 1, max_level)
	for level: int in range(1, max_level + 1):
		var button: Button = Button.new()
		button.text = "УР. %d" % level
		button.focus_mode = Control.FOCUS_NONE
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(88.0, 42.0)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 16)
		button.pressed.connect(_on_level_button_pressed.bind(level))
		_level_row.add_child(button)
		_level_buttons.append(button)
	_update_level_buttons()
	if visible:
		call_deferred("_fit_frame")


func _on_level_button_pressed(level: int) -> void:
	selected_level = level
	_update_level_buttons()
	_refresh_money_state()


func _update_level_buttons() -> void:
	for index: int in _level_buttons.size():
		var button: Button = _level_buttons[index]
		var level: int = index + 1
		button.button_pressed = level == selected_level
		button.theme_type_variation = &"PrimaryButton" if level == selected_level else &"SecondaryButton"


## Цена карточки с учётом выбранного уровня (для выбранной карточки) или базовая.
func _card_cost(card: BuildCard) -> int:
	if card != null and card.building_id == selected_id and selected_level >= 2 and selected_level <= card.level_costs.size():
		return int(card.level_costs[selected_level - 1])
	return card.cost if card != null else 0


## Деньги и их нехватка: плашка денег, цены карточек, подписи «не хватает N», цена выбранной постройки.
func _refresh_money_state() -> void:
	if _money_label == null:
		return
	_money_label.text = str(_money)
	for card_value: Variant in _cards.values():
		var card: BuildCard = card_value as BuildCard
		if card.locked:
			continue
		var shown_cost: int = _card_cost(card)
		card.price_label.text = str(shown_cost)
		var shortage: int = shown_cost - _money
		var poor: bool = shortage > 0
		card.price_label.add_theme_color_override("font_color", COLOR_RED if poor else COLOR_COPPER)
		card.shortage_label.text = "не хватает %d" % shortage if poor else " "
		var selected: bool = card.building_id == selected_id
		if poor:
			card.modulate = Color(0.9, 0.86, 0.84, 1.0) if selected else Color(0.78, 0.7, 0.66, 1.0)
		else:
			card.modulate = Color.WHITE
	var selected_card: BuildCard = _cards.get(selected_id) as BuildCard
	if selected_card != null:
		var selected_cost: int = _card_cost(selected_card)
		_cost_label.text = str(selected_cost)
		_cost_label.add_theme_color_override("font_color", COLOR_RED if selected_cost > _money else COLOR_COPPER)
	_confirm_button.disabled = selected_card == null or selected_card.locked


func _on_confirm_pressed() -> void:
	var card: BuildCard = _cards.get(selected_id) as BuildCard
	if card == null or card.locked:
		return
	if _card_cost(card) > _money:
		insufficient_funds.emit()
		_shake(_money_plate)
		_shake(_cost_row)
		return
	confirmed.emit(selected_id)


## Тряска узла (поворот на пару градусов): работает и внутри контейнеров, которые сами ставят позицию.
func _shake(node: Control) -> void:
	node.pivot_offset = node.size * 0.5
	var shake: Tween = create_tween()
	for angle: float in [-2.5, 2.5, -2.0, 2.0, -1.0, 0.0]:
		shake.tween_property(node, "rotation_degrees", angle, 0.06)


func _on_dim_input(event: InputEvent) -> void:
	if not _is_tap(event):
		return
	if _stat_tooltip != null and _stat_tooltip.is_showing():
		_stat_tooltip.hide_tooltip()
		return
	if _hint_visible:
		_hide_hint()
		return
	close_animated()


func _on_frame_input(event: InputEvent) -> void:
	if not _is_tap(event):
		return
	var local_point: Vector2 = _event_position(event)
	if _stat_tooltip != null and _stat_tooltip.is_showing():
		if not _stat_tooltip.get_rect().has_point(local_point):
			_stat_tooltip.hide_tooltip()
		return
	if not _hint_visible:
		return
	if _hint_panel.get_rect().has_point(local_point):
		return
	_hide_hint()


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


## Подсказка требований: заголовок и по строке на каждую пару [id, уровень].
## Невыполненные красные, выполненные приглушены. Никаких значков и эмодзи.
func _show_hint(card: BuildCard) -> void:
	if _stat_tooltip != null:
		_stat_tooltip.hide_tooltip()
	for child: Node in _hint_box.get_children():
		_hint_box.remove_child(child)
		child.queue_free()
	var title: Label = _make_label("Требуется:", 14, COLOR_SAND)
	_hint_box.add_child(title)
	for requirement: Variant in card.requirements:
		var data: Dictionary = requirement as Dictionary
		var met: bool = bool(data.get("met", false))
		var line: Label = _make_label("%s ур.%d" % [str(data.get("name", "")), int(data.get("level", 1))], 14, COLOR_DIM if met else COLOR_RED)
		_hint_box.add_child(line)
	_hint_panel.visible = true
	_hint_panel.reset_size()
	var card_rect: Rect2 = card.get_global_rect()
	var frame_rect: Rect2 = _frame.get_global_rect()
	var local_position: Vector2 = card_rect.position - frame_rect.position
	var hint_size: Vector2 = _hint_panel.size
	var x: float = local_position.x + (card_rect.size.x - hint_size.x) * 0.5
	x = clampf(x, 8.0, maxf(8.0, _frame.size.x - hint_size.x - 8.0))
	var y: float = local_position.y + card_rect.size.y + 6.0
	if y + hint_size.y > _frame.size.y - 8.0:
		y = local_position.y - hint_size.y - 6.0
	y = clampf(y, 8.0, maxf(8.0, _frame.size.y - hint_size.y - 8.0))
	_hint_panel.position = Vector2(x, y)
	_hint_visible = true


func _hide_hint() -> void:
	_hint_visible = false
	if _hint_panel != null:
		_hint_panel.visible = false


## Закрыть с анимацией 0.14 с и сообщить об отмене.
func close_animated() -> void:
	if _closing or not visible:
		return
	_closing = true
	_hide_hint()
	if _stat_tooltip != null:
		_stat_tooltip.hide_tooltip()
	_kill_tween()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_frame, "modulate:a", 0.0, ANIM_OUT)
	_tween.tween_property(_frame, "position:y", _frame_base.y + SLIDE_PX * 0.6, ANIM_OUT)
	_tween.tween_property(_dim, "modulate:a", 0.0, ANIM_OUT)
	_tween.chain().tween_callback(_finish_close)


func _finish_close() -> void:
	_closing = false
	cancelled.emit()


func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null


func _on_visibility_changed() -> void:
	if not visible:
		if _stat_tooltip != null:
			_stat_tooltip.hide_tooltip()
		return
	if _frame == null:
		return
	_closing = false
	_fit_frame()
	_kill_tween()
	_frame.modulate.a = 0.0
	_frame.position = _frame_base + Vector2(0.0, SLIDE_PX)
	_dim.modulate.a = 0.0
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_frame, "modulate:a", 1.0, ANIM_IN)
	_tween.tween_property(_frame, "position:y", _frame_base.y, ANIM_IN).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_dim, "modulate:a", 1.0, ANIM_IN)


func _fit_frame() -> void:
	if _frame == null or _vbox == null:
		return
	_frame.size = Vector2(PANEL_WIDTH, PAD_TOP + _vbox.get_combined_minimum_size().y + PAD_BOTTOM)
	_center_frame()


func _center_frame() -> void:
	if _frame == null:
		return
	var screen: Vector2 = get_viewport_rect().size
	var origin: Vector2 = get_global_transform_with_canvas().origin
	_dim.position = -origin
	_dim.size = screen
	var margin: float = 8.0
	_frame_base = (((screen - _frame.size) * 0.5) - origin).round()
	var min_pos: Vector2 = Vector2(margin, margin) - origin
	var max_pos: Vector2 = screen - _frame.size - Vector2(margin, margin) - origin
	_frame_base = Vector2(
		clampf(_frame_base.x, min_pos.x, maxf(max_pos.x, min_pos.x)),
		clampf(_frame_base.y, min_pos.y, maxf(max_pos.y, min_pos.y))
	)
	if _tween == null or not _tween.is_running():
		_frame.position = _frame_base
