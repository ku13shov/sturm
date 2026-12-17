class_name ShieldDome
extends Node2D
## Арт щита здания (docs/prompts/020.md): аддитивный купол из 3 стадий по заряду,
## бегущая волна, вспышка попадания, соты при монтаже и срыве щита.
## Механика щита остаётся в BuildingShield.

const TEX_SIZE: float = 1254.0
const TEX_CENTER: Vector2 = Vector2(627.0, 775.0)
## Центр спрайта текстуры (627, 627) выше центра нижнего эллипса (627, 775) на 148 px.
const TEX_VERTICAL_SHIFT: float = 148.0
const BASE_RX: float = 475.0
const BASE_RY: float = 237.5
const BASE_WIDTH: float = 950.0

const SHIELD_SHADER: Shader = preload("res://shaders/shield_dome.gdshader")
const STAGE_TEXTURES: Array = [
	preload("res://assets/shield/shield_dome.webp"),
	preload("res://assets/shield/shield_dome_60.webp"),
	preload("res://assets/shield/shield_dome_25.webp"),
]

const STAGE_FULL: int = 0
const STAGE_60: int = 1
const STAGE_25: int = 2
const RATIO_FULL: float = 0.6
const RATIO_LOW: float = 0.25
const STAGE_TRANSITION_TIME: float = 0.25

const BRIGHTNESS_BASE: float = 0.8
const BRIGHTNESS_MIN: float = 0.35
const BRIGHTNESS_CHARGE: float = 0.65
const PULSE_AMPLITUDE: float = 0.17
const PULSE_RATE: float = 2.4
const PULSE_RATE_LOW: float = 9.0
const UNPOWERED_BRIGHTNESS: float = 0.25
const UNPOWERED_FLICKER_PERIOD: float = 2.3
const UNPOWERED_FLICKER_TIME: float = 0.09
const UNPOWERED_FLICKER_LEVEL: float = 0.35

const RING_COLOR: Color = Color(0.1137, 0.549, 1.0)
const RING_WIDTH: float = 0.75
const RING_ALPHA_K: float = 0.61

const WAVE_PERIOD: float = 3.5
const WAVE_HALF_WIDTH: float = 130.0
const WAVE_ALPHA: float = 0.38

const FLASH_TIME: float = 0.5
const FLASH_ALPHA: float = 0.8
const FLASH_RADIUS_START: float = 80.0
const FLASH_RADIUS_END: float = 460.0

const HEX_RADIUS: float = 113.0
const HEX_Y_SCALE: float = 0.77
const HEX_ORIGIN: Vector2 = Vector2(627.0, 606.0)
const HEX_STEP_X: float = 170.0
const HEX_STEP_Y: float = 152.0
const HEX_OUTLINE_COLOR: Color = Color(0.5608, 0.8314, 1.0)
const BREAK_TIME: float = 1.0
const BREAK_ALPHA: float = 0.8

const FIT_GROUPS: Array[String] = ["large", "tower", "laser", "base"]
const FIT_DEFAULT_WIDTH: float = 1.08
const FIT_DEFAULT_HEIGHT: float = 1.0
const FIT_DEFAULT_Y: float = 0.0
## Подобрано пользователем в игре: 2x2 (энергостанция, исследования), солдаты, лазер, база.
const FIT_DEFAULTS: Dictionary = {
	"large": {"width": 1.12, "height": 1.47, "y": 2.0},
	"tower": {"width": 1.12, "height": 1.32, "y": 9.0},
	"laser": {"width": 1.08, "height": 1.97, "y": -7.0},
	"base": {"width": 1.35, "height": 2.23, "y": 12.0},
}

static var fit_config: Dictionary = {}
static var _hex_cells: Array[Dictionary] = []

class BackRing extends Node2D:
	var dome: ShieldDome

	func _draw() -> void:
		if dome != null:
			dome._draw_back_ring(self)


class HexLayer extends Node2D:
	var dome: ShieldDome

	func _draw() -> void:
		if dome != null:
			dome._draw_hex_layer(self)


