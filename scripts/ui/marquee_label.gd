class_name MarqueeLabel
extends Control
## Однострочная подпись с бегущей строкой. Универсальная, без привязки к палитре.
## Текст не влезает: у выбранной подписи он плавно едет туда-обратно с паузами,
## у невыбранной — обычное обрезание с троеточием. Влезает — стоит статично.

const SCROLL_SPEED: float = 34.0
const START_PAUSE: float = 0.7
const EDGE_PAUSE: float = 0.9
const MIN_SCROLL_TIME: float = 0.4

var _label: Label
var _selected: bool = false
var _text: String = ""
var _font_size: int = 15
var _font_color: Color = Color.WHITE
var _alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER
var _tween: Tween


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0.0, 20.0)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", _font_size)
	_label.add_theme_color_override("font_color", _font_color)
	add_child(_label)
	resized.connect(_refresh)


## Настроить шрифт и выравнивание (по умолчанию как в карточках: 15 px, песочный, по центру).
func setup(font_size: int, color: Color, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> void:
	_font_size = font_size
	_font_color = color
	_alignment = alignment
	if _label == null:
		return
	_label.add_theme_font_size_override("font_size", _font_size)
	_label.add_theme_color_override("font_color", _font_color)
	_refresh()


func set_text(value: String) -> void:
	if value == _text:
		return
	_text = value
	if _label != null:
		_label.text = value
	_refresh()


func get_text() -> String:
	return _text


## Бегущая строка включается только у выбранной подписи. Остальные обрезаются.
func set_selected_state(selected: bool) -> void:
	if _selected == selected:
		return
	_selected = selected
	_refresh()


func _refresh() -> void:
	if _label == null:
		return
	_kill_tween()
	var available: float = maxf(size.x, 1.0)
	_label.position = Vector2.ZERO
	_label.size = Vector2(available, maxf(size.y, 1.0))
	_label.horizontal_alignment = _alignment
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var font: Font = _label.get_theme_font("font")
	var text_width: float = 0.0
	if font != null:
		text_width = font.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size).x
	var overflowing: bool = text_width > available + 0.5
	if not overflowing:
		_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		return
	if not _selected:
		_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		return
	_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_label.size = Vector2(text_width, maxf(size.y, 1.0))
	var distance: float = text_width - available
	var duration: float = maxf(distance / SCROLL_SPEED, MIN_SCROLL_TIME)
	_tween = create_tween()
	_tween.tween_interval(START_PAUSE)
	_tween.tween_property(_label, "position:x", -distance, duration)
	_tween.tween_interval(EDGE_PAUSE)
	_tween.tween_property(_label, "position:x", 0.0, duration)
	_tween.tween_interval(EDGE_PAUSE)
	_tween.set_loops()


func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		_kill_tween()
