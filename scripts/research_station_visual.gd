class_name ResearchStationVisual
extends Node2D
## Станция исследования (3 уровня, footprint 2x2): три кадра корпуса по HP (кроссфейд уровней и урона),
## голубые лампы и окна бочек (маски из кадра), свечение камеры, развёртка на экранах, красные светодиоды
## и лампа люка, пар/дым/огонь/искры по research_fx.json. Гибель: рваные осколки из кадра 25%, которые
## готовятся один раз при загрузке уровня, падают и остаются обломками; взрыв без кольца.
## Все координаты и радиусы в пикселях ТЕКСТУРЫ 638x595 (research_fx.json уже пересчитан).

signal destroyed

enum State { ALIVE, SHORT, COLLAPSE, DEAD }

const ART_DIR := "res://assets/sprites/buildings/research/"
const CONFIG_PATH := "res://assets/sprites/buildings/research/research_fx.json"
const LEVELS := 3
## Центр ромба основания в текстуре: строка максимальной ширины силуэта основания (638x595).
const FOOT_TEX := Vector2(318.5, 436.5)
## Гравитация осколков в px текстуры (2200 исходного кадра * 0.55).
const GRAVITY_TEX := 1210.0
const SHARD_SEEDS := 40
const SOFT_SIZE := 128.0
const REPAIR_COLOR := Color("#3dff8f")

@export_dir var art_dir := ART_DIR
@export var game_width_px := 144.0
@export var offset_game_px := Vector2.ZERO
@export var short_time := 0.9
## 0 = обломки остаются до конца сцены.
@export var debris_seconds := 8.0
@export_range(0, 60) var fragments_left := 12
@export var dust_count := 60
@export_range(0.0, 1.0) var health_ratio := 1.0: set = set_health_ratio

static var _config: Dictionary = {}
static var _cache_key := ""
static var _cache_info: Dictionary = {}
static var _soft: GradientTexture2D
static var _puff: GradientTexture2D
static var _square: ImageTexture

var available := false
var free_when_done := false

var _state := State.ALIVE
var _stage := 0
var _fx_stage := 0
var _level := 0
var _t := 0.0
var _pt := 0.0
var _flash := 0.0
var _shake := 0.0
var _prev_a := 0.0
var _repair_t := 0.0
var _repair_k := 0.0
var _short_mult := 1.0
var _death_glow := 0.0
var _k := 1.0
var _xfade_dur := 0.33
var _thr_damaged := 0.6
var _thr_critical := 0.25

var _frames: Array[Texture2D] = []
var _lamp_masks: Array[Texture2D] = []
var _tank_masks: Array[Texture2D] = []
var _shards_src: Array[Dictionary] = []
var _emitters: Array[Dictionary] = []
var _tex_size := Vector2(638.0, 595.0)
var _mask_size := Vector2(319.0, 297.0)
var _params: Dictionary = {}
var _anchors: Dictionary = {}

var _add_mat: CanvasItemMaterial
var _flash_mat: ShaderMaterial
var _flash_mat_on: bool = false
var _flash_param: float = -1.0
var _art: Node2D
var _frame: Node2D
var _body: Sprite2D
var _prev: Sprite2D
var _lamp: Sprite2D
var _tank: Sprite2D
var _shard_layer: Node2D
var _fx: Node2D
var _lights: Node2D
var _dust: CPUParticles2D
var _shards: Array[Dictionary] = []


static func assets_available(level: int, dir: String = ART_DIR) -> bool:
	for state_name: String in ["100", "60", "25"]:
		if not ResourceLoader.exists("%sresearch_l%d_%s.webp" % [dir, level, state_name]):
			return false
	return true


static func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


static func _config_data() -> Dictionary:
	if _config.is_empty():
		_config = _read_json(CONFIG_PATH)
	return _config


static func _v2(a: Variant, fallback := Vector2.ZERO) -> Vector2:
	if a is Array and (a as Array).size() >= 2:
		return Vector2(float((a as Array)[0]), float((a as Array)[1]))
	return fallback


func _ready() -> void:
	_add_mat = CanvasItemMaterial.new()
	_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_flash_mat = ShaderMaterial.new()
	_flash_mat.shader = load("res://shaders/bunker_hit_flash.gdshader") as Shader
	_art = Node2D.new()
	_art.name = "Art"
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_art)
	_frame = Node2D.new()
	_frame.name = "Frame"
	_art.add_child(_frame)
	_body = _make_layer()
	_prev = _make_layer()
	_prev.visible = false
	_lamp = _make_mask_layer()
	_tank = _make_mask_layer()
	_shard_layer = Node2D.new()
	_shard_layer.name = "Shards"
	_frame.add_child(_shard_layer)
	_fx = Node2D.new()
	_fx.name = "Fx"
	_frame.add_child(_fx)
	_lights = Node2D.new()
	_lights.name = "Lights"
	_lights.material = _add_mat
	_lights.draw.connect(_draw_lights)
	_frame.add_child(_lights)
	_dust = _make_dust()
	var want: int = _level if _level > 0 else 1
	_level = 0
	set_level(want)


func _make_layer() -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	_frame.add_child(s)
	return s


func _make_mask_layer() -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	s.material = _add_mat
	_frame.add_child(s)
	return s


# ---------------- публичный API (как у энергостанции) ----------------

