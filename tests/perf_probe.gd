extends Node
## Проба производительности: запускает игру, ставит несколько башен, стартует волны и не даёт игре
## остановиться на уведомлениях. Запуск: run_scene на res://tests/perf_probe.tscn с speed = true
## (профайлер называет самые дорогие функции). Одинаковый запуск до и после правки даёт сравнимые цифры.
## В саму игру ничего не добавляет.

const GAME_SCENE: PackedScene = preload("res://scenes/gameplay/graybox_vertical_slice.tscn")
const BUILDINGS: Array = [
	[Vector2(-170, -60), 163], [Vector2(-170, 90), 163], [Vector2(170, -70), 163],
	[Vector2(170, 100), 153], [Vector2(0, -190), 151], [Vector2(0, 200), 163],
	[Vector2(-250, 10), 163], [Vector2(250, 20), 163], [Vector2(-90, -250), 163],
	[Vector2(100, 260), 163],
]

var game: GrayboxVerticalSlice = null

func _ready() -> void:
	game = GAME_SCENE.instantiate() as GrayboxVerticalSlice
	add_child(game)
	await get_tree().process_frame
	var base_pos: Vector2 = game.base.position
	for entry: Array in BUILDINGS:
		var cell: Vector2i = game._cell_from_position(base_pos + (entry[0] as Vector2))
		game._restore_building({"building_id": int(entry[1]), "cell_x": cell.x, "cell_y": cell.y, "health": 80.0, "upgrade_level": 0})
	game.base.health = 1000000.0
	game._on_intro_confirmed()

func _process(_delta: float) -> void:
	if is_instance_valid(game) and game.notice_open:
		game._on_notice_confirmed()