var shield: BuildingShield
var powered: bool = false
var fit_group: String = "tower"
var building_width: float = 96.0
var base_position: Vector2 = Vector2.ZERO
var ellipse_width: float = 0.0

var _scale_x: float = 1.0
var _height_scale: float = 1.0
var _sprite: Sprite2D
var _ring: BackRing
var _hex_layer: HexLayer
var _material: ShaderMaterial
var _time: float = 0.0
var _was_installed: bool = false
var _stage: int = -1
var _tex_a: Texture2D
var _tex_b: Texture2D
var _stage_mix: float = 1.0
var _flash_progress: float = -1.0
var _flash_center: Vector2 = Vector2(627.0, 640.0)
var _prev_hit_flash: float = 0.0
var _break_active: bool = false
var _break_t: float = 0.0
var _break_texture: Texture2D
var _flicker_phase: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

## Наборы размеров (ширина, высота, смещение по Y) для 2x2, башен и базы.
static func get_fit(group: String) -> Dictionary:
	if fit_config.is_empty():
		for g: String in FIT_GROUPS:
			fit_config[g] = (FIT_DEFAULTS[g] as Dictionary).duplicate()
	if not fit_config.has(group):
		return {"width": FIT_DEFAULT_WIDTH, "height": FIT_DEFAULT_HEIGHT, "y": FIT_DEFAULT_Y}
	return fit_config[group] as Dictionary

static func set_fit_value(group: String, key: String, value: float) -> void:
	get_fit(group)
	if fit_config.has(group):
		(fit_config[group] as Dictionary)[key] = value

static func reset_fit() -> void:
	fit_config = {}

static func stage_for_ratio(ratio: float) -> int:
	if ratio <= RATIO_LOW:
		return STAGE_25
	if ratio <= RATIO_FULL:
		return STAGE_60
	return STAGE_FULL

static func compute_brightness(ratio: float, t: float) -> float:
	var clamped: float = clampf(ratio, 0.0, 1.0)
	var rate: float = PULSE_RATE_LOW if clamped <= RATIO_LOW else PULSE_RATE
	return BRIGHTNESS_BASE * (BRIGHTNESS_MIN + BRIGHTNESS_CHARGE * clamped) * (1.0 + PULSE_AMPLITUDE * sin(rate * t))

static func hex_vertices(center: Vector2) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for k: int in range(6):
		var angle: float = deg_to_rad(60.0 * float(k))
		points.append(center + Vector2(cos(angle), sin(angle) * HEX_Y_SCALE) * HEX_RADIUS)
	return points

static func get_hex_cells() -> Array[Dictionary]:
	if _hex_cells.is_empty():
		_build_hex_cells()
	return _hex_cells

static func _build_hex_cells() -> void:
	_hex_cells.clear()
	var image: Image = null
	var texture: Texture2D = STAGE_TEXTURES[STAGE_FULL] as Texture2D
	if texture != null:
		image = texture.get_image()
	if image != null and image.is_compressed():
		image.decompress()
	if image != null and (image.is_empty() or image.is_compressed()):
		image = null
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 20261217
	for i: int in range(-3, 4):
		for j: int in range(-3, 4):
			var offset_y: float = 76.0 if absi(i) % 2 == 1 else 0.0
			var center: Vector2 = Vector2(HEX_ORIGIN.x + float(i) * HEX_STEP_X, HEX_ORIGIN.y + float(j) * HEX_STEP_Y + offset_y)
			var verts: PackedVector2Array = hex_vertices(center)
			if not _cell_covers_dome(center, verts, image):
				continue
			var r: float = rng.randf()
			var order: float = (930.0 - center.y) / 630.0 * 0.85 + r * 0.15
			_hex_cells.append({"center": center, "vertices": verts, "r": r, "order": order})

static func _cell_covers_dome(center: Vector2, verts: PackedVector2Array, image: Image) -> bool:
	var samples: Array[Vector2] = [center]
	for v: Vector2 in verts:
		samples.append(center + (v - center) * 0.9)
		samples.append(center + (v - center) * 0.5)
	if image == null:
		for p: Vector2 in samples:
			if _inside_dome_shape(p):
				return true
		return false
	for p: Vector2 in samples:
		var x: int = clampi(int(round(p.x)), 0, image.get_width() - 1)
		var y: int = clampi(int(round(p.y)), 0, image.get_height() - 1)
		var color: Color = image.get_pixel(x, y)
		if maxf(maxf(color.r, color.g), color.b) > 0.02:
			return true
	return false

