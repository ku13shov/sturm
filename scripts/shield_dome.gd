class_name ShieldDome
extends Node2D
## Визуал щита здания: полупрозрачный купол, вспышка при поглощении удара,
## затухающий всплеск при срыве щита. Тускнеет без питания энергостанцией.
## Рисуется примитивами: отдельного арта щита в проекте нет.

const POINT_COUNT: int = 40
const IDLE_ALPHA: float = 0.16
const UNPOWERED_ALPHA: float = 0.06
const FLASH_ALPHA: float = 0.55
const BURST_TIME: float = 0.35

var shield: BuildingShield
var powered: bool = false
var radius: Vector2 = Vector2(58.0, 72.0)
var _time: float = 0.0
var _burst: float = 0.0
var _was_installed: bool = false

func setup(center_px: Vector2, radius_px: Vector2, shield_ref: BuildingShield) -> void:
	position = center_px
	radius = radius_px
	shield = shield_ref
	z_as_relative = true

func _process(delta: float) -> void:
	_time += delta
	_burst = maxf(_burst - delta / BURST_TIME, 0.0)
	var installed: bool = shield != null and shield.is_installed()
	if _was_installed and not installed:
		_burst = 1.0
	_was_installed = installed
	queue_redraw()

func _draw() -> void:
	if _burst > 0.0:
		var grow: float = 1.0 + (1.0 - _burst) * 0.25
		var burst_color: Color = Color(0.55, 0.9, 1.0, _burst * 0.7)
		draw_polyline(_ellipse_points(radius * grow), burst_color, 4.0, true)
	if shield == null or not shield.is_installed():
		return
	var ratio: float = clampf(shield.points / maxf(shield.capacity, 1.0), 0.0, 1.0)
	var pulse: float = 0.5 + 0.5 * sin(_time * 2.2)
	var base_color: Color = Color(0.35, 0.85, 1.0) if powered else Color(0.55, 0.62, 0.68)
	var alpha: float = UNPOWERED_ALPHA if not powered else IDLE_ALPHA + 0.05 * ratio + 0.025 * pulse
	var points_poly: PackedVector2Array = _ellipse_points(radius)
	var fill: Color = base_color
	fill.a = alpha
	draw_colored_polygon(points_poly, fill)
	var outline: Color = base_color.lightened(0.25)
	outline.a = clampf(alpha * 2.4, 0.0, 0.8)
	_draw_ring(points_poly, outline, 2.0)
	var flash: float = clampf(shield.hit_flash / BuildingShield.HIT_FLASH_TIME, 0.0, 1.0)
	if flash > 0.0:
		var flash_fill: Color = Color(0.85, 0.97, 1.0, FLASH_ALPHA * flash)
		draw_colored_polygon(points_poly, flash_fill)
		_draw_ring(points_poly, Color(1.0, 1.0, 1.0, 0.85 * flash), 3.0)

func _draw_ring(points_poly: PackedVector2Array, color: Color, width: float) -> void:
	var ring: PackedVector2Array = PackedVector2Array(points_poly)
	ring.append(points_poly[0])
	draw_polyline(ring, color, width, true)

func _ellipse_points(rad: Vector2) -> PackedVector2Array:
	var points_poly: PackedVector2Array = PackedVector2Array()
	for index: int in range(POINT_COUNT):
		var angle: float = TAU * float(index) / float(POINT_COUNT)
		points_poly.append(Vector2(cos(angle) * rad.x, sin(angle) * rad.y))
	return points_poly
