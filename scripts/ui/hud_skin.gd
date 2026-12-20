class_name HudSkin
extends Node
## Скин и раскладка HUD по утверждённому превью (UI-1, шаг U2).
## Не меняет логику игры: красит существующие узлы (миникарта, плашка денег, кнопки) и добавляет рамку,
## мигалку и свечение. Тревога включается снаружи через set_alarm(). Отступы по Safe Area через UiSafeArea.

const UI_THEME: Theme = preload("res://assets/ui/ui_kit_theme.tres")
const TEX_FRAME: Texture2D = preload("res://assets/ui/kit/ui_kit/btn_secondary_normal.png")
const TEX_LAMP_OFF: Texture2D = preload("res://assets/ui/kit/ui_kit/beacon_off.png")
const TEX_LAMP_DIM: Texture2D = preload("res://assets/ui/kit/ui_kit/beacon_dim.png")
const TEX_LAMP_BRIGHT: Texture2D = preload("res://assets/ui/kit/ui_kit/beacon_bright.png")
const TEX_GLOW: Texture2D = preload("res://assets/ui/kit/ui_kit/glow_radial_alpha.png")
const TEX_MONEY: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_money.png")
const TEX_PAUSE: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_pause.png")
const TEX_DEBUG: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_debug.png")
const TEX_ACTIONS: Texture2D = preload("res://assets/ui/kit/ui_kit/ic_actions.png")

const Z_HUD: int = 1800
const MARGIN: float = 10.0
const MAP_SIZE: Vector2 = Vector2(84.0, 84.0)
const MAP_BEVEL: float = 8.0
const MAP_FILL: Color = Color(0.02, 0.015, 0.01, 0.9)
## Бордер миникарты: рамка кнопки secondary, нарезка 40 px исходника, ширина x0.22 (как в превью).
const FRAME_SCALE: float = 0.22
const LAMP_SIZE: Vector2 = Vector2(24.0, 22.0)
const LAMP_OVERLAP: float = 5.0
## Свечение: спрайт 58x58, верхние 19 px срезаны, чтобы оно не заходило на карту.
const GLOW_FULL: float = 58.0
const GLOW_CUT: float = 19.0
const ALARM_COLOR: Color = Color(1.0, 0.12, 0.05, 1.0)
const PULSE_SECONDS: float = 0.9
const PLATE_SIZE: Vector2 = Vector2(140.0, 50.0)
const WAVE_PLATE_SIZE: Vector2 = Vector2(140.0, 36.0)
const WAVE_PLATE_GAP: float = 6.0
const WAVE_COLOR: Color = Color(0.93, 0.87, 0.76, 1.0)
const MONEY_COLOR: Color = Color(0.91, 0.573, 0.227, 1.0)
## Подпись «−N» после покупки: цвет красной цены из кита, держится ~0.55 с и гаснет за 0.45 с.
const SPEND_COLOR: Color = Color(1.0, 0.353, 0.235, 1.0)
const SPEND_HOLD: float = 0.55
const SPEND_FADE: float = 0.45
const BUTTON_HEIGHT: float = 44.0
const BUTTON_GAP: float = 8.0
const BUTTON_ICON_PX: float = 20.0
const BUTTON_PAD_X: float = 28.0
## Кнопка отмены стройки: крупная, по центру над нижним рядом.
const CANCEL_WIDTH: float = 150.0
const CANCEL_HEIGHT: float = 48.0

var _playfield: Control
var _minimap: ColorRect
var _credits_badge: Control
var _credits_text: Label
var _pause: Button
var _actions: Button
var _debug: Button
var _cancel: Button
var _map_back: MapBack
var _frame: MinimapFrame
var _glow: TextureRect
var _lamp: Control
var _lamp_dim: TextureRect
var _lamp_bright: TextureRect
var _money_icon: TextureRect
var _spend_label: Label
var _wave_plate: Control
var _wave_text: Label
var _alarm: bool = false
var _tween: Tween
var _shake_tween: Tween
var _spend_tween: Tween


