class_name UiTouchScroll
extends Control
## Прокрутка пальцем для списка с кнопками-карточками (UI-1).
## Проблема: Button внутри ScrollContainer забирает касание, и на телефоне список едет только
## если палец лёг в зазор между карточками или на полосу. Здесь поверх списка лежит прозрачный слой:
## протяжка (больше DEADZONE px по вертикали) двигает список с любого места, короткое касание
## отдаётся сигналом tapped, и окно само решает, какая карточка под пальцем.
## Касание на телефоне приходит как эмулированная мышь (как в слайдере и свайпе справки).
## Слой не закрывает полосу прокрутки справа (BAR_WIDTH), колесо мыши листает список.

signal tapped(global_position: Vector2)

const DEADZONE: float = 10.0
const BAR_WIDTH: float = 14.0
const WHEEL_STEP: int = 56

var scroll: ScrollContainer

var _layer: Control
var _pressed: bool = false
var _dragging: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _start_scroll: int = 0


## Собирает хозяина: внутри ScrollContainer на всю область и слой касаний поверх него.
func setup(scroll_container: ScrollContainer, height: float) -> void:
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
	_layer.offset_right = -BAR_WIDTH
	_layer.gui_input.connect(_on_layer_input)


func _on_layer_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var button: InputEventMouseButton = event
		if button.button_index == MOUSE_BUTTON_LEFT:
			if button.pressed:
				_pressed = true
				_dragging = false
				_press_pos = button.position
				_start_scroll = scroll.scroll_vertical
			else:
				var was_tap: bool = _pressed and not _dragging \
					and Rect2(Vector2.ZERO, _layer.size).has_point(button.position)
				_pressed = false
				_dragging = false
				if was_tap:
					tapped.emit(_layer.get_global_transform() * button.position)
			_layer.accept_event()
		elif button.pressed and button.button_index == MOUSE_BUTTON_WHEEL_UP:
			scroll.scroll_vertical -= WHEEL_STEP
			_layer.accept_event()
		elif button.pressed and button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			scroll.scroll_vertical += WHEEL_STEP
			_layer.accept_event()
	elif event is InputEventMouseMotion and _pressed:
		var motion: InputEventMouseMotion = event
		var delta_y: float = motion.position.y - _press_pos.y
		if not _dragging and absf(delta_y) > DEADZONE:
			_dragging = true
		if _dragging:
			scroll.scroll_vertical = _start_scroll - int(delta_y)
		_layer.accept_event()
