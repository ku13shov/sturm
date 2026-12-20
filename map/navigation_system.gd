class_name NavigationSystem
extends RefCounted

const MapGridType = preload("res://map/map_grid.gd")

const DIRECTIONS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
	Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)
]

var grid: RefCounted

func _init(map_grid: RefCounted) -> void:
	grid = map_grid

func get_neighbours(cell: Vector2i, buildings_passable: bool = false) -> Array[Vector2i]:
	var neighbours: Array[Vector2i] = []
	for direction: Vector2i in DIRECTIONS:
		var candidate: Vector2i = cell + direction
		if not is_walkable(candidate, buildings_passable):
			continue
		if direction.x != 0 and direction.y != 0:
			if not is_walkable(cell + Vector2i(direction.x, 0), buildings_passable) or not is_walkable(cell + Vector2i(0, direction.y), buildings_passable):
				continue
		neighbours.append(candidate)
	return neighbours

func is_walkable(cell: Vector2i, buildings_passable: bool = false) -> bool:
	if buildings_passable:
		return grid.is_walkable_ignoring_buildings(cell)
	return grid.is_walkable(cell)

const CELL_COUNT: int = MapGridType.WIDTH * MapGridType.HEIGHT
## Те же 8 направлений и в том же порядке, что DIRECTIONS (порядок задаёт, какой из равных путей выберет поиск).
const STEP_X: Array[int] = [1, -1, 0, 0, 1, 1, -1, -1]
const STEP_Y: Array[int] = [0, 0, 1, -1, 1, -1, 1, -1]
const MAX_CACHED_PATHS: int = 512

## Проходимость клеток одним массивом: пересчитывается только когда у сетки выросла version.
var _walk_cache: PackedByteArray = PackedByteArray()
## Та же проходимость, но здания не препятствие (слой движения original_lite: только скалы).
var _walk_cache_no_buildings: PackedByteArray = PackedByteArray()
var _walk_version: int = -1
## Готовые пути на текущую версию сетки: жуки одной волны стартуют из одних и тех же клеток.
var _path_cache: Dictionary = {}

func _sync_with_grid() -> void:
	var version: int = grid.version
	if version == _walk_version and _walk_cache.size() == CELL_COUNT and _walk_cache_no_buildings.size() == CELL_COUNT:
		return
	_walk_version = version
	_path_cache.clear()
	_walk_cache.resize(CELL_COUNT)
	_walk_cache_no_buildings.resize(CELL_COUNT)
	for cell_y: int in MapGridType.HEIGHT:
		for cell_x: int in MapGridType.WIDTH:
			var cell: Vector2i = Vector2i(cell_x, cell_y)
			var index: int = cell_y * MapGridType.WIDTH + cell_x
			_walk_cache[index] = 1 if grid.is_walkable(cell) else 0
			_walk_cache_no_buildings[index] = 1 if grid.is_walkable_ignoring_buildings(cell) else 0

