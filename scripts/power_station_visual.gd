class_name PowerStationVisual
extends Node2D
## Энергостанция (3 уровня, footprint 2x2): три кадра корпуса по HP (кроссфейд 0.33 с, как у бункера),
## аддитивные слои эффектов из атласа (свечение сферы, башня, дуги, плазма, ядро, потоки), мигающие огни,
## пар и дым (CPUParticles2D), разрушение на 20 заранее нарезанных осколков.
## Все данные берутся из power_N_anim.json. Координаты в нём в пикселях ТЕКСТУРЫ (уменьшенной в 0.55),
## узел _frame сдвинут так, что центр основания (footprint_center) лежит в начале координат узла.
## Тот же приём использует ConstructionSiteV2 (ширина здания берётся из construction_site_config.json).

signal destroyed

enum State { ALIVE, SHORT, COLLAPSE, DEAD }

const ART_DIR := "res://assets/sprites/buildings/power/"
const CONFIG_PATH := "res://data/construction_site_config.json"
## Центр ромба основания на исходном холсте 1254x1254 (как site.footprint_center площадки стройки).
const FOOT_SRC := Vector2(630.0, 790.0)
const LEVELS := 3
const GRAVITY := 380.0
const FX_KEYS: Array[String] = ["glow", "fx", "flow", "arcs", "arcPause", "red", "lit", "flick", "steam", "smoke"]
const REPAIR_COLOR := Color("#3dff8f")
const RED_COLOR := Color("#ff2a1a")
const SOFT_SIZE := 128.0

@export_dir var art_dir := ART_DIR
## Если включено, ширина и сдвиг берутся из construction_site_config.json для footprint 2 (как у плиты стройки).
@export var use_site_config := true
@export var game_width_px := 144.0
@export var offset_game_px := Vector2.ZERO
@export var short_time := 1.4
@export var scatter := 1.6
@export var dust_count := 80
@export var smoke_time := 4.0
## Сколько осколков остаётся лежать обломками.
@export_range(0, 20) var fragments_left := 8
@export var debris_seconds := 8.0
@export_range(0.0, 1.0) var health_ratio := 1.0: set = set_health_ratio

static var _soft: GradientTexture2D
static var _puff: GradientTexture2D
static var _cache: Dictionary = {}
static var _cache_level: int = 0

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
var _k := 1.0

var _data: Dictionary = {}
var _frames: Array[Texture2D] = []
var _atlases: Dictionary = {}
var _states: Dictionary = {}
var _layer_info: Dictionary = {}
var _origin := Vector2.ZERO
var _tex_size := Vector2(572.0, 550.0)
var _xfade := 0.33
var _thr_damaged := 0.6
var _thr_critical := 0.25

var _fx_cur: Dictionary = {}
var _lit_cur := Color("#29e0d0")

var _add_mat: CanvasItemMaterial
var _flash_mat: ShaderMaterial
var _flash_mat_on: bool = false
var _flash_param: float = -1.0
var _art: Node2D
var _frame: Node2D
var _body: Sprite2D
var _prev: Sprite2D
var _shard_layer: Node2D
var _fx: Node2D
var _lights: Node2D
var _steam: CPUParticles2D
var _smoke: CPUParticles2D
var _dust: CPUParticles2D
var _shards: Array[Dictionary] = []

var _glow: Sprite2D
var _tower: Sprite2D
var _core: Sprite2D
var _plasma: Sprite2D
var _flow: Sprite2D
var _arc: Sprite2D
var _glow_boost := 0.0
var _arc_mode := 0
var _arc_left := 1.0
var _arc_last := -1
var _arc_dur := 0.1
var _arc_flick := 1.0
var _arc_double := false
var _pl_left := 0.0
var _pl_last := -1
var _fl_left := 0.0
var _fl_last := -1
var _fl_flick := 1.0
var _light_list: Array[Dictionary] = []
var _steam_on := false
var _steam_pulse := false
var _steam_want := false
var _smoke_want := false


static func assets_available(level: int = 1, dir: String = ART_DIR) -> bool:
	for n: String in ["base", "s1", "s2"]:
		if not ResourceLoader.exists("%spower_%d_%s.webp" % [dir, level, n]):
			return false
	return FileAccess.file_exists("%spower_%d_anim.json" % [dir, level])


static func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