## level 1..3 (upgrade_level + 1). Перестраивает слои эффектов и кроссфейдит корпус.
func set_level(level: int) -> void:
	level = clampi(level, 1, LEVELS)
	if not is_node_ready():
		_level = level
		return
	if level == _level and available:
		return
	var old_tex: Texture2D = null
	if available:
		old_tex = _body.texture
	var info: Dictionary = _load_level(level, art_dir)
	if info.is_empty():
		push_warning("ResearchStationVisual: нет ассетов уровня %d в %s" % [level, art_dir])
		available = false
		return
	_level = level
	_apply_level(info, old_tex)


func set_health_ratio(v: float) -> void:
	health_ratio = clampf(v, 0.0, 1.0)
	if is_node_ready() and available:
		_apply_stage()


func set_health(current_health: float, maximum_health: float) -> void:
	if maximum_health > 0.0:
		health_ratio = current_health / maximum_health


func on_hit() -> void:
	if _state != State.ALIVE:
		return
	_flash = 1.0
	_shake = 2.5 * _k


func on_repair() -> void:
	if _state == State.ALIVE:
		_repair_t = 0.5


## Высота здания над центром основания в игровых px (для ключа ремонта и т.п.).
func top_offset_px() -> float:
	if not available:
		return 64.0
	return (FOOT_TEX.y - 2.0) * _art.scale.y


func destroy() -> void:
	if _state != State.ALIVE:
		return
	_state = State.SHORT
	_pt = 0.0
	_force_stage(2)
	_refresh_particles()


## Переносит визуал в new_parent (здание можно сразу удалять) и запускает разрушение.
func detach_and_destroy(new_parent: Node) -> void:
	if not available or _state != State.ALIVE or not is_instance_valid(new_parent) or get_parent() == null:
		return
	var keep_transform: Transform2D = global_transform
	var abs_z: int = _absolute_z()
	get_parent().remove_child(self)
	new_parent.add_child(self)
	global_transform = keep_transform
	z_as_relative = true
	z_index = abs_z - _absolute_z_of(new_parent)
	free_when_done = true
	destroy()


func _absolute_z() -> int:
	return _absolute_z_of(self)


static func _absolute_z_of(node: Node) -> int:
	var z := 0
	var n: Node = node
	while n != null:
		if n is CanvasItem:
			z += (n as CanvasItem).z_index
			if not (n as CanvasItem).z_as_relative:
				break
		n = n.get_parent()
	return z


# ---------------- данные уровня ----------------

static func _load_level(level: int, dir: String) -> Dictionary:
	var key: String = "%s|%d" % [dir, level]
	if key == _cache_key and not _cache_info.is_empty():
		return _cache_info
	var cfg: Dictionary = _config_data()
	if cfg.is_empty():
		return {}
	var tex_size: Vector2 = _v2(cfg.get("sprite_size"), Vector2(638.0, 595.0))
	var frames: Array[Texture2D] = []
	var half_imgs: Array[Image] = []
	for state_name: String in ["100", "60", "25"]:
		var path: String = "%sresearch_l%d_%s.webp" % [dir, level, state_name]
		var tex: Texture2D = load(path) as Texture2D
		if tex == null:
			return {}
		frames.append(tex)
		var img: Image = tex.get_image()
		if img == null:
			img = Image.load_from_file(ProjectSettings.globalize_path(path))
		if img == null:
			return {}
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		var half_w: int = maxi(1, int(tex_size.x * 0.5))
		var half_h: int = maxi(1, int(tex_size.y * 0.5))
		img.resize(half_w, half_h, Image.INTERPOLATE_BILINEAR)
		half_imgs.append(img)
	var lamp_masks: Array[Texture2D] = []
	var tank_masks: Array[Texture2D] = []
	for i: int in half_imgs.size():
		var pair: Array = _make_masks(half_imgs[i], cfg, level)
		lamp_masks.append(pair[0] as Texture2D)
		tank_masks.append(pair[1] as Texture2D)
	var shards: Array[Dictionary] = _make_shards(half_imgs[2], tex_size)
	var info: Dictionary = {
		"frames": frames,
		"lamp_masks": lamp_masks,
		"tank_masks": tank_masks,
		"shards": shards,
		"tex_size": tex_size,
	}
	_cache_key = key
	_cache_info = info
	return info


## Маски ламп и окон бочек из кадра (половина разрешения). Лампы: голубые пиксели вне окон.
static func _make_masks(img: Image, cfg: Dictionary, level: int) -> Array:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var data: PackedByteArray = img.get_data()
	var lamp_data: PackedByteArray = data.duplicate()
	var tank_data: PackedByteArray = PackedByteArray()
	tank_data.resize(data.size())
	var rects: Array = _tank_rects_half(cfg, level, w, h)
	for y: int in h:
		for x: int in w:
			var i: int = (y * w + x) * 4
			var alpha: int = data[i + 3]
			if alpha <= 5:
				lamp_data[i + 3] = 0
				continue
			var r: int = data[i]
			var g: int = data[i + 1]
			var b: int = data[i + 2]
			var inside: bool = false
			for rect: Array in rects:
				if x >= int(rect[0]) and x < int(rect[0]) + int(rect[2]) and y >= int(rect[1]) and y < int(rect[1]) + int(rect[3]):
					inside = true
					break
			if not (r < 110 and g > 130 and b > 140) or inside:
				lamp_data[i + 3] = 0
			if inside and r < 80 and g > 70 and b > 70:
				tank_data[i] = 60
				tank_data[i + 1] = 255
				tank_data[i + 2] = 240
				tank_data[i + 3] = alpha
	var lamp_img: Image = Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, lamp_data)
	var tank_img: Image = Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, tank_data)
	return [ImageTexture.create_from_image(lamp_img), ImageTexture.create_from_image(tank_img)]


