class_name GrayboxVerticalSlice
extends Node2D

const BUG_SCENE: PackedScene = preload("res://scenes/graybox/graybox_bug.tscn")
const TOWER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_tower.tscn")
const ENERGY_STATION_SCENE: PackedScene = preload("res://scenes/graybox/graybox_energy_station.tscn")
const SOLDIER_DEFENDER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_soldier_defender.tscn")
const LASER_TOWER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_laser_tower.tscn")
const PLASMA_TOWER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_plasma_tower.tscn")
const RADAR_TOWER_SCENE: PackedScene = preload("res://scenes/graybox/graybox_radar_tower.tscn")
const BEACON_SCENE: PackedScene = preload("res://scenes/graybox/graybox_beacon.tscn")
const CENTRAL_BASE_TEMPLATE_SCENE: PackedScene = preload("res://scenes/graybox/graybox_central_base_template.tscn")
const ROCK_FORMATION_SCENE: PackedScene = preload("res://scenes/map/rock_formation.tscn")
const BUILD_PALETTE_SUPPORTED_IDS: Array[int] = BUILDING_REGISTRY.PALETTE_IDS
const BALANCE: Dictionary = preload("res://data/game_balance.gd").GRAYBOX
const BUILDING_REGISTRY: Script = preload("res://data/building_registry.gd")
const DEBUG_MENU_TYPE: Script = preload("res://scripts/ui/debug_menu.gd")
const SPAWN_SIDE_PLANNER_TYPE: Script = preload("res://scripts/spawn_side_planner.gd")
const TEMPORARY_TOWER_COST: int = BALANCE["tower_cost"]
const WAVE_GENERATOR_SCRIPT: Script = preload("res://scripts/wave_generator.gd")
## Генератор волн (026/029): 25 циклов по 5 волн = 125 волн, победа после 125-й.
## Строки 4-8 (flying_shooter, queen, venom_bug, hidden_bug, sand_worm) включаются после
## воздушных целей, скрытности/радара и подземелья; пока босс после цикла 4 — максимальная
## доступная строка (acid_ram, 73).
const CYCLES_TOTAL: int = 25
const AVAILABLE_BUG_ROWS: Array[int] = [0, 1, 2, 3]
const REPAIR_COST_PER_HP: float = 3.0
const REPAIR_RATE_HP_PER_SECOND: float = 2.0
const FIRE_TOWER_ID: int = 153
const ENERGY_STATION_ID: int = 151
## Центр ромба основания энергостанции в кадре выше центра занятой зоны (у платформы солдат совпадает), поэтому узел опущен.
const ENERGY_STATION_DROP_PX: float = 18.0
const RESEARCH_STATION_ID: int = 175
## Как у энергостанции: основание арта ниже центра занятых клеток 2x2.
const RESEARCH_STATION_DROP_PX: float = 18.0
## Лазерная башня 1x1, как солдаты: узел стоит в центре клетки. Сдвиг вида и пятна земли вниз задан в GrayboxLaserTower (VISUAL_DROP_PX, DECAL_DROP_PX).
const LASER_TOWER_ID: int = 157
const LASER_TOWER_DROP_PX: float = 0.0
const CENTRAL_BASE_ID: int = 155
const SOLDIERS_ID: int = 163
const SUPPORTED_BUILDING_IDS: Array[int] = BUILDING_REGISTRY.PLAYABLE_IDS
const GRID_ORIGIN: Vector2 = Vector2(32.0, 32.0)
const MAP_GRID_TYPE = preload("res://map/map_grid.gd")
const NAVIGATION_SYSTEM_TYPE = preload("res://map/navigation_system.gd")
const SAVE_PATH: String = "user://sturmtrupp_survival_save.json"
## Сохранение и загрузка отключены (решение пользователя 2026-12-04). Вернуть = true: код цел.
const SAVE_ENABLED: bool = false
const SAVE_TEMP_PATH: String = "user://sturmtrupp_survival_save.tmp"
const SAVE_BACKUP_PATH: String = "user://sturmtrupp_survival_save.bak"
const SMALL_CONSTRUCTION_TIME: float = 2.0
const LARGE_CONSTRUCTION_TIME: float = 3.0
const END_SCREEN_SCENE: PackedScene = preload("res://scenes/ui/end_screen.tscn")
## Пауза между гибелью базы / последнего жука и экраном итогов — чтобы успеть это увидеть.
const END_SCREEN_DELAY: float = 2.0
## Поражение (база пала): ждём дольше, пока идёт сцена гибели базы с осколками.
const BASE_LOSS_DELAY: float = 3.0
## Сколько убитых жуков нужно для звания 0, 1, 2, 3.
const RANK_THRESHOLDS: Array[int] = [0, 10, 18, 43]

@onready var base: GrayboxBase = $Playfield/Entities/CentralBase
@onready var towers: Node2D = $Playfield/Entities/Towers
@onready var enemies: Node2D = $Playfield/Entities/Enemies
@onready var credits_label: Label = get_node_or_null("HUD/Credits")
@onready var selected_label: Label = get_node_or_null("HUD/SelectedBuilding")
@onready var tower_info_label: Label = get_node_or_null("HUD/TowerInfo")
@onready var upgrade_button: Button = get_node_or_null("HUD/UpgradeButton")
@onready var repair_button: Button = get_node_or_null("HUD/RepairButton")
@onready var sell_button: Button = get_node_or_null("HUD/SellButton")
@onready var build_button: Button = get_node_or_null("HUD/BuildButton")
@onready var cancel_build_button: Button = $PlacementCancelButton
@onready var building_151_button: Button = get_node_or_null("HUD/Building151Button")
@onready var building_153_button: Button = get_node_or_null("HUD/Building153Button")
@onready var building_155_button: Button = get_node_or_null("HUD/Building155Button")
@onready var building_picker: OptionButton = get_node_or_null("HUD/BuildingPicker")
@onready var build_preview: Polygon2D = $Playfield/Entities/BuildPreview
@onready var wave_label: Label = get_node_or_null("HUD/Wave")
@onready var next_wave_button: Button = get_node_or_null("HUD/NextWaveButton")
@onready var pause_button: Button = $PauseTouchButton
@onready var actions_button: Button = $ActionsTouchButton
@onready var progression_notice: Control = $ProgressionNotice
@onready var notice_message: Label = $ProgressionNotice/Center/Card/Margin/Box/Scroll/TextMargin/Message
@onready var notice_scroll: ScrollContainer = $ProgressionNotice/Center/Card/Margin/Box/Scroll
@onready var notice_confirm_button: Button = $ProgressionNotice/Center/Card/Margin/Box/ConfirmButton
@onready var status_label: Label = get_node_or_null("HUD/Status")
@onready var save_button: Button = get_node_or_null("HUD/SaveButton")
@onready var load_button: Button = get_node_or_null("HUD/LoadButton")
@onready var wave_manager: GrayboxWaveManager = $WaveManager
@onready var base_bar: ProgressBar = get_node_or_null("HUD/BaseHealth")
@onready var attack_marker: Label = $Playfield/MiniMap/AttackMarker
@onready var minimap_viewport: ColorRect = $Playfield/MiniMap/ViewportRect
@onready var minimap_base_marker: ColorRect = $Playfield/MiniMap/BaseMarker
@onready var entities: Node2D = $Playfield/Entities
@onready var hover_debug_radii: GrayboxHoverDebug = $Playfield/Entities/HoverDebugRadii
@onready var playfield: Control = $Playfield
@onready var fog_mask: ColorRect = $Playfield/FogOfWarMask
@onready var minimap_control: Control = $Playfield/MiniMap
var fps_label: Label
## UI-1 (U2): скин и раскладка HUD; тревога миникарты горит, пока идёт атака жуков (с wave_started до wave_cleared).
var hud_skin: HudSkin
## UI-1 (U4): карточка выбранного здания или базы, создаётся кодом, данные обновляются в _update_action_buttons().
var building_card: BuildingCard
var settings_popup: SettingsPopup
## UI-1 (U4b): окно «Дополнительные действия» карточками, создаётся кодом.
var actions_popup: ActionsPopup
var attack_alarm_active: bool = false
var debug_button: Button
var debug_menu: DEBUG_MENU_TYPE
var debug_fog_row: Button
var debug_spawn_row: DEBUG_MENU_TYPE.DebugCycleRow
var debug_bug_row: DEBUG_MENU_TYPE.DebugCycleRow
var debug_level_row: DEBUG_MENU_TYPE.DebugCycleRow
var debug_boss_row: DEBUG_MENU_TYPE.DebugToggleRow
var debug_count_row: DEBUG_MENU_TYPE.DebugCycleRow
var debug_distance_row: DEBUG_MENU_TYPE.DebugCycleRow
var debug_rocks_row: DEBUG_MENU_TYPE.DebugToggleRow
var debug_selection_label: Label
var debug_selection_cooldown: float = 0.0
var debug_build_buttons: Dictionary = {}
## P1 (PERF_PLAN): экран замеров для снятия скриншотов на устройстве. Только отладка, на игру не влияет.
var debug_perf_row: DEBUG_MENU_TYPE.DebugToggleRow
var debug_perf_log_row: DEBUG_MENU_TYPE.DebugToggleRow
var debug_perf_log_info_label: Label
var debug_dust_row: DEBUG_MENU_TYPE.DebugToggleRow
## P3-диагностика: кнопка по кругу прячет по одной группе объектов (только отрисовка, логика игры не меняется),
## чтобы по панели замеров увидеть, сколько draw calls и FPS стоит каждая группа.
var debug_groups_row: DEBUG_MENU_TYPE.DebugCycleRow
## Защита 035: счётчик отменённых дальних выстрелов по базе (лог + строка «Замеров»).
var far_shots_cancelled: int = 0
var debug_far_shots_label: Label
## 034: строка «Замеров» со сторонами спавна и счётчиками созданных жуков по ним.
var debug_spawn_sides_label: Label
var debug_hide_mode: int = 0
var debug_hide_cooldown: float = 0.0
const DEBUG_HIDE_LABELS: Array[String] = [
	"всё видно", "без жуков", "без солдат ур.1-2", "без бункеров (ур.3)", "без прочих зданий",
	"без камешков", "без скал", "без декораций", "без тумана", "без земли",
	"без свечений солдат", "без барьеров ур.2", "без полосок и свечений тумбы",
	"без свечений жуков", "без теней жуков", "низкое разрешение (432 px)",
	"без щитов (купола)",
]
## Метка сборки: показывается в панели замеров, чтобы на телефоне было видно, какая версия установлена.
const PERF_BUILD_TAG: String = "036d + Compatibility 2026-12-29"
## Запись замеров (036): раз в 5 с строка в perf_log.csv, только вручную кнопкой в «Замерах».
const PERF_LOG_PATH: String = "user://perf_log.csv"
## 036b: на Android user:// — внутренняя папка приложения (/data/data/<pkg>/files), её не видит файловый менеджер.
## Поэтому сначала пробуем Download, затем внешнюю папку Android/data/<pkg>/files, и только потом user://.
const PERF_LOG_INTERVAL: float = 5.0
var perf_log_actual_path: String = PERF_LOG_PATH
var perf_log_rows: int = 0
const PERF_LOG_SECTIONS: Array[String] = [
	"process", "жуки", "жуки ИИ", "жуки путь", "жуки визуал", "жуки глубина",
	"башни", "башни визуал", "башни прицел", "башни выстрел",
	"снаряды", "щиты", "купол щита", "купол отрисовка", "база", "земля",
	"миникарта", "HUD", "HUD карточка", "метки", "туман", "эффекты", "волны",
	"стройка", "исследования", "замеры", "отладка",
]
var perf_log_recording: bool = false
var perf_log_file: FileAccess
var perf_log_timer: float = 0.0
var perf_log_elapsed: float = 0.0
var perf_log_frames: int = 0
var perf_log_process_sum_ms: float = 0.0
var perf_log_process_max_ms: float = 0.0
var perf_log_physics_sum_ms: float = 0.0
var perf_log_section_sums: Dictionary = {}
var perf_log_section_samples: int = 0
var perf_counters_cache: Dictionary = {}
## 036: счётчики и сигналы считаются инкрементально (бюджет узлов на кадр), без пиков на сотни мс.
var perf_signals_count: int = 0
var _perf_obj_scan_nodes: Array[Node] = []
var _perf_obj_scan_next: Array[int] = []
var _perf_obj_scan_acc: Dictionary = {}
var _perf_obj_scan_started: bool = false
var _perf_sig_scan_nodes: Array[Node] = []
var _perf_sig_scan_next: Array[int] = []
var _perf_sig_scan_acc: int = 0
var _perf_sig_scan_started: bool = false
## Сохранённый режим масштабирования окна: нужен, чтобы режим 15 мог вернуть нативное разрешение.
var debug_saved_scale_mode: int = -1
var perf_stats_label: Label
var perf_stats_enabled: bool = false
var perf_stats_cooldown: float = 0.0
var perf_worst_frame_ms: float = 0.0
var perf_process_sum_ms: float = 0.0
var perf_process_max_ms: float = 0.0
var perf_physics_sum_ms: float = 0.0
var perf_physics_max_ms: float = 0.0
var perf_sample_count: int = 0
var rock_debug_overlay: RockDebugOverlay
var debug_cell_diamond_enabled: bool = false
## Индекс режима спавна: 0 = случайно, 1..8 = фиксированная сторона (см. DEBUG_SPAWN_LABELS).
var debug_spawn_mode: int = 0
const DEBUG_SPAWN_LABELS: Array[String] = ["СЛУЧАЙНО", "ВЕРХ", "ВЕРХ-ПРАВО", "ПРАВО", "НИЗ-ПРАВО", "НИЗ", "НИЗ-ЛЕВО", "ЛЕВО", "ВЕРХ-ЛЕВО"]
const DEBUG_SPAWN_DIRECTIONS: Array[Vector2] = [Vector2(0, -1), Vector2(1, -1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(-1, 1), Vector2(-1, 0), Vector2(-1, -1)]
const DEBUG_BUG_IDS: Array[int] = [70, 71, 72, 73, 74, 75, 76, 77, 78]
const DEBUG_LEVEL_LABELS: Array[String] = ["0", "5", "10", "15", "20"]
const DEBUG_LEVEL_VALUES: Array[int] = [0, 5, 10, 15, 20]
const DEBUG_COUNT_LABELS: Array[String] = ["1", "3", "5"]
const DEBUG_COUNT_VALUES: Array[int] = [1, 3, 5]
const DEBUG_DISTANCE_LABELS: Array[String] = ["150", "250", "400"]
const DEBUG_DISTANCE_VALUES: Array[float] = [150.0, 250.0, 400.0]
const DEBUG_SPAWN_FAN_OFFSET: float = 30.0
const DEBUG_SPAWN_WALKABLE_RADIUS: int = 16
var debug_bug_index: int = 0
var debug_level_index: int = 0
var debug_bug_is_boss: bool = false
var debug_count_index: int = 0
var debug_distance_index: int = 0
var fog_reveal_infinite: bool = false
@onready var test_hud_panel: Control = $TestHUD

const FOG_MASK_SIZE: int = 64
const FOG_MASK_UPDATE_INTERVAL: float = 0.25
var fog_mask_image: Image
var fog_mask_texture: ImageTexture
var fog_mask_rebuild_cooldown: float = 0.0
## Подпись источников света последней пересборки (позиции и радиусы): при совпадении маска не пересчитывается.
var fog_mask_signature: PackedFloat32Array = PackedFloat32Array()
var fog_mask_signature_valid: bool = false

@onready var pause_menu: Control = $PauseMenu
@onready var pause_menu_status: Label = $PauseMenu/Center/Card/Margin/Box/Status
@onready var pause_stats: Label = $PauseMenu/Center/Card/Margin/Box/StatsPlate/Stats
@onready var commander_intro: Control = $CommanderIntro
@onready var intro_confirm_button: Button = $CommanderIntro/Dialog/ConfirmButton
@onready var build_palette_popup: BuildPalettePopup = $BuildPalettePopup
@onready var credits_text: Label = $Playfield/CreditsBadge/CreditsText

var grid: MapGrid
var navigation: NavigationSystem
var credits: int = BALANCE["starting_credits"]
var score: int = 0
var enemy_kills: int = 0
var survival_started_at: int = 0
var spawn_counter: int = 0
var game_over: bool = false
## Статистика забега для экрана итогов.
var play_time: float = 0.0
var towers_built: int = 0
var towers_lost: int = 0
var end_screen_pending: bool = false
var end_screen: EndScreen
var selected_building_id: int = SOLDIERS_ID
var selected_tower: GrayboxTower
var base_selected: bool = false
var build_mode: bool = false
var build_cursor_position: Vector2 = Vector2.ZERO
var placement_preview_cell: Vector2i = Vector2i(-1, -1)
var placement_preview_valid: bool = false
var game_paused: bool = false
var intro_pending: bool = true
var build_picker_open: bool = false
var building_action_panel_active: bool = false
var pending_build_cell: Vector2i = Vector2i(-1, -1)
var pending_build_screen_position: Vector2 = Vector2.ZERO
var pointer_is_down: bool = false
## Тап вне окна закрыл его: остаток этого же касания (эмулированная мышь, drag, отпускание) не должен ничего выбирать на карте.
var pointer_swallow: bool = false
var pointer_swallow_until_ms: int = 0
var pointer_dragged: bool = false
var pointer_start_position: Vector2 = Vector2.ZERO
var pointer_last_position: Vector2 = Vector2.ZERO
var pointer_can_pan: bool = false
var touch_drag_started: bool = false
var map_zoom: float = 1.0
const MIN_MAP_ZOOM: float = 0.75
const MAX_MAP_ZOOM: float = 1.5
const PAN_DRAG_THRESHOLD: float = 10.0
# Keep camera, fog and minimap bounds aligned with the playable grid.
# The grid is 64 x 32 px, so its half-extent is 1024 px; the previous
# presentation multiplier let the camera travel into non-buildable space.
const MAP_PRESENTATION_SCALE: float = 1.0
const MAP_HALF_EXTENT: Vector2 = Vector2(float(MapGrid.WIDTH) * MapGrid.CELL_SIZE * 0.5 * MAP_PRESENTATION_SCALE, float(MapGrid.HEIGHT) * MapGrid.CELL_SIZE * 0.5 * MAP_PRESENTATION_SCALE)
const EDGE_INDICATOR_MARGIN: float = 18.0
const FOG_BASE_RADIUS_PIXELS: float = 340.0
const FOG_BUILDING_RADIUS_PIXELS: float = 300.0
var selected_action: String = "1"
## Дополнительные действия в порядке карточек (id → название); раньше брались из скрытого ActionPicker.
const ACTION_NAMES: Dictionary = {
	1: "Разведывательный полёт",
	2: "Быстрый ремонт",
	3: "Бомба",
	4: "Быстрая смерть",
	5: "Парализующие лучи",
	6: "Ядовитый газ",
	7: "Суперщит",
	8: "Неразрушимость",
	9: "Бонус радиуса",
	10: "Экстремальная сила",
	11: "Оглушительные лучи",
	12: "Интеллигентная бомба",
}
## Исследования станции 175 (018): логика в ResearchSystem, меню ResearchPopup. Бонусы лежат в башнях/базе отдельно от базовых характеристик.
var research: ResearchSystem = ResearchSystem.new()
var research_popup: ResearchPopup
var research_speed: float = 1.0
const RESEARCH_POPUP_REFRESH_INTERVAL: float = 0.2
var _research_popup_refresh_accum: float = 0.0
var action_active_until: float = 0.0
var experience: int = 0
var rank: int = 0
var base_upgrade_level: int = 1
## Модернизация базы идёт на площадке стройки: {site, elapsed, duration, level_set}. Пусто, когда не идёт.
var base_upgrade_state: Dictionary = {}
var debug_base_hp_step: int = 0
var debug_base_attacked: bool = false
var debug_base_view_level: int = 1
var debug_base_hp_row: DEBUG_MENU_TYPE.DebugCycleRow
var debug_fast_build_row: DEBUG_MENU_TYPE.DebugToggleRow
var debug_research_row: DEBUG_MENU_TYPE.DebugToggleRow
var debug_base_attack_row: DEBUG_MENU_TYPE.DebugToggleRow
var debug_base_view_row: DEBUG_MENU_TYPE.DebugCycleRow
var debug_shield_copy_button: Button
var debug_bug_shot_copy_button: Button
var action_charges: Dictionary = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0, 8: 0, 9: 0, 10: 0, 11: 0, 12: 0}
var unlocked_action_ids: Array[int] = []
var unlocked_building_ids: Array[int] = BUILDING_REGISTRY.INITIAL_IDS.duplicate()
## Достигнутый уровень по каждому типу здания (building_id -> 1..3). Сбрасывается в начале партии.
var max_level_reached: Dictionary = {}
## Выбранный в палитре уровень будущего здания (1..3). Имеет смысл, пока тип открыт до этого уровня.
var selected_build_level: int = 1
var notice_queue: Array[String] = []
var notice_open: bool = false
var tower_cells: Dictionary = {}
var tower_footprints: Dictionary = {}
var construction_states: Dictionary = {}
var repair_states: Dictionary = {}
var spawn_points: Array[Vector2] = []
var active_spawn_position: Vector2 = Vector2.ZERO
## 029b: стороны спавна по стадиям оригинала. Точки сторон фиксированы на всю партию.
var spawn_planner = SPAWN_SIDE_PLANNER_TYPE.new()
var side_spawn_positions: Array[Vector2] = []
var spawn_side_markers: Array[Label] = []
var _marker_sides_visible: Array[bool] = [false, false, false, false]
var _current_wave_side_plan: Array = []
var _current_wave_side_counts: Array[int] = []
## 034-fix: сторона босса в текущей волне (главная) или -1, если волна без босса.
var _current_wave_boss_side: int = -1
## 034: сколько жуков волны уже создано с каждой стороны (0 — верх, 1 — право, 2 — низ, 3 — лево).
var _current_wave_spawned_counts: Array[int] = [0, 0, 0, 0]
## 031b: лидеры групп текущей волны (group_id -> GrayboxBug) для последователей.
var _wave_group_leaders: Dictionary = {}
const SIDE_NAMES_RU: Array[String] = ["сверху", "справа", "снизу", "слева"]
const COMMANDER_NEW_SIDE_LINE: String = "Внимание! Существа могут атаковать с нового направления."
const SPAWN_MARGIN: float = 48.0
## 034: точка стороны на краю по оси базы, смещение вдоль края в клетках в пределах ±6 от оси базы.
const SPAWN_AXIS_OFFSET_CELLS: float = 6.0
## Разброс точки спавна волны как в оригинале (C.java:4247-4250): ±4096 при клетке 8192 = ±0.5 клетки по обеим осям.
const WAVE_SPAWN_SPREAD_PX: float = MapGrid.CELL_SIZE * 0.5
## 031b: свой разброс точки следования последователя относительно точки пути лидера (не в одну точку).
const WAVE_FOLLOW_SPREAD_PX: float = 40.0
const BUG_TARGET_RADIUS: float = 90.0
## Уже выбранную башню жук не бросает, пока она в радиусе BUG_TARGET_RADIUS * BUG_TARGET_HOLD_FACTOR и не осталась
## позади него дальше чем на BUG_TARGET_HOLD_MARGIN (иначе на границе радиуса жук метался бы между башней и базой).
const BUG_TARGET_HOLD_FACTOR: float = 1.6
const BUG_TARGET_HOLD_MARGIN: float = 48.0

func _update_continue_button() -> void:
	if not SAVE_ENABLED:
		return
	var best_data: Dictionary = _read_valid_save(SAVE_PATH)
	if best_data.is_empty():
		best_data = _read_valid_save(SAVE_BACKUP_PATH)
	var has_save: bool = not best_data.is_empty()
	load_button.disabled = not has_save
	load_button.text = "Продолжить" if has_save else "Продолжить (нет сохранения)"
	if has_save:
		var wave_state: Variant = best_data.get("wave_state", {})
		if wave_state is Dictionary and int((wave_state as Dictionary).get("wave_number", 0)) > 0:
			load_button.text = "Продолжить • атака %d" % int((wave_state as Dictionary).get("wave_number", 0))
	load_button.tooltip_text = "Загрузить последнюю сохранённую игру" if has_save else "Сначала сохраните игру"

func _read_valid_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parser: JSON = JSON.new()
	var parse_error: Error = parser.parse(file.get_as_text())
	file.close()
	if parse_error != OK or not parser.data is Dictionary:
		return {}
	var data: Dictionary = parser.data as Dictionary
	return data if _validate_save_data(data).is_empty() else {}

func _capture_save_data() -> Dictionary:
	var tower_data: Array[Dictionary] = []
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if not is_instance_valid(tower):
			continue
		var cell_variant: Variant = tower_cells.get(tower, null)
		if not cell_variant is Vector2i:
			continue
		var cell: Vector2i = cell_variant as Vector2i
		tower_data.append({
			"building_id": tower.building_id,
			"cell_x": cell.x,
			"cell_y": cell.y,
			"health": tower.health,
			"upgrade_level": tower.upgrade_level
		})
	var charge_data: Dictionary = {}
	for action_id: int in action_charges.keys():
		charge_data[str(action_id)] = int(action_charges[action_id])
	var enemy_data: Array[Dictionary] = []
	for enemy_node: Node in enemies.get_children():
		var enemy: GrayboxBug = enemy_node as GrayboxBug
		if is_instance_valid(enemy) and not enemy.is_dying:
			enemy_data.append(enemy.save_state())
	var save_data: Dictionary = {
		"version": 2,
		"credits": credits,
		"score": score,
		"enemy_kills": enemy_kills,
		"experience": experience,
		"rank": rank,
		"play_time": play_time,
		"towers_built": towers_built,
		"towers_lost": towers_lost,
		"base_upgrade_level": base_upgrade_level,
		"base_health": base.health,
		"base_defense": base.defense,
		"base_shield": base.shield_points,
		"base_invulnerability_remaining": base.get_invulnerability_remaining(),
		"fog_reveal_remaining": maxf(action_active_until - Time.get_ticks_msec() / 1000.0, 0.0),
		"unlocked_action_ids": unlocked_action_ids,
		"action_charges": charge_data,
		"researched": research.done,
		"unlocked_building_ids": unlocked_building_ids,
		"buildings": tower_data,
		"enemies": enemy_data,
		"wave_state": wave_manager.save_state()
	}
	return save_data

func _save_game() -> void:
	if not SAVE_ENABLED:
		return
	# Забег закончен — прежнее сохранение остаётся как есть и не перезаписывается.
	if game_over:
		return
	var save_data: Dictionary = _capture_save_data()
	var save_file: FileAccess = FileAccess.open(SAVE_TEMP_PATH, FileAccess.WRITE)
	if save_file == null:
		_update_hud("Не удалось сохранить игру")
		return
	save_file.store_string(JSON.stringify(save_data))
	save_file.flush()
	var write_error: Error = save_file.get_error()
	save_file.close()
	if write_error != OK:
		_update_hud("Ошибка записи сохранения (%d)" % write_error)
		return
	if FileAccess.file_exists(SAVE_PATH):
		if FileAccess.file_exists(SAVE_BACKUP_PATH):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_BACKUP_PATH))
		var backup_error: Error = DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE_PATH), ProjectSettings.globalize_path(SAVE_BACKUP_PATH))
		if backup_error != OK:
			_update_hud("Не удалось защитить предыдущее сохранение (%d)" % backup_error)
			return
	var rename_error: Error = DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE_TEMP_PATH), ProjectSettings.globalize_path(SAVE_PATH))
	if rename_error != OK:
		_update_hud("Не удалось завершить сохранение (%d)" % rename_error)
		return
	_update_hud("Игра сохранена • контрольная точка атаки %d" % wave_manager.wave_number)
	_update_continue_button()

func _load_game() -> void:
	if not SAVE_ENABLED:
		return
	_update_continue_button()
	if load_button.disabled:
		_update_hud("Нет сохранения для продолжения")
		return
	if not FileAccess.file_exists(SAVE_PATH):
		if _try_load_backup():
			return
		_update_hud("Сохранение не найдено")
		return
	var save_file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if save_file == null:
		_update_hud("Не удалось открыть сохранение")
		return
	var parser: JSON = JSON.new()
	var parse_error: Error = parser.parse(save_file.get_as_text())
	var parsed: Variant = parser.data if parse_error == OK else null
	save_file.close()
	if not parsed is Dictionary:
		if _try_load_backup():
			return
		_update_hud("Сохранение повреждено")
		return
	var save_data: Dictionary = parsed as Dictionary
	var validation_message: String = _validate_save_data(save_data)
	if not validation_message.is_empty():
		if _try_load_backup():
			return
		_update_hud(validation_message)
		return
	_apply_save_data(save_data)
	_update_hud("Продолжение загружено • атака %d" % wave_manager.wave_number)
	_update_continue_button()

func _validate_save_data(data: Dictionary) -> String:
	var save_version: int = int(data.get("version", 1))
	if save_version < 1 or save_version > 2:
		return "Версия сохранения не поддерживается"
	for key: String in ["credits", "score", "enemy_kills", "experience", "rank", "base_upgrade_level"]:
		if data.has(key) and not (data[key] is int or data[key] is float):
			return "Сохранение повреждено: неверное поле %s" % key
	var buildings_value: Variant = data.get("buildings", [])
	if not buildings_value is Array:
		return "Сохранение повреждено: список зданий неверен"
	for building_value: Variant in buildings_value as Array:
		if not building_value is Dictionary:
			return "Сохранение повреждено: запись здания неверна"
		var building_data: Dictionary = building_value as Dictionary
		for key: String in ["building_id", "cell_x", "cell_y"]:
			if not building_data.has(key) or not (building_data[key] is int or building_data[key] is float):
				return "Сохранение повреждено: у здания нет поля %s" % key
		var building_id: int = int(building_data["building_id"])
		if not SUPPORTED_BUILDING_IDS.has(building_id):
			return "Сохранение содержит неизвестный тип здания"
		var cell_x: int = int(building_data["cell_x"])
		var cell_y: int = int(building_data["cell_y"])
		if cell_x < 0 or cell_x >= MapGrid.WIDTH or cell_y < 0 or cell_y >= MapGrid.HEIGHT:
			return "Сохранение содержит координаты здания вне карты"
		if building_data.has("health") and not (building_data["health"] is int or building_data["health"] is float):
			return "Сохранение повреждено: здоровье здания неверно"
		if building_data.has("upgrade_level") and not (building_data["upgrade_level"] is int or building_data["upgrade_level"] is float):
			return "Сохранение повреждено: уровень здания неверен"
	if save_version >= 2:
		var enemies_value: Variant = data.get("enemies", [])
		if not enemies_value is Array:
			return "Сохранение повреждено: список врагов неверен"
		for enemy_value: Variant in enemies_value as Array:
			if not enemy_value is Dictionary:
				return "Сохранение повреждено: запись врага неверна"
			var enemy_data: Dictionary = enemy_value as Dictionary
			for key: String in ["enemy_id", "x", "y", "health"]:
				if not enemy_data.has(key) or not (enemy_data[key] is int or enemy_data[key] is float):
					return "Сохранение повреждено: у врага нет поля %s" % key
			var enemy_id: int = int(enemy_data["enemy_id"])
			if not GameBalance.ENEMY_PROFILES.has(enemy_id):
				return "Сохранение содержит неизвестный тип врага"
			if float(enemy_data["health"]) <= 0.0:
				return "Сохранение содержит уничтоженного врага"
			if enemy_data.has("level") and not (enemy_data["level"] is int or enemy_data["level"] is float):
				return "Сохранение повреждено: уровень врага неверен"
			var saved_path_value: Variant = enemy_data.get("path", [])
			if not saved_path_value is Array:
				return "Сохранение содержит некорректный маршрут врага"
			for point_value: Variant in saved_path_value as Array:
				if not point_value is Dictionary:
					return "Сохранение содержит некорректную точку маршрута"
				var point_data: Dictionary = point_value as Dictionary
				if not (point_data.get("x", null) is int or point_data.get("x", null) is float) or not (point_data.get("y", null) is int or point_data.get("y", null) is float):
					return "Сохранение содержит координату маршрута неверного типа"
		if not data.get("wave_state", {}) is Dictionary:
			return "Сохранение повреждено: состояние волн неверно"
	return ""

func _try_load_backup() -> bool:
	if not FileAccess.file_exists(SAVE_BACKUP_PATH):
		return false
	var backup_file: FileAccess = FileAccess.open(SAVE_BACKUP_PATH, FileAccess.READ)
	if backup_file == null:
		return false
	var backup_parser: JSON = JSON.new()
	var backup_parse_error: Error = backup_parser.parse(backup_file.get_as_text())
	var backup_parsed: Variant = backup_parser.data if backup_parse_error == OK else null
	backup_file.close()
	if not backup_parsed is Dictionary:
		return false
	var backup_data: Dictionary = backup_parsed as Dictionary
	if not _validate_save_data(backup_data).is_empty():
		return false
	_apply_save_data(backup_data)
	_update_hud("Основное сохранение повреждено — загружена резервная копия")
	return true

