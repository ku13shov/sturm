class_name LaserTowerVisual
extends Node2D
## Лазерная башня на тумбе (3 уровня, состояния прочности 100 / 60 / 25 %).
## Все данные берутся из laser_tower.json (пакет из студии лазерной башни). Координаты в JSON в игровых px,
## начало координат = центр площадки тумбы. Узел _art сдвинут так, что центр основания тумбы на земле лежит в начале узла.
## Кадры: покой / заряд / пик накладываются кроссфейдом по альфе, у повреждённых башен кадры заряда и пика готовые.
## Эффекты: свет тумбы, пар из решёток, люк, луч, вспышка линзы, искры у цели, дым / огонь / искры по пробоинам, гибель осколками.

signal destroyed

enum State { ALIVE, DYING }

const ART_DIR := "res://assets/sprites/buildings/laser/"
const LEVELS := 3
## Относительный z луча, вспышки и искр у цели: башня стоит на z 1, жуки на 9, эффекты выше (1 + 20 = 21).
const FX_Z := 20
const SOFT_SIZE := 128.0
## Центр основания тумбы на земле относительно центра площадки (игровые px при ширине тумбы 240).
const FOOT_REL := Vector2(0.0, 121.0)
const STAGE_KEYS: Array[String] = ["100", "60", "25"]
const STAGE_PREFIX: Array[String] = ["", "d60_", "d25_"]
const FLASH_SHADER := "res://shaders/bunker_hit_flash.gdshader"

@export_dir var art_dir := ART_DIR
## Ширина тумбы в игре. В студии стояло 240; для клетки 1x1 при необходимости уменьшить.
@export var game_width_px := 240.0
@export var offset_game_px := Vector2.ZERO
@export_range(0.0, 1.0) var health_ratio := 1.0: set = set_health_ratio
@export var crossfade_s := 0.33
@export var thr_damaged := 0.6
@export var thr_critical := 0.25

var available := false
var free_when_done := false

static var _json: Dictionary = {}
static var _tex_cache: Dictionary = {}
static var _soft: GradientTexture2D
static var _puff: GradientTexture2D

var _state := State.ALIVE
var _level := 0
var _stage := 0
var _t := 0.0
var _dt := 0.0
var _s := 1.0
var _data: Dictionary = {}

var _shot_t := -1.0
var _hint := 0.0
var _tgt := Vector2.ZERO
var _c := 0.0
var _f := 0.0
var _b := 0.0
var _xf := 0.0
var _flash := 0.0
var _shake := 0.0
var _hit_fired := false
var _powered := true
var _lens := Vector2.ZERO
var _st_pt := Vector2.ZERO
var _hatch_pt := Vector2.ZERO
var _fire_pts: Array[Vector2] = []
var _spark_pts := PackedVector2Array()
var _shards: Array[Dictionary] = []
# 036c: параметры отрисовки эффектов, разобранные один раз на стадию (в _draw_fx не читаем JSON-словари и строки каждый кадр).
var _fx_dm := 1.0
var _fx_hm := 1.0
var _a_ped := 0.9
var _r_ped := 31.0
var _c_ped := Color(1, 1, 1)
var _r_hatch := 10.0
var _c_hatch := Color(1, 1, 1)
var _r_bloom := 51.0
var _a_bloom := 0.55
var _c_bloom := Color(1, 1, 1)
var _r_flash := 41.0
var _a_flash := 0.9
var _c_flash := Color(1, 1, 1)
var _a_beam := 0.95
var _beam_lin: Array[Color] = []
var _beam_alpha: Array[float] = []
var _beam_rad: Array[float] = []
var _r_impact := 37.0
var _a_impact := 0.9
var _c_impact := Color(1, 1, 1)
var _fire_r := 63.0

var _add_mat: CanvasItemMaterial
var _flash_mat: ShaderMaterial
var _flash_mat_on: bool = false
var _flash_param: float = -1.0
var _art: Node2D
var _ground: Node2D
var _ped: Sprite2D
var _ped_prev: Sprite2D
var _pg_a: Sprite2D
var _pg_b: Sprite2D
var _tw_idle: Sprite2D
var _tw_prev: Sprite2D
var _tw_charge: Sprite2D
var _tw_fire: Sprite2D
var _steam: CPUParticles2D
var _steam_burst: CPUParticles2D
var _smoke: CPUParticles2D
var _dust: CPUParticles2D
var _fx: Node2D
var _fire: CPUParticles2D
var _spark_dmg: CPUParticles2D
var _spark_hit: CPUParticles2D
var _shard_layer: Node2D
var _d_smoke: CPUParticles2D
var _d_fire: CPUParticles2D
var _d_spark: CPUParticles2D


# ---------------- статика: данные и текстуры ----------------

static func _read_data(dir: String) -> Dictionary:
	if _json.is_empty():
		var p: String = dir + "laser_tower.json"
		if FileAccess.file_exists(p):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
			if parsed is Dictionary:
				_json = parsed as Dictionary
	return _json


static func assets_available(level: int = 1, dir: String = ART_DIR) -> bool:
	var d: Dictionary = _read_data(dir)
	if d.is_empty():
		return false
	var towers: Dictionary = d.get("towers", {})
	if not towers.has(str(level)):
		return false
	return ResourceLoader.exists(dir + "game_webp/laser_pedestal.webp") and ResourceLoader.exists(dir + "game_webp/laser_%d_idle.webp" % level)


static func _tex(file: String, dir: String) -> Texture2D:
	var key: String = dir + file
	if not _tex_cache.has(key):
		_tex_cache[key] = load(dir + "game_webp/" + file)
	return _tex_cache[key] as Texture2D