static func _v2(a: Variant, fallback := Vector2.ZERO) -> Vector2:
	if a is Array and (a as Array).size() >= 2:
		return Vector2(float((a as Array)[0]), float((a as Array)[1]))
	return fallback


## Данные и текстуры одного уровня. В кэше держится только последний уровень (память).
static func _load_level(level: int, dir: String) -> Dictionary:
	if _cache_level == level and _cache.has("data"):
		return _cache
	var data: Dictionary = _read_json("%spower_%d_anim.json" % [dir, level])
	if data.is_empty():
		return {}
	var files: Dictionary = data.get("frames", {})
	var frames: Array[Texture2D] = []
	for k: String in ["base", "s1", "s2"]:
		var tex: Texture2D = load(dir + String(files.get(k, ""))) as Texture2D
		if tex == null:
			return {}
		frames.append(tex)
	var atlases: Dictionary = {}
	var layers: Dictionary = data.get("layers", {})
	for lname: Variant in layers.keys():
		var an: String = String((layers[lname] as Dictionary).get("atlas", ""))
		if an != "" and not atlases.has(an):
			atlases[an] = load(dir + an) as Texture2D
	_cache = {"data": data, "frames": frames, "atlases": atlases}
	_cache_level = level
	return _cache


static func _soft_tex() -> GradientTexture2D:
	if _soft == null:
		var gr := Gradient.new()
		gr.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
		gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.4), Color(1, 1, 1, 0)])
		_soft = _radial(gr)
	return _soft


static func _puff_tex() -> GradientTexture2D:
	if _puff == null:
		var gr := Gradient.new()
		gr.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
		gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
		_puff = _radial(gr)
	return _puff


static func _radial(gr: Gradient) -> GradientTexture2D:
	var t := GradientTexture2D.new()
	t.gradient = gr
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = int(SOFT_SIZE)
	t.height = int(SOFT_SIZE)
	return t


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
	_steam = _make_particles(false)
	_smoke = _make_particles(true)
	_dust = _make_dust()
	var want: int = _level if _level > 0 else 1
	_level = 0
	set_level(want)


func _make_layer() -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	_frame.add_child(s)
	return s


# ---------------- публичный API (как у BunkerTower) ----------------

## level 1..3 (upgrade_level + 1). Перестраивает слои эффектов и подменяет текстуры.
func set_level(level: int) -> void:
	level = clampi(level, 1, LEVELS)
	if not is_node_ready():
		_level = level
		return
	if level == _level and available:
		return
	var info: Dictionary = _load_level(level, art_dir)
	if info.is_empty():
		push_warning("PowerStationVisual: нет ассетов уровня %d в %s" % [level, art_dir])
		available = false
		return
	_level = level
	_data = info["data"]
	_frames = info["frames"]
	_atlases = info["atlases"]
	_apply_level()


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
	_shake = 3.0 * _k


## Ремонт идёт: огни основания становятся зелёными. Вызывается при каждом росте HP, гаснет через 0.5 c.
func on_repair() -> void:
	if _state != State.ALIVE:
		return
	_repair_t = 0.5


## Высота здания над центром основания в игровых px (для ключа ремонта и т.п.).
func top_offset_px() -> float:
	if not available:
		return 64.0
	return (_origin.y - 2.0) * _art.scale.y


func destroy() -> void:
	if _state != State.ALIVE:
		return
	_state = State.SHORT
	_pt = 0.0
	_fx_stage = 2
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


# ---------------- построение уровня ----------------

func _apply_level() -> void:
	available = true
	_tex_size = _v2(_data.get("tex_size"), _tex_size)
	var px_scale: float = float(_data.get("px_scale", 0.55))
	_origin = (FOOT_SRC - _v2(_data.get("crop_origin_src"))) * px_scale
	var site: Dictionary = _data.get("site", {})
	var base_w: float = float(site.get("base_width_px", 555.5))
	_read_site_config()
	_art.scale = Vector2.ONE * (game_width_px / base_w)
	_art.position = offset_game_px
	_frame.position = -_origin
	_k = _tex_size.x / 384.0
	_xfade = float(_data.get("crossfade_s", 0.33))
	var thr: Dictionary = _data.get("hp_thresholds", {})
	_thr_damaged = float(thr.get("damaged_le", 0.6))
	_thr_critical = float(thr.get("critical_le", 0.25))
	_states = _data.get("state_fx", {})
	_stage = _stage_for(health_ratio)
	_fx_stage = _stage if _state == State.ALIVE else 2
	_body.texture = _frames[_stage]
	_prev.visible = false
	_prev_a = 0.0
	_snap_fx()
	_build_fx_layers()
	_build_lights()
	_configure_particles(_steam, false)
	_configure_particles(_smoke, true)
	_build_dust_points()
	_refresh_particles()