func _apply_save_data(save_data: Dictionary) -> void:
	credits = clampi(int(save_data.get("credits", credits)), 0, 999999999)
	score = maxi(int(save_data.get("score", score)), 0)
	enemy_kills = maxi(int(save_data.get("enemy_kills", score)), 0)
	play_time = maxf(float(save_data.get("play_time", 0.0)), 0.0)
	towers_built = maxi(int(save_data.get("towers_built", 0)), 0)
	towers_lost = maxi(int(save_data.get("towers_lost", 0)), 0)
	rank = clampi(int(save_data.get("rank", rank)), 0, 12)
	experience = enemy_kills
	base_upgrade_level = clampi(int(save_data.get("base_upgrade_level", base_upgrade_level)), 1, 3)
	if is_instance_valid(base):
		base.set_visual_level(base_upgrade_level)
	base.defense = maxf(float(save_data.get("base_defense", base.defense)), 0.0)
	base.health = clampf(float(save_data.get("base_health", base.health)), 1.0, base.max_health)
	base.health_changed.emit(base.health, base.max_health)
	base.shield_points = maxf(float(save_data.get("base_shield", 0.0)), 0.0)
	base.set_invulnerable(float(save_data.get("base_invulnerability_remaining", 0.0)))
	_set_fog_revealed(float(save_data.get("fog_reveal_remaining", 0.0)))
	unlocked_action_ids.clear()
	var saved_action_ids: Variant = save_data.get("unlocked_action_ids", [])
	if saved_action_ids is Array:
		for action_value: Variant in saved_action_ids as Array:
			var action_id: int = int(action_value)
			if action_id >= 1 and action_id <= 12 and not unlocked_action_ids.has(action_id):
				unlocked_action_ids.append(action_id)
	for action_id: int in range(1, 13):
		action_charges[action_id] = 0
	var saved_charges: Variant = save_data.get("action_charges", {})
	if saved_charges is Dictionary:
		for action_key: Variant in (saved_charges as Dictionary).keys():
			var charge_id: int = int(action_key)
			if charge_id >= 1 and charge_id <= 12:
				action_charges[charge_id] = clampi(int((saved_charges as Dictionary)[action_key]), 0, 999)
	var saved_research: Variant = save_data.get("researched", {})
	research.restore(saved_research)
	unlocked_building_ids.clear()
	var saved_building_unlocks: Variant = save_data.get("unlocked_building_ids", BUILDING_REGISTRY.INITIAL_IDS)
	if saved_building_unlocks is Array:
		for building_value: Variant in saved_building_unlocks as Array:
			var building_id: int = int(building_value)
			if SUPPORTED_BUILDING_IDS.has(building_id) and not unlocked_building_ids.has(building_id):
				unlocked_building_ids.append(building_id)
	if unlocked_building_ids.is_empty():
		unlocked_building_ids = BUILDING_REGISTRY.INITIAL_IDS.duplicate()
	_clear_saved_buildings()
	var saved_buildings: Variant = save_data.get("buildings", [])
	if saved_buildings is Array:
		for building_value: Variant in saved_buildings as Array:
			if building_value is Dictionary:
				_restore_building(building_value as Dictionary)
	_apply_research_bonuses()
	var restored_wave_enemy_count: int = 0
	var saved_enemies: Variant = save_data.get("enemies", [])
	if saved_enemies is Array:
		for enemy_value: Variant in saved_enemies as Array:
			if enemy_value is Dictionary:
				var enemy_data: Dictionary = enemy_value as Dictionary
				if _restore_enemy(enemy_data) and bool(enemy_data.get("registered_with_wave", false)):
					restored_wave_enemy_count += 1
	var saved_wave_state: Variant = save_data.get("wave_state", {})
	if saved_wave_state is Dictionary:
		wave_manager.restore_state(saved_wave_state as Dictionary, restored_wave_enemy_count)
	else:
		wave_manager.start()
	# 029b: расписание сторон спавна восстанавливается из того же сида, что и волны.
	_setup_spawn_planner(wave_manager.wave_seed)
	if wave_manager.running and wave_manager.wave_number >= 1 and wave_manager.wave_number <= wave_manager.wave_counts.size():
		_apply_wave_side_plan(wave_manager.wave_number, wave_manager.wave_counts[wave_manager.wave_number - 1])
	_update_building_picker_unlocks()
	_refresh_progression_ui()

func _clear_saved_buildings() -> void:
	for enemy_node: Node in enemies.get_children():
		enemies.remove_child(enemy_node)
		enemy_node.queue_free()
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if is_instance_valid(tower):
			_cancel_shield_mount(tower)
			towers.remove_child(tower)
			tower.queue_free()
	_cancel_shield_mount(base)
	selected_tower = null
	base_selected = false
	tower_cells.clear()
	tower_footprints.clear()
	_invalidate_bug_danger_map()
	grid = MAP_GRID_TYPE.new()
	navigation = NAVIGATION_SYSTEM_TYPE.new(grid)
	_occupy_base_cells()
	grid.set_occupied(_cell_from_position(Vector2(300.0, 270.0)), true)

func _restore_building(building_data: Dictionary) -> void:
	var building_id: int = int(building_data.get("building_id", FIRE_TOWER_ID))
	var cell: Vector2i = Vector2i(int(building_data.get("cell_x", 0)), int(building_data.get("cell_y", 0)))
	if not SUPPORTED_BUILDING_IDS.has(building_id) or not grid.is_buildable(cell):
		return
	var tower: GrayboxTower = _scene_for_building(building_id).instantiate() as GrayboxTower
	tower.building_id = building_id
	tower.position = _building_world_position(cell, building_id)
	tower.z_index = 5
	towers.add_child(tower)
	_apply_cell_diamond_debug(tower)
	tower.destroyed.connect(_on_tower_destroyed.bind(tower))
	tower_cells[tower] = cell
	grid.set_occupied(cell, true)
	tower.restore_saved_state(float(building_data.get("health", tower.max_health)), int(building_data.get("upgrade_level", 0)))
	_apply_research_bonus_to_tower(tower)
	_invalidate_bug_danger_map()

func _restore_enemy(enemy_data: Dictionary) -> bool:
	var enemy_id: int = int(enemy_data.get("enemy_id", 70))
	if not GameBalance.ENEMY_PROFILES.has(enemy_id):
		return false
	var enemy: GrayboxBug = BUG_SCENE.instantiate() as GrayboxBug
	enemy.enemy_id = enemy_id
	enemy.level = maxi(int(enemy_data.get("level", 0)), 0)
	enemy.position = Vector2(float(enemy_data.get("x", 0.0)), float(enemy_data.get("y", 0.0)))
	enemy.set_target(base)
	# Те же провайдеры, что у жуков при спавне: выбор цели, путь в обход скал и версия сетки.
	enemy.set_target_provider(Callable(self, "_target_for_bug"))
	enemy.set_path_provider(Callable(self, "_path_for_bug").bind(enemy))
	enemy.set_grid_version_provider(Callable(self, "_grid_version"))
	_apply_bug_ai_mode(enemy)
	enemy.registered_with_wave = bool(enemy_data.get("registered_with_wave", false))
	var saved_path_data: Variant = enemy_data.get("path", [])
	var saved_path: Array[Vector2] = []
	if saved_path_data is Array:
		for point_value: Variant in saved_path_data as Array:
			if point_value is Dictionary:
				var point_data: Dictionary = point_value as Dictionary
				saved_path.append(Vector2(float(point_data.get("x", 0.0)), float(point_data.get("y", 0.0))))
	if saved_path.is_empty():
		saved_path = _path_to_base(enemy.position, enemy)
	elif GameBalance.BUG_AI_MODE == GameBalance.BUG_AI_MODE_LITE:
		_base_goal_cell_for(enemy, _clamped_start_cell(enemy.position))
	enemy.set_path(saved_path)
	enemy.far_shot_cancelled.connect(_on_bug_far_shot_cancelled)
	enemy.died.connect(_on_bug_died.bind(bool(enemy_data.get("registered_with_wave", false)), enemy))
	enemies.add_child(enemy)
	enemy.restore_saved_state(enemy_data)
	return true

func _setup_debug_controls() -> void:
	debug_button = Button.new()
	debug_button.name = "DebugTouchButton"
	debug_button.position = Vector2(8.0, 670.0)
	debug_button.size = Vector2(104.0, 40.0)
	debug_button.text = "ДЕБАГ"
	debug_button.z_index = 2600
	debug_button.pressed.connect(_on_debug_button_pressed)
	add_child(debug_button)

	var menu: DEBUG_MENU_TYPE = DEBUG_MENU_TYPE.new()
	debug_menu = menu
	menu.bottom_y = debug_button.position.y - 10.0
	add_child(menu)
	var close_button: Button = menu.get_node("Root/Header/CloseButton") as Button
	if close_button != null:
		close_button.pressed.connect(_on_debug_button_pressed)

	var game_tab: VBoxContainer = menu.add_tab("Игра")
	menu.add_button(game_tab, "+5000 ДЕНЕГ", _on_debug_add_money_pressed)
	debug_fog_row = menu.add_button(game_tab, "РАСКРЫТЬ ТУМАН НАВСЕГДА", _on_debug_fog_pressed)
	debug_spawn_row = menu.add_cycle(game_tab, "СПАВН", DEBUG_SPAWN_LABELS, debug_spawn_mode, _on_debug_spawn_pressed)
	debug_bug_row = menu.add_cycle(game_tab, "ЖУК", _debug_bug_labels(), debug_bug_index, _on_debug_bug_pressed)
	debug_level_row = menu.add_cycle(game_tab, "УРОВЕНЬ", DEBUG_LEVEL_LABELS, debug_level_index, _on_debug_level_pressed)
	debug_boss_row = menu.add_toggle(game_tab, "БОСС", debug_bug_is_boss, _on_debug_boss_pressed)
	debug_count_row = menu.add_cycle(game_tab, "КОЛИЧЕСТВО", DEBUG_COUNT_LABELS, debug_count_index, _on_debug_count_pressed)
	debug_distance_row = menu.add_cycle(game_tab, "ДИСТАНЦИЯ ОТ БАЗЫ", DEBUG_DISTANCE_LABELS, debug_distance_index, _on_debug_distance_pressed)
	menu.add_button(game_tab, "СОЗДАТЬ ЖУКА", _on_debug_create_bug_pressed)
	debug_rocks_row = menu.add_toggle(game_tab, "Скалы: след и блоки", rock_debug_overlay != null and rock_debug_overlay.visible, _on_debug_rocks_pressed)
	_setup_debug_bug_shot_rows(menu, game_tab)

	var build_tab: VBoxContainer = menu.add_tab("Постр.")
	debug_selection_label = menu.add_info_label(build_tab)
	debug_selection_label.text = _debug_selection_text()
	debug_fast_build_row = menu.add_toggle(build_tab, "Мгновенная стройка", debug_fast_build, _on_debug_building_action.bind(0))
	var upgrade_row_button: Button = menu.add_button(build_tab, "Модернизация (беспл.)", _on_debug_building_action.bind(1))
	debug_build_buttons[1] = upgrade_row_button
	var hp_row_button: Button = menu.add_button(build_tab, "HP: 100 / 60 / 25%", _on_debug_building_action.bind(2))
	debug_build_buttons[2] = hp_row_button
	var destroy_row_button: Button = menu.add_button(build_tab, "Разрушить", _on_debug_building_action.bind(3))
	debug_build_buttons[3] = destroy_row_button
	debug_research_row = menu.add_toggle(build_tab, "Исследование x20", research_speed > 1.0, _on_debug_building_action.bind(4))

	var shield_tab: VBoxContainer = menu.add_tab("Щит")
	_setup_debug_shield_tab(menu, shield_tab)

	var perf_tab: VBoxContainer = menu.add_tab("Замеры")
	debug_perf_row = menu.add_toggle(perf_tab, "Замеры FPS", perf_stats_enabled, _on_debug_perf_pressed)
	debug_perf_log_row = menu.add_toggle(perf_tab, "Запись в perf_log.csv", perf_log_recording, _on_debug_perf_log_pressed)
	menu.add_button(perf_tab, "Копировать perf_log в буфер", _on_debug_perf_copy_pressed)
	debug_perf_log_info_label = menu.add_info_label(perf_tab)
	_update_perf_log_info()
	debug_dust_row = menu.add_toggle(perf_tab, "Пыль и дымка", _debug_dust_effects_enabled(), _on_debug_dust_pressed)
	debug_groups_row = menu.add_cycle(perf_tab, "Скрыть", DEBUG_HIDE_LABELS, debug_hide_mode, _on_debug_groups_pressed)
	debug_far_shots_label = menu.add_info_label(perf_tab)
	_update_far_shots_label()
	debug_spawn_sides_label = menu.add_info_label(perf_tab)
	_update_spawn_sides_label()

	var base_tab: VBoxContainer = menu.add_tab("База")
	debug_base_hp_row = menu.add_cycle(base_tab, "HP базы", ["100%", "60%", "25%"], debug_base_hp_step, _on_debug_base_hp_pressed)
	menu.add_button(base_tab, "Разрушить", _on_debug_base_destroy_pressed)
	menu.add_button(base_tab, "Посадка модуля", _on_debug_base_landing_pressed)
	menu.add_button(base_tab, "Модернизация (беспл.)", _on_debug_base_upgrade_pressed)
	debug_base_attack_row = menu.add_toggle(base_tab, "Атакую", debug_base_attacked, _on_debug_base_attack_pressed)
	debug_base_view_row = menu.add_cycle(base_tab, "Вид уровня", ["1", "2", "3"], debug_base_view_level - 1, _on_debug_base_view_pressed)

	menu.select_tab(0)

var debug_fast_build: bool = false

func _debug_dust_effects_enabled() -> bool:
	var dust_layer: MapDustLayer = entities.get_node_or_null("DustLayer") as MapDustLayer
	return dust_layer != null and dust_layer.effects_enabled

func _debug_selection_text() -> String:
	if base_selected and is_instance_valid(base):
		return "Выбрано: Центральная база, ур. %d" % base_upgrade_level
	if is_instance_valid(selected_tower):
		var tower: GrayboxTower = selected_tower
		var title: String
		if BUILDING_REGISTRY.profile(tower.building_id).is_empty():
			title = "id %d" % tower.building_id
		else:
			title = BUILDING_REGISTRY.display_name(tower.building_id)
		return "Выбрано: %s, ур. %d" % [title, tower.upgrade_level + 1]
	return "Выбрано: ничего"

## Вкладка «Щит»: 12 ползунков (группы large, tower, laser, base × ширина, высота, смещение Y) и сброс/копия.
func _setup_debug_shield_tab(menu: DEBUG_MENU_TYPE, tab: VBoxContainer) -> void:
	var group_titles: Dictionary = {"large": "2x2 (энерго / исслед.)", "tower": "Солдаты", "laser": "Лазерная башня", "base": "База"}
	var rows: Array[Dictionary] = [
		{"key": "width", "title": "ширина", "min": 0.5, "max": 2.0, "step": 0.01, "decimals": 2},
		{"key": "height", "title": "высота", "min": 0.4, "max": 4.0, "step": 0.01, "decimals": 2},
		{"key": "y", "title": "смещ. Y", "min": -150.0, "max": 150.0, "step": 1.0, "decimals": 0},
	]
	menu.shield_sliders.clear()
	for group: String in ShieldDome.FIT_GROUPS:
		menu.add_header(tab, String(group_titles.get(group, group)))
		var cfg: Dictionary = ShieldDome.get_fit(group)
		for row: Dictionary in rows:
			var key: String = String(row["key"])
			var slider: HSlider = menu.add_slider_row(tab, String(row["title"]), float(row["min"]), float(row["max"]), float(row["step"]), float(cfg.get(key, 0.0)), int(row["decimals"]), _on_shield_fit_changed.bind(group, key))
			slider.drag_ended.connect(_on_shield_fit_drag_ended.bind(group))
			menu.shield_sliders.append(slider)
	menu.add_button(tab, "Сбросить", _on_debug_shield_reset_pressed)
	debug_shield_copy_button = menu.add_button(tab, "Копировать", _on_debug_shield_copy_pressed)

func _debug_shield_fit_text() -> String:
	var lines: PackedStringArray = PackedStringArray()
	for group: String in ShieldDome.FIT_GROUPS:
		var cfg: Dictionary = ShieldDome.get_fit(group)
		lines.append("%s: width %.2f height %.2f y %.0f" % [group, float(cfg.get("width", 0.0)), float(cfg.get("height", 0.0)), float(cfg.get("y", 0.0))])
	return "\n".join(lines)

func _on_shield_fit_changed(value: float, group: String, key: String) -> void:
	ShieldDome.set_fit_value(group, key, value)
	_apply_shield_fit_to_all()

func _on_debug_shield_reset_pressed() -> void:
	ShieldDome.reset_fit()
	var index: int = 0
	for group: String in ShieldDome.FIT_GROUPS:
		var cfg: Dictionary = ShieldDome.get_fit(group)
		for key: String in ["width", "height", "y"]:
			if index < debug_menu.shield_sliders.size():
				debug_menu.set_slider_value(debug_menu.shield_sliders[index], float(cfg.get(key, 0.0)))
			index += 1
	_apply_shield_fit_to_all()
	print(_debug_shield_fit_text())

func _on_debug_shield_copy_pressed() -> void:
	var text: String = _debug_shield_fit_text()
	DisplayServer.clipboard_set(text)
	print(text)
	if is_instance_valid(debug_shield_copy_button):
		var button: Button = debug_shield_copy_button
		button.text = "СКОПИРОВАНО"
		get_tree().create_timer(1.2).timeout.connect(func() -> void:
			if is_instance_valid(button):
				button.text = "Копировать")

func _on_shield_fit_drag_ended(_value_changed: bool, group: String) -> void:
	var cfg: Dictionary = ShieldDome.get_fit(group)
	print("shield fit %s: width=%.2f height=%.2f y=%.1f" % [group, float(cfg.get("width", 0.0)), float(cfg.get("height", 0.0)), float(cfg.get("y", 0.0))])

func _apply_shield_fit_to_all() -> void:
	if is_instance_valid(base) and base.shield_dome != null:
		base.shield_dome.refresh_fit()
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if is_instance_valid(tower) and tower.shield_dome != null:
			tower.shield_dome.refresh_fit()

## Вкладка «Игра»: живые высоты попадания выстрелов жуков (база / башни), значения читаются в момент выстрела.
func _setup_debug_bug_shot_rows(menu: DEBUG_MENU_TYPE, tab: VBoxContainer) -> void:
	menu.add_header(tab, "ВЫСТРЕЛ ЖУКА: ВЫСОТЫ")
	menu.bug_shot_sliders.clear()
	var base_slider: HSlider = menu.add_slider_row(tab, "цель: база", 0.0, 200.0, 1.0, GameBalance.bug_shot_base_hit_lift, 0, _on_bug_shot_lift_changed.bind("base"))
	var tower_slider: HSlider = menu.add_slider_row(tab, "цель: здания", 0.0, 120.0, 1.0, GameBalance.bug_shot_tower_hit_lift, 0, _on_bug_shot_lift_changed.bind("tower"))
	base_slider.drag_ended.connect(_on_bug_shot_lift_drag_ended.bind("base"))
	tower_slider.drag_ended.connect(_on_bug_shot_lift_drag_ended.bind("tower"))
	menu.bug_shot_sliders.append(base_slider)
	menu.bug_shot_sliders.append(tower_slider)
	menu.add_button(tab, "Сбросить высоты", _on_debug_bug_shot_reset_pressed)
	debug_bug_shot_copy_button = menu.add_button(tab, "Копировать высоты", _on_debug_bug_shot_copy_pressed)

func _debug_bug_shot_text() -> String:
	return "bug shot lifts: base %.0f tower %.0f" % [GameBalance.bug_shot_base_hit_lift, GameBalance.bug_shot_tower_hit_lift]

func _on_bug_shot_lift_changed(value: float, which: String) -> void:
	if which == "base":
		GameBalance.bug_shot_base_hit_lift = value
	else:
		GameBalance.bug_shot_tower_hit_lift = value

func _on_bug_shot_lift_drag_ended(_value_changed: bool, _which: String) -> void:
	print(_debug_bug_shot_text())

func _on_debug_bug_shot_reset_pressed() -> void:
	GameBalance.reset_bug_shot_heights()
	if debug_menu.bug_shot_sliders.size() >= 2:
		debug_menu.set_slider_value(debug_menu.bug_shot_sliders[0], GameBalance.bug_shot_base_hit_lift)
		debug_menu.set_slider_value(debug_menu.bug_shot_sliders[1], GameBalance.bug_shot_tower_hit_lift)
	print(_debug_bug_shot_text())

func _on_debug_bug_shot_copy_pressed() -> void:
	var text: String = _debug_bug_shot_text()
	DisplayServer.clipboard_set(text)
	print(text)
	if is_instance_valid(debug_bug_shot_copy_button):
		var button: Button = debug_bug_shot_copy_button
		button.text = "СКОПИРОВАНО"
		get_tree().create_timer(1.2).timeout.connect(func() -> void:
			if is_instance_valid(button):
				button.text = "Копировать высоты")

func _on_debug_building_action(action: int) -> void:
	if action == 4:
		research_speed = 1.0 if research_speed > 1.0 else 20.0
		if is_instance_valid(debug_research_row):
			debug_research_row.set_value(research_speed > 1.0)
		return
	if action == 0:
		debug_fast_build = not debug_fast_build
		if is_instance_valid(debug_fast_build_row):
			debug_fast_build_row.set_value(debug_fast_build)
		return
	var button: Button = debug_build_buttons.get(action) as Button
	if not is_instance_valid(selected_tower):
		if is_instance_valid(button):
			var base_text: String = String(button.get_meta("base_text", button.text))
			button.text = "НЕТ ВЫБОРА"
			get_tree().create_timer(1.2).timeout.connect(func() -> void:
				if is_instance_valid(button):
					button.text = base_text)
		return
	match action:
		1:
			if not construction_states.has(selected_tower) and selected_tower.upgrade_level < selected_tower.max_upgrade_level:
				_start_construction(selected_tower, true)
		2:
			var ratio: float = selected_tower.health / maxf(selected_tower.max_health, 1.0)
			var next: float = 0.6 if ratio > 0.6 else (0.25 if ratio > 0.25 else 1.0)
			selected_tower.health = selected_tower.max_health * next
			selected_tower.health_changed.emit(selected_tower.health, selected_tower.max_health)
		3:
			selected_tower.take_damage(selected_tower.max_health + 100000.0)
	_update_tower_info()

	
var debug_hidden_nodes: Array[CanvasItem] = []

func _on_debug_groups_pressed() -> void:
	_restore_debug_hidden()
	debug_hide_mode = (debug_hide_mode + 1) % DEBUG_HIDE_LABELS.size()
	if is_instance_valid(debug_groups_row):
		debug_groups_row.set_index(debug_hide_mode)
	_apply_debug_hide()
	perf_worst_frame_ms = 0.0
	perf_stats_cooldown = 0.0

func _restore_debug_hidden() -> void:
	for item: CanvasItem in debug_hidden_nodes:
		if is_instance_valid(item):
			item.visible = true
	debug_hidden_nodes.clear()
	if debug_saved_scale_mode >= 0:
		get_window().content_scale_mode = debug_saved_scale_mode as Window.ContentScaleMode
		debug_saved_scale_mode = -1

func _debug_hide_item(item: CanvasItem) -> void:
	# Прячем только то, что сейчас видно: узлы, которые игра сама скрыла (например, стройка), не трогаем.
	if is_instance_valid(item) and item.visible:
		item.visible = false
		debug_hidden_nodes.append(item)

func _apply_debug_hide() -> void:
	if debug_hide_mode == 0:
		return
	match debug_hide_mode:
		1:
			_debug_hide_item(enemies)
		2, 3, 4:
			for tower_node: Node in towers.get_children():
				var tower: GrayboxTower = tower_node as GrayboxTower
				if tower == null:
					continue
				var is_soldiers: bool = tower.building_id == 163
				var is_bunker: bool = is_soldiers and tower.upgrade_level >= 2
				if (debug_hide_mode == 2 and is_soldiers and not is_bunker) or (debug_hide_mode == 3 and is_bunker) or (debug_hide_mode == 4 and not is_soldiers):
					_debug_hide_item(tower)
		5:
			_debug_hide_item(entities.get_node_or_null("GroundDetailLayer") as CanvasItem)
		6:
			for child: Node in entities.get_children():
				if child is StaticBody2D:
					_debug_hide_item(child as CanvasItem)
		7:
			_debug_hide_item(entities.get_node_or_null("DecorationLayer") as CanvasItem)
		8:
			_debug_hide_item(fog_mask)
		9:
			_debug_hide_item(entities.get_node_or_null("MarsGround") as CanvasItem)
		10, 11, 12:
			for tower_node: Node in towers.get_children():
				var soldier_tower: GrayboxTower = tower_node as GrayboxTower
				if soldier_tower == null or soldier_tower.building_id != 163:
					continue
				_debug_hide_soldier_parts(soldier_tower, debug_hide_mode)
		13, 14:
			for bug_node: Node in enemies.get_children():
				_debug_hide_bug_parts(bug_node, debug_hide_mode)
		15:
			# Рендер в базовом разрешении 432 px вместо нативных ~1080 px: пикселей примерно в 6 раз меньше.
			# Если FPS в бою резко растёт, узкое место заполнение пикселей (fill-rate), а не скрипты и draw calls.
			if debug_saved_scale_mode < 0:
				debug_saved_scale_mode = int(get_window().content_scale_mode)
				get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
		16:
			# 033: только отрисовка куполов (логика щитов продолжает работать).
			if is_instance_valid(base) and is_instance_valid(base.shield_dome):
				_debug_hide_item(base.shield_dome)
			for tower_node: Node in towers.get_children():
				var shield_tower: GrayboxTower = tower_node as GrayboxTower
				if shield_tower != null and is_instance_valid(shield_tower.shield_dome):
					_debug_hide_item(shield_tower.shield_dome)

## Режимы 13-14: прячет у жуков свечение (GlowAnimatedSprite2D) или тень по силуэту (SilhouetteShadow).
func _debug_hide_bug_parts(node: Node, mode: int) -> void:
	if node is BugSheetVisual8Dir:
		var visual: BugSheetVisual8Dir = node as BugSheetVisual8Dir
		if mode == 13:
			_debug_hide_item(visual.glow_sprite)
		elif mode == 14:
			_debug_hide_item(visual.silhouette_shadow)
		return
	for child: Node in node.get_children():
		_debug_hide_bug_parts(child, mode)

## Режимы 10-12: прячет у зданий солдат свечения солдат, слои барьеров ур.2 или полоски и свечения тумбы.
func _debug_hide_soldier_parts(node: Node, mode: int) -> void:
	if mode == 10 and node.name == "SheetGlow":
		_debug_hide_item(node as CanvasItem)
	elif node is SoldierPad:
		var pad: SoldierPad = node as SoldierPad
		if mode == 11:
			_debug_hide_item(pad._back_layer)
			_debug_hide_item(pad._front_layer)
		elif mode == 12:
			for strip: Sprite2D in pad._strips:
				_debug_hide_item(strip)
			for glow: Sprite2D in pad._glows:
				_debug_hide_item(glow)
	for child: Node in node.get_children():
		_debug_hide_soldier_parts(child, mode)

## Раз в 0,5 с применяет скрытие заново: новые здания и жуки появляются во время игры.
func _tick_debug_hide(delta: float) -> void:
	if debug_hide_mode == 0:
		return
	debug_hide_cooldown -= delta
	if debug_hide_cooldown > 0.0:
		return
	debug_hide_cooldown = 0.5
	_apply_debug_hide()

func _on_debug_dust_pressed() -> void:
	var dust_layer: MapDustLayer = entities.get_node_or_null("DustLayer") as MapDustLayer
	if dust_layer == null:
		return
	dust_layer.set_effects_enabled(not dust_layer.effects_enabled)
	if is_instance_valid(debug_dust_row):
		debug_dust_row.set_value(dust_layer.effects_enabled)

## Детектор для панели замеров: жук дольше STUCK_SECONDS остаётся в радиусе STUCK_RADIUS (в единицах карты)
## от одной точки, хотя до цели далеко, он не парализован и не атакует. Состояние хранится в meta жука.
const STUCK_RADIUS: float = 40.0
const STUCK_SECONDS: float = 5.0

func _perf_stuck_report() -> String:
	var now_ms: int = Time.get_ticks_msec()
	var stuck_count: int = 0
	var detail: String = ""
	for bug_node: Node in enemies.get_children():
		var bug: GrayboxBug = bug_node as GrayboxBug
		if not is_instance_valid(bug) or bug.is_dying:
			continue
		var map_unit: float = maxf(bug.map_scale(), 0.001)
		if not bug.has_meta("stuck_anchor"):
			bug.set_meta("stuck_anchor", bug.global_position)
			bug.set_meta("stuck_anchor_ms", now_ms)
			continue
		var anchor: Vector2 = bug.get_meta("stuck_anchor") as Vector2
		var moved_far: bool = bug.global_position.distance_to(anchor) / map_unit > STUCK_RADIUS
		var target_alive: bool = is_instance_valid(bug.target)
		var distance_to_target: float = bug.global_position.distance_to(bug.target.global_position) / map_unit if target_alive else -1.0
		var waiting_legitimately: bool = (target_alive and distance_to_target <= bug.attack_reach()) or Time.get_ticks_msec() / 1000.0 < bug.paralyzed_until
		if moved_far or waiting_legitimately:
			bug.set_meta("stuck_anchor", bug.global_position)
			bug.set_meta("stuck_anchor_ms", now_ms)
			continue
		if now_ms - int(bug.get_meta("stuck_anchor_ms")) >= int(STUCK_SECONDS * 1000.0):
			stuck_count += 1
			if detail == "":
				var target_name: String = str(bug.target.name) if target_alive else "нет цели"
				detail = "\n  цель %s, до цели %.0f, точка %d/%d, скорость %.0f" % [target_name, distance_to_target, bug.path_index, bug.path_points.size(), bug.velocity.length() / map_unit]
	return "%d%s" % [stuck_count, detail]

func _on_bug_far_shot_cancelled() -> void:
	far_shots_cancelled += 1
	_update_far_shots_label()

func _update_far_shots_label() -> void:
	var text: String = "дальние выстрелы отменены: %d" % far_shots_cancelled
	if is_instance_valid(debug_far_shots_label) and debug_far_shots_label.text != text:
		debug_far_shots_label.text = text

## 034: строка «Замеров» — стороны и доли текущей волны, сколько жуков с каждой создано (создано/план).
func _spawn_sides_debug_text() -> String:
	var prefix: String = "спавн: стороны и счётчики по волне: "
	if debug_spawn_mode > 0:
		return prefix + "дебаг: " + DEBUG_SPAWN_LABELS[debug_spawn_mode].to_lower()
	if _current_wave_side_plan.is_empty():
		return prefix + "—"
	var parts: Array[String] = []
	var sides_in_plan: Array[int] = []
	for index: int in range(_current_wave_side_plan.size()):
		var item: Dictionary = _current_wave_side_plan[index] as Dictionary
		var side: int = clampi(int(item.get("side", spawn_planner.main_side)), 0, SIDE_NAMES_RU.size() - 1)
		sides_in_plan.append(side)
		var percent: int = roundi(float(item.get("share", 0.0)) * 100.0)
		var planned: int = int(_current_wave_side_counts[index]) if index < _current_wave_side_counts.size() else 0
		if _current_wave_boss_side == side:
			planned += 1
		var spawned: int = int(_current_wave_spawned_counts[side]) if side < _current_wave_spawned_counts.size() else 0
		parts.append("%s %d%%%s (%d/%d)" % [SIDE_NAMES_RU[side], percent, _wave_side_boss_marker(side), spawned, planned])
	# Босс на главной стороне, даже если обычные жуки волны идут с другой стороны.
	if _current_wave_boss_side >= 0 and not sides_in_plan.has(_current_wave_boss_side):
		var boss_side: int = clampi(_current_wave_boss_side, 0, SIDE_NAMES_RU.size() - 1)
		var boss_spawned: int = int(_current_wave_spawned_counts[boss_side]) if boss_side < _current_wave_spawned_counts.size() else 0
		parts.append("%s босс (%d/1)" % [SIDE_NAMES_RU[boss_side], boss_spawned])
	return prefix + ", ".join(parts) + " (создано/план)"

func _wave_side_boss_marker(side: int) -> String:
	return " + босс" if _current_wave_boss_side == side else ""

func _wave_has_boss(wave_number: int) -> bool:
	return wave_number > 0 and wave_number % SPAWN_SIDE_PLANNER_TYPE.WAVES_PER_CYCLE == 0

func _update_spawn_sides_label() -> void:
	var text: String = _spawn_sides_debug_text()
	if is_instance_valid(debug_spawn_sides_label) and debug_spawn_sides_label.text != text:
		debug_spawn_sides_label.text = text

func _on_debug_perf_pressed() -> void:
	perf_stats_enabled = not perf_stats_enabled
	if is_instance_valid(debug_perf_row):
		debug_perf_row.set_value(perf_stats_enabled)
	perf_worst_frame_ms = 0.0
	perf_stats_cooldown = 0.0
	PerfSection.set_enabled(perf_stats_enabled or perf_log_recording)
	if is_instance_valid(perf_stats_label):
		perf_stats_label.visible = perf_stats_enabled

func _on_debug_perf_log_pressed() -> void:
	if perf_log_recording:
		_stop_perf_log()
	else:
		_start_perf_log()
	if is_instance_valid(debug_perf_log_row):
		debug_perf_log_row.set_value(perf_log_recording)
	PerfSection.set_enabled(perf_stats_enabled or perf_log_recording)

## 036b: внешняя папка приложения на Android (Android/data/<pkg>/files), доступна приложению без прав.
## Сначала через AndroidRuntime.getExternalFilesDir(null), потом разбор пути user:// как запасной вариант.
func _android_external_files_dir() -> String:
	if not OS.has_feature("android"):
		return ""
	if Engine.has_singleton("AndroidRuntime"):
		var runtime: Variant = Engine.get_singleton("AndroidRuntime")
		if runtime != null:
			var activity: Variant = runtime.getActivity()
			if activity != null:
				var files_dir: Variant = activity.getExternalFilesDir(null)
				if files_dir != null:
					var ext_path: String = str(files_dir.getAbsolutePath())
					if not ext_path.is_empty():
						return ext_path
	var user_dir: String = OS.get_user_data_dir()
	for prefix: String in ["/data/data/", "/data/user/0/", "/data/user_de/0/"]:
		if user_dir.begins_with(prefix):
			var rest: String = user_dir.substr(prefix.length())
			var slash: int = rest.find("/")
			var pkg: String = rest.substr(0, slash) if slash > 0 else rest
			if not pkg.is_empty():
				return "/storage/emulated/0/Android/data/%s/files" % pkg
	return ""

## 036b: путь для записи лога, доступный файловому менеджеру/ПК. На ПК — user:// как раньше.
func _open_perf_log_file() -> FileAccess:
	var candidates: Array[String] = [PERF_LOG_PATH]
	if OS.has_feature("android"):
		candidates.clear()
		# 1) Общая папка Download (на Android 11+ обычно закрыта scoped storage — тогда пропустится).
		candidates.append("/storage/emulated/0/Download/perf_log.csv")
		# 2) Внешняя папка приложения: Android/data/<pkg>/files/perf_log.csv.
		var ext_dir: String = _android_external_files_dir()
		if not ext_dir.is_empty():
			DirAccess.make_dir_recursive_absolute(ext_dir)
			candidates.append(ext_dir.path_join("perf_log.csv"))
		# 3) Внутренняя папка user:// (может быть не видна файловому менеджеру).
		candidates.append(PERF_LOG_PATH)
	for path: String in candidates:
		var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
		if file != null:
			perf_log_actual_path = path
			return file
	perf_log_actual_path = PERF_LOG_PATH
	return null

const PERF_LOG_SHORT_ANDROID_DATA: String = "Android/data"

