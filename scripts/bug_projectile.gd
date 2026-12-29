class_name BugProjectile
extends Node2D

## Разброс точки прицела: ±0.25 клетки (±2048 из 8192 единиц в оригинале), клетка 32 px.
const SCATTER_MAP_UNITS: float = 8.0
## В оригинале 8192 единиц = 1 клетка, шаг игры — 10 тактов в секунду (C.java:10279-10286).
const ORIGINAL_UNITS_PER_CELL: float = 8192.0
const ORIGINAL_TICKS_PER_SECOND: float = 10.0

## Луч (shot_style = "beam"): жизнь, момент пика с уроном, вспышка и искры у цели.
const BEAM_DURATION: float = 0.18
const BEAM_HIT_TIME: float = 0.08
const BEAM_RISE_TIME: float = 0.02
## Толщина слоёв из laser_tower.json (beam.layers) в игровых px: студийные значения × 88/240.
const BEAM_WIDTH_SCALE: float = 0.4
const BEAM_IMPACT_RADIUS: float = 22.0
const BEAM_MUZZLE_RADIUS: float = 12.0
const BEAM_SPARK_COUNT: int = 18
const BEAM_SPARK_LIFE: float = 0.55
const BEAM_NODE_LIFETIME: float = 0.08 + 0.65 + 0.08
## Слои луча как у лазерной башни; mix — доля белого в цвете слоя.
const BEAM_LAYERS: Array[Dictionary] = [
	{"width": 8.99, "alpha": 0.22, "mix": 0.0},
	{"width": 4.94, "alpha": 0.4, "mix": 0.0},
	{"width": 4.23, "alpha": 0.9, "mix": 0.55},
	{"width": 1.69, "alpha": 1.0, "mix": 1.0},
]

const TAIL_LENGTH: float = 16.0
const CORE_WIDTH: float = 2.5
## Допуск попадания (035), единицы карты: конец траектории без подъёма должен быть не дальше этого от цели.
const HIT_RADIUS_MAP_UNITS: float = 48.0

## Сработала защита 035: урон по цели не нанесён, потому что конец траектории вне радиуса попадания.
signal far_shot_cancelled

static var _soft_tex: GradientTexture2D

var target: Node2D
var damage: float = 0.0
var speed_px_s: float = 160.0
var color: Color = Color(1, 1, 1)
var direction: Vector2 = Vector2.RIGHT
var style: String = "bolt"
var has_hit: bool = false
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _destination: Vector2 = Vector2.ZERO
## Подъём точки попадания (единицы карты) на момент выстрела: без него проверяем попадание в цель.
var _hit_lift_map_units: float = 0.0
var _distance_left: float = 0.0
var _resolved: bool = false
var _age: float = 0.0
var _damage_done: bool = false
var _finished: bool = false
var _beam_cleared: bool = false
var _sparks: CPUParticles2D
## 036c: один общий аддитивный материал на все лучи и искры (раньше создавался новый на каждый выстрел).
static var _additive_material_cache: CanvasItemMaterial

func _init() -> void:
	rng.randomize()

## Скорость снаряда из rA[12] (единиц за такт) → пиксели карты в секунду при клетке 32 px.
static func speed_px_per_second(original_speed: float) -> float:
	return original_speed * MapGrid.CELL_SIZE * ORIGINAL_TICKS_PER_SECOND / ORIGINAL_UNITS_PER_CELL

## Точки в системе координат родителя жука: frame-local (единицы карты).
func setup(origin: Vector2, aim_point: Vector2, hit_target: Node2D, hit_damage: float, original_speed: float, projectile_color: Color, shot_style: String = "bolt") -> void:
	style = shot_style
	position = origin
	target = hit_target
	_hit_lift_map_units = GameBalance.bug_shot_base_hit_lift if hit_target is GrayboxBase else GameBalance.bug_shot_tower_hit_lift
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
	if style == "beam":
		material = _additive_material()
	queue_redraw()

