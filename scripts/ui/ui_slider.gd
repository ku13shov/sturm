class_name UiSlider
extends Control
## Слайдер из кита (UI-1, U5b): дорожка slider_track.png, оранжевая заливка slider_fill.png до центра ползунка,
## ползунок slider_handle_{normal,pressed}.png. Значение 0..1. Рамки рисует NinePatchScaled в полном разрешении.
## Управление мышью (на телефоне касание эмулируется мышью): нажатие и протяжка по всей ширине, зона высотой 40 px.

signal value_changed(value: float)
signal drag_ended

const TEX_TRACK: Texture2D = preload("res://assets/ui/kit/ui_kit_settings_png/slider_track.png")
const TEX_FILL: Texture2D = preload("res://assets/ui/kit/ui_kit_settings_png/slider_fill.png")
const TEX_HANDLE: Texture2D = preload("res://assets/ui/kit/ui_kit_settings_png/slider_handle_normal.png")
const TEX_HANDLE_PRESSED: Texture2D = preload("res://assets/ui/kit/ui_kit_settings_png/slider_handle_pressed.png")
const TRACK_SOURCE_HEIGHT: float = 101.0
const TRACK_SLICE: int = 38
const TRACK_HEIGHT: float = 24.0
const HANDLE_HEIGHT: float = 36.0

var value: float = 1.0

var _dragging: bool = false
var _track_style: NinePatchScaled = NinePatchScaled.new()
var _fill_style: NinePatchScaled = NinePatchScaled.new()


func _init() -> void:
	custom_minimum_size = Vector2(0.0, 40.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	_track_style.texture = TEX_TRACK
	_track_style.slice = Vector4i(TRACK_SLICE, TRACK_SLICE, TRACK_SLICE, TRACK_SLICE)
	_track_style.draw_scale = TRACK_HEIGHT / TRACK_SOURCE_HEIGHT
	_fill_style.texture = TEX_FILL
	_fill_style.slice = Vector4i(TRACK_SLICE, TRACK_SLICE, TRACK_SLICE, TRACK_SLICE)
	_fill_style.draw_scale = TRACK_HEIGHT / TRACK_SOURCE_HEIGHT
	resized.connect(queue_redraw)


## Задать значение без сигнала (при открытии окна).
func set_value_silent(new_value: float) -> void:
	value = clampf(new_value, 0.0, 1.0)
	queue_redraw()


func _handle_size() -> Vector2:
	var tex_size: Vector2 = TEX_HANDLE.get_size()
	return Vector2(HANDLE_HEIGHT * tex_size.x / tex_size.y, HANDLE_HEIGHT)


func _draw() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	var mid_y: float = size.y * 0.5
	var track_rect: Rect2 = Rect2(0.0, mid_y - TRACK_HEIGHT * 0.5, size.x, TRACK_HEIGHT)
	_track_style.draw(get_canvas_item(), track_rect)
	var handle: Vector2 = _handle_size()
	var travel: float = maxf(1.0, size.x - handle.x)
	var center_x: float = handle.x * 0.5 + travel * value
	if value > 0.0:
		_fill_style.draw(get_canvas_item(), Rect2(0.0, track_rect.position.y, center_x, TRACK_HEIGHT))
	var texture: Texture2D = TEX_HANDLE_PRESSED if _dragging else TEX_HANDLE
	draw_texture_rect(texture, Rect2(Vector2(center_x - handle.x * 0.5, mid_y - handle.y * 0.5), handle), false)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var button_event: InputEventMouseButton = event as InputEventMouseButton
		if button_event.button_index != MOUSE_BUTTON_LEFT:
			return
		if button_event.pressed:
			_dragging = true
			_set_from_x(button_event.position.x)
			queue_redraw()
		elif _dragging:
			_dragging = false
			queue_redraw()
			drag_ended.emit()
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_set_from_x((event as InputEventMouseMotion).position.x)
		accept_event()


func _set_from_x(x: float) -> void:
	var handle: Vector2 = _handle_size()
	var travel: float = maxf(1.0, size.x - handle.x)
	var next_value: float = clampf((x - handle.x * 0.5) / travel, 0.0, 1.0)
	if next_value < 0.03:
		next_value = 0.0
	elif next_value > 0.97:
		next_value = 1.0
	if is_equal_approx(next_value, value):
		return
	value = next_value
	queue_redraw()
	value_changed.emit(value)