static func _tank_rects_half(cfg: Dictionary, level: int, w: int, h: int) -> Array:
	var tex_size: Vector2 = _v2(cfg.get("sprite_size"), Vector2(638.0, 595.0))
	var key: String = "1" if level == 1 else "2_3"
	var raw: Variant = (cfg.get("tank_windows", {}) as Dictionary).get(key, [])
	var result: Array = []
	if not (raw is Array):
		return result
	var sx: float = float(w) / maxf(tex_size.x, 1.0)
	var sy: float = float(h) / maxf(tex_size.y, 1.0)
	for item: Variant in raw as Array:
		if not (item is Array) or (item as Array).size() < 4:
			continue
		var rect: Array = item as Array
		var rx: int = int(floor(float(rect[0]) * sx))
		var ry: int = int(floor(float(rect[1]) * sy))
		var rw: int = maxi(1, int(ceil(float(rect[2]) * sx)))
		var rh: int = maxi(1, int(ceil(float(rect[3]) * sy)))
		result.append([rx, ry, rw, rh])
	return result


## Рваные осколки из кадра 25%: пиксели распределяются по ближайшим зернам (как в эталоне),
## затем каждый кластер вырезается в отдельную текстуру. Делается один раз при загрузке уровня.
static func _make_shards(img: Image, tex_size: Vector2) -> Array[Dictionary]:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var data: PackedByteArray = img.get_data()
	var seeds: Array[Vector2] = []
	for i: int in SHARD_SEEDS:
		seeds.append(Vector2(
			12.0 + _rng(i + 3) * float(maxi(1, w - 24)),
			10.0 + _rng(i + 57) * float(maxi(1, h - 20))
		))
	var groups: Array = []
	groups.resize(SHARD_SEEDS)
	for i: int in SHARD_SEEDS:
		groups[i] = {"pts": PackedInt32Array(), "x0": w, "y0": h, "x1": -1, "y1": -1}
	var block: int = 2
	for by: int in range(0, h, block):
		for bx: int in range(0, w, block):
			var opaque: bool = false
			for yy: int in range(by, mini(by + block, h)):
				for xx: int in range(bx, mini(bx + block, w)):
					if data[(yy * w + xx) * 4 + 3] > 30:
						opaque = true
						break
				if opaque:
					break
			if not opaque:
				continue
			var u: float = float(bx) + float(block) * 0.5 + 4.5 * sin(float(by) * 0.11)
			var v: float = float(by) + float(block) * 0.5 + 4.5 * sin(float(bx) * 0.13)
			var best: int = 0
			var best_d: float = 1e20
			for i: int in SHARD_SEEDS:
				var s: Vector2 = seeds[i]
				var dx: float = u - s.x
				var dy: float = (v - s.y) * 1.3
				var d: float = dx * dx + dy * dy
				if d < best_d:
					best_d = d
					best = i
			var group: Dictionary = groups[best]
			var pts: PackedInt32Array = group["pts"]
			for yy2: int in range(by, mini(by + block, h)):
				for xx2: int in range(bx, mini(bx + block, w)):
					if data[(yy2 * w + xx2) * 4 + 3] <= 30:
						continue
					pts.append(xx2)
					pts.append(yy2)
					group["x0"] = mini(int(group["x0"]), xx2)
					group["x1"] = maxi(int(group["x1"]), xx2)
					group["y0"] = mini(int(group["y0"]), yy2)
					group["y1"] = maxi(int(group["y1"]), yy2)
			group["pts"] = pts
	var sx: float = tex_size.x / float(maxi(w, 1))
	var sy: float = tex_size.y / float(maxi(h, 1))
	var result: Array[Dictionary] = []
	for group: Dictionary in groups:
		var pts: PackedInt32Array = group["pts"]
		var count: int = pts.size() >> 1
		if count < 24:
			continue
		var x0: int = int(group["x0"])
		var y0: int = int(group["y0"])
		var bw: int = int(group["x1"]) - x0 + 1
		var bh: int = int(group["y1"]) - y0 + 1
		if bw <= 0 or bh <= 0:
			continue
		var bytes: PackedByteArray = PackedByteArray()
		bytes.resize(bw * bh * 4)
		for i: int in range(0, pts.size(), 2):
			var px: int = pts[i]
			var py: int = pts[i + 1]
			var src: int = (py * w + px) * 4
			var dst: int = ((py - y0) * bw + (px - x0)) * 4
			bytes[dst] = data[src]
			bytes[dst + 1] = data[src + 1]
			bytes[dst + 2] = data[src + 2]
			bytes[dst + 3] = data[src + 3]
		var shard_img: Image = Image.create_from_data(bw, bh, false, Image.FORMAT_RGBA8, bytes)
		result.append({
			"tex": ImageTexture.create_from_image(shard_img),
			"pos": Vector2((float(x0) + float(bw) * 0.5) * sx, (float(y0) + float(bh) * 0.5) * sy),
			"big": count >= 420,
			"count": count,
		})
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["count"]) > int(b["count"]))
	return result