func _perf_log_short_path() -> String:
	if perf_log_actual_path.begins_with("user://"):
		return "user://"
	if perf_log_actual_path.contains("/Download/"):
		return "Download"
	if perf_log_actual_path.contains("/Android/data/"):
		return PERF_LOG_SHORT_ANDROID_DATA
	return "perf_log.csv"

func _update_perf_log_info() -> void:
	if not is_instance_valid(debug_perf_log_info_label):
		return
	if perf_log_recording:
		debug_perf_log_info_label.text = "лог: %d стр. → %s" % [perf_log_rows, _perf_log_short_path()]
	else:
		debug_perf_log_info_label.text = "лог: выкл"

func _start_perf_log() -> void:
	if perf_log_file != null:
		perf_log_file.close()
	perf_log_file = _open_perf_log_file()
	perf_log_recording = perf_log_file != null
	perf_log_timer = 0.0
	perf_log_elapsed = 0.0
	perf_log_frames = 0
	perf_log_rows = 0
	perf_log_process_sum_ms = 0.0
	perf_log_process_max_ms = 0.0
	perf_log_physics_sum_ms = 0.0
	perf_log_section_sums.clear()
	perf_log_section_samples = 0
	if perf_log_file != null:
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
		var header: PackedStringArray = PackedStringArray(["time_s", "wave", "fps", "process_ms", "process_max_ms", "physics_ms", "render_cpu_ms", "nodes", "objects", "resources", "orphans", "draw_calls"])
		for section_name: String in PERF_LOG_SECTIONS:
			header.append("ms:" + section_name)
		header.append_array(PackedStringArray(["bugs", "projectiles", "effects", "particles", "decals", "tweens", "signals", "shields_installed", "shields_mounting", "shield_domes", "towers", "hide_mode"]))
		perf_log_file.store_line(",".join(header))
		perf_log_file.flush()
		print("[perf_log] запись начата: %s" % perf_log_actual_path)
	_update_perf_log_info()

func _stop_perf_log() -> void:
	if perf_log_file != null:
		perf_log_file.close()
		perf_log_file = null
	perf_log_recording = false
	print("[perf_log] запись остановлена: %s" % perf_log_actual_path)
	_update_perf_log_info()

func _on_debug_perf_copy_pressed() -> void:
	var path: String = perf_log_actual_path if FileAccess.file_exists(perf_log_actual_path) else PERF_LOG_PATH
	if not FileAccess.file_exists(path):
		_update_hud("perf_log.csv ещё не создан — включите запись")
		if is_instance_valid(debug_perf_log_info_label):
			debug_perf_log_info_label.text = "копия: лог ещё не создан"
		return
	var text: String = FileAccess.get_file_as_string(path)
	if text.is_empty():
		_update_hud("perf_log.csv пуст")
		if is_instance_valid(debug_perf_log_info_label):
			debug_perf_log_info_label.text = "копия: лог пуст"
		return
	var lines: PackedStringArray = text.split("\n", false)
	var rows: int = maxi(lines.size() - 1, 0)
	var note: String = "%d строк" % rows
	if lines.size() > 241:
		var tail: Array[String] = [lines[0]]
		for index: int in range(lines.size() - 240, lines.size()):
			tail.append(lines[index])
		text = "\n".join(PackedStringArray(tail)) + "\n"
		note = "последние 240 строк"
	DisplayServer.clipboard_set(text)
	_update_hud("perf_log.csv в буфере: %s" % note)
	if is_instance_valid(debug_perf_log_info_label):
		debug_perf_log_info_label.text = "в буфере: %s" % note

func _write_perf_log_row() -> void:
	if perf_log_file == null:
		return
	var counters: Dictionary = perf_counters_cache if not perf_counters_cache.is_empty() else _perf_counters()
	var frames: float = float(maxi(perf_log_frames, 1))
	var elapsed: float = maxf(perf_log_elapsed, 0.001)
	var sections_samples: float = float(maxi(perf_log_section_samples, 1))
	var row: PackedStringArray = PackedStringArray()
	row.append("%.1f" % play_time)
	row.append(str(wave_manager.wave_number))
	row.append("%.1f" % (float(perf_log_frames) / elapsed))
	row.append("%.2f" % (perf_log_process_sum_ms / frames))
	row.append("%.2f" % perf_log_process_max_ms)
	row.append("%.2f" % (perf_log_physics_sum_ms / frames))
	row.append("%.2f" % RenderingServer.viewport_get_measured_render_time_cpu(get_viewport().get_viewport_rid()))
	row.append(str(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))))
	row.append(str(int(Performance.get_monitor(Performance.OBJECT_COUNT))))
	row.append(str(int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))))
	row.append(str(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))))
	row.append(str(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))))
	for section_name: String in PERF_LOG_SECTIONS:
		row.append("%.2f" % (float(perf_log_section_sums.get(section_name, 0.0)) / sections_samples))
	row.append(str(int(counters.get("жуки", 0))))
	row.append(str(int(counters.get("снаряды", 0))))
	row.append(str(int(counters.get("эффекты", 0))))
	row.append(str(int(counters.get("частицы", 0))))
	row.append(str(int(counters.get("декали", 0))))
	row.append(str(int(counters.get("твины", 0))))
	row.append(str(int(counters.get("сигналы", 0))))
	row.append(str(int(counters.get("щиты_установлено", 0))))
	row.append(str(int(counters.get("щиты_монтаж", 0))))
	row.append(str(int(counters.get("купола", 0))))
	row.append(str(towers.get_child_count()))
	row.append(str(debug_hide_mode))
	perf_log_file.store_line(",".join(row))
	perf_log_file.flush()
	perf_log_rows += 1
	_update_perf_log_info()
	perf_log_timer = 0.0
	perf_log_elapsed = 0.0
	perf_log_frames = 0
	perf_log_process_sum_ms = 0.0
	perf_log_process_max_ms = 0.0
	perf_log_physics_sum_ms = 0.0
	perf_log_section_sums.clear()
	perf_log_section_samples = 0

func _perf_empty_counters() -> Dictionary:
	return {
		"жуки": 0,
		"снаряды": 0,
		"эффекты": 0,
		"частицы": 0,
		"декали": 0,
		"твины": get_tree().get_processed_tweens().size(),
		"сигналы": 0,
		"щиты_установлено": 0,
		"щиты_монтаж": 0,
		"купола": 0,
	}

func _perf_count_node(node: Node, counters: Dictionary) -> void:
	if node is GrayboxBug:
		counters["жуки"] = int(counters["жуки"]) + 1
	elif node is BugProjectile:
		counters["снаряды"] = int(counters["снаряды"]) + 1
	elif node is SoldierDeathFx or node is SoldierPadDeathFx or node is RepairFx or node is ConstructionSiteV2:
		counters["эффекты"] = int(counters["эффекты"]) + 1
	elif node is CPUParticles2D or node is GPUParticles2D:
		counters["частицы"] = int(counters["частицы"]) + 1
	elif node is GroundDecal or node is GroundWear:
		counters["декали"] = int(counters["декали"]) + 1
	elif node is ShieldDome:
		counters["купола"] = int(counters["купола"]) + 1
		var dome: ShieldDome = node as ShieldDome
		if dome.shield != null:
			if dome.shield.is_installed():
				counters["щиты_установлено"] = int(counters["щиты_установлено"]) + 1
			elif dome.shield.is_mounting():
				counters["щиты_монтаж"] = int(counters["щиты_монтаж"]) + 1

## Синхронный снимок счётчиков объектов (без обхода встроенных сигналов; сигналы — последнее значение сканера).
func _perf_counters() -> Dictionary:
	var counters: Dictionary = _perf_empty_counters()
	var stack: Array[Node] = [self]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		_perf_count_node(node, counters)
		for i: int in range(node.get_child_count() - 1, -1, -1):
			stack.append(node.get_child(i))
	counters["сигналы"] = perf_signals_count
	return counters

func _perf_scan_objects_step(budget: int) -> void:
	if not _perf_obj_scan_started:
		_perf_obj_scan_nodes.clear()
		_perf_obj_scan_next.clear()
		_perf_obj_scan_nodes.append(self)
		_perf_obj_scan_next.append(0)
		_perf_obj_scan_acc = _perf_empty_counters()
		_perf_obj_scan_started = true
	var processed: int = 0
	while processed < budget and not _perf_obj_scan_nodes.is_empty():
		var top: int = _perf_obj_scan_nodes.size() - 1
		var node: Node = _perf_obj_scan_nodes[top]
		var next_index: int = _perf_obj_scan_next[top]
		if not is_instance_valid(node):
			_perf_obj_scan_nodes.pop_back()
			_perf_obj_scan_next.pop_back()
			processed += 1
			continue
		if next_index == 0:
			_perf_count_node(node, _perf_obj_scan_acc)
		if next_index < node.get_child_count():
			_perf_obj_scan_next[top] = next_index + 1
			_perf_obj_scan_nodes.append(node.get_child(next_index))
			_perf_obj_scan_next.append(0)
		else:
			_perf_obj_scan_nodes.pop_back()
			_perf_obj_scan_next.pop_back()
		processed += 1
	if _perf_obj_scan_nodes.is_empty():
		_perf_obj_scan_started = false
		_perf_obj_scan_acc["сигналы"] = perf_signals_count
		perf_counters_cache = _perf_obj_scan_acc

## 036: все подключения к методам узла одним вызовом (get_signal_list() по всем узлам стоит десятки мс).
func _perf_node_signal_count(node: Node) -> int:
	return node.get_incoming_connections().size()

func _perf_scan_signals_step(budget: int) -> void:
	if not _perf_sig_scan_started:
		_perf_sig_scan_nodes.clear()
		_perf_sig_scan_next.clear()
		_perf_sig_scan_nodes.append(self)
		_perf_sig_scan_next.append(0)
		_perf_sig_scan_acc = 0
		_perf_sig_scan_started = true
	var processed: int = 0
	while processed < budget and not _perf_sig_scan_nodes.is_empty():
		var top: int = _perf_sig_scan_nodes.size() - 1
		var node: Node = _perf_sig_scan_nodes[top]
		var next_index: int = _perf_sig_scan_next[top]
		if not is_instance_valid(node):
			_perf_sig_scan_nodes.pop_back()
			_perf_sig_scan_next.pop_back()
			processed += 1
			continue
		if next_index == 0:
			_perf_sig_scan_acc += _perf_node_signal_count(node)
		if next_index < node.get_child_count():
			_perf_sig_scan_next[top] = next_index + 1
			_perf_sig_scan_nodes.append(node.get_child(next_index))
			_perf_sig_scan_next.append(0)
		else:
			_perf_sig_scan_nodes.pop_back()
			_perf_sig_scan_next.pop_back()
		processed += 1
	if _perf_sig_scan_nodes.is_empty():
		_perf_sig_scan_started = false
		perf_signals_count = _perf_sig_scan_acc

func _update_perf_stats(delta: float) -> void:
	if not perf_stats_enabled and not perf_log_recording:
		return
	# 036: счётчики узлов и сигналов обновляются порциями, без длинных пиков в одном кадре.
	_perf_scan_objects_step(128)
	_perf_scan_signals_step(16)
	perf_worst_frame_ms = maxf(perf_worst_frame_ms, delta * 1000.0)
	var process_ms_now: float = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var physics_ms_now: float = Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	perf_process_sum_ms += process_ms_now
	perf_process_max_ms = maxf(perf_process_max_ms, process_ms_now)
	perf_physics_sum_ms += physics_ms_now
	perf_physics_max_ms = maxf(perf_physics_max_ms, physics_ms_now)
	perf_sample_count += 1
	if perf_log_recording:
		perf_log_timer += delta
		perf_log_elapsed += delta
		perf_log_frames += 1
		perf_log_process_sum_ms += process_ms_now
		perf_log_process_max_ms = maxf(perf_log_process_max_ms, process_ms_now)
		perf_log_physics_sum_ms += physics_ms_now
		if perf_log_timer >= PERF_LOG_INTERVAL:
			_write_perf_log_row()
	perf_stats_cooldown -= delta
	if perf_stats_cooldown > 0.0:
		return
	perf_stats_cooldown = 0.5
	var sample_count: float = float(maxi(perf_sample_count, 1))
	if perf_log_recording:
		perf_log_section_samples += 1
		for section_name: String in PERF_LOG_SECTIONS:
			perf_log_section_sums[section_name] = float(perf_log_section_sums.get(section_name, 0.0)) + PerfSection.avg_ms(section_name)
	if perf_counters_cache.is_empty():
		perf_counters_cache = _perf_counters()
	if not perf_stats_enabled:
		perf_worst_frame_ms = 0.0
		perf_process_sum_ms = 0.0
		perf_process_max_ms = 0.0
		perf_physics_sum_ms = 0.0
		perf_physics_max_ms = 0.0
		perf_sample_count = 0
		return
	if not is_instance_valid(perf_stats_label):
		perf_stats_label = Label.new()
		perf_stats_label.name = "PerfStatsLabel"
		perf_stats_label.position = Vector2(0.0, minimap_control.size.y + 44.0)
		perf_stats_label.z_index = 40
		perf_stats_label.add_theme_color_override("font_color", Color(0.85, 1.0, 0.85, 1.0))
		perf_stats_label.add_theme_font_size_override("font_size", 11)
		var backdrop: StyleBoxFlat = StyleBoxFlat.new()
		backdrop.bg_color = Color(0.0, 0.0, 0.0, 0.6)
		backdrop.set_content_margin_all(4.0)
		perf_stats_label.add_theme_stylebox_override("normal", backdrop)
		minimap_control.add_child(perf_stats_label)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var seconds: int = int(play_time)
	var mb: float = 1048576.0
	var top_text: String = ""
	var top_items: Array[Dictionary] = PerfSection.top(6, ["process"])
	for item: Dictionary in top_items:
		top_text += "\n  %s  %.2f мс" % [String(item["name"]), float(item["ms"])]
	if top_text.is_empty():
		top_text = "\n  (нет данных)"
	var counters: Dictionary = perf_counters_cache
	perf_stats_label.text = "t %d:%02d  атака %d\nFPS %d  худший кадр %.0f мс\nprocess ср %.1f / макс %.0f мс (слайс %.2f)\nphysics ср %.1f / макс %.0f мс\nузлы %d  объекты %d\norphan %d  ресурсы %d\ndraw calls %d  объекты рендера %d\nрендер cpu %.1f / gpu %.1f мс\nпамять %.0f МБ  видео %.0f МБ\nжуки %d  здания %d\nтоп-6 по времени:%s\nобъекты: жуки %d  снаряды %d  эффекты %d\nчастицы %d  декали %d  твины %d  сигналы %d\nщиты: %d устан. / %d монтаж (куполов %d)\nзапись: %s\nзастряли: %s\nдальние отменены: %d\nскрыто: %s\nсборка: %s" % [
		seconds / 60, seconds % 60, wave_manager.wave_number,
		Engine.get_frames_per_second(), perf_worst_frame_ms,
		perf_process_sum_ms / sample_count, perf_process_max_ms, PerfSection.avg_ms("process"),
		perf_physics_sum_ms / sample_count, perf_physics_max_ms,
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		RenderingServer.viewport_get_measured_render_time_cpu(get_viewport().get_viewport_rid()),
		RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()),
		Performance.get_monitor(Performance.MEMORY_STATIC) / mb,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / mb,
		enemies.get_child_count(), towers.get_child_count(), top_text,
		int(counters.get("жуки", 0)), int(counters.get("снаряды", 0)), int(counters.get("эффекты", 0)),
		int(counters.get("частицы", 0)), int(counters.get("декали", 0)), int(counters.get("твины", 0)), int(counters.get("сигналы", 0)),
		int(counters.get("щиты_установлено", 0)), int(counters.get("щиты_монтаж", 0)), int(counters.get("купола", 0)),
		("вкл (%d стр.) → %s" % [perf_log_rows, _perf_log_short_path()]) if perf_log_recording else "выкл",
		_perf_stuck_report(), far_shots_cancelled, DEBUG_HIDE_LABELS[debug_hide_mode], PERF_BUILD_TAG]
	perf_worst_frame_ms = 0.0
	perf_process_sum_ms = 0.0
	perf_process_max_ms = 0.0
	perf_physics_sum_ms = 0.0
	perf_physics_max_ms = 0.0
	perf_sample_count = 0

func _on_debug_button_pressed() -> void:
	if not is_instance_valid(debug_menu):
		return
	debug_menu.visible = not debug_menu.visible
	if debug_menu.visible:
		_refresh_debug_menu_state()

## Перечитывает состояние всех строк меню из переменных игры (вкладки, переключатели, цикл-кнопки).
func _refresh_debug_menu_state() -> void:
	if not is_instance_valid(debug_menu):
		return
	if is_instance_valid(debug_spawn_row):
		debug_spawn_row.set_index(debug_spawn_mode)
	if is_instance_valid(debug_bug_row):
		debug_bug_row.set_index(debug_bug_index)
	if is_instance_valid(debug_level_row):
		debug_level_row.set_index(debug_level_index)
	if is_instance_valid(debug_boss_row):
		debug_boss_row.set_value(debug_bug_is_boss)
	if is_instance_valid(debug_count_row):
		debug_count_row.set_index(debug_count_index)
	if is_instance_valid(debug_distance_row):
		debug_distance_row.set_index(debug_distance_index)
	if is_instance_valid(debug_rocks_row):
		debug_rocks_row.set_value(rock_debug_overlay != null and rock_debug_overlay.visible)
	if is_instance_valid(debug_fast_build_row):
		debug_fast_build_row.set_value(debug_fast_build)
	if is_instance_valid(debug_research_row):
		debug_research_row.set_value(research_speed > 1.0)
	if is_instance_valid(debug_perf_row):
		debug_perf_row.set_value(perf_stats_enabled)
	if is_instance_valid(debug_perf_log_row):
		debug_perf_log_row.set_value(perf_log_recording)
	_update_perf_log_info()
	if is_instance_valid(debug_dust_row):
		debug_dust_row.set_value(_debug_dust_effects_enabled())
	if is_instance_valid(debug_groups_row):
		debug_groups_row.set_index(debug_hide_mode)
	if is_instance_valid(debug_base_hp_row):
		debug_base_hp_row.set_index(debug_base_hp_step)
	if is_instance_valid(debug_base_attack_row):
		debug_base_attack_row.set_value(debug_base_attacked)
	if is_instance_valid(debug_base_view_row):
		debug_base_view_row.set_index(debug_base_view_level - 1)
	if is_instance_valid(debug_selection_label):
		debug_selection_label.text = _debug_selection_text()
	debug_selection_cooldown = 0.25
	debug_menu.refresh_layout()

func _tick_debug_menu_info(delta: float) -> void:
	if not is_instance_valid(debug_menu) or not debug_menu.visible:
		debug_selection_cooldown = 0.0
		return
	debug_selection_cooldown -= delta
	if debug_selection_cooldown > 0.0:
		return
	debug_selection_cooldown = 0.25
	if is_instance_valid(debug_selection_label):
		var text: String = _debug_selection_text()
		if debug_selection_label.text != text:
			debug_selection_label.text = text

func _on_debug_add_money_pressed() -> void:
	credits += 5000
	_update_hud("Дебаг: добавлено 5000 ресурсов")

func _on_debug_fog_pressed() -> void:
	fog_reveal_infinite = true
	action_active_until = 0.0
	var fog_material: ShaderMaterial = fog_mask.material as ShaderMaterial
	if fog_material != null:
		fog_material.set_shader_parameter("enabled", 0.0)
	for fog_name: String in ["FogTop", "FogBottom", "FogLeft", "FogRight"]:
		var fog: ColorRect = get_node("Playfield/" + fog_name) as ColorRect
		fog.color.a = 0.0
	_update_hud("Дебаг: туман войны раскрыт навсегда")
	if is_instance_valid(debug_fog_row):
		debug_fog_row.text = "ТУМАН РАСКРЫТ"
		debug_fog_row.disabled = true

func _on_debug_spawn_pressed() -> void:
	# Переключает режим по кругу: случайно -> 8 сторон света экрана.
	debug_spawn_mode = (debug_spawn_mode + 1) % DEBUG_SPAWN_LABELS.size()
	if is_instance_valid(debug_spawn_row):
		debug_spawn_row.set_index(debug_spawn_mode)
	if debug_spawn_mode == 0:
		active_spawn_position = side_spawn_positions[spawn_planner.main_side] if not side_spawn_positions.is_empty() else _random_edge_spawn()
	else:
		var half_extent: float = float(MapGrid.WIDTH) * MapGrid.CELL_SIZE * 0.5 + SPAWN_MARGIN
		active_spawn_position = DEBUG_SPAWN_DIRECTIONS[debug_spawn_mode - 1] * half_extent
	_update_spawn_marker()
	_update_spawn_sides_label()
	_update_hud("Дебаг: спавн жуков — " + DEBUG_SPAWN_LABELS[debug_spawn_mode].to_lower())

func _debug_bug_labels() -> Array[String]:
	var labels: Array[String] = []
	for enemy_id: int in DEBUG_BUG_IDS:
		var profile: Dictionary = GameBalance.ENEMY_PROFILES.get(enemy_id, {}) as Dictionary
		labels.append("%d %s" % [enemy_id, String(profile.get("name", "?"))])
	return labels

func _on_debug_bug_pressed() -> void:
	debug_bug_index = (debug_bug_index + 1) % DEBUG_BUG_IDS.size()
	if is_instance_valid(debug_bug_row):
		debug_bug_row.set_index(debug_bug_index)
	_update_hud("Дебаг: жук — %d %s" % [DEBUG_BUG_IDS[debug_bug_index], String((GameBalance.ENEMY_PROFILES[DEBUG_BUG_IDS[debug_bug_index]] as Dictionary)["name"])])

func _on_debug_level_pressed() -> void:
	debug_level_index = (debug_level_index + 1) % DEBUG_LEVEL_VALUES.size()
	if is_instance_valid(debug_level_row):
		debug_level_row.set_index(debug_level_index)
	_update_hud("Дебаг: уровень жука — %d" % DEBUG_LEVEL_VALUES[debug_level_index])

func _on_debug_boss_pressed() -> void:
	debug_bug_is_boss = not debug_bug_is_boss
	if is_instance_valid(debug_boss_row):
		debug_boss_row.set_value(debug_bug_is_boss)
	_update_hud("Дебаг: босс — " + ("да" if debug_bug_is_boss else "нет"))

func _on_debug_count_pressed() -> void:
	debug_count_index = (debug_count_index + 1) % DEBUG_COUNT_VALUES.size()
	if is_instance_valid(debug_count_row):
		debug_count_row.set_index(debug_count_index)
	_update_hud("Дебаг: количество жуков — %d" % DEBUG_COUNT_VALUES[debug_count_index])

func _on_debug_distance_pressed() -> void:
	debug_distance_index = (debug_distance_index + 1) % DEBUG_DISTANCE_VALUES.size()
	if is_instance_valid(debug_distance_row):
		debug_distance_row.set_index(debug_distance_index)
	_update_hud("Дебаг: дистанция от базы — %d px" % int(DEBUG_DISTANCE_VALUES[debug_distance_index]))

func _on_debug_create_bug_pressed() -> void:
	var direction_index: int = debug_spawn_mode - 1
	if debug_spawn_mode == 0:
		direction_index = randi_range(0, DEBUG_SPAWN_DIRECTIONS.size() - 1)
	var direction: Vector2 = DEBUG_SPAWN_DIRECTIONS[direction_index].normalized()
	_spawn_debug_bugs(
		DEBUG_BUG_IDS[debug_bug_index],
		DEBUG_LEVEL_VALUES[debug_level_index],
		debug_bug_is_boss,
		DEBUG_COUNT_VALUES[debug_count_index],
		DEBUG_DISTANCE_VALUES[debug_distance_index],
		direction
	)

## Создаёт ручных жуков (не волновых) веером от базы на выбранной дистанции и стороне.
func _spawn_debug_bugs(enemy_id: int, level: int, is_boss: bool, count: int, distance: float, direction: Vector2) -> void:
	var side_axis: Vector2 = Vector2(-direction.y, direction.x)
	var anchor: Vector2 = base.position + direction * distance
	for i: int in range(count):
		var lateral: float = (float(i) - float(count - 1) * 0.5) * DEBUG_SPAWN_FAN_OFFSET
		var spawn_position: Vector2 = _debug_spawn_position(anchor + side_axis * lateral)
		_spawn_bug(spawn_position, false, enemy_id, level, is_boss)
	_update_hud("Дебаг: создано жуков — %d" % count)

## Позиция в координатах Entities: свободная клетка остаётся как есть, непроходимая заменяется ближайшей проходимой.
func _debug_spawn_position(candidate: Vector2) -> Vector2:
	var cell: Vector2i = _cell_from_position(candidate)
	cell = Vector2i(clampi(cell.x, 0, MapGrid.WIDTH - 1), clampi(cell.y, 0, MapGrid.HEIGHT - 1))
	if grid.is_walkable(cell):
		return candidate
	var walkable_cell: Vector2i = navigation.nearest_walkable_cell(cell, DEBUG_SPAWN_WALKABLE_RADIUS, cell)
	if walkable_cell == Vector2i(-1, -1):
		return _slice_world_from_cell(cell)
	return _slice_world_from_cell(walkable_cell)

func _on_debug_rocks_pressed() -> void:
	# Включает отладочную отрисовку скал: эллипс следа, центр картинки и заблокированные клетки сетки.
	if rock_debug_overlay == null:
		rock_debug_overlay = RockDebugOverlay.new()
		rock_debug_overlay.setup(grid, entities)
		entities.add_child(rock_debug_overlay)
	rock_debug_overlay.visible = not rock_debug_overlay.visible
	if is_instance_valid(debug_rocks_row):
		debug_rocks_row.set_value(rock_debug_overlay.visible)

func _apply_cell_diamond_debug(tower: GrayboxTower) -> void:
	if not is_instance_valid(tower):
		return
	var soldier_visual: SoldiersTower = tower.get_node_or_null("SoldierVisual") as SoldiersTower
	if soldier_visual != null:
		soldier_visual.debug_cell_diamond = debug_cell_diamond_enabled
		soldier_visual.queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and is_node_ready():
		_save_game()
		_set_game_paused(true)

func _ensure_hud_label(hud_node: Panel, node_name: String) -> Label:
	var existing: Label = hud_node.get_node_or_null(node_name) as Label
	if existing != null:
		return existing
	var created: Label = Label.new()
	created.name = node_name
	hud_node.add_child(created)
	return created

func _ensure_hud_button(hud_node: Panel, node_name: String) -> Button:
	var existing: Button = hud_node.get_node_or_null(node_name) as Button
	if existing != null:
		return existing
	var created: Button = Button.new()
	created.name = node_name
	hud_node.add_child(created)
	return created

func _ensure_hud_compatibility() -> void:
	var hud_node: Panel = get_node_or_null("HUD") as Panel
	if hud_node == null:
		hud_node = Panel.new()
		hud_node.name = "HUD"
		hud_node.visible = false
		add_child(hud_node)
	credits_label = _ensure_hud_label(hud_node, "Credits")
	selected_label = _ensure_hud_label(hud_node, "SelectedBuilding")
	tower_info_label = _ensure_hud_label(hud_node, "TowerInfo")
	status_label = _ensure_hud_label(hud_node, "Status")
	wave_label = _ensure_hud_label(hud_node, "Wave")
	for label_name: String in ["Title", "Subtitle", "Instructions", "BaseLabel"]:
		_ensure_hud_label(hud_node, label_name)
	upgrade_button = _ensure_hud_button(hud_node, "UpgradeButton")
	repair_button = _ensure_hud_button(hud_node, "RepairButton")
	sell_button = _ensure_hud_button(hud_node, "SellButton")
	build_button = _ensure_hud_button(hud_node, "BuildButton")
	next_wave_button = _ensure_hud_button(hud_node, "NextWaveButton")
	building_151_button = _ensure_hud_button(hud_node, "Building151Button")
	building_153_button = _ensure_hud_button(hud_node, "Building153Button")
	building_155_button = _ensure_hud_button(hud_node, "Building155Button")
	building_picker = hud_node.get_node_or_null("BuildingPicker") as OptionButton
	if building_picker == null:
		building_picker = OptionButton.new()
		building_picker.name = "BuildingPicker"
		hud_node.add_child(building_picker)
	save_button = _ensure_hud_button(hud_node, "SaveButton")
	load_button = _ensure_hud_button(hud_node, "LoadButton")
	base_bar = hud_node.get_node_or_null("BaseHealth") as ProgressBar
	if base_bar == null:
		base_bar = ProgressBar.new()
		base_bar.name = "BaseHealth"
		hud_node.add_child(base_bar)
	# Keep legacy HUD paths used by the setup text safe when the HUD was deleted.
	_ensure_hud_button(hud_node, "CancelBuildButton")
	_ensure_hud_button(hud_node, "PauseButton")

func _add_ground_detail_layer() -> void:
	var detail_layer: GroundDetailLayer = GroundDetailLayer.new()
	detail_layer.name = "GroundDetailLayer"
	entities.add_child(detail_layer)
	var decoration_layer: Node = entities.get_node_or_null("DecorationLayer")
	if decoration_layer != null:
		entities.move_child(detail_layer, decoration_layer.get_index())


func _ready() -> void:
	max_level_reached.clear()
	_add_ground_detail_layer()
	_ensure_hud_compatibility()
	_setup_debug_controls()
	hud_skin = HudSkin.new()
	hud_skin.name = "HudSkin"
	add_child(hud_skin)
	hud_skin.setup(playfield, $Playfield/MiniMap as ColorRect, $Playfield/CreditsBadge as Control, credits_text, pause_button, actions_button, debug_button, cancel_build_button)
	hud_skin.setup_wave_plate()
	randomize()
	wave_manager.build_plan(randi(), CYCLES_TOTAL, AVAILABLE_BUG_ROWS)
	survival_started_at = Time.get_ticks_msec()
	$HUD/Title.text = "ОБОРОНА МАРСА"
	$HUD/Subtitle.text = "Защищай центральную базу и переживи атаки"
	$HUD/Instructions.text = "Коснись постройки • Построить • выбери свободную клетку\nКоснись объекта, чтобы выбрать его • Escape отмена режима"
	$HUD/BaseLabel.text = "Целостность базы"
	$HUD/UpgradeButton.text = "Модернизировать"
	$HUD/RepairButton.text = "Ремонтировать"
	$HUD/SellButton.text = "Снести"
	$HUD/CancelBuildButton.text = "Отменить"
	$HUD/Instructions.text = "Выбери здание и нажми Построить\nНажми на свободную клетку для размещения\nВыбери объект для управления"
	$HUD/Title.text = "СТУРМТРУПП МАРС"
	$HUD/Subtitle.text = ""
	$HUD/BuildButton.text = "СТРОИТЬ"
	$HUD/CancelBuildButton.text = "ОТМЕНА"
	$HUD/NextWaveButton.text = "АТАКА"
	$HUD/PauseButton.text = "ПАУЗА"
	$HUD/UpgradeButton.text = "УЛУЧШИТЬ"
	$HUD/RepairButton.text = "РЕМОНТ"
	$HUD/SellButton.text = "ПРОДАТЬ"
	$PauseMenu/Center/Card/Margin/Box/ContinueButton.pressed.connect(_on_pause_continue_pressed)
	$PauseMenu/Center/Card/Margin/Box/MenuButton.pressed.connect(_on_pause_menu_pressed)
	$PauseMenu/Center/Card/Margin/Box/SettingsButton.pressed.connect(_on_pause_settings_pressed)
	settings_popup = SettingsPopup.new()
	settings_popup.name = "SettingsPopup"
	pause_menu.add_child(settings_popup)
	intro_confirm_button.pressed.connect(_on_intro_confirmed)
	build_palette_popup.building_chosen.connect(_on_palette_building_chosen)
	build_palette_popup.confirmed.connect(_on_palette_confirmed)
	build_palette_popup.cancelled.connect(_close_build_palette)
	build_palette_popup.insufficient_funds.connect(_on_hud_money_short)
	building_card = BuildingCard.new()
	building_card.name = "BuildingCard"
	building_card.z_index = 900
	add_child(building_card)
	building_card.upgrade_pressed.connect(_on_upgrade_button_pressed)
	building_card.jump_upgrade_pressed.connect(_on_jump_upgrade_pressed)
	building_card.repair_pressed.connect(_on_repair_button_pressed)
	building_card.sell_pressed.connect(_on_sell_button_pressed)
	building_card.close_requested.connect(_close_building_action_panel)
	building_card.insufficient_funds.connect(_on_hud_money_short)
	building_card.research_pressed.connect(_on_research_pressed)
	building_card.shield_pressed.connect(_on_shield_button_pressed)
	actions_popup = ActionsPopup.new()
	actions_popup.name = "ActionsPopup"
	actions_popup.z_index = 900
	add_child(actions_popup)
	actions_popup.apply_pressed.connect(_on_actions_popup_apply)
	actions_popup.close_requested.connect(actions_popup.close)
	research_popup = ResearchPopup.new()
	research_popup.name = "ResearchPopup"
	research_popup.z_index = 900
	add_child(research_popup)
	research_popup.branch_pressed.connect(_on_research_branch_pressed)
	research_popup.close_requested.connect(_close_research_popup)
	grid = MAP_GRID_TYPE.new()
	navigation = NAVIGATION_SYSTEM_TYPE.new(grid)
	_add_contact_shadow(base, Vector2(1.35, 0.72), 0.30)
	_register_rock_formations()
	_occupy_base_cells()
	var test_base_cell: Vector2i = _cell_from_position(Vector2(300.0, 270.0))
	if test_base_cell != _cell_from_position(base.position):
		grid.set_occupied(test_base_cell, true)
	# 034: точки сторон проверяют проходимость и путь к базе по сетке со скалами, поэтому после _register_rock_formations.
	_setup_spawn_side_markers()
	_setup_spawn_planner(wave_manager.wave_seed)
	base.health_changed.connect(_on_base_health_changed)
	base.destroyed.connect(_on_base_destroyed)
	wave_manager.spawn_requested.connect(_on_wave_spawn_requested)
	wave_manager.wave_started.connect(_on_wave_started)
	wave_manager.wave_cleared.connect(_on_wave_cleared)
	wave_manager.all_waves_complete.connect(_on_all_waves_complete)
	wave_manager.intermission_started.connect(_on_intermission_started)
	next_wave_button.pressed.connect(_on_next_wave_pressed)
	upgrade_button.pressed.connect(_on_upgrade_button_pressed)
	repair_button.pressed.connect(_on_repair_button_pressed)
	sell_button.pressed.connect(_on_sell_button_pressed)
	build_button.pressed.connect(_on_build_button_pressed)
	cancel_build_button.pressed.connect(_on_cancel_build_button_pressed)
	if SAVE_ENABLED:
		save_button.pressed.connect(_save_game)
		load_button.pressed.connect(_load_game)
	else:
		if save_button != null:
			save_button.visible = false
		if load_button != null:
			load_button.visible = false
	building_151_button.pressed.connect(_on_building_151_pressed)
	building_153_button.pressed.connect(_on_building_153_pressed)
	building_155_button.pressed.connect(_on_building_155_pressed)
	building_picker.clear()
	for building_id: int in BUILDING_REGISTRY.PLAYABLE_IDS:
		building_picker.add_item(BUILDING_REGISTRY.display_name(building_id), building_id)
	building_picker.item_selected.connect(_on_building_picker_selected)
	_update_building_picker_unlocks()
	_refresh_progression_ui()
	building_151_button.visible = false
	building_153_button.visible = false
	building_155_button.visible = false
	build_preview.visible = false
	pause_button.pressed.connect(_toggle_pause)
	actions_button.pressed.connect(_on_actions_button_pressed)
	notice_confirm_button.pressed.connect(_on_notice_confirmed)
	next_wave_button.visible = false
	_update_selected_building()
	_update_tower_info()
	_update_hud("Неподалеку обнаружены инопланетные существа")
	var continue_requested: bool = bool(get_tree().get_meta("sturmtrupp_continue_requested", false))
	if continue_requested:
		get_tree().remove_meta("sturmtrupp_continue_requested")
		intro_pending = false
		commander_intro.visible = false
		_load_game()
		base.visual_set_landed()
		# После успешной загрузки волны уже восстановлены; start() запускаем только если сохранения не было.
		if not wave_manager.running and not wave_manager.finished:
			wave_manager.start()
	else:
		intro_pending = true
		commander_intro.visible = true
		base.visual_hold_module()
		# Gameplay is gated by intro_pending; keep the tree running so embedded Godot playtest input cannot appear frozen.
		get_tree().paused = false
		_update_continue_button()
	_update_spawn_marker()
	_initialize_fog_mask()
	ShieldDome.warmup(self)

