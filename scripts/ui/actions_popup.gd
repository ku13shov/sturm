class_name ActionsPopup
extends Control
## Дополнительные действия карточками (UI-1, шаг U4b) вместо выпадающего списка.
## Собирается кодом из темы кита. Игровая логика остаётся в graybox_vertical_slice.gd: окно получает данные
## через open()/refresh() и сообщает о нажатиях сигналами.
##
## Закрытое действие серое с замком и причиной, выбранное оранжевое, у использованного (зарядов нет) подпись «нет зарядов»;
## тап вне окна закрывает его (это делает игра); появление 0.2 с со сдвигом 14 px, закрытие 0.14 с.

signal apply_pressed(action_id: int)
signal close_requested

const UI_THEME: Theme = preload("res://assets/ui/ui_kit_theme.tres")
const MARQUEE_LABEL: Script = preload("res://scripts/ui/marquee_label.gd")
## Иконка действия по id (assets/sprites/ui/actions, 256 px с mipmaps); общая ic_actions — запасная.
const ACTION_ICONS: Dictionary = {
	1: preload("res://assets/sprites/ui/actions/action_recon.png"),
	2: preload("res://assets/sprites/ui/actions/action_repair.png"),
	3: preload("res://assets/sprites/ui/actions/action_bomb.png"),
	4: preload("res://assets/sprites/ui/actions/action_instant_death.png"),
	5: preload("res://assets/sprites/ui/actions/action_paralyze.png"),
	6: preload("res://assets/sprites/ui/actions/action_poison_gas.png"),
	7: preload("res://assets/sprites/ui/actions/action_super_shield.png"),
	8: preload("res://assets/sprites/ui/actions/action_invulnerability.png"),
	9: preload("res://assets/sprites/ui/actions/action_radius_bonus.png"),
	10: preload("res://assets/sprites/ui/actions/action_extreme_damage.png"),
	11: preload("res://assets/sprites/ui/actions/action_stun.png"),
	12: preload("res://assets/sprites/ui/actions/action_smart_bomb.png"),
}
const TEX_ACTION_FALLBACK: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_actions.png")
const TEX_LOCK: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_lock.png")
const TEX_CLOSE: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_close.png")

const PANEL_WIDTH: float = 408.0
const PAD_TOP: float = 56.0
const PAD_SIDE: float = 28.0
const PAD_BOTTOM: float = 40.0
const CARD_SIZE: Vector2 = Vector2(112.0, 136.0)
const ICON_SIZE: float = 56.0
const SCROLL_HEIGHT: float = 284.0
const BOTTOM_GAP: float = 92.0
const ANIM_IN: float = 0.2
const ANIM_OUT: float = 0.14
const SLIDE_PX: float = 14.0

const COLOR_SAND: Color = Color(0.9608, 0.851, 0.6902, 1.0)
const COLOR_DIM: Color = Color(0.6902, 0.5647, 0.4392, 1.0)
const COLOR_COPPER: Color = Color(0.9098, 0.5725, 0.2275, 1.0)

var is_open: bool = false
var selected_id: int = -1

var _entries: Array[Dictionary] = []
var _cards: Dictionary = {}
var _icons: Dictionary = {}
var _group: ButtonGroup = ButtonGroup.new()
var _frame: Panel
var _vbox: VBoxContainer
var _status_label: Label
var _grid: GridContainer
var _touch_scroll: UiTouchScroll
var _apply_button: Button
var _frame_base: Vector2 = Vector2.ZERO
var _tween: Tween
var _closing: bool = false
var _tight_font: Font


## Карточка действия: кнопка с выбором (toggle) и содержимым из обычных узлов.
class ActionCard extends Button:
	var action_id: int = -1
	var locked: bool = false
	var charges: int = 0
	var charges_label: Label
	var name_label

	func _init() -> void:
		theme_type_variation = &"CardButton"
		toggle_mode = true
		focus_mode = Control.FOCUS_NONE
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(108.0, 136.0)


func _ready() -> void:
	theme = UI_THEME
	_tight_font = _make_tight_font()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_prepare_icons()
	_build_ui()
	get_viewport().size_changed.connect(_center_frame)


## Показать окно. entries = [{id, name, locked_reason, charges}], status = строка про звание и опыт.
func open(entries: Array[Dictionary], status: String) -> void:
	_entries = entries
	_status_label.text = status
	_rebuild_cards()
	_select_default()
	_update_apply_state()
	if is_open and not _closing:
		return
	is_open = true
	_closing = false
	visible = true
	_fit_frame()
	_kill_tween()
	_frame.modulate.a = 0.0
	_frame.position = _frame_base + Vector2(0.0, SLIDE_PX)
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_frame, "modulate:a", 1.0, ANIM_IN)
	_tween.tween_property(_frame, "position:y", _frame_base.y, ANIM_IN).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Обновить заряды и замки у открытого окна, не сбрасывая выбор и прокрутку.