static func _rng(i: int) -> float:
	var v: float = sin(float(i) * 91.7) * 4375.5
	return v - floor(v)


# ---------------- построение уровня ----------------

func _apply_level(info: Dictionary, old_tex: Texture2D) -> void:
	available = true
	var cfg: Dictionary = _config_data()
	_params = cfg.get("params", {}) as Dictionary
	_anchors = cfg.get("anchors", {}) as Dictionary
	_tex_size = info["tex_size"] as Vector2
	_k = _tex_size.x / 384.0
	_frames.assign(info["frames"])
	_lamp_masks.assign(info["lamp_masks"])
	_tank_masks.assign(info["tank_masks"])
	_shards_src.assign(info["shards"])
	if not _lamp_masks.is_empty():
		var first: Texture2D = _lamp_masks[0]
		_mask_size = first.get_size()
	var base_w: float = float(cfg.get("base_width_px", 638.0))
	_art.scale = Vector2.ONE * (game_width_px / maxf(base_w, 1.0))
	_art.position = offset_game_px
	_frame.position = -FOOT_TEX
	_xfade_dur = float(_params.get("dmgFade", 0.33))
	_thr_damaged = 0.6
	_thr_critical = 0.25
	_stage = _stage_for(health_ratio)
	_fx_stage = _stage
	_body.texture = _frames[_stage]
	_set_mask_textures(_stage)
	if old_tex != null:
		_prev.texture = old_tex
		_prev_a = 1.0
		_prev.visible = true
		_xfade_dur = float(_params.get("levelFade", 0.6))
	else:
		_prev_a = 0.0
		_prev.visible = false
		_prev.modulate.a = 1.0
	_build_emitters()
	_refresh_particles()


func _set_mask_textures(stage: int) -> void:
	if stage < _lamp_masks.size():
		_lamp.texture = _lamp_masks[stage]
		_lamp.scale = _mask_scale()
	if stage < _tank_masks.size():
		_tank.texture = _tank_masks[stage]
		_tank.scale = _mask_scale()


func _mask_scale() -> Vector2:
	return Vector2(
		_tex_size.x / maxf(_mask_size.x, 1.0),
		_tex_size.y / maxf(_mask_size.y, 1.0)
	)


func _stage_for(ratio: float) -> int:
	if ratio <= _thr_critical:
		return 2
	if ratio <= _thr_damaged:
		return 1
	return 0


func _stage_mult() -> float:
	if _stage == 2:
		return float(_params.get("mul25", 0.45))
	if _stage == 1:
		return float(_params.get("mul60", 0.75))
	return 1.0


func _force_stage(target: int) -> void:
	target = clampi(target, 0, 2)
	if target == _stage:
		_fx_stage = target
		return
	_prev.texture = _body.texture
	_prev_a = 1.0
	_prev.visible = true
	_xfade_dur = float(_params.get("dmgFade", 0.33))
	_stage = target
	_body.texture = _frames[target]
	_set_mask_textures(target)
	_fx_stage = target


func _apply_stage() -> void:
	var s: int = _stage_for(health_ratio)
	if s == _stage:
		return
	var worse: bool = s > _stage
	_prev.texture = _body.texture
	_prev_a = 1.0
	_prev.visible = true
	_xfade_dur = float(_params.get("dmgFade", 0.33))
	_stage = s
	_body.texture = _frames[s]
	_set_mask_textures(s)
	if _state == State.ALIVE:
		_fx_stage = s
		_refresh_particles()
		if worse:
			_shake = maxf(_shake, 2.5 * _k)
			_burst_dust(0.2)


# ---------------- частицы ----------------

static func _soft_tex() -> GradientTexture2D:
	if _soft == null:
		var gr := Gradient.new()
		gr.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
		gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.4), Color(1, 1, 1, 0)])
		_soft = GradientTexture2D.new()
		_soft.gradient = gr
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(1.0, 0.5)
		_soft.width = int(SOFT_SIZE)
		_soft.height = int(SOFT_SIZE)
	return _soft


## Мягкий радиальный спрайт (SOFT_SIZE) как у энергостанции: пар гуще, с более плотной серединой.
static func _puff_tex() -> GradientTexture2D:
	if _puff == null:
		var gr := Gradient.new()
		gr.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
		gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
		_puff = GradientTexture2D.new()
		_puff.gradient = gr
		_puff.fill = GradientTexture2D.FILL_RADIAL
		_puff.fill_from = Vector2(0.5, 0.5)
		_puff.fill_to = Vector2(1.0, 0.5)
		_puff.width = int(SOFT_SIZE)
		_puff.height = int(SOFT_SIZE)
	return _puff


static func _square_tex() -> ImageTexture:
	if _square == null:
		var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
		img.fill(Color(1, 1, 1, 1))
		_square = ImageTexture.create_from_image(img)
	return _square