static func _v2(a: Variant, fallback := Vector2.ZERO) -> Vector2:
	if a is Array and (a as Array).size() >= 2:
		return Vector2(float((a as Array)[0]), float((a as Array)[1]))
	return fallback


static var _col_cache: Dictionary = {}

## 036c: цвет из строки парсится один раз на строку (в _draw_fx _col звался каждый кадр).
static func _col(s: String, a: float = 1.0) -> Color:
	var base: Color
	if _col_cache.has(s):
		base = _col_cache[s] as Color
	else:
		var p: PackedStringArray = s.split(",")
		if p.size() < 3:
			base = Color(1, 1, 1)
		else:
			base = Color(float(p[0]) / 255.0, float(p[1]) / 255.0, float(p[2]) / 255.0)
		_col_cache[s] = base
	return Color(base.r, base.g, base.b, a)


static func _rng(a: Variant, fb_a: float, fb_b: float) -> Vector2:
	return _v2(a, Vector2(fb_a, fb_b))


static func _radial(gr: Gradient) -> GradientTexture2D:
	var t := GradientTexture2D.new()
	t.gradient = gr
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = int(SOFT_SIZE)
	t.height = int(SOFT_SIZE)
	return t


static func _soft_tex() -> GradientTexture2D:
	if _soft == null:
		var gr := Gradient.new()
		gr.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
		gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
		_soft = _radial(gr)
	return _soft


static func _puff_tex() -> GradientTexture2D:
	if _puff == null:
		var gr := Gradient.new()
		gr.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
		gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
		_puff = _radial(gr)
	return _puff


static func _smooth(x: float) -> float:
	var u: float = clampf(x, 0.0, 1.0)
	return u * u * (3.0 - 2.0 * u)


# ---------------- построение ----------------

func _ready() -> void:
	_add_mat = CanvasItemMaterial.new()
	_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	if ResourceLoader.exists(FLASH_SHADER):
		_flash_mat = ShaderMaterial.new()
		_flash_mat.shader = load(FLASH_SHADER) as Shader
	_art = Node2D.new()
	_art.name = "Art"
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_art)
	_ground = Node2D.new()
	_ground.name = "Ground"
	_ground.draw.connect(_draw_ground)
	_art.add_child(_ground)
	_ped = _make_sprite(false)
	_ped_prev = _make_sprite(false)
	_pg_a = _make_sprite(true)
	_pg_b = _make_sprite(true)
	_tw_idle = _make_sprite(false)
	_tw_prev = _make_sprite(false)
	_tw_charge = _make_sprite(false)
	_tw_fire = _make_sprite(false)
	for s: Sprite2D in [_ped_prev, _tw_prev, _pg_a, _pg_b, _tw_charge, _tw_fire]:
		s.modulate.a = 0.0
	_steam = _make_puffs(false)
	_steam_burst = _make_puffs(false)
	_smoke = _make_puffs(false)
	_dust = _make_puffs(false)
	_fx = Node2D.new()
	_fx.name = "Fx"
	_fx.material = _add_mat
	_fx.draw.connect(_draw_fx)
	# Жуки лежат на z 9: луч, вспышка и искры у цели должны быть выше них.
	_fx.z_index = FX_Z
	_art.add_child(_fx)
	_fire = _make_puffs(true)
	_spark_dmg = _make_puffs(true)
	_spark_hit = _make_puffs(true)
	_spark_hit.z_index = FX_Z
	_shard_layer = Node2D.new()
	_shard_layer.name = "Shards"
	_art.add_child(_shard_layer)
	var want: int = _level if _level > 0 else 1
	_level = 0
	set_level(want)


func _make_sprite(add: bool) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	if add:
		s.material = _add_mat
	_art.add_child(s)
	return s


func _make_puffs(add: bool) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = _puff_tex()
	p.local_coords = true
	p.emitting = false
	p.gravity = Vector2.ZERO
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_POINTS
	p.emission_points = PackedVector2Array([Vector2.ZERO])
	if add:
		p.material = _add_mat
	_art.add_child(p)
	return p


func _put(sp: Sprite2D, e: Dictionary) -> void:
	sp.texture = _tex(String(e.get("file", "")), art_dir)
	sp.position = _v2(e.get("offset_topleft"))
	var sc: Array = e.get("scale", [1.0, 1.0])
	sp.scale = Vector2(float(sc[0]), float(sc[1]))


func _copy_sprite(from: Sprite2D, to: Sprite2D) -> void:
	to.texture = from.texture
	to.position = from.position
	to.scale = from.scale


# ---------------- публичный API ----------------

## level 1..3 (upgrade_level + 1).
func set_level(level: int) -> void:
	level = clampi(level, 1, LEVELS)
	if not is_node_ready():
		_level = level
		return
	if level == _level and available:
		return
	_data = _read_data(art_dir)
	if _data.is_empty() or not assets_available(level, art_dir):
		push_warning("LaserTowerVisual: нет ассетов уровня %d в %s" % [level, art_dir])
		available = false
		return
	_level = level
	available = true
	_s = game_width_px / float(_data.get("pedestal_game_width_px", 240.0))
	_art.scale = Vector2.ONE * _s
	_art.position = offset_game_px - FOOT_REL * _s
	_stage = _stage_for(health_ratio)
	_lens = _v2((((_data["towers"] as Dictionary)[str(_level)]) as Dictionary).get("lens_point"))
	_apply_stage(false)
	_refresh_emitters()


func set_health_ratio(v: float) -> void:
	health_ratio = clampf(v, 0.0, 1.0)
	if is_node_ready() and available and _state == State.ALIVE:
		var s: int = _stage_for(health_ratio)
		if s != _stage:
			var worse: bool = s > _stage
			_stage = s
			_apply_stage(true)
			_refresh_emitters()
			if worse:
				_shake = 2.0


