extends Node2D
## Крупное превью станции исследования: сверху ур.2 (100%), снизу ур.3 (25%).


func _ready() -> void:
	var size: Vector2 = get_viewport_rect().size
	var shown: Array = [[2, 1.0], [3, 0.2]]
	for i: int in shown.size():
		var v := ResearchStationVisual.new()
		v.game_width_px = size.x * 0.96
		v.position = Vector2(size.x * 0.5, size.y * (0.36 + 0.48 * i))
		add_child(v)
		v.set_level(shown[i][0])
		v.health_ratio = shown[i][1]