func _build_emitters() -> void:
	for child: Node in _fx.get_children():
		_fx.remove_child(child)
		child.queue_free()
	_emitters.clear()
	var cfg: Dictionary = _config_data()
	var all: Dictionary = cfg.get("emitters", {}) as Dictionary
	var list: Variant = all.get(str(_level), [])
	if not (list is Array):
		return
	for item: Variant in list as Array:
		if not (item is Dictionary):
			continue
		var ed: Dictionary = item as Dictionary
		var kind: String = String(ed.get("kind", ""))
		var count: int = maxi(1, int(ed.get("count", 1)))
		var p: CPUParticles2D = _make_particle_kind(kind, count)
		if p == null:
			continue
		p.position = _v2(ed.get("pos"))
		_fx.add_child(p)
		_emitters.append({
			"node": p,
			"kind": kind,
			"from": int(ed.get("from_state", 0)),
			"to": int(ed.get("to_state", 2)),
			"intensity": float(_params.get(kind, 1.0)),
		})


## Второй слой огня: ярче и мельче основного (жёлтый, 8..24 px текстуры).
func _make_fire_inner(count: int) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.local_coords = true
	p.emitting = false
	p.one_shot = false
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_POINTS
	p.emission_points = PackedVector2Array([Vector2.ZERO])
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	p.texture = _soft_tex()
	p.material = _add_mat
	p.amount = 8 * count
	p.lifetime = 0.5
	p.lifetime_randomness = 0.3
	p.direction = Vector2.UP
	p.spread = 20.0
	p.gravity = Vector2(0.0, -30.0)
	p.initial_velocity_min = 30.0
	p.initial_velocity_max = 60.0
	p.damping_min = 10.0
	p.damping_max = 24.0
	p.scale_amount_min = 24.0 / SOFT_SIZE
	p.scale_amount_max = 24.0 / SOFT_SIZE
	p.scale_amount_curve = _grow_curve(8.0, 24.0)
	p.color = Color(1.0, 0.9, 0.35, 1.0)
	p.color_ramp = _ramp(Color(1.0, 0.95, 0.5, 0.0), Color(1.0, 0.82, 0.15, 0.95), Color(1.0, 0.5, 0.1, 0.0))
	return p


func _make_particle_kind(kind: String, count: int) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.local_coords = true
	p.emitting = false
	p.one_shot = false
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_POINTS
	p.emission_points = PackedVector2Array([Vector2.ZERO])
	p.lifetime_randomness = 0.3
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	match kind:
		"steam":
			p.texture = _puff_tex()
			p.amount = 6 * count
			p.lifetime = 1.6
			p.lifetime_randomness = 0.25
			p.direction = Vector2(6.6, -38.5).normalized()
			p.spread = 9.0
			p.gravity = Vector2.ZERO
			p.initial_velocity_min = 31.2
			p.initial_velocity_max = 46.9
			p.damping_min = 5.8
			p.damping_max = 11.6
			p.scale_amount_min = 77.0 / SOFT_SIZE
			p.scale_amount_max = 77.0 / SOFT_SIZE
			p.scale_amount_curve = _grow_curve(15.4, 77.0)
			p.color = Color(0.925, 0.953, 0.973, 1.0)
			p.color_ramp = _steam_ramp(0.65)
		"smoke":
			p.texture = _soft_tex()
			p.amount = 14 * count
			p.lifetime = 3.0
			p.direction = Vector2.UP
			p.spread = 22.0
			p.gravity = Vector2(0.0, -4.0)
			p.initial_velocity_min = 34.0
			p.initial_velocity_max = 46.0
			p.damping_min = 5.0
			p.damping_max = 14.0
			p.scale_amount_min = 100.0 / SOFT_SIZE
			p.scale_amount_max = 100.0 / SOFT_SIZE
			p.scale_amount_curve = _grow_curve(35.0, 100.0)
			p.color = Color(0.18, 0.18, 0.2, 1.0)
			p.color_ramp = _ramp(Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.8), Color(1, 1, 1, 0.0))
		"fire":
			p.texture = _soft_tex()
			p.material = _add_mat
			p.amount = 14 * count
			p.lifetime = 0.7
			p.lifetime_randomness = 0.25
			p.direction = Vector2.UP
			p.spread = 24.0
			p.gravity = Vector2(0.0, -30.0)
			p.initial_velocity_min = 35.0
			p.initial_velocity_max = 65.0
			p.damping_min = 10.0
			p.damping_max = 24.0
			p.scale_amount_min = 48.0 / SOFT_SIZE
			p.scale_amount_max = 48.0 / SOFT_SIZE
			p.scale_amount_curve = _grow_curve(16.0, 48.0)
			p.color = Color(1.0, 0.95, 0.75, 1.0)
			p.color_ramp = _ramp(Color(1.0, 0.95, 0.6, 0.0), Color(1.0, 0.62, 0.12, 0.95), Color(1.0, 0.25, 0.05, 0.0))
			var inner: CPUParticles2D = _make_fire_inner(count)
			if inner != null:
				p.add_child(inner)
		"spark":
			p.texture = _square_tex()
			p.material = _add_mat
			p.amount = 10 * count
			p.lifetime = 0.35
			p.lifetime_randomness = 0.4
			p.direction = Vector2.UP
			p.spread = 180.0
			p.gravity = Vector2(0.0, 154.0)
			p.initial_velocity_min = 119.0
			p.initial_velocity_max = 210.0
			p.scale_amount_min = 0.45
			p.scale_amount_max = 0.8
			p.color = Color(1.0, 0.86, 0.4, 1.0)
			p.color_ramp = _ramp(Color(1, 1, 1, 0.9), Color(1, 1, 1, 1), Color(1, 1, 1, 0.0))
		_:
			p.free()
			return null
	return p