func set_health(current_health: float, maximum_health: float) -> void:
	if maximum_health > 0.0:
		health_ratio = current_health / maximum_health


func on_hit() -> void:
	if _state != State.ALIVE:
		return
	_flash = 1.0
	_shake = maxf(_shake, 1.5)


func on_repair() -> void:
	pass


## Высота здания над основанием в игровых px (для ключа ремонта).
func top_offset_px() -> float:
	if not available:
		return 64.0
	return (FOOT_REL.y - _lens.y) * _s


## Подсказка заряда 0..1: башня видит цель и скоро выстрелит (плавно разгорается заряд до выстрела).
func set_charge_hint(a: float) -> void:
	_hint = clampf(a, 0.0, 1.0)


## Питание от энергостанции: без него башня не светится (нет пульса покоя, света люка и тумбы) и затемнена.
func set_powered(on: bool) -> void:
	if on == _powered:
		return
	_powered = on
	if on:
		_art.modulate = Color.WHITE
	else:
		_art.modulate = Color(0.58, 0.6, 0.68, 1.0)
		_hint = 0.0


## Выстрел в глобальную точку: пик, луч, вспышка, искры у цели.
func play_shot(target_global: Vector2) -> void:
	if not available or _state != State.ALIVE:
		return
	_shot_t = 0.0
	_tgt = _art.to_local(target_global)
	_hit_fired = false
	var d: Dictionary = _data.get("dust", {})
	_burst_dust(d)


func destroy() -> void:
	if not available or _state != State.ALIVE:
		return
	_state = State.DYING
	_dt = 0.0
	_shot_t = -1.0
	for n: Node in [_ped, _ped_prev, _pg_a, _pg_b, _tw_idle, _tw_prev, _tw_charge, _tw_fire]:
		(n as CanvasItem).visible = false
	for p: CPUParticles2D in [_steam, _steam_burst, _smoke, _dust, _fire, _spark_dmg, _spark_hit]:
		p.emitting = false
	_build_shards()
	_start_death_fx()
	destroyed.emit()


## Переносит визуал в new_parent (башню можно сразу удалять) и запускает гибель.
func detach_and_destroy(new_parent: Node) -> void:
	if not available or _state != State.ALIVE or not is_instance_valid(new_parent) or get_parent() == null:
		return
	var keep_transform: Transform2D = global_transform
	var abs_z: int = _absolute_z_of(self)
	get_parent().remove_child(self)
	new_parent.add_child(self)
	global_transform = keep_transform
	z_as_relative = true
	z_index = abs_z - _absolute_z_of(new_parent)
	free_when_done = true
	destroy()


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


# ---------------- состояния ----------------

func _stage_for(ratio: float) -> int:
	if ratio <= thr_critical:
		return 2
	if ratio <= thr_damaged:
		return 1
	return 0


func _apply_stage(animate: bool) -> void:
	var pe: Dictionary = ((_data["pedestal"] as Dictionary)[STAGE_KEYS[_stage]]) as Dictionary
	var fr: Dictionary = ((((_data["towers"] as Dictionary)[str(_level)]) as Dictionary)["frames"]) as Dictionary
	var pre: String = STAGE_PREFIX[_stage]
	if animate:
		_copy_sprite(_ped, _ped_prev)
		_copy_sprite(_tw_idle, _tw_prev)
		_xf = 1.0
	_put(_ped, pe["sprite"])
	_put(_pg_a, pe["glow"])
	_put(_pg_b, pe["glow"])
	_put(_tw_idle, fr[pre + "idle"])
	_put(_tw_charge, fr[pre + "charge"])
	_put(_tw_fire, fr[pre + "fire"])
	var pp: Dictionary = ((_data["pedestal_points"] as Dictionary)[STAGE_KEYS[_stage]]) as Dictionary
	_st_pt = _v2(pp.get("st"))
	_hatch_pt = _v2(pp.get("hatch"))
	# 036c: кэш параметров _draw_fx на стадию.
	_fx_dm = _stage_mult("damaged_lens_and_beam")
	_fx_hm = _stage_mult("hatch")
	var pg: Dictionary = _data.get("pedestal_glow", {}) as Dictionary
	_a_ped = float(pg.get("alpha", 0.9))
	var also: Dictionary = pg.get("also", {}) as Dictionary
	_r_ped = float(also.get("radius", 31.0))
	_c_ped = _col(String(also.get("color", "43,211,238")))
	var hd: Dictionary = _data.get("hatch", {}) as Dictionary
	_r_hatch = float(hd.get("radius", 10.0))
	_c_hatch = _col(String(hd.get("color", "90,230,255")))
	var ll: Dictionary = _data.get("lens_light", {}) as Dictionary
	var bl: Dictionary = ll.get("bloom", {}) as Dictionary
	_r_bloom = float(bl.get("radius", 51.0))
	_a_bloom = float(bl.get("alpha", 0.55))
	_c_bloom = _col(String(bl.get("color", "43,211,238")))
	var fl: Dictionary = ll.get("flash", {}) as Dictionary
	_r_flash = float(fl.get("radius", 41.0))
	_a_flash = float(fl.get("alpha", 0.9))
	_c_flash = _col(String(fl.get("color", "200,250,255")))
	var bm: Dictionary = _data.get("beam", {}) as Dictionary
	_a_beam = float(bm.get("alpha", 0.95))
	_beam_lin.clear()
	_beam_alpha.clear()
	_beam_rad.clear()
	for l: Variant in (bm.get("layers", []) as Array):
		var ld: Dictionary = l as Dictionary
		_beam_lin.append(_col(String(ld.get("color", "255,255,255"))))
		_beam_alpha.append(float(ld.get("alpha", 1.0)))
		_beam_rad.append(float(ld.get("width", 2.0)))
	var im: Dictionary = _data.get("impact", {}) as Dictionary
	_r_impact = float(im.get("glow_radius", 37.0))
	_a_impact = float(im.get("alpha", 0.9))
	_c_impact = _col(String(im.get("color", "120,235,255")))
	var bg: Dictionary = (_data.get("fire", {}) as Dictionary).get("base_glow", {}) as Dictionary
	var grv: Variant = bg.get("radius", 63.0)
	_fire_r = float(grv) if grv is float else 63.0


