class_name UiScrollStyle
extends RefCounted
## Полоса прокрутки из ассетов кита (UI-1): дорожка scroll_track.png и ползунок scroll_grabber.png,
## рисуются NinePatchScaled (шаг 0.203, ширина 14 px). Один стиль для всех окон:
## ScrollContainer.get_v_scroll_bar() и RichTextLabel.get_v_scroll_bar().

const TRACK_PATH: String = "res://assets/ui/kit/ui_kit/scroll_track.png"
const GRABBER_PATH: String = "res://assets/ui/kit/ui_kit/scroll_grabber.png"
const BAR_WIDTH: float = 14.0
const DRAW_SCALE: float = 0.203

static var _h_track: Texture2D
static var _h_grabber: Texture2D


static func apply(bar: ScrollBar) -> void:
	if bar == null:
		return
	bar.custom_minimum_size = Vector2(BAR_WIDTH, 0.0)
	var track_texture: Texture2D = load(TRACK_PATH) as Texture2D
	var grabber_texture: Texture2D = load(GRABBER_PATH) as Texture2D
	if track_texture == null or grabber_texture == null:
		return
	var track: NinePatchScaled = NinePatchScaled.new()
	track.texture = track_texture
	track.slice = Vector4i(20, 48, 20, 48)
	track.draw_scale = DRAW_SCALE
	var grabber: NinePatchScaled = NinePatchScaled.new()
	grabber.texture = grabber_texture
	grabber.slice = Vector4i(30, 34, 30, 34)
	grabber.draw_scale = DRAW_SCALE
	bar.add_theme_stylebox_override("scroll", track)
	bar.add_theme_stylebox_override("scroll_focus", track)
	bar.add_theme_stylebox_override("grabber", grabber)
	bar.add_theme_stylebox_override("grabber_highlight", grabber)
	bar.add_theme_stylebox_override("grabber_pressed", grabber)


## Горизонтальная полоса: те же ассеты кита, повёрнутые на 90 градусов (торцы слева/справа).
static func apply_h(bar: ScrollBar) -> void:
	if bar == null:
		return
	bar.custom_minimum_size = Vector2(0.0, BAR_WIDTH)
	if _h_track == null:
		_h_track = _rotated_90(TRACK_PATH)
	if _h_grabber == null:
		_h_grabber = _rotated_90(GRABBER_PATH)
	if _h_track == null or _h_grabber == null:
		return
	var track: NinePatchScaled = NinePatchScaled.new()
	track.texture = _h_track
	track.slice = Vector4i(48, 20, 48, 20)
	track.draw_scale = DRAW_SCALE
	var grabber: NinePatchScaled = NinePatchScaled.new()
	grabber.texture = _h_grabber
	grabber.slice = Vector4i(34, 30, 34, 30)
	grabber.draw_scale = DRAW_SCALE
	bar.add_theme_stylebox_override("scroll", track)
	bar.add_theme_stylebox_override("scroll_focus", track)
	bar.add_theme_stylebox_override("grabber", grabber)
	bar.add_theme_stylebox_override("grabber_highlight", grabber)
	bar.add_theme_stylebox_override("grabber_pressed", grabber)


static func _rotated_90(path: String) -> Texture2D:
	var tex: Texture2D = load(path) as Texture2D
	if tex == null:
		return null
	var img: Image = tex.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	img.rotate_90(ClockDirection.CLOCKWISE)
	return ImageTexture.create_from_image(img)
