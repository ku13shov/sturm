class_name HelpMenu
extends Control

const START_MENU_SCENE: String = "res://scenes/ui/start_menu.tscn"

const GAME_SCENE: String = "res://scenes/gameplay/graybox_vertical_slice.tscn"
const SAVE_PATH: String = "user://sturmtrupp_survival_save.json"
const SAVE_BACKUP_PATH: String = "user://sturmtrupp_survival_save.bak"
const HELP_PAGES: Array[Dictionary] = [
	{"title": "Введение", "text": """Противные существа, напоминающие насекомых, подвергают опасности выживание людей на Марсе.
Командуй обороной на Марсе! Строй оборонительные сооружения и исследовательские станции и применяй все имеющиеся технологии, чтобы избежать худшего.

Штурмовая группа Марс! Будь свидетелем того, как летают клопы!

Больше информации: www.handy-games.com

Текст перенесён из страницы оригинальной игры."""},
	{"title": "Процесс игры", "text": """В начале игры твой корабль стыкуется с центральной базой. Теперь твоё главное задание — оборона этого важного сооружения.

После модернизации таких зданий как центральная база, тебе откроются новые технологии и оборонительные сооружения. Применяй их умело, чтобы выстоять определённое количество атак. После этого ты перейдёшь в следующий уровень и получишь новое ответственное задание. В это время твой прогресс и разработанные технологии будут сохранены и ты можешь использовать их и в будущем.

В модусе «Атака Марса» ты начнёшь игру на случайной карте. Игра будет длиться пока враги не уничтожат твою базу.

Оригинальный скриншот обрезан внизу страницы; отсутствующий текст не восстановлен."""},
	{"title": "Управление", "text": """Оригинальная цифровая клавиатура:

4 / 6 — курсор влево / вправо
2 / 8 — курсор вверх / вниз
1 / 3 / 7 / 9 — диагональное перемещение
# — дополнительные действия
* — вернуться на центральную базу
Левая экранная клавиша / центральная клавиша навигации — выбор
Правая экранная клавиша — закрыть, назад, отменить
0 — пауза

Современный интерфейс прототипа использует мышь и сенсорное нажатие."""},
	{"title": "Здания: основы", "text": """В игре имеется два вида зданий: главные здания и оборонительные сооружения. Модернизация главных зданий даёт возможность строить новые здания, развивать новые технологии и активировать дополнительные действия.

Каждое здание имеет определённое количество очков жизни (ОЖ). При повреждении ОЖ понижаются. При повышенной обороне (О) минимизируется ущерб, наносимый врагами.

Оборонительные сооружения имеют дополнительные данные: интенсивность атаки (А), наносимая одним выстрелом; радиус поражения (Р) при атаке."""},
	{"title": "Исследования", "text": """В станции исследования можно разрабатывать новые технологии. Они будут автоматически установлены в соответствующем здании. Только щитовое прикрытие надо монтировать вручную.

Радиус поражения — повышает радиус поражения твоих оборонительных сооружений.

Вооружение — повышает оборону всех сооружений.

Интенсивность атаки — твои оборонительные сооружения наносят больше вреда.

Щитовое прикрытие — устанавливается на каждом сооружении. Оно поглощает ущерб и самостоятельно восстанавливается. При тяжёлом повреждении щитовое прикрытие будет сорвано."""},
	{"title": "Дополнительные действия", "text": """За каждого уничтоженного врага ты получаешь очки опыта. Если ты имеешь достаточно очков опыта, тебе присвоят новое звание, и ты получишь новое дополнительное действие. Ты можешь активировать его в соответствующем здании и при желании применить.

Оригинальная справка перечисляет: разведывательный полёт, быстрый ремонт, бомба, быстрая смерть, парализующие лучи, ядовитый газ, суперщит, неразрушимость, бонус радиуса поражения, экстремальная сила повреждения, оглушительные лучи и интеллигентная бомба.

Численные параметры эффектов в прототипе могут отличаться."""},
	{"title": "Здания: описания", "text": """Центральная база — всеми силами обороняй базу; её модернизация открывает новые здания.

Энергостанция нужна для лазерной и плазменной башен, башни Теслы и щитового прикрытия. Центр коммуникации нужен для БПЛА, радарной вышки и сателлита.

Лазерная башня — самая слабая из оборонительных башен; на втором уровне также наносит огневое повреждение.
Огневая башня имеет низкий радиус поражения, но очень высокое огневое повреждение.
Плазменная башня — улучшенная лазерная башня с более высоким радиусом и сильным энергетическим повреждением.
Солдаты стреляют во всё, что движется, наносят пулевое повреждение и после модернизации прячутся в бункерах.
Радарная вышка повышает радиус видимости, обнаруживает невидимых жуков и не имеет оборонительных функций.
Сателлит повышает радиус видимости, но не обнаруживает невидимых насекомых; модернизированный даёт полный обзор.

Текст перенесён из доступных страниц справки оригинала. Неописанные здания не дополнены догадками."""}
]