func _stage_mult(block: String, key: String = "mult") -> float:
	var m: Dictionary = (_data.get(block, {}) as Dictionary).get(key, {})
	return float(m.get(STAGE_KEYS[_stage], 1.0))


func _flicker() -> float:
	if _stage == 0:
		return 1.0
	return 0.65 + 0.35 * absf(sin(_t * 23.0) * sin(_t * 7.3))


# ---------------- частицы ----------------

## Универсальная настройка облачков: подъём на h за life с замедлением, радиус r0 -> r1 (u^0.7), альфа 0 -> a -> 0.
func _cfg_puff(p: CPUParticles2D, pts: PackedVector2Array, per_s: float, life: float, h: float, r0: float, r1: float, a: float, col: Color) -> void:
	if pts.is_empty() or per_s <= 0.0:
		p.emitting = false
		return
	p.emission_points = pts
	p.lifetime = life
	p.lifetime_randomness = 0.25
	var v0: float = 2.0 * h / maxf(life, 0.05)
	p.direction = Vector2(0.0, -1.0)
	p.spread = 12.0
	p.initial_velocity_min = v0 * 0.85
	p.initial_velocity_max = v0 * 1.15
	p.damping_min = v0 / life * 0.85
	p.damping_max = v0 / life * 1.15
	var big: float = maxf(r1, r0)
	var sc: float = big * 2.0 / SOFT_SIZE
	p.scale_amount_min = sc
	p.scale_amount_max = sc
	var curve := Curve.new()
	var k0: float = r0 / maxf(big, 0.001)
	var k1: float = r1 / maxf(big, 0.001)
	for u: float in [0.0, 0.1, 0.25, 0.5, 0.75, 1.0]:
		curve.add_point(Vector2(u, k0 + (k1 - k0) * pow(u, 0.7)))
	p.scale_amount_curve = curve
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.12, 0.5, 0.8, 1.0])
	ramp.colors = PackedColorArray([Color(col, 0.0), Color(col, a), Color(col, a * 0.45), Color(col, a * 0.12), Color(col, 0.0)])
	p.color_ramp = ramp
	p.amount = clampi(roundi(per_s * life), 1, 240)
	p.emitting = true


func _refresh_emitters() -> void:
	var stg: String = STAGE_KEYS[_stage]
	var pp: Dictionary = ((_data["pedestal_points"] as Dictionary)[stg]) as Dictionary
	# пар из решёток
	var st: Dictionary = _data.get("steam", {})
	var sm: float = _stage_mult("steam")
	var sr: Vector2 = _rng(st.get("radius"), 8.0, 38.0)
	var sl: Array = st.get("life_s", [1.36, 1.84])
	var slife: float = (float(sl[0]) + float(sl[1])) * 0.5
	var spts := PackedVector2Array([_v2(pp.get("vl")), _v2(pp.get("vr"))])
	var scol: Color = _col(String(st.get("color", "236,243,248")))
	_cfg_puff(_steam, spts, float(st.get("idle_per_s", 3.4)) * sm * 2.0, slife, float(st.get("height", 48.0)), sr.x, sr.y, float(st.get("alpha", 0.5)), scol)
	_cfg_puff(_steam_burst, spts, 0.0, slife, float(st.get("height", 48.0)), sr.x, sr.y, float(st.get("alpha", 0.5)), scol)
	if sm > 0.0:
		_cfg_puff(_steam_burst, spts, 1.0, slife, float(st.get("height", 48.0)), sr.x, sr.y, float(st.get("alpha", 0.5)), scol)
		_steam_burst.emitting = false
		_steam_burst.one_shot = true
		_steam_burst.explosiveness = 0.6
		_steam_burst.amount = clampi(roundi(float(st.get("after_shot_per_s_extra", 5.0)) * sm * 0.7 * 2.0), 1, 40)
	# дым, огонь, искры по пробоинам
	var smoke_pts := PackedVector2Array()
	var fire_pts := PackedVector2Array()
	var spark_pts := PackedVector2Array()
	if _stage > 0:
		var all: Dictionary = (_data.get("damage_emitters", {}) as Dictionary).get("points", {})
		for key: String in ["p" + stg, "t%d_%s" % [_level, stg]]:
			for e: Variant in (all.get(key, []) as Array):
				var ea: Array = e
				var pt := Vector2(float(ea[1]), float(ea[2]))
				match String(ea[0]):
					"s":
						smoke_pts.append(pt)
					"f":
						fire_pts.append(pt)
					"z":
						spark_pts.append(pt)
	var sk: Dictionary = _data.get("smoke", {})
	var kr: Vector2 = _rng(sk.get("radius"), 4.0, 34.0)
	var kl: Array = sk.get("life_s", [1.36, 2.24])
	var klife: float = (float(kl[0]) + float(kl[1])) * 0.5
	var kmult: float = float((sk.get("mult", {}) as Dictionary).get(stg, 1.0))
	_cfg_puff(_smoke, smoke_pts, float(sk.get("per_s_per_point", 4.3)) * kmult * float(smoke_pts.size()), klife, float(sk.get("height", 70.0)), kr.x, kr.y, float(sk.get("alpha", 0.5)), _col(String(sk.get("color", "62,62,68"))))
	_cfg_fire(_fire, fire_pts)
	_spark_pts = spark_pts
	_cfg_sparks(_spark_dmg, _data.get("damage_sparks", {}) as Dictionary, 6)
	_cfg_sparks(_spark_hit, _data.get("impact", {}).get("sparks", {}) as Dictionary, 18)
	_fire_pts.clear()
	for p: Vector2 in fire_pts:
		_fire_pts.append(p)


