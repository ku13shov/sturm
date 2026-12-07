class_name PageDots
extends Control
## Точки страниц для справки: текущая медная и крупнее, остальные тёмные с медной окантовкой. Рисуется кодом.

const DOT_RADIUS: float = 4.0
const ACTIVE_RADIUS: float = 6.0
const GAP: float = 18.0
const COLOR_ACTIVE: Color = Color(0.9098, 0.5725, 0.2275, 1.0)
const COLOR_IDLE: Color = Color(0.1373, 0.1059, 0.0784, 0.95)
const COLOR_BORDER: Color = Color(0.6902, 0.4, 0.17, 1.0)

var count: int = 1:
	set(value):
		count = maxi(1, value)
		queue_redraw()
var current: int = 0:
	set(value):
		current = value
		queue_redraw()


func _init() -> void:
	name = "PageDots"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0, 18)


func _draw() -> void:
	var total_width: float = GAP * float(count - 1)
	var start_x: float = size.x * 0.5 - total_width * 0.5
	var y: float = size.y * 0.5
	for i in count:
		var center: Vector2 = Vector2(start_x + GAP * float(i), y)
		if i == current:
			draw_circle(center, ACTIVE_RADIUS, COLOR_ACTIVE)
		else:
			draw_circle(center, DOT_RADIUS, COLOR_IDLE)
			draw_arc(center, DOT_RADIUS, 0.0, TAU, 20, COLOR_BORDER, 1.5, true)