## Заливка карты со скошенными углами (под содержимым миникарты).
class MapBack extends Control:
	var bevel: float = 9.0
	var fill: Color = Color(0.02, 0.015, 0.01, 0.9)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		var s: Vector2 = size
		var b: float = bevel
		draw_colored_polygon(PackedVector2Array([
			Vector2(b, 0.0), Vector2(s.x - b, 0.0), Vector2(s.x, b), Vector2(s.x, s.y - b),
			Vector2(s.x - b, s.y), Vector2(b, s.y), Vector2(0.0, s.y - b), Vector2(0.0, b),
		]), fill)


## Тонкий бордер миникарты (9-patch в полном разрешении, нарисованный в масштабе).
class MinimapFrame extends Control:
	var style: StyleBox

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		if style != null:
			draw_style_box(style, Rect2(Vector2.ZERO, size))


func setup(playfield: Control, minimap: ColorRect, credits_badge: Control, credits_text: Label, pause_button: Button, actions_button: Button, debug_button: Button, cancel_button: Button) -> void:
	_playfield = playfield
	_minimap = minimap
	_credits_badge = credits_badge
	_credits_text = credits_text
	_pause = pause_button
	_actions = actions_button
	_debug = debug_button
	_cancel = cancel_button
	_build_minimap_skin()
	_skin_money()
	_skin_button(_pause, &"SmallButton", TEX_PAUSE)
	_skin_button(_debug, &"SmallButton", TEX_DEBUG)
	_skin_button(_actions, &"SmallPrimaryButton", TEX_ACTIONS)
	if is_instance_valid(_cancel):
		_cancel.theme = UI_THEME
		_cancel.theme_type_variation = &"SecondaryButton"
		_cancel.icon = null
		_cancel.focus_mode = Control.FOCUS_NONE
		# Шрифт как у ПАУЗА / ДЕБАГ / ДЕЙСТВИЯ (SmallButton), без иконки.
		_cancel.add_theme_font_size_override("font_size", 16)
		var small_font: Font = UI_THEME.get_font(&"font", &"SmallButton")
		if small_font != null:
			_cancel.add_theme_font_override("font", small_font)
		_cancel.custom_minimum_size = Vector2(0.0, CANCEL_HEIGHT)
	get_viewport().size_changed.connect(apply_layout)
	# Раскладка портретного режима (PortraitLayout) срабатывает отложенно, поэтому и мы после неё.
	apply_layout()
	call_deferred("apply_layout")


## Тревога миникарты: мигалка горит и пульсирует, под рамкой красное свечение.
func set_alarm(on: bool) -> void:
	if on == _alarm:
		return
	_alarm = on
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
	_lamp_dim.visible = on
	_lamp_bright.modulate.a = 0.0
	_glow.modulate = Color(ALARM_COLOR.r, ALARM_COLOR.g, ALARM_COLOR.b, 0.0)
	if not on:
		return
	_tween = create_tween().set_loops()
	_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_method(_set_pulse, 0.0, 1.0, PULSE_SECONDS * 0.45)
	_tween.tween_method(_set_pulse, 1.0, 0.0, PULSE_SECONDS * 0.55)


func is_alarm_on() -> bool:
	return _alarm


func _set_pulse(value: float) -> void:
	_lamp_bright.modulate.a = value
	_glow.modulate.a = value