func _cfg_fire(p: CPUParticles2D, pts: PackedVector2Array) -> void:
	var fd: Dictionary = _data.get("fire", {})
	if pts.is_empty():
		p.emitting = false
		return
	var life_a: Array = fd.get("life_s", [0.45, 0.75])
	var life: float = (float(life_a[0]) + float(life_a[1])) * 0.5
	var r0: float = float(fd.get("size_start", 11.0))
	var r1: float = float(fd.get("size_end", 2.5))
	var h: float = float(fd.get("height", 38.0))
	p.emission_points = pts
	p.lifetime = life
	p.lifetime_randomness = 0.25
	var v0: float = 2.0 * h / life
	p.direction = Vector2(0.0, -1.0)
	p.spread = 14.0
	p.initial_velocity_min = v0 * 0.8
	p.initial_velocity_max = v0 * 1.2
	p.damping_min = v0 / life * 0.85
	p.damping_max = v0 / life * 1.15
	var sc: float = r0 * 2.0 / SOFT_SIZE
	p.scale_amount_min = sc
	p.scale_amount_max = sc
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, r1 / maxf(r0, 0.001)))
	p.scale_amount_curve = curve
	var a: float = float(fd.get("alpha", 0.85))
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.12, 0.5, 0.8, 1.0])
	ramp.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, a), Color(1, 1, 1, a * 0.45), Color(1, 1, 1, a * 0.12), Color(1, 1, 1, 0.0)])
	p.color_ramp = ramp
	var cols: Array = fd.get("colors", ["255,125,35", "255,225,140"])
	var init := Gradient.new()
	init.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	init.offsets = PackedFloat32Array([0.0, 0.65])
	init.colors = PackedColorArray([_col(String(cols[0])), _col(String(cols[1]))])
	p.color_initial_ramp = init
	p.amount = clampi(roundi(float(fd.get("per_s_per_point", 23.0)) * life * float(pts.size())), 1, 200)
	p.emitting = true


## Искры одним залпом (one_shot): число, скорость, гравитация, жизнь из блока параметров.
func _cfg_sparks(p: CPUParticles2D, d: Dictionary, default_count: int) -> void:
	p.one_shot = true
	p.emitting = false
	p.explosiveness = 1.0
	p.amount = int(d.get("count", d.get("burst", default_count)))
	var life: Array = d.get("life_s", [0.3, 0.75])
	p.lifetime = (float(life[0]) + float(life[1])) * 0.5
	p.lifetime_randomness = 0.4
	var sp: Array = d.get("speed_px_s", [25.0, 85.0])
	p.initial_velocity_min = float(sp[0])
	p.initial_velocity_max = float(sp[1])
	p.direction = Vector2(0.0, -1.0)
	p.spread = 180.0 if d.has("count") else 70.0
	p.gravity = Vector2(0.0, float(d.get("gravity_px_s2", 100.0)))
	var size: float = maxf(float(d.get("size", 1.5)), 1.2)
	p.scale_amount_min = size * 2.0 / SOFT_SIZE
	p.scale_amount_max = size * 2.0 / SOFT_SIZE
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 1.0])
	var col: Color = _col(String(d.get("color", "255,215,130")))
	ramp.colors = PackedColorArray([Color(col, 1.0), Color(col, 0.0)])
	p.color_ramp = ramp


func _burst_dust(d: Dictionary) -> void:
	if d.is_empty() or _stage == 2:
		return
	var rr: Vector2 = _rng(d.get("radius"), 4.0, 13.0)
	var life_a: Array = d.get("life_s", [0.9, 1.3])
	var life: float = (float(life_a[0]) + float(life_a[1])) * 0.5
	var death: Dictionary = _data.get("death", {})
	var ped_w: float = _v2(((((_data["pedestal"] as Dictionary)[STAGE_KEYS[_stage]]) as Dictionary)["sprite"] as Dictionary).get("display_size")).x
	_dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_dust.emission_rect_extents = Vector2(ped_w * 0.32, 2.0)
	_dust.position = _v2(death.get("ground_scorch_center"))
	_dust.one_shot = true
	_dust.explosiveness = 0.9
	_dust.lifetime = life
	_dust.lifetime_randomness = 0.3
	_dust.direction = Vector2(0.0, -1.0)
	_dust.spread = 180.0
	_dust.initial_velocity_min = 3.0
	_dust.initial_velocity_max = 7.0
	_dust.scale_amount_min = rr.y * 2.0 / SOFT_SIZE
	_dust.scale_amount_max = rr.y * 2.0 / SOFT_SIZE
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, rr.x / maxf(rr.y, 0.001)))
	curve.add_point(Vector2(1.0, 1.0))
	_dust.scale_amount_curve = curve
	var c: Color = _col(String(d.get("color", "170,125,90")))
	var a: float = float(d.get("alpha", 0.38))
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	ramp.colors = PackedColorArray([Color(c, 0.0), Color(c, a), Color(c, 0.0)])
	_dust.color_ramp = ramp
	_dust.amount = int(d.get("count", 8))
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
	_shake = maxf(0.0, _shake - delta * 10.0)
	if _xf > 0.0:
		_xf = maxf(0.0, _xf - delta / maxf(crossfade_s, 0.01))
		_ped_prev.modulate.a = _xf
		_tw_prev.modulate.a = _xf
	_ped_prev.visible = _xf > 0.0 and _state == State.ALIVE
	_tw_prev.visible = _ped_prev.visible
	if _flash_mat != null and _state == State.ALIVE:
		var flashing: bool = _flash > 0.0
		if flashing:
			var fv: float = clampf(_flash, 0.0, 1.0) * 0.55
			if not _flash_mat_on or fv != _flash_param:
				_flash_param = fv
				_flash_mat.set_shader_parameter("hit_flash", fv)
		# 036: материал вспышки назначается только при смене состояния (в покое не трогаем material каждый кадр).
		if flashing != _flash_mat_on:
			_flash_mat_on = flashing
			var m: ShaderMaterial = _flash_mat if flashing else null
			_ped.material = m
			_tw_idle.material = m
	if _state == State.ALIVE:
		_update_shot(delta)
		_update_damage_sparks(delta)
		# 036c: в покое не дёргаем art каждый кадр (randf и запись позиции).
		var rest: Vector2 = offset_game_px - FOOT_REL * _s
		if _shake > 0.0:
			var off := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake
			_art.position = rest + off * _s
		elif _art.position != rest:
			_art.position = rest
	else:
		_update_death(delta)
	_fx.queue_redraw()
	PerfSection.end()


