class_name GroundWear
extends Node2D
## Потёртости земли вокруг здания: короткие тёмные борозды и пара камешков.
## Живёт дочерним узлом здания, поэтому исчезает вместе с ним.

@export var radius: float = 52.0
@export var scuff_count: int = 8
@export var scuff_color: Color = Color(0.12, 0.07, 0.06, 0.26)
@export var pebble_color: Color = Color(0.26, 0.16, 0.13, 0.55)

const VERTICAL_SQUASH: float = 0.58
## Мягкий край борозды вместо antialiased: ширина полосы с нулевой прозрачностью за краем линии.
const FEATHER: float = 0.7
const CIRCLE_SEGMENTS: int = 10

var _mesh: ArrayMesh


func _ready() -> void:
	# Ниже самого здания, но выше земли и пятна под ним.
	z_index = -4
	queue_redraw()


## Вся геометрия собирается один раз в ArrayMesh и рисуется одним draw_mesh: раньше 8 сглаженных
## polyline и 6 кругов давали около 35 draw calls на здание (замер P3b).
func _draw() -> void:
	if _mesh == null:
		_mesh = _build_mesh()
	if _mesh != null:
		draw_mesh(_mesh, null)


func _build_mesh() -> ArrayMesh:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	# Seed от позиции, чтобы у каждого здания был свой, но стабильный рисунок.
	rng.seed = hash(Vector2i(int(global_position.x), int(global_position.y)))
	var vertices: PackedVector2Array = PackedVector2Array()
	var colors: PackedColorArray = PackedColorArray()
	var indices: PackedInt32Array = PackedInt32Array()
	for _index: int in scuff_count:
		var angle: float = rng.randf_range(0.0, TAU)
		var distance: float = radius * rng.randf_range(0.8, 1.25)
		var direction: Vector2 = Vector2(cos(angle), sin(angle) * VERTICAL_SQUASH)
		var start: Vector2 = direction * distance
		var tangent: Vector2 = Vector2(-sin(angle), cos(angle) * VERTICAL_SQUASH).normalized()
		var length: float = rng.randf_range(10.0, 26.0)
		var points: PackedVector2Array = PackedVector2Array()
		for step: int in 4:
			var t: float = float(step) / 3.0
			points.append(start + tangent * length * (t - 0.5) + direction.normalized() * rng.randf_range(-1.5, 1.5))
		_add_strip(vertices, colors, indices, points, scuff_color, rng.randf_range(1.6, 2.8))
	for _stone: int in 3:
		var stone_angle: float = rng.randf_range(0.0, TAU)
		var stone_center: Vector2 = Vector2(cos(stone_angle), sin(stone_angle) * VERTICAL_SQUASH) * radius * rng.randf_range(0.9, 1.35)
		var stone_radius: float = rng.randf_range(1.8, 3.6)
		_add_disc(vertices, colors, indices, stone_center + Vector2(0.8, 1.2), stone_radius, Color(0.03, 0.02, 0.02, 0.28))
		_add_disc(vertices, colors, indices, stone_center, stone_radius, pebble_color)
	if vertices.is_empty():
		return null
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Полоса вдоль ломаной: 4 ряда вершин (мягкий край, ядро, ядро, мягкий край), без наложений на стыках,
## поэтому прозрачность не удваивается.
func _add_strip(vertices: PackedVector2Array, colors: PackedColorArray, indices: PackedInt32Array, points: PackedVector2Array, color: Color, width: float) -> void:
	var half: float = width * 0.5
	var inner: float = maxf(half - 0.3, 0.1)
	var outer: float = half + FEATHER
	var clear: Color = Color(color.r, color.g, color.b, 0.0)
	var base: int = vertices.size()
	for i: int in points.size():
		var tangent: Vector2
		if i == 0:
			tangent = points[1] - points[0]
		elif i == points.size() - 1:
			tangent = points[i] - points[i - 1]
		else:
			tangent = points[i + 1] - points[i - 1]
		var normal: Vector2 = Vector2(-tangent.y, tangent.x).normalized()
		vertices.append(points[i] - normal * outer)
		colors.append(clear)
		vertices.append(points[i] - normal * inner)
		colors.append(color)
		vertices.append(points[i] + normal * inner)
		colors.append(color)
		vertices.append(points[i] + normal * outer)
		colors.append(clear)
	for i: int in points.size() - 1:
		for row: int in 3:
			var a: int = base + i * 4 + row
			var b: int = a + 1
			var c: int = a + 4
			var d: int = c + 1
			indices.append_array(PackedInt32Array([a, b, c, b, d, c]))


func _add_disc(vertices: PackedVector2Array, colors: PackedColorArray, indices: PackedInt32Array, center: Vector2, disc_radius: float, color: Color) -> void:
	var base: int = vertices.size()
	vertices.append(center)
	colors.append(color)
	for i: int in CIRCLE_SEGMENTS:
		var a: float = TAU * float(i) / float(CIRCLE_SEGMENTS)
		vertices.append(center + Vector2(cos(a), sin(a)) * disc_radius)
		colors.append(color)
	for i: int in CIRCLE_SEGMENTS:
		indices.append_array(PackedInt32Array([base, base + 1 + i, base + 1 + (i + 1) % CIRCLE_SEGMENTS]))