func refresh(entries: Array[Dictionary], status: String) -> void:
	if not is_open:
		return
	_status_label.text = status
	for entry: Dictionary in entries:
		var card: ActionCard = _cards.get(int(entry.get("id", -1))) as ActionCard
		if card == null:
			continue
		var reason: String = str(entry.get("locked_reason", ""))
		var charges: int = int(entry.get("charges", 0))
		var now_locked: bool = not reason.is_empty()
		if card.locked != now_locked or card.charges != charges:
			_entries = entries
			_rebuild_cards()
			_select_keep(selected_id)
			break
	_update_apply_state()


func close() -> void:
	if not is_open or _closing:
		return
	_closing = true
	_kill_tween()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_frame, "modulate:a", 0.0, ANIM_OUT)
	_tween.tween_property(_frame, "position:y", _frame_base.y + SLIDE_PX * 0.6, ANIM_OUT)
	_tween.chain().tween_callback(_finish_close)


func close_now() -> void:
	_kill_tween()
	is_open = false
	_closing = false
	visible = false


func contains_point(point: Vector2) -> bool:
	return is_open and visible and _frame != null and _frame.get_global_rect().has_point(point)


func _build_ui() -> void:
	_frame = Panel.new()
	_frame.name = "Frame"
	_frame.theme_type_variation = &"PanelFrame"
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	_frame.size = Vector2(PANEL_WIDTH, 420.0)
	add_child(_frame)

	var title: Label = _make_label("ДОПОЛНИТЕЛЬНЫЕ ДЕЙСТВИЯ", 17, COLOR_SAND)
	title.name = "Title"
	title.position = Vector2(84.0, 0.0)
	title.size = Vector2(PANEL_WIDTH - 154.0, 36.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_frame.add_child(title)

	var close_button: UiCloseButton = UiCloseButton.new()
	close_button.place_in_frame(PANEL_WIDTH)
	close_button.pressed.connect(func() -> void: close_requested.emit())
	_frame.add_child(close_button)

	_vbox = VBoxContainer.new()
	_vbox.name = "Content"
	_vbox.position = Vector2(PAD_SIDE, PAD_TOP)
	_vbox.size = Vector2(PANEL_WIDTH - PAD_SIDE * 2.0, 10.0)
	_vbox.add_theme_constant_override("separation", 8)
	_frame.add_child(_vbox)
	_vbox.minimum_size_changed.connect(_fit_frame)

	_status_label = _make_label("", 15, COLOR_DIM)
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_vbox.add_child(_status_label)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_style_scrollbar(scroll)
	_touch_scroll = UiTouchScroll.new()
	_touch_scroll.name = "CardsScroll"
	_vbox.add_child(_touch_scroll)
	_touch_scroll.setup(scroll, SCROLL_HEIGHT)
	_touch_scroll.tapped.connect(_on_list_tapped)
	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 8)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_grid)

	_apply_button = Button.new()
	_apply_button.theme_type_variation = &"PrimaryButton"
	_apply_button.text = "ПРИМЕНИТЬ"
	_apply_button.focus_mode = Control.FOCUS_NONE
	_apply_button.custom_minimum_size = Vector2(0.0, 44.0)
	_apply_button.add_theme_font_size_override("font_size", 18)
	_apply_button.pressed.connect(_on_apply_pressed)
	_vbox.add_child(_apply_button)


## Полоса прокрутки из ассетов кита (общий стиль в scripts/ui/ui_scroll_style.gd).
func _style_scrollbar(scroll: ScrollContainer) -> void:
	UiScrollStyle.apply(scroll.get_v_scroll_bar())


func _rebuild_cards() -> void:
	for child: Node in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	_cards.clear()
	for entry: Dictionary in _entries:
		var card: ActionCard = _make_card(entry)
		_grid.add_child(card)
		_cards[card.action_id] = card


func _make_card(entry: Dictionary) -> ActionCard:
	var card: ActionCard = ActionCard.new()
	card.action_id = int(entry.get("id", -1))
	card.charges = int(entry.get("charges", 0))
	var reason: String = str(entry.get("locked_reason", ""))
	card.locked = not reason.is_empty()
	card.disabled = card.locked
	card.button_group = _group

	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 6.0
	box.offset_top = 10.0
	box.offset_right = -6.0
	box.offset_bottom = -6.0
	box.add_theme_constant_override("separation", 2)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(box)

	var icon_texture: Texture2D = _icons.get(card.action_id, TEX_ACTION_FALLBACK) as Texture2D
	var icon: TextureRect = _make_icon(icon_texture, ICON_SIZE)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	var action_name: String = str(entry.get("name", ""))
	# Как в палитре построек: один кегль у всех, влезает — статично, не влезает — троеточие,
	# у выбранной карточки название едет бегущей строкой.
	var name_label = MARQUEE_LABEL.new()
	name_label.setup(15, COLOR_SAND, HORIZONTAL_ALIGNMENT_CENTER)
	name_label.set_text(action_name)
	name_label.custom_minimum_size = Vector2(0.0, 20.0)
	box.add_child(name_label)
	card.name_label = name_label

	if card.locked:
		icon.modulate.a = 0.35
		var reason_label: Label = _make_label(reason, 12, COLOR_DIM)
		reason_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		reason_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		reason_label.custom_minimum_size = Vector2(0.0, 28.0)
		reason_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		_use_tight_font(reason_label)
		box.add_child(reason_label)
		var lock: TextureRect = _make_icon(TEX_LOCK, 20.0)
		lock.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		lock.offset_left = -28.0
		lock.offset_top = 6.0
		lock.offset_right = -8.0
		lock.offset_bottom = 26.0
		card.add_child(lock)
	else:
		var charges_text: String = "зарядов: %d" % card.charges if card.charges > 0 else "нет зарядов"
		card.charges_label = _make_label(charges_text, 12, COLOR_COPPER if card.charges > 0 else COLOR_DIM)
		card.charges_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.charges_label.custom_minimum_size = Vector2(0.0, 28.0)
		card.charges_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		_use_tight_font(card.charges_label)
		box.add_child(card.charges_label)
		card.toggled.connect(_on_card_toggled.bind(card.action_id))
		if card.charges <= 0:
			card.modulate = Color(0.78, 0.7, 0.66, 1.0)
	return card


