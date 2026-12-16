class_name ResearchPopup
extends Control
## Меню исследований (018): 4 ветки по 3 уровня. Стиль кита: затемнение, рамка PanelFrame,
## строки InfoPlate, кнопки Primary/Secondary/Danger, полоса прогресса UiBar. Данные приходят через open()/refresh().

signal branch_pressed(branch: String)
signal close_requested

const UI_THEME: Theme = preload("res://assets/ui/ui_kit_theme.tres")
const MARQUEE_LABEL: Script = preload("res://scripts/ui/marquee_label.gd")
const ICON_DIR := "res://assets/sprites/ui/research/research_%s.png"
const PANEL_WIDTH: float = 408.0
const PAD_TOP: float = 56.0
const PAD_SIDE: float = 24.0
const PAD_BOTTOM: float = 28.0
const ICON_SIZE: float = 48.0
const ROW_BUTTON_WIDTH: float = 116.0
const ANIM_IN: float = 0.2
const ANIM_OUT: float = 0.14
const SLIDE_PX: float = 14.0

const COLOR_SAND: Color = Color(0.9608, 0.851, 0.6902, 1.0)
const COLOR_DIM: Color = Color(0.6902, 0.5647, 0.4392, 1.0)
const COLOR_COPPER: Color = Color(0.9098, 0.5725, 0.2275, 1.0)
const COLOR_LOCKED: Color = Color(0.65, 0.6, 0.56, 1.0)

var is_open: bool = false

var _closing: bool = false
var _dim: ColorRect
var _frame: Panel
var _vbox: VBoxContainer
var _rows_box: VBoxContainer
var _status: Label
var _rows: Dictionary = {}
var _reason_branch: String = ""
var _selected_branch: String = ""
var _frame_base: Vector2 = Vector2.ZERO
var _tween: Tween


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _ready() -> void:
	theme = UI_THEME
	_build_ui()
	resized.connect(_center_frame)
	get_viewport().size_changed.connect(_on_viewport_resized)


## entries: [{id, name, info, meta, button, enabled, locked_reason, progress (-1 = не идёт), active}]
func open(entries: Array[Dictionary]) -> void:
	if is_open and not _closing:
		refresh(entries)
		return
	is_open = true
	_closing = false
	_reason_branch = ""
	_selected_branch = ""
	_status.text = ""
	visible = true
	move_to_front()
	refresh(entries)
	_kill_tween()
	_frame.modulate.a = 0.0
	_frame.position = _frame_base + Vector2(0.0, SLIDE_PX)
	_dim.modulate.a = 0.0
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_frame, "modulate:a", 1.0, ANIM_IN)
	_tween.tween_property(_frame, "position:y", _frame_base.y, ANIM_IN).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_dim, "modulate:a", 1.0, ANIM_IN)


func close() -> void:
	if not is_open or _closing:
		return
	_closing = true
	_kill_tween()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_frame, "modulate:a", 0.0, ANIM_OUT)
	_tween.tween_property(_frame, "position:y", _frame_base.y + SLIDE_PX * 0.6, ANIM_OUT)
	_tween.tween_property(_dim, "modulate:a", 0.0, ANIM_OUT)
	_tween.chain().tween_callback(_finish_close)


func close_now() -> void:
	_kill_tween()
	is_open = false
	_closing = false
	visible = false
	_status.text = ""
	_reason_branch = ""
	_selected_branch = ""


func contains_point(point: Vector2) -> bool:
	return is_open and visible and _frame != null and _frame.get_global_rect().has_point(point)