func _read_site_config() -> void:
	if not use_site_config:
		return
	var cfg: Dictionary = _read_json(CONFIG_PATH)
	var site: Dictionary = cfg.get("site", {})
	var widths: Dictionary = site.get("building_width_by_footprint", {})
	if widths.has("2"):
		game_width_px = float(widths["2"])
	var offs: Dictionary = site.get("offset_game_px", {})
	if offs.has("2"):
		offset_game_px = _v2(offs["2"], offset_game_px)


func _stage_for(ratio: float) -> int:
	if ratio <= _thr_critical:
		return 2
	if ratio <= _thr_damaged:
		return 1
	return 0


func _snap_fx() -> void:
	var tgt: Dictionary = _states.get(str(_fx_stage), {})
	for key: String in FX_KEYS:
		_fx_cur[key] = float(tgt.get(key, 1.0))
	_lit_cur = Color(String(tgt.get("litCol", "#29e0d0")))


func _build_fx_layers() -> void:
	for c: Node in _fx.get_children():
		_fx.remove_child(c)
		c.queue_free()
	_glow = null
	_tower = null
	_core = null
	_plasma = null
	_flow = null
	_arc = null
	_layer_info.clear()
	var layers: Dictionary = _data.get("layers", {})
	for key: Variant in layers.keys():
		var l: Dictionary = layers[key]
		var r: Array = l.get("atlas_rect", [0, 0, 1, 1])
		_layer_info[str(key)] = {
			"region": Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])),
			"dst": _v2(l.get("dst")),
			"size": _v2(l.get("dst_size")),
			"atlas": _atlases.get(String(l.get("atlas", "")), null),
		}
	if _layer_info.has("glow") and _data.has("glow"):
		_glow = _new_fx_sprite("glow")
		var g: Dictionary = _data["glow"]
		var gi: Dictionary = _layer_info["glow"]
		var gs: float = float(g.get("scale", 1.0))
		_place(_glow, "glow", Vector2.ONE * gs, (gi["dst"] as Vector2) + (gi["size"] as Vector2) * 0.5)
	if _layer_info.has("tower") and _data.has("tower"):
		_tower = _new_fx_sprite("tower")
		var td: Dictionary = _data["tower"]
		var ts: float = float(td.get("scale", 1.0))
		_place(_tower, "tower", _v2(td.get("size_xy"), Vector2.ONE) * ts, _v2(td.get("size_pivot")))
	if _layer_info.has("core") and _data.has("core"):
		_core = _new_fx_sprite("core")
		var cd: Dictionary = _data["core"]
		_place(_core, "core", _v2(cd.get("size_xy"), Vector2.ONE), _v2(cd.get("size_pivot")))
	if _layer_info.has("plasma1") and _data.has("plasma"):
		_plasma = _new_fx_sprite("plasma1")
		_pl_left = 0.0
	if _layer_info.has("flow1") and _data.has("flow"):
		_flow = _new_fx_sprite("flow1")
		_fl_left = 0.0
	if _layer_info.has("arc1") and _data.has("arcs"):
		_arc = _new_fx_sprite("arc1")
		_arc_mode = 0
		_arc_left = 0.4
	_glow_boost = 0.0


func _new_fx_sprite(layer_name: String) -> Sprite2D:
	var info: Dictionary = _layer_info[layer_name]
	var s := Sprite2D.new()
	s.texture = info["atlas"] as Texture2D
	s.region_enabled = true
	s.region_rect = info["region"] as Rect2
	s.centered = false
	s.material = _add_mat
	s.modulate = Color(1, 1, 1, 0)
	_fx.add_child(s)
	return s