## Кривая роста размера от start_px до end_px (диаметры в px текстуры 638, база SOFT_SIZE).
static func _grow_curve(start_px: float, end_px: float) -> Curve:
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, start_px / maxf(end_px, 0.001)))
	curve.add_point(Vector2(1.0, 1.0))
	return curve


static func _ramp(a: Color, b: Color, c: Color) -> Gradient:
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	gr.colors = PackedColorArray([a, b, c])
	return gr


static func _steam_ramp(a: float) -> Gradient:
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.12, 0.5, 0.8, 1.0])
	gr.colors = PackedColorArray([
		Color(1, 1, 1, 0.0),
		Color(1, 1, 1, a),
		Color(1, 1, 1, a * 0.38),
		Color(1, 1, 1, a * 0.1),
		Color(1, 1, 1, 0.0),
	])
	return gr


func _refresh_particles() -> void:
	var alive: bool = _state == State.ALIVE
	for item: Dictionary in _emitters:
		var p: CPUParticles2D = item["node"] as CPUParticles2D
		if not is_instance_valid(p):
			continue
		var on: bool = alive and _fx_stage >= int(item["from"]) and _fx_stage <= int(item["to"])
		p.emitting = on
		p.modulate = Color(1, 1, 1, clampf(float(item.get("intensity", 1.0)), 0.0, 1.0))
		for sub: Node in p.get_children():
			if sub is CPUParticles2D:
				(sub as CPUParticles2D).emitting = on


func _make_dust() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Dust"
	p.texture = _soft_tex()
	p.local_coords = true
	p.one_shot = true
	p.explosiveness = 0.9
	p.emitting = false
	p.lifetime = 2.0
	p.lifetime_randomness = 0.5
	p.gravity = Vector2.ZERO
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 8.0
	p.initial_velocity_max = 55.0
	p.scale_amount_min = 0.35
	p.scale_amount_max = 0.8
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 44.0
	p.amount = maxi(1, dust_count)
	var c := Color(0.62, 0.58, 0.52)
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	ramp.colors = PackedColorArray([Color(c, 0.0), Color(c, 0.55), Color(c, 0.0)])
	p.color_ramp = ramp
	p.position = FOOT_TEX + Vector2(0.0, 6.0)
	_frame.add_child(p)
	return p


func _burst_dust(k: float) -> void:
	_dust.amount = maxi(1, int(dust_count * k))
	_dust.restart()
	_dust.emitting = true


# ---------------- покадровое обновление ----------------

func _process(delta: float) -> void:
	PerfSection.begin("башни визуал")
	if not available:
		PerfSection.end()
		return
	_t += delta
	_flash = maxf(0.0, _flash - delta * 3.0)
	_repair_t = maxf(0.0, _repair_t - delta)
	_repair_k = move_toward(_repair_k, 1.0 if _repair_t > 0.0 else 0.0, delta * 5.0)
	_shake = maxf(0.0, _shake - delta * 14.0 * _k)
	if _prev_a > 0.0:
		_prev_a = maxf(0.0, _prev_a - delta / maxf(_xfade_dur, 0.01))
		_prev.visible = _prev_a > 0.0
		_prev.modulate.a = _prev_a
	var flashing: bool = _flash > 0.0
	if flashing:
		var fv: float = clampf(_flash, 0.0, 1.0) * 0.55
		if not _flash_mat_on or fv != _flash_param:
			_flash_param = fv
			_flash_mat.set_shader_parameter("hit_flash", fv)
	# 036: материал вспышки назначается только при смене состояния (в покое не трогаем material каждый кадр).
	if flashing != _flash_mat_on:
		_flash_mat_on = flashing
		_body.material = _flash_mat if flashing else null
		_prev.material = _flash_mat if flashing else null
	match _state:
		State.ALIVE:
			_update_fx()
			_apply_shake()
			_lights.queue_redraw()
		State.SHORT:
			_pt += delta
			_shake = 1.7 * _k
			_short_mult = randf_range(0.4, 1.0) if randf() < 0.55 else 0.0
			_update_fx()
			_apply_shake()
			_lights.queue_redraw()
			if _pt > short_time:
				_collapse()
		State.COLLAPSE:
			_pt += delta
			_death_glow = maxf(0.0, _death_glow - delta / 0.7)
			_animate_shards()
			_lights.queue_redraw()
			if _pt > 2.6:
				_state = State.DEAD
				_lights.visible = false
		State.DEAD:
			_pt += delta
			if debris_seconds > 0.0 and _pt > debris_seconds:
				modulate.a = clampf(1.0 - (_pt - debris_seconds) / 1.5, 0.0, 1.0)
				if _pt > debris_seconds + 1.5 and free_when_done:
					queue_free()
	PerfSection.end()


func _apply_shake() -> void:
	# 036c: в покое не дёргаем art каждый кадр (randf и запись позиции) — возвращаем только один раз.
	if _shake <= 0.0:
		if _art.position != offset_game_px:
			_art.position = offset_game_px
		return
	var off := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake
	_art.position = offset_game_px + off * _art.scale.x