static func _inside_dome_shape(p: Vector2) -> bool:
	if p.y > 1012.0:
		return false
	var dx: float = (p.x - 627.0) / 475.0
	var dy: float = (p.y - 680.0) / 380.0
	return dx * dx + dy * dy <= 1.0

func setup(center_px: Vector2, width_px: float, shield_ref: BuildingShield, group: String = "tower") -> void:
	shield = shield_ref
	building_width = maxf(width_px, 1.0)
	fit_group = group
	base_position = center_px
	_rng.seed = int(absf(center_px.x * 131.0 + center_px.y * 71.0 + building_width * 17.0)) + 17
	_flicker_phase = _rng.randf_range(0.0, UNPOWERED_FLICKER_PERIOD)
	z_as_relative = true
	_build_nodes()
	refresh_fit()

func _build_nodes() -> void:
	_material = ShaderMaterial.new()
	_material.shader = SHIELD_SHADER
	_sprite = Sprite2D.new()
	_sprite.name = "DomeSprite"
	_sprite.centered = true
	_sprite.texture = STAGE_TEXTURES[STAGE_FULL] as Texture2D
	_sprite.material = _material
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_sprite.z_index = 0
	_sprite.visible = false
	add_child(_sprite)

	_ring = BackRing.new()
	_ring.name = "BackRing"
	_ring.dome = self
	_ring.z_index = -4
	var ring_material: CanvasItemMaterial = CanvasItemMaterial.new()
	ring_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_ring.material = ring_material
	_ring.visible = false
	add_child(_ring)

	_hex_layer = HexLayer.new()
	_hex_layer.name = "HexLayer"
	_hex_layer.dome = self
	_hex_layer.z_index = 0
	var hex_material: CanvasItemMaterial = CanvasItemMaterial.new()
	hex_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_hex_layer.material = hex_material
	_hex_layer.visible = false
	add_child(_hex_layer)

func refresh_fit() -> void:
	var cfg: Dictionary = ShieldDome.get_fit(fit_group)
	var width_k: float = maxf(float(cfg.get("width", FIT_DEFAULT_WIDTH)), 0.05)
	_height_scale = maxf(float(cfg.get("height", FIT_DEFAULT_HEIGHT)), 0.1)
	ellipse_width = building_width * width_k
	_scale_x = ellipse_width / BASE_WIDTH
	position = base_position + Vector2(0.0, float(cfg.get("y", FIT_DEFAULT_Y)))
	if _sprite != null:
		var sy: float = _scale_x * maxf(_height_scale, 1.0)
		_sprite.scale = Vector2(_scale_x, sy)
		_sprite.position = Vector2(0.0, -TEX_VERTICAL_SHIFT * sy)
	if _material != null:
		_material.set_shader_parameter("scale_x", _scale_x)
		_material.set_shader_parameter("scale_y", _scale_x * maxf(_height_scale, 1.0))
		_material.set_shader_parameter("height_scale", _height_scale)

