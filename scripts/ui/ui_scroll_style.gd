class_name UiScrollStyle
extends RefCounted
## Полоса прокрутки из ассетов кита (UI-1): дорожка scroll_track.png и ползунок scroll_grabber.png,
## рисуются NinePatchScaled (шаг 0.203, ширина 14 px). Один стиль для всех окон:
## ScrollContainer.get_v_scroll_bar() и RichTextLabel.get_v_scroll_bar().

const TRACK_PATH: String = "res://assets/ui/kit/ui_kit/scroll_track.png"
const GRABBER_PATH: String = "res://assets/ui/kit/ui_kit/scroll_grabber.png"
const BAR_WIDTH: float = 14.0
const DRAW_SCALE: float = 0.203


static func apply(bar: VScrollBar) -> void:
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