## Ставит слой: позиция и размер пересчитаны вокруг pivot (pivot уже сдвинут на то же смещение, что и dst).
func _place(sp: Sprite2D, layer_name: String, s: Vector2, pivot: Vector2) -> void:
	var info: Dictionary = _layer_info[layer_name]
	var d: Vector2 = info["dst"]
	var sz: Vector2 = info["size"]
	var region: Rect2 = info["region"]
	sp.region_rect = region
	sp.position = pivot + (d - pivot) * s
	sp.scale = Vector2(sz.x / region.size.x * s.x, sz.y / region.size.y * s.y)


func _build_lights() -> void:
	_light_list.clear()
	var red: Dictionary = _data.get("red_indicators", {})
	var pts: Array = red.get("points", [])
	for i: int in pts.size():
		_light_list.append({
			"kind": 0, "i": i, "pos": _v2(pts[i]), "r": float(red.get("radius_px", 25.0)),
			"a": float(red.get("alpha", 1.0)), "period": float(red.get("period_s", 1.4)),
			"min": float(red.get("min", 0.1)), "ph": float(red.get("phase_offset_per_point", 0.5)),
		})
	var lit: Dictionary = _data.get("base_lights", {})
	pts = lit.get("points", [])
	for i: int in pts.size():
		_light_list.append({
			"kind": 1, "i": i, "pos": _v2(pts[i]), "r": float(lit.get("radius_px", 22.0)),
			"a": float(lit.get("alpha", 0.95)), "period": float(lit.get("period_s", 2.4)),
			"ph": float(lit.get("phase_spread", 0.0)) * 1.3,
		})
	var tl: Dictionary = _data.get("tower_lights", {})
	pts = tl.get("points", [])
	for i: int in pts.size():
		_light_list.append({
			"kind": 1, "i": 40 + i, "pos": _v2(pts[i]), "r": float(tl.get("radius_px", 16.0)),
			"a": float(tl.get("alpha", 0.9)), "period": float(tl.get("period_s", 2.0)),
			"ph": float(tl.get("phase_per_point", 0.9)) * float(i),
		})


# ---------------- частицы ----------------

func _make_particles(smoke: bool) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Smoke" if smoke else "Steam"
	p.texture = _puff_tex()
	p.local_coords = true
	p.emitting = false
	p.gravity = Vector2.ZERO
	p.spread = 9.0
	p.lifetime_randomness = 0.25
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_POINTS
	p.emission_points = PackedVector2Array([Vector2.ZERO])
	p.color = Color(0.36, 0.35, 0.38) if smoke else Color(0.925, 0.953, 0.973)
	_frame.add_child(p)
	return p


func _configure_particles(p: CPUParticles2D, smoke: bool) -> void:
	var pd: Dictionary = _data.get("particles", {})
	var pre := "smoke" if smoke else "steam"
	var life: float = float(pd.get(pre + "Life", 2.0))
	var s0: float = float(pd.get(pre + "S0", 10.0))
	var s1: float = float(pd.get(pre + "S1", 40.0))
	var rise: float = float(pd.get(pre + "Rise", 40.0))
	var a: float = float(pd.get(pre + "A", 0.6))
	var wind: float = float(pd.get("wind", 6.0))
	var v := Vector2(wind, -rise)
	p.lifetime = life
	p.direction = v.normalized()
	p.initial_velocity_min = v.length() * 0.8
	p.initial_velocity_max = v.length() * 1.2
	p.damping_min = rise * 0.15
	p.damping_max = rise * 0.3
	var sc: float = s1 * 2.0 / SOFT_SIZE
	p.scale_amount_min = sc
	p.scale_amount_max = sc
	var curve := Curve.new()
	var r0: float = s0 / maxf(s1, 0.001)
	for u: float in [0.0, 0.1, 0.25, 0.5, 0.75, 1.0]:
		curve.add_point(Vector2(u, r0 + (1.0 - r0) * pow(u, 0.7)))
	p.scale_amount_curve = curve
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.12, 0.5, 0.8, 1.0])
	ramp.colors = PackedColorArray([
		Color(1, 1, 1, 0.0), Color(1, 1, 1, a), Color(1, 1, 1, a * 0.38),
		Color(1, 1, 1, a * 0.1), Color(1, 1, 1, 0.0),
	])
	p.color_ramp = ramp


