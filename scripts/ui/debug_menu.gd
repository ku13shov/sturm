class_name DebugMenu
extends PanelContainer
## Дебаг-меню на вкладках (021): тёмный металл с медью, непрозрачное, содержимое в прокручиваемых списках.
## Только интерфейс: состояние и игровая логика остаются в graybox_vertical_slice.gd.

const PANEL_WIDTH: float = 300.0
const PAD: float = 6.0
const SEP: float = 3.0
const ROW_HEIGHT: float = 24.0
const TAB_HEIGHT: float = 22.0
const HEADER_HEIGHT: float = 24.0
const FONT_ROW: int = 12
const FONT_TAB: int = 11
const FONT_TITLE: int = 13
const FONT_SMALL: int = 11
const FONT_TINY: int = 10
const TOP_LIMIT: float = 40.0
const COLOR_BG: Color = Color(0.09, 0.07, 0.06, 1.0)
const COLOR_BORDER: Color = Color(0.72, 0.45, 0.20, 1.0)
const COLOR_BUTTON: Color = Color(0.17, 0.13, 0.11, 1.0)
const COLOR_BUTTON_HOVER: Color = Color(0.22, 0.18, 0.16, 1.0)
const COLOR_BUTTON_PRESSED: Color = Color(0.12, 0.09, 0.08, 1.0)
const COLOR_BUTTON_BORDER: Color = Color(0.45, 0.28, 0.14, 1.0)
const COLOR_TEXT: Color = Color(0.93, 0.88, 0.80, 1.0)
const COLOR_ACCENT: Color = Color(0.95, 0.70, 0.30, 1.0)
const COLOR_TAB_ACTIVE: Color = Color(0.55, 0.33, 0.15, 1.0)
const COLOR_DIM: Color = Color(0.75, 0.68, 0.58, 1.0)
const COLOR_ON: Color = Color(0.30, 0.85, 0.40, 1.0)
const COLOR_OFF: Color = Color(0.35, 0.35, 0.35, 1.0)

class DebugToggleRow extends Button:
	var is_on: bool = false
	var state_label: Label
	var indicator: ColorRect

	func set_value(v: bool) -> void:
		is_on = v
		if is_instance_valid(indicator):
			indicator.color = Color(0.30, 0.85, 0.40, 1.0) if v else Color(0.35, 0.35, 0.35, 1.0)
		if is_instance_valid(state_label):
			state_label.text = "ВКЛ" if v else "ВЫКЛ"

class DebugCycleRow extends Button:
	var value_label: Label
	var values: Array[String] = []
	var index: int = 0

	func set_index(i: int) -> void:
		if values.is_empty():
			index = 0
			if is_instance_valid(value_label):
				value_label.text = ""
			return
		index = clampi(i, 0, values.size() - 1)
		if is_instance_valid(value_label):
			value_label.text = values[index]

var tabs: Array[VBoxContainer] = []
var shield_sliders: Array[HSlider] = []
var bug_shot_sliders: Array[HSlider] = []
var active_tab: int = -1
## Нижняя граница панели (обычно debug_button.position.y - 10).
var bottom_y: float = 660.0

var _tab_scrolls: Array[ScrollContainer] = []
var _tab_buttons: Array[Button] = []
var _root: VBoxContainer
var _close_button: Button

var _panel_style: StyleBoxFlat
var _button_normal: StyleBoxFlat
var _button_hover: StyleBoxFlat
var _button_pressed: StyleBoxFlat
var _button_disabled: StyleBoxFlat
var _tab_normal: StyleBoxFlat
var _tab_hover: StyleBoxFlat
var _tab_pressed: StyleBoxFlat
var _tab_active: StyleBoxFlat
var _tab_active_hover: StyleBoxFlat

func _init() -> void:
	name = "DebugMenu"
	z_index = 2700
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(PANEL_WIDTH, 0.0)
	_build_styles()
	add_theme_stylebox_override("panel", _panel_style)
	_build_root()

