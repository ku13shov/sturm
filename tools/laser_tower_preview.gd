extends Node2D
## Тестовая сцена: три лазерные башни 3 уровня (100 / 60 / 25 % HP) стреляют по точке справа внизу.
## Нужна только для проверки вида; в игре не используется, можно удалить.

const TOWER: PackedScene = preload("res://scenes/graybox/graybox_laser_tower.tscn")

var _towers: Array[Node2D] = []
var _t := 0.0
var _next_shot := 0.4


func _ready() -> void:
	var cam := Camera2D.new()
	cam.position = Vector2(60.0, 60.0)
	cam.zoom = Vector2(0.8, 0.8)
	add_child(cam)
	var healths: Array[float] = [125.0, 70.0, 25.0]
	for i: int in 3:
		var tw: Node2D = TOWER.instantiate() as Node2D
		tw.set("upgrade_level", 2)
		tw.set("combat_enabled", false)
		tw.position = Vector2(-300.0 + 300.0 * float(i), 0.0)
		add_child(tw)
		tw.set("health", healths[i])
		tw.emit_signal("health_changed", healths[i], 125.0)
		_towers.append(tw)


func _process(delta: float) -> void:
	_t += delta
	if _t >= _next_shot:
		_next_shot += 0.7
		for tw: Node2D in _towers:
			var v: Variant = tw.get("laser_visual")
			if v != null:
				(v as LaserTowerVisual).play_shot(tw.global_position + Vector2(170.0, 150.0))