func refresh(entries: Array[Dictionary]) -> void:
	if not is_open:
		return
	for entry: Dictionary in entries:
		var branch: String = str(entry.get("id", ""))
		if branch.is_empty():
			continue
		if not _rows.has(branch):
			_add_row(branch)
		var row: Dictionary = _rows[branch]
		var reason: String = str(entry.get("locked_reason", ""))
		row["reason"] = reason
		var locked: bool = not reason.is_empty()
		var active: bool = bool(entry.get("active", false))
		var name_label: MarqueeLabel = row["name"] as MarqueeLabel
		var info_label: MarqueeLabel = row["info"] as MarqueeLabel
		var meta_label: MarqueeLabel = row["meta"] as MarqueeLabel
		name_label.set_text(str(entry.get("name", "")))
		info_label.set_text(str(entry.get("info", "")))
		meta_label.set_text(str(entry.get("meta", "")))
		var selected: bool = branch == _selected_branch
		name_label.set_selected_state(selected)
		info_label.set_selected_state(selected)
		meta_label.set_selected_state(selected)
		var icon: TextureRect = row["icon"] as TextureRect
		icon.modulate = Color(1.0, 1.0, 1.0, 0.38) if locked else Color.WHITE
		var button: Button = row["button"]
		button.text = str(entry.get("button", "НАЧАТЬ"))
		button.theme_type_variation = &"DangerButton" if active else &"PrimaryButton"
		button.disabled = not bool(entry.get("enabled", false)) and not locked
		button.modulate = COLOR_LOCKED if locked else Color.WHITE
		var bar: UiBar = row["bar"] as UiBar
		var progress: float = float(entry.get("progress", -1.0))
		bar.visible = progress >= 0.0
		if bar.visible:
			bar.ratio = clampf(progress, 0.0, 1.0)
		if branch == _reason_branch:
			_status.text = reason
			if reason.is_empty():
				_reason_branch = ""
	_fit_frame()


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
	_frame.size = Vector2(PANEL_WIDTH, 420.0)
	add_child(_frame)

	var title: Label = _label("ИССЛЕДОВАНИЯ", 17, COLOR_SAND)
	title.name = "Title"
	title.position = Vector2(84.0, 0.0)
	title.size = Vector2(PANEL_WIDTH - 154.0, 36.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_frame.add_child(title)

	var close_button: UiCloseButton = UiCloseButton.new()
	close_button.place_in_frame(PANEL_WIDTH)
	close_button.pressed.connect(func() -> void: close_requested.emit())
	_frame.add_child(close_button)

	_vbox = VBoxContainer.new()
	_vbox.name = "Content"
	_vbox.position = Vector2(PAD_SIDE, PAD_TOP)
	_vbox.size = Vector2(PANEL_WIDTH - PAD_SIDE * 2.0, 10.0)
	_vbox.add_theme_constant_override("separation", 8)
	_frame.add_child(_vbox)
	_vbox.minimum_size_changed.connect(_fit_frame)

	_rows_box = VBoxContainer.new()
	_rows_box.name = "Branches"
	_rows_box.add_theme_constant_override("separation", 6)
	_vbox.add_child(_rows_box)

	_status = _label("", 13, COLOR_SAND)
	_status.name = "Reason"
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size = Vector2(PANEL_WIDTH - PAD_SIDE * 2.0, 32.0)
	_vbox.add_child(_status)


func _add_row(branch: String) -> void:
	var plate: PanelContainer = PanelContainer.new()
	plate.name = "Branch_" + branch
	plate.theme_type_variation = &"InfoPlate"
	plate.mouse_filter = Control.MOUSE_FILTER_STOP
	plate.gui_input.connect(_on_row_gui_input.bind(branch))
	_rows_box.add_child(plate)

	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(box)

	var line: HBoxContainer = HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	line.mouse_filter = Control.MOUSE_FILTER_PASS
	line.gui_input.connect(_on_row_gui_input.bind(branch))
	box.add_child(line)

	var icon: TextureRect = TextureRect.new()
	icon.texture = load(ICON_DIR % branch) as Texture2D
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(icon)

	var texts: VBoxContainer = VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", 1)
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(texts)

	var name_label = MARQUEE_LABEL.new()
	name_label.setup(15, COLOR_SAND, HORIZONTAL_ALIGNMENT_LEFT)
	name_label.custom_minimum_size = Vector2(0.0, 20.0)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_child(name_label)
	var info_label = MARQUEE_LABEL.new()
	info_label.setup(13, COLOR_COPPER, HORIZONTAL_ALIGNMENT_LEFT)
	info_label.custom_minimum_size = Vector2(0.0, 18.0)
	info_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_child(info_label)
	var meta_label = MARQUEE_LABEL.new()
	meta_label.setup(12, COLOR_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	meta_label.custom_minimum_size = Vector2(0.0, 17.0)
	meta_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_child(meta_label)

	var button: Button = Button.new()
	button.name = "Action"
	button.theme_type_variation = &"PrimaryButton"
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(ROW_BUTTON_WIDTH, 52.0)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 15)
	button.pressed.connect(_on_button_pressed.bind(branch))
	line.add_child(button)

	var bar: UiBar = UiBar.new()
	bar.name = "Progress"
	bar.kind = UiBar.Kind.PROGRESS
	bar.custom_minimum_size = Vector2(0.0, 16.0)
	bar.visible = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(bar)

	_rows[branch] = {
		"name": name_label,
		"info": info_label,
		"meta": meta_label,
		"icon": icon,
		"button": button,
		"bar": bar,
		"reason": "",
	}


func _on_button_pressed(branch: String) -> void:
	if not str(_rows[branch]["reason"]).is_empty():
		_select_branch(branch)
		return
	branch_pressed.emit(branch)


func _on_row_gui_input(event: InputEvent, branch: String) -> void:
	if not _is_tap(event):
		return
	_select_branch(branch)
	accept_event()


func _select_branch(branch: String) -> void:
	if not _rows.has(branch):
		return
	_selected_branch = branch
	for key: String in _rows:
		var row: Dictionary = _rows[key] as Dictionary
		var selected: bool = key == branch
		(row["name"] as MarqueeLabel).set_selected_state(selected)
		(row["info"] as MarqueeLabel).set_selected_state(selected)
		(row["meta"] as MarqueeLabel).set_selected_state(selected)
	var reason: String = str((_rows[branch] as Dictionary).get("reason", ""))
	if reason.is_empty():
		_reason_branch = ""
		_status.text = ""
	else:
		_reason_branch = branch
		_status.text = reason
	_fit_frame()


func _on_dim_input(event: InputEvent) -> void:
	if _is_tap(event):
		_dim.accept_event()
		close_requested.emit()


func _is_tap(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		return mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT
	if event is InputEventScreenTouch:
		return (event as InputEventScreenTouch).pressed
	return false


func _on_viewport_resized() -> void:
	_center_frame()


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
	if _dim != null:
		_dim.position = -origin
		_dim.size = screen
	_frame_base = (((screen - _frame.size) * 0.5) - origin).round()
	if _tween == null or not _tween.is_running():
		_frame.position = _frame_base


func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null


func _finish_close() -> void:
	is_open = false
	_closing = false
	visible = false
	_status.text = ""
	_reason_branch = ""
	_selected_branch = ""


func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
