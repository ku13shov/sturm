extends Node2D
## Проба P3a: 807 разноцветных полигонов по карте 2048x2048, отдельными draw_colored_polygon (как было)
## против одного ArrayMesh (как стало). Печатает draw calls в кадре, пишет в файл.
## Запуск: run_scene res://tests/perf_pebble_probe.tscn, duration_ms ~12000.

const RESULT_PATH: String = "res://tests/perf_pebble_result.txt"
const COUNT: int = 807

var mode: int = 0 # 0 пусто, 1 полигоны, 2 меш
var polys: Array = []
var mesh: ArrayMesh
var lines: PackedStringArray = PackedStringArray()

func _ready() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var verts: PackedVector2Array = PackedVector2Array()
	var cols: PackedColorArray = PackedColorArray()
	var idx: PackedInt32Array = PackedInt32Array()
	for i: int in range(COUNT):
		var c: Vector2 = Vector2(rng.randf_range(-1024.0, 1024.0), rng.randf_range(-1024.0, 1024.0))
		if i < 200:
			c = Vector2(rng.randf_range(-200.0, 200.0), rng.randf_range(-380.0, 380.0)) # часть в кадре
		var r: float = rng.randf_range(2.0, 6.0)
		var pts: PackedVector2Array = PackedVector2Array()
		for k: int in range(6):
			var a: float = TAU * float(k) / 6.0
			pts.append(c + Vector2(cos(a), sin(a) * 0.7) * r)
		var col: Color = Color(rng.randf_range(0.3, 0.6), rng.randf_range(0.2, 0.3), rng.randf_range(0.2, 0.3), rng.randf_range(0.4, 1.0))
		polys.append([pts, col])
		var base: int = verts.size()
		for p: Vector2 in pts:
			verts.append(p)
			cols.append(col)
		for k: int in range(1, 5):
			idx.append(base)
			idx.append(base + k)
			idx.append(base + k + 1)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var cam: Camera2D = Camera2D.new()
	add_child(cam)
	for m: int in range(3):
		mode = m
		queue_redraw()
		for i: int in range(30):
			await get_tree().process_frame
		var sum: float = 0.0
		var objs: float = 0.0
		for i: int in range(30):
			await get_tree().process_frame
			sum += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			objs += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		_log("режим %d (0 пусто, 1 807 полигонов, 2 один меш): draw calls %.1f, объекты %.1f" % [m, sum / 30.0, objs / 30.0])
	_log("ГОТОВО")

func _log(s: String) -> void:
	print(s)
	lines.append(s)
	var f: FileAccess = FileAccess.open(RESULT_PATH, FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()

func _draw() -> void:
	if mode == 1:
		for p: Array in polys:
			draw_colored_polygon(p[0] as PackedVector2Array, p[1] as Color)
	elif mode == 2:
		draw_mesh(mesh, null)