const SWIPE_MIN_DISTANCE: float = 56.0
const SWIPE_HORIZONTAL_RATIO: float = 1.4

@onready var frame: Panel = $Frame
@onready var counter_label: Label = $Frame/Content/PageCounter
@onready var title_label: Label = $Frame/Content/ChapterTitle
@onready var text_label: RichTextLabel = $Frame/Content/PageText
@onready var previous_button: Button = $Frame/Content/NavRow/PreviousButton
@onready var next_button: Button = $Frame/Content/NavRow/NextButton
@onready var content: Control = $Frame/Content
var close_button: UiCloseButton
var dots: PageDots
var page_index: int = 0
var swipe_active: bool = false
var swipe_start: Vector2 = Vector2.ZERO
var page_tween: Tween

func _ready() -> void:
	dots = PageDots.new()
	dots.count = HELP_PAGES.size()
	content.add_child(dots)
	content.move_child(dots, counter_label.get_index() + 1)
	close_button = UiCloseButton.new()
	frame.add_child(close_button)
	close_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	close_button.offset_left = -UiCloseButton.HIT_SIZE - 6.0
	close_button.offset_right = -6.0
	close_button.offset_top = 0.0
	close_button.offset_bottom = UiCloseButton.HIT_SIZE
	close_button.pressed.connect(_return_to_menu)
	UiScrollStyle.apply(text_label.get_v_scroll_bar())
	previous_button.pressed.connect(_previous_page)
	next_button.pressed.connect(_next_page)
	_refresh_page(false)

func _previous_page() -> void:
	if page_index > 0:
		_go_to(page_index - 1)

func _next_page() -> void:
	if page_index < HELP_PAGES.size() - 1:
		_go_to(page_index + 1)
	else:
		_return_to_menu()

func _go_to(index: int) -> void:
	page_index = clampi(index, 0, HELP_PAGES.size() - 1)
	_refresh_page(true)

func _refresh_page(animate: bool) -> void:
	var page: Dictionary = HELP_PAGES[page_index]
	title_label.text = str(page["title"])
	text_label.clear()
	text_label.append_text(str(page["text"]))
	text_label.scroll_to_line(0)
	counter_label.text = "%d / %d" % [page_index + 1, HELP_PAGES.size()]
	dots.current = page_index
	previous_button.disabled = page_index == 0
	var is_last: bool = page_index == HELP_PAGES.size() - 1
	next_button.text = "ГОТОВО" if is_last else "ДАЛЕЕ"
	if animate:
		if page_tween != null and page_tween.is_valid():
			page_tween.kill()
		title_label.modulate.a = 0.0
		text_label.modulate.a = 0.0
		page_tween = create_tween().set_parallel(true)
		page_tween.tween_property(title_label, "modulate:a", 1.0, 0.18)
		page_tween.tween_property(text_label, "modulate:a", 1.0, 0.18)

func _input(event: InputEvent) -> void:
	# Свайп влево/вправо по области текста. Вертикальное движение остаётся прокруткой текста.
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb: InputEventMouseButton = event
		if mb.pressed:
			swipe_active = content.get_global_rect().has_point(mb.position) \
				and not previous_button.get_global_rect().has_point(mb.position) \
				and not next_button.get_global_rect().has_point(mb.position)
			swipe_start = mb.position
		elif swipe_active:
			swipe_active = false
			var delta: Vector2 = mb.position - swipe_start
			if absf(delta.x) >= SWIPE_MIN_DISTANCE and absf(delta.x) > absf(delta.y) * SWIPE_HORIZONTAL_RATIO:
				if delta.x < 0.0:
					_next_page_swipe()
				else:
					_previous_page()

func _next_page_swipe() -> void:
	# Свайп на последней странице меню не закрывает.
	if page_index < HELP_PAGES.size() - 1:
		_go_to(page_index + 1)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_return_to_menu()

func _return_to_menu() -> void:
	get_tree().change_scene_to_file(START_MENU_SCENE)
