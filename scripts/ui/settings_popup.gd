class_name SettingsPopup
extends Control
## Окно «НАСТРОЙКИ» (UI-1, шаг U5b): звук, музыка, звук тревоги, вибрация. Интерфейс строится кодом из темы кита.
## Значения хранит автозагрузка GameSettings (user://settings.cfg), окно только показывает и меняет их.
## Работает и на паузе (process_mode ALWAYS), и в главном меню. Тап вне окна, крестик и «ГОТОВО» закрывают его.

signal closed

const UI_THEME: Theme = preload("res://assets/ui/ui_kit_theme.tres")
const TEX_SOUND_ON: Texture2D = preload("res://assets/ui/kit/ui_kit_settings_png/ic_sound_on.png")
const TEX_SOUND_OFF: Texture2D = preload("res://assets/ui/kit/ui_kit_settings_png/ic_sound_off.png")
const TEX_MUSIC_ON: Texture2D = preload("res://assets/ui/kit/ui_kit_settings_png/ic_music_on.png")
const TEX_MUSIC_OFF: Texture2D = preload("res://assets/ui/kit/ui_kit_settings_png/ic_music_off.png")
const TEX_ALARM_ON: Texture2D = preload("res://assets/ui/kit/ui_kit_settings_png/ic_alarm_on.png")
const TEX_ALARM_OFF: Texture2D = preload("res://assets/ui/kit/ui_kit_settings_png/ic_alarm_off.png")
const TEX_VIBRATION: Texture2D = preload("res://assets/ui/kit/ui_kit_settings_png/ic_vibration.png")
const TEX_SWITCH_ON: Texture2D = preload("res://assets/ui/kit/ui_kit_settings_png/switch_on.png")
const TEX_SWITCH_OFF: Texture2D = preload("res://assets/ui/kit/ui_kit_settings_png/switch_off.png")

const PANEL_WIDTH: float = 396.0
const PAD_TOP: float = 56.0
const PAD_SIDE: float = 28.0
const PAD_BOTTOM: float = 40.0
const ICON_SIZE: float = 44.0
const ANIM_IN: float = 0.2
const ANIM_OUT: float = 0.14
const SLIDE_PX: float = 14.0

const COLOR_SAND: Color = Color(0.9608, 0.851, 0.6902, 1.0)
const COLOR_DIM: Color = Color(0.6902, 0.5647, 0.4392, 1.0)

var _closing: bool = false
var _dim: ColorRect
var _frame: Panel
var _vbox: VBoxContainer
var _frame_base: Vector2 = Vector2.ZERO
var _tween: Tween

var _sound_icon: TextureRect
var _sound_slider: UiSlider
var _music_icon: TextureRect
var _music_slider: UiSlider
var _alarm_icon: TextureRect
var _alarm_switch: TextureRect
var _vibration_icon: TextureRect
var _vibration_switch: TextureRect


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func _ready() -> void:
	theme = UI_THEME
	_build_ui()
	visibility_changed.connect(_on_visibility_changed)
	resized.connect(_center_frame)
	get_viewport().size_changed.connect(_center_frame)


## Показать окно с текущими значениями GameSettings.
func open() -> void:
	_closing = false
	_sync_from_settings()
	visible = true
	move_to_front()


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
	_frame.size = Vector2(PANEL_WIDTH, 460.0)
	add_child(_frame)

	var title: Label = _make_label("НАСТРОЙКИ", 17, COLOR_SAND)
	title.name = "Title"
	title.position = Vector2(84.0, 0.0)
	title.size = Vector2(PANEL_WIDTH - 154.0, 36.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	_vbox.add_theme_constant_override("separation", 10)
	_frame.add_child(_vbox)
	_vbox.minimum_size_changed.connect(_fit_frame)

	var sound_row: Dictionary = _make_slider_row("ЗВУК", TEX_SOUND_ON)
	_sound_icon = sound_row["icon"] as TextureRect
	_sound_slider = sound_row["slider"] as UiSlider
	_sound_slider.value_changed.connect(_on_sound_changed)
	_sound_slider.drag_ended.connect(_on_sound_drag_ended)

	var music_row: Dictionary = _make_slider_row("МУЗЫКА", TEX_MUSIC_ON)
	_music_icon = music_row["icon"] as TextureRect
	_music_slider = music_row["slider"] as UiSlider
	_music_slider.value_changed.connect(_on_music_changed)

	var alarm_row: Dictionary = _make_toggle_row("ЗВУК ТРЕВОГИ", TEX_ALARM_ON, _on_alarm_toggled)
	_alarm_icon = alarm_row["icon"] as TextureRect
	_alarm_switch = alarm_row["switch"] as TextureRect

	var vibration_row: Dictionary = _make_toggle_row("ВИБРАЦИЯ", TEX_VIBRATION, _on_vibration_toggled)
	_vibration_icon = vibration_row["icon"] as TextureRect
	_vibration_switch = vibration_row["switch"] as TextureRect

	var done_button: Button = Button.new()
	done_button.theme_type_variation = &"PrimaryButton"
	done_button.text = "ГОТОВО"
	done_button.focus_mode = Control.FOCUS_NONE
	done_button.custom_minimum_size = Vector2(0.0, 58.0)
	done_button.pressed.connect(close_animated)
	_vbox.add_child(done_button)


## Строка со слайдером: плашка InfoPlate, слева иконка 44 px, справа подпись и слайдер.
func _make_slider_row(title_text: String, icon_texture: Texture2D) -> Dictionary:
	var plate: PanelContainer = PanelContainer.new()
	plate.theme_type_variation = &"InfoPlate"
	_vbox.add_child(plate)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	plate.add_child(row)
	var icon: TextureRect = _make_icon(icon_texture, ICON_SIZE)
	row.add_child(icon)
	var column: VBoxContainer = VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 0)
	row.add_child(column)
	column.add_child(_make_label(title_text, 16, COLOR_SAND))
	var slider: UiSlider = UiSlider.new()
	column.add_child(slider)
	return {"icon": icon, "slider": slider}


