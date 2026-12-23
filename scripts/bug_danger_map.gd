class_name BugDangerMap
extends RefCounted
## Карта опасности башен V()/HA() из оригинала (задание 031a, правка 031a-fix).
## Для каждой запитанной башни с огневой мощью > 0 её мощь добавляется клеткам, центр которых
## не дальше range_px() от центра башни на карте (круг), если отрезок от башни до клетки
## (25 шагов, как в оригинале) не упирается в скалу или другое здание.
## Отличие от оригинала: рельефа высот у нас нет, поэтому линию блокируют только скалы (ядро) и здания.

const LINE_STEPS: int = 25
## Масштаб единиц оригинала для отрезка прямой (как 5024 в HA()).
const CELL_UNITS: int = 5024

var width: int = 0
var height: int = 0
var version: int = 0
var _danger: PackedInt32Array = PackedInt32Array()

## sources: Array[Dictionary] с ключами:
##   "cell": Vector2i (клетка башни — начало луча),
##   "center": Vector2 (центр башни на карте; если нет — центр клетки),
##   "range_px": float (радиус опасности в px, как range_px() башни),
##   "power": int/float (огневая мощь), "owner": Variant (id башни),
##   "powered": bool (необязательно; false — башня обесточена и опасности не даёт).
## is_rock: Callable(cell) -> bool (ядро скалы).
## cell_owner: Callable(cell) -> Variant (id здания на клетке или -1, если клетка свободна).
## cell_center: Callable(cell) -> Vector2 (центр клетки в тех же координатах, что и "center";
##              если не задан — (cell + 0.5) * MapGrid.CELL_SIZE).
func rebuild(map_width: int, map_height: int, sources: Array, is_rock: Callable, cell_owner: Callable, cell_center: Callable = Callable()) -> void:
	width = maxi(map_width, 0)
	height = maxi(map_height, 0)
	_danger.resize(width * height)
	_danger.fill(0)
	if width <= 0 or height <= 0:
		version += 1
		return
	var cell_size: float = float(MapGrid.CELL_SIZE)
	for source_value: Variant in sources:
		if not (source_value is Dictionary):
			continue
		var source: Dictionary = source_value as Dictionary
		if not bool(source.get("powered", true)):
			continue
		var power: int = int(round(float(source.get("power", 0))))
		if power <= 0:
			continue
		var range_px: float = float(source.get("range_px", 0.0))
		if range_px <= 0.0:
			continue
		var origin: Vector2i = source.get("cell", Vector2i.ZERO) as Vector2i
		var center: Vector2 = _cell_center_of(origin, cell_center, cell_size)
		var center_variant: Variant = source.get("center", null)
		if center_variant is Vector2:
			center = center_variant as Vector2
		var owner: Variant = source.get("owner", -1)
		var range_sq: float = range_px * range_px + 0.001
		# Координаты центра могут быть в любой системе (локальные px карты со своим origin),
		# поэтому проверяем клетки всей карты: 64×64 на пересчёт дешёвые.
		for y: int in range(height):
			for x: int in range(width):
				var target: Vector2i = Vector2i(x, y)
				var target_center: Vector2 = _cell_center_of(target, cell_center, cell_size)
				var offset: Vector2 = target_center - center
				if offset.x * offset.x + offset.y * offset.y > range_sq:
					continue
				if not _line_clear(origin, target, owner, is_rock, cell_owner):
					continue
				_danger[y * width + x] += power
	version += 1

func danger_at(cell: Vector2i) -> int:
	if cell.x < 0 or cell.y < 0 or cell.x >= width or cell.y >= height:
		return 0
	return _danger[cell.y * width + cell.x]

func _cell_center_of(cell: Vector2i, cell_center: Callable, cell_size: float) -> Vector2:
	if cell_center.is_valid():
		return cell_center.call(cell) as Vector2
	return Vector2(float(cell.x) + 0.5, float(cell.y) + 0.5) * cell_size

func _line_clear(origin: Vector2i, target: Vector2i, owner: Variant, is_rock: Callable, cell_owner: Callable) -> bool:
	var origin_x_units: int = origin.x * CELL_UNITS
	var origin_y_units: int = origin.y * CELL_UNITS
	var dx_units: int = (target.x - origin.x) * CELL_UNITS
	var dy_units: int = (target.y - origin.y) * CELL_UNITS
	for step: int in range(1, LINE_STEPS + 1):
		var sample_x_units: int = origin_x_units
		var sample_y_units: int = origin_y_units
		if dx_units != 0:
			sample_x_units = step * dx_units / LINE_STEPS + origin_x_units
		if dy_units != 0:
			sample_y_units = step * dy_units / LINE_STEPS + origin_y_units
		var cell: Vector2i = Vector2i(sample_x_units / CELL_UNITS, sample_y_units / CELL_UNITS)
		if is_rock.is_valid() and bool(is_rock.call(cell)):
			return false
		if cell_owner.is_valid():
			var other: Variant = cell_owner.call(cell)
			if other is int and int(other) >= 0 and other != owner:
				return false
			if other != null and not (other is int) and str(other) != "" and other != owner:
				return false
	return true
