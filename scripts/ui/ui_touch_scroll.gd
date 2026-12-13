class_name UiTouchScroll
extends Control
## Прокрутка пальцем для списка с кнопками-карточками (UI-1).
## Проблема: Button внутри ScrollContainer забирает касание, и на телефоне список едет только
## если палец лёг в зазор между карточками или на полосу. Здесь поверх списка лежит прозрачный слой:
## протяжка (больше DEADZONE px) двигает список с любого места, короткое касание
## отдаётся сигналом tapped, и окно само решает, какая карточка под пальцем.
## Касание на телефоне приходит как эмулированная мышь (как в слайдере и свайпе справки).
## Слой не закрывает полосу прокрутки (BAR_WIDTH), колесо мыши листает список.
## Поддерживает вертикаль (setup) и горизонталь (setup_horizontal).

signal tapped(global_position: Vector2)

const DEADZONE: float = 10.0
const BAR_WIDTH: float = 14.0
const WHEEL_STEP: int = 56

enum Axis { VERTICAL, HORIZONTAL }

var scroll: ScrollContainer
var axis: int = Axis.VERTICAL

var _layer: Control
var _pressed: bool = false
var _dragging: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _start_scroll: int = 0


## Собирает хозяина для вертикального списка: внутри ScrollContainer на всю область и слой касаний поверх него.
func setup(scroll_container: ScrollContainer, height: float) -> void:
	_build(scroll_container, height, Axis.VERTICAL)


## Собирает хозяина для горизонтального списка: полоса прокрутки снизу, свайп по X.
func setup_horizontal(scroll_container: ScrollContainer, height: float) -> void:
	_build(scroll_container, height, Axis.HORIZONTAL)


func _build(scroll_container: ScrollContainer, height: float, scroll_axis: int) -> void:
	axis = scroll_axis
	custom_minimum_size = Vector2(0.0, height)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_PASS
	scroll = scroll_container
	add_child(scroll)
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer = Control.new()
	_layer.name = "TouchLayer"
	_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_layer)
	_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	if axis == Axis.VERTICAL:
		_layer.offset_right = -BAR_WIDTH
	else:
		_layer.offset_bottom = -BAR_WIDTH
	_layer.gui_input.connect(_on_layer_input)


func _on_layer_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var button: InputEventMouseButton = event
		if button.button_index == MOUSE_BUTTON_LEFT:
			if button.pressed:
				_pressed = true
				_dragging = false
				_press_pos = button.position
				_start_scroll = scroll.scroll_vertical if axis == Axis.VERTICAL else scroll.scroll_horizontal
			else:
				var was_tap: bool = _pressed and not _dragging \
					and Rect2(Vector2.ZERO, _layer.size).has_point(button.position)
				_pressed = false
				_dragging = false
				if was_tap:
					tapped.emit(_layer.get_global_transform() * button.position)
			_layer.accept_event()
		elif button.pressed and button.button_index == MOUSE_BUTTON_WHEEL_UP:
			_scroll_by(-WHEEL_STEP)
			_layer.accept_event()
		elif button.pressed and button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_scroll_by(WHEEL_STEP)
			_layer.accept_event()
	elif event is InputEventMouseMotion and _pressed:
		var motion: InputEventMouseMotion = event
		var delta: float = (motion.position.y - _press_pos.y) if axis == Axis.VERTICAL else (motion.position.x - _press_pos.x)
		if not _dragging and absf(delta) > DEADZONE:
			_dragging = true
		if _dragging:
			if axis == Axis.VERTICAL:
				scroll.scroll_vertical = _start_scroll - int(delta)
			else:
				scroll.scroll_horizontal = _start_scroll - int(delta)
		_layer.accept_event()


func _scroll_by(amount: int) -> void:
	if axis == Axis.VERTICAL:
		scroll.scroll_vertical += amount
	else:
		scroll.scroll_horizontal += amount