func _build_minimap_skin() -> void:
	# Старая прямоугольная заливка и рамка заменяются: заливку рисует MapBack со скосами, рамку MinimapFrame.
	_minimap.color = Color(0.0, 0.0, 0.0, 0.0)
	var old_frame: Control = _minimap.get_node_or_null("MiniMapFrame") as Control
	if old_frame != null:
		old_frame.visible = false

	_map_back = MapBack.new()
	_map_back.name = "MiniMapBack"
	_map_back.bevel = MAP_BEVEL
	_map_back.fill = MAP_FILL
	_map_back.z_index = Z_HUD - 1
	_playfield.add_child(_map_back)

	var style: NinePatchScaled = NinePatchScaled.new()
	style.texture = TEX_FRAME
	style.slice = Vector4i(40, 40, 40, 40)
	style.draw_scale = FRAME_SCALE
	style.draw_center = false
	_frame = MinimapFrame.new()
	_frame.name = "MiniMapBorder"
	_frame.style = style
	_frame.z_index = Z_HUD + 1
	_playfield.add_child(_frame)

	# Свечение: нижняя часть спрайта (верх срезан), сложение цветов, окрашено в красный.
	var glow_tex: AtlasTexture = AtlasTexture.new()
	glow_tex.atlas = TEX_GLOW
	var tex_size: Vector2 = TEX_GLOW.get_size()
	var cut: float = tex_size.y * GLOW_CUT / GLOW_FULL
	glow_tex.region = Rect2(0.0, cut, tex_size.x, tex_size.y - cut)
	_glow = TextureRect.new()
	_glow.name = "MiniMapGlow"
	_glow.texture = glow_tex
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow.modulate = Color(ALARM_COLOR.r, ALARM_COLOR.g, ALARM_COLOR.b, 0.0)
	var add_material: CanvasItemMaterial = CanvasItemMaterial.new()
	add_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = add_material
	_glow.z_index = Z_HUD
	_playfield.add_child(_glow)

	# Мигалка перевёрнута на 180° и свисает с нижнего края рамки по центру.
	_lamp = Control.new()
	_lamp.name = "MiniMapBeacon"
	_lamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lamp.size = LAMP_SIZE
	_lamp.pivot_offset = LAMP_SIZE * 0.5
	_lamp.rotation = PI
	_lamp.z_index = Z_HUD + 2
	_playfield.add_child(_lamp)
	_lamp.add_child(_lamp_layer(TEX_LAMP_OFF))
	_lamp_dim = _lamp_layer(TEX_LAMP_DIM)
	_lamp_dim.visible = false
	_lamp.add_child(_lamp_dim)
	_lamp_bright = _lamp_layer(TEX_LAMP_BRIGHT)
	_lamp_bright.modulate.a = 0.0
	_lamp.add_child(_lamp_bright)


func _lamp_layer(texture: Texture2D) -> TextureRect:
	var layer: TextureRect = TextureRect.new()
	layer.texture = texture
	layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.size = LAMP_SIZE
	return layer


func _skin_money() -> void:
	_credits_badge.remove_theme_stylebox_override("panel")
	_credits_badge.theme = UI_THEME
	_credits_badge.theme_type_variation = &"InfoPlate"
	_money_icon = TextureRect.new()
	_money_icon.name = "MoneyIcon"
	_money_icon.texture = TEX_MONEY
	_money_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_money_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_money_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_credits_badge.add_child(_money_icon)
	_credits_text.z_index = 0
	_credits_text.add_theme_font_size_override("font_size", 24)
	_credits_text.add_theme_color_override("font_color", MONEY_COLOR)
	_credits_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_credits_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_spend_label = Label.new()
	_spend_label.name = "MoneySpend"
	_spend_label.theme = UI_THEME
	_spend_label.add_theme_font_size_override("font_size", 22)
	_spend_label.add_theme_color_override("font_color", SPEND_COLOR)
	_spend_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_spend_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_spend_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spend_label.z_index = Z_HUD
	_spend_label.modulate.a = 0.0
	_playfield.add_child(_spend_label)


## Тряска плашки денег при нехватке средств: поворот на пару градусов, как в попапе палитры и карточке здания
## (6 шагов по 0.06 с ≈ 0.36 с, в конце возврат в 0°).
func shake_money() -> void:
	if not is_instance_valid(_credits_badge):
		return
	_credits_badge.pivot_offset = _credits_badge.size * 0.5
	if _shake_tween != null and _shake_tween.is_valid():
		_shake_tween.kill()
	_shake_tween = create_tween()
	for angle: float in [-2.5, 2.5, -2.0, 2.0, -1.0, 0.0]:
		_shake_tween.tween_property(_credits_badge, "rotation_degrees", angle, 0.06)


