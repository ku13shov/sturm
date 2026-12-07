class_name UiCloseButton
extends Button
## Крестик закрытия модальных окон: крестик рисуется кодом (чёткий на любом масштабе), зона нажатия 44 px,
## видимый квадрат 32 px в рамке цвета меди. Ставится в правый угол заголовка панели через place_in_frame().

const HIT_SIZE: float = 44.0
const BOX_SIZE: float = 32.0
const CROSS_HALF: float = 8.0

const COLOR_BOX: Color = Color(0.1373, 0.1059, 0.0784, 0.92)
const COLOR_BOX_PRESSED: Color = Color(0.3412, 0.1922, 0.0902, 0.98)
const COLOR_BORDER: Color = Color(0.9098, 0.5725, 0.2275, 1.0)
const COLOR_CROSS: Color = Color(0.9608, 0.851, 0.6902, 1.0)


func _init() -> void:
	name = "Close"
	flat = true
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = Vector2(HIT_SIZE, HIT_SIZE)
	size = Vector2(HIT_SIZE, HIT_SIZE)
	button_down.connect(queue_redraw)
	button_up.connect(queue_redraw)


## Поставить в правый верхний угол заголовка панели шириной frame_width.
func place_in_frame(frame_width: float) -> void:
	position = Vector2(frame_width - HIT_SIZE - 10.0, -4.0)


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var box: Rect2 = Rect2(center - Vector2(BOX_SIZE, BOX_SIZE) * 0.5, Vector2(BOX_SIZE, BOX_SIZE))
	draw_rect(box, COLOR_BOX_PRESSED if is_pressed() else COLOR_BOX, true)
	draw_rect(box, COLOR_BORDER, false, 2.0)
	draw_line(center + Vector2(-CROSS_HALF, -CROSS_HALF), center + Vector2(CROSS_HALF, CROSS_HALF), COLOR_CROSS, 3.0, true)
	draw_line(center + Vector2(-CROSS_HALF, CROSS_HALF), center + Vector2(CROSS_HALF, -CROSS_HALF), COLOR_CROSS, 3.0, true)
