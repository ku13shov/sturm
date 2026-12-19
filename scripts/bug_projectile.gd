class_name BugProjectile
extends Node2D

## Разброс точки прицела: ±0.25 клетки (±2048 из 8192 единиц в оригинале), клетка 32 px.
const SCATTER_MAP_UNITS: float = 8.0
## В оригинале 8192 единиц = 1 клетка, шаг игры — 10 тактов в секунду (C.java:10279-10286).
const ORIGINAL_UNITS_PER_CELL: float = 8192.0
const ORIGINAL_TICKS_PER_SECOND: float = 10.0

var target: Node2D
var damage: float = 0.0
var speed_px_s: float = 160.0
var color: Color = Color(1, 1, 1)
var direction: Vector2 = Vector2.RIGHT
var has_hit: bool = false
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _destination: Vector2 = Vector2.ZERO
var _distance_left: float = 0.0
var _resolved: bool = false

func _init() -> void:
	rng.randomize()

## Скорость снаряда из rA[12] (единиц за такт) → пиксели карты в секунду при клетке 32 px.
static func speed_px_per_second(original_speed: float) -> float:
	return original_speed * MapGrid.CELL_SIZE * ORIGINAL_TICKS_PER_SECOND / ORIGINAL_UNITS_PER_CELL

## Точки в системе координат родителя жука: frame-local (единицы карты).
func setup(origin: Vector2, aim_point: Vector2, hit_target: Node2D, hit_damage: float, original_speed: float, projectile_color: Color) -> void:
	position = origin
	target = hit_target
	damage = hit_damage
	speed_px_s = maxf(speed_px_per_second(original_speed), 1.0)
	color = projectile_color
	var scatter := Vector2(
		rng.randf_range(-SCATTER_MAP_UNITS, SCATTER_MAP_UNITS),
		rng.randf_range(-SCATTER_MAP_UNITS, SCATTER_MAP_UNITS)
	)
	_destination = aim_point + scatter
	var to_destination: Vector2 = _destination - origin
	var distance: float = to_destination.length()
	direction = to_destination / distance if distance > 0.001 else Vector2.RIGHT
	_distance_left = distance
	z_index = 10
	queue_redraw()

func _physics_process(delta: float) -> void:
	if _resolved:
		return
	var step: float = speed_px_s * delta
	if step >= _distance_left:
		_land()
		return
	_distance_left -= step
	position += direction * step

func _land() -> void:
	if _resolved:
		return
	_resolved = true
	position = _destination
	if _target_is_alive():
		target.call("take_damage", damage)
	has_hit = true
	if is_inside_tree():
		queue_free()

func _target_is_alive() -> bool:
	if not is_instance_valid(target):
		return false
	var health_value: Variant = target.get("health")
	return health_value != null and float(health_value) > 0.0

const TAIL_LENGTH: float = 16.0
const CORE_WIDTH: float = 2.5

func _draw() -> void:
	var glow := Color(color.r, color.g, color.b, 0.3)
	var inner_glow := Color(color.r, color.g, color.b, 0.55)
	draw_line(-direction * TAIL_LENGTH, Vector2.ZERO, glow, 8.0)
	draw_line(-direction * TAIL_LENGTH, Vector2.ZERO, inner_glow, 4.5)
	draw_line(-direction * TAIL_LENGTH, Vector2.ZERO, color, CORE_WIDTH)
	draw_line(-direction * (TAIL_LENGTH - 3.0), Vector2.ZERO, Color(1.0, 1.0, 1.0, 0.85), 1.2)
	draw_circle(Vector2.ZERO, 4.5, glow)
	draw_circle(Vector2.ZERO, CORE_WIDTH, color)
	draw_circle(Vector2.ZERO, 1.3, Color(1.0, 1.0, 1.0, 1.0))
