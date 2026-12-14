class_name StatTooltip
extends PanelContainer
## Общий тултип характеристик (017): короткое пояснение по нажатию на иконку или число.
## Стиль как у подсказки требований закрытой карточки (012): InfoPlate, без значков и эмодзи.
## Один экземпляр на окно, одновременно виден один тултип; скрывается повторным тапом,
## тапом мимо, сменой карточки, закрытием окна или через auto_hide_seconds.
## bind() превращает узел характеристики в зону нажатия не ниже 44 px.

signal shown

const UI_THEME: Theme = preload("res://assets/ui/ui_kit_theme.tres")
const COLOR_SAND: Color = Color(0.9608, 0.851, 0.6902, 1.0)
const MIN_TOUCH_HEIGHT: float = 44.0
const TIP_GAP: float = 6.0
const HOST_MARGIN: float = 4.0
const TEXTS: Dictionary = {
	"health": "Здоровье: сколько урона выдержит постройка",
	"armor": "Защита: уменьшает получаемый урон",
	"attack": "Атака: сила урона по врагам",
	"range": "Радиус: дальность поражения",
}

var auto_hide_seconds: float = 3.0

var _label: Label
var _timer: Timer
var _anchor: Control
var _key: String = ""
var _last_tap_ms: int = -1000
var _last_tap_touch: bool = false


func _init() -> void:
	name = "StatTooltip"
	theme = UI_THEME
	theme_type_variation = &"InfoPlate"
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 30
	visible = false

	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 14)
	_label.add_theme_color_override("font_color", COLOR_SAND)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.custom_minimum_size = Vector2(260.0, 0.0)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)

	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(hide_tooltip)
	add_child(_timer)


static func text_for(key: String) -> String:
	return str(TEXTS.get(key, ""))


## Сделать узел (иконка + значение, а в карточке ещё «> новое значение») зоной нажатия.
func bind(anchor: Control, key: String) -> void:
	if anchor == null:
		return
	anchor.mouse_filter = Control.MOUSE_FILTER_STOP
	var min_size: Vector2 = anchor.custom_minimum_size
	if min_size.y < MIN_TOUCH_HEIGHT:
		anchor.custom_minimum_size = Vector2(min_size.x, MIN_TOUCH_HEIGHT)
	anchor.gui_input.connect(_on_anchor_input.bind(anchor, key))


func toggle_for(anchor: Control, key: String) -> void:
	if is_showing() and _anchor == anchor and _key == key:
		hide_tooltip()
		return
	show_for(anchor, key)


func show_for(anchor: Control, key: String) -> void:
	if anchor == null or not is_instance_valid(anchor) or not anchor.is_visible_in_tree():
		hide_tooltip()
		return
	_anchor = anchor
	_key = key
	_label.text = text_for(key)
	visible = true
	_place()
	_timer.start(auto_hide_seconds)
	shown.emit()


func hide_tooltip() -> void:
	if _timer != null:
		_timer.stop()
	_anchor = null
	_key = ""
	visible = false


func is_showing() -> bool:
	return visible and _anchor != null


func current_key() -> String:
	return _key


## Сдвинуть подсказку к иконке, не выходя за края окна и безопасной зоны экрана.
func _place() -> void:
	var host: Control = get_parent() as Control
	if host == null or _anchor == null:
		return
	reset_size()
	var tip: Vector2 = size
	var host_rect: Rect2 = host.get_global_rect()
	var anchor_rect: Rect2 = _anchor.get_global_rect()
	var viewport_size: Vector2 = get_viewport_rect().size
	var safe: Vector4 = UiSafeArea.insets(get_viewport())
	var left: float = maxf(host_rect.position.x + HOST_MARGIN, safe.x + HOST_MARGIN)
	var right: float = minf(host_rect.end.x - HOST_MARGIN, viewport_size.x - safe.z - HOST_MARGIN)
	var top: float = maxf(host_rect.position.y + HOST_MARGIN, safe.y + HOST_MARGIN)
	var bottom: float = minf(host_rect.end.y - HOST_MARGIN, viewport_size.y - safe.w - HOST_MARGIN)
	var pos: Vector2 = Vector2(anchor_rect.get_center().x - tip.x * 0.5, anchor_rect.position.y - tip.y - TIP_GAP)
	if pos.y < top:
		pos.y = anchor_rect.end.y + TIP_GAP
	if pos.y + tip.y > bottom:
		pos.y = bottom - tip.y
	pos.y = maxf(pos.y, top)
	pos.x = clampf(pos.x, left, maxf(left, right - tip.x))
	position = (pos - host_rect.position).round()


func _on_anchor_input(event: InputEvent, anchor: Control, key: String) -> void:
	if not _is_tap(event):
		return
	var is_touch: bool = event is InputEventScreenTouch
	var now: int = Time.get_ticks_msec()
	# Эмулированный мышью тач приходит вторым событием: не переключаем тултип дважды.
	if now - _last_tap_ms < 120 and is_touch != _last_tap_touch:
		anchor.accept_event()
		return
	_last_tap_ms = now
	_last_tap_touch = is_touch
	toggle_for(anchor, key)
	anchor.accept_event()


func _is_tap(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		return mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT
	if event is InputEventScreenTouch:
		return (event as InputEventScreenTouch).pressed
	return false
