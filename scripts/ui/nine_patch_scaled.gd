@tool
class_name NinePatchScaled
extends StyleBox
## 9-patch рамка в полном разрешении, нарисованная в уменьшенном масштабе.
## Как border-image в превью: нарезка 40 px исходника, ширина рамки на экране 40 * draw_scale.
## Обычный StyleBoxTexture так не умеет (поля одни и для исходника, и для экрана), а уменьшать PNG заранее нельзя: на телефоне рамка станет мягкой.

@export var texture: Texture2D:
	set(value):
		texture = value
		emit_changed()
## Нарезка в пикселях исходника: слева, сверху, справа, снизу.
@export var slice: Vector4i = Vector4i(40, 40, 40, 40):
	set(value):
		slice = value
		emit_changed()
## Во сколько раз рамка на экране меньше исходника (0.55 для кнопок и карточек, 0.43 для малых кнопок).
@export_range(0.05, 2.0, 0.01) var draw_scale: float = 0.55:
	set(value):
		draw_scale = value
		emit_changed()
@export var draw_center: bool = true:
	set(value):
		draw_center = value
		emit_changed()
@export var tint: Color = Color.WHITE:
	set(value):
		tint = value
		emit_changed()


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	if texture == null or draw_scale <= 0.0:
		return
	var s: float = draw_scale
	# Рисуем в «исходных» координатах и масштабируем весь холст: поля нарезки остаются в пикселях текстуры.
	RenderingServer.canvas_item_add_set_transform(to_canvas_item, Transform2D(0.0, Vector2(s, s), 0.0, Vector2.ZERO))
	var dest: Rect2 = Rect2(rect.position / s, rect.size / s)
	var source: Rect2 = Rect2(Vector2.ZERO, texture.get_size())
	RenderingServer.canvas_item_add_nine_patch(
		to_canvas_item,
		dest,
		source,
		texture.get_rid(),
		Vector2(slice.x, slice.y),
		Vector2(slice.z, slice.w),
		RenderingServer.NINE_PATCH_STRETCH,
		RenderingServer.NINE_PATCH_STRETCH,
		draw_center,
		tint
	)
	RenderingServer.canvas_item_add_set_transform(to_canvas_item, Transform2D.IDENTITY)


## Минимальный размер задают только поля содержимого (content_margin_*): Button прибавляет его к размеру текста,
## поэтому размер рамки сюда добавлять нельзя (кнопки раздувались до 79 px).
func _get_minimum_size() -> Vector2:
	return Vector2.ZERO