func _make_dust() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Dust"
	p.texture = _puff_tex()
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
	p.initial_velocity_max = 50.0
	p.scale_amount_min = 0.45
	p.scale_amount_max = 0.9
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.6))
	curve.add_point(Vector2(1, 1.7))
	p.scale_amount_curve = curve
	var c := Color(0.59, 0.59, 0.57)
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	ramp.colors = PackedColorArray([Color(c, 0.0), Color(c, 0.5), Color(c, 0.0)])
	p.color_ramp = ramp
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_POINTS
	p.emission_points = PackedVector2Array([Vector2.ZERO])
	_frame.add_child(p)
	return p


func _build_dust_points() -> void:
	var pts := PackedVector2Array()
	var hw: float = float((_data.get("site", {}) as Dictionary).get("base_width_px", 555.5)) * 0.45
	var hh: float = hw * 0.5
	while pts.size() < 90:
		var x: float = randf_range(-hw, hw)
		var y: float = randf_range(-hh, hh)
		if absf(x) / hw + absf(y) / hh < 1.0:
			pts.append(_origin + Vector2(x, y + 8.0))
	_dust.emission_points = pts


## Активные точки пара и дыма для текущего состояния; число частиц считается один раз (смена amount сбрасывает буфер).
func _refresh_particles() -> void:
	var pd: Dictionary = _data.get("particles", {})
	if pd.is_empty():
		return
	var rate: float = float(pd.get("rate", 5.0))
	var emitters: Array = pd.get("emitters", [])
	var st: Dictionary = _states.get(str(_fx_stage), {})
	for smoke: bool in [false, true]:
		var kind := "smoke" if smoke else "steam"
		var pts := PackedVector2Array()
		for e: Variant in emitters:
			var ed: Dictionary = e
			if String(ed.get("kind", "")) == kind and int(ed.get("min_state", 0)) <= _fx_stage:
				pts.append(Vector2(float(ed["x"]), float(ed["y"])))
		var mult: float = float(st.get(kind, 1.0))
		var pulse: bool = (not smoke) and _fx_stage == 0
		var p: CPUParticles2D = _smoke if smoke else _steam
		var on: bool = pts.size() > 0 and mult > 0.0
		if pts.size() > 0:
			p.emission_points = pts
			var life: float = float(pd.get(kind + "Life", 2.0))
			var per_s: float = rate * mult * (3.0 if pulse else 1.0) * float(pts.size())
			p.amount = clampi(roundi(per_s * life), 1, 240)
		if smoke:
			_smoke_want = on
			if _state != State.COLLAPSE and _state != State.DEAD:
				_smoke.emitting = on
		else:
			_steam_want = on
			_steam_pulse = pulse
			if not pulse and _state != State.COLLAPSE and _state != State.DEAD:
				_steam.emitting = on
				_steam_on = on


func _burst_dust(k: float) -> void:
	_dust.amount = maxi(1, int(dust_count * k))
	_dust.restart()
	_dust.emitting = true


# ---------------- состояния корпуса ----------------

func _apply_stage() -> void:
	var s := _stage_for(health_ratio)
	if s == _stage:
		return
	var worse := s > _stage
	_prev.texture = _body.texture
	_prev_a = 1.0
	_stage = s
	_body.texture = _frames[s]
	if _state == State.ALIVE:
		_fx_stage = s
		_refresh_particles()
		if worse:
			_shake = maxf(_shake, 3.0 * _k)
			_burst_dust(0.15)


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
	_prev_a = maxf(0.0, _prev_a - delta / maxf(_xfade, 0.01))
	if _prev.visible:
		_prev.modulate.a = _prev_a
		_prev.visible = _prev_a > 0.0
	# Материал вспышки только пока она идёт: в покое спрайты идут без материала (батчинг).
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
			_update_fx_mix(delta)
			_update_fx(delta)
			_apply_shake()
			_lights.queue_redraw()
		State.SHORT:
			_pt += delta
			_shake = 2.0 * _k
			_short_mult = randf_range(0.4, 1.0) if randf() < 0.55 else 0.0
			_update_fx_mix(delta)
			_update_fx(delta)
			_apply_shake()
			_lights.queue_redraw()
			if _pt > short_time:
				_collapse()
		State.COLLAPSE:
			_pt += delta
			_animate_collapse()
			if _pt > 2.4:
				_state = State.DEAD
		State.DEAD:
			_pt += delta
			if debris_seconds > 0.0 and _pt > debris_seconds:
				modulate.a = clampf(1.0 - (_pt - debris_seconds) / 1.5, 0.0, 1.0)
				if _pt > debris_seconds + 1.5 and free_when_done:
					queue_free()
	if _steam_pulse and _state != State.COLLAPSE and _state != State.DEAD:
		var on: bool = _steam_want and fmod(_t, 6.0) < 1.5
		if on != _steam_on:
			_steam_on = on
			_steam.emitting = on
	PerfSection.end()