func _ready() -> void:
	if style == "beam":
		_build_beam_sparks()

func _physics_process(delta: float) -> void:
	PerfSection.begin("снаряды")
	if style == "beam":
		_process_beam(delta)
		PerfSection.end()
		return
	if _resolved:
		PerfSection.end()
		return
	var step: float = speed_px_s * delta
	if step >= _distance_left:
		_land()
		PerfSection.end()
		return
	_distance_left -= step
	position += direction * step
	PerfSection.end()

func _land() -> void:
	if _resolved:
		return
	_resolved = true
	position = _destination
	_apply_damage()
	has_hit = true
	if is_inside_tree():
		queue_free()

func _process_beam(delta: float) -> void:
	if _finished:
		return
	_age += delta
	if not _damage_done and _age >= BEAM_HIT_TIME:
		_apply_beam_hit()
	if _age >= BEAM_NODE_LIFETIME:
		_finished = true
		if is_inside_tree():
			queue_free()
	# 036c: после исчезновения луча (0.18 с) узел ещё живёт ради искр — повторные перерисовки
	# пустой геометрии не нужны. Один последний queue_redraw стирает нарисованный луч.
	if not _beam_cleared:
		if _age >= BEAM_DURATION:
			_beam_cleared = true
		queue_redraw()

## Пик луча: урон-снимок один раз, как у снаряда (цель могла погибнуть до попадания).
func _apply_beam_hit() -> void:
	if _damage_done:
		return
	_damage_done = true
	has_hit = true
	_apply_damage()
	_start_beam_sparks()

## Урон по target (защита 035): только если конец траектории в радиусе попадания от цели.
func _apply_damage() -> bool:
	if not _target_is_alive():
		return false
	if _destination_target_distance_map() > HIT_RADIUS_MAP_UNITS:
		_cancel_far_shot()
		return false
	target.call("take_damage", damage)
	return true

## Расстояние в единицах карты от конца траектории (без подъёма) до цели: до контура базы или до центра здания.
func _destination_target_distance_map() -> float:
	if not is_instance_valid(target):
		return -1.0
	var frame: Node2D = get_parent() as Node2D
	var map_unit: float = 1.0
	var end_world: Vector2 = _destination
	if frame != null:
		map_unit = maxf(absf(frame.global_scale.x), 0.01)
		end_world = frame.to_global(_destination)
	var unlifted: Vector2 = end_world + Vector2(0.0, _hit_lift_map_units * map_unit)
	var target_base: GrayboxBase = target as GrayboxBase
	if target_base != null:
		return target_base.attack_edge_distance_global(unlifted) / map_unit
	return unlifted.distance_to(target.global_position) / map_unit

func _cancel_far_shot() -> void:
	print("[BugProjectile] урон отменён: точка попадания в %.1f ед. карты от цели %s (радиус %.0f)" % [_destination_target_distance_map(), str(target.name) if is_instance_valid(target) else "нет", HIT_RADIUS_MAP_UNITS])
	far_shot_cancelled.emit()

func _start_beam_sparks() -> void:
	if not is_instance_valid(_sparks):
		return
	_sparks.position = _destination - position
	_sparks.restart()
	_sparks.emitting = true

func _target_is_alive() -> bool:
	if not is_instance_valid(target):
		return false
	var health_value: Variant = target.get("health")
	return health_value != null and float(health_value) > 0.0

static func _additive_material() -> CanvasItemMaterial:
	if _additive_material_cache == null:
		_additive_material_cache = CanvasItemMaterial.new()
		_additive_material_cache.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _additive_material_cache

static func _soft_texture() -> GradientTexture2D:
	if _soft_tex == null:
		var gr := Gradient.new()
		gr.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
		gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
		var t := GradientTexture2D.new()
		t.gradient = gr
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 128
		t.height = 128
		_soft_tex = t
	return _soft_tex

