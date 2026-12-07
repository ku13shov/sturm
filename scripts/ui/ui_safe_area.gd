class_name UiSafeArea
extends RefCounted
## Безопасная зона экрана (вырез камеры, жестовая панель) в единицах вьюпорта игры.
## На десктопе и в редакторе вся зона безопасна, отступы нулевые.


## Отступы (слева, сверху, справа, снизу) в единицах вьюпорта (432x768 и растяжение expand).
static func insets(viewport: Viewport) -> Vector4:
	var window_size: Vector2 = Vector2(DisplayServer.window_get_size())
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return Vector4.ZERO
	var safe: Rect2 = Rect2(DisplayServer.get_display_safe_area())
	if safe.size.x <= 0.0 or safe.size.y <= 0.0:
		return Vector4.ZERO
	var view_size: Vector2 = viewport.get_visible_rect().size
	var k: Vector2 = Vector2(view_size.x / window_size.x, view_size.y / window_size.y)
	var left: float = maxf(safe.position.x, 0.0) * k.x
	var top: float = maxf(safe.position.y, 0.0) * k.y
	var right: float = maxf(window_size.x - safe.end.x, 0.0) * k.x
	var bottom: float = maxf(window_size.y - safe.end.y, 0.0) * k.y
	# Страховка от странных значений на нестандартных экранах: больше 15% экрана не отступаем.
	return Vector4(minf(left, view_size.x * 0.15), minf(top, view_size.y * 0.15), minf(right, view_size.x * 0.15), minf(bottom, view_size.y * 0.15))