func _process(delta: float) -> void:
	_time += delta
	var installed: bool = shield != null and shield.is_installed()
	var mounting: bool = shield != null and shield.is_mounting()

	var hit_flash: float = shield.hit_flash if shield != null else 0.0
	if hit_flash > _prev_hit_flash + 0.0001:
		_flash_progress = 0.0
		_flash_center = _pick_flash_center()
	_prev_hit_flash = hit_flash
	if _flash_progress >= 0.0:
		_flash_progress += delta / FLASH_TIME
		if _flash_progress >= 1.0:
			_flash_progress = -1.0

	if _was_installed and not installed and not mounting:
		_start_break()
	_was_installed = installed

	if installed:
		_break_active = false
		_update_stage()
	elif not mounting and not _break_active:
		_stage = -1

	if mounting:
		_break_active = false
	if _break_active:
		_break_t += delta
		if _break_t >= BREAK_TIME:
			_break_active = false
			_break_t = 0.0

	_stage_mix = minf(1.0, _stage_mix + delta / STAGE_TRANSITION_TIME)

	_sprite.visible = installed
	_ring.visible = installed
	_hex_layer.visible = mounting or _break_active

	if installed:
		var ratio: float = clampf(shield.points / maxf(shield.capacity, 1.0), 0.0, 1.0)
		var brightness: float = ShieldDome.compute_brightness(ratio, _time)
		if not powered:
			brightness *= UNPOWERED_BRIGHTNESS * _unpowered_flicker()
		_material.set_shader_parameter("tex_a", _tex_a)
		_material.set_shader_parameter("tex_b", _tex_b)
		_material.set_shader_parameter("stage_mix", _stage_mix)
		_material.set_shader_parameter("brightness", brightness)
		_material.set_shader_parameter("wave_enabled", 1.0 if powered else 0.0)
		_material.set_shader_parameter("time_s", _time)
		_material.set_shader_parameter("flash_progress", _flash_progress)
		_material.set_shader_parameter("flash_center", _flash_center)
		_material.set_shader_parameter("flash_alpha", FLASH_ALPHA)
		_ring.queue_redraw()
	if mounting or _break_active:
		_hex_layer.queue_redraw()

func _update_stage() -> void:
	var ratio: float = clampf(shield.points / maxf(shield.capacity, 1.0), 0.0, 1.0)
	var new_stage: int = ShieldDome.stage_for_ratio(ratio)
	if _stage == -1:
		_stage = new_stage
		_tex_a = STAGE_TEXTURES[new_stage] as Texture2D
		_tex_b = _tex_a
		_stage_mix = 1.0
	elif new_stage != _stage:
		_tex_a = _tex_b if _tex_b != null else STAGE_TEXTURES[_stage] as Texture2D
		_tex_b = STAGE_TEXTURES[new_stage] as Texture2D
		_stage = new_stage
		_stage_mix = 0.0

func _start_break() -> void:
	_break_active = true
	_break_t = 0.0
	var stage_index: int = _stage if _stage >= 0 else STAGE_FULL
	_break_texture = STAGE_TEXTURES[stage_index] as Texture2D

func _unpowered_flicker() -> float:
	if fmod(_time + _flicker_phase, UNPOWERED_FLICKER_PERIOD) < UNPOWERED_FLICKER_TIME:
		return UNPOWERED_FLICKER_LEVEL
	return 1.0

func _pick_flash_center() -> Vector2:
	return Vector2(_rng.randf_range(320.0, 934.0), _rng.randf_range(420.0, 760.0))

func _tex_to_local(p: Vector2) -> Vector2:
	var x: float = (p.x - TEX_CENTER.x) * _scale_x
	var y: float
	if p.y < TEX_CENTER.y:
		y = (p.y - TEX_CENTER.y) * _scale_x * _height_scale
	else:
		y = (p.y - TEX_CENTER.y) * _scale_x
	return Vector2(x, y)

func _current_brightness() -> float:
	if shield == null or not shield.is_installed():
		return 0.0
	var ratio: float = clampf(shield.points / maxf(shield.capacity, 1.0), 0.0, 1.0)
	var brightness: float = ShieldDome.compute_brightness(ratio, _time)
	if not powered:
		brightness *= UNPOWERED_BRIGHTNESS * _unpowered_flicker()
	return brightness

func _draw_back_ring(canvas: CanvasItem) -> void:
	var brightness: float = _current_brightness()
	if brightness <= 0.0:
		return
	var rx: float = BASE_RX * _scale_x
	var ry: float = BASE_RY * _scale_x
	var points: PackedVector2Array = PackedVector2Array()
	var steps: int = 32
	for k: int in range(steps + 1):
		var angle: float = PI + PI * float(k) / float(steps)
		points.append(Vector2(cos(angle) * rx, sin(angle) * ry))
	var alpha: float = clampf(brightness * RING_ALPHA_K, 0.0, 1.0)
	canvas.draw_polyline(points, Color(RING_COLOR.r, RING_COLOR.g, RING_COLOR.b, alpha * 0.10), 6.0, true)
	canvas.draw_polyline(points, Color(RING_COLOR.r, RING_COLOR.g, RING_COLOR.b, alpha * 0.22), 3.0, true)
	canvas.draw_polyline(points, Color(RING_COLOR.r, RING_COLOR.g, RING_COLOR.b, alpha), RING_WIDTH, true)