func _select_default() -> void:
	# Первое открытое действие с зарядами, иначе первое открытое.
	var pick: int = -1
	for entry: Dictionary in _entries:
		var card: ActionCard = _cards.get(int(entry.get("id", -1))) as ActionCard
		if card == null or card.locked:
			continue
		if pick < 0:
			pick = card.action_id
		if card.charges > 0:
			pick = card.action_id
			break
	_select_keep(pick)


func _select_keep(action_id: int) -> void:
	var card: ActionCard = _cards.get(action_id) as ActionCard
	if card == null or card.locked:
		selected_id = -1
		_update_name_selection()
		return
	card.set_pressed_no_signal(true)
	selected_id = action_id
	_update_name_selection()


## Бегущая строка названия только у выбранной карточки (как в палитре построек).
func _update_name_selection() -> void:
	for card_value: Variant in _cards.values():
		var card: ActionCard = card_value as ActionCard
		if card != null and card.name_label != null:
			card.name_label.set_selected_state(card.action_id == selected_id)


func _on_card_toggled(pressed: bool, action_id: int) -> void:
	if pressed:
		selected_id = action_id
		_update_name_selection()
		_update_apply_state()


## Короткое касание списка: выбрать открытую карточку под пальцем (протяжку обрабатывает UiTouchScroll).
func _on_list_tapped(global_point: Vector2) -> void:
	for card_value: Variant in _cards.values():
		var card: ActionCard = card_value as ActionCard
		if card == null or card.locked:
			continue
		if card.get_global_rect().has_point(global_point):
			card.button_pressed = true
			return


func _update_apply_state() -> void:
	var card: ActionCard = _cards.get(selected_id) as ActionCard
	_apply_button.disabled = card == null or card.locked or card.charges <= 0


func _on_apply_pressed() -> void:
	var card: ActionCard = _cards.get(selected_id) as ActionCard
	if card == null or card.locked or card.charges <= 0:
		return
	apply_pressed.emit(selected_id)


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


## Иконки с mipmaps: в импорте они уже включены, а если кэш ещё старый — догенерируем на месте,
## чтобы уменьшенные до 56 px иконки не рябили.
func _prepare_icons() -> void:
	_icons.clear()
	for action_id: Variant in ACTION_ICONS.keys():
		var tex: Texture2D = ACTION_ICONS[action_id] as Texture2D
		if tex == null:
			continue
		var img: Image = tex.get_image()
		if img == null or img.is_compressed() or img.has_mipmaps():
			_icons[action_id] = tex
			continue
		img.generate_mipmaps()
		_icons[action_id] = ImageTexture.create_from_image(img)


## Шрифт темы без разрядки между буквами: мелкие подписи карточек не упираются в край.
func _make_tight_font() -> Font:
	var base: Font = get_theme_font("font")
	if base == null:
		return null
	var tight: FontVariation = FontVariation.new()
	tight.base_font = base
	tight.spacing_glyph = 0
	return tight


func _use_tight_font(label: Label) -> void:
	if _tight_font != null:
		label.add_theme_font_override("font", _tight_font)


func _make_icon(texture: Texture2D, side: float) -> TextureRect:
	var icon: TextureRect = TextureRect.new()
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(side, side)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _finish_close() -> void:
	is_open = false
	_closing = false
	visible = false


func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null


func _fit_frame() -> void:
	if _frame == null or _vbox == null:
		return
	_frame.size = Vector2(PANEL_WIDTH, PAD_TOP + _vbox.get_combined_minimum_size().y + PAD_BOTTOM)
	_center_frame()


## Окно стоит внизу по центру над рядом кнопок HUD; считается от размера экрана, а не узла.
func _center_frame() -> void:
	if _frame == null:
		return
	var screen: Vector2 = get_viewport_rect().size
	var insets: Vector4 = UiSafeArea.insets(get_viewport())
	var origin: Vector2 = get_global_transform_with_canvas().origin
	var target: Vector2 = Vector2((screen.x - _frame.size.x) * 0.5, screen.y - _frame.size.y - BOTTOM_GAP - insets.w)
	_frame_base = (target - origin).round()
	if _tween == null or not _tween.is_running():
		_frame.position = _frame_base