func _build_beam_sparks() -> void:
	if _sparks != null:
		return
	var p := CPUParticles2D.new()
	p.name = "BeamSparks"
	p.texture = _soft_texture()
	p.local_coords = true
	p.position = _destination - position
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = BEAM_SPARK_COUNT
	p.lifetime = BEAM_SPARK_LIFE
	p.lifetime_randomness = 0.4
	p.direction = Vector2.UP
	p.spread = 180.0
	p.gravity = Vector2(0.0, 100.0)
	p.initial_velocity_min = 30.0
	p.initial_velocity_max = 110.0
	p.scale_amount_min = 2.4 / 128.0
	p.scale_amount_max = 4.0 / 128.0
	var spark_color: Color = color.lerp(Color(1, 1, 1), 0.35)
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 1.0])
	ramp.colors = PackedColorArray([Color(spark_color, 1.0), Color(spark_color, 0.0)])
	p.color_ramp = ramp
	p.emitting = false
	p.material = _additive_material()
	add_child(p)
	_sparks = p

func _beam_alpha() -> float:
	if _age >= BEAM_DURATION:
		return 0.0
	var rise: float = clampf(_age / BEAM_RISE_TIME, 0.0, 1.0)
	var fade: float = 1.0 - clampf((_age - BEAM_HIT_TIME) / (BEAM_DURATION - BEAM_HIT_TIME), 0.0, 1.0)
	return rise * fade

func _draw() -> void:
	if style == "beam":
		_draw_beam()
		return
	var glow := Color(color.r, color.g, color.b, 0.3)
	var inner_glow := Color(color.r, color.g, color.b, 0.55)
	draw_line(-direction * TAIL_LENGTH, Vector2.ZERO, glow, 8.0)
	draw_line(-direction * TAIL_LENGTH, Vector2.ZERO, inner_glow, 4.5)
	draw_line(-direction * TAIL_LENGTH, Vector2.ZERO, color, CORE_WIDTH)
	draw_line(-direction * (TAIL_LENGTH - 3.0), Vector2.ZERO, Color(1.0, 1.0, 1.0, 0.85), 1.2)
	draw_circle(Vector2.ZERO, 4.5, glow)
	draw_circle(Vector2.ZERO, CORE_WIDTH, color)
	draw_circle(Vector2.ZERO, 1.3, Color(1.0, 1.0, 1.0, 1.0))

func _draw_beam() -> void:
	var a: float = _beam_alpha()
	if a <= 0.003:
		return
	var end_point: Vector2 = _destination - position
	var flick: float = 0.92 + 0.08 * sin(_age * 90.0)
	var width_k: float = 0.6 + 0.4 * a
	for layer: Dictionary in BEAM_LAYERS:
		var col: Color = color.lerp(Color(1, 1, 1), float(layer["mix"]))
		col.a = float(layer["alpha"]) * a * flick
		var w: float = float(layer["width"]) * BEAM_WIDTH_SCALE * width_k
		draw_line(Vector2.ZERO, end_point, col, w, true)
		draw_circle(Vector2.ZERO, w * 0.5, col)
		draw_circle(end_point, w * 0.5, col)
	draw_texture_rect(_soft_texture(), Rect2(end_point - Vector2(BEAM_IMPACT_RADIUS, BEAM_IMPACT_RADIUS), Vector2(BEAM_IMPACT_RADIUS, BEAM_IMPACT_RADIUS) * 2.0), false, Color(color.r, color.g, color.b, 0.9 * a))
	draw_texture_rect(_soft_texture(), Rect2(-Vector2(BEAM_MUZZLE_RADIUS, BEAM_MUZZLE_RADIUS), Vector2(BEAM_MUZZLE_RADIUS, BEAM_MUZZLE_RADIUS) * 2.0), false, Color(color.r, color.g, color.b, 0.8 * a))
	draw_circle(Vector2.ZERO, 3.0 * a, Color(1, 1, 1, a))
	draw_circle(end_point, 5.0 * a, Color(1, 1, 1, a))