func _draw_hex_layer(canvas: CanvasItem) -> void:
	if shield == null:
		return
	if shield.is_mounting():
		_draw_mount_hexes(canvas)
	elif _break_active:
		_draw_break_hexes(canvas)

func _draw_mount_hexes(canvas: CanvasItem) -> void:
	var progress: float = shield.mount_progress()
	var cells: Array[Dictionary] = ShieldDome.get_hex_cells()
	var texture: Texture2D = STAGE_TEXTURES[STAGE_FULL] as Texture2D
	var tex_size: Vector2 = texture.get_size() if texture != null else Vector2.ONE
	for cell: Dictionary in cells:
		var order: float = float(cell["order"])
		if progress < order:
			continue
		var age: float = progress - order
		var alpha: float = clampf(age / 0.08, 0.0, 1.0)
		if alpha <= 0.0:
			continue
		var verts: PackedVector2Array = cell["vertices"] as PackedVector2Array
		var points: PackedVector2Array = PackedVector2Array()
		var uvs: PackedVector2Array = PackedVector2Array()
		for v: Vector2 in verts:
			points.append(_tex_to_local(v))
			uvs.append(v / tex_size)
		var colors: PackedColorArray = PackedColorArray()
		for _i: int in range(points.size()):
			colors.append(Color(1.0, 1.0, 1.0, alpha))
		canvas.draw_polygon(points, colors, uvs, texture)
		if age < 0.09:
			var outline: PackedVector2Array = PackedVector2Array(points)
			outline.append(points[0])
			var outline_alpha: float = 1.0 - age / 0.09
			canvas.draw_polyline(outline, Color(HEX_OUTLINE_COLOR.r, HEX_OUTLINE_COLOR.g, HEX_OUTLINE_COLOR.b, outline_alpha), 1.0, true)

func _draw_break_hexes(canvas: CanvasItem) -> void:
	var n: float = clampf(_break_t / BREAK_TIME, 0.0, 1.0)
	var texture: Texture2D = _break_texture if _break_texture != null else STAGE_TEXTURES[STAGE_FULL] as Texture2D
	var tex_size: Vector2 = texture.get_size() if texture != null else Vector2.ONE
	var alpha: float = (1.0 - n) * BREAK_ALPHA
	if alpha <= 0.001:
		return
	for cell: Dictionary in ShieldDome.get_hex_cells():
		var r: float = float(cell["r"])
		var center: Vector2 = cell["center"] as Vector2
		var cx: float = center.x + (center.x - 627.0) * 0.7 * n
		var cy: float = center.y + (center.y - 720.0) * 0.6 * n + n * n * (260.0 + 200.0 * r)
		var cell_scale: float = 1.0 - 0.45 * n
		var cell_rotation: float = (r - 0.5) * 5.0 * n
		var verts: PackedVector2Array = cell["vertices"] as PackedVector2Array
		var points: PackedVector2Array = PackedVector2Array()
		var uvs: PackedVector2Array = PackedVector2Array()
		for v: Vector2 in verts:
			var rel: Vector2 = ((v - center) * cell_scale).rotated(cell_rotation)
			points.append(_tex_to_local(Vector2(cx, cy) + rel))
			uvs.append(v / tex_size)
		var colors: PackedColorArray = PackedColorArray()
		for _i: int in range(points.size()):
			colors.append(Color(1.0, 1.0, 1.0, alpha))
		canvas.draw_polygon(points, colors, uvs, texture)
		var outline: PackedVector2Array = PackedVector2Array(points)
		outline.append(points[0])
		canvas.draw_polyline(outline, Color(HEX_OUTLINE_COLOR.r, HEX_OUTLINE_COLOR.g, HEX_OUTLINE_COLOR.b, alpha), 1.0, true)