func _update_shot(delta: float) -> void:
	var sh: Dictionary = _data.get("shot", {})
	var fire_s: float = float(sh.get("fire_s", 0.22))
	var cool_s: float = float(sh.get("cool_s", 0.45))
	var c: float = float(sh.get("idle_pulse_alpha", 0.3)) * (0.5 + 0.5 * sin(_t * 2.2)) * (1.0 if _powered else 0.0)
	var f := 0.0
	var b := 0.0
	if _shot_t >= 0.0:
		_shot_t += delta
		var t: float = _shot_t
		if t < fire_s:
			var u: float = t / fire_s
			c = 1.0
			f = minf(1.0, u * 4.0)
			b = minf(1.0, u * 10.0) * (1.0 - (u - 0.65) / 0.35 if u > 0.65 else 1.0)
			if not _hit_fired:
				_hit_fired = true
				_spark_hit.position = _tgt
				_spark_hit.restart()
				_spark_hit.emitting = true
				if _steam_burst.amount > 0 and _stage < 2:
					_steam_burst.restart()
					_steam_burst.emitting = true
		else:
			var k: float = (t - fire_s) / cool_s
			if k >= 1.0:
				_shot_t = -1.0
			else:
				c = 1.0 - _smooth(k)
				f = pow(1.0 - k, 1.6)
	c = maxf(c, _hint)
	var fk: float = _flicker()
	_c = c
	_f = f
	_b = b
	_tw_charge.modulate.a = clampf(c * fk, 0.0, 1.0)
	_tw_fire.modulate.a = clampf(f * fk, 0.0, 1.0)
	var pg: Dictionary = _data.get("pedestal_glow", {})
	var ga: float = clampf(float(pg.get("alpha", 0.9)) * (c * 0.7 + f * 0.5), 0.0, 1.0)
	_pg_a.modulate.a = ga
	_pg_b.modulate.a = ga


func _update_damage_sparks(delta: float) -> void:
	if _spark_pts.is_empty():
		return
	var sp: Dictionary = _data.get("damage_sparks", {})
	var rate: float = float(sp.get("per_s_per_point", 0.8)) * float((sp.get("mult", {}) as Dictionary).get(STAGE_KEYS[_stage], 1.0)) * float(_spark_pts.size())
	if randf() < rate * delta:
		_spark_dmg.position = _spark_pts[randi() % _spark_pts.size()]
		_spark_dmg.restart()
		_spark_dmg.emitting = true


# ---------------- рисование эффектов ----------------

func _blob(pos: Vector2, r: float, color: Color) -> void:
	if color.a <= 0.003 or r <= 0.0:
		return
	_fx.draw_texture_rect(_soft_tex(), Rect2(pos.x - r, pos.y - r, r * 2.0, r * 2.0), false, color)


func _draw_fx() -> void:
	if not available:
		return
	if _state == State.DYING:
		_draw_death_fx()
		return
	var dm: float = _fx_dm
	var fk: float = _flicker()
	var ga: float = clampf(_a_ped * (_c * 0.7 + _f * 0.5), 0.0, 1.0)
	if ga > 0.003:
		_blob(_st_pt, _r_ped, Color(_c_ped, 0.5 * ga))
	var hm: float = _fx_hm * (1.0 if _powered else 0.0)
	if hm > 0.0:
		var ha := 0.8
		var hk: float = 0.2 + 0.8 * pow(maxf(0.0, sin(_t * 1.4)), 6.0)
		_blob(_hatch_pt, _r_hatch, Color(_c_hatch, minf(1.0, (ha * hk + _f * 0.64) * hm)))
	_blob(_lens, _r_bloom, Color(_c_bloom, _a_bloom * (_c * 0.35 + _f * 0.65) * dm * fk))
	_blob(_lens, _r_flash, Color(_c_flash, _a_flash * _b * dm * fk))
	if _b > 0.003:
		var flick: float = 0.88 + 0.12 * sin(_t * 90.0)
		var wk: float = 0.6 + 0.4 * _b
		for i: int in _beam_lin.size():
			var col: Color = Color(_beam_lin[i], _beam_alpha[i] * _a_beam * _b * flick * dm * fk)
			var w: float = _beam_rad[i] * wk
			_fx.draw_line(_lens, _tgt, col, w)
			_fx.draw_circle(_lens, w * 0.5, col)
			_fx.draw_circle(_tgt, w * 0.5, col)
		_blob(_tgt, _r_impact, Color(_c_impact, _a_impact * _b))
	if _stage == 2:
		for i: int in _fire_pts.size():
			_blob(_fire_pts[i], _fire_r, Color(1.0, 0.51, 0.157, 0.3 * (0.75 + 0.25 * sin(_t * 17.0 + float(i)))))