func _update_fx() -> void:
	var p: Dictionary = _params
	if p.is_empty():
		return
	var m: float = _stage_mult()
	var fl: float = 1.0
	if _fx_stage == 2 and _rng(int(_t * 9.0)) < 0.3:
		fl = 0.2
	var lamp_hz: float = float(p.get("lampHz", 1.065))
	var a: float = float(p.get("lamp", 0.555)) * m * _wave(lamp_hz) * fl
	var col: Color = Color(1, 1, 1, clampf(a, 0.0, 1.0))
	col = col.lerp(Color(REPAIR_COLOR, col.a), _repair_k)
	_lamp.modulate = col
	_lamp.visible = a > 0.003
	var ta: float = float(p.get("tank", 0.6)) * m * (0.25 + 0.75 * _wave(lamp_hz * 0.5)) * fl
	_tank.modulate = Color(1, 1, 1, clampf(ta, 0.0, 1.0))
	_tank.visible = ta > 0.003


func _wave(hz: float) -> float:
	return 0.5 + 0.5 * sin(TAU * hz * _t)


# ---------------- рисование свечений ----------------

func _draw_lights() -> void:
	if _params.is_empty():
		return
	if _state == State.COLLAPSE or _state == State.DEAD:
		_draw_death_glow()
		return
	var p: Dictionary = _params
	var m: float = _stage_mult() * (1.0 if _state == State.ALIVE else _short_mult)
	var fl: float = 1.0
	if _fx_stage == 2 and _rng(int(_t * 9.0)) < 0.3:
		fl = 0.2
	var soft: Texture2D = _soft_tex()
	var chamber: Vector2 = _v2(_anchors.get("chamber"))
	var chamber_r: float = float(p.get("chamberR", 105.6))
	var chamber_a: float = float(p.get("chamber", 0.405)) * m * (0.4 + 0.6 * _wave(float(p.get("chamberHz", 0.8)))) * fl
	_draw_glow(soft, chamber, chamber_r, Color(1.0, 0.235, 0.078), chamber_a)
	var sweep_s: float = maxf(float(p.get("sweepS", 2.5)), 0.01)
	var sweep_a: float = float(p.get("sweep", 0.6)) * m * fl
	var scr_r: float = float(p.get("scrR", 27.5))
	var tilt: float = float(p.get("scrTilt", 0.5))
	for key: String in ["screen1", "screen2"]:
		var anchor: Vector2 = _v2(_anchors.get(key))
		if anchor == Vector2.ZERO:
			continue
		_draw_screen(soft, anchor, scr_r, tilt, sweep_s, sweep_a)
	_draw_leds(soft, m, fl)
	_draw_hatch(soft, m, fl)


func _draw_screen(soft: Texture2D, anchor: Vector2, radius: float, tilt: float, sweep_s: float, sweep_a: float) -> void:
	if sweep_a <= 0.003:
		return
	# Мягкое свечение экрана под развёрткой.
	_draw_glow(soft, anchor, radius * 1.3, Color(0.235, 1.0, 0.78), sweep_a * 0.18)
	var angle: float = fmod(_t / sweep_s * TAU, TAU)
	var col := Color(0.235, 1.0, 0.78)
	# 036c: все 14 секторов веера одним вызовом (было 14 draw_colored_polygon = 14 draw calls за кадр).
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	for i: int in 14:
		var a0: float = angle - float(i + 1) * 0.09
		var a1: float = angle - float(i) * 0.09
		var alpha: float = sweep_a * (1.0 - float(i) / 14.0) * 0.35
		if alpha <= 0.003:
			continue
		var c := Color(col.r, col.g, col.b, alpha)
		var arc: Array[Vector2] = []
		var steps: int = 4
		for s: int in range(steps + 1):
			var ang: float = lerpf(a0, a1, float(s) / float(steps))
			var dx: float = cos(ang) * radius
			var dy: float = sin(ang) * radius
			arc.append(anchor + Vector2(dx, dy + tilt * dx))
		for s: int in steps:
			pts.append(anchor)
			pts.append(arc[s])
			pts.append(arc[s + 1])
			cols.append(c)
			cols.append(c)
			cols.append(c)
	if not pts.is_empty():
		RenderingServer.canvas_item_add_triangle_array(_lights.get_canvas_item(), PackedInt32Array(), pts, cols)


func _draw_leds(soft: Texture2D, m: float, _fl: float) -> void:
	if _params.is_empty():
		return
	var led: float = float(_params.get("led", 0.9))
	var anchor: Vector2 = _v2(_anchors.get("leds"))
	var slot: int = int(_t * 3.0)
	for i: int in 6:
		if _rng(i + slot * 7) >= 0.5 * m:
			continue
		var col: float = float(i % 3 - 1)
		var row: float = -7.0 if i < 3 else 7.0
		var pos: Vector2 = anchor + Vector2(col * 13.5, col * 6.4 + row)
		var alpha: float = clampf(0.9 * led * m, 0.0, 1.0)
		_draw_glow(soft, pos, 12.0, Color(1.0, 0.275, 0.157), alpha * 0.55)
		_lights.draw_colored_polygon(_parallelogram(pos, 7.0, 7.0), Color(1.0, 0.275, 0.157, alpha))


func _draw_hatch(soft: Texture2D, m: float, fl: float) -> void:
	var led: float = float(_params.get("led", 0.9))
	var anchor: Vector2 = _v2(_anchors.get("hatch"))
	var alpha: float = _wave(0.7) * fl * led * m
	if alpha <= 0.003:
		return
	_draw_glow(soft, anchor, 19.0, Color(1.0, 0.275, 0.157), alpha * 0.5)
	_lights.draw_colored_polygon(_parallelogram(anchor, 26.0, 7.0), Color(1.0, 0.275, 0.157, alpha))