## Строка с переключателем: плашка целиком нажимается, справа переключатель из кита.
func _make_toggle_row(title_text: String, icon_texture: Texture2D, on_press: Callable) -> Dictionary:
	var plate: PanelContainer = PanelContainer.new()
	plate.theme_type_variation = &"InfoPlate"
	plate.mouse_filter = Control.MOUSE_FILTER_STOP
	plate.gui_input.connect(_on_toggle_plate_input.bind(on_press))
	_vbox.add_child(plate)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(row)
	var icon: TextureRect = _make_icon(icon_texture, ICON_SIZE)
	row.add_child(icon)
	var label: Label = _make_label(title_text, 16, COLOR_SAND)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	var switch_rect: TextureRect = _make_icon(TEX_SWITCH_ON, 30.0)
	switch_rect.custom_minimum_size = Vector2(72.0, 30.0)
	switch_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(switch_rect)
	return {"icon": icon, "switch": switch_rect}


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


func _sync_from_settings() -> void:
	if _sound_slider == null:
		return
	_sound_slider.set_value_silent(GameSettings.sound_volume)
	_music_slider.set_value_silent(GameSettings.music_volume)
	_refresh_icons()


func _refresh_icons() -> void:
	_sound_icon.texture = TEX_SOUND_ON if GameSettings.sound_volume > 0.001 else TEX_SOUND_OFF
	_music_icon.texture = TEX_MUSIC_ON if GameSettings.music_volume > 0.001 else TEX_MUSIC_OFF
	_alarm_icon.texture = TEX_ALARM_ON if GameSettings.alarm_enabled else TEX_ALARM_OFF
	_alarm_switch.texture = TEX_SWITCH_ON if GameSettings.alarm_enabled else TEX_SWITCH_OFF
	_vibration_switch.texture = TEX_SWITCH_ON if GameSettings.vibration_enabled else TEX_SWITCH_OFF
	_vibration_icon.modulate = Color.WHITE if GameSettings.vibration_enabled else Color(0.55, 0.5, 0.48, 1.0)


func _on_sound_changed(new_value: float) -> void:
	GameSettings.set_sound_volume(new_value)
	_refresh_icons()


## Отпустили ползунок звука: проба сигнала на выбранной громкости.
func _on_sound_drag_ended() -> void:
	GameSettings.play_alarm_sound()


func _on_music_changed(new_value: float) -> void:
	GameSettings.set_music_volume(new_value)
	_refresh_icons()


func _on_alarm_toggled() -> void:
	GameSettings.set_alarm_enabled(not GameSettings.alarm_enabled)
	_refresh_icons()
	if GameSettings.alarm_enabled:
		GameSettings.play_alarm_sound()


func _on_vibration_toggled() -> void:
	GameSettings.set_vibration_enabled(not GameSettings.vibration_enabled)
	_refresh_icons()
	GameSettings.vibrate(120)


func _on_toggle_plate_input(event: InputEvent, on_press: Callable) -> void:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			on_press.call()
			accept_event()


func _on_dim_input(event: InputEvent) -> void:
	var tapped: bool = false
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		tapped = mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		tapped = (event as InputEventScreenTouch).pressed
	if tapped:
		close_animated()


## Закрыть с анимацией 0.14 с, скрыть окно и сообщить сигналом closed.
func close_animated() -> void:
	if _closing or not visible:
		return
	_closing = true
	_kill_tween()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_frame, "modulate:a", 0.0, ANIM_OUT)
	_tween.tween_property(_frame, "position:y", _frame_base.y + SLIDE_PX * 0.6, ANIM_OUT)
	_tween.tween_property(_dim, "modulate:a", 0.0, ANIM_OUT)
	_tween.chain().tween_callback(_finish_close)


func _finish_close() -> void:
	_closing = false
	visible = false
	closed.emit()


func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null


func _on_visibility_changed() -> void:
	if not visible or _frame == null:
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
	_frame_base = (((screen - _frame.size) * 0.5) - origin).round()
	if _tween == null or not _tween.is_running():
		_frame.position = _frame_base