func _show_new_side_notice() -> void:
	_new_side_notice_open = true
	intro_pending = true
	commander_intro.process_mode = Node.PROCESS_MODE_ALWAYS
	(commander_intro as CommanderIntro).say(COMMANDER_NEW_SIDE_LINE, CommanderIntro.Mood.ALERT)
	commander_intro.visible = true
	get_tree().paused = true

var _new_side_notice_open: bool = false

func _on_intro_confirmed() -> void:
	if not intro_pending:
		return
	intro_pending = false
	commander_intro.visible = false
	get_tree().paused = false
	if _new_side_notice_open:
		_new_side_notice_open = false
		return
	base.visual_play_landing()
	wave_manager.start()
	_update_hud("Атака Марса началась")

func _on_palette_building_chosen(building_id: int) -> void:
	if BUILD_PALETTE_SUPPORTED_IDS.has(building_id):
		selected_building_id = building_id

func _on_palette_confirmed(building_id: int) -> void:
	if pending_build_cell.x < 0 or pending_build_cell.y < 0:
		return
	if BUILD_PALETTE_SUPPORTED_IDS.has(building_id):
		selected_building_id = building_id
	selected_build_level = clampi(build_palette_popup.selected_level, 1, unlocked_level(building_id))
	var local_world: Vector2 = entities.to_local(pending_build_screen_position)
	local_world = _slice_world_from_cell(pending_build_cell)
	build_palette_popup.visible = false
	build_picker_open = false
	build_mode = true
	cancel_build_button.visible = true
	build_cursor_position = pending_build_screen_position
	placement_preview_cell = pending_build_cell
	placement_preview_valid = _can_build_at(local_world, pending_build_cell)
	build_preview.visible = true
	build_button.text = "Разместить здесь"
	_update_hud("Перемести юнит и нажми повторно для строительства" if placement_preview_valid else "Здесь строить нельзя — выбери свободное место")

func _close_build_palette() -> void:
	build_palette_popup.visible = false
	build_picker_open = false
	pending_build_cell = Vector2i(-1, -1)
	selected_build_level = 1

## Покупка без денег: трясём плашку денег в HUD (попап и карточка сообщают об этом сигналом).
func _on_hud_money_short() -> void:
	if hud_skin != null:
		hud_skin.shake_money()


## Успешная покупка: показываем «−N» у плашки денег в HUD.
func _hud_spend(amount: int) -> void:
	if hud_skin != null:
		hud_skin.show_spend(amount)

# ---- Дебаг центральной базы (вид, повреждения, гибель, посадка, модернизация) -------------------------

func _on_debug_base_hp_pressed() -> void:
	if base.health <= 0.0:
		return
	debug_base_hp_step = (debug_base_hp_step + 1) % 3
	var ratio: float = [1.0, 0.6, 0.25][debug_base_hp_step]
	base.health = base.max_health * ratio
	base.health_changed.emit(base.health, base.max_health)
	if is_instance_valid(debug_base_hp_row):
		debug_base_hp_row.set_index(debug_base_hp_step)
	_update_hud("Тест: здоровье базы %d%%" % int(round(ratio * 100.0)))

func _on_debug_base_destroy_pressed() -> void:
	if base.health <= 0.0:
		return
	base.shield_points = 0.0
	base.invulnerability_until = 0.0
	base.take_damage(base.max_health * 100.0)
	_update_hud("Тест: база разрушена")

func _on_debug_base_landing_pressed() -> void:
	base.visual_play_landing()
	_update_hud("Тест: посадка модуля")

func _on_debug_base_upgrade_pressed() -> void:
	if base_upgrade_level >= 3 or not base_upgrade_state.is_empty() or base.health <= 0.0:
		_update_hud("Тест: модернизация сейчас недоступна")
		return
	_start_base_upgrade()

func _on_debug_base_attack_pressed() -> void:
	debug_base_attacked = not debug_base_attacked
	base.visual_set_attacked(debug_base_attacked)
	if is_instance_valid(debug_base_attack_row):
		debug_base_attack_row.set_value(debug_base_attacked)

func _on_debug_base_view_pressed() -> void:
	debug_base_view_level = debug_base_view_level % 3 + 1
	base.set_visual_level(debug_base_view_level)
	if is_instance_valid(debug_base_view_row):
		debug_base_view_row.set_index(debug_base_view_level - 1)

func _test_spawn_enemy() -> void:
	_spawn_bug(spawn_points[spawn_counter % spawn_points.size()], false)
	spawn_counter += 1
	_update_hud("Тест: создан враг")

func _test_damage_base() -> void:
	base.take_damage(50.0)
	_update_hud("Тест: база получила 50 урона")

func _test_add_credits() -> void:
	credits += 500
	_update_hud("Тест: добавлено 500 ресурсов")

func _test_repair_base() -> void:
	base.repair_full()
	_update_hud("Тест: база отремонтирована")

func _test_unlock_actions() -> void:
	for action_id: int in range(1, 13):
		if not unlocked_action_ids.has(action_id):
			unlocked_action_ids.append(action_id)
		action_charges[action_id] = 1
	_refresh_progression_ui()
	_update_hud("Тест: действия разблокированы")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag or event is InputEventMouseButton or event is InputEventMouseMotion:
		return
	if event is InputEventKey:
		var escape_event: InputEventKey = event as InputEventKey
		if escape_event.pressed and not escape_event.echo and escape_event.keycode == KEY_ESCAPE and not game_over:
			if is_instance_valid(research_popup) and research_popup.is_open:
				_close_research_popup()
				return
			if build_mode:
				_on_cancel_build_button_pressed()
			elif game_paused:
				_set_game_paused(false)
			else:
				_set_game_paused(true)
			return
	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		if test_hud_panel.visible and key_event.pressed and key_event.keycode == KEY_F1:
			_spawn_bug(spawn_points[spawn_counter % spawn_points.size()], false)
			spawn_counter += 1
			_update_hud("DEBUG F1: enemy spawned")
		elif test_hud_panel.visible and key_event.pressed and key_event.keycode == KEY_F2:
			base.take_damage(50.0)
			_update_hud("DEBUG F2: base damaged by 50")
		elif test_hud_panel.visible and key_event.pressed and key_event.keycode == KEY_F3:
			credits += 500
			_update_hud("DEBUG F3: +500 credits")
		elif test_hud_panel.visible and key_event.pressed and key_event.keycode == KEY_F4:
			base.repair_full()
			_update_hud("DEBUG F4: base repaired")
		elif test_hud_panel.visible and key_event.pressed and key_event.keycode == KEY_F6:
			_save_game()
		elif test_hud_panel.visible and key_event.pressed and key_event.keycode == KEY_F7:
			_load_game()
		elif key_event.pressed and (test_hud_panel.visible or OS.is_debug_build()) and key_event.keycode == KEY_F5:
			for action_id: int in range(1, 13):
				if not unlocked_action_ids.has(action_id):
					unlocked_action_ids.append(action_id)
				action_charges[action_id] = 1
			_refresh_progression_ui()
			_update_hud("DEBUG F5: all actions unlocked")
		elif not game_paused and key_event.pressed and key_event.keycode == KEY_1:
			selected_building_id = FIRE_TOWER_ID
			_update_selected_building()
			_update_hud("Selected Fire Tower ID 153")
		elif test_hud_panel.visible and key_event.pressed and key_event.keycode == KEY_D:
			_damage_first_tower()
		elif test_hud_panel.visible and key_event.pressed and key_event.keycode == KEY_U:
			_upgrade_first_tower()
	if game_paused:
		return

	if event is InputEventKey and (event as InputEventKey).pressed and (event as InputEventKey).keycode == KEY_ESCAPE and build_mode:
		_on_cancel_build_button_pressed()
		return
	if event.is_action_pressed("ui_accept") and not game_over:
		_spawn_bug(spawn_points[spawn_counter % spawn_points.size()], false)
		spawn_counter += 1

func _set_map_zoom(next_zoom: float, focus: Vector2) -> void:
	var clamped_zoom: float = clampf(next_zoom, MIN_MAP_ZOOM, MAX_MAP_ZOOM)
	if is_equal_approx(clamped_zoom, map_zoom):
		return
	var local_focus: Vector2 = entities.to_local(focus)
	map_zoom = clamped_zoom
	entities.scale = Vector2.ONE * map_zoom
	var grid_lines: Line2D = playfield.get_node_or_null("GridLines") as Line2D
	entities.position = focus - local_focus * map_zoom
	entities.position = _clamp_map_pan(entities.position)
	if grid_lines != null:
		grid_lines.scale = Vector2.ONE * map_zoom
		grid_lines.position = entities.position

func _clamp_map_pan(candidate_offset: Vector2) -> Vector2:
	# The map is centered around its local origin, not laid out from (0, 0).
	# Therefore the valid offset range must be calculated from both map edges.
	var scaled_extent: Vector2 = MAP_HALF_EXTENT * map_zoom
	var scaled_base_position: Vector2 = base.position * map_zoom
	var map_origin: Vector2 = scaled_base_position - scaled_extent
	var map_end: Vector2 = scaled_base_position + scaled_extent
	var min_offset: Vector2 = playfield.size - map_end
	var max_offset: Vector2 = -map_origin
	return Vector2(clampf(candidate_offset.x, min_offset.x, max_offset.x), clampf(candidate_offset.y, min_offset.y, max_offset.y))

func _update_map_edge_indicators() -> void:
	# Edge labels are optional presentation nodes. They may be removed from the
	# gameplay scene without breaking the map or the build controls.
	var edge_names: Array[String] = ["MapEdgeLeft", "MapEdgeRight", "MapEdgeTop", "MapEdgeBottom"]
	for edge_name: String in edge_names:
		var edge_node: CanvasItem = entities.get_node_or_null(edge_name) as CanvasItem
		if is_instance_valid(edge_node):
			edge_node.visible = false

func _pointer_start(pointer_position: Vector2, from_touch: bool) -> void:
	if intro_pending or game_paused or game_over or build_picker_open:
		pointer_is_down = false
		return
	if _screen_point_hits_ui(pointer_position):
		pointer_is_down = false
		return
	pointer_is_down = true
	pointer_dragged = false
	touch_drag_started = false
	pointer_start_position = pointer_position
	pointer_last_position = pointer_position
	pointer_can_pan = not build_mode and not _screen_point_hits_ui(pointer_position)
	if from_touch:
		touch_drag_started = false
	pointer_dragged = touch_drag_started
	build_cursor_position = pointer_position

func _pointer_move(pointer_position: Vector2) -> void:
	if not pointer_is_down:
		return
	var movement: Vector2 = pointer_position - pointer_last_position
	pointer_last_position = pointer_position
	if not pointer_dragged and pointer_position.distance_to(pointer_start_position) >= PAN_DRAG_THRESHOLD:
		pointer_dragged = true
	if pointer_dragged and pointer_can_pan:
		entities.position += movement
		entities.position = _clamp_map_pan(entities.position)
		var grid_lines: Line2D = playfield.get_node_or_null("GridLines") as Line2D
		if grid_lines != null:
			grid_lines.position = entities.position
		build_cursor_position = pointer_position

func _pointer_end(pointer_position: Vector2) -> void:
	if not pointer_is_down:
		return
	pointer_is_down = false
	build_cursor_position = pointer_position
	if not pointer_dragged and pointer_position.distance_to(pointer_start_position) >= PAN_DRAG_THRESHOLD:
		pointer_dragged = true
	if pointer_dragged:
		return
	_select_or_build(pointer_position)

func _input(event: InputEvent) -> void:
	if game_paused or intro_pending or game_over or build_picker_open:
		return
	if is_instance_valid(research_popup) and research_popup.is_open:
		return
	if pointer_swallow:
		var swallow_release: bool = false
		var swallow_pointer_event: bool = false
		if event is InputEventScreenTouch:
			swallow_pointer_event = true
			swallow_release = not (event as InputEventScreenTouch).pressed
		elif event is InputEventMouseButton:
			swallow_pointer_event = true
			swallow_release = not (event as InputEventMouseButton).pressed
		elif event is InputEventScreenDrag or event is InputEventMouseMotion:
			swallow_pointer_event = true
		if swallow_pointer_event:
			if swallow_release or Time.get_ticks_msec() > pointer_swallow_until_ms:
				pointer_swallow = false
			pointer_is_down = false
			return
	if is_instance_valid(actions_popup) and actions_popup.is_open:
		var press_position: Vector2 = Vector2(-1.0, -1.0)
		var is_press: bool = false
		if event is InputEventMouseButton:
			var popup_mouse: InputEventMouseButton = event as InputEventMouseButton
			is_press = popup_mouse.pressed and popup_mouse.button_index == MOUSE_BUTTON_LEFT
			press_position = popup_mouse.position
		elif event is InputEventScreenTouch:
			var popup_touch: InputEventScreenTouch = event as InputEventScreenTouch
			is_press = popup_touch.pressed
			press_position = popup_touch.position
		if is_press and not actions_popup.contains_point(press_position) and not actions_button.get_global_rect().has_point(press_position):
			actions_popup.close()
			_swallow_rest_of_touch()
		if event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventMouseMotion or event is InputEventScreenDrag:
			if not actions_button.get_global_rect().has_point(press_position) or not is_press:
				return
	if building_action_panel_active:
		if event is InputEventMouseButton:
			var mouse_event: InputEventMouseButton = event as InputEventMouseButton
			if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT and not _context_panel_contains_point(mouse_event.position):
				_close_building_action_panel()
				_swallow_rest_of_touch()
			return
		if event is InputEventScreenTouch:
			var touch_event: InputEventScreenTouch = event as InputEventScreenTouch
			if touch_event.pressed and not _context_panel_contains_point(touch_event.position):
				_close_building_action_panel()
				_swallow_rest_of_touch()
			return
		if event is InputEventMouseMotion or event is InputEventScreenDrag:
			return
	if event is InputEventMouseButton:
		var mouse_input: InputEventMouseButton = event as InputEventMouseButton
		if _screen_point_hits_ui(mouse_input.position):
			pointer_is_down = false
			return
	if event is InputEventScreenTouch:
		var touch_input: InputEventScreenTouch = event as InputEventScreenTouch
		if _screen_point_hits_ui(touch_input.position):
			pointer_is_down = false
			return
	if event is InputEventScreenDrag:
		var drag_input: InputEventScreenDrag = event as InputEventScreenDrag
		if _screen_point_hits_ui(drag_input.position):
			pointer_is_down = false
			return
	if event is InputEventMagnifyGesture:
		var magnify_event: InputEventMagnifyGesture = event as InputEventMagnifyGesture
		_set_map_zoom(map_zoom * magnify_event.factor, magnify_event.position)
		return
	if event is InputEventMouseButton:
		var wheel_event: InputEventMouseButton = event as InputEventMouseButton
		if wheel_event.pressed and wheel_event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_set_map_zoom(map_zoom * 1.1, wheel_event.position)
			return
		if wheel_event.pressed and wheel_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_set_map_zoom(map_zoom / 1.1, wheel_event.position)
			return
	if event is InputEventScreenTouch:
		var touch_event: InputEventScreenTouch = event as InputEventScreenTouch
		if touch_event.pressed:
			_pointer_start(touch_event.position, true)
		else:
			_pointer_end(touch_event.position)
	elif event is InputEventScreenDrag:
		var drag_event: InputEventScreenDrag = event as InputEventScreenDrag
		if not pointer_is_down:
			_pointer_start(drag_event.position, true)
		if pointer_is_down:
			_pointer_move(drag_event.position)
	elif event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			if mouse_event.pressed:
				_pointer_start(mouse_event.position, false)
			else:
				_pointer_end(mouse_event.position)
	elif event is InputEventMouseMotion:
		var motion_event: InputEventMouseMotion = event as InputEventMouseMotion
		build_cursor_position = motion_event.position
		_update_hover_selection(motion_event.position)
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			if not pointer_is_down:
				_pointer_start(motion_event.position, false)
			if pointer_is_down:
				_pointer_move(motion_event.position)

func _swallow_rest_of_touch() -> void:
	pointer_swallow = true
	pointer_swallow_until_ms = Time.get_ticks_msec() + 1200
	pointer_is_down = false

func _context_panel_contains_point(pointer_position: Vector2) -> bool:
	return is_instance_valid(building_card) and building_card.contains_point(pointer_position)

func _close_building_action_panel() -> void:
	building_action_panel_active = false
	if is_instance_valid(building_card):
		building_card.close()
	base_selected = false
	selected_tower = null
	hover_debug_radii.hide_radii()
	_update_tower_info()

func _screen_point_hits_ui(pointer_position: Vector2) -> bool:
	if is_instance_valid(research_popup) and research_popup.is_open:
		return true
	var ui_roots: Array[Control] = [pause_button, actions_button, cancel_build_button, debug_button, debug_menu]
	var overlay_names: Array[String] = ["CommanderIntro", "BuildPalettePopup", "ProgressionNotice", "PauseMenu"]
	for overlay_name: String in overlay_names:
		var overlay: Control = get_node_or_null(overlay_name) as Control
		if is_instance_valid(overlay):
			ui_roots.append(overlay)
	for ui_root: Control in ui_roots:
		if is_instance_valid(ui_root) and _control_tree_contains_point(ui_root, pointer_position):
			return true
	return false

func _control_tree_contains_point(control: Control, pointer_position: Vector2) -> bool:
	if not control.visible or control.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		return false
	if control.get_global_rect().has_point(pointer_position):
		return true
	for child: Node in control.get_children():
		var child_control: Control = child as Control
		if is_instance_valid(child_control) and _control_tree_contains_point(child_control, pointer_position):
			return true
	return false

func _screen_point_hits_fixed_hud(pointer_position: Vector2) -> bool:
	var minimap: Control = get_node("Playfield/MiniMap") as Control
	var badge: Control = get_node("Playfield/CreditsBadge") as Control
	var minimap_rect: Rect2 = Rect2(minimap.position, minimap.size)
	var badge_rect: Rect2 = Rect2(badge.position, badge.size)
	if minimap_rect.has_point(pointer_position) or badge_rect.has_point(pointer_position):
		return true
	var fixed_controls: Array[Control] = [pause_button, actions_button, cancel_build_button]
	for control: Control in fixed_controls:
		if is_instance_valid(control) and control.visible and control.get_global_rect().has_point(pointer_position):
			return true
	return false

func _update_minimap() -> void:
	var minimap_size: Vector2 = $Playfield/MiniMap.size
	var map_size: Vector2 = MAP_HALF_EXTENT * 2.0
	var map_offset: Vector2 = entities.position
	var map_origin: Vector2 = base.position - MAP_HALF_EXTENT
	var visible_origin: Vector2 = (-map_offset / map_zoom - map_origin)
	var visible_size: Vector2 = playfield.size / map_zoom
	var viewport_position: Vector2 = visible_origin / map_size * minimap_size
	var viewport_size: Vector2 = visible_size / map_size * minimap_size
	var clamped_viewport_size: Vector2 = Vector2(minf(viewport_size.x, minimap_size.x), minf(viewport_size.y, minimap_size.y))
	var max_viewport_position: Vector2 = minimap_size - clamped_viewport_size
	minimap_viewport.position = Vector2(clampf(viewport_position.x, 0.0, max_viewport_position.x), clampf(viewport_position.y, 0.0, max_viewport_position.y))
	minimap_viewport.size = clamped_viewport_size
	var base_map_position: Vector2 = ((map_offset / map_zoom) + base.position - map_origin) / map_size * minimap_size
	var marker_size: Vector2 = Vector2(4.0, 4.0)
	var marker_origin: Vector2 = base_map_position - marker_size * 0.5
	minimap_base_marker.position = Vector2(clampf(marker_origin.x, 0.0, minimap_size.x - marker_size.x), clampf(marker_origin.y, 0.0, minimap_size.y - marker_size.y))
	minimap_base_marker.size = marker_size

func _start_construction(tower: GrayboxTower, is_upgrade: bool = false, duration_override: float = -1.0, target_level: int = -1) -> void:
	if tower.shield != null and tower.shield.is_mounting():
		_update_hud("Нельзя модернизировать здание во время монтажа щита")
		return
	var large_building: bool = tower.building_id == ENERGY_STATION_ID or tower.building_id == LASER_TOWER_ID or tower.building_id == RESEARCH_STATION_ID
	tower.combat_enabled = false
	_invalidate_bug_danger_map()
	if tower is GrayboxEnergyStation:
		(tower as GrayboxEnergyStation).first_build_pending = not is_upgrade
	repair_states.erase(tower)
	var original_visibility: Dictionary = {}
	for child: Node in tower.get_children():
		if child == tower.shield_dome:
			continue
		if not child is GroundDecal and child is CanvasItem:
			original_visibility[child.name] = (child as CanvasItem).visible
			(child as CanvasItem).visible = false
	var profile: Dictionary = BUILDING_REGISTRY.profile(tower.building_id)
	var default_duration: float = LARGE_CONSTRUCTION_TIME if large_building else SMALL_CONSTRUCTION_TIME
	var duration: float
	if is_upgrade:
		var target: int = target_level if target_level > 0 else tower.upgrade_level + 2
		duration = BUILDING_REGISTRY.upgrade_time_for_level(tower.building_id, target)
	else:
		duration = float(profile.get("construction_time", default_duration))
	if duration_override >= 0.0:
		duration = duration_override
	if not is_upgrade and is_instance_valid(tower.ground_decal):
		tower.ground_decal.appear(duration)
	# Новая площадка (студия v2): для постройки и модернизации, если конфиг и арт на месте.
	var site: ConstructionSiteV2 = null
	var fade_nodes: Array[CanvasItem] = []
	var fade_base: Dictionary = {}
	if ConstructionSiteV2.is_available():
		site = ConstructionSiteV2.new()
		tower.add_child(site)
		if tower is GrayboxLaserTower:
			site.position = Vector2(0.0, GrayboxLaserTower.SITE_DROP_PX)
		var site_width_px: float = 0.0
		if tower is GrayboxEnergyStation:
			site_width_px = GrayboxEnergyStation.BUILDING_WIDTH_PX
		elif tower is GrayboxResearchStation:
			site_width_px = GrayboxResearchStation.BUILDING_WIDTH_PX
		var chevrons: int = target_level if target_level > 0 else tower.upgrade_level + 2
		site.setup(BUILDING_REGISTRY.footprint(tower.building_id).x, duration, is_upgrade, chevrons, site_width_px)
		for child: Node in tower.get_children():
			if child is CanvasItem and original_visibility.has(child.name) and child != tower.range_indicator:
				fade_nodes.append(child as CanvasItem)
				fade_base[child] = (child as CanvasItem).modulate
	construction_states[tower] = {"elapsed": 0.0, "duration": duration, "original_visibility": original_visibility, "is_upgrade": is_upgrade, "site": site, "fade_nodes": fade_nodes, "fade_base": fade_base, "target_level": target_level}
	_update_hud("Модернизация началась" if is_upgrade else "Строительство началось")

func _process_repairs(delta: float) -> void:
	var completed: Array[Node] = []
	for target_key: Variant in repair_states.keys():
		if not is_instance_valid(target_key):
			repair_states.erase(target_key)
			continue
		var target: Node = target_key as Node
		if construction_states.has(target):
			repair_states.erase(target)
			continue
		if credits <= 0:
			completed.append(target)
			continue
		var missing_health: float = maxf(float(target.max_health) - float(target.health), 0.0)
		if missing_health <= 0.0:
			completed.append(target)
			continue
		var repair_amount: float = minf(REPAIR_RATE_HP_PER_SECOND * delta, missing_health)
		var state: Dictionary = repair_states[target]
		var requested_cost: float = float(state["cost_remainder"]) + repair_amount * REPAIR_COST_PER_HP
		var charge: int = floori(requested_cost)
		if charge > credits:
			repair_amount = float(credits) / REPAIR_COST_PER_HP
			charge = credits
			requested_cost = 0.0
		if repair_amount > 0.0 and target.has_method("repair_by"):
			target.repair_by(repair_amount)
		credits -= charge
		state["cost_remainder"] = requested_cost - float(charge)
		if float(target.health) >= float(target.max_health) or credits <= 0:
			completed.append(target)
	for target: Node in completed:
		repair_states.erase(target)
		_update_hud("Ремонт завершен" if is_instance_valid(target) and float(target.health) >= float(target.max_health) else "Ремонт остановлен: недостаточно средств")
	_update_tower_info()

## Прокачка здания до целевого уровня: промежуточные шаги без анимации, последний — с анимацией.
## target_level = -1 значит «на один уровень выше текущего», как обычная модернизация.
func _apply_upgrades(tower: GrayboxTower, state: Dictionary) -> void:
	var current_level: int = tower.upgrade_level + 1
	var target_level: int = int(state.get("target_level", -1))
	if target_level <= 0:
		target_level = current_level + 1
	target_level = clampi(target_level, current_level + 1, tower.max_upgrade_level + 1)
	for _step: int in range(target_level - current_level - 1):
		tower.upgrade(false)
	tower.upgrade(true)
	_invalidate_bug_danger_map()

func _process_construction(delta: float) -> void:
	var completed: Array[GrayboxTower] = []
	var stale_keys: Array = []
	for tower_key: Variant in construction_states.keys():
		# Башню могли снести/разрушить во время стройки: приведение освобождённого объекта даёт ошибку каждый кадр.
		if not is_instance_valid(tower_key):
			stale_keys.append(tower_key)
			continue
		var tower: GrayboxTower = tower_key as GrayboxTower
		var state: Dictionary = construction_states[tower]
		state["elapsed"] = float(state["duration"]) if debug_fast_build else float(state["elapsed"]) + delta
		var progress: float = clampf(float(state["elapsed"]) / float(state["duration"]), 0.0, 1.0)
		var site_node: ConstructionSiteV2 = state.get("site") as ConstructionSiteV2
		if is_instance_valid(site_node):
			var grow: float = site_node.set_progress(progress)
			var fade_base: Dictionary = state["fade_base"] as Dictionary
			var original_visibility_now: Dictionary = state["original_visibility"] as Dictionary
			for fade_node: CanvasItem in state["fade_nodes"] as Array[CanvasItem]:
				if is_instance_valid(fade_node):
					var base_color: Color = fade_base.get(fade_node, Color.WHITE)
					fade_node.visible = grow > 0.01 and bool(original_visibility_now.get(fade_node.name, true))
					fade_node.modulate = Color(base_color.r, base_color.g, base_color.b, base_color.a * grow)
			# Модернизация: в самом начале финала площадки (старый вид ещё полностью скрыт) переключаем уровень
			# С собственной анимацией здания (падение бункера, барьеры). Старый вид не мигает: он уже заменён
			# новым до того, как здание начинает проявляться.
			if bool(state.get("is_upgrade", false)) and not bool(state.get("upgraded", false)) and site_node.in_finale() and grow <= 0.3:
				state["upgraded"] = true
				var visible_before: Dictionary = {}
				for hidden_node: CanvasItem in state["fade_nodes"] as Array[CanvasItem]:
					if is_instance_valid(hidden_node):
						visible_before[hidden_node] = hidden_node.visible
				_apply_upgrades(tower, state)
				# Узлы, которые upgrade() сделал видимыми (например, акцент у обычных башен), должны остаться видимыми после стройки.
				for changed_node: CanvasItem in state["fade_nodes"] as Array[CanvasItem]:
					if is_instance_valid(changed_node) and changed_node.visible != bool(visible_before.get(changed_node, changed_node.visible)):
						original_visibility_now[changed_node.name] = changed_node.visible
		if progress >= 1.0:
			if is_instance_valid(site_node):
				var fade_base_done: Dictionary = state["fade_base"] as Dictionary
				for fade_node_done: CanvasItem in state["fade_nodes"] as Array[CanvasItem]:
					if is_instance_valid(fade_node_done):
						fade_node_done.modulate = fade_base_done.get(fade_node_done, Color.WHITE)
				site_node.finish()
			var original_visibility: Dictionary = state["original_visibility"] as Dictionary
			for child: Node in tower.get_children():
				if child != tower.range_indicator and child != site_node and not child is GroundDecal and child is CanvasItem:
					(child as CanvasItem).visible = bool(original_visibility.get(child.name, true))
			# Радиус атаки не восстанавливаем из снимка видимости: им управляет только выбор здания (_sync_range_display).
			tower.set_range_visible(false)
			var is_upgrade: bool = bool(state.get("is_upgrade", false))
			# Если площадка уже переключила уровень в момент, когда здание было скрыто, повторно не вызываем.
			if is_upgrade and not bool(state.get("upgraded", false)):
				_apply_upgrades(tower, state)
			tower.combat_enabled = true
			_invalidate_bug_danger_map()
			if tower is GrayboxEnergyStation:
				(tower as GrayboxEnergyStation).first_build_pending = false
			completed.append(tower)
	for stale_key: Variant in stale_keys:
		construction_states.erase(stale_key)
	for tower: GrayboxTower in completed:
		var completed_state: Dictionary = construction_states.get(tower, {}) as Dictionary
		construction_states.erase(tower)
		_record_max_level(tower.building_id, tower.upgrade_level + 1)
		_update_tower_info()
		_update_hud("Модернизация завершена" if bool(completed_state.get("is_upgrade", false)) else "Строительство завершено")

## Достигнутый (открытый) уровень типа здания: 1, пока типа ещё нет.
func unlocked_level(building_id: int) -> int:
	return int(max_level_reached.get(building_id, 1))

func _record_max_level(building_id: int, level: int) -> void:
	max_level_reached[building_id] = maxi(unlocked_level(building_id), clampi(level, 1, 3))

func _initialize_fog_mask() -> void:
	fog_mask_image = Image.create(FOG_MASK_SIZE, FOG_MASK_SIZE, false, Image.FORMAT_RGBA8)
	fog_mask_image.fill(Color.BLACK)
	fog_mask_texture = ImageTexture.create_from_image(fog_mask_image)
	var fog_material: ShaderMaterial = fog_mask.material as ShaderMaterial
	if fog_material != null:
		fog_material.set_shader_parameter("reveal_mask", fog_mask_texture)
		fog_material.set_shader_parameter("enabled", 1.0)

func _fog_reveal_sources() -> Array[Dictionary]:
	var sources: Array[Dictionary] = []
	# Пока идёт сцена гибели базы, её область остаётся открытой (иначе туман закрыл бы осколки и вспышку).
	if is_instance_valid(base) and (base.health > 0.0 or base.visual_is_dying()):
		sources.append({"node": base, "radius": FOG_BASE_RADIUS_PIXELS})
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if is_instance_valid(tower) and tower.health > 0.0 and tower.combat_enabled and tower.building_state != GrayboxBuildingState.DESTROYED:
			sources.append({"node": tower, "radius": FOG_BUILDING_RADIUS_PIXELS})
	for defender_node: Node in get_tree().get_nodes_in_group("graybox_defenders"):
		var defender: Node2D = defender_node as Node2D
		if is_instance_valid(defender) and defender.visible and not defender.is_queued_for_deletion():
			sources.append({"node": defender, "radius": FOG_BUILDING_RADIUS_PIXELS * 0.75})
	return sources