## Параллелограмм w x h с наклоном y += 0.48*x (в px текстуры 638).
func _parallelogram(center: Vector2, w: float, h: float) -> PackedVector2Array:
	var hw: float = w * 0.5
	var hh: float = h * 0.5
	var tilt: float = 0.48
	return PackedVector2Array([
		center + Vector2(-hw, -hh + tilt * -hw),
		center + Vector2(hw, -hh + tilt * hw),
		center + Vector2(hw, hh + tilt * hw),
		center + Vector2(-hw, hh + tilt * -hw),
	])


func _draw_death_glow() -> void:
	if _death_glow <= 0.003:
		return
	var soft: Texture2D = _soft_tex()
	var center: Vector2 = FOOT_TEX + Vector2(0.0, -70.0)
	var k: float = _death_glow
	for i: int in 6:
		var pos: Vector2 = center + Vector2((_rng(i) - 0.5) * 320.0, (_rng(i + 20) - 0.5) * 220.0 - k * 60.0)
		var radius: float = 70.0 + 220.0 * k + float(i) * 24.0
		var col: Color = Color(1.0, 0.86, 0.4) if i % 3 == 0 else Color(1.0, 0.45, 0.12)
		_draw_glow(soft, pos, radius, col, k * 0.3)


func _draw_glow(soft: Texture2D, pos: Vector2, radius: float, color: Color, alpha: float) -> void:
	if alpha <= 0.003:
		return
	_lights.draw_texture_rect(soft, Rect2(pos.x - radius, pos.y - radius, radius * 2.0, radius * 2.0), false, Color(color, clampf(alpha, 0.0, 1.0)))


# ---------------- разрушение ----------------

func _collapse() -> void:
	_state = State.COLLAPSE
	_pt = 0.0
	_shake = 0.0
	_art.position = offset_game_px
	_body.visible = false
	_prev.visible = false
	_body.material = null
	_lamp.visible = false
	_tank.visible = false
	_death_glow = 1.0
	_lights.visible = true
	for item: Dictionary in _emitters:
		var p: CPUParticles2D = item["node"] as CPUParticles2D
		if is_instance_valid(p):
			p.emitting = false
	_build_shards()
	_burst_dust(1.0)
	destroyed.emit()


func _build_shards() -> void:
	_shards.clear()
	if _shards_src.is_empty():
		return
	var scale_mask: Vector2 = _mask_scale()
	for i: int in _shards_src.size():
		var src: Dictionary = _shards_src[i]
		var tex: Texture2D = src["tex"] as Texture2D
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.centered = true
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sp.position = src["pos"] as Vector2
		sp.scale = scale_mask
		_shard_layer.add_child(sp)
		var big: bool = bool(src.get("big", false))
		var speed: float = 0.3 if big else 1.0
		var rest: Vector2 = src["pos"] as Vector2
		var land: float = 405.0 + _rng(i + 5) * 150.0 - (33.0 if big else 0.0)
		var hgt: float = maxf(0.0, land - rest.y)
		var vx: float = ((rest.x - FOOT_TEX.x) * 0.6 + (_rng(i) - 0.5) * 230.0) * speed
		var vy: float = -(140.0 + _rng(i + 40) * 500.0) * speed
		var tl: float = 0.0
		if hgt > 0.0:
			tl = (-vy + sqrt(vy * vy + 2.0 * GRAVITY_TEX * hgt)) / GRAVITY_TEX
		_shards.append({
			"sp": sp,
			"rest": rest,
			"hgt": hgt,
			"tl": tl,
			"vx": vx,
			"vy": vy,
			"big": big,
			"keep": i < fragments_left,
			"rot": (_rng(i + 9) - 0.5) * (1.2 if big else 7.0),
			"sq": 0.75 if big else 0.8,
			"dark": 0.55 if big else 0.45,
		})


func _animate_shards() -> void:
	var t: float = _pt
	for f: Dictionary in _shards:
		var sp: Sprite2D = f["sp"] as Sprite2D
		if not is_instance_valid(sp):
			continue
		var rest: Vector2 = f["rest"] as Vector2
		var tl: float = float(f["tl"])
		var u: float = minf(t, tl)
		var b: float = clampf(t - tl, 0.0, 0.25)
		var x: float = rest.x + float(f["vx"]) * u + float(f["vx"]) * 0.25 * b
		var y: float = rest.y
		if float(f["hgt"]) > 0.0:
			y = rest.y + float(f["vy"]) * u + 0.5 * GRAVITY_TEX * u * u
		if t >= tl:
			y -= sin(b * TAU * 2.0) * 30.0 * (0.3 if bool(f["big"]) else 1.0)
		sp.position = Vector2(x, y)
		sp.rotation = float(f["rot"]) * u
		var sq: float = float(f["sq"]) if t >= tl else 1.0
		sp.scale = Vector2(_mask_scale().x, _mask_scale().y * sq)
		if not bool(f["keep"]):
			var al: float = 1.0 - clampf((t - tl - 0.5) / 0.8, 0.0, 1.0)
			sp.modulate = Color(1, 1, 1, al)
			sp.visible = al > 0.0
		else:
			var kk: float = 1.0 - float(f["dark"]) * clampf(t / 1.5, 0.0, 1.0)
			sp.modulate = Color(kk, kk, kk, 1.0)