func _update_fx_mix(delta: float) -> void:
	var tgt: Dictionary = _states.get(str(_fx_stage), {})
	var f: float = clampf(delta * 9.0, 0.0, 1.0)
	for key: String in FX_KEYS:
		_fx_cur[key] = lerpf(float(_fx_cur.get(key, 1.0)), float(tgt.get(key, 1.0)), f)
	_lit_cur = _lit_cur.lerp(Color(String(tgt.get("litCol", "#29e0d0"))), f)


func _apply_shake() -> void:
	# 036c: в покое не дёргаем art каждый кадр (randf и запись позиции) — возвращаем только один раз.
	if _shake <= 0.0:
		if _art.position != offset_game_px:
			_art.position = offset_game_px
		return
	var off := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake
	_art.position = offset_game_px + off * _art.scale.x


## Неисправное мерцание: раз в 1/12 с слот, при hash < flick яркость x0.25.
func _flick_k(seed_i: int) -> float:
	var fl: float = float(_fx_cur.get("flick", 0.0))
	if fl <= 0.001:
		return 1.0
	var slot: int = int(_t * 12.0)
	var h: float = float(hash(Vector2i(slot, seed_i)) & 0xFFFF) / 65535.0
	return 0.25 if h < fl else 1.0


static func _pulse(t: float, period: float, phase: float = 0.0) -> float:
	return 0.5 + 0.5 * sin(TAU * t / maxf(period, 0.01) + phase)


func _set_alpha(sp: Sprite2D, a: float) -> void:
	sp.modulate = Color(1, 1, 1, clampf(a, 0.0, 1.0))
	sp.visible = a > 0.003


func _update_fx(delta: float) -> void:
	var m: Dictionary = _fx_cur
	var arcs_striking := _update_arcs(delta)
	if _glow != null:
		var g: Dictionary = _data["glow"]
		_glow_boost = 1.0 if arcs_striking else maxf(0.0, _glow_boost - delta * 8.0)
		var gmin: float = float(g.get("min", 0.2))
		var gmax: float = float(g.get("max", 0.55))
		var a: float = (gmin + (gmax - gmin) * _pulse(_t, float(g.get("period_s", 1.8)))
			+ _glow_boost * float(g.get("boost_on_arc", 0.35)))
		_set_alpha(_glow, a * float(m["glow"]) * _flick_k(1))
	if _tower != null:
		var td: Dictionary = _data["tower"]
		var tmin: float = float(td.get("min", 0.35))
		var tmax: float = float(td.get("max", 0.85))
		var ta: float = tmin + (tmax - tmin) * _pulse(_t, float(td.get("period_s", 2.2)), float(td.get("phase_rad", 0.0)))
		_set_alpha(_tower, ta * float(m["fx"]) * _flick_k(2))
	if _core != null:
		var cd: Dictionary = _data["core"]
		var ca: Array = cd.get("alpha", [0.25, 0.65])
		var cv: float = float(ca[0]) + (float(ca[1]) - float(ca[0])) * _pulse(_t, float(cd.get("period_s", 1.6)), float(cd.get("phase_rad", 0.0)))
		_set_alpha(_core, cv * float(m["fx"]) * _flick_k(3))
	if _plasma != null:
		var pd: Dictionary = _data["plasma"]
		_pl_left -= delta
		if _pl_left <= 0.0:
			var variants: Array = pd.get("variants", [])
			_pl_last = _pick_variant(variants.size(), _pl_last, bool(pd.get("no_repeat", true)))
			var iv: Array = pd.get("interval_ms", [90, 220])
			_pl_left = randf_range(float(iv[0]), float(iv[1])) / 1000.0
			_place(_plasma, String(variants[_pl_last]), _v2(pd.get("size_xy"), Vector2.ONE), _v2(pd.get("size_pivot")))
		var pa: Array = pd.get("alpha", [0.35, 0.7])
		var pv: float = float(pa[0]) + (float(pa[1]) - float(pa[0])) * _pulse(_t, float(pd.get("period_s", 1.4)))
		_set_alpha(_plasma, pv * float(m["fx"]) * _flick_k(4))
	if _flow != null:
		var fd: Dictionary = _data["flow"]
		_fl_left -= delta
		if _fl_left <= 0.0:
			var fvars: Array = fd.get("variants", [])
			_fl_last = _pick_variant(fvars.size(), _fl_last, bool(fd.get("no_repeat", true)))
			var fiv: Array = fd.get("interval_ms", [150, 260])
			_fl_left = randf_range(float(fiv[0]), float(fiv[1])) / 1000.0
			var fl: Array = fd.get("flicker", [0.8, 1.0])
			_fl_flick = randf_range(float(fl[0]), float(fl[1]))
			_place(_flow, String(fvars[_fl_last]), _v2(fd.get("size_xy"), Vector2.ONE), _v2(fd.get("size_pivot")))
		_set_alpha(_flow, float(fd.get("intensity", 0.65)) * _fl_flick * float(m["flow"]) * _flick_k(5))


