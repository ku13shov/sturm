class_name EndScreen
extends Control
## Экран итогов забега: одинаково показывается и при победе, и при поражении.
## Сам ничего не считает — получает готовые пары «название / значение» от игры.
## Интерфейс собирается кодом из темы кита (013), как окна палитры и настроек.

signal restart_requested
signal menu_requested

const UI_THEME: Theme = preload("res://assets/ui/ui_kit_theme.tres")

const PANEL_WIDTH: float = 408.0
const PAD_TOP: float = 56.0
const PAD_SIDE: float = 28.0
const PAD_BOTTOM: float = 40.0
const MARGIN: float = 8.0
const ANIM_IN: float = 0.2
const SLIDE_PX: float = 14.0

const COLOR_SAND: Color = Color(0.9608, 0.851, 0.6902, 1.0)
const COLOR_DIM: Color = Color(0.6902, 0.5647, 0.4392, 1.0)
const COLOR_COPPER: Color = Color(0.9098, 0.5725, 0.2275, 1.0)
const COLOR_GREEN: Color = Color(0.498, 0.827, 0.353, 1.0)
const COLOR_RED: Color = Color(1.0, 0.353, 0.235, 1.0)
const KEY_CAPTIONS: Array[String] = ["Очки", "Звание"]

var _dim: ColorRect
var _frame: Panel
var _vbox: VBoxContainer
var _title: Label
var _subtitle: Label
var _rows_box: VBoxContainer
var _restart_button: Button
var _menu_button: Button
var _frame_base: Vector2 = Vector2.ZERO
var _slide_offset: float = 0.0
var _tween: Tween


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	theme = UI_THEME
	_build_ui()
	visibility_changed.connect(_on_visibility_changed)
	resized.connect(_center_frame)
	get_viewport().size_changed.connect(_center_frame)


func _unhandled_input(event: InputEvent) -> void:
	# Esc перезапускает забег, как раньше на экране поражения.
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		restart_requested.emit()


func _build_ui() -> void:
	_dim = ColorRect.new()
	_dim.name = "Dim"
	_dim.color = Color(0.0, 0.0, 0.0, 0.65)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dim)

	_frame = Panel.new()
	_frame.name = "Frame"
	_frame.theme_type_variation = &"PanelFrame"
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	_frame.size = Vector2(PANEL_WIDTH, 460.0)
	add_child(_frame)

	_title = _make_label("ПОБЕДА", 17, COLOR_SAND)
	_title.name = "Title"
	_title.position = Vector2.ZERO
	_title.size = Vector2(PANEL_WIDTH, 36.0)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_frame.add_child(_title)

	_vbox = VBoxContainer.new()
	_vbox.name = "Content"
	_vbox.position = Vector2(PAD_SIDE, PAD_TOP)
	_vbox.size = Vector2(PANEL_WIDTH - PAD_SIDE * 2.0, 10.0)
	_vbox.add_theme_constant_override("separation", 10)
	_frame.add_child(_vbox)
	_vbox.minimum_size_changed.connect(_fit_frame)

	_subtitle = _make_label("Все атаки отражены", 14, COLOR_DIM)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_vbox.add_child(_subtitle)

	_vbox.add_child(_make_divider())

	var stats_plate: PanelContainer = PanelContainer.new()
	stats_plate.theme_type_variation = &"InfoPlate"
	_vbox.add_child(stats_plate)
	_rows_box = VBoxContainer.new()
	_rows_box.add_theme_constant_override("separation", 5)
	stats_plate.add_child(_rows_box)

	_restart_button = Button.new()
	_restart_button.theme_type_variation = &"PrimaryButton"
	_restart_button.text = "ИГРАТЬ СНОВА"
	_restart_button.custom_minimum_size = Vector2(0.0, 58.0)
	_restart_button.pressed.connect(func() -> void: restart_requested.emit())
	_vbox.add_child(_restart_button)

	_menu_button = Button.new()
	_menu_button.theme_type_variation = &"SecondaryButton"
	_menu_button.text = "В ГЛАВНОЕ МЕНЮ"
	_menu_button.custom_minimum_size = Vector2(0.0, 52.0)
	_menu_button.pressed.connect(func() -> void: menu_requested.emit())
	_vbox.add_child(_menu_button)


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