## Короткая подпись «−N» у плашки денег после покупки: ~1 с всего, затем гаснет.
func show_spend(amount: int) -> void:
	if _spend_label == null or amount <= 0:
		return
	_spend_label.text = "−%d" % amount
	_spend_label.modulate.a = 1.0
	if _spend_tween != null and _spend_tween.is_valid():
		_spend_tween.kill()
	_spend_tween = create_tween()
	_spend_tween.tween_interval(SPEND_HOLD)
	_spend_tween.tween_property(_spend_label, "modulate:a", 0.0, SPEND_FADE)


## Плашка «Атака N / всего» под плашкой денег, в том же стиле (InfoPlate). Создаётся один раз после setup().
func setup_wave_plate() -> void:
	if _wave_plate != null or not is_instance_valid(_playfield):
		return
	var plate: Panel = Panel.new()
	plate.name = "WavePlate"
	plate.theme = UI_THEME
	plate.theme_type_variation = &"InfoPlate"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.z_index = Z_HUD
	_playfield.add_child(plate)
	_wave_plate = plate
	_wave_text = Label.new()
	_wave_text.name = "WaveText"
	_wave_text.theme = UI_THEME
	_wave_text.add_theme_font_size_override("font_size", 18)
	_wave_text.add_theme_color_override("font_color", WAVE_COLOR)
	_wave_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wave_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_wave_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(_wave_text)
	apply_layout()


func set_wave(current: int, total: int) -> void:
	if _wave_text == null:
		return
	var text: String = "Атака %d / %d" % [current, total]
	if _wave_text.text != text:
		_wave_text.text = text


## Вписывает иконку в квадрат с сохранением пропорций: у кнопок одинаковый визуальный размер значков
## (молния в исходнике высокая и узкая, из-за этого она казалась крупнее).
static func _square_icon(source: Texture2D, side: int = 96) -> Texture2D:
	var img: Image = source.get_image()
	if img == null:
		return source
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var k: float = float(side) / float(maxi(img.get_width(), img.get_height()))
	var w: int = maxi(1, roundi(float(img.get_width()) * k))
	var h: int = maxi(1, roundi(float(img.get_height()) * k))
	img.resize(w, h, Image.INTERPOLATE_LANCZOS)
	var canvas: Image = Image.create(side, side, false, Image.FORMAT_RGBA8)
	canvas.fill(Color(0.0, 0.0, 0.0, 0.0))
	canvas.blend_rect(img, Rect2i(Vector2i.ZERO, Vector2i(w, h)), Vector2i((side - w) / 2, (side - h) / 2))
	return ImageTexture.create_from_image(canvas)


func _skin_button(button: Button, variation: StringName, icon: Texture2D) -> void:
	button.theme = UI_THEME
	button.theme_type_variation = variation
	button.icon = _square_icon(icon)
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(0.0, BUTTON_HEIGHT)


## Ширина кнопки под самый длинный из текстов (для паузы: «ПАУЗА» и «ПРОДОЛЖИТЬ»), чтобы ряд не прыгал.
func _button_width(button: Button, texts: Array[String]) -> float:
	var font: Font = button.get_theme_font("font")
	var font_size: int = button.get_theme_font_size("font_size")
	var widest: float = 0.0
	for text: String in texts:
		widest = maxf(widest, font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x)
	var icon_part: float = BUTTON_ICON_PX + float(button.get_theme_constant("h_separation"))
	return ceilf(widest + icon_part + BUTTON_PAD_X + 6.0)