func _rebuild_fog_mask() -> void:
	if fog_mask_image == null or fog_mask_texture == null:
		return
	var map_origin: Vector2 = base.position - MAP_HALF_EXTENT
	var map_size: Vector2 = MAP_HALF_EXTENT * 2.0
	var source_positions: PackedVector2Array = PackedVector2Array()
	var source_radii: PackedFloat32Array = PackedFloat32Array()
	var signature: PackedFloat32Array = PackedFloat32Array()
	signature.append(map_origin.x)
	signature.append(map_origin.y)
	for source: Dictionary in _fog_reveal_sources():
		var source_node: Node2D = source["node"] as Node2D
		var source_position: Vector2 = entities.to_local(source_node.global_position)
		var source_radius: float = float(source["radius"])
		source_positions.append(source_position)
		source_radii.append(source_radius)
		signature.append(source_position.x)
		signature.append(source_position.y)
		signature.append(source_radius)
	# Источники не сдвинулись и радиусы те же: маска была бы точно такой же, пересчёт не нужен.
	if fog_mask_signature_valid and signature == fog_mask_signature:
		return
	fog_mask_signature = signature
	fog_mask_signature_valid = true
	var reveal_values: PackedFloat32Array = PackedFloat32Array()
	reveal_values.resize(FOG_MASK_SIZE * FOG_MASK_SIZE)
	reveal_values.fill(0.0)
	var mask_size_float: float = float(FOG_MASK_SIZE)
	for source_index: int in source_positions.size():
		var source_position: Vector2 = source_positions[source_index]
		var source_radius: float = source_radii[source_index]
		# Вне радиуса вклад источника равен 0, поэтому считаем только прямоугольник вокруг него (с запасом в клетку).
		var x_from: int = clampi(floori((source_position.x - source_radius - map_origin.x) / map_size.x * mask_size_float - 0.5) - 1, 0, FOG_MASK_SIZE - 1)
		var x_to: int = clampi(ceili((source_position.x + source_radius - map_origin.x) / map_size.x * mask_size_float - 0.5) + 1, 0, FOG_MASK_SIZE - 1)
		var y_from: int = clampi(floori((source_position.y - source_radius - map_origin.y) / map_size.y * mask_size_float - 0.5) - 1, 0, FOG_MASK_SIZE - 1)
		var y_to: int = clampi(ceili((source_position.y + source_radius - map_origin.y) / map_size.y * mask_size_float - 0.5) + 1, 0, FOG_MASK_SIZE - 1)
		for y: int in range(y_from, y_to + 1):
			for x: int in range(x_from, x_to + 1):
				var map_position: Vector2 = map_origin + Vector2((float(x) + 0.5) / FOG_MASK_SIZE * map_size.x, (float(y) + 0.5) / FOG_MASK_SIZE * map_size.y)
				var distance_ratio: float = source_position.distance_to(map_position) / source_radius
				var value_index: int = y * FOG_MASK_SIZE + x
				reveal_values[value_index] = maxf(reveal_values[value_index], 1.0 - smoothstep(0.78, 1.0, distance_ratio))
	var pixel_data: PackedByteArray = PackedByteArray()
	pixel_data.resize(FOG_MASK_SIZE * FOG_MASK_SIZE * 4)
	for value_index: int in FOG_MASK_SIZE * FOG_MASK_SIZE:
		var reveal_byte: int = roundi(reveal_values[value_index] * 255.0)
		var pixel_index: int = value_index * 4
		pixel_data[pixel_index] = reveal_byte
		pixel_data[pixel_index + 1] = reveal_byte
		pixel_data[pixel_index + 2] = reveal_byte
		pixel_data[pixel_index + 3] = 255
	fog_mask_image.set_data(FOG_MASK_SIZE, FOG_MASK_SIZE, false, Image.FORMAT_RGBA8, pixel_data)
	fog_mask_texture.update(fog_mask_image)

func _update_fog_mask_uniforms() -> void:
	if not is_instance_valid(fog_mask):
		return
	fog_mask.position = Vector2.ZERO
	fog_mask.size = playfield.size
	var fog_material: ShaderMaterial = fog_mask.material as ShaderMaterial
	if fog_material == null:
		return
	fog_material.set_shader_parameter("map_origin", base.position - MAP_HALF_EXTENT)
	fog_material.set_shader_parameter("map_size", MAP_HALF_EXTENT * 2.0)
	fog_material.set_shader_parameter("map_offset", entities.position)
	fog_material.set_shader_parameter("map_zoom", map_zoom)
	fog_material.set_shader_parameter("viewport_size", playfield.size)
	fog_mask_rebuild_cooldown -= get_process_delta_time()
	if fog_mask_rebuild_cooldown <= 0.0:
		_rebuild_fog_mask()
		fog_mask_rebuild_cooldown = FOG_MASK_UPDATE_INTERVAL

## Границы базы на сетке: прямоугольник вокруг арта (основание + модуль), без кольца зазора.
## Рядом можно строить через одну клетку: её даёт кольцо зазора самого нового здания.
## Размеры арта, px от узла вида (посчитаны по непрозрачным пикселям основания L1..L3 и модуля): полуширина 70, вверх до верха модуля 142, вниз до лицевого края 51.
## Узел вида = base.position + GrayboxBase.VISUAL_OFFSET. Точка атаки жуков лежит на ATTACK_AIM_INSIDE px внутри арта от лицевого края.
const ATTACK_AIM_INSIDE: float = 20.0
const BASE_ART_HALF_WIDTH: float = 70.0
const BASE_ART_TOP: float = 142.0
const BASE_ART_BOTTOM: float = 51.0
## Выпуклый контур видимого арта (купол модуля + основание L3), px от узла вида, по часовой стрелке. Замерен по непрозрачным пикселям:
## купол сверху узкий (±16 на верхушке, ±67 на 50 px ниже), прямоугольник арта даёт пустые углы, из-за которых жуки сверху били с далека.
const BASE_VISIBLE_HULL: Array[Vector2] = [
	Vector2(-16.0, -142.0), Vector2(16.0, -142.0), Vector2(52.0, -127.0), Vector2(64.0, -112.0), Vector2(67.0, -90.0),
	Vector2(66.0, 0.0), Vector2(65.0, 13.0), Vector2(54.0, 26.0), Vector2(46.0, 35.0), Vector2(37.0, 44.0), Vector2(13.0, 50.0),
	Vector2(-13.0, 50.0), Vector2(-37.0, 44.0), Vector2(-46.0, 35.0), Vector2(-54.0, 26.0), Vector2(-65.0, 13.0),
	Vector2(-66.0, 0.0), Vector2(-67.0, -90.0), Vector2(-64.0, -112.0), Vector2(-52.0, -127.0),
]
## Ромб площадки (земли) под базой, px от узла вида: верх, право, низ, лево по часовой.
## Замерен по силуэту base_l3.webp (низ плоский на y=50, бока ±65.3 при y=6..13): центр (0,8), полудиагонали 66 и 42.
## По нему ближники меряют дистанцию удара; сверху упираются в задний край (середина башни), а не в верхушку купола.
const BASE_FOOTPRINT_DIAMOND: Array[Vector2] = [
	Vector2(0.0, -34.0), Vector2(66.0, 8.0), Vector2(0.0, 50.0), Vector2(-66.0, 8.0),
]
## Зона нажатия на базу: прямоугольник по арту, чуть меньше его (px от края арта).
const BASE_HIT_INSET_SIDE: float = 6.0
const BASE_HIT_INSET_TOP: float = 10.0
const BASE_HIT_INSET_BOTTOM: float = 6.0

## Попадает ли точка (в координатах Entities) в зону нажатия на базу: прямоугольник по арту вокруг узла вида.
func _point_hits_base(local_position: Vector2) -> bool:
	var art_center: Vector2 = base.position + GrayboxBase.VISUAL_OFFSET
	var half_width: float = BASE_ART_HALF_WIDTH - BASE_HIT_INSET_SIDE
	var top: float = BASE_ART_TOP - BASE_HIT_INSET_TOP
	var bottom: float = BASE_ART_BOTTOM - BASE_HIT_INSET_BOTTOM
	var hit_rect := Rect2(art_center.x - half_width, art_center.y - top, half_width * 2.0, top + bottom)
	return hit_rect.has_point(local_position)

## Слой вида базы: выше пятен земли (1) и тумбы солдат (3), ниже башен (5).
const BASE_VISUAL_Z: int = 4
## Жук позади базы (севернее центра) прячется под ней: z ниже базы.
const BUG_Z_NORMAL: int = 9
const BUG_Z_BEHIND_BASE: int = 3
const BASE_DEPTH_HALF_WIDTH: float = 80.0
const BASE_DEPTH_HEIGHT: float = 170.0

## Прямоугольник базы в клетках: клетки, которых касается арт.
func _base_block_rect() -> Rect2i:
	var origin_x: float = -float(MapGrid.WIDTH) * MapGrid.CELL_SIZE * 0.5
	var origin_y: float = -float(MapGrid.HEIGHT) * MapGrid.CELL_SIZE * 0.5
	var art_center: Vector2 = base.position + GrayboxBase.VISUAL_OFFSET
	var fx: float = (art_center.x - origin_x) / MapGrid.CELL_SIZE
	var fy: float = (art_center.y - origin_y) / MapGrid.CELL_SIZE
	var left: int = floori(fx - BASE_ART_HALF_WIDTH / MapGrid.CELL_SIZE)
	var right: int = ceili(fx + BASE_ART_HALF_WIDTH / MapGrid.CELL_SIZE) - 1
	var top: int = floori(fy - BASE_ART_TOP / MapGrid.CELL_SIZE)
	var bottom: int = ceili(fy + BASE_ART_BOTTOM / MapGrid.CELL_SIZE) - 1
	return Rect2i(left, top, right - left + 1, bottom - top + 1)

func _base_block_cells() -> Array[Vector2i]:
	var rect: Rect2i = _base_block_rect()
	var cells: Array[Vector2i] = []
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			cells.append(Vector2i(x, y))
	return cells

## Клетка перед лицевой стороной базы, куда жуки идут атаковать (ближайшая проходимая под прямоугольником).
func _base_front_goal_cell() -> Vector2i:
	var rect: Rect2i = _base_block_rect()
	var center_x: int = rect.position.x + rect.size.x / 2
	for dy: int in 4:
		for dx: int in [0, -1, 1, -2, 2, -3, 3]:
			var candidate: Vector2i = Vector2i(center_x + dx, rect.end.y + dy)
			if grid.is_valid_cell(candidate) and _bug_path_cell_walkable(candidate):
				return candidate
	return Vector2i(center_x, rect.end.y)

## Видимый контур базы (арт без прозрачных полей) в координатах Entities.
func _base_visible_rect() -> Rect2:
	var art_center: Vector2 = base.position + GrayboxBase.VISUAL_OFFSET
	return Rect2(art_center.x - BASE_ART_HALF_WIDTH, art_center.y - BASE_ART_TOP, BASE_ART_HALF_WIDTH * 2.0, BASE_ART_TOP + BASE_ART_BOTTOM)

## Проходимая клетка вплотную к базе для пути жука: та, через которую путь от start_cell к ближайшей точке края базы
## самый короткий (BugAiLite.base_goal_cell). Жук идёт к ближайшей стороне базы почти по прямой, а не под неё и не к угловой клетке.
## Ближник (range_cells < 2) целится в ромб площадки, остальные — в видимый край арта. Клетка цели всегда вне блока базы и достижима.
func _base_goal_cell_nearest(start_cell: Vector2i, bug: GrayboxBug = null) -> Vector2i:
	var rect: Rect2i = _base_block_rect()
	var candidates: Array = []
	for y: int in range(rect.position.y - 1, rect.end.y + 1):
		for x: int in range(rect.position.x - 1, rect.end.x + 1):
			var candidate: Vector2i = Vector2i(x, y)
			if rect.has_point(candidate) or not grid.is_valid_cell(candidate) or not _bug_path_cell_walkable(candidate):
				continue
			candidates.append(candidate)
	if candidates.is_empty():
		return _base_front_goal_cell()
	var start_world: Vector2 = _slice_world_from_cell(start_cell)
	var edge_world: Vector2
	if bug != null and bug.range_cells < 2 and is_instance_valid(base):
		edge_world = entities.to_local(base.attack_footprint_point_global(entities.to_global(start_world)))
	else:
		var visible: Rect2 = _base_visible_rect()
		edge_world = Vector2(
			clampf(start_world.x, visible.position.x, visible.end.x),
			clampf(start_world.y, visible.position.y, visible.end.y)
		)
	var cell_world: Callable = Callable(self, "_slice_world_from_cell")
	var best: Vector2i = BugAiLite.base_goal_cell(start_cell, start_world, edge_world, candidates, cell_world)
	var ignore_buildings: bool = _bug_path_ignores_buildings()
	if best == BugAiLite.NO_CELL:
		return _base_front_goal_cell()
	if navigation.find_path(start_cell, best, ignore_buildings).is_empty():
		# Кандидат по геометрии отрезан скалами: выбираем лучший из реально достижимых от старта.
		var reachable: Array = []
		for candidate_value: Variant in candidates:
			var candidate: Vector2i = candidate_value as Vector2i
			if not navigation.find_path(start_cell, candidate, ignore_buildings).is_empty():
				reachable.append(candidate)
		best = BugAiLite.base_goal_cell(start_cell, start_world, edge_world, reachable, cell_world)
		if best == BugAiLite.NO_CELL:
			return _base_front_goal_cell()
	return best

func _occupy_base_cells() -> void:
	for base_cell: Vector2i in _base_block_cells():
		if grid.is_valid_cell(base_cell):
			grid.set_occupied(base_cell, true)
	# Точка атаки жуков: внутри арта у лицевого края. Жук останавливается за 34 px до неё, то есть почти вплотную к основанию.
	base.set_attack_front(Vector2(GrayboxBase.VISUAL_OFFSET.x, GrayboxBase.VISUAL_OFFSET.y + BASE_ART_BOTTOM - ATTACK_AIM_INSIDE))
	# Видимый контур базы: ближники режима original_lite останавливаются у его края, а не у точки прицела внутри арта.
	base.set_attack_edge_rect(Rect2(
		GrayboxBase.VISUAL_OFFSET.x - BASE_ART_HALF_WIDTH,
		GrayboxBase.VISUAL_OFFSET.y - BASE_ART_TOP,
		BASE_ART_HALF_WIDTH * 2.0,
		BASE_ART_TOP + BASE_ART_BOTTOM
	))
	var hull: PackedVector2Array = PackedVector2Array()
	for hull_point: Vector2 in BASE_VISIBLE_HULL:
		hull.append(GrayboxBase.VISUAL_OFFSET + hull_point)
	base.set_attack_edge_polygon(hull)
	# Ромб площадки: ближники бьют базу от земли (ромба), дальники остаются на контуре арта.
	var footprint: PackedVector2Array = PackedVector2Array()
	for footprint_point: Vector2 in BASE_FOOTPRINT_DIAMOND:
		footprint.append(GrayboxBase.VISUAL_OFFSET + footprint_point)
	base.set_attack_footprint_polygon(footprint)

func _update_bug_depth_vs_base() -> void:
	if not is_instance_valid(base):
		return
	var bp: Vector2 = base.global_position
	var sc: float = base.get_global_transform().get_scale().y
	var lite_mode: bool = GameBalance.BUG_AI_MODE == GameBalance.BUG_AI_MODE_LITE
	for enemy_node: Node in get_tree().get_nodes_in_group("graybox_enemies"):
		var enemy: GrayboxBug = enemy_node as GrayboxBug
		if not is_instance_valid(enemy):
			continue
		var d: Vector2 = enemy.global_position - bp
		var behind: bool = d.y < 0.0 and d.y > -BASE_DEPTH_HEIGHT * sc and absf(d.x) < BASE_DEPTH_HALF_WIDTH * sc
		var want: int = BUG_Z_BEHIND_BASE if behind else BUG_Z_NORMAL
		var fighting_base: bool = lite_mode and enemy.ai_state == GrayboxBug.AiState.FIGHT and is_instance_valid(enemy.ai_target) and enemy.ai_target == enemy.ai_base and float(enemy.ai_target.get("health")) > 0.0
		if fighting_base:
			# Бой с базой: жук выбирается из-за неё на передний план (fade-in только при смене слоя).
			want = BUG_Z_NORMAL
		if enemy.z_index == want:
			continue
		if want == BUG_Z_BEHIND_BASE:
			enemy.cancel_base_fade_in()
		elif fighting_base and enemy.z_index == BUG_Z_BEHIND_BASE:
			enemy.start_base_fade_in()
		enemy.z_index = want

func _process(_delta: float) -> void:
	PerfSection.new_frame()
	PerfSection.begin("process")
	if not is_instance_valid(fps_label):
		fps_label = Label.new()
		fps_label.name = "FPSLabel"
		fps_label.position = Vector2(0.0, minimap_control.size.y + 24.0)
		fps_label.size = Vector2(minimap_control.size.x, 22.0)
		fps_label.add_theme_color_override("font_color", Color(0.75, 0.85, 0.92, 0.9))
		fps_label.add_theme_font_size_override("font_size", 12)
		minimap_control.add_child(fps_label)
	fps_label.text = "FPS: %d" % Engine.get_frames_per_second()
	PerfSection.begin("замеры")
	_update_perf_stats(_delta)
	PerfSection.end()
	PerfSection.begin("отладка")
	_tick_debug_hide(_delta)
	_tick_debug_menu_info(_delta)
	PerfSection.end()
	if not game_over and not game_paused and not intro_pending:
		play_time += _delta
		PerfSection.begin("исследования")
		_process_research(_delta)
		PerfSection.end()
		PerfSection.begin("щиты")
		_process_building_shields(_delta)
		PerfSection.end()
	PerfSection.begin("стройка")
	_process_construction(_delta)
	_process_base_upgrade(_delta)
	_process_repairs(_delta)
	PerfSection.end()
	PerfSection.begin("жуки глубина")
	_update_bug_depth_vs_base()
	PerfSection.end()
	PerfSection.begin("туман")
	if is_instance_valid(fog_mask) and playfield.size.x > 0.0 and playfield.size.y > 0.0:
		_update_fog_mask_uniforms()
	PerfSection.end()
	PerfSection.begin("HUD")
	if next_wave_button.visible and wave_manager.next_wave_timer > 0.0:
		next_wave_button.text = "Начать атаку %d  •  %.0f" % [wave_manager.wave_number + 1, ceilf(wave_manager.next_wave_timer)]
	elif next_wave_button.visible:
		next_wave_button.text = "Начать атаку %d" % (wave_manager.wave_number + 1)
	_update_spawn_marker_blink()
	_update_hud_alarm()
	if not fog_reveal_infinite and action_active_until > 0.0 and Time.get_ticks_msec() / 1000.0 >= action_active_until:
		for fog_name: String in ["FogTop", "FogBottom", "FogLeft", "FogRight"]:
			var fog: ColorRect = get_node("Playfield/" + fog_name) as ColorRect
			fog.color.a = 0.72
		action_active_until = 0.0
	credits_label.text = "Расходы / ресурсы  %d $" % credits
	credits_text.text = "$%d" % credits
	wave_label.text = "Атака  %d / %d" % [wave_manager.wave_number, wave_manager.wave_counts.size()]
	if is_instance_valid(hud_skin):
		hud_skin.set_wave(wave_manager.wave_number, wave_manager.wave_counts.size())
	base_bar.value = base.health
	_update_action_buttons()
	_process_research_popup_refresh(_delta)
	_update_building_palette()
	build_button.disabled = (not build_mode and (not SUPPORTED_BUILDING_IDS.has(selected_building_id) or credits < _build_cost_at(selected_building_id, selected_build_level) or base_selected))
	PerfSection.end()
	PerfSection.begin("метки")
	_update_build_preview()
	_update_map_edge_indicators()
	PerfSection.end()
	PerfSection.begin("миникарта")
	_update_minimap()
	PerfSection.end()
	PerfSection.end()

func _select_building_from_palette(building_id: int) -> void:
	if not BUILD_PALETTE_SUPPORTED_IDS.has(building_id):
		return
	base_selected = false
	selected_tower = null
	selected_building_id = building_id
	_update_selected_building()
	_update_hud("Selected building ID %d" % building_id)

func _update_building_picker_unlocks() -> void:
	for index: int in range(building_picker.item_count):
		var building_id: int = building_picker.get_item_id(index)
		var unique_already_built: bool = bool(BUILDING_REGISTRY.profile(building_id).get("unique", false)) and _has_building(building_id)
		building_picker.set_item_disabled(index, not _building_requirement_met(building_id) or unique_already_built)

func _has_building(building_id: int) -> bool:
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if is_instance_valid(tower) and not tower.is_queued_for_deletion() and tower.building_id == building_id:
			return true
	return false

func _has_energy_station() -> bool:
	return _has_building(ENERGY_STATION_ID)

## Статус уникального здания: первая стройка ещё идёт — «строится», идёт модернизация —
## «улучшается», иначе «уже построена». Понятия те же, что в _current_building_level.
func _unique_building_status(building_id: int) -> String:
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if not is_instance_valid(tower) or tower.is_queued_for_deletion() or tower.building_id != building_id:
			continue
		if construction_states.has(tower):
			var state: Dictionary = construction_states[tower] as Dictionary
			return "улучшается" if bool(state.get("is_upgrade", false)) else "строится"
		return "уже построена"
	return ""

## Текущий уровень здания типа X среди живых: максимум по постройкам.
## Здание на первой стройке не считается, на модернизации считается со старым уровнем.
## Энергостанция считается, только пока питает (is_powering()).
func _current_building_level(building_id: int) -> int:
	if building_id == CENTRAL_BASE_ID:
		return base_upgrade_level if is_instance_valid(base) and base.health > 0.0 else 0
	var best: int = 0
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if not is_instance_valid(tower) or tower.is_queued_for_deletion():
			continue
		if tower.building_id != building_id or tower.health <= 0.0:
			continue
		var level: int = tower.upgrade_level + 1
		if construction_states.has(tower):
			var state: Dictionary = construction_states[tower] as Dictionary
			if not bool(state.get("is_upgrade", false)):
				continue
			var target: int = int(state.get("target_level", -1))
			if target > 0:
				level = mini(level, target - 1)
			elif bool(state.get("upgraded", false)):
				level -= 1
		var station: GrayboxEnergyStation = tower as GrayboxEnergyStation
		if station != null and not station.is_powering():
			continue
		best = maxi(best, maxi(level, 0))
	return best

func _building_requirement_met(building_id: int) -> bool:
	return _unmet_requirements(building_id).is_empty()

## Пары [id, уровень] из реестра, которые сейчас не выполнены.
func _unmet_requirements(building_id: int) -> Array[Dictionary]:
	var unmet: Array[Dictionary] = []
	for requirement: Variant in BUILDING_REGISTRY.requirements(building_id):
		var pair: Array = requirement as Array
		if pair.size() < 2:
			continue
		var required_id: int = int(pair[0])
		var required_level: int = int(pair[1])
		if _current_building_level(required_id) < required_level:
			unmet.append({"id": required_id, "level": required_level})
	return unmet

func _format_requirements(unmet: Array[Dictionary]) -> String:
	var parts: PackedStringArray = []
	for item: Dictionary in unmet:
		parts.append("%s ур.%d" % [BUILDING_REGISTRY.display_name(int(item["id"])), int(item["level"])])
	return ", ".join(parts)