## Тонкая линия-разделитель в цветах кита.
func _make_divider() -> ColorRect:
	var divider: ColorRect = ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 1.0)
	divider.color = Color(COLOR_COPPER.r, COLOR_COPPER.g, COLOR_COPPER.b, 0.35)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return divider


## stats — массив пар ["Название", "Значение"] в порядке показа.
func show_result(victory: bool, stats: Array) -> void:
	_title.text = "ПОБЕДА" if victory else "ПОРАЖЕНИЕ"
	_title.add_theme_color_override("font_color", COLOR_GREEN if victory else COLOR_RED)
	_subtitle.text = "Все атаки отражены" if victory else "Центральная база уничтожена"
	_rebuild_rows(stats)
	var was_visible: bool = visible
	visible = true
	if was_visible:
		_play_intro()
	_restart_button.grab_focus()
	call_deferred("_fit_frame")


func _rebuild_rows(stats: Array) -> void:
	for child: Node in _rows_box.get_children():
		_rows_box.remove_child(child)
		child.queue_free()
	var first: bool = true
	for entry: Variant in stats:
		var pair: Array = entry as Array
		if pair.size() < 2:
			continue
		if not first:
			_rows_box.add_child(_make_divider())
		_add_row(str(pair[0]), str(pair[1]))
		first = false


func _add_row(caption: String, value: String) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rows_box.add_child(row)
	var caption_label: Label = _make_label(caption, 16, COLOR_DIM)
	caption_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(caption_label)
	var value_color: Color = COLOR_COPPER if caption in KEY_CAPTIONS else COLOR_SAND
	var value_label: Label = _make_label(value, 16, value_color)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value_label)


func _on_visibility_changed() -> void:
	if not visible:
		return
	_play_intro()


## Появление как у палитры: затухание и сдвиг на 14 px вверх за 0.2 с.
func _play_intro() -> void:
	if _frame == null:
		return
	_kill_tween()
	_slide_offset = SLIDE_PX
	_fit_frame()
	_frame.modulate.a = 0.0
	_dim.modulate.a = 0.0
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_frame, "modulate:a", 1.0, ANIM_IN)
	_tween.tween_method(_set_slide_offset, SLIDE_PX, 0.0, ANIM_IN).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_dim, "modulate:a", 1.0, ANIM_IN)


## Сдвиг появления отсчитывается от текущей базовой позиции, чтобы окно оставалось
## по центру, даже если размер экрана меняется в первые кадры.
func _set_slide_offset(offset: float) -> void:
	_slide_offset = offset
	if _frame != null:
		_frame.position = _frame_base + Vector2(0.0, offset)


func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null


func _fit_frame() -> void:
	if _frame == null or _vbox == null:
		return
	var screen: Vector2 = get_viewport_rect().size
	var insets: Vector4 = UiSafeArea.insets(get_viewport())
	var avail_width: float = maxf(screen.x - insets.x - insets.z - MARGIN * 2.0, 220.0)
	var width: float = minf(PANEL_WIDTH, avail_width)
	_frame.size = Vector2(width, PAD_TOP + _vbox.get_combined_minimum_size().y + PAD_BOTTOM)
	_title.size = Vector2(width, 36.0)
	_vbox.size = Vector2(width - PAD_SIDE * 2.0, _vbox.size.y)
	_center_frame()


func _center_frame() -> void:
	if _frame == null:
		return
	var screen: Vector2 = get_viewport_rect().size
	var insets: Vector4 = UiSafeArea.insets(get_viewport())
	var origin: Vector2 = get_global_transform_with_canvas().origin
	_dim.position = -origin
	_dim.size = screen
	var min_pos: Vector2 = Vector2(insets.x, insets.y) + Vector2(MARGIN, MARGIN) - origin
	var max_pos: Vector2 = screen - _frame.size - Vector2(insets.z, insets.w) - Vector2(MARGIN, MARGIN) - origin
	var centered: Vector2 = ((screen - _frame.size) * 0.5) - origin
	_frame_base = Vector2(
		clampf(centered.x, min_pos.x, maxf(max_pos.x, min_pos.x)),
		clampf(centered.y, min_pos.y, maxf(max_pos.y, min_pos.y))
	).round()
	_frame.position = _frame_base + Vector2(0.0, _slide_offset)