func _pick_variant(count: int, last: int, no_repeat: bool) -> int:
	if count <= 1:
		return 0
	var i: int = randi() % count
	if no_repeat and i == last:
		i = (i + 1 + randi() % (count - 1)) % count
	return i


## Дуги: вариант не повторяется, показ duration, затем пауза (x множитель состояния), шанс двойного удара.
## Возвращает true, пока идёт разряд (подсвечивает свечение сферы).
func _update_arcs(delta: float) -> bool:
	if _arc == null:
		return false
	var ad: Dictionary = _data["arcs"]
	_arc_left -= delta
	var striking := _arc_mode == 1 or _arc_mode == 3
	if _arc_left <= 0.0:
		match _arc_mode:
			0:
				var variants: Array = ad.get("variants", [])
				_arc_last = _pick_variant(variants.size(), _arc_last, bool(ad.get("no_repeat", true)))
				var dur: Array = ad.get("duration_ms", [60, 120])
				_arc_dur = randf_range(float(dur[0]), float(dur[1])) / 1000.0
				var fl: Array = ad.get("flicker", [0.8, 1.0])
				_arc_flick = randf_range(float(fl[0]), float(fl[1]))
				_arc_double = randf() < float(ad.get("double_strike_chance", 0.0))
				var sc: float = float(ad.get("scale", 1.0))
				_place(_arc, String(variants[_arc_last]), Vector2.ONE * sc, _v2(ad.get("scale_pivot")))
				_arc_mode = 1
				_arc_left = _arc_dur
			1:
				if _arc_double:
					_arc_mode = 2
					_arc_left = float(ad.get("double_gap_ms", 40.0)) / 1000.0
				else:
					_arc_start_wait(ad)
			2:
				_arc_mode = 3
				_arc_left = _arc_dur * float(ad.get("double_len_factor", 0.6))
			3:
				_arc_start_wait(ad)
		striking = _arc_mode == 1 or _arc_mode == 3
	var a: float = 0.0
	if striking:
		a = float(ad.get("intensity", 1.0)) * _arc_flick * float(_fx_cur["arcs"]) * _flick_k(6)
	_set_alpha(_arc, a)
	return striking


func _arc_start_wait(ad: Dictionary) -> void:
	var p: Array = ad.get("pause_s", [0.3, 1.5])
	_arc_mode = 0
	_arc_left = randf_range(float(p[0]), float(p[1])) * maxf(float(_fx_cur.get("arcPause", 1.0)), 0.1)