func apply_layout() -> void:
	if not is_instance_valid(_playfield):
		return
	var screen: Vector2 = _playfield.size
	var ins: Vector4 = UiSafeArea.insets(get_viewport())
	var left: float = ins.x + MARGIN
	var top: float = ins.y + MARGIN
	var right: float = screen.x - ins.z - MARGIN
	var bottom: float = screen.y - ins.w - MARGIN

	# Миникарта: квадрат (карта 2048x2048) в левом верхнем углу.
	_minimap.position = Vector2(left, top)
	_minimap.size = MAP_SIZE
	_map_back.position = _minimap.position
	_map_back.size = MAP_SIZE
	_frame.position = _minimap.position
	_frame.size = MAP_SIZE
	var center_x: float = _minimap.position.x + MAP_SIZE.x * 0.5
	var map_bottom: float = _minimap.position.y + MAP_SIZE.y
	_lamp.position = Vector2(center_x - LAMP_SIZE.x * 0.5, map_bottom - LAMP_OVERLAP)
	var glow_size: Vector2 = Vector2(GLOW_FULL, GLOW_FULL - GLOW_CUT)
	_glow.size = glow_size
	_glow.position = Vector2(center_x - glow_size.x * 0.5, map_bottom)

	# Плашка денег справа сверху.
	_credits_badge.size = PLATE_SIZE
	_credits_badge.position = Vector2(right - PLATE_SIZE.x, top)
	_money_icon.position = Vector2(20.0, (PLATE_SIZE.y - 26.0) * 0.5)
	_money_icon.size = Vector2(26.0, 26.0)
	_credits_text.position = Vector2(52.0, 5.0)
	_credits_text.size = Vector2(PLATE_SIZE.x - 52.0 - 20.0, PLATE_SIZE.y - 10.0)
	if _wave_plate != null:
		_wave_plate.size = WAVE_PLATE_SIZE
		_wave_plate.position = Vector2(right - WAVE_PLATE_SIZE.x, top + PLATE_SIZE.y + WAVE_PLATE_GAP)
		_wave_text.position = Vector2(8.0, 3.0)
		_wave_text.size = Vector2(WAVE_PLATE_SIZE.x - 16.0, WAVE_PLATE_SIZE.y - 6.0)
	if _spend_label != null:
		_spend_label.size = Vector2(120.0, 30.0)
		_spend_label.position = Vector2(
			_credits_badge.position.x - _spend_label.size.x - 6.0,
			_credits_badge.position.y + (PLATE_SIZE.y - _spend_label.size.y) * 0.5)

	# Ряд кнопок справа снизу: ПАУЗА, ДЕБАГ, ДЕЙСТВИЯ.
	var actions_w: float = _button_width(_actions, [_actions.text])
	var debug_w: float = _button_width(_debug, [_debug.text])
	var pause_w: float = _button_width(_pause, ["ПАУЗА", "ПРОДОЛЖИТЬ"])
	var y: float = bottom - BUTTON_HEIGHT
	var x: float = right - actions_w
	_actions.size = Vector2(actions_w, BUTTON_HEIGHT)
	_actions.position = Vector2(x, y)
	x -= BUTTON_GAP + debug_w
	_debug.size = Vector2(debug_w, BUTTON_HEIGHT)
	_debug.position = Vector2(x, y)
	x -= BUTTON_GAP + pause_w
	_pause.size = Vector2(pause_w, BUTTON_HEIGHT)
	_pause.position = Vector2(x, y)

	# Отмена стройки: крупная кнопка по центру, над рядом ПАУЗА / ДЕБАГ / ДЕЙСТВИЯ.
	if is_instance_valid(_cancel):
		var cancel_w: float = clampf(CANCEL_WIDTH, 0.0, maxf(0.0, right - left))
		_cancel.size = Vector2(cancel_w, CANCEL_HEIGHT)
		_cancel.position = Vector2(
			(left + right) * 0.5 - cancel_w * 0.5,
			y - BUTTON_GAP - CANCEL_HEIGHT)