func _build_styles() -> void:
	_panel_style = _make_style(COLOR_BG, COLOR_BORDER, 2, 3)
	_panel_style.set_content_margin_all(PAD)
	_button_normal = _make_style(COLOR_BUTTON, COLOR_BUTTON_BORDER, 1, 2)
	_button_hover = _make_style(COLOR_BUTTON_HOVER, COLOR_BUTTON_BORDER, 1, 2)
	_button_pressed = _make_style(COLOR_BUTTON_PRESSED, COLOR_BUTTON_BORDER, 1, 2)
	_button_disabled = _make_style(Color(0.13, 0.11, 0.10, 1.0), Color(0.30, 0.24, 0.18, 1.0), 1, 2)
	_tab_normal = _button_normal
	_tab_hover = _button_hover
	_tab_pressed = _button_pressed
	_tab_active = _make_style(COLOR_TAB_ACTIVE, COLOR_BORDER, 1, 2)
	_tab_active_hover = _make_style(Color(0.60, 0.37, 0.17, 1.0), COLOR_BORDER, 1, 2)

func _make_style(bg: Color, border: Color, border_w: int, radius: int) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_w)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 2.0
	style.content_margin_bottom = 2.0
	return style

func _build_root() -> void:
	_root = VBoxContainer.new()
	_root.name = "Root"
	_root.add_theme_constant_override("separation", int(SEP))
	_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_root)

	var header: HBoxContainer = HBoxContainer.new()
	header.name = "Header"
	header.add_theme_constant_override("separation", int(SEP))
	header.custom_minimum_size = Vector2(0.0, HEADER_HEIGHT)
	_root.add_child(header)

	var title: Label = Label.new()
	title.text = "ДЕБАГ"
	title.add_theme_font_size_override("font_size", FONT_TITLE)
	title.add_theme_color_override("font_color", COLOR_TEXT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(title)

	_close_button = Button.new()
	_close_button.name = "CloseButton"
	_close_button.text = "×"
	_close_button.tooltip_text = "Закрыть"
	_close_button.focus_mode = Control.FOCUS_NONE
	_close_button.custom_minimum_size = Vector2(24.0, HEADER_HEIGHT)
	_close_button.add_theme_font_size_override("font_size", FONT_TITLE)
	_apply_button_styles(_close_button)
	header.add_child(_close_button)

func _apply_button_styles(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _button_normal)
	button.add_theme_stylebox_override("hover", _button_hover)
	button.add_theme_stylebox_override("pressed", _button_pressed)
	button.add_theme_stylebox_override("disabled", _button_disabled)
	button.add_theme_stylebox_override("focus", _button_normal)
	button.add_theme_color_override("font_color", COLOR_TEXT)
	button.add_theme_color_override("font_hover_color", COLOR_TEXT)
	button.add_theme_color_override("font_pressed_color", COLOR_TEXT)
	button.add_theme_color_override("font_disabled_color", COLOR_DIM)

func _prepare_button(button: Button, font_size: int, height: float) -> void:
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(0.0, height)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.clip_text = true
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", font_size)
	_apply_button_styles(button)

func add_tab(title: String) -> VBoxContainer:
	var index: int = tabs.size()
	var tab_button: Button = Button.new()
	tab_button.name = "Tab%d" % index
	tab_button.text = title
	tab_button.focus_mode = Control.FOCUS_NONE
	tab_button.custom_minimum_size = Vector2(0.0, TAB_HEIGHT)
	tab_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_button.clip_text = true
	tab_button.add_theme_font_size_override("font_size", FONT_TAB)
	tab_button.add_theme_color_override("font_color", COLOR_TEXT)
	tab_button.add_theme_color_override("font_hover_color", COLOR_TEXT)
	tab_button.add_theme_color_override("font_pressed_color", COLOR_TEXT)
	tab_button.pressed.connect(_on_tab_pressed.bind(index))

	var tabs_row: HBoxContainer = _get_tabs_row()
	tabs_row.add_child(tab_button)
	_tab_buttons.append(tab_button)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.name = "Scroll%d" % index
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.scroll_deadzone = 10
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	scroll.visible = false
	_root.add_child(scroll)
	UiScrollStyle.apply(scroll.get_v_scroll_bar())
	_tab_scrolls.append(scroll)

	var tab: VBoxContainer = VBoxContainer.new()
	tab.name = "TabContent%d" % index
	tab.add_theme_constant_override("separation", int(SEP))
	tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll.add_child(tab)
	tabs.append(tab)

	if active_tab < 0:
		select_tab(0)
	else:
		_update_tab_visibility()
		refresh_layout()
	return tab

func _get_tabs_row() -> HBoxContainer:
	var row: HBoxContainer = _root.get_node_or_null("Tabs") as HBoxContainer
	if row != null:
		return row
	row = HBoxContainer.new()
	row.name = "Tabs"
	row.add_theme_constant_override("separation", int(SEP))
	row.custom_minimum_size = Vector2(0.0, TAB_HEIGHT)
	_root.add_child(row)
	_root.move_child(row, 1)
	return row

func _on_tab_pressed(index: int) -> void:
	select_tab(index)

func select_tab(index: int) -> void:
	if index < 0 or index >= tabs.size():
		return
	active_tab = index
	_update_tab_visibility()
	refresh_layout()

func _update_tab_visibility() -> void:
	for i: int in tabs.size():
		var active: bool = i == active_tab
		if i < _tab_scrolls.size():
			_tab_scrolls[i].visible = active
		if i < _tab_buttons.size():
			var button: Button = _tab_buttons[i]
			if active:
				button.add_theme_stylebox_override("normal", _tab_active)
				button.add_theme_stylebox_override("hover", _tab_active_hover)
				button.add_theme_stylebox_override("pressed", _tab_active)
			else:
				button.add_theme_stylebox_override("normal", _tab_normal)
				button.add_theme_stylebox_override("hover", _tab_hover)
				button.add_theme_stylebox_override("pressed", _tab_pressed)

func _content_height(tab: VBoxContainer) -> float:
	var total: float = 0.0
	var count: int = 0
	for child: Node in tab.get_children():
		if child is Control and (child as Control).visible:
			total += (child as Control).get_combined_minimum_size().y
			count += 1
	if count > 1:
		total += SEP * float(count - 1)
	return total

## Пересчитывает высоту по активной вкладке и прижимает низ панели к bottom_y, не поднимая верх выше 40.
func refresh_layout() -> void:
	if active_tab < 0 or active_tab >= tabs.size() or active_tab >= _tab_scrolls.size():
		return
	var chrome: float = PAD * 2.0 + HEADER_HEIGHT + TAB_HEIGHT + SEP * 2.0
	var max_height: float = maxf(bottom_y - TOP_LIMIT, chrome)
	var available_content: float = maxf(max_height - chrome, 0.0)
	var content: float = _content_height(tabs[active_tab])
	var scroll_height: float = minf(content, available_content)
	var scroll: ScrollContainer = _tab_scrolls[active_tab]
	scroll.custom_minimum_size = Vector2(0.0, scroll_height)
	size = Vector2(PANEL_WIDTH, chrome + scroll_height)
	position = Vector2(8.0, maxf(bottom_y - size.y, TOP_LIMIT))

func add_button(tab: VBoxContainer, text: String, callable: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	_prepare_button(button, FONT_ROW, ROW_HEIGHT)
	button.set_meta("base_text", text)
	if callable.is_valid():
		button.pressed.connect(callable)
	tab.add_child(button)
	refresh_layout()
	return button

func add_toggle(tab: VBoxContainer, text: String, initial: bool, callable: Callable) -> DebugToggleRow:
	var row: DebugToggleRow = DebugToggleRow.new()
	row.text = text
	_prepare_button(row, FONT_ROW, ROW_HEIGHT)
	if callable.is_valid():
		row.pressed.connect(callable)

	var state_label: Label = Label.new()
	state_label.name = "StateLabel"
	state_label.text = "ВКЛ" if initial else "ВЫКЛ"
	state_label.add_theme_font_size_override("font_size", FONT_TINY)
	state_label.add_theme_color_override("font_color", COLOR_DIM)
	state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	state_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	state_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(state_label)
	state_label.anchor_left = 1.0
	state_label.anchor_right = 1.0
	state_label.anchor_top = 0.0
	state_label.anchor_bottom = 1.0
	state_label.offset_left = -54.0
	state_label.offset_right = -24.0
	state_label.offset_top = 0.0
	state_label.offset_bottom = 0.0
	row.state_label = state_label

	var indicator: ColorRect = ColorRect.new()
	indicator.name = "Indicator"
	indicator.color = COLOR_ON if initial else COLOR_OFF
	indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(indicator)
	indicator.anchor_left = 1.0
	indicator.anchor_right = 1.0
	indicator.anchor_top = 0.5
	indicator.anchor_bottom = 0.5
	indicator.offset_left = -18.0
	indicator.offset_right = -8.0
	indicator.offset_top = -5.0
	indicator.offset_bottom = 5.0
	row.indicator = indicator

	row.set_value(initial)
	tab.add_child(row)
	refresh_layout()
	return row

func add_cycle(tab: VBoxContainer, text: String, values: Array[String], initial_index: int, callable: Callable) -> DebugCycleRow:
	var row: DebugCycleRow = DebugCycleRow.new()
	row.values = values.duplicate()
	row.text = text
	_prepare_button(row, FONT_ROW, ROW_HEIGHT)
	if callable.is_valid():
		row.pressed.connect(callable)

	var value_label: Label = Label.new()
	value_label.name = "ValueLabel"
	value_label.add_theme_font_size_override("font_size", FONT_ROW)
	value_label.add_theme_color_override("font_color", COLOR_ACCENT)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	value_label.clip_text = true
	row.add_child(value_label)
	value_label.anchor_left = 1.0
	value_label.anchor_right = 1.0
	value_label.anchor_top = 0.0
	value_label.anchor_bottom = 1.0
	value_label.offset_left = -120.0
	value_label.offset_right = -8.0
	value_label.offset_top = 0.0
	value_label.offset_bottom = 0.0
	row.value_label = value_label
	row.set_index(initial_index)

	tab.add_child(row)
	refresh_layout()
	return row

func add_slider_row(tab: VBoxContainer, text: String, min_v: float, max_v: float, step: float, value: float, decimals: int, callable: Callable) -> HSlider:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "SliderRow"
	row.add_theme_constant_override("separation", 4)
	row.custom_minimum_size = Vector2(0.0, 22.0)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var name_label: Label = Label.new()
	name_label.text = text
	name_label.custom_minimum_size = Vector2(100.0, 22.0)
	name_label.add_theme_font_size_override("font_size", FONT_SMALL)
	name_label.add_theme_color_override("font_color", COLOR_TEXT)
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.clip_text = true
	row.add_child(name_label)

	var slider: HSlider = HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step
	slider.value = value
	slider.custom_minimum_size = Vector2(0.0, 18.0)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.focus_mode = Control.FOCUS_NONE
	row.add_child(slider)

	var value_label: Label = Label.new()
	value_label.text = _format_value(slider.value, decimals)
	value_label.custom_minimum_size = Vector2(40.0, 22.0)
	value_label.add_theme_font_size_override("font_size", FONT_SMALL)
	value_label.add_theme_color_override("font_color", COLOR_ACCENT)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(value_label)

	slider.set_meta("value_label", value_label)
	slider.set_meta("decimals", decimals)
	slider.value_changed.connect(_on_slider_value_changed.bind(value_label, decimals))
	if callable.is_valid():
		slider.value_changed.connect(callable)

	tab.add_child(row)
	refresh_layout()
	return slider

func _on_slider_value_changed(value: float, value_label: Label, decimals: int) -> void:
	if is_instance_valid(value_label):
		value_label.text = _format_value(value, decimals)

func _format_value(value: float, decimals: int) -> String:
	if decimals <= 0:
		return "%.0f" % value
	return ("%." + str(decimals) + "f") % value

## Программная установка значения слайдера без сигналов, с обновлением подписи справа.
func set_slider_value(slider: HSlider, value: float) -> void:
	if not is_instance_valid(slider):
		return
	slider.set_value_no_signal(value)
	var value_label: Label = slider.get_meta("value_label") as Label
	if is_instance_valid(value_label):
		value_label.text = _format_value(slider.value, int(slider.get_meta("decimals", 0)))

func add_header(tab: VBoxContainer, text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.custom_minimum_size = Vector2(0.0, 18.0)
	label.add_theme_font_size_override("font_size", FONT_SMALL)
	label.add_theme_color_override("font_color", COLOR_ACCENT)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	tab.add_child(label)
	refresh_layout()
	return label

func add_info_label(tab: VBoxContainer) -> Label:
	var label: Label = Label.new()
	label.name = "InfoLabel"
	label.text = ""
	label.custom_minimum_size = Vector2(0.0, 18.0)
	label.add_theme_font_size_override("font_size", FONT_SMALL)
	label.add_theme_color_override("font_color", COLOR_TEXT)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	tab.add_child(label)
	refresh_layout()
	return label