## Красные индикаторы и огни основания/башни: радиальные пятна одним узлом, аддитивно.
func _draw_lights() -> void:
	if _light_list.is_empty():
		return
	var tex: Texture2D = _soft_tex()
	var m: Dictionary = _fx_cur
	var short: bool = _state == State.SHORT
	for l: Dictionary in _light_list:
		var i: int = int(l["i"])
		var a: float
		var col: Color
		if int(l["kind"]) == 0:
			var s: float = sin(PI * _t / float(l["period"]) + float(i) * PI * float(l["ph"]))
			var mn: float = float(l["min"])
			a = float(l["a"]) * (mn + (1.0 - mn) * s * s) * float(m["red"]) * _flick_k(10 + i)
			col = RED_COLOR
			if short:
				a *= _short_mult
		else:
			var k: float = 0.3 + 0.7 * _pulse(_t, float(l["period"]), float(i) * float(l["ph"]) if int(l["i"]) < 40 else float(l["ph"]))
			a = float(l["a"]) * k * float(m["lit"]) * _flick_k(30 + i)
			col = _lit_cur.lerp(REPAIR_COLOR, _repair_k)
			if short:
				a *= _short_mult
		if a <= 0.004:
			continue
		var r: float = float(l["r"])
		var p: Vector2 = l["pos"]
		_lights.draw_texture_rect(tex, Rect2(p.x - r, p.y - r, r * 2.0, r * 2.0), false, Color(col, clampf(a, 0.0, 1.0)))


# ---------------- разрушение ----------------

func _collapse() -> void:
	_state = State.COLLAPSE
	_pt = 0.0
	_shake = 0.0
	_art.position = offset_game_px
	_body.visible = false
	_prev.visible = false
	_body.material = null
	_fx.visible = false
	_lights.visible = false
	_steam.emitting = false
	_build_shards()
	_burst_dust(1.0)
	_smoke.emitting = _smoke_want
	if smoke_time > 0.0:
		get_tree().create_timer(smoke_time).timeout.connect(func() -> void:
			if is_instance_valid(_smoke):
				_smoke.emitting = false)
	else:
		_smoke.emitting = false
	destroyed.emit()


func _build_shards() -> void:
	var collapse: Dictionary = _data.get("collapse", {})
	var shard_dir: String = String(collapse.get("shard_dir", ""))
	var list: Array = collapse.get("shards", [])
	var order: Array[Dictionary] = []
	for e: Variant in list:
		var ed: Dictionary = e
		var path: String = art_dir + shard_dir + String(ed.get("name", "")) + ".webp"
		if not ResourceLoader.exists(path):
			continue
		var tex: Texture2D = load(path) as Texture2D
		var sp := Sprite2D.new()
		sp.texture = tex
		var rest: Vector2 = _v2(ed.get("pos")) + tex.get_size() * 0.5
		sp.position = rest
		_shard_layer.add_child(sp)
		order.append({"sp": sp, "rest": rest, "sort": rest.y + randf() * 54.0 * _k})
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["sort"]) > float(b["sort"]))
	var half := _tex_size * 0.5
	for i: int in order.size():
		var rest: Vector2 = order[i]["rest"]
		var dx: float = (rest.x - _origin.x) / half.x
		var dy: float = (rest.y - _origin.y) / half.y
		_shards.append({
			"sp": order[i]["sp"],
			"rest": rest,
			"keep": i < fragments_left,
			"d": randf() * 0.2,
			"vx": (dx * 60.0 * scatter + randf_range(-30.0, 30.0)) * _k,
			"vy": (-70.0 * scatter * (0.5 + randf()) + dy * 25.0) * _k,
			"w": (randf() - 0.5) * 5.0 * scatter,
			"ang": (randf() - 0.5) * 0.3,
			"dy": (3.0 + randf() * 3.5) * _k,
			"dark": 0.5 + randf() * 0.15,
		})


func _ease(x: float) -> float:
	return 1.0 - pow(1.0 - clampf(x, 0.0, 1.0), 3.0)


func _animate_collapse() -> void:
	var g: float = GRAVITY * _k
	for f: Dictionary in _shards:
		var sp: Sprite2D = f["sp"]
		var rest: Vector2 = f["rest"]
		var u: float = maxf(0.0, _pt - float(f["d"]))
		if f["keep"]:
			var e: float = _ease(u / 0.5)
			var kk: float = 1.0 - float(f["dark"]) * e
			sp.position = rest + Vector2(0.0, float(f["dy"]) * e)
			sp.rotation = float(f["ang"]) * e
			sp.modulate = Color(kk, kk, kk, 1.0)
		else:
			var al: float = 1.0 - clampf((u - 0.5) / 0.8, 0.0, 1.0)
			sp.position = rest + Vector2(float(f["vx"]) * u, float(f["vy"]) * u + 0.5 * g * u * u)
			sp.rotation = float(f["w"]) * u
			sp.modulate = Color(1, 1, 1, al)
			sp.visible = al > 0.0