## Все требования постройки для подсказки: имя, уровень и выполнено ли.
## «База ур.1» всегда выполнена и не показывается.
func _requirement_entries(building_id: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for requirement: Variant in BUILDING_REGISTRY.requirements(building_id):
		var pair: Array = requirement as Array
		if pair.size() < 2:
			continue
		var required_id: int = int(pair[0])
		var required_level: int = int(pair[1])
		if required_id == CENTRAL_BASE_ID and required_level <= 1:
			continue
		result.append({
			"id": required_id,
			"name": BUILDING_REGISTRY.display_name(required_id),
			"level": required_level,
			"met": _current_building_level(required_id) >= required_level,
		})
	return result

func _requirement_hint(building_id: int) -> String:
	var unmet: Array[Dictionary] = _unmet_requirements(building_id)
	if unmet.is_empty():
		return ""
	return "нужна: %s" % _format_requirements(unmet)

func _refresh_progression_ui() -> void:
	if is_instance_valid(actions_popup) and actions_popup.is_open:
		actions_popup.refresh(_action_entries(), _actions_status())

func _grant_experience(amount: int) -> void:
	enemy_kills += maxi(amount, 0)
	experience = enemy_kills
	var previous_rank: int = rank
	rank = 0
	for rank_index: int in range(RANK_THRESHOLDS.size()):
		if enemy_kills >= RANK_THRESHOLDS[rank_index]:
			rank = rank_index
	for unlocked_id: int in range(1, rank + 1):
		if not unlocked_action_ids.has(unlocked_id):
			unlocked_action_ids.append(unlocked_id)
			action_charges[unlocked_id] = int(action_charges.get(unlocked_id, 0)) + 1
	if previous_rank != rank:
		_update_hud("Новое звание: %s" % _rank_name())
	_refresh_progression_ui()

func _rank_name() -> String:
	return "Старшина" if rank >= 2 else "Сержант"





func _first_enemy() -> GrayboxBug:
	for enemy_node: Node in get_tree().get_nodes_in_group("graybox_enemies"):
		var enemy: GrayboxBug = enemy_node as GrayboxBug
		if is_instance_valid(enemy):
			return enemy
	return null

func _on_use_action_pressed() -> void:
	var action_id: int = int(selected_action)
	if not unlocked_action_ids.has(action_id) or int(action_charges.get(action_id, 0)) <= 0:
		_update_hud("Действие ещё не открыто или уже использовано")
		return
	action_charges[action_id] = int(action_charges.get(action_id, 0)) - 1
	var enemy: GrayboxBug = _first_enemy()
	match selected_action:
		"1":
			_set_fog_revealed(4.0)
			_update_hud("Разведывательный полёт: поле раскрыто")
		"2":
			if not base_selected and is_instance_valid(selected_tower) and construction_states.has(selected_tower):
				action_charges[action_id] = int(action_charges.get(action_id, 0)) + 1
				_update_hud("Быстрый ремонт недоступен во время модернизации")
			else:
				if base_selected:
					base.repair_full()
				elif is_instance_valid(selected_tower):
					selected_tower.repair_full()
				_update_hud("Быстрый ремонт применён")
		"3":
			if is_instance_valid(enemy):
				enemy.take_typed_damage(120.0, "fire")
			_update_hud("Бомба применена")
		"4":
			if is_instance_valid(enemy):
				enemy.take_typed_damage(999.0, "bullet")
			_update_hud("Быстрая смерть применена")
		"5":

			for enemy_node: Node in get_tree().get_nodes_in_group("graybox_enemies"):
				var target: GrayboxBug = enemy_node as GrayboxBug
				if is_instance_valid(target):
					target.paralyze(3.0)
			_update_hud("Враги парализованы")
		"6":
			for enemy_node: Node in get_tree().get_nodes_in_group("graybox_enemies"):
				var target: GrayboxBug = enemy_node as GrayboxBug
				if is_instance_valid(target):
					target.take_typed_damage(35.0, "fire")
			_update_hud("Ядовитый газ применён")
		"7":
			base.set_shield(250.0)
			_update_hud("Суперщит активирован")
		"8":
			base.set_invulnerable(4.0)
			_update_hud("Неразрушимость активирована")
		"9":
			for tower_node: Node in towers.get_children():
				var tower: GrayboxTower = tower_node as GrayboxTower
				if is_instance_valid(tower):
					tower.attack_range *= 1.25
			_update_hud("Радиус поражения увеличен")
		"10":
			for tower_node: Node in towers.get_children():
				var tower: GrayboxTower = tower_node as GrayboxTower
				if is_instance_valid(tower):
					tower.damage *= 2.0
			_update_hud("Экстремальная сила активирована")
		"12":
			for enemy_node: Node in get_tree().get_nodes_in_group("graybox_enemies"):
				var target: GrayboxBug = enemy_node as GrayboxBug
				if is_instance_valid(target):
					target.take_typed_damage(999.0, "energy")
			_update_hud("Интеллигентная бомба применена")
	_refresh_progression_ui()

func _research_station_node() -> GrayboxResearchStation:
	for tower_node: Node in towers.get_children():
		var station: GrayboxResearchStation = tower_node as GrayboxResearchStation
		if is_instance_valid(station) and not station.is_queued_for_deletion() and station.health > 0.0:
			return station
	return null

func _research_level_of(building_id: int) -> int:
	if building_id == ResearchSystem.STATION_ID:
		var station: GrayboxResearchStation = _research_station_node()
		return station.upgrade_level + 1 if is_instance_valid(station) else 0
	return _current_building_level(building_id)

func _research_station_busy_reason() -> String:
	var station: GrayboxResearchStation = _research_station_node()
	if not is_instance_valid(station):
		return "Нужна станция исследования"
	if construction_states.has(station):
		var state: Dictionary = construction_states[station] as Dictionary
		if bool(state.get("is_upgrade", false)):
			return "Идёт модернизация станции исследования"
		return "Станция исследования ещё строится"
	return ""

func _research_requirements_text(unmet: Array) -> String:
	var parts: Array[String] = []
	for requirement: Variant in unmet:
		if requirement is Array and (requirement as Array).size() >= 2:
			var pair: Array = requirement as Array
			parts.append("%s ур.%d" % [BUILDING_REGISTRY.display_name(int(pair[0])), int(pair[1])])
	return "нужно: " + ", ".join(parts)

func _capitalize_effect(text: String) -> String:
	if text.is_empty():
		return text
	return text.substr(0, 1).to_upper() + text.substr(1)


func _research_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var level_of: Callable = Callable(self, "_research_level_of")
	var busy_reason: String = _research_station_busy_reason()
	for branch: String in ResearchSystem.ORDER:
		var branch_data: Dictionary = ResearchSystem.BRANCHES[branch] as Dictionary
		var branch_level: int = research.level(branch)
		var complete: bool = research.is_complete(branch)
		var active_here: bool = research.active == branch
		var values: Array = branch_data["values"] as Array
		var unmet: Array = research.unmet(branch, level_of)
		var info_text: String = ""
		if complete:
			info_text = "Ур. %d/3 • %s" % [branch_level, _capitalize_effect(research.effect_text(branch))]
		elif branch_level == 0:
			info_text = _capitalize_effect(research.effect_text(branch, int(values[0])))
		else:
			info_text = "Ур. %d/3 • %s → %s" % [branch_level, _capitalize_effect(research.effect_text(branch)), research.effect_short_text(branch, int(values[branch_level]))]
		var cost: int = research.next_cost(branch)
		var meta_text: String = "Максимум" if complete else "%d $ • %d с" % [cost, int(research.next_time(branch))]
		var reason: String = ""
		if not complete and not unmet.is_empty():
			reason = _research_requirements_text(unmet)
		elif not complete and not active_here and not busy_reason.is_empty():
			reason = busy_reason
		var button_text: String = "НАЧАТЬ"
		var enabled: bool = false
		if active_here:
			button_text = "ОТМЕНИТЬ"
			enabled = true
		elif complete:
			button_text = "ГОТОВО"
		elif not reason.is_empty():
			button_text = "ЗАКРЫТО"
			enabled = true
		elif not research.active.is_empty():
			button_text = "ЗАНЯТО"
			meta_text += " • идёт другое исследование"
		elif credits < cost:
			meta_text += " • не хватает %d $" % (cost - credits)
		else:
			enabled = true
		entries.append({
			"id": branch,
			"name": str(branch_data["name"]),
			"info": info_text,
			"meta": meta_text,
			"button": button_text,
			"enabled": enabled,
			"locked_reason": reason,
			"progress": research.progress() if active_here else -1.0,
			"active": active_here,
		})
	return entries


func _process_research_popup_refresh(delta: float) -> void:
	if not is_instance_valid(research_popup) or not research_popup.is_open:
		_research_popup_refresh_accum = 0.0
		return
	_research_popup_refresh_accum += delta
	if _research_popup_refresh_accum < RESEARCH_POPUP_REFRESH_INTERVAL:
		return
	_research_popup_refresh_accum = 0.0
	if is_instance_valid(research_popup) and research_popup.is_open:
		research_popup.refresh(_research_entries())

func _refresh_research_popup() -> void:
	_research_popup_refresh_accum = 0.0
	if is_instance_valid(research_popup) and research_popup.is_open:
		research_popup.refresh(_research_entries())

func _close_research_popup() -> void:
	if is_instance_valid(research_popup) and research_popup.is_open:
		research_popup.close()

func _on_research_pressed() -> void:
	if intro_pending or game_paused or game_over:
		return
	var station: GrayboxResearchStation = _research_station_node()
	if not is_instance_valid(station):
		_update_hud("Для исследования нужна действующая станция исследования")
		return
	_close_building_action_panel()
	_research_popup_refresh_accum = 0.0
	research_popup.open(_research_entries())

func _on_research_branch_pressed(branch: String) -> void:
	if not ResearchSystem.BRANCHES.has(branch):
		return
	if research.active == branch:
		var refund: int = research.cancel()
		credits += refund
		_update_hud("Исследование отменено, возвращено %d $" % refund)
		_refresh_research_popup()
		return
	if not research.active.is_empty():
		return
	var busy_reason: String = _research_station_busy_reason()
	if not busy_reason.is_empty():
		_update_hud(busy_reason)
		_refresh_research_popup()
		return
	var level_of: Callable = Callable(self, "_research_level_of")
	var unmet: Array = research.unmet(branch, level_of)
	if not unmet.is_empty():
		_update_hud("Не выполнены требования — " + _research_requirements_text(unmet))
		_refresh_research_popup()
		return
	var cost: int = research.next_cost(branch)
	if credits < cost:
		_on_hud_money_short()
		_update_hud("Недостаточно ресурсов для исследования")
		_refresh_research_popup()
		return
	var paid: int = research.start(branch, credits, level_of)
	if paid <= 0:
		return
	credits -= paid
	_hud_spend(paid)
	var branch_name: String = str((ResearchSystem.BRANCHES[branch] as Dictionary)["name"])
	_update_hud("Исследование началось: %s" % branch_name)
	_refresh_research_popup()

func _process_research(delta: float) -> void:
	if research.active.is_empty():
		return
	if not is_instance_valid(_research_station_node()):
		research.interrupt()
		_update_hud("Станция исследования потеряна: исследование прервано")
		_refresh_research_popup()
		return
	var completed_branch: String = research.tick(delta * maxf(research_speed, 0.0))
	if completed_branch.is_empty():
		return
	_apply_research_bonuses()
	var completed_name: String = str((ResearchSystem.BRANCHES[completed_branch] as Dictionary)["name"])
	_update_hud("Исследование завершено: %s ур.%d" % [completed_name, research.level(completed_branch)])
	_refresh_research_popup()

func _stop_research_on_station_loss() -> void:
	if research.active.is_empty():
		return
	if is_instance_valid(_research_station_node()):
		return
	research.interrupt()
	_update_hud("Станция исследования потеряна: исследование прервано")
	_refresh_research_popup()

func _apply_research_bonus_to_tower(tower: GrayboxTower) -> void:
	if not is_instance_valid(tower):
		return
	tower.set_research_bonus(float(research.value("radius")), float(research.value("attack")), float(research.value("armor")))

func _apply_research_bonuses() -> void:
	base.research_armor_bonus = float(research.value("armor"))
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if is_instance_valid(tower):
			_apply_research_bonus_to_tower(tower)
	_apply_shield_research_level()
	_invalidate_bug_danger_map()

func _apply_shield_research_level() -> void:
	var shield_level: int = research.level("shield")
	if is_instance_valid(base) and base.building_shield != null:
		base.building_shield.set_research_level(shield_level)
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if is_instance_valid(tower) and tower.shield != null:
			tower.shield.set_research_level(shield_level)

## Щит здания (019): монтаж за 1000 $, работа от живой энергостанции, восстановление 5/с после паузы 5 с.
func _energy_station_powered() -> bool:
	for node: Node in get_tree().get_nodes_in_group(GrayboxEnergyStation.POWER_GROUP):
		var station: GrayboxEnergyStation = node as GrayboxEnergyStation
		if station != null and station.is_powering():
			return true
	return false

func _shield_of(target: Node) -> BuildingShield:
	if target is GrayboxTower:
		return (target as GrayboxTower).shield
	if target is GrayboxBase:
		return (target as GrayboxBase).building_shield
	return null

func _shield_dome_of(target: Node) -> ShieldDome:
	if target is GrayboxTower:
		return (target as GrayboxTower).shield_dome
	if target is GrayboxBase:
		return (target as GrayboxBase).shield_dome
	return null

func _process_building_shields(delta: float) -> void:
	var powered: bool = _energy_station_powered()
	# 036: уровень исследования щита один на кадр, а не на каждое здание.
	var shield_level: int = research.level("shield")
	if is_instance_valid(base):
		_tick_building_shield(base, base.building_shield, base.shield_dome, delta, powered, shield_level)
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if is_instance_valid(tower) and not tower.is_queued_for_deletion():
			_tick_building_shield(tower, tower.shield, tower.shield_dome, delta, powered, shield_level)

func _tick_building_shield(target: Node, shield: BuildingShield, dome: ShieldDome, delta: float, powered: bool, shield_level: int) -> void:
	if dome != null:
		dome.powered = powered
	if shield == null:
		return
	shield.tick(delta, powered, shield_level)
	if shield.mounted_now:
		shield.mounted_now = false
		var installed_capacity: int = int(round(shield.capacity))
		_update_hud(("База: щит установлен (+%d)" if target == base else "Здание: щит установлен (+%d)") % installed_capacity)
		_update_tower_info()
	if shield.broken_now:
		shield.broken_now = false
		_update_hud("Щит сорван: нужен новый монтаж за %d $" % BuildingShield.COST)
		_update_tower_info()

func _start_shield_mount(target: Node) -> bool:
	if not is_instance_valid(target):
		return false
	var shield: BuildingShield = _shield_of(target)
	if shield == null:
		return false
	var busy: bool = (target is GrayboxTower and construction_states.has(target)) or (target is GrayboxBase and not base_upgrade_state.is_empty())
	if busy:
		_update_hud("Нельзя монтировать щит во время стройки или модернизации")
		return false
	if shield.is_installed() or shield.is_mounting():
		return false
	if research.level("shield") <= 0:
		_update_hud("Сначала исследуйте «Щитовое прикрытие»")
		return false
	if credits < BuildingShield.COST:
		_on_hud_money_short()
		_update_hud("Недостаточно средств для монтажа щита")
		return false
	credits -= BuildingShield.COST
	_hud_spend(BuildingShield.COST)
	shield.start_mount()
	_update_hud("Монтаж щита начат")
	_update_tower_info()
	_refresh_progression_ui()
	return true

## Монтаж не скрывает здание и не выключает стрельбу (решение 020): отменяем только таймер.
func _cancel_shield_mount(target: Node) -> void:
	if not is_instance_valid(target):
		return
	var shield: BuildingShield = _shield_of(target)
	if shield != null and shield.is_mounting():
		shield.cancel_mount()

func _on_shield_button_pressed() -> void:
	var target: Node = base if base_selected and is_instance_valid(base) else selected_tower
	if _start_shield_mount(target):
		_close_building_action_panel()

func _on_actions_button_pressed() -> void:
	if intro_pending or game_paused or game_over:
		return
	building_action_panel_active = false
	if actions_popup.is_open:
		actions_popup.close()
	else:
		actions_popup.open(_action_entries(), _actions_status())
	_refresh_progression_ui()

## Карточки действий: закрытые получают locked_reason (сколько убитых жуков нужно до звания).
func _action_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for action_key: Variant in ACTION_NAMES.keys():
		var action_id: int = int(action_key)
		var reason: String = ""
		if not unlocked_action_ids.has(action_id):
			reason = "убить жуков: %d" % RANK_THRESHOLDS[action_id] if action_id < RANK_THRESHOLDS.size() else "пока недоступно"
		entries.append({
			"id": action_id,
			"name": str(ACTION_NAMES[action_key]),
			"locked_reason": reason,
			"charges": int(action_charges.get(action_id, 0)),
		})
	return entries

func _actions_status() -> String:
	return "Звание %d • убито жуков %s" % [rank, _experience_text()]

func _on_actions_popup_apply(action_id: int) -> void:
	selected_action = str(action_id)
	_on_use_action_pressed()
	actions_popup.refresh(_action_entries(), _actions_status())

func _show_progression_notice(message: String) -> void:
	notice_queue.append(message)
	if not notice_open:
		_show_next_notice()

func _show_next_notice() -> void:
	if notice_queue.is_empty():
		notice_open = false
		progression_notice.visible = false
		return
	notice_open = true
	progression_notice.visible = true
	_fit_overlay_to_screen(progression_notice)
	notice_message.text = notice_queue.pop_front()
	notice_scroll.scroll_vertical = 0
	get_tree().paused = true

func _on_notice_confirmed() -> void:
	get_tree().paused = false
	_show_next_notice()

func _toggle_pause() -> void:
	_set_game_paused(not game_paused)

func _set_game_paused(value: bool) -> void:
	if intro_pending and value:
		return
	if game_over and value:
		return
	game_paused = value
	if test_hud_panel.visible:
		test_hud_panel.visible = false
	get_tree().paused = value
	pause_button.text = "ПРОДОЛЖИТЬ" if value else "ПАУЗА"
	pause_menu.visible = value
	pause_menu.z_index = 1000
	_fit_overlay_to_screen(pause_menu)
	if not value and is_instance_valid(settings_popup):
		settings_popup.visible = false
	if value:
		if is_instance_valid(research_popup):
			research_popup.close_now()
		_save_game()
		pause_stats.text = "Время игры: %s\nОчки: %d   Уровень игрока: %d\nЧин: %s" % [_format_duration(play_time), score, rank + 1, _rank_name()]
		pause_menu_status.text = "Игра приостановлена"
		_update_hud("Пауза")
	else:
		_update_hud("Игра продолжается")

func _on_pause_save_pressed() -> void:
	_save_game()
	pause_menu_status.text = "Прогресс сохранён. Можно продолжить игру."

func _on_pause_continue_pressed() -> void:
	_set_game_paused(false)

func _on_pause_settings_pressed() -> void:
	settings_popup.open()

func _on_pause_menu_pressed() -> void:
	_save_game()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/start_menu.tscn")

func _set_fog_revealed(duration: float) -> void:
	for fog_name: String in ["FogTop", "FogBottom", "FogLeft", "FogRight"]:
		var fog: ColorRect = get_node("Playfield/" + fog_name) as ColorRect
		fog.color.a = 0.0
	action_active_until = Time.get_ticks_msec() / 1000.0 + duration

func _on_building_picker_selected(index: int) -> void:
	var building_id: int = building_picker.get_item_id(index)
	_select_building_from_palette(building_id)

func _on_building_151_pressed() -> void:
	_select_building_from_palette(151)

func _on_building_153_pressed() -> void:
	_select_building_from_palette(153)

func _on_building_155_pressed() -> void:
	_select_building_from_palette(SOLDIERS_ID)

func _on_build_button_pressed() -> void:
	if intro_pending:
		return
	if build_mode and placement_preview_valid:
		_try_build_tower(entities.to_global(_slice_world_from_cell(placement_preview_cell)))
		return
	build_mode = true
	cancel_build_button.visible = true
	base_selected = false
	selected_tower = null
	placement_preview_cell = Vector2i(-1, -1)
	placement_preview_valid = false
	build_button.text = "Выбери клетку"
	_update_tower_info()
	_update_hud("Коснись свободной клетки на карте")

func _on_cancel_build_button_pressed() -> void:
	build_mode = false
	cancel_build_button.visible = false
	placement_preview_cell = Vector2i(-1, -1)
	placement_preview_valid = false
	build_preview.visible = false
	selected_build_level = 1
	_update_selected_building()
	_update_hud("Размещение отменено")

func _update_build_preview() -> void:
	if not build_mode:
		build_preview.visible = false
		return
	var local_position: Vector2 = entities.to_local(build_cursor_position)
	var cell: Vector2i = _cell_from_position(local_position)
	var clamped_cell: Vector2i = Vector2i(clampi(cell.x, 0, MapGrid.WIDTH - 1), clampi(cell.y, 0, MapGrid.HEIGHT - 1))
	# Показываем реально занимаемую область: footprint здания плюс кольцо зазора в 1 клетку
	# (те же клетки, что _clearance_cells помечает занятыми). Для солдат 1x1 это область 3x3.
	var occupied_cells: Array[Vector2i] = _clearance_cells(clamped_cell, selected_building_id)
	var min_cell: Vector2i = occupied_cells[0]
	var max_cell: Vector2i = occupied_cells[0]
	for occupied_cell: Vector2i in occupied_cells:
		min_cell = Vector2i(mini(min_cell.x, occupied_cell.x), mini(min_cell.y, occupied_cell.y))
		max_cell = Vector2i(maxi(max_cell.x, occupied_cell.x), maxi(max_cell.y, occupied_cell.y))
	build_preview.position = (_slice_world_from_cell(min_cell) + _slice_world_from_cell(max_cell)) * 0.5
	var half_size: Vector2 = Vector2(max_cell - min_cell + Vector2i.ONE) * MapGrid.CELL_SIZE * 0.5
	build_preview.polygon = PackedVector2Array([Vector2(-half_size.x, -half_size.y), Vector2(half_size.x, -half_size.y), Vector2(half_size.x, half_size.y), Vector2(-half_size.x, half_size.y)])
	build_preview.visible = true
	placement_preview_cell = cell
	placement_preview_valid = _can_build_at(local_position, cell)
	build_preview.color = Color(0.2, 0.9, 0.45, 0.55) if placement_preview_valid else Color(0.95, 0.2, 0.2, 0.5)
	build_button.text = "Выбери клетку" if not placement_preview_valid else "Разместить здесь"
	build_button.disabled = not SUPPORTED_BUILDING_IDS.has(selected_building_id) or credits < _build_cost_at(selected_building_id, selected_build_level)

func _build_cost(building_id: int) -> int:
	var profile: Dictionary = BUILDING_REGISTRY.profile(building_id)
	if profile.is_empty():
		return TEMPORARY_TOWER_COST
	return BUILDING_REGISTRY.prototype_cost(building_id)

## Цена постройки сразу на уровне level (1..3). Уровень 1 = обычная цена.
func _build_cost_at(building_id: int, level: int) -> int:
	level = clampi(level, 1, 3)
	if level <= 1:
		return _build_cost(building_id)
	if BUILDING_REGISTRY.profile(building_id).is_empty():
		return _build_cost(building_id)
	return BUILDING_REGISTRY.direct_build_cost(building_id, level)

func _building_footprint(building_id: int) -> Vector2i:
	return BUILDING_REGISTRY.footprint(building_id)

## Где стоит узел здания. Footprint 2x2 занимает клетки якорь..якорь+1, поэтому его центр на пол-клетки дальше
## якорной клетки по x и y. Энергостанцию ставим в этот центр: арт, пятно и площадка стройки привязаны к центру
## основания, иначе здание выглядит смещённым относительно занятых клеток и зазора.
func _building_world_position(cell: Vector2i, building_id: int) -> Vector2:
	var position_in_world: Vector2 = _slice_world_from_cell(cell)
	if building_id != ENERGY_STATION_ID and building_id != LASER_TOWER_ID and building_id != RESEARCH_STATION_ID:
		return position_in_world
	var footprint: Vector2i = _building_footprint(building_id)
	var half_x: float = float(footprint.x - 1) * 0.5
	var half_y: float = float(footprint.y - 1) * 0.5
	var drop_px: float = 0.0
	if building_id == ENERGY_STATION_ID:
		drop_px = ENERGY_STATION_DROP_PX
	elif building_id == RESEARCH_STATION_ID:
		drop_px = RESEARCH_STATION_DROP_PX
	else:
		drop_px = LASER_TOWER_DROP_PX
	return position_in_world + Vector2(half_x - floorf(half_x), half_y - floorf(half_y)) * MapGrid.CELL_SIZE + Vector2(0.0, drop_px)

func _footprint_cells(anchor: Vector2i, building_id: int) -> Array[Vector2i]:
	var footprint: Vector2i = _building_footprint(building_id)
	var start: Vector2i = anchor - Vector2i(floori(float(footprint.x - 1) / 2.0), floori(float(footprint.y - 1) / 2.0))
	var cells: Array[Vector2i] = []
	for y: int in footprint.y:
		for x: int in footprint.x:
			cells.append(start + Vector2i(x, y))
	return cells

func _clearance_cells(anchor: Vector2i, building_id: int) -> Array[Vector2i]:
	var blocked: Array[Vector2i] = []
	for occupied_cell: Vector2i in _footprint_cells(anchor, building_id):
		for y: int in range(-1, 2):
			for x: int in range(-1, 2):
				var clearance_cell: Vector2i = occupied_cell + Vector2i(x, y)
				if not blocked.has(clearance_cell):
					blocked.append(clearance_cell)
	return blocked

func _add_contact_shadow(parent_node: Node2D, shadow_scale: Vector2, alpha: float) -> void:
	var shadow: Polygon2D = Polygon2D.new()
	shadow.name = "ContactShadow"
	shadow.polygon = PackedVector2Array([Vector2(-70, 18), Vector2(-48, 30), Vector2(0, 38), Vector2(48, 30), Vector2(70, 18), Vector2(48, 8), Vector2(0, 4), Vector2(-48, 8)])
	shadow.scale = shadow_scale
	shadow.color = Color(0.01, 0.008, 0.006, alpha)
	shadow.z_index = -1
	parent_node.add_child(shadow)

func _register_rock_formations() -> void:
	# Расстановка группами с проверкой путей к базе: scripts/rock_placement.gd (план ROCKS-1, R5).
	# Одиночная скала возле базы (base + (235, -175)) убрана: она не прошла бы правило «не ближе 300 px к базе».
	var placements: Array[Dictionary] = RockPlacement.generate(grid, base.position, MAP_HALF_EXTENT, RockPlacement.ROCK_SEED)
	for placement: Dictionary in placements:
		var rock: RockFormation = ROCK_FORMATION_SCENE.instantiate() as RockFormation
		rock.position = placement["position"] as Vector2
		rock.apply_variant(int(placement["variant"]), float(placement["size_jitter"]))
		if bool(placement["flipped"]):
			rock.set_flipped(true)
		entities.add_child(rock)
		RockPlacement.block_rock_on_grid(grid, rock.blocking_ellipse_in_world())

func _can_build_at(local_position: Vector2, cell: Vector2i) -> bool:
	if not SUPPORTED_BUILDING_IDS.has(selected_building_id) or credits < _build_cost_at(selected_building_id, selected_build_level):
		return false
	var selected_profile: Dictionary = BUILDING_REGISTRY.profile(selected_building_id)
	if bool(selected_profile.get("unique", false)) and _has_building(selected_building_id):
		return false
	if not _building_requirement_met(selected_building_id):
		return false
	# Рядом с базой решает сетка: клетки арта базы заняты, зазор даёт кольцо самого здания.
	# The building itself must fit inside the map.
	for footprint_cell: Vector2i in _footprint_cells(cell, selected_building_id):
		if not grid.is_valid_cell(footprint_cell) or not grid.is_buildable(footprint_cell):
			return false
	# Clearance is an in-map gameplay buffer. Cells outside the map must not
	# make an otherwise valid edge placement fail.
	for blocked_cell: Vector2i in _clearance_cells(cell, selected_building_id):
		if grid.is_valid_cell(blocked_cell) and not grid.is_buildable(blocked_cell):
			return false
	return true

func _tower_invested(tower: GrayboxTower) -> int:
	if tower.invested_cost > 0:
		return tower.invested_cost
	return BUILDING_REGISTRY.invested_cost_for_level(tower.building_id, tower.upgrade_level + 1)

func _sell_refund(invested: int, current_health: float = -1.0, maximum_health: float = -1.0) -> int:
	var full_refund: float = float(maxi(invested, 0)) * 0.5
	if maximum_health > 0.0 and current_health >= 0.0:
		full_refund *= clampf(current_health / maximum_health, 0.0, 1.0)
	return floori(full_refund)

func _repair_cost(maximum_health: float, current_health: float) -> int:
	return ceili(maxf(maximum_health - current_health, 0.0) * REPAIR_COST_PER_HP)

func _update_action_buttons() -> void:
	building_picker.disabled = build_mode
	var has_tower: bool = is_instance_valid(selected_tower)
	var has_base: bool = base_selected and is_instance_valid(base)
	var selected_sell_refund: int = _sell_refund(_tower_invested(selected_tower), selected_tower.health, selected_tower.max_health) if has_tower else 0
	var tower_constructing: bool = has_tower and construction_states.has(selected_tower)
	var tower_repair_cost: int = _repair_cost(selected_tower.max_health, selected_tower.health) if has_tower else 0
	var base_repair_cost: int = _repair_cost(base.max_health, base.health) if has_base else 0
	var base_upgrade_cost: int = _base_upgrade_cost() if has_base else 0
	var selected_repair_cost: int = tower_repair_cost if has_tower else base_repair_cost
	var tower_repairing: bool = has_tower and repair_states.has(selected_tower)
	var base_repairing: bool = has_base and repair_states.has(base)
	var shield_mounting: bool = (has_tower and selected_tower.shield != null and selected_tower.shield.is_mounting()) or (has_base and base.building_shield != null and base.building_shield.is_mounting())
	upgrade_button.visible = has_tower or has_base
	repair_button.visible = (has_tower and selected_tower.health < selected_tower.max_health) or (has_base and base.health < base.max_health)
	sell_button.visible = has_tower
	upgrade_button.disabled = shield_mounting or tower_constructing or (has_base and (base_upgrade_level >= 3 or credits < base_upgrade_cost or not base_upgrade_state.is_empty())) or (has_tower and (selected_tower.upgrade_level >= selected_tower.max_upgrade_level or credits < selected_tower.upgrade_cost)) or (not has_tower and not has_base)
	repair_button.disabled = tower_constructing or (not has_tower and not has_base) or (has_tower and (selected_tower.health >= selected_tower.max_health or (credits <= 0 and not tower_repairing))) or (has_base and (base.health >= base.max_health or (credits <= 0 and not base_repairing)))
	sell_button.disabled = not has_tower or tower_constructing
	if has_base:
		upgrade_button.text = "Модернизировать базу (%d)" % base_upgrade_cost
	elif has_tower:
		upgrade_button.text = "Модернизировать (%d)" % selected_tower.upgrade_cost
	else:
		upgrade_button.text = "Модернизировать"
	repair_button.text = "Остановить ремонт" if (tower_repairing or base_repairing) else "Ремонтировать (%d)" % selected_repair_cost
	sell_button.text = "Снести (+%d)" % selected_sell_refund
	if (game_paused or game_over or intro_pending) and is_instance_valid(actions_popup) and actions_popup.is_open:
		actions_popup.close()
	if (game_paused or game_over or intro_pending) and is_instance_valid(research_popup) and research_popup.is_open:
		research_popup.close_now()
	if building_action_panel_active:
		_refresh_building_card(has_tower, has_base, selected_sell_refund, selected_repair_cost, tower_repairing or base_repairing, tower_constructing)
	else:
		building_card.close()
	build_button.disabled = not SUPPORTED_BUILDING_IDS.has(selected_building_id) or credits < _build_cost_at(selected_building_id, selected_build_level)

## Данные карточки здания (U4): имя, иконка, уровень, ОЖ, статы со сравнением следующего уровня, прогресс и кнопки.
func _refresh_building_card(has_tower: bool, has_base: bool, sell_refund: int, repair_cost: int, repairing: bool, constructing: bool) -> void:
	if not has_tower and not has_base:
		_close_building_action_panel()
		return
	var data: Dictionary = {"money": credits}
	data["can_jump"] = false
	data["jump_level"] = 0
	data["jump_cost"] = 0
	data["jump_time"] = 0
	var stats: Array[Dictionary] = []
	var upgrade_enabled: bool = false
	var upgrade_cost: int = 0
	var upgrade_text: String = "МОДЕРНИЗИРОВАТЬ"
	var progress_label: String = ""
	var progress: float = 0.0
	if has_base:
		data["title"] = "ЦЕНТРАЛЬНАЯ БАЗА"
		data["icon"] = _building_icon(-1, base_upgrade_level - 1)
		data["level"] = base_upgrade_level - 1
		data["max_level"] = 2
		data["health"] = base.health
		data["max_health"] = base.max_health
		stats.append({"key": "health", "value": base.max_health})
		stats.append({"key": "armor", "value": base.defense + base.research_armor_bonus})
		upgrade_cost = _base_upgrade_cost()
		var base_shield_mounting: bool = base.building_shield != null and base.building_shield.is_mounting()
		if base_upgrade_level >= 3:
			upgrade_text = "МАКСИМАЛЬНЫЙ УРОВЕНЬ"
		else:
			upgrade_enabled = base_upgrade_state.is_empty() and not base_shield_mounting
		if not base_upgrade_state.is_empty():
			progress_label = "МОДЕРНИЗАЦИЯ"
			progress = clampf(float(base_upgrade_state.get("elapsed", 0.0)) / maxf(float(base_upgrade_state.get("duration", 1.0)), 0.01), 0.0, 1.0)
		elif base_shield_mounting:
			progress_label = "МОНТАЖ ЩИТА  %d с" % ceili((1.0 - base.building_shield.mount_progress()) * base.building_shield.mount_duration)
			progress = base.building_shield.mount_progress()
	else:
		var tower: GrayboxTower = selected_tower
		var profile: Dictionary = tower.profile
		var tower_shield_mounting: bool = tower.shield != null and tower.shield.is_mounting()
		var can_upgrade: bool = tower.upgrade_level < tower.max_upgrade_level and not constructing and not tower_shield_mounting
		data["title"] = _display_building_name(tower.building_id, "Оборонительное сооружение").to_upper()
		data["icon"] = _building_icon(tower.building_id, tower.upgrade_level)
		data["level"] = tower.upgrade_level
		data["max_level"] = tower.max_upgrade_level
		data["health"] = tower.health
		data["max_health"] = tower.max_health
		var health_stat: Dictionary = {"key": "health", "value": tower.max_health}
		var health_levels: Variant = profile.get("level_health", [])
		if can_upgrade and health_levels is Array and (health_levels as Array).size() > tower.upgrade_level + 1:
			health_stat["next"] = float((health_levels as Array)[tower.upgrade_level + 1])
		elif can_upgrade and float(profile.get("upgrade_health_bonus", 0.0)) > 0.0:
			health_stat["next"] = tower.max_health + float(profile.get("upgrade_health_bonus", 0.0))
		stats.append(health_stat)
		if profile.has("defense"):
			var defense_stat: Dictionary = {"key": "armor", "value": tower.defense_value + tower.research_armor_bonus}
			if can_upgrade and float(profile.get("upgrade_defense_bonus", 0.0)) > 0.0:
				defense_stat["next"] = tower.defense_value + float(profile.get("upgrade_defense_bonus", 0.0)) + tower.research_armor_bonus
			stats.append(defense_stat)
		if profile.has("attack"):
			var attack_stat: Dictionary = {"key": "attack", "value": tower.attack_value()}
			var attack_levels: Variant = profile.get("level_attack", [])
			if can_upgrade and attack_levels is Array and (attack_levels as Array).size() > tower.upgrade_level + 1:
				attack_stat["next"] = float((attack_levels as Array)[tower.upgrade_level + 1]) + tower.research_attack_bonus
			elif can_upgrade:
				var attack_bonus: float = float(profile.get("upgrade_attack_bonus", 0.0))
				var attack_next_base: float = tower.damage + attack_bonus if attack_bonus > 0.0 else tower.damage * 1.5
				attack_stat["next"] = attack_next_base + tower.research_attack_bonus
			stats.append(attack_stat)
		if profile.has("radius"):
			stats.append({"key": "range", "value": tower.radius_value + tower.research_radius_bonus})
		upgrade_cost = tower.upgrade_cost
		upgrade_enabled = can_upgrade
		var current_level: int = tower.upgrade_level + 1
		var highest_level: int = mini(3, unlocked_level(tower.building_id))
		if not constructing and not tower_shield_mounting and highest_level >= current_level + 2:
			data["can_jump"] = true
			data["jump_level"] = highest_level
			data["jump_cost"] = BUILDING_REGISTRY.jump_upgrade_cost(tower.building_id, current_level, highest_level)
			data["jump_time"] = BUILDING_REGISTRY.jump_upgrade_time(tower.building_id, current_level, highest_level)
		if tower.upgrade_level >= tower.max_upgrade_level:
			upgrade_text = "МАКСИМАЛЬНЫЙ УРОВЕНЬ"
		if constructing:
			var site_state: Dictionary = construction_states[tower] as Dictionary
			var left: float = maxf(float(site_state["duration"]) - float(site_state["elapsed"]), 0.0)
			progress_label = ("МОДЕРНИЗАЦИЯ  %d с" if bool(site_state.get("is_upgrade", false)) else "СТРОИТЕЛЬСТВО  %d с") % ceili(left)
			progress = clampf(float(site_state["elapsed"]) / maxf(float(site_state["duration"]), 0.01), 0.0, 1.0)
		elif tower_shield_mounting:
			progress_label = "МОНТАЖ ЩИТА  %d с" % ceili((1.0 - tower.shield.mount_progress()) * tower.shield.mount_duration)
			progress = tower.shield.mount_progress()
	data["stats"] = stats
	data["progress_label"] = progress_label
	data["progress"] = progress
	data["upgrade"] = {"visible": true, "enabled": upgrade_enabled, "text": upgrade_text, "cost": upgrade_cost if upgrade_enabled else 0, "money": credits}
	data["repair"] = {
		"visible": repairing or (has_tower and selected_tower.health < selected_tower.max_health) or (has_base and base.health < base.max_health),
		"enabled": not repair_button.disabled,
		"text": "СТОП РЕМОНТ" if repairing else "РЕМОНТ %d $" % repair_cost,
	}
	data["sell"] = {"visible": has_tower, "enabled": not sell_button.disabled, "text": "СНЕСТИ +%d $" % sell_refund}
	var research_selected: bool = has_tower and is_instance_valid(selected_tower) and selected_tower is GrayboxResearchStation
	data["research"] = {"visible": research_selected, "enabled": research_selected, "text": "ИССЛЕДОВАНИЯ"}
	var shield_target: Node = base if has_base else (selected_tower as Node)
	var card_shield: BuildingShield = _shield_of(shield_target) if is_instance_valid(shield_target) else null
	var shield_level: int = research.level("shield")
	var building_busy: bool = constructing or (has_base and not base_upgrade_state.is_empty())
	var shield_visible: bool = shield_level > 0 and card_shield != null and not card_shield.is_installed() and not card_shield.is_mounting() and not building_busy
	data["shield"] = {
		"visible": shield_visible,
		"enabled": shield_visible,
		"text": "ЩИТ +%d • %d $" % [int(research.value("shield")), BuildingShield.COST],
	}
	data["shield_installed"] = card_shield != null and card_shield.is_installed()
	if data["shield_installed"]:
		data["shield_points"] = card_shield.points
		data["shield_capacity"] = card_shield.capacity
		data["shield_powered"] = _energy_station_powered()
	building_card.update_data(data)
	building_card.open()

func _on_upgrade_button_pressed() -> void:
	if base_selected:
		_upgrade_base()
	else:
		_upgrade_first_tower()
	_close_building_action_panel()

func _base_upgrade_cost() -> int:
	return BUILDING_REGISTRY.jump_upgrade_cost(base.building_id, base_upgrade_level, base_upgrade_level + 1)

func _upgrade_base() -> void:
	if base.building_shield != null and base.building_shield.is_mounting():
		_update_hud("Нельзя модернизировать базу во время монтажа щита")
		return
	if base_upgrade_level >= 3 or not base_upgrade_state.is_empty():
		_update_hud("База уже улучшена или недостаточно ресурсов")
		return
	var price: int = _base_upgrade_cost()
	if credits < price:
		_on_hud_money_short()
		_update_hud("База уже улучшена или недостаточно ресурсов")
		return
	credits -= price
	_hud_spend(price)
	_start_base_upgrade()

## Модернизация базы: площадка стройки (как у энергостанции), модуль приподнимается над ней, в финале
## основание меняется на новый уровень. Эффекты уровня (разблокировки, номер) применяются по завершении.
func _start_base_upgrade() -> void:
	var duration: float = maxf(BUILDING_REGISTRY.upgrade_time_for_level(base.building_id, base_upgrade_level + 1), 1.0)
	var visual_on: bool = is_instance_valid(base.base_visual) and base.base_visual.available
	var site: ConstructionSiteV2 = null
	if visual_on:
		base.visual_begin_upgrade()
		if ConstructionSiteV2.is_available():
			site = ConstructionSiteV2.new()
			base.add_child(site)
			site.position = GrayboxBase.VISUAL_OFFSET
			# ширина площадки подогнана так, чтобы её масштаб совпал с масштабом арта базы (1010 px ромба = 1130 px спрайта)
			site.setup(BUILDING_REGISTRY.footprint(base.building_id).x, duration, true, base_upgrade_level + 1, base.base_visual.game_width_px * 1010.0 / BaseVisual.SPR_W)
	base_upgrade_state = {"site": site, "elapsed": 0.0, "duration": duration, "level_set": false}
	_update_hud("Модернизация началась")

func _process_base_upgrade(delta: float) -> void:
	if base_upgrade_state.is_empty():
		return
	if game_over or base.health <= 0.0 or base.visual_is_dying():
		_cancel_base_upgrade()
		return
	var st: Dictionary = base_upgrade_state
	st["elapsed"] = float(st["duration"]) if debug_fast_build else float(st["elapsed"]) + delta
	var duration: float = float(st["duration"])
	var p: float = clampf(float(st["elapsed"]) / duration, 0.0, 1.0)
	var grow: float = 1.0
	var site: ConstructionSiteV2 = st["site"] as ConstructionSiteV2 if is_instance_valid(st["site"]) else null
	if site != null:
		grow = site.set_progress(p)
	base.visual_upgrade_progress(p, duration, grow)
	var switch_now: bool = (site != null and site.in_finale() and grow <= 0.3) or (site == null and p >= 0.5)
	if switch_now and not bool(st["level_set"]):
		st["level_set"] = true
		base.set_visual_level(mini(base_upgrade_level + 1, 3))
	if p >= 1.0:
		_finish_base_upgrade()

func _cancel_base_upgrade() -> void:
	var site: ConstructionSiteV2 = base_upgrade_state.get("site") as ConstructionSiteV2 if is_instance_valid(base_upgrade_state.get("site")) else null
	if site != null:
		site.finish()
	base_upgrade_state = {}
	base.visual_end_upgrade()

func _finish_base_upgrade() -> void:
	var site: ConstructionSiteV2 = base_upgrade_state.get("site") as ConstructionSiteV2 if is_instance_valid(base_upgrade_state.get("site")) else null
	if site != null:
		site.finish()
	base_upgrade_state = {}
	base.visual_end_upgrade()
	base_upgrade_level = mini(base_upgrade_level + 1, 3)
	_record_max_level(base.building_id, base_upgrade_level)
	var health_levels: Variant = BUILDING_REGISTRY.profile(base.building_id).get("level_health", [])
	if health_levels is Array and base_upgrade_level - 1 < (health_levels as Array).size():
		var old_max_health: float = base.max_health
		base.max_health = float((health_levels as Array)[base_upgrade_level - 1])
		base.health = minf(base.health + (base.max_health - old_max_health), base.max_health)
		base.health_changed.emit(base.health, base.max_health)
	base.set_visual_level(base_upgrade_level)
	_update_building_picker_unlocks()
	_refresh_progression_ui()
	_update_hud("Центральная база улучшена до уровня %d" % base_upgrade_level)
	
func _on_repair_button_pressed() -> void:
	_toggle_repair()
	_close_building_action_panel()

func _toggle_repair() -> void:
	var target: Node = null
	if base_selected and is_instance_valid(base):
		target = base
	elif is_instance_valid(selected_tower):
		target = selected_tower
	if not is_instance_valid(target):
		return
	if construction_states.has(target):
		_update_hud("Ремонт недоступен во время модернизации")
		return
	if repair_states.has(target):
		repair_states.erase(target)
		_update_hud("Ремонт остановлен")
		_update_action_buttons()
		return
	var current_health: float = float(target.health)
	var maximum_health: float = float(target.max_health)
	if current_health >= maximum_health:
		return
	if credits <= 0:
		_update_hud("Not enough credits to repair [TEMPORARY_BALANCE]")
		return
	repair_states[target] = {"cost_remainder": 0.0}
	_update_hud("Ремонт начался: 2 ОЖ/сек, 3 $/ОЖ")

func _on_sell_button_pressed() -> void:
	_sell_selected_tower()
	_close_building_action_panel()

func _sell_selected_tower() -> void:
	if not is_instance_valid(selected_tower):
		return
	var tower_to_sell: GrayboxTower = selected_tower
	var refund: int = _sell_refund(_tower_invested(tower_to_sell), tower_to_sell.health, tower_to_sell.max_health)
	var footprint_variant: Variant = tower_footprints.get(tower_to_sell, [])
	if footprint_variant is Array:
		for footprint_cell: Variant in footprint_variant:
			if footprint_cell is Vector2i:
				grid.set_occupied(footprint_cell as Vector2i, false)
	tower_footprints.erase(tower_to_sell)
	tower_cells.erase(tower_to_sell)
	_invalidate_bug_danger_map()
	_cancel_shield_mount(tower_to_sell)
	selected_tower = null
	var sold_station: bool = tower_to_sell is GrayboxEnergyStation
	tower_to_sell.queue_free()
	_stop_research_on_station_loss()
	credits += refund
	_update_building_picker_unlocks()
	_update_building_palette()
	_update_tower_info()
	if sold_station and _laser_towers_unpowered_notice():
		return
	_update_hud("Selected tower sold: +%d credits" % refund)

## Есть ли живые лазерные башни, оставшиеся без питания. Если да — выводит предупреждение в HUD.
func _laser_towers_unpowered_notice(message: String = "Энергостанция потеряна: лазерные башни отключены") -> bool:
	for node: Node in get_tree().get_nodes_in_group(GrayboxEnergyStation.POWER_GROUP):
		var station := node as GrayboxEnergyStation
		if station != null and station.is_powering():
			return false
	for child: Node in towers.get_children():
		if child is GrayboxLaserTower and not child.is_queued_for_deletion() and (child as GrayboxLaserTower).health > 0.0:
			_update_hud(message)
			return true
	return false

func _collision_radius(node: Node2D) -> float:
	var collision_node: CollisionShape2D = node.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision_node == null or collision_node.shape == null:
		return 0.0
	var shape: Shape2D = collision_node.shape
	if shape is CircleShape2D:
		return (shape as CircleShape2D).radius
	if shape is RectangleShape2D:
		var rectangle: RectangleShape2D = shape as RectangleShape2D
		return rectangle.size.length() * 0.5
	return 0.0

func _update_hover_selection(screen_position: Vector2) -> void:
	if build_mode or intro_pending or game_paused or game_over or build_picker_open:
		hover_debug_radii.hide_radii()
		return
	if building_action_panel_active:
		return
	if _screen_point_hits_ui(screen_position):
		return
	var local_position: Vector2 = entities.to_local(screen_position)
	if _point_hits_base(local_position):
		base_selected = true
		selected_tower = null
		var base_radius: float = _collision_radius(base)
		hover_debug_radii.show_radii(base.position, base_radius, base_radius, 0.0)
		_update_tower_info()
		return
	var hovered_tower: GrayboxTower = _find_tower_at_position(local_position)
	if is_instance_valid(hovered_tower):
		base_selected = false
		selected_tower = hovered_tower
		var physical_radius: float = _collision_radius(hovered_tower)
		if physical_radius <= 0.0:
			if hovered_tower.building_id == ENERGY_STATION_ID or hovered_tower.building_id == RESEARCH_STATION_ID:
				physical_radius = 64.0
			else:
				physical_radius = 48.0
		hover_debug_radii.show_radii(hovered_tower.position, physical_radius, physical_radius, hovered_tower.range_px() if hovered_tower.combat_enabled else 0.0)
		_update_tower_info()
		return
	base_selected = false
	selected_tower = null
	hover_debug_radii.hide_radii()
	_update_tower_info()

func _select_or_build(screen_position: Vector2) -> void:
	if intro_pending or game_paused or game_over or build_picker_open:
		return
	if build_mode:
		build_cursor_position = screen_position
		var placement_position: Vector2 = entities.to_local(screen_position)
		var placement_cell: Vector2i = _cell_from_position(placement_position)
		placement_preview_cell = placement_cell
		placement_preview_valid = _can_build_at(placement_position, placement_cell)
		if placement_preview_valid:
			_try_build_tower(screen_position)
		else:
			_update_hud("Клетка недоступна — выбери свободную клетку")
		return
	var local_position: Vector2 = entities.to_local(screen_position)
	if _point_hits_base(local_position):
		base_selected = true
		selected_tower = null
		building_action_panel_active = true
		_update_tower_info()
		_update_hud("Выбрана центральная база")
		return
	var tower: GrayboxTower = _find_tower_at_position(local_position)
	if is_instance_valid(tower):
		base_selected = false
		selected_tower = tower
		building_action_panel_active = true
		_update_tower_info()
		_update_hud("Выбрано здание")
		return
	if screen_position.x < 20.0 or screen_position.x > playfield.size.x - 20.0 or screen_position.y < 20.0 or screen_position.y > playfield.size.y - 20.0:
		return
	building_action_panel_active = false
	var candidate_cell: Vector2i = _cell_from_position(local_position)
	if not grid.is_valid_cell(candidate_cell):
		return
	# Меню открывается по клику на любую точку карты (включая скалы), кроме базы и зданий
	# (они обработаны выше). Подходит ли клетка для постройки, проверяется позже,
	# когда игрок выбирает место в режиме размещения (_can_build_at).
	pending_build_cell = candidate_cell
	pending_build_screen_position = screen_position
	build_palette_popup.open(_palette_entries(), credits)
	build_picker_open = true

## Данные карточек палитры. Закрытая карточка получает locked (её ещё можно выбрать),
## status для уникального здания и полный список требований для подсказки.
func _palette_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for building_id: int in BUILD_PALETTE_SUPPORTED_IDS:
		var registry_profile: Dictionary = BUILDING_REGISTRY.profile(building_id)
		var balance_profile: Dictionary = GameBalance.BUILDINGS.get(building_id, {})
		var unmet: Array[Dictionary] = _unmet_requirements(building_id)
		var unique_built: bool = bool(registry_profile.get("unique", false)) and _has_building(building_id)
		var locked: bool = not unmet.is_empty() or unique_built
		var status: String = ""
		if unique_built:
			status = _unique_building_status(building_id)
			if status.is_empty():
				status = "уже построена"
		var stats: Dictionary = {}
		if registry_profile.has("max_health"):
			stats["health"] = float(registry_profile["max_health"])
		if registry_profile.has("defense"):
			stats["armor"] = float(registry_profile["defense"]) + float(research.value("armor"))
		if registry_profile.has("attack"):
			stats["attack"] = float(registry_profile["attack"]) + float(research.value("attack"))
		if registry_profile.has("radius"):
			stats["range"] = float(registry_profile["radius"]) + float(research.value("radius"))
		var available_levels: int = unlocked_level(building_id)
		var level_costs: Array[int] = []
		for level: int in range(1, available_levels + 1):
			level_costs.append(_build_cost_at(building_id, level))
		entries.append({
			"id": building_id,
			"name": _display_building_name(building_id, str(balance_profile.get("name", "Постройка"))),
			"cost": _build_cost(building_id),
			"icon": _building_icon(building_id, 0),
			"locked": locked,
			"status": status,
			"requirements": _requirement_entries(building_id),
			"stats": stats,
			"unlocked_level": available_levels,
			"level_costs": level_costs,
		})
	return entries

func _find_tower_at_position(local_position: Vector2) -> GrayboxTower:
	var best_tower: GrayboxTower
	var best_distance: float = INF
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if not is_instance_valid(tower):
			continue
		var distance_limit: float = _collision_radius(tower)
		if distance_limit <= 0.0:
			distance_limit = 72.0
		var distance: float = tower.position.distance_to(local_position)
		if distance <= distance_limit and distance <= best_distance:
			best_distance = distance
			best_tower = tower
	return best_tower

func _scene_for_building(building_id: int) -> PackedScene:
	var profile: Dictionary = BUILDING_REGISTRY.profile(building_id)
	var scene_path: String = str(profile.get("scene_path", ""))
	if not scene_path.is_empty():
		var scene: PackedScene = load(scene_path) as PackedScene
		if scene != null:
			return scene
	return CENTRAL_BASE_TEMPLATE_SCENE

func _try_build_tower(screen_position: Vector2) -> void:
	if intro_pending or game_paused or game_over or build_picker_open:
		return
	if build_mode and not placement_preview_valid:
		var proposed_position: Vector2 = entities.to_local(screen_position)
		var proposed_cell: Vector2i = _cell_from_position(proposed_position)
		placement_preview_cell = proposed_cell
		placement_preview_valid = _can_build_at(proposed_position, proposed_cell)
		if not placement_preview_valid:
			_update_hud("Сначала выбери свободную клетку на карте")
			return
	if not SUPPORTED_BUILDING_IDS.has(selected_building_id):
		_update_hud("Selected building has no graybox scene yet")
		return
	if credits < _build_cost_at(selected_building_id, selected_build_level):
		_on_hud_money_short()
		_update_hud("Недостаточно ресурсов [TEMPORARY_BALANCE]")
		return
	if not _building_requirement_met(selected_building_id):
		_update_hud(_requirement_hint(selected_building_id))
		return
	var local_position: Vector2 = entities.to_local(screen_position)
	var world_cell: Vector2i = _cell_from_position(local_position)
	if not grid.is_valid_cell(world_cell):
		_update_hud("Клетка находится за пределами карты")
		return
	if local_position.distance_to(base.position) < 80.0:
		_update_hud("Держись подальше от базы")
		return
	var cell: Vector2i = world_cell
	if build_mode and (cell != placement_preview_cell or not placement_preview_valid):
		_update_hud("Выбери свободную подсвеченную клетку")
		return
	if not _can_build_at(local_position, cell):
		_update_hud("Эта клетка занята или недоступна")
		return
	var building_scene: PackedScene = _scene_for_building(selected_building_id)
	var build_level: int = clampi(selected_build_level, 1, unlocked_level(selected_building_id))
	var build_price: int = _build_cost_at(selected_building_id, build_level)
	var tower: GrayboxTower = building_scene.instantiate() as GrayboxTower
	tower.building_id = selected_building_id
	tower.position = _building_world_position(cell, selected_building_id)
	tower.z_index = 5
	towers.add_child(tower)
	_apply_research_bonus_to_tower(tower)
	var ground_wear: GroundWear = GroundWear.new()
	ground_wear.name = "GroundWear"
	tower.add_child(ground_wear)
	_apply_cell_diamond_debug(tower)
	tower.destroyed.connect(_on_tower_destroyed.bind(tower))
	tower_cells[tower] = cell
	tower_footprints[tower] = _clearance_cells(cell, selected_building_id)
	towers_built += 1
	# Сразу нужный уровень: вид и характеристики включаются до снимка видимости в _start_construction,
	# а само здание всё равно скрыто до конца таймера стройки.
	for _step: int in range(build_level - 1):
		tower.upgrade(false)
	var build_duration: float = -1.0
	if build_level > 1:
		build_duration = BUILDING_REGISTRY.direct_build_time(selected_building_id, build_level)
	_start_construction(tower, false, build_duration)
	for footprint_cell: Vector2i in tower_footprints[tower] as Array[Vector2i]:
		grid.set_occupied(footprint_cell, true)
	credits -= build_price
	_hud_spend(build_price)
	tower.add_investment(build_price)
	_refresh_progression_ui()
	build_mode = false
	cancel_build_button.visible = false
	placement_preview_cell = Vector2i(-1, -1)
	placement_preview_valid = false
	build_preview.visible = false
	selected_build_level = 1
	_update_selected_building()
	var placed_profile: Dictionary = GameBalance.BUILDINGS.get(selected_building_id, {})
	_update_hud("%s built at cell %s" % [str(placed_profile.get("name", "building")).replace("_", " "), cell])

func _setup_spawn_side_markers() -> void:
	spawn_side_markers.clear()
	spawn_side_markers.append(attack_marker)
	for side: int in range(1, SPAWN_SIDE_PLANNER_TYPE.SIDES_TOTAL):
		var extra: Label = attack_marker.duplicate() as Label
		extra.name = "AttackMarker%d" % side
		extra.visible = false
		minimap_control.add_child(extra)
		spawn_side_markers.append(extra)

## Главная сторона, порядок открытия и точки сторон фиксируются сидом на всю партию.
func _setup_spawn_planner(seed_value: int) -> void:
	spawn_planner.setup(seed_value, CYCLES_TOTAL)
	side_spawn_positions.clear()
	for side: int in range(SPAWN_SIDE_PLANNER_TYPE.SIDES_TOTAL):
		side_spawn_positions.append(_edge_spawn_for_side(side, spawn_planner.side_offsets[side]))
	active_spawn_position = side_spawn_positions[spawn_planner.main_side]
	_wave_group_leaders.clear()
	_current_wave_side_plan.clear()
	_current_wave_side_counts.clear()
	_current_wave_boss_side = -1
	_current_wave_spawned_counts = [0, 0, 0, 0]
	_show_open_sides(0)
	_update_spawn_marker()
	_update_spawn_sides_label()

## 034: точка стороны на краю карты по оси базы (сверху/снизу x = base.x, слева/справа y = base.y).
## offset — смещение вдоль края в клетках (side_offsets планировщика, ±6). Если клетка старта непроходима
## или к базе от неё нет пути, точка сдвигается вдоль края к ближайшей проходимой клетке.
func _edge_spawn_for_side(side: int, offset: float) -> Vector2:
	var axis: float = base.position.x if side == 0 or side == 2 else base.position.y
	var along: float = axis + clampf(offset, -SPAWN_AXIS_OFFSET_CELLS, SPAWN_AXIS_OFFSET_CELLS) * MapGrid.CELL_SIZE
	var point: Vector2 = _edge_spawn_point_for_along(side, along)
	if grid == null:
		return point
	var desired_cell: Vector2i = _clamped_start_cell(point)
	if _is_spawn_cell_reachable(desired_cell):
		return point
	var chosen_cell: Vector2i = _nearest_reachable_edge_cell(side, desired_cell)
	if chosen_cell == Vector2i(-1, -1):
		return point
	return _edge_spawn_point_for_cell(side, chosen_cell)

func _edge_spawn_point_for_along(side: int, along: float) -> Vector2:
	var half_extent: float = float(MapGrid.WIDTH) * MapGrid.CELL_SIZE * 0.5
	var edge: float = half_extent + SPAWN_MARGIN
	match side:
		0:
			return Vector2(along, -edge)
		1:
			return Vector2(edge, along)
		2:
			return Vector2(along, edge)
		_:
			return Vector2(-edge, along)

func _edge_spawn_point_for_cell(side: int, cell: Vector2i) -> Vector2:
	var half_extent: float = float(MapGrid.WIDTH) * MapGrid.CELL_SIZE * 0.5
	var along_cell: int = cell.x if side == 0 or side == 2 else cell.y
	var center_along: float = -half_extent + (float(along_cell) + 0.5) * MapGrid.CELL_SIZE
	var axis: float = base.position.x if side == 0 or side == 2 else base.position.y
	var max_shift: float = SPAWN_AXIS_OFFSET_CELLS * MapGrid.CELL_SIZE
	var clamped_point: Vector2 = _edge_spawn_point_for_along(side, clampf(center_along, axis - max_shift, axis + max_shift))
	if _clamped_start_cell(clamped_point) == cell:
		return clamped_point
	return _edge_spawn_point_for_along(side, center_along)

func _is_spawn_cell_reachable(cell: Vector2i) -> bool:
	if grid == null or not grid.is_valid_cell(cell):
		return false
	if not grid.is_walkable_ignoring_buildings(cell):
		return false
	if navigation == null:
		return true
	var goal_cell: Vector2i = _base_goal_cell_nearest(cell)
	if goal_cell == BugAiLite.NO_CELL:
		return false
	if goal_cell == cell:
		return true
	return not navigation.find_path(cell, goal_cell, _bug_path_ignores_buildings()).is_empty()

func _nearest_reachable_edge_cell(side: int, desired_cell: Vector2i) -> Vector2i:
	var edge_length: int = MapGrid.WIDTH if side == 0 or side == 2 else MapGrid.HEIGHT
	var half_extent: float = float(MapGrid.WIDTH) * MapGrid.CELL_SIZE * 0.5
	var axis: float = base.position.x if side == 0 or side == 2 else base.position.y
	var axis_cell: int = floori((axis + half_extent) / MapGrid.CELL_SIZE)
	var along_cell: int = desired_cell.x if side == 0 or side == 2 else desired_cell.y
	# При равном расстоянии сначала пробуем сдвиг к оси базы: так точка остаётся ближе к оси, а не уходит за ±6 клеток.
	var first_direction: int = 1 if along_cell < axis_cell else -1
	for distance: int in range(1, edge_length):
		for direction: int in [first_direction, -first_direction]:
			var candidate: Vector2i = _shift_edge_cell(side, desired_cell, direction * distance)
			if candidate == Vector2i(-1, -1):
				continue
			if _is_spawn_cell_reachable(candidate):
				return candidate
	return Vector2i(-1, -1)

func _shift_edge_cell(side: int, cell: Vector2i, delta: int) -> Vector2i:
	if side == 0 or side == 2:
		var x: int = cell.x + delta
		if x < 0 or x >= MapGrid.WIDTH:
			return Vector2i(-1, -1)
		return Vector2i(x, cell.y)
	var y: int = cell.y + delta
	if y < 0 or y >= MapGrid.HEIGHT:
		return Vector2i(-1, -1)
	return Vector2i(cell.x, y)

func _position_spawn_marker(marker: Label, world_position: Vector2) -> void:
	var half_extent: float = float(MapGrid.WIDTH) * MapGrid.CELL_SIZE * 0.5
	var normalized: Vector2 = (world_position + Vector2(half_extent, half_extent)) / (half_extent * 2.0)
	var minimap: Control = $Playfield/MiniMap
	var marker_size: Vector2 = marker.size
	var raw_position: Vector2 = normalized * minimap.size - marker_size * 0.5
	var max_position: Vector2 = Vector2(maxf(minimap.size.x - marker_size.x, 0.0), maxf(minimap.size.y - marker_size.y, 0.0))
	marker.position = Vector2(clampf(raw_position.x, 0.0, max_position.x), clampf(raw_position.y, 0.0, max_position.y))

func _update_spawn_marker() -> void:
	if spawn_side_markers.is_empty():
		return
	if debug_spawn_mode > 0:
		_position_spawn_marker(attack_marker, active_spawn_position)
		return
	for side: int in range(spawn_side_markers.size()):
		_position_side_marker(spawn_side_markers[side], side)

## Точка стороны на миникарте — по центру своего края, независимо от реального места спавна.
func _position_side_marker(marker: Label, side: int) -> void:
	var anchors: Array[Vector2] = [Vector2(0.5, 0.0), Vector2(1.0, 0.5), Vector2(0.5, 1.0), Vector2(0.0, 0.5)]
	# Без центрирования глиф «●» прижат к левому краю метки и точка смещена от оси миникарты.
	marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Привязка якорями к краю: позиция верна при любом размере миникарты.
	var marker_size: Vector2 = marker.size
	var anchor: Vector2 = anchors[side]
	marker.anchor_left = anchor.x
	marker.anchor_right = anchor.x
	marker.anchor_top = anchor.y
	marker.anchor_bottom = anchor.y
	marker.offset_left = -marker_size.x * anchor.x
	marker.offset_right = marker_size.x * (1.0 - anchor.x)
	marker.offset_top = -marker_size.y * anchor.y
	marker.offset_bottom = marker_size.y * (1.0 - anchor.y)

## Мигают постоянно все открытые стороны: игрок не знает заранее, откуда придёт волна.
func _update_spawn_marker_blink() -> void:
	var blink: bool = fmod(float(Time.get_ticks_msec()), 700.0) < 350.0
	if debug_spawn_mode > 0:
		for index: int in range(spawn_side_markers.size()):
			spawn_side_markers[index].visible = blink and attack_alarm_active and index == 0
		return
	for side: int in range(spawn_side_markers.size()):
		spawn_side_markers[side].visible = blink and _marker_sides_visible[side]

## Отмечает на миникарте все стороны, открытые в этом цикле.
func _show_open_sides(cycle_index: int) -> void:
	var open_sides: Array = spawn_planner.cycle_plan(cycle_index).get("active_sides", []) as Array
	for side: int in range(_marker_sides_visible.size()):
		_marker_sides_visible[side] = open_sides.has(side)

func _random_edge_spawn() -> Vector2:
	var side: int = randi_range(0, 3)
	return _edge_spawn_for_side(side, randf_range(-SPAWN_AXIS_OFFSET_CELLS, SPAWN_AXIS_OFFSET_CELLS))

## Детерминированный разброс точки спавна от сида волны и номера жука: ±0.5 клетки по X и Y.
func _wave_spawn_offset(spawn_index: int) -> Vector2:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = (wave_manager.wave_seed & 0x7fffffff) * 2654435761 + spawn_index * 40503 + 17
	return Vector2(
		rng.randf_range(-WAVE_SPAWN_SPREAD_PX, WAVE_SPAWN_SPREAD_PX),
		rng.randf_range(-WAVE_SPAWN_SPREAD_PX, WAVE_SPAWN_SPREAD_PX)
	)

## Точка спавна жука волны: выбранная сторона (или активная в дебаге) плюс разброс.
## В original_lite — детерминированный ±0.5 клетки по обеим осям; в classic — прежний веер ±60 px поперёк пути.
func _wave_follow_offset(group_id: int, group_index: int) -> Vector2:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = (wave_manager.wave_seed & 0x7fffffff) * 2654435761 + group_id * 40503 + group_index * 7919 + 91
	var angle: float = rng.randf_range(0.0, TAU)
	var radius: float = rng.randf_range(WAVE_FOLLOW_SPREAD_PX * 0.35, WAVE_FOLLOW_SPREAD_PX)
	return Vector2(cos(angle), sin(angle)) * radius

## 031b: группы и лимит живых действуют только в original_lite (classic не тронут).
func _bug_group_enabled() -> bool:
	return GameBalance.BUG_AI_MODE == GameBalance.BUG_AI_MODE_LITE and GameBalance.BUG_GROUP_FOLLOW_ENABLED

func _group_leader_alive(candidate: GrayboxBug) -> bool:
	return candidate != null and is_instance_valid(candidate) and not candidate.is_dying and candidate.health > 0.0

func _wave_spawn_position(side: int, index_in_wave: int) -> Vector2:
	var point: Vector2 = active_spawn_position
	if debug_spawn_mode == 0 and side >= 0 and side < side_spawn_positions.size():
		point = side_spawn_positions[side]
	if GameBalance.BUG_AI_MODE == GameBalance.BUG_AI_MODE_LITE:
		return point + _wave_spawn_offset(index_in_wave)
	var to_base: Vector2 = base.position - point
	var travel_direction: Vector2 = to_base.normalized() if to_base.length_squared() > 0.01 else Vector2.DOWN
	var lateral_direction: Vector2 = Vector2(-travel_direction.y, travel_direction.x)
	var lane_offset: float = float((index_in_wave % 5) - 2) * 30.0
	return point + lateral_direction * lane_offset

func _target_for_bug(world_position: Vector2, current_target: Node2D, bug: GrayboxBug = null) -> Node2D:
	# The base has priority whenever it is inside the bug's interest radius.
	# A secondary building is considered only when the base is still outside it.
	var interest_radius: float = BUG_TARGET_RADIUS
	if is_instance_valid(bug) and bug.is_ranged_attacker():
		interest_radius = maxf(interest_radius, bug.attack_reach() + 10.0)
	# Distances are measured in map units (entities-local), not screen pixels,
	# so changing the map zoom does not change what a bug notices.
	world_position = entities.to_local(world_position)
	var base_map_pos: Vector2 = entities.to_local(base.global_position)
	if world_position.distance_to(base_map_pos) <= interest_radius:
		return base
	# Already chosen tower: keep it while it is still close and not clearly behind the bug. Without this
	# a bug that slides past the tower becomes closer to the base than the tower, drops it, picks the base,
	# then notices the tower again and turns back (and every change rebuilds the path).
	var held_tower: GrayboxTower = current_target as GrayboxTower
	if is_instance_valid(held_tower) and held_tower.health > 0.0:
		var held_map_pos: Vector2 = entities.to_local(held_tower.global_position)
		var held_to_base: float = held_map_pos.distance_to(base_map_pos)
		var bug_to_base: float = world_position.distance_to(base_map_pos)
		if world_position.distance_to(held_map_pos) <= interest_radius * BUG_TARGET_HOLD_FACTOR and held_to_base < bug_to_base + BUG_TARGET_HOLD_MARGIN:
			return held_tower
	var nearest_tower: GrayboxTower
	var nearest_distance: float = interest_radius
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if not is_instance_valid(tower) or tower.health <= 0.0:
			continue
		var tower_map_pos: Vector2 = entities.to_local(tower.global_position)
		var distance: float = world_position.distance_to(tower_map_pos)
		# Never retarget a tower that is already behind the bug. Without this
		# guard a bug can pass a turret, notice it within the radius, and turn
		# around to attack it instead of continuing toward the base.
		var bug_distance_to_base: float = world_position.distance_to(base_map_pos)
		var tower_distance_to_base: float = tower_map_pos.distance_to(base_map_pos)
		if tower_distance_to_base >= bug_distance_to_base - 4.0:
			continue
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest_tower = tower
	if is_instance_valid(nearest_tower):
		return nearest_tower
	# Уже выбранная башня остаётся целью, пока жива и не осталась позади жука, даже издалека. Раньше цель,
	# выбранная «коридором» за 1000 единиц, терялась при первом же отклонении пути от прямой (жук обходит скалу),
	# жук разворачивался к базе, потом снова к башне, и каждая смена перестраивала путь: жук топтался на месте.
	if is_instance_valid(held_tower) and held_tower.health > 0.0:
		var far_held_pos: Vector2 = entities.to_local(held_tower.global_position)
		if far_held_pos.distance_to(base_map_pos) < world_position.distance_to(base_map_pos) - 4.0:
			return held_tower
	# Also intercept defensive buildings placed directly in the bug's approach corridor.
	# This prevents a bug from walking through a line of separated soldiers merely
	# because the next one is outside the temporary 150 px interest radius.
	var corridor_vector: Vector2 = base_map_pos - world_position
	var corridor_distance_total: float = corridor_vector.length()
	if corridor_distance_total > 0.1:
		var corridor_direction: Vector2 = corridor_vector / corridor_distance_total
		var corridor_target: GrayboxTower
		var corridor_distance: float = INF
		for tower_node: Node in towers.get_children():
			var tower: GrayboxTower = tower_node as GrayboxTower
			if not is_instance_valid(tower) or tower.health <= 0.0:
				continue
			var tower_map_pos: Vector2 = entities.to_local(tower.global_position)
			var projection: float = (tower_map_pos - world_position).dot(corridor_direction)
			if projection < 0.0 or projection > corridor_distance_total:
				continue
			var closest_point: Vector2 = world_position + corridor_direction * projection
			var lateral_distance: float = tower_map_pos.distance_to(closest_point)
			if lateral_distance <= 48.0 and projection < corridor_distance:
				corridor_distance = projection
				corridor_target = tower
		if is_instance_valid(corridor_target):
			return corridor_target
	return base

func _spawn_bug(spawn_position: Vector2, is_wave_enemy: bool, enemy_id: int = 70, level: int = 0, is_boss: bool = false, spawn_side: int = -1, group_id: int = -1, group_index: int = 0) -> void:
	if is_wave_enemy:
		spawn_position = _wave_spawn_position(spawn_side, wave_manager.spawn_index)
	var bug: GrayboxBug = BUG_SCENE.instantiate() as GrayboxBug
	# spawn_position is in the same grid-local space as the navigation path and
	# placed buildings. It must NOT be shifted by the presentation offset, or the
	# bug starts displaced from its path and walks back toward a path node behind
	# it (i.e. away from the base).
	bug.position = spawn_position
	bug.enemy_id = enemy_id
	bug.level = maxi(level, 0)
	bug.is_boss = is_boss
	bug.registered_with_wave = is_wave_enemy
	bug.set_target(base)
	bug.set_target_provider(Callable(self, "_target_for_bug"))
	bug.set_path_provider(Callable(self, "_path_for_bug").bind(bug))
	bug.set_grid_version_provider(Callable(self, "_grid_version"))
	# 031b: в original_lite первый жук группы — лидер (свой путь к базе), остальные — последователи
	# без своего пути (идут по точкам пути лидера со своим разбросом). Нет живого лидера — жук лидер.
	var follower_of: GrayboxBug = null
	if group_id >= 0 and _bug_group_enabled():
		bug.group_id = group_id
		bug.group_index = group_index
		if group_index > 0:
			var leader_candidate: GrayboxBug = _wave_group_leaders.get(group_id, null) as GrayboxBug
			if _group_leader_alive(leader_candidate):
				follower_of = leader_candidate
		if follower_of == null:
			_wave_group_leaders[group_id] = bug
	if follower_of != null:
		bug.leader_id = follower_of.get_instance_id()
		bug.follow_offset_local = _wave_follow_offset(group_id, group_index)
	_apply_bug_ai_mode(bug)
	if follower_of == null:
		bug.set_path(_path_to_base(spawn_position, bug))
	else:
		bug.path_points = []
		bug.path_index = 0
		bug.path_target = null
		# Цель у базы: последователь идёт по маршруту лидера, поэтому берёт его клетку цели
		# (как и путь лидера); если лидер ещё не выбрал — считает от своей точки спавна.
		if follower_of.base_goal_cell != BugAiLite.NO_CELL:
			bug.base_goal_cell = follower_of.base_goal_cell
		else:
			_base_goal_cell_for(bug, _clamped_start_cell(spawn_position))
	bug.far_shot_cancelled.connect(_on_bug_far_shot_cancelled)
	bug.died.connect(_on_bug_died.bind(is_wave_enemy, bug))
	enemies.add_child(bug)
	if is_wave_enemy:
		var speed_variation: float = 0.94 + float(wave_manager.spawn_index % 4) * 0.04
		bug.speed *= speed_variation
	# 034-fix: сообщения о спавне волны не затирают строку сторон/атаки в HUD.
	if not is_wave_enemy:
		_update_hud("Manual enemy spawned")

func _side_for_spawn_index(index_in_wave: int) -> int:
	if _current_wave_side_plan.is_empty() or _current_wave_side_counts.is_empty():
		return spawn_planner.main_side
	var remaining: int = maxi(index_in_wave, 0)
	for entry_index: int in range(_current_wave_side_plan.size()):
		var count: int = _current_wave_side_counts[entry_index] if entry_index < _current_wave_side_counts.size() else 0
		if remaining < count:
			return int((_current_wave_side_plan[entry_index] as Dictionary).get("side", spawn_planner.main_side))
		remaining -= count
	var last: Dictionary = _current_wave_side_plan[_current_wave_side_plan.size() - 1] as Dictionary
	return int(last.get("side", spawn_planner.main_side))

func _on_wave_spawn_requested(_requested_spawn_index: int) -> void:
	var entry: Dictionary = wave_manager.current_spawn_entry()
	var is_boss: bool = bool(entry.get("boss", false))
	var spawn_side: int = -1
	if debug_spawn_mode == 0:
		# Босс 5-й волны уходит с первой (главной) стороны, как первый вызов R() в оригинале.
		if is_boss:
			spawn_side = spawn_planner.main_side
		else:
			var wave_index: int = wave_manager.wave_number - 1
			var wave_total: int = wave_manager.wave_counts[wave_index] if wave_index >= 0 and wave_index < wave_manager.wave_counts.size() else 0
			var index_in_wave: int = maxi(wave_total - wave_manager.pending_spawns - 1, 0)
			spawn_side = _side_for_spawn_index(index_in_wave)
		if spawn_side >= 0 and spawn_side < _current_wave_spawned_counts.size():
			_current_wave_spawned_counts[spawn_side] += 1
			_update_spawn_sides_label()
	_spawn_bug(
		Vector2.ZERO,
		true,
		int(entry.get("enemy_id", 70)),
		int(entry.get("level", 0)),
		is_boss,
		spawn_side,
		int(entry.get("group_id", -1)),
		int(entry.get("group_index", 0))
	)

## Строит план текущей волны: стороны, задействованные в ней, и доли жуков.
## Возвращает сторону, открытую в этом цикле (или -1).
func _apply_wave_side_plan(wave_number: int, enemy_count: int) -> int:
	_current_wave_side_plan = spawn_planner.wave_plan_for_wave_number(wave_number)
	# 034-fix: босс (5-я волна цикла) идёт на главной стороне; доли считаются от остальных жуков.
	_current_wave_boss_side = spawn_planner.main_side if _wave_has_boss(wave_number) else -1
	var regular_count: int = maxi(enemy_count - 1, 0) if _current_wave_boss_side >= 0 else maxi(enemy_count, 0)
	_current_wave_side_counts = SPAWN_SIDE_PLANNER_TYPE.distribute_counts(regular_count, _current_wave_side_plan)
	_current_wave_spawned_counts = [0, 0, 0, 0]
	_show_open_sides((wave_number - 1) / SPAWN_SIDE_PLANNER_TYPE.WAVES_PER_CYCLE)
	var cycle_index: int = (wave_number - 1) / SPAWN_SIDE_PLANNER_TYPE.WAVES_PER_CYCLE
	var opened_side: int = spawn_planner.opened_side_for_cycle(cycle_index)
	active_spawn_position = side_spawn_positions[spawn_planner.main_side] if not side_spawn_positions.is_empty() else Vector2.ZERO
	return opened_side

func _on_wave_started(started_wave: int, enemy_count: int) -> void:
	# 031b: у каждой волны свои группы и свои лидеры.
	_wave_group_leaders.clear()
	# 029b: стороны спавна по стадиям оригинала (SpawnSidePlanner, C.java:10431).
	# Главная сторона и открытые точки фиксированы на всю партию; на стадиях 15+ волна делится долями.
	# В дебаг-режиме с выбранной стороной света вся волна идёт с неё (дебаг имеет приоритет).
	var opened_side: int = -1
	if debug_spawn_mode == 0:
		opened_side = _apply_wave_side_plan(started_wave, enemy_count)
	else:
		_current_wave_side_plan.clear()
		_current_wave_side_counts.clear()
		_current_wave_boss_side = -1
		_current_wave_spawned_counts = [0, 0, 0, 0]
		for side: int in range(_marker_sides_visible.size()):
			_marker_sides_visible[side] = false
	_update_spawn_marker()
	_update_spawn_sides_label()
	_set_attack_alarm(true)
	next_wave_button.visible = false
	var wave_in_cycle: int = (started_wave - 1) % SPAWN_SIDE_PLANNER_TYPE.WAVES_PER_CYCLE
	var cycle_index: int = (started_wave - 1) / SPAWN_SIDE_PLANNER_TYPE.WAVES_PER_CYCLE
	if debug_spawn_mode == 0 and not _current_wave_side_plan.is_empty():
		var attack_line: String = "Атака %d" % started_wave
		if opened_side >= 0 and wave_in_cycle == 0 and cycle_index > 0:
			# Новая точка спавна: реплика командира дополняет строку сторон в существующем канале HUD.
			attack_line = "%s • %s" % [attack_line, COMMANDER_NEW_SIDE_LINE]
			_show_new_side_notice()
		_update_hud(attack_line)
	elif debug_spawn_mode == 0 and opened_side >= 0 and wave_in_cycle == 0 and cycle_index > 0:
		_update_hud(COMMANDER_NEW_SIDE_LINE)
		_show_new_side_notice()
	else:
		_update_hud("Атака %d началась • противников: %d" % [started_wave, enemy_count])

func _on_wave_cleared(cleared_wave: int) -> void:
	_set_attack_alarm(false)
	_update_hud("Атака %d отбита — подготовь оборону" % cleared_wave)

## Тревога миникарты: мигалка и красное свечение (HudSkin) плюс мигающая метка точки появления жуков.
func _set_attack_alarm(on: bool) -> void:
	attack_alarm_active = on
	if not on:
		_set_hud_alarm(false)
		for marker: Label in spawn_side_markers:
			marker.visible = false

## Мигалка и красное свечение миникарты: горят, пока жуки наносят урон зданию или базе (последний удар не старше 2.5 с).
const HUD_ALARM_HOLD_MS: int = 2500
var _hud_alarm_on: bool = false

func _set_hud_alarm(on: bool) -> void:
	if on and not _hud_alarm_on:
		GameSettings.trigger_alarm()
	_hud_alarm_on = on
	if is_instance_valid(hud_skin):
		hud_skin.set_alarm(on)

func _update_hud_alarm() -> void:
	var attacking: bool = false
	if attack_alarm_active:
		var now_ms: int = Time.get_ticks_msec()
		for bug_node: Node in enemies.get_children():
			var bug: GrayboxBug = bug_node as GrayboxBug
			if is_instance_valid(bug) and now_ms - bug.last_hit_ms < HUD_ALARM_HOLD_MS:
				attacking = true
				break
	if attacking != _hud_alarm_on:
		_set_hud_alarm(attacking)

func _on_intermission_started(next_wave_number: int) -> void:
	if next_wave_number <= wave_manager.wave_counts.size():
		next_wave_button.visible = true
		next_wave_button.disabled = false
		next_wave_button.text = "Начать атаку %d" % next_wave_number
		_update_hud("Передышка: нажми «Начать атаку», когда будешь готов")

func _on_next_wave_pressed() -> void:
	if intro_pending or game_paused:
		return
	if wave_manager.request_next_wave():
		next_wave_button.visible = false

func _on_all_waves_complete() -> void:
	# Если база уже пала, итог — поражение, даже когда последний жук умер позже.
	if game_over:
		return
	_begin_end_sequence(true)

## Общий вход в конец забега: замораживает управление, ждёт END_SCREEN_DELAY и показывает итоги.
func _begin_end_sequence(victory: bool) -> void:
	if game_over:
		return
	game_over = true
	end_screen_pending = true
	_set_attack_alarm(false)
	if game_paused:
		_set_game_paused(false)
	if build_mode:
		_on_cancel_build_button_pressed()
	_close_build_palette()
	_close_building_action_panel()
	if is_instance_valid(research_popup):
		research_popup.close_now()
	for control: Control in [next_wave_button, pause_button, actions_button, cancel_build_button, debug_button, debug_menu]:
		if is_instance_valid(control):
			control.visible = false
	_update_hud("ПОБЕДА — все атаки отражены" if victory else "ПОРАЖЕНИЕ — центральная база уничтожена")
	get_tree().create_timer(END_SCREEN_DELAY if victory else BASE_LOSS_DELAY).timeout.connect(_show_end_screen.bind(victory))

func _show_end_screen(victory: bool) -> void:
	end_screen_pending = false
	# Окно звания могло открыться одновременно с последним убийством — закрываем, чтобы не мешало.
	notice_queue.clear()
	notice_open = false
	progression_notice.visible = false
	pause_menu.visible = false
	if not is_instance_valid(end_screen):
		end_screen = END_SCREEN_SCENE.instantiate() as EndScreen
		end_screen.z_index = 1200
		add_child(end_screen)
		_fit_overlay_to_screen(end_screen)
		end_screen.restart_requested.connect(_on_end_restart_requested)
		end_screen.menu_requested.connect(_on_end_menu_requested)
	end_screen.show_result(victory, _build_end_stats())
	# Мир замирает под экраном итогов; сам экран работает при паузе (process_mode = Always).
	get_tree().paused = true

func _build_end_stats() -> Array:
	return [
		["Время игры", _format_duration(play_time)],
		["Очки", str(score)],
		["Атака", "%d / %d" % [wave_manager.wave_number, wave_manager.wave_counts.size()]],
		["Убито жуков", str(enemy_kills)],
		["Звание", _rank_name()],
		["Опыт", _experience_text()],
		["Башен построено", str(towers_built)],
		["Башен потеряно", str(towers_lost)],
	]

func _on_end_restart_requested() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_end_menu_requested() -> void:
	# Сохранение не трогаем: забег закончен, прежний автосейв остаётся как есть.
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/start_menu.tscn")

func _format_duration(seconds: float) -> String:
	var total: int = maxi(int(seconds), 0)
	var hours: int = floori(float(total) / 3600.0)
	var minutes: int = floori(float(total % 3600) / 60.0)
	var secs: int = total % 60
	if hours > 0:
		return "%d:%02d:%02d" % [hours, minutes, secs]
	return "%02d:%02d" % [minutes, secs]

## Порог убитых жуков для следующего звания или -1, если звание максимальное.
func _next_rank_threshold() -> int:
	return RANK_THRESHOLDS[rank + 1] if rank + 1 < RANK_THRESHOLDS.size() else -1

func _experience_text() -> String:
	var next_threshold: int = _next_rank_threshold()
	if next_threshold < 0:
		return "%d (макс.)" % experience
	return "%d / %d" % [experience, next_threshold]

func _cell_from_position(world_position: Vector2) -> Vector2i:
	var origin_x: float = -float(MapGrid.WIDTH) * MapGrid.CELL_SIZE * 0.5
	var origin_y: float = -float(MapGrid.HEIGHT) * MapGrid.CELL_SIZE * 0.5
	return Vector2i(floori((world_position.x - origin_x) / MapGrid.CELL_SIZE), floori((world_position.y - origin_y) / MapGrid.CELL_SIZE))

func _slice_world_from_cell(cell: Vector2i) -> Vector2:
	var origin_x: float = -float(MapGrid.WIDTH) * MapGrid.CELL_SIZE * 0.5
	var origin_y: float = -float(MapGrid.HEIGHT) * MapGrid.CELL_SIZE * 0.5
	return Vector2(origin_x, origin_y) + Vector2(cell) * MapGrid.CELL_SIZE + Vector2(MapGrid.CELL_SIZE * 0.5, MapGrid.CELL_SIZE * 0.5)

func _clamped_start_cell(position: Vector2) -> Vector2i:
	var raw: Vector2i = _cell_from_position(position)
	return Vector2i(clampi(raw.x, 0, MapGrid.WIDTH - 1), clampi(raw.y, 0, MapGrid.HEIGHT - 1))

## Слой движения жука: in original_lite (и будущем original_full) путь к базе идёт только вокруг скал,
## здания не искривляют маршрут; classic остаётся на старой сетке с обходом зданий.
func _bug_path_ignores_buildings() -> bool:
	return GameBalance.BUG_AI_MODE != GameBalance.BUG_AI_MODE_CLASSIC

## Проходима ли клетка для слоя движения жука в текущем режиме.
func _bug_path_cell_walkable(cell: Vector2i) -> bool:
	if not grid.is_valid_cell(cell):
		return false
	if _bug_path_ignores_buildings():
		return grid.is_walkable_ignoring_buildings(cell)
	return grid.is_walkable(cell)

## Клетка цели у базы: classic — лицо базы, original_lite — ближайшая сторона, выбранная один раз на жука.
## В original_lite здание на клетке цели не повод её менять: оно станет блокирующим и будет разбито.
## Цель выбирается заново, только если клетку заняла скала (ядро/буфер) или она внутри блока базы.
func _base_goal_cell_for(bug: GrayboxBug, start_cell: Vector2i) -> Vector2i:
	if GameBalance.BUG_AI_MODE != GameBalance.BUG_AI_MODE_LITE:
		return _base_front_goal_cell()
	if bug != null and bug.base_goal_cell != BugAiLite.NO_CELL:
		var saved: Vector2i = bug.base_goal_cell
		if _bug_path_cell_walkable(saved) and not _base_block_rect().has_point(saved):
			return saved
		bug.base_goal_cell = BugAiLite.NO_CELL
	var chosen: Vector2i = _base_goal_cell_nearest(start_cell, bug)
	if bug != null:
		bug.base_goal_cell = chosen
	return chosen

func _path_to_base(start_position: Vector2, bug: GrayboxBug = null) -> Array[Vector2]:
	# Wave enemies spawn just outside the grid. Clamp the navigation start to
	# the nearest valid edge cell so A* can build an entry route around rocks.
	var start_cell: Vector2i = _clamped_start_cell(start_position)
	var goal_cell: Vector2i = _base_goal_cell_for(bug, start_cell)
	var ignore_buildings: bool = _bug_path_ignores_buildings()
	var cell_path: Array[Vector2i] = navigation.find_path(start_cell, goal_cell, ignore_buildings)
	var world_path: Array[Vector2] = []
	for cell: Vector2i in cell_path:
		world_path.append(_slice_world_from_cell(cell))
	return _smooth_world_path(start_position, world_path, ignore_buildings)

## Выпрямляет путь по сетке: оставляет только те точки, между которыми есть прямая видимость по проходимым клеткам.
## Поиск в ширину по 8 направлениям даёт крюки далеко от прямой, а так жук идёт к углу базы почти по прямой.
func _smooth_world_path(start_position: Vector2, path: Array[Vector2], buildings_passable: bool = false) -> Array[Vector2]:
	if path.size() < 3:
		return path
	var smoothed: Array[Vector2] = []
	var anchor: Vector2 = start_position
	var i: int = 0
	while i < path.size():
		var far: int = i
		var j: int = mini(path.size() - 1, i + 40)
		while j > i:
			if _line_walkable(anchor, path[j], buildings_passable):
				far = j
				break
			j -= 1
		smoothed.append(path[far])
		anchor = path[far]
		i = far + 1
	return smoothed

## Прямая между точками проходит только по проходимым клеткам (с запасом 12 px вбок на ширину жука).
func _line_walkable(from_point: Vector2, to_point: Vector2, buildings_passable: bool = false) -> bool:
	var delta: Vector2 = to_point - from_point
	var length: float = delta.length()
	if length < 1.0:
		return true
	var direction: Vector2 = delta / length
	var side: Vector2 = Vector2(-direction.y, direction.x) * 12.0
	var steps: int = int(ceil(length / 8.0))
	for s: int in range(steps + 1):
		var point: Vector2 = from_point + direction * minf(float(s) * 8.0, length)
		for offset: Vector2 in [Vector2.ZERO, side, -side]:
			var cell: Vector2i = _cell_from_position(point + offset)
			if grid.is_valid_cell(cell):
				var walkable: bool = grid.is_walkable_ignoring_buildings(cell) if buildings_passable else grid.is_walkable(cell)
				if not walkable:
					return false
	return true

## Сколько клеток вокруг здания искать проходимую клетку для подхода (клетки зданий с зазором заняты).
const BUG_TOWER_APPROACH_RADIUS: int = 4

## Версия сетки (растёт при постройке и сносе зданий): жуки по ней узнают, что путь мог устареть.
func _grid_version() -> int:
	return grid.version

## Путь жука к цели в координатах entities-local (той же рамке, что у path_points жука).
## База: путь к клетке у базы. Здание: путь до ближайшей проходимой клетки рядом с ним, со стороны жука;
## дальше жук идёт к зданию напрямую. Пустой массив значит «идти напрямую»: прямая видимость свободна,
## либо пути нет (редкий случай, тогда жук идёт по прямой, как раньше).
func _path_for_bug(from_global_position: Vector2, target_node: Node2D, bug: GrayboxBug = null) -> Array[Vector2]:
	var start_position: Vector2 = entities.to_local(from_global_position)
	if not (target_node is GrayboxTower) or not is_instance_valid(target_node):
		return _path_to_base(start_position, bug)
	var start_cell: Vector2i = _clamped_start_cell(start_position)
	var ignore_buildings: bool = _bug_path_ignores_buildings()
	var target_cell: Vector2i = _cell_from_position(entities.to_local(target_node.global_position))
	var goal_cell: Vector2i = navigation.nearest_walkable_cell(target_cell, BUG_TOWER_APPROACH_RADIUS, start_cell, ignore_buildings)
	var world_path: Array[Vector2] = []
	if goal_cell == Vector2i(-1, -1):
		return world_path
	if navigation.has_line_of_sight(start_cell, goal_cell, ignore_buildings):
		return world_path
	for cell: Vector2i in navigation.find_path(start_cell, goal_cell, ignore_buildings):
		world_path.append(_slice_world_from_cell(cell))
	return world_path

## ИИ жуков 028-lite: включает состояния WALK / APPROACH / FIGHT, если GameBalance.BUG_AI_MODE = "original_lite".
## Вызывать после set_target(base). В режиме "classic" ничего не делает.
func _apply_bug_ai_mode(bug: GrayboxBug) -> void:
	if GameBalance.BUG_AI_MODE != GameBalance.BUG_AI_MODE_LITE:
		return
	bug.enable_ai_lite(
		Callable(self, "_bug_ai_env"),
		Callable(self, "_bug_ai_attack_path"),
		GameBalance.BASE_PRIORITY_IN_WINDOW,
		GameBalance.BUG_AI_DEBUG_LOG
	)

var _bug_ai_buildings_frame: int = -1
var _bug_ai_buildings_cache: Array = []
## 031a: карта опасности башен V()/HA(). Пересчитывается только при изменении зданий/исследований, не каждый кадр.
var _bug_danger_grid: BugDangerMap = BugDangerMap.new()
var _bug_danger_dirty: bool = true

func _invalidate_bug_danger_map() -> void:
	_bug_danger_dirty = true

## 031a-fix: обесточенная лазерная башня (powered == false) не стреляет и не даёт опасности.
func _bug_ai_tower_powered(tower: GrayboxTower) -> bool:
	if tower is GrayboxLaserTower:
		return (tower as GrayboxLaserTower).powered
	return true

## Класс здания для EA(): 6 — мина, 7 — маяк; остальные 0. Воздушных зданий в игре пока нет.
func _bug_ai_building_class(building_id: int) -> int:
	match building_id:
		165:
			return 6
		159:
			return 7
		_:
			return 0

func _rebuild_bug_danger_map() -> void:
	var editions: Array = []
	var owners: Dictionary = {}
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if not is_instance_valid(tower) or tower.health <= 0.0:
			continue
		var cells: Array[Vector2i] = []
		var anchor_variant: Variant = tower_cells.get(tower, null)
		if anchor_variant is Vector2i:
			cells = _footprint_cells(anchor_variant as Vector2i, tower.building_id)
		if cells.is_empty():
			cells.append(_cell_from_position(entities.to_local(tower.global_position)))
		var owner_id: int = tower.get_instance_id()
		for cell: Vector2i in cells:
			owners[cell] = owner_id
		var powered: bool = _bug_ai_tower_powered(tower)
		var power: float = tower.attack_value() if powered else 0.0
		if tower.combat_enabled and powered and power > 0.0:
			# 031a-fix: опасность — круг по range_px() от центра башни на карте, линия огня прежняя.
			editions.append({
				"cell": _bug_ai_center_cell(cells),
				"center": entities.to_local(tower.global_position),
				"range_px": tower.range_px(),
				"power": int(round(power)),
				"owner": owner_id,
				"powered": powered
			})
	if is_instance_valid(base) and base.health > 0.0:
		var base_owner: int = base.get_instance_id()
		for cell: Vector2i in _base_block_cells():
			owners[cell] = base_owner
	var owner_lookup: Callable = func(cell: Vector2i) -> int: return int(owners.get(cell, -1))
	_bug_danger_grid.rebuild(
		MapGrid.WIDTH,
		MapGrid.HEIGHT,
		editions,
		Callable(grid, "is_rock_core"),
		owner_lookup,
		Callable(self, "_slice_world_from_cell")
	)
	_bug_danger_dirty = false

func _bug_ai_danger_map() -> BugDangerMap:
	if _bug_danger_dirty:
		_rebuild_bug_danger_map()
	return _bug_danger_grid

## Центр прямоугольника клеток (целочисленный): для окна поиска не зависит от смещения арта здания.
func _bug_ai_center_cell(cells: Array[Vector2i]) -> Vector2i:
	var min_cell: Vector2i = cells[0]
	var max_cell: Vector2i = cells[0]
	for cell: Vector2i in cells:
		min_cell = Vector2i(mini(min_cell.x, cell.x), mini(min_cell.y, cell.y))
		max_cell = Vector2i(maxi(max_cell.x, cell.x), maxi(max_cell.y, cell.y))
	return Vector2i((min_cell.x + max_cell.x) / 2, (min_cell.y + max_cell.y) / 2)

## Живые здания для ИИ жуков: клетки, которые здание занимает на сетке (с зазором вокруг), защита и урон.
## Список строится не чаще раза за физический кадр: его читают все жуки.
func _bug_ai_buildings() -> Array:
	var frame_number: int = Engine.get_physics_frames()
	if frame_number == _bug_ai_buildings_frame:
		return _bug_ai_buildings_cache
	var result: Array = []
	for tower_node: Node in towers.get_children():
		var tower: GrayboxTower = tower_node as GrayboxTower
		if not is_instance_valid(tower) or tower.health <= 0.0:
			continue
		var cells: Array[Vector2i] = []
		var ring: Array[Vector2i] = []
		var anchor_variant: Variant = tower_cells.get(tower, null)
		if anchor_variant is Vector2i:
			cells = _footprint_cells(anchor_variant as Vector2i, tower.building_id)
			ring = _clearance_cells(anchor_variant as Vector2i, tower.building_id)
		if cells.is_empty():
			cells.append(_cell_from_position(entities.to_local(tower.global_position)))
		# 031a-fix: обесточенный лазер не бьёт — в EA() его урон и атака равны нулю.
		var tower_damage: float = tower.attack_value() if _bug_ai_tower_powered(tower) else 0.0
		result.append({
			"node": tower,
			"cell": _bug_ai_center_cell(cells),
			"cells": cells,
			"ring": ring,
			"defense": tower.defense_value + tower.research_armor_bonus,
			"damage": tower_damage,
			"radius": tower.radius_value + tower.research_radius_bonus,
			"attack": tower_damage,
			"ai_class": _bug_ai_building_class(tower.building_id),
			"hidden": false,
			"is_base": false
		})
	if is_instance_valid(base) and base.health > 0.0:
		var base_cells: Array[Vector2i] = _base_block_cells()
		if base_cells.is_empty():
			base_cells.append(_cell_from_position(base.position))
		result.append({
			"node": base,
			"cell": _bug_ai_center_cell(base_cells),
			"cells": base_cells,
			"defense": base.defense + base.research_armor_bonus,
			"damage": 0.0,
			"radius": 0.0,
			"attack": 0.0,
			"ai_class": 4,
			"hidden": false,
			"is_base": true
		})
	_bug_ai_buildings_frame = frame_number
	_bug_ai_buildings_cache = result
	return result

func _bug_ai_cell_passable(cell: Vector2i) -> bool:
	return _bug_path_cell_walkable(cell)

## Данные для BugAiLite: клетка жука, здания, клетки других жуков и их назначения, карта опасности, проходимость.
func _cell_is_valid(cell: Vector2i) -> bool:
	return grid != null and grid.is_valid_cell(cell)

func _bug_ai_env(bug: GrayboxBug) -> Dictionary:
	PerfSection.begin("жуки путь")
	var occupied: Array[Vector2i] = []
	var standing: Array[Vector2i] = []
	for other_node: Node in get_tree().get_nodes_in_group("graybox_enemies"):
		var other: GrayboxBug = other_node as GrayboxBug
		if not is_instance_valid(other) or other == bug or other.is_dying:
			continue
		# 031a: EA() штрафует клетки, где стоит другой живой жук или куда он идёт (текущая клетка + назначение).
		var other_cell: Vector2i = _cell_from_position(entities.to_local(other.global_position))
		if not occupied.has(other_cell):
			occupied.append(other_cell)
		if not standing.has(other_cell):
			standing.append(other_cell)
		if other.ai_attack_cell != BugAiLite.NO_CELL and not occupied.has(other.ai_attack_cell):
			occupied.append(other.ai_attack_cell)
	var env: Dictionary = {
		"bug_cell": _cell_from_position(entities.to_local(bug.global_position)),
		"buildings": _bug_ai_buildings(),
		"occupied": occupied,
		"standing": standing,
		"danger_map": _bug_ai_danger_map(),
		"is_passable": Callable(self, "_bug_ai_cell_passable"),
		"cell_center_local": Callable(self, "_slice_world_from_cell"),
		"cell_of_local": Callable(self, "_cell_from_position"),
		"cell_valid": Callable(self, "_cell_is_valid")
	}
	PerfSection.end()
	return env


## Путь жука к клетке атаки в рамке entities. Пустой массив: прямая видимость свободна (идти напрямую).
## null: пути нет, жук остаётся в WALK.
func _bug_ai_attack_path(from_global_position: Vector2, goal_cell: Vector2i) -> Variant:
	PerfSection.begin("жуки путь")
	var result: Variant = _bug_ai_attack_path_inner(from_global_position, goal_cell)
	PerfSection.end()
	return result

func _bug_ai_attack_path_inner(from_global_position: Vector2, goal_cell: Vector2i) -> Variant:
	var start_position: Vector2 = entities.to_local(from_global_position)
	var raw_start_cell: Vector2i = _cell_from_position(start_position)
	var start_cell: Vector2i = Vector2i(
		clampi(raw_start_cell.x, 0, MapGrid.WIDTH - 1),
		clampi(raw_start_cell.y, 0, MapGrid.HEIGHT - 1)
	)
	var ignore_buildings: bool = _bug_path_ignores_buildings()
	var world_path: Array[Vector2] = []
	if start_cell == goal_cell:
		return world_path
	# Клетка атаки может лежать в зазоре здания (на сетке занят). Идём до ближайшей проходимой, остаток жук проходит напрямую.
	var walk_goal: Vector2i = goal_cell
	if not _bug_ai_cell_passable(walk_goal):
		walk_goal = navigation.nearest_walkable_cell(goal_cell, 3, start_cell, ignore_buildings)
		if walk_goal == Vector2i(-1, -1):
			return null
	if not _bug_ai_cell_passable(start_cell):
		start_cell = navigation.nearest_walkable_cell(start_cell, 3, walk_goal, ignore_buildings)
		if start_cell == Vector2i(-1, -1):
			return world_path
	if start_cell == walk_goal or navigation.has_line_of_sight(start_cell, walk_goal, ignore_buildings):
		return world_path
	var cell_path: Array[Vector2i] = navigation.find_path(start_cell, walk_goal, ignore_buildings)
	if cell_path.is_empty():
		return null
	for cell: Vector2i in cell_path:
		world_path.append(_slice_world_from_cell(cell))
	return world_path

func _damage_first_tower() -> void:
	if not is_instance_valid(selected_tower):
		_update_hud("Select a tower before using D")
		return
	selected_tower.take_damage(100.0)
	_update_tower_info()
	_update_hud("Tower damaged: %s" % selected_tower.building_state)

func _upgrade_first_tower() -> void:
	if not is_instance_valid(selected_tower):
		_update_hud("Select a tower before upgrading")
		return
	if selected_tower.shield != null and selected_tower.shield.is_mounting():
		_update_hud("Нельзя модернизировать здание во время монтажа щита")
		return
	if construction_states.has(selected_tower):
		_update_hud("Модернизация уже выполняется")
		return
	if selected_tower.upgrade_level >= selected_tower.max_upgrade_level:
		_update_hud("Здание уже достигло максимального уровня")
		return
	var upgrade_price: int = selected_tower.upgrade_cost
	if credits < upgrade_price:
		_on_hud_money_short()
		_update_hud("Not enough credits for upgrade [TEMPORARY_BALANCE]")
		return
	credits -= upgrade_price
	_hud_spend(upgrade_price)
	selected_tower.add_investment(upgrade_price)
	_start_construction(selected_tower, true)
	_update_tower_info()
	_update_hud("Модернизация здания началась")

## Прыжок модернизации сразу на открытый уровень (например, 1 -> 3) за jump_upgrade_cost/time.
func _on_jump_upgrade_pressed() -> void:
	if not is_instance_valid(selected_tower):
		_update_hud("Select a tower before upgrading")
		return
	if selected_tower.shield != null and selected_tower.shield.is_mounting():
		_update_hud("Нельзя модернизировать здание во время монтажа щита")
		return
	if construction_states.has(selected_tower):
		_update_hud("Модернизация уже выполняется")
		return
	var current_level: int = selected_tower.upgrade_level + 1
	var jump_level: int = mini(3, unlocked_level(selected_tower.building_id))
	if jump_level < current_level + 2:
		return
	var jump_price: int = BUILDING_REGISTRY.jump_upgrade_cost(selected_tower.building_id, current_level, jump_level)
	if credits < jump_price:
		_on_hud_money_short()
		_update_hud("Not enough credits for upgrade [TEMPORARY_BALANCE]")
		return
	var jump_time: float = BUILDING_REGISTRY.jump_upgrade_time(selected_tower.building_id, current_level, jump_level)
	credits -= jump_price
	_hud_spend(jump_price)
	selected_tower.add_investment(jump_price)
	_start_construction(selected_tower, true, jump_time, jump_level)
	_update_tower_info()
	_update_hud("Модернизация здания началась")
	_close_building_action_panel()

func _on_tower_destroyed(tower: GrayboxTower) -> void:
	_cancel_shield_mount(tower)
	towers_lost += 1
	if selected_tower == tower:
		selected_tower = null
		_update_tower_info()
	var footprint_variant: Variant = tower_footprints.get(tower, null)
	if footprint_variant is Array:
		for occupied_cell_value: Variant in footprint_variant as Array:
			if occupied_cell_value is Vector2i:
				grid.set_occupied(occupied_cell_value as Vector2i, false)
	else:
		var cell_variant: Variant = tower_cells.get(tower, null)
		if cell_variant is Vector2i:
			grid.set_occupied(cell_variant as Vector2i, false)
	tower_footprints.erase(tower)
	tower_cells.erase(tower)
	_invalidate_bug_danger_map()
	_stop_research_on_station_loss()
	_refresh_progression_ui()
	if tower is GrayboxEnergyStation:
		_update_building_palette()
		if _laser_towers_unpowered_notice("Энергостанция уничтожена: лазерные башни отключены"):
			return
	_update_hud("Tower destroyed — cell released")

## 031b: лидер группы погиб. По нашему правилу (отклонение от оригинала: там все остальные становятся
## самостоятельными) следующий живой член группы становится лидером и строит свой путь к базе,
## остальные продолжают идти за ним. Нет живых последователей — группа снимается с учёта.
func _handle_group_leader_died(dead: GrayboxBug) -> void:
	var group_id: int = dead.group_id
	if group_id < 0:
		return
	var mapped: Variant = _wave_group_leaders.get(group_id, null)
	if mapped != dead:
		return
	var dead_id: int = dead.get_instance_id()
	var followers: Array[GrayboxBug] = []
	for child: Node in enemies.get_children():
		var other: GrayboxBug = child as GrayboxBug
		if other == null or other == dead or not is_instance_valid(other) or other.is_dying or other.health <= 0.0:
			continue
		if other.group_id == group_id and other.leader_id == dead_id:
			followers.append(other)
	if followers.is_empty():
		_wave_group_leaders.erase(group_id)
		return
	followers.sort_custom(func(a: GrayboxBug, b: GrayboxBug) -> bool:
		return a.group_index < b.group_index
	)
	var next_leader: GrayboxBug = followers[0]
	for follower: GrayboxBug in followers:
		if follower != next_leader:
			follower.leader_id = next_leader.get_instance_id()
	next_leader.group_index = 0
	next_leader.promote_to_group_leader()
	_wave_group_leaders[group_id] = next_leader

func _on_bug_died(registered_with_wave: bool, bug: GrayboxBug = null) -> void:
	if bug != null and _bug_group_enabled():
		_handle_group_leader_died(bug)
	if registered_with_wave:
		wave_manager.notify_enemy_died()
	var reward_points: int = 13
	if is_instance_valid(bug):
		reward_points = WAVE_GENERATOR_SCRIPT.reward_points(bug.enemy_id, bug.level)
	var reward_money: int = reward_points * 10
	credits += reward_money
	score += reward_points
	var rank_before_kill: int = rank
	_grant_experience(1)
	if rank_before_kill == 0 and rank >= 1:
		_show_progression_notice("Вам присвоили новое звание и предоставляется первое дополнительное действие. Вы можете применить его, открыв меню дополнительных действий и выбрав желаемое действие. После этого вы должны будете выбрать цель и подтвердить выбор. После того, как вы применили дополнительное действие, вы можете снова активировать его в соответствующем здании за определенную сумму. В данном случае это центральная база, разведывательный полет.")
		_show_progression_notice("Дополнительное действие можно выбрать в меню дополнительных действий.")
	_update_hud("Враг уничтожен: +%d $ и +%d очков" % [reward_money, reward_points])

func _on_base_health_changed(current_health: float, maximum_health: float) -> void:
	base_bar.max_value = maximum_health
	base_bar.value = current_health
	if base_selected:
		_update_tower_info()

func _on_base_destroyed() -> void:
	_cancel_shield_mount(base)
	_begin_end_sequence(false)

## Оверлеи лежат под Node2D, поэтому якорям не от чего считаться: задаём размер экрана явно.
func _fit_overlay_to_screen(overlay: Control) -> void:
	overlay.set_anchors_preset(Control.PRESET_TOP_LEFT)
	overlay.position = Vector2.ZERO
	overlay.size = playfield.size

var range_display_tower: GrayboxTower = null

func _sync_range_display() -> void:
	var wanted: GrayboxTower = null
	if not base_selected and is_instance_valid(selected_tower):
		wanted = selected_tower
	if is_instance_valid(range_display_tower) and range_display_tower != wanted:
		range_display_tower.set_range_visible(false)
	range_display_tower = wanted
	if is_instance_valid(wanted):
		wanted.set_range_visible(true)

const BUILDING_ICON_DIR: String = "res://assets/ui/icons/"
const BUILDING_ICON_FILES: Dictionary = {
	153: "fire_tower",
	157: "laser_tower",
	159: "beacon",
	167: "plasma_tower",
	169: "radar_tower",
}

## Иконка для инфо-панели: id = -1 — центральная база (level = уровень − 1), 163 — солдаты (три вида по апгрейду).
func _building_icon(building_id: int, level: int) -> Texture2D:
	var file_name: String = ""
	if building_id < 0:
		file_name = "base_l%d" % clampi(level + 1, 1, 3)
	elif building_id == SOLDIERS_ID:
		file_name = "soldiers_l%d" % clampi(level + 1, 1, 3)
	elif building_id == ENERGY_STATION_ID:
		file_name = "energy_station_l%d" % clampi(level + 1, 1, 3)
	elif building_id == LASER_TOWER_ID:
		file_name = "laser_tower_l%d" % clampi(level + 1, 1, 3)
	elif building_id == RESEARCH_STATION_ID:
		return _load_icon_texture("res://assets/sprites/buildings/research/research_l%d_100.webp" % clampi(level + 1, 1, 3))
	else:
		file_name = str(BUILDING_ICON_FILES.get(building_id, "fire_tower"))
	return _load_icon_texture(BUILDING_ICON_DIR + file_name + ".png")

var _icon_cache: Dictionary = {}

func _load_icon_texture(path: String) -> Texture2D:
	if _icon_cache.has(path):
		return _icon_cache[path] as Texture2D
	var texture: Texture2D = null
	if FileAccess.file_exists(path + ".import"):
		texture = load(path) as Texture2D
	if texture == null:
		# Файл ещё не импортирован редактором (только что запечён) — читаем PNG напрямую.
		var image: Image = Image.load_from_file(ProjectSettings.globalize_path(path))
		if image != null and not image.is_empty():
			texture = ImageTexture.create_from_image(image)
	_icon_cache[path] = texture
	return texture

func _update_tower_info() -> void:
	PerfSection.begin("HUD карточка")
	_sync_range_display()
	if base_selected and is_instance_valid(base):
		tower_info_label.text = "Центральная база\nОЖ: %.0f / %.0f   О: %.0f" % [base.health, base.max_health, base.defense + base.research_armor_bonus]
		PerfSection.end()
		return
	if not is_instance_valid(selected_tower):
		tower_info_label.text = "Здание не выбрано"
		PerfSection.end()
		return
	var tower_name: String = _display_building_name(selected_tower.building_id, "Оборонительное сооружение")
	var profile: Dictionary = GameBalance.BUILDINGS.get(selected_tower.building_id, {})
	var stats_text: String = "ОЖ: %.0f" % selected_tower.health
	if profile.has("defense"):
		stats_text += "   О: %.0f" % (selected_tower.defense_value + selected_tower.research_armor_bonus)
	if profile.has("attack"):
		stats_text += "   А: %.0f" % selected_tower.attack_value()
	if profile.has("radius"):
		stats_text += "   Р: %.0f" % (selected_tower.radius_value + selected_tower.research_radius_bonus)
	tower_info_label.text = "%s\nУровень: %d\n%s / %.0f" % [tower_name, selected_tower.upgrade_level + 1, stats_text, selected_tower.max_health]
	PerfSection.end()

func _update_building_palette() -> void:
	building_151_button.text = "%s\nПостроить %d $" % [BUILDING_REGISTRY.display_name(ENERGY_STATION_ID), _build_cost(ENERGY_STATION_ID)]
	building_153_button.text = "%s\nПостроить %d $" % [BUILDING_REGISTRY.display_name(FIRE_TOWER_ID), _build_cost(FIRE_TOWER_ID)]
	building_155_button.text = "%s\nПостроить %d $" % [BUILDING_REGISTRY.display_name(SOLDIERS_ID), _build_cost(SOLDIERS_ID)]
	if build_mode:
		return
	building_151_button.disabled = _has_energy_station() or credits < _build_cost(ENERGY_STATION_ID)
	building_155_button.disabled = credits < _build_cost(SOLDIERS_ID)
	building_153_button.disabled = credits < _build_cost(FIRE_TOWER_ID)

func _update_selected_building() -> void:
	_update_building_palette()
	for index: int in range(building_picker.item_count):
		if building_picker.get_item_id(index) == selected_building_id:
			building_picker.select(index)
			break
	var profile: Dictionary = GameBalance.BUILDINGS.get(selected_building_id, {})
	var building_name: String = str(profile.get("name", "unknown"))
	var display_name: String = _display_building_name(selected_building_id, building_name)
	selected_label.text = "Выбрано: %s\nСтоимость: %d $" % [display_name, _build_cost(selected_building_id)]
	build_button.text = "Построить %s" % display_name

func _display_building_name(building_id: int, fallback_name: String) -> String:
	var display_name: String = BUILDING_REGISTRY.display_name(building_id)
	return display_name if not display_name.is_empty() else fallback_name.replace("_", " ").capitalize()

func _update_hud(message: String) -> void:
	PerfSection.begin("HUD")
	status_label.text = message
	PerfSection.end()