func _draw_ground() -> void:
	if _state != State.DYING:
		return
	var sc: Dictionary = (_data.get("death", {}) as Dictionary).get("effects", {}).get("scorch", {})
	var dur: float = float((_data.get("death", {}) as Dictionary).get("duration_s", 4.5))
	var a: float = float(sc.get("alpha", 0.85)) * _smooth((_dt - 0.1) / 0.6) * (1.0 - clampf((_dt - (dur - 1.5)) / 1.5, 0.0, 1.0))
	if a <= 0.005:
		return
	var c: Vector2 = _v2((_data["death"] as Dictionary).get("ground_scorch_center"))
	var r: float = float(sc.get("radius", 60.0))
	_ground.draw_set_transform(c, 0.0, Vector2(1.0, float(sc.get("squash_y", 0.5))))
	_ground.draw_texture_rect(_soft_tex(), Rect2(-r, -r, r * 2.0, r * 2.0), false, Color(0.04, 0.03, 0.024, a))
	_ground.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------------- гибель ----------------

func _build_shards() -> void:
	var d: Dictionary = _data.get("death", {})
	var lists: Array = [
		[d.get("pedestal_shards", []), false],
		[((d.get("tower_shards", {}) as Dictionary).get(str(_level), [])), true],
	]
	for pair: Variant in lists:
		var arr: Array = (pair as Array)[0]
		var up: bool = (pair as Array)[1]
		for e: Variant in arr:
			var ed: Dictionary = e
			var sp := Sprite2D.new()
			sp.texture = _tex(String(ed.get("file", "")), art_dir)
			sp.centered = true
			var sc: Array = ed.get("scale", [1.0, 1.0])
			sp.scale = Vector2(float(sc[0]), float(sc[1]))
			var rest: Vector2 = _v2(ed.get("offset_topleft")) + _v2(ed.get("display_size")) * 0.5
			sp.position = rest
			_shard_layer.add_child(sp)
			_shards.append({
				"sp": sp, "rest": rest, "base": sp.scale, "centroid": _v2(ed.get("centroid")),
				"ang": float(ed.get("angle_rad", 0.0)), "spd": float(ed.get("speed_px_s", 100.0)),
				"spin": float(ed.get("spin_amp_rad", 0.0)), "up": up,
			})


func _puff_node(add: bool, pos: Vector2) -> CPUParticles2D:
	var p: CPUParticles2D = _make_puffs(add)
	p.position = pos
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	return p


func _start_death_fx() -> void:
	var d: Dictionary = _data.get("death", {})
	var ef: Dictionary = d.get("effects", {})
	var center: Vector2 = _v2(d.get("explosion_center"))
	# дым
	var sm: Dictionary = ef.get("smoke", {})
	var sp_a: Vector2 = _rng(sm.get("spread"), 45.0, 24.0)
	var la: Array = sm.get("life_s", [3.0, 3.8])
	var life: float = (float(la[0]) + float(la[1])) * 0.5
	var win: float = float(sm.get("spawn_window_s", 1.5))
	var rr: Vector2 = _rng(sm.get("radius"), 10.0, 34.0)
	_d_smoke = _puff_node(false, center)
	_d_smoke.emission_rect_extents = sp_a * 0.5
	_cfg_puff(_d_smoke, PackedVector2Array([Vector2.ZERO]), float(sm.get("count", 22)) / maxf(win, 0.1), life, float(sm.get("height", 40.0)) + float(sm.get("height_extra", 45.0)) * 0.5, rr.x, rr.y + float(sm.get("radius_extra", 16.0)) * 0.5, float(sm.get("alpha", 0.8)), _col(String(sm.get("color", "52,50,48"))))
	_d_smoke.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_d_smoke.emission_rect_extents = sp_a * 0.5
	get_tree().create_timer(win).timeout.connect(func() -> void:
		if is_instance_valid(_d_smoke):
			_d_smoke.emitting = false)
	# огонь
	var fi: Dictionary = ef.get("fire", {})
	var fs: Vector2 = _rng(fi.get("spread"), 68.0, 34.0)
	var fr: Vector2 = _rng(fi.get("radius"), 7.0, 2.0)
	var fh: Vector2 = _rng(fi.get("height"), 21.0, 50.0)
	var fl: Array = fi.get("life_s", [0.5, 0.85])
	var flife: float = (float(fl[0]) + float(fl[1])) * 0.5
	_d_fire = _puff_node(true, center + Vector2(0.0, fs.y * 0.5))
	_cfg_fire(_d_fire, PackedVector2Array([Vector2.ZERO]))
	_d_fire.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_d_fire.emission_rect_extents = fs * 0.5
	_d_fire.lifetime = flife
	var fire_scale: float = fr.x * 2.0 / SOFT_SIZE
	_d_fire.scale_amount_min = fire_scale
	_d_fire.scale_amount_max = fire_scale
	var fire_h: float = (fh.x + fh.y) * 0.5
	_d_fire.initial_velocity_min = 2.0 * fire_h / flife * 0.8
	_d_fire.initial_velocity_max = 2.0 * fire_h / flife * 1.2
	_d_fire.amount = clampi(roundi(float(fi.get("per_s_max", 45.0)) * float(fi.get("strength", 1.0)) * flife * 0.8), 1, 200)
	_d_fire.emitting = false
	get_tree().create_timer(0.4).timeout.connect(func() -> void:
		if is_instance_valid(_d_fire):
			_d_fire.emitting = float(fi.get("strength", 1.0)) > 0.0)
	get_tree().create_timer(3.4).timeout.connect(func() -> void:
		if is_instance_valid(_d_fire):
			_d_fire.emitting = false)
	# искры
	var spk: Dictionary = ef.get("sparks", {})
	_d_spark = _puff_node(true, center)
	_d_spark.emission_rect_extents = Vector2.ONE
	var sl: Array = spk.get("life_s", [0.5, 1.4])
	var ss: Array = spk.get("speed_px_s", [40.0, 177.0])
	_d_spark.one_shot = true
	_d_spark.explosiveness = 1.0
	_d_spark.amount = maxi(1, int(spk.get("count", 40)))
	_d_spark.lifetime = (float(sl[0]) + float(sl[1])) * 0.5
	_d_spark.lifetime_randomness = 0.5
	_d_spark.direction = Vector2(0.0, -1.0)
	_d_spark.spread = 103.0
	_d_spark.initial_velocity_min = float(ss[0])
	_d_spark.initial_velocity_max = float(ss[1])
	_d_spark.gravity = Vector2(0.0, float(spk.get("gravity_px_s2", 100.0)))
	_d_spark.scale_amount_min = 3.0 / SOFT_SIZE
	_d_spark.scale_amount_max = 3.5 / SOFT_SIZE
	var sramp := Gradient.new()
	sramp.offsets = PackedFloat32Array([0.0, 1.0])
	var scol: Color = _col(String(spk.get("color", "255,215,130")))
	sramp.colors = PackedColorArray([Color(scol, 1.0), Color(scol, 0.0)])
	_d_spark.color_ramp = sramp
	_d_spark.emitting = float(spk.get("count", 40)) > 0.0
	_d_spark.restart()
	_dust.emitting = false