@warning_ignore("integer_division")
func find_path(start: Vector2i, goal: Vector2i, buildings_passable: bool = false) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	if not grid.is_valid_cell(start) or not grid.is_valid_cell(goal):
		return path
	if start == goal:
		path.append(start)
		return path
	_sync_with_grid()
	var width: int = MapGridType.WIDTH
	var height: int = MapGridType.HEIGHT
	var start_index: int = start.y * width + start.x
	var goal_index: int = goal.y * width + goal.x
	var cache_key: int = (start_index * CELL_COUNT + goal_index) * 2 + (1 if buildings_passable else 0)
	if _path_cache.has(cache_key):
		path.assign(_path_cache[cache_key] as Array)
		return path
	var walk_cache: PackedByteArray = _walk_cache_no_buildings if buildings_passable else _walk_cache
	# Поиск в ширину на индексах клеток. Результат тот же, что у прежней версии на Dictionary:
	# родитель клетки это первый, кто её обнаружил, поэтому ранний выход при находке цели путь не меняет.
	var came_from: PackedInt32Array = PackedInt32Array()
	came_from.resize(CELL_COUNT)
	came_from.fill(-1)
	var frontier: PackedInt32Array = PackedInt32Array()
	frontier.resize(CELL_COUNT)
	var head: int = 0
	var tail: int = 1
	frontier[0] = start_index
	came_from[start_index] = start_index
	var found: bool = false
	while head < tail and not found:
		var current: int = frontier[head]
		head += 1
		var current_x: int = current % width
		var current_y: int = current / width
		for direction: int in 8:
			var next_x: int = current_x + STEP_X[direction]
			var next_y: int = current_y + STEP_Y[direction]
			if next_x < 0 or next_x >= width or next_y < 0 or next_y >= height:
				continue
			var next_index: int = next_y * width + next_x
			if walk_cache[next_index] == 0:
				continue
			if direction >= 4:
				# Диагональ: срезать угол нельзя, обе соседние по оси клетки должны быть проходимы.
				if walk_cache[current_y * width + next_x] == 0 or walk_cache[next_y * width + current_x] == 0:
					continue
			if came_from[next_index] != -1:
				continue
			came_from[next_index] = current
			if next_index == goal_index:
				found = true
				break
			frontier[tail] = next_index
			tail += 1
	if came_from[goal_index] != -1:
		var cursor: int = goal_index
		while cursor != start_index:
			path.append(Vector2i(cursor % width, cursor / width))
			cursor = came_from[cursor]
		path.append(start)
		path.reverse()
	if _path_cache.size() >= MAX_CACHED_PATHS:
		_path_cache.clear()
	_path_cache[cache_key] = path.duplicate()
	return path

## Есть ли прямая видимость между клетками: все клетки линии Брезенхема проходимы (стартовая не проверяется).
## Диагональный шаг между двумя заблокированными клетками считается преградой (угол срезать нельзя),
## так же, как в get_neighbours.
func has_line_of_sight(from_cell: Vector2i, to_cell: Vector2i, buildings_passable: bool = false) -> bool:
	var x: int = from_cell.x
	var y: int = from_cell.y
	var delta_x: int = absi(to_cell.x - x)
	var delta_y: int = absi(to_cell.y - y)
	var step_x: int = 1 if x < to_cell.x else -1
	var step_y: int = 1 if y < to_cell.y else -1
	var error: int = delta_x - delta_y
	while x != to_cell.x or y != to_cell.y:
		var previous: Vector2i = Vector2i(x, y)
		var doubled: int = 2 * error
		var moved_x: bool = false
		var moved_y: bool = false
		if doubled > -delta_y:
			error -= delta_y
			x += step_x
			moved_x = true
		if doubled < delta_x:
			error += delta_x
			y += step_y
			moved_y = true
		if moved_x and moved_y:
			if not is_walkable(previous + Vector2i(step_x, 0), buildings_passable) or not is_walkable(previous + Vector2i(0, step_y), buildings_passable):
				return false
		if not is_walkable(Vector2i(x, y), buildings_passable):
			return false
	return true

## Ближайшая проходимая клетка к заданной (поиск кольцами до max_radius клеток).
## На найденном кольце выбирается клетка, ближайшая к prefer (обычно клетка жука), то есть с его стороны.
## Если проходимых клеток рядом нет, возвращает Vector2i(-1, -1).
func nearest_walkable_cell(cell: Vector2i, max_radius: int, prefer: Vector2i, buildings_passable: bool = false) -> Vector2i:
	if is_walkable(cell, buildings_passable):
		return cell
	for radius: int in range(1, max_radius + 1):
		var best: Vector2i = Vector2i(-1, -1)
		var best_distance: float = INF
		for offset_y: int in range(-radius, radius + 1):
			for offset_x: int in range(-radius, radius + 1):
				if maxi(absi(offset_x), absi(offset_y)) != radius:
					continue
				var candidate: Vector2i = cell + Vector2i(offset_x, offset_y)
				if not is_walkable(candidate, buildings_passable):
					continue
				var distance: float = Vector2(candidate - prefer).length_squared()
				if distance < best_distance:
					best_distance = distance
					best = candidate
		if best != Vector2i(-1, -1):
			return best
	return Vector2i(-1, -1)
