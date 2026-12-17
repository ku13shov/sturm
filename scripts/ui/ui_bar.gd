class_name UiBar
extends Control
## Полоска из кита (UI-1): рамка bar_frame.png с оранжевой каймой и заливка из ассетов.
## Kind.HP: градиентная заливка bar_fill_hp.png (зелёный слева, к красному справа): чем меньше здоровья,
## тем дальше по градиенту виден край, поэтому при полном ОЖ полоса зелёная, при малом красная.
## Kind.PROGRESS: оранжевая заливка bar_fill_orange.png, обрезается по доле.
## Kind.SHIELD: синяя заливка bar_fill_shield.png (перекрашенная копия оранжевой), для щита здания.
## Рамка рисуется NinePatchScaled в полном разрешении (чёткая на телефоне), толщина рамки зависит от высоты полоски.

enum Kind { HP, PROGRESS, SHIELD }

const TEX_FRAME: Texture2D = preload("res://assets/ui/kit/ui_kit/bar_frame.png")
## Текстуры заливки вырезаны из bar_fill_gradient_src.png и bar_orange_src.png (внутренняя часть без рамки).
var _tex_fill_hp: Texture2D = load("res://assets/ui/kit/ui_kit/bar_fill_hp.png") as Texture2D
var _tex_fill_orange: Texture2D = load("res://assets/ui/kit/ui_kit/bar_fill_orange.png") as Texture2D
var _tex_fill_shield: Texture2D = load("res://assets/ui/kit/ui_kit/bar_fill_shield.png") as Texture2D
const FRAME_SOURCE_HEIGHT: float = 68.0
const FRAME_SLICE: int = 14
## Во сколько раз внутренняя заливка отступает от внутреннего края рамки (в пикселях экрана).
const FILL_GAP: float = 0.5

@export var kind: Kind = Kind.HP:
	set(value):
		kind = value
		queue_redraw()
## Доля заполнения 0..1.
@export_range(0.0, 1.0, 0.001) var ratio: float = 1.0:
	set(value):
		var clamped: float = clampf(value, 0.0, 1.0)
		if is_equal_approx(clamped, ratio):
			return
		ratio = clamped
		queue_redraw()

var _frame_style: NinePatchScaled = NinePatchScaled.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame_style.texture = TEX_FRAME
	_frame_style.slice = Vector4i(FRAME_SLICE, FRAME_SLICE, FRAME_SLICE, FRAME_SLICE)
	custom_minimum_size = Vector2(0.0, 18.0)
	resized.connect(queue_redraw)


func _draw() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	var scale_factor: float = size.y / FRAME_SOURCE_HEIGHT
	_frame_style.draw_scale = scale_factor
	_frame_style.draw(get_canvas_item(), Rect2(Vector2.ZERO, size))
	var inset: float = FRAME_SLICE * scale_factor + FILL_GAP
	var inner: Rect2 = Rect2(Vector2(inset, inset), size - Vector2(inset, inset) * 2.0)
	if inner.size.x <= 1.0 or inner.size.y <= 1.0 or ratio <= 0.0:
		return
	var width: float = maxf(inner.size.x * ratio, minf(3.0, inner.size.x))
	var dest: Rect2 = Rect2(inner.position, Vector2(width, inner.size.y))
	if kind == Kind.HP:
		if _tex_fill_hp == null:
			return
		var tex_size: Vector2 = _tex_fill_hp.get_size()
		var window: float = clampf(1.0 - ratio, 0.06, 1.0)
		draw_texture_rect_region(_tex_fill_hp, dest, Rect2(Vector2.ZERO, Vector2(tex_size.x * window, tex_size.y)))
	elif kind == Kind.SHIELD:
		if _tex_fill_shield == null:
			return
		var shield_size: Vector2 = _tex_fill_shield.get_size()
		draw_texture_rect_region(_tex_fill_shield, dest, Rect2(Vector2.ZERO, Vector2(shield_size.x * ratio, shield_size.y)))
	else:
		if _tex_fill_orange == null:
			return
		var tex_size: Vector2 = _tex_fill_orange.get_size()
		draw_texture_rect_region(_tex_fill_orange, dest, Rect2(Vector2.ZERO, Vector2(tex_size.x * ratio, tex_size.y)))