func _update_death(delta: float) -> void:
	_dt += delta
	var d: Dictionary = _data.get("death", {})
	var fly: float = float(d.get("fly_s", 1.8))
	var fade: float = float(d.get("fade_s", 1.2))
	var t: float = _dt
	var p: float = (1.0 - exp(-1.6 * t)) / 1.6
	var rot_k: float = 1.0 - exp(-1.5 * t)
	var z: float = sin(PI * clampf(t / fly, 0.0, 1.0))
	var al: float = 1.0 - clampf((t - fly) / fade, 0.0, 1.0)
	for s: Dictionary in _shards:
		var sp: Sprite2D = s["sp"]
		var up: bool = s["up"]
		var v: float = float(s["spd"])
		var ang: float = float(s["ang"])
		var disp := Vector2(cos(ang), sin(ang)) * v * p
		if up:
			disp.y -= v * 0.25 * p
		sp.position = (s["rest"] as Vector2) + disp
		sp.rotation = float(s["spin"]) * rot_k
		sp.scale = (s["base"] as Vector2) * (1.0 + (0.55 if up else 0.35) * z)
		sp.modulate.a = al
		sp.visible = al > 0.0
	var ef: Dictionary = d.get("effects", {})
	var sh: float = float(ef.get("shake_px", 1.6)) * exp(-4.5 * t)
	_art.position = offset_game_px - FOOT_REL * _s + Vector2(sh * sin(t * 70.0), sh * cos(t * 53.0)) * _s
	_ground.queue_redraw()
	var dur: float = float(d.get("duration_s", 4.5))
	if t > dur + 0.2 and free_when_done:
		queue_free()


func _draw_death_fx() -> void:
	var d: Dictionary = _data.get("death", {})
	var ef: Dictionary = d.get("effects", {})
	var t: float = _dt
	var center: Vector2 = _v2(d.get("explosion_center"))
	var fl: Dictionary = ef.get("flash", {})
	if t < 0.15:
		_blob(center, float(fl.get("radius", 137.0)), _col(String(fl.get("color", "255,245,220")), float(fl.get("strength", 1.0)) * (1.0 - t / 0.15)))
	var fg: Dictionary = ef.get("fire_glow", {})
	if t < 1.4:
		var u: float = t / 1.4
		var rr: float = float(fg.get("radius_game_start", 23.8)) + float(fg.get("radius_game_extra", 74.0)) * (1.0 - pow(1.0 - clampf(t / 0.5, 0.0, 1.0), 3.0))
		var st: float = float(fl.get("strength", 1.0))
		_blob(center, rr, _col("255,170,60", 0.95 * st * (1.0 - u)))
		_blob(center, rr * 0.55, _col("255,230,150", 0.8 * st * (1.0 - u)))
	if t < 1.2:
		var sg: Dictionary = d.get("shard_glow", {})
		var gr: float = float(sg.get("radius", 13.0))
		var al: float = 1.0 - clampf((t - float(d.get("fly_s", 1.8))) / float(d.get("fade_s", 1.2)), 0.0, 1.0)
		for s: Dictionary in _shards:
			var sp: Sprite2D = s["sp"]
			_blob(sp.position + (((s["centroid"] as Vector2) - (s["rest"] as Vector2)) * (sp.scale.x / maxf((s["base"] as Vector2).x, 0.0001))).rotated(sp.rotation), gr, _col("255,140,50", 0.45 * (1.0 - t / 1.2) * al))
