class_name BaseVisual
extends Node2D
## Вид центральной базы: основание (3 уровня) + модуль, 3 кадра по HP, посадка модуля, огни, энергоблоки L3,
## пар, дым, искры, огонь, подъём модуля при модернизации и гибель осколками.
## Все параметры и формулы взяты из студии анимации базы (base_fx_config.json), эффекты считаются в _draw
## замкнутыми формулами от времени, поэтому вид совпадает со студией. Ног у модуля нет (по договорённости).
## Координаты внутри: «спрайт основания» 1254x1254, центр ромба площадки FOOT лежит в начале координат узла.

signal landing_finished
signal collapse_finished

enum Mode { ALIVE, DYING, GONE }

const DIR := "res://assets/sprites/buildings/base/"
const GAME_DIR := DIR + "game/"
const CFG_PATH := DIR + "base_fx_config.json"
const FOOT := Vector2(630.0, 790.0)
const SPR_W := 1130.0
const SRC := 1254.0
const MOD_W := 1110.0
const MOD_H := 791.0
const CUT := 606.0
const MAX_LEVEL := 3
const HP_STATE1 := 0.6
const HP_STATE2 := 0.25
const FADE_S := 0.33
const STATE_SUFFIX: Array[String] = ["", "_60", "_25"]

## Ширина основания в игре (по самому широкому месту спрайта, 1130 px в исходнике).
@export var game_width_px: float = 138.0
## true: ширину берём из конфига студии (site.building_game_width_px).
@export var use_config_width: bool = true
@export var offset_game_px := Vector2.ZERO

var available: bool = false
var level: int = 1
var debug_attacked: bool = false

static var _cfg_cache: Dictionary = {}
static var _tex_cache: Dictionary = {}
static var _soft_tex: Texture2D
static var _steam_tex: Texture2D
static var _lin_tex: Texture2D
static var _scorch_tex: Texture2D
static var _beam_tex: Texture2D

var _cfg: Dictionary = {}
var _P: Dictionary = {}
var _pts: Dictionary = {}
var _mode: int = Mode.ALIVE
var _st: int = 0
var _sp: int = 0
var _sf: float = 0.0
var _clk: float = 0.0
var _atk_t: float = 0.0
var _E: Dictionary = {}

var _hold: bool = false
var _land_t: float = 99.0
var _land_emitted: bool = true
var _ls: Dictionary = {}

var _up_active: bool = false
var _up_from: int = 1
var _up_fin: float = 0.0
var _lift: float = 0.0
var _grow: float = 1.0

var _death_t: float = 0.0
var _shard_nodes: Array = []
var _shard_state: Array = []
var _shards_built: bool = false

var _art: Node2D
var _frame: Node2D
var _scorch: Sprite2D
var _base_prev: Sprite2D
var _base: Sprite2D
var _shadow: Sprite2D
var _n_idle: Node2D
var _a_idle: Node2D
var _a_beam: Node2D
var _mod_root: Node2D
var _mod_in: Node2D
var _mod_prev: Sprite2D
var _mod: Sprite2D
var _scan: Sprite2D
var _a_mod: Node2D
var _shard_layer: Node2D
var _n_parts: Node2D
var _a_parts: Node2D
var _k: float = 0.12

# 036c: кэш последних записанных значений — в покое не трогаем свойства/юниформы каждый кадр.
var _beam_redrawn: bool = false
var _parts_a_redrawn: bool = false
var _e_state: int = -1
var _c_mod_visible: int = -1
var _c_mod_pos := Vector2.INF
var _c_mod_scale := Vector2.INF
var _c_mod_a: float = -1.0
var _c_mod_z: int = -1
var _c_mod_in_pos := Vector2.INF
var _c_mod_alpha: float = -1.0
var _c_prev_alpha: float = -1.0
var _c_base_alpha: float = -1.0
var _c_base_prev_alpha: float = -1.0
var _c_grow_alpha: float = -1.0
var _c_art_pos := Vector2.INF
var _c_sh_c := Vector2.INF
var _c_sh_r := Vector2.INF
var _c_sh_a: float = -1.0
var _scan_param_on: bool = false


static func assets_available() -> bool:
	return FileAccess.file_exists(CFG_PATH) and ResourceLoader.exists(GAME_DIR + "base_l1.webp") and ResourceLoader.exists(GAME_DIR + "module_docked.webp")


# ---------------------------------------------------------------- публичный API

func set_level(new_level: int) -> void:
	level = clampi(new_level, 1, MAX_LEVEL)
	if available:
		_refresh_textures()


func set_health(current_health: float, maximum_health: float) -> void:
	set_health_ratio(current_health / maxf(maximum_health, 1.0))


func set_health_ratio(v: float) -> void:
	var s: int = 2 if v <= HP_STATE2 else (1 if v <= HP_STATE1 else 0)
	if s == _st:
		return
	_sp = _st
	_st = s
	_sf = 1.0
	if available:
		_refresh_textures()


## Модуль прячется до вызова play_landing() (новая игра).
func hold_module() -> void:
	_hold = true


func play_landing() -> void:
	_hold = false
	_land_t = 0.0
	_land_emitted = false


func set_landed() -> void:
	_hold = false
	_land_t = 99.0
	_land_emitted = true


## Любой урон: на несколько секунд красные индикаторы переходят на быстрый ритм.
func on_hit() -> void:
	_atk_t = 2.5


func is_dying() -> bool:
	return _mode != Mode.ALIVE


func repair_offset() -> Vector2:
	return Vector2(0.0, (_mod_off_y(level) + CUT * 0.5 - FOOT.y) * _k)


func begin_upgrade() -> void:
	_up_active = true
	_up_from = level
	_up_fin = 0.0
	_lift = 0.0
	_grow = 1.0


## p 0..1 — прогресс стройки, dur — её длительность, grow — видимость здания, которую вернула площадка.
func set_upgrade_progress(p: float, dur: float, grow: float) -> void:
	if not _up_active:
		return
	var ti: float = float(_P.get("upIntro", 0.4))
	var tl: float = float(_P.get("upLevel", 0.65))
	var tf: float = float(_P.get("upFinale", 0.4))
	var sm: float = ti + tl + tf
	if dur - sm < 0.3:
		var kk: float = maxf(0.2, (dur - 0.3) / sm)
		ti *= kk
		tf *= kk
	var t: float = clampf(p, 0.0, 1.0) * dur
	var intro: float = clampf(t / maxf(ti, 0.01), 0.0, 1.0)
	var fin: float = clampf((t - (dur - tf)) / maxf(tf, 0.01), 0.0, 1.0)
	_lift = float(_P.get("lift", 300.0)) * _ez(intro) * (1.0 - _ez(fin))
	_up_fin = _ez(fin)
	_grow = clampf(grow, 0.0, 1.0)


func end_upgrade() -> void:
	_up_active = false
	_lift = 0.0
	_up_fin = 0.0
	_grow = 1.0


func destroy() -> void:
	if not available or _mode != Mode.ALIVE:
		return
	_mode = Mode.DYING
	_death_t = 0.0
	_up_active = false
	_build_shards()


# ---------------------------------------------------------------- инициализация

func _ready() -> void:
	set_process(false)
	if not assets_available():
		return
	_cfg = _config()
	if _cfg.is_empty():
		return
	_read_params()
	if use_config_width:
		game_width_px = float(_c("site/building_game_width_px", game_width_px))
	_k = game_width_px / SPR_W
	_make_shared_textures()
	_build_nodes()
	available = true
	_refresh_textures()
	_apply_layout()
	_E = _state_mult()
	_ls = _land_state(_land_t)
	set_process(true)


static func _config() -> Dictionary:
	if not _cfg_cache.is_empty():
		return _cfg_cache
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG_PATH))
	if parsed is Dictionary:
		_cfg_cache = parsed as Dictionary
	return _cfg_cache


func _c(path: String, def: Variant) -> Variant:
	var cur: Variant = _cfg
	for part: String in path.split("/"):
		if cur is Dictionary and (cur as Dictionary).has(part):
			cur = (cur as Dictionary)[part]
		else:
			return def
	return cur


static func _tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	var t: Texture2D = null
	if ResourceLoader.exists(path):
		t = ResourceLoader.load(path) as Texture2D
	_tex_cache[path] = t
	return t


static func _vec(a: Variant, def: Vector2 = Vector2.ZERO) -> Vector2:
	if a is Array and (a as Array).size() >= 2:
		return Vector2(float((a as Array)[0]), float((a as Array)[1]))
	if a is Dictionary:
		return Vector2(float((a as Dictionary).get("x", def.x)), float((a as Dictionary).get("y", def.y)))
	return def


static func _vecs(a: Variant) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if a is Array:
		for item: Variant in (a as Array):
			out.append(_vec(item))
	return out


func _read_params() -> void:
	var p: Dictionary = {}
	p["tDesc"] = float(_c("landing/phases_s/descent", 2.8))
	p["tTouch"] = float(_c("landing/phases_s/touch", 0.35))
	p["tSink"] = float(_c("landing/phases_s/settle", 0.8))
	p["startH"] = float(_c("landing/start/height_px", 330.0))
	p["startS"] = float(_c("landing/start/scale", 1.11))
	p["bounce"] = float(_c("landing/touch/bounce_px", 8.0))
	p["shake"] = float(_c("landing/touch/shake_px", 6.0))
	p["sink"] = float(_c("landing/settle/sink_px", 70.0))
	p["thr"] = _vecs(_c("landing/thrusters/points", []))
	p["thrR"] = float(_c("landing/thrusters/radius_px", 130.0))
	p["thrA"] = float(_c("landing/thrusters/alpha", 1.25))
	p["flashR"] = float(_c("landing/flash/radius_px", 370.0))
	p["flashA"] = float(_c("landing/flash/alpha", 0.8))
	p["dustN"] = int(_c("landing/dust/count", 30))
	p["dustS"] = float(_c("landing/dust/size_px", 50.0))
	p["dustA"] = float(_c("landing/dust/alpha", 0.35))
	p["shA"] = float(_c("landing/shadow/alpha", 0.55))
	p["shRx"] = float(_c("landing/shadow/rx", 520.0))
	p["shRy"] = float(_c("landing/shadow/ry", 130.0))
	p["smile"] = _vec(_c("landing/smile_glow/point", []), Vector2(555.0, 520.0))
	p["smileA"] = float(_c("landing/smile_glow/alpha", 0.85))
	p["lightA"] = float(_c("idle/lights/brightness", 1.0))
	p["blinkHz"] = float(_c("idle/lights/blink_hz", 0.9))
	p["atkHz"] = float(_c("idle/lights/attack_hz", 5.0))
	p["blinkDim"] = float(_c("idle/lights/window_dim_depth", 0.6))
	p["enA"] = float(_c("idle/energy_l3/brightness", 0.9))
	p["modRed"] = _vecs(_c("idle/module_red_indicators", []))
	p["steamRate"] = float(_c("idle/steam/per_s_per_vent", 4.5))
	p["steamA"] = float(_c("idle/steam/alpha", 0.66))
	var sr: Variant = _c("idle/steam/radius_px", [14.0, 70.0])
	p["steamR0"] = float((sr as Array)[0]) if sr is Array else 14.0
	p["steamR1"] = float((sr as Array)[1]) if sr is Array else 70.0
	p["steamLife"] = float(_c("idle/steam/life_s", 1.6))
	p["steamRise"] = float(_c("idle/steam/rise_px_s", 70.0))
	p["steamWind"] = float(_c("idle/steam/wind_px_s", 12.0))
	p["scanEvery"] = float(_c("idle/scan/period_s", 9.0))
	p["scanA"] = float(_c("idle/scan/alpha", 0.5))
	p["lift"] = float(_c("upgrade_site/module/lift_px", 300.0))
	p["upGlow"] = float(_c("upgrade_site/module/glow_alpha", 0.8))
	p["upIntro"] = float(_c("upgrade_site/phases_s/intro", 0.4))
	p["upLevel"] = float(_c("upgrade_site/phases_s/level", 0.65))
	p["upFinale"] = float(_c("upgrade_site/phases_s/finale", 0.4))
	# состояния повреждений
	var sc: Dictionary = {}
	var sc_raw: Variant = _c("damage/state_multipliers", {})
	for i: int in 3:
		var d: Dictionary = {"lit": 1.0, "fx": 1.0, "arcs": 1.0, "red": 1.0, "flick": 0.0, "steam": 1.0, "smoke": 0.0, "scan": 1.0, "smile": 1.0, "spark": 0.0, "fire": 0.0}
		if sc_raw is Dictionary and (sc_raw as Dictionary).has(str(i)):
			var src: Dictionary = (sc_raw as Dictionary)[str(i)]
			for key: String in d.keys():
				d[key] = float(src.get(key, d[key]))
		sc[i] = d
	p["sc"] = sc
	p["smokeRate"] = float(_c("damage/smoke/rate_per_s_per_point", 3.0))
	p["smokeLife"] = float(_c("damage/smoke/life_s", 3.2))
	var smr: Variant = _c("damage/smoke/radius_px", [18.0, 125.0])
	p["smokeS0"] = float((smr as Array)[0]) if smr is Array else 18.0
	p["smokeS1"] = float((smr as Array)[1]) if smr is Array else 125.0
	p["smokeRise"] = float(_c("damage/smoke/rise_px_s", 90.0))
	p["smokeA"] = float(_c("damage/smoke/alpha", 0.65))
	p["wind"] = float(_c("damage/smoke/wind_px_s", 12.0))
	p["sparkRate"] = float(_c("damage/sparks/rate_per_s_per_point", 0.35))
	p["sparkN"] = int(_c("damage/sparks/count", 9))
	p["sparkSpeed"] = float(_c("damage/sparks/speed_px_s", 340.0))
	p["sparkG"] = float(_c("damage/sparks/gravity", 720.0))
	p["sparkLife"] = float(_c("damage/sparks/life_s", 0.55))
	p["fireRate"] = float(_c("damage/fire/rate_per_s", 16.0))
	p["fireLife"] = float(_c("damage/fire/life_s", 0.8))
	p["fireS"] = float(_c("damage/fire/size_px", 26.0))
	p["fireRise"] = float(_c("damage/fire/rise_px", 120.0))
	p["fireA"] = float(_c("damage/fire/alpha", 0.9))
	# гибель
	p["dDur"] = float(_c("damage/death/duration_s", 6.0))
	p["dShake"] = float(_c("damage/death/shake_px", 14.0))
	p["dShakeDecay"] = float(_c("damage/death/shake_decay", 4.5))
	p["dFly"] = float(_c("damage/death/motion/fly_s", 1.6))
	p["dFade"] = float(_c("damage/death/motion/fade_s", 1.2))
	p["dSpeed"] = float(_c("damage/death/motion/speed_px_s", 420.0))
	p["dModSpeed"] = float(_c("damage/death/motion/module_speed_mult", 1.15))
	p["dDrag"] = float(_c("damage/death/motion/drag", 1.6))
	p["dSpin"] = float(_c("damage/death/motion/spin_rad_s", 4.0))
	p["dPeakBase"] = float(_c("damage/death/motion/scale_peak/base", 1.35)) - 1.0
	p["dPeakMod"] = float(_c("damage/death/motion/scale_peak/module", 1.55)) - 1.0
	p["dUp"] = float(_c("damage/death/motion/module_up_bias", 0.25))
	p["dFlashA"] = float(_c("damage/death/flash/alpha", 1.0))
	p["dFlashT"] = float(_c("damage/death/flash/duration_s", 0.15))
	p["dFlashR"] = float(_c("damage/death/flash/radius_px", 900.0))
	p["dBallT"] = float(_c("damage/death/fireball/duration_s", 1.4))
	p["dBallA"] = float(_c("damage/death/fireball/alpha", 1.0))
	var br: Variant = _c("damage/death/fireball/radius_px", [140.0, 560.0])
	p["dBallR0"] = float((br as Array)[0]) if br is Array else 140.0
	p["dBallR1"] = float((br as Array)[1]) if br is Array else 560.0
	p["dWaveT"] = float(_c("damage/death/shockwave/duration_s", 0.8))
	var wr: Variant = _c("damage/death/shockwave/radius_px", [80.0, 860.0])
	p["dWaveR0"] = float((wr as Array)[0]) if wr is Array else 80.0
	p["dWaveR1"] = float((wr as Array)[1]) if wr is Array else 860.0
	p["dWaveK"] = float(_c("damage/death/shockwave/ellipse_ratio", 0.5))
	p["dSparks"] = int(_c("damage/death/sparks/count", 70))
	p["dSmokeN"] = int(_c("damage/death/smoke/puffs", 36))
	p["dSmokeLife"] = float(_c("damage/death/smoke/life_s", 3.6))
	var dsr: Variant = _c("damage/death/smoke/radius_px", [60.0, 250.0])
	p["dSmokeR0"] = float((dsr as Array)[0]) if dsr is Array else 60.0
	p["dSmokeR1"] = float((dsr as Array)[1]) if dsr is Array else 250.0
	p["dSmokeRise"] = float(_c("damage/death/smoke/rise_px_s", 70.0))
	p["dSmokeA"] = float(_c("damage/death/smoke/alpha", 0.85))
	p["dFireN"] = int(_c("damage/death/ruin_fires/spots", 6))
	p["dFireFrom"] = float(_c("damage/death/ruin_fires/from_s", 0.5))
	p["dFireK"] = float(_c("damage/death/ruin_fires/scale", 1.0))
	p["dScorchA"] = float(_c("damage/death/scorch/alpha", 0.6))
	p["dScorchIn"] = float(_c("damage/death/scorch/fade_in_s", 0.6))
	p["dScorchOut"] = float(_c("damage/death/scorch/fade_out_s", 1.5))
	_P = p
	# точки по уровням
	_pts = {}
	for lv: int in range(1, MAX_LEVEL + 1):
		var src_pts: Variant = _c("idle/points/%d" % lv, {})
		var d: Dictionary = {}
		for key: String in ["btn", "win", "panel", "vent", "amber", "red", "en"]:
			d[key] = _vecs((src_pts as Dictionary).get(key, [])) if src_pts is Dictionary else ([] as Array[Vector2])
		var em: Array = []
		var em_src: Variant = _c("damage/smoke/emitters_px_base_sprite/%d" % lv, [])
		if em_src is Array:
			for e: Variant in (em_src as Array):
				if e is Dictionary:
					em.append({"p": _vec(e), "s": int((e as Dictionary).get("s", 2))})
		d["em"] = em
		var fr: Array = []
		var fr_src: Variant = _c("damage/fire/points/%d" % lv, [])
		if fr_src is Array:
			for e: Variant in (fr_src as Array):
				if e is Dictionary:
					fr.append({"p": _vec(e), "s": int((e as Dictionary).get("s", 2))})
		d["fire"] = fr
		var dead60: Variant = _c("damage/dead_by_state/%d/60" % lv, {})
		var dead25: Variant = _c("damage/dead_by_state/%d/25" % lv, {})
		d["dead"] = [{"win": [], "panel": false}, _dead_entry(dead60), _dead_entry(dead25)]
		_pts[lv] = d


static func _dead_entry(v: Variant) -> Dictionary:
	var wins: Array = []
	var panel: bool = false
	if v is Dictionary:
		for i: Variant in ((v as Dictionary).get("dead_windows", []) as Array):
			wins.append(int(i))
		panel = bool((v as Dictionary).get("dead_panel", false))
	return {"win": wins, "panel": panel}


func _make_shared_textures() -> void:
	if _soft_tex == null:
		_soft_tex = _radial(PackedFloat32Array([0.0, 0.2, 0.4, 0.65, 0.85, 1.0]), PackedFloat32Array([1.0, 0.62, 0.3, 0.1, 0.02, 0.0]))
		_steam_tex = _radial(PackedFloat32Array([0.0, 0.45, 1.0]), PackedFloat32Array([1.0, 0.55, 0.0]))
		_lin_tex = _radial(PackedFloat32Array([0.0, 1.0]), PackedFloat32Array([1.0, 0.0]))
		_scorch_tex = _radial(PackedFloat32Array([0.0, 0.6, 1.0]), PackedFloat32Array([1.0, 0.75, 0.0]))
		var img: Image = Image.create(64, 128, false, Image.FORMAT_RGBA8)
		for y: int in 128:
			var v: float = float(y) / 127.0
			var va: float = 1.0 if v < 0.25 else clampf(1.0 - (v - 0.25) / 0.75, 0.0, 1.0)
			for x: int in 64:
				var u: float = float(x) / 63.0
				var ha: float = clampf(u / 0.3, 0.0, 1.0) * clampf((1.0 - u) / 0.3, 0.0, 1.0)
				img.set_pixel(x, y, Color(1, 1, 1, va * ha))
		_beam_tex = ImageTexture.create_from_image(img)


static func _radial(offsets: PackedFloat32Array, alphas: PackedFloat32Array) -> GradientTexture2D:
	var g: Gradient = Gradient.new()
	var cols: PackedColorArray = PackedColorArray()
	for a: float in alphas:
		cols.append(Color(1, 1, 1, a))
	g.offsets = offsets
	g.colors = cols
	var t: GradientTexture2D = GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 128
	t.height = 128
	return t


func _additive() -> CanvasItemMaterial:
	var m: CanvasItemMaterial = CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m


func _layer(parent: Node, cb: Callable, add: bool) -> Node2D:
	var n: Node2D = Node2D.new()
	if add:
		n.material = _additive()
	parent.add_child(n)
	n.draw.connect(cb.bind(n))
	return n


func _sprite(parent: Node) -> Sprite2D:
	var s: Sprite2D = Sprite2D.new()
	s.centered = false
	parent.add_child(s)
	return s


func _build_nodes() -> void:
	_art = Node2D.new()
	add_child(_art)
	_frame = Node2D.new()
	_art.add_child(_frame)
	_scorch = Sprite2D.new()
	_scorch.texture = _scorch_tex
	_scorch.position = FOOT
	_scorch.modulate = Color(0.04, 0.03, 0.02, 0.0)
	_scorch.scale = Vector2(560.0 * 2.0 / 128.0, 280.0 * 2.0 / 128.0)
	_frame.add_child(_scorch)
	_base_prev = _sprite(_frame)
	_base = _sprite(_frame)
	_shadow = _sprite(_frame)
	var sh: Shader = Shader.new()
	sh.code = "shader_type canvas_item;\nuniform vec2 c = vec2(0.5);\nuniform vec2 r = vec2(0.4, 0.1);\nuniform float a = 0.5;\nvoid fragment() {\n\tvec4 t = texture(TEXTURE, UV);\n\tfloat d = length((UV - c) / r);\n\tfloat m = d < 0.6 ? 1.0 - 0.3 * d / 0.6 : 0.7 * (1.0 - (d - 0.6) / 0.4);\n\tm = clamp(m, 0.0, 1.0) * float(d < 1.0);\n\tCOLOR = vec4(0.0, 0.0, 0.0, t.a * a * m);\n}\n"
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sh
	_shadow.material = sm
	_n_idle = _layer(_frame, _draw_idle_n, false)
	_a_idle = _layer(_frame, _draw_idle_a, true)
	_a_beam = _layer(_frame, _draw_beam, true)
	_mod_root = Node2D.new()
	_frame.add_child(_mod_root)
	_mod_in = Node2D.new()
	_mod_root.add_child(_mod_in)
	_mod_prev = _sprite(_mod_in)
	_mod = _sprite(_mod_in)
	_scan = _sprite(_mod_in)
	var scan_sh: Shader = Shader.new()
	scan_sh.code = "shader_type canvas_item;\nrender_mode blend_add;\nuniform float bx = 0.0;\nuniform float bw = 0.05;\nuniform float al = 0.0;\nvoid fragment() {\n\tfloat m = texture(TEXTURE, UV).a;\n\tfloat band = max(0.0, 1.0 - abs(UV.x - bx) / bw);\n\tCOLOR = vec4(0.745, 1.0, 1.0, m * al * band);\n}\n"
	var scm: ShaderMaterial = ShaderMaterial.new()
	scm.shader = scan_sh
	_scan.material = scm
	scm.set_shader_parameter("bw", 60.0 / MOD_W)
	_scan.texture = _tex(GAME_DIR + "module_smile_mask.webp")
	_a_mod = _layer(_mod_in, _draw_mod_a, true)
	_shard_layer = Node2D.new()
	_frame.add_child(_shard_layer)
	_n_parts = _layer(_frame, _draw_parts_n, false)
	_a_parts = _layer(_frame, _draw_parts_a, true)


func _apply_layout() -> void:
	_frame.scale = Vector2(_k, _k)
	_frame.position = -FOOT * _k + offset_game_px


func _fit(s: Sprite2D, w: float, h: float) -> void:
	if s.texture != null:
		s.scale = Vector2(w / float(s.texture.get_width()), h / float(s.texture.get_height()))


func _base_tex(lv: int, st: int) -> Texture2D:
	return _tex("%sbase_l%d%s.webp" % [GAME_DIR, clampi(lv, 1, MAX_LEVEL), STATE_SUFFIX[clampi(st, 0, 2)]])


func _mod_tex(st: int) -> Texture2D:
	return _tex("%smodule_docked%s.webp" % [GAME_DIR, STATE_SUFFIX[clampi(st, 0, 2)]])


func _refresh_textures() -> void:
	_base.texture = _base_tex(level, _st)
	_base_prev.texture = _base_tex(level, _sp)
	_shadow.texture = _base.texture
	for s: Sprite2D in [_base, _base_prev, _shadow]:
		_fit(s, SRC, SRC)
	_mod.texture = _mod_tex(_st)
	_mod_prev.texture = _mod_tex(_sp)
	for s2: Sprite2D in [_mod, _mod_prev, _scan]:
		_fit(s2, MOD_W, MOD_H)


# ---------------------------------------------------------------- вспомогательное

static func _h(n: float) -> float:
	var x: float = sin(n * 127.1 + 311.7) * 43758.5453
	return x - floor(x)


static func _ez(u: float) -> float:
	return 1.0 - pow(1.0 - u, 3.0)


static func _eio(u: float) -> float:
	return 2.0 * u * u if u < 0.5 else 1.0 - 2.0 * (1.0 - u) * (1.0 - u)


static func _cl(x: float) -> float:
	return clampf(x, 0.0, 1.0)


func _mod_off_y(lv: int) -> float:
	var o: Variant = _c("module_offset_from_base_topleft/%d" % clampi(lv, 1, MAX_LEVEL), [72.0, -329.0])
	return float((o as Array)[1]) if o is Array else -329.0


func _mod_x() -> float:
	var o: Variant = _c("module_offset_from_base_topleft/%d" % level, [72.0, -329.0])
	return float((o as Array)[0]) if o is Array else 72.0


func _cur_off_y() -> float:
	if _up_active:
		return lerpf(_mod_off_y(_up_from), _mod_off_y(level), _up_fin)
	return _mod_off_y(level)


func _glow(node: Node2D, pos: Vector2, r: float, a: float, col: Color) -> void:
	if a <= 0.003:
		return
	node.draw_texture_rect(_soft_tex, Rect2(pos - Vector2(r, r), Vector2(r * 2.0, r * 2.0)), false, Color(col.r, col.g, col.b, minf(a, 1.0)))


func _line_w(w: float) -> float:
	return maxf(w, 0.9 / _k)


func _lights() -> Dictionary:
	return _pts[clampi(level, 1, MAX_LEVEL)] as Dictionary


func _fk(k: float) -> float:
	var fl: float = float(_E.get("flick", 0.0))
	if fl > 0.0 and _h(floorf(_clk * 12.0) + k * 31.0) < fl:
		return 0.25
	return 1.0


func _state_mult() -> Dictionary:
	var a: Dictionary = (_P["sc"] as Dictionary)[_sp]
	var b: Dictionary = (_P["sc"] as Dictionary)[_st]
	var k: float = 1.0 - _sf
	var o: Dictionary = {}
	for key: String in b.keys():
		o[key] = float(a[key]) + (float(b[key]) - float(a[key])) * k
	return o


func _land_state(t: float) -> Dictionary:
	var a: float = float(_P.tDesc)
	var b: float = a + float(_P.tTouch)
	var c: float = b + float(_P.tSink)
	var o: Dictionary = {"oy": 0.0, "sc": 1.0, "al": 1.0, "prox": 1.0, "thr": 0.0, "flash": 0.0, "smile": 0.0, "age": -1.0, "sk": 0.0}
	var sink: float = float(_P.sink)
	if t < a:
		var u: float = t / a
		var e: float = _ez(u)
		o.oy = -float(_P.startH) * (1.0 - e) - sink
		o.sc = 1.0 + (float(_P.startS) - 1.0) * (1.0 - e)
		o.al = minf(1.0, u * 4.0)
		o.prox = e
		o.thr = 1.0 - 0.6 * e
	else:
		var age: float = t - a
		o.oy = -sink
		o.age = age
		o.flash = maxf(0.0, 1.0 - age / 0.5)
		o.thr = maxf(0.0, 0.4 * (1.0 - age / float(_P.tTouch)))
		if t < b:
			o.oy += float(_P.bounce) * sin(PI * (t - a) / float(_P.tTouch))
		else:
			var w: float = _eio(minf(1.0, (t - b) / float(_P.tSink)))
			o.oy = -sink * (1.0 - w)
			o.thr = 0.0
		if t >= c:
			o.smile = minf(1.0, (t - c) / 0.6) * (0.7 + 0.3 * sin((t - c) * 2.2))
		o.sk = float(_P.shake) * exp(-age * 6.0)
	return o


# ---------------------------------------------------------------- кадр

func _process(delta: float) -> void:
	PerfSection.begin("база")
	if not available:
		PerfSection.end()
		return
	_clk += delta
	_atk_t = maxf(_atk_t - delta, 0.0)
	if _sf > 0.0:
		_sf = maxf(_sf - delta / FADE_S, 0.0)
	if _sf > 0.0:
		_E = _state_mult()
	elif _e_state != _st:
		_E = _state_mult()
		_e_state = _st
	if _mode == Mode.DYING:
		_death_t += delta
		_update_death()
		if _death_t >= float(_P.dDur):
			_mode = Mode.GONE
			visible = false
			set_process(false)
			collapse_finished.emit()
	elif _mode == Mode.ALIVE:
		_update_alive(delta)
	_n_idle.queue_redraw()
	_a_idle.queue_redraw()
	_a_mod.queue_redraw()
	_n_parts.queue_redraw()
	# 036c: луч апгрейда и слой огня/искр перерисовываем, только когда им есть что рисовать (и один раз на очистку).
	var beam_on: bool = _mode == Mode.ALIVE and _up_active and _lift / maxf(float(_P.get("lift", 300.0)), 1.0) > 0.01
	if beam_on or _beam_redrawn:
		_a_beam.queue_redraw()
	_beam_redrawn = beam_on
	var parts_a_on: bool = _mode == Mode.DYING or float(_E.get("fire", 0.0)) > 0.01 or float(_E.get("spark", 0.0)) > 0.01
	if parts_a_on or _parts_a_redrawn:
		_a_parts.queue_redraw()
	_parts_a_redrawn = parts_a_on
	PerfSection.end()


func _update_alive(delta: float) -> void:
	if not _hold:
		_land_t += delta
	_ls = _land_state(_land_t) if not _hold else {"oy": 0.0, "sc": 1.0, "al": 0.0, "prox": 0.0, "thr": 0.0, "flash": 0.0, "smile": 0.0, "age": -1.0, "sk": 0.0}
	if not _hold and not _land_emitted and _land_t >= float(_P.tDesc) + float(_P.tTouch) + float(_P.tSink):
		_land_emitted = true
		landing_finished.emit()
	var lf: float = _lift / maxf(float(_P.lift), 1.0)
	var off_y: float = _cur_off_y()
	var m_top: float = off_y + float(_ls.oy) - _lift
	var cx: float = _mod_x() + MOD_W * 0.5
	var vis: int = 0 if _hold else 1
	if vis != _c_mod_visible:
		_c_mod_visible = vis
		_mod_root.visible = not _hold
	var mod_pos := Vector2(cx, m_top + MOD_H * 0.4)
	if mod_pos != _c_mod_pos:
		_c_mod_pos = mod_pos
		_mod_root.position = mod_pos
	var mod_sc := Vector2(float(_ls.sc), float(_ls.sc))
	if mod_sc != _c_mod_scale:
		_c_mod_scale = mod_sc
		_mod_root.scale = mod_sc
	var mod_a: float = float(_ls.al)
	if mod_a != _c_mod_a:
		_c_mod_a = mod_a
		_mod_root.modulate.a = mod_a
	var mod_z: int = 15 if _up_active else 0
	if mod_z != _c_mod_z:
		_c_mod_z = mod_z
		_mod_root.z_index = mod_z
	var mod_in_pos := Vector2(-MOD_W * 0.5, -MOD_H * 0.4)
	if mod_in_pos != _c_mod_in_pos:
		_c_mod_in_pos = mod_in_pos
		_mod_in.position = mod_in_pos
	var mod_alpha: float = 1.0 - _sf
	if mod_alpha != _c_mod_alpha:
		_c_mod_alpha = mod_alpha
		_mod.modulate.a = mod_alpha
	var prev_alpha: float = 1.0 if _sf > 0.0 else 0.0
	if prev_alpha != _c_prev_alpha:
		_c_prev_alpha = prev_alpha
		_mod_prev.modulate.a = prev_alpha
	var base_alpha: float = (1.0 - _sf) * _grow
	if base_alpha != _c_base_alpha:
		_c_base_alpha = base_alpha
		_base.modulate.a = base_alpha
	var base_prev_alpha: float = _grow if _sf > 0.0 else 0.0
	if base_prev_alpha != _c_base_prev_alpha:
		_c_base_prev_alpha = base_prev_alpha
		_base_prev.modulate.a = base_prev_alpha
	if _grow != _c_grow_alpha:
		_c_grow_alpha = _grow
		_n_idle.modulate.a = _grow
		_a_idle.modulate.a = _grow
		_n_parts.modulate.a = _grow
		_a_parts.modulate.a = _grow
	# тень на основании
	var q: float = maxf(0.0, float(_ls.prox))
	var sh_a: float = float(_P.shA) * (0.35 + 0.65 * q) * float(_ls.al) * (1.0 - 0.6 * lf)
	var shk: float = 1.0 + 0.35 * (1.0 - q) + 0.5 * lf
	var sh_c := Vector2((_mod_x() + MOD_W * 0.5) / SRC, (off_y + CUT - 60.0) / SRC)
	var sh_r := Vector2(float(_P.shRx) * shk / SRC, float(_P.shRy) * shk / SRC)
	var sh_alpha: float = sh_a * _grow
	if sh_c != _c_sh_c or sh_r != _c_sh_r or sh_alpha != _c_sh_a:
		_c_sh_c = sh_c
		_c_sh_r = sh_r
		_c_sh_a = sh_alpha
		var sm: ShaderMaterial = _shadow.material as ShaderMaterial
		sm.set_shader_parameter("c", sh_c)
		sm.set_shader_parameter("r", sh_r)
		sm.set_shader_parameter("a", sh_alpha)
	# скан по «улыбке»: в паузе (al = 0) юниформы не пишем
	var ph: float = fposmod(_clk, float(_P.scanEvery)) / 0.9
	var scan_al: float = 0.0
	if ph < 1.0 and not _hold:
		scan_al = minf(1.0, float(_P.scanA) * 1.6 * float(_E.scan)) * sin(PI * ph)
	if scan_al > 0.0:
		var scm: ShaderMaterial = _scan.material as ShaderMaterial
		scm.set_shader_parameter("al", scan_al)
		scm.set_shader_parameter("bx", (380.0 + 350.0 * ph) / MOD_W)
		_scan_param_on = true
	elif _scan_param_on:
		_scan_param_on = false
		var scm2: ShaderMaterial = _scan.material as ShaderMaterial
		scm2.set_shader_parameter("al", 0.0)
	# тряска посадки (затухает за ~2 с; дальше меньше 0.0001 px — не пишем)
	var sk: float = float(_ls.sk)
	var age: float = float(_ls.age)
	var art_pos := Vector2.ZERO
	if age >= 0.0 and age < 2.0:
		art_pos = Vector2(sk * sin(age * 60.0), sk * cos(age * 47.0)) * _k
	if art_pos != _c_art_pos:
		_c_art_pos = art_pos
		_art.position = art_pos


# ---------------------------------------------------------------- рисование: огни

func _draw_idle_n(node: Node2D) -> void:
	if not available or _mode != Mode.ALIVE:
		return
	var P: Dictionary = _lights()
	var dead: Dictionary = (P["dead"] as Array)[_st] as Dictionary
	var dim: float = float(_P.blinkDim)
	var lit: float = float(_E.lit)
	var wins: Array = P["win"]
	for i: int in wins.size():
		if (dead["win"] as Array).has(i):
			continue
		var p: Vector2 = wins[i]
		var f: float = pow(maxf(0.0, sin((_clk * float(_P.blinkHz) * 1.4 - float(i) * 0.55) * 2.0)), 0.6)
		var a: float = minf(0.9, 0.42 * dim * lit * (1.0 - f) + (0.55 if _fk(30.0 + float(i)) < 1.0 else 0.0))
		node.draw_rect(Rect2(p.x - 32.0, p.y - 19.0, 64.0, 38.0), Color(4.0 / 255.0, 16.0 / 255.0, 22.0 / 255.0, a))
	var panels: Array = P["panel"]
	if not bool(dead["panel"]):
		for p2: Vector2 in panels:
			var f2: float = 0.5 + 0.5 * sin(_clk * float(_P.blinkHz) * 2.2)
			var a2: float = minf(0.9, 0.3 * dim * lit * (1.0 - f2) + (0.55 if _fk(50.0) < 1.0 else 0.0))
			node.draw_rect(Rect2(p2.x - 74.0, p2.y - 23.0, 148.0, 46.0), Color(4.0 / 255.0, 16.0 / 255.0, 22.0 / 255.0, a2))


func _draw_idle_a(node: Node2D) -> void:
	if not available or _mode != Mode.ALIVE:
		return
	var P: Dictionary = _lights()
	var A: float = float(_P.lightA)
	var atk: bool = debug_attacked or _atk_t > 0.0
	var hz: float = float(_P.atkHz) if atk else float(_P.blinkHz)
	var red: float = float(_E.red)
	var btn: Array = P["btn"]
	for i: int in btn.size():
		var pu: float = (1.0 if sin(_clk * hz * TAU) > 0.0 else 0.12) if atk else 0.55 + 0.45 * sin(_clk * hz * TAU + float(i) * 1.7)
		_glow(node, btn[i], 42.0, 0.6 * pu * A * red * _fk(float(i)), Color(1.0, 0.235, 0.196))
	var amber: Array = P["amber"]
	for i: int in amber.size():
		var p: Vector2 = amber[i]
		var a: float = _clk * (9.0 if atk else 3.0) + float(i) * 3.1
		var pu2: float = (1.0 if sin(_clk * hz * TAU) > 0.0 else 0.2) if atk else 0.6 + 0.4 * sin(_clk * 2.0)
		_glow(node, p, 70.0, 0.45 * pu2 * A * red * _fk(10.0 + float(i)), Color(1.0, 0.667, 0.157))
		_glow(node, p + Vector2(cos(a) * 14.0, sin(a) * 8.0), 34.0, 0.8 * A * red * (0.5 + 0.5 * cos(a)), Color(1.0, 0.824, 0.353))
	var reds: Array = P["red"]
	for i: int in reds.size():
		var on: float = 1.0 if sin(_clk * hz * TAU + float(i % 2) * PI) > 0.0 else 0.15
		_glow(node, reds[i], 46.0, 0.75 * on * A * red * _fk(20.0 + float(i)), Color(1.0, 0.196, 0.157))
	var en: Array = P["en"]
	if en.size() >= 8:
		var enA: float = float(_P.enA) * float(_E.fx)
		var arcs: float = float(_E.arcs)
		for ch: int in 2:
			var o: int = ch * 4
			var u: float = fposmod(_clk * 0.55 + float(ch) * 0.3, 1.3)
			for i: int in 4:
				var a3: float = maxf(0.0, 1.0 - absf(float(i) / 3.0 - u) * 2.4)
				_glow(node, en[o + i], 80.0, enA * (0.12 + 0.55 * a3), Color(0.275, 0.902, 1.0))
			if fposmod(_clk * 0.9 + float(ch) * 0.37, 1.0) < 0.45 * minf(1.0, arcs):
				var n: float = floorf(_clk * 18.0)
				var i0: int = int(floorf(_h(n + float(ch)) * 2.0))
				var j0: int = mini(3, i0 + 1 + int(floorf(_h(n * 5.0 + float(ch)) * 2.0)))
				var pa: Vector2 = en[o + i0]
				var pb: Vector2 = en[o + j0]
				var pts: PackedVector2Array = PackedVector2Array([pa])
				for s: int in range(1, 8):
					var f: float = float(s) / 8.0
					pts.append(pa + (pb - pa) * f + Vector2((_h(n * 7.0 + float(s) + float(ch)) - 0.5) * 56.0, (_h(n * 3.0 + float(s)) - 0.5) * 34.0))
				pts.append(pb)
				node.draw_polyline(pts, Color(0.275, 0.902, 1.0, 0.3), _line_w(16.0), true)
				node.draw_polyline(pts, Color(0.275, 0.902, 1.0, 0.7), _line_w(7.0), true)
				node.draw_polyline(pts, Color(0.92, 1.0, 1.0, 1.0), _line_w(3.0), true)
				_glow(node, pb, 60.0, 0.8, Color(0.59, 0.96, 1.0))
				_glow(node, pa, 60.0, 0.8, Color(0.59, 0.96, 1.0))


func _draw_beam(node: Node2D) -> void:
	if not available or _mode != Mode.ALIVE or not _up_active:
		return
	var lf: float = _lift / maxf(float(_P.lift), 1.0)
	if lf <= 0.01:
		return
	var m_top: float = _cur_off_y() + float(_ls.oy) - _lift
	var cx: float = _mod_x() + MOD_W * 0.5
	node.draw_texture_rect(_beam_tex, Rect2(cx - 210.0, m_top + CUT - 250.0, 420.0, 1000.0), false, Color(0.314, 0.882, 1.0, minf(1.0, 0.4 * lf * float(_P.upGlow))))


func _draw_mod_a(node: Node2D) -> void:
	if not available or _mode != Mode.ALIVE or _hold:
		return
	var s: Dictionary = _ls
	var lf: float = _lift / maxf(float(_P.lift), 1.0)
	for p: Vector2 in (_P["thr"] as Array):
		_glow(node, p, float(_P.thrR), float(_P.thrA) * float(s.thr) * (0.85 + 0.15 * sin(_clk * 40.0 + p.x)), Color(0.353, 0.863, 1.0))
	_glow(node, _P["smile"] as Vector2, 160.0, float(_P.smileA) * float(s.smile) * float(_E.smile), Color(0.314, 0.902, 1.0))
	if float(s.age) >= 0.0 and not _up_active:
		_glow(node, Vector2(MOD_W * 0.5, CUT + 20.0), float(_P.flashR), float(_P.flashA) * float(s.flash), Color(0.667, 0.941, 1.0))
	if _up_active and lf > 0.01:
		_glow(node, Vector2(MOD_W * 0.5, CUT + 10.0), 300.0, 0.7 * float(_P.upGlow) * lf * (0.8 + 0.2 * sin(_clk * 6.0)), Color(0.235, 0.863, 1.0))
	var atk: bool = debug_attacked or _atk_t > 0.0
	var hz: float = float(_P.atkHz) if atk else float(_P.blinkHz)
	var mr: Array = _P["modRed"]
	for i: int in mr.size():
		var pu: float = (1.0 if sin(_clk * hz * TAU) > 0.0 else 0.12) if atk else 0.5 + 0.5 * sin(_clk * hz * TAU + float(i) * 1.4)
		_glow(node, mr[i], 26.0 if i > 0 else 42.0, 0.6 * pu * float(_P.lightA) * float(_E.red) * _fk(40.0 + float(i)), Color(1.0, 0.235, 0.196))


# ---------------------------------------------------------------- рисование: пар, дым, искры, огонь

func _draw_parts_n(node: Node2D) -> void:
	if not available:
		return
	if _mode == Mode.ALIVE:
		_draw_steam(node)
		_draw_smoke(node)
	elif _mode == Mode.DYING:
		_draw_death_n(node)


func _draw_parts_a(node: Node2D) -> void:
	if not available:
		return
	if _mode == Mode.ALIVE:
		_draw_fire_and_sparks(node)
	elif _mode == Mode.DYING:
		_draw_death_a(node)


func _active(e: Dictionary) -> bool:
	var s: int = int(e["s"])
	return _st >= s or (_sf > 0.0 and _sp >= s)


func _draw_steam(node: Node2D) -> void:
	var vents: Array = _lights()["vent"]
	var r: float = float(_P.steamRate)
	var life: float = float(_P.steamLife)
	var per: float = 6.0
	var steam: float = float(_E.steam)
	var n: int = int(floorf(1.38 * 3.0 * r * minf(2.0, steam)))
	var al: float = minf(1.0, float(_P.steamA) * minf(1.4, steam))
	var r0: float = float(_P.steamR0)
	var r1: float = float(_P.steamR1)
	var t: float = _clk
	for v: int in vents.size():
		var p: Vector2 = vents[v]
		var off: float = fposmod((0.848 - float(v) * 2.1) / 6.283 * per, per)
		var cy0: int = int(floorf(t / per)) - 1
		for cy: int in [cy0, cy0 + 1]:
			var st: float = float(cy) * per + off
			for j: int in n:
				var sd: float = float(cy) * 977.0 + float(v) * 131.0 + float(j)
				var tb: float = st + float(j) / (3.0 * r) + _h(sd) * 0.05
				var age: float = t - tb
				var l: float = life * (0.8 + 0.45 * _h(sd + 0.3))
				if age < 0.0 or age > l:
					continue
				var u: float = age / l
				var rad: float = r0 + (r1 - r0) * pow(u, 0.7)
				var a: float = al * (u / 0.12 if u < 0.12 else pow((1.0 - u) / 0.88, 1.4))
				if a < 0.004:
					continue
				var x: float = p.x + (_h(sd + 1.1) - 0.5) * 8.0 + (float(_P.steamWind) * (0.4 + 0.8 * _h(sd + 2.2)) + (_h(sd + 3.3) - 0.5) * 18.0) * age
				var y: float = p.y - float(_P.steamRise) * (0.7 + 0.55 * _h(sd + 4.4)) * age
				node.draw_texture_rect(_steam_tex, Rect2(x - rad, y - rad, rad * 2.0, rad * 2.0), false, Color(0.925, 0.953, 0.969, minf(1.0, a)))


func _draw_smoke(node: Node2D) -> void:
	var sm: float = float(_E.smoke)
	if sm <= 0.0:
		return
	var L: float = float(_P.smokeLife)
	var n: int = int(ceilf(float(_P.smokeRate) * L))
	var em: Array = _lights()["em"]
	for i: int in em.size():
		var e: Dictionary = em[i]
		if not _active(e):
			continue
		var ep: Vector2 = e["p"]
		for j: int in n:
			var ph: float = _clk + float(j) * L / float(n) + float(i) * 0.37
			var sd: float = floorf(ph / L) * 977.0 + float(i) * 131.0 + float(j) + 500.0
			if _h(sd + 9.0) >= minf(1.0, sm):
				continue
			var u: float = fposmod(ph, L) / L
			var rad: float = float(_P.smokeS0) + (float(_P.smokeS1) - float(_P.smokeS0)) * pow(u, 0.7)
			var a: float = float(_P.smokeA) * (u / 0.12 if u < 0.12 else pow((1.0 - u) / 0.88, 1.4))
			if a < 0.004:
				continue
			var x: float = ep.x + (_h(sd + 1.1) - 0.5) * 8.0 + (float(_P.wind) * (0.4 + 0.8 * _h(sd + 2.2)) + (_h(sd + 3.3) - 0.5) * 18.0) * u * L
			var y: float = ep.y - float(_P.smokeRise) * (0.7 + 0.55 * _h(sd + 4.4)) * u * L
			node.draw_texture_rect(_steam_tex, Rect2(x - rad, y - rad, rad * 2.0, rad * 2.0), false, Color(0.361, 0.353, 0.376, minf(1.0, a)))


func _draw_fire_and_sparks(node: Node2D) -> void:
	var P: Dictionary = _lights()
	var fk: float = float(_E.fire)
	if fk > 0.01:
		var fr: Array = P["fire"]
		for i: int in fr.size():
			var e: Dictionary = fr[i]
			if _active(e):
				_fire_fx(node, e["p"], minf(1.5, fk), _clk, float(i + 1))
	var spk: float = float(_E.spark)
	if spk > 0.01 and float(_P.sparkRate) > 0.0:
		var em: Array = P["em"]
		for i: int in em.size():
			var e2: Dictionary = em[i]
			if not _active(e2):
				continue
			var ls: float = (1.0 / float(_P.sparkRate)) / maxf(0.25, spk) * (0.7 + 0.6 * _h(float(i) + 7.0))
			var t2: float = _clk + float(i) * 1.37
			var cyc: float = floorf(t2 / ls)
			var age: float = t2 - cyc * ls
			if age > float(_P.sparkLife) + 0.12:
				continue
			var sd: float = cyc * 131.0 + float(i) * 977.0
			if _h(sd + 3.0) > 0.35 + spk * 0.5:
				continue
			_spark_fx(node, e2["p"], age, sd, int(_P.sparkN), float(_P.sparkSpeed), 1.55, -PI * 0.5)


func _fire_fx(node: Node2D, pos: Vector2, k: float, t: float, salt: float) -> void:
	var L: float = float(_P.fireLife)
	var n: int = int(ceilf(float(_P.fireRate) * L))
	var size: float = float(_P.fireS)
	_glow(node, pos + Vector2(0.0, -6.0), size * 3.4, 0.55 * minf(1.0, k) * (0.8 + 0.2 * sin(t * 17.0 + salt * 3.0)), Color(1.0, 0.51, 0.157))
	for j: int in n:
		var ph: float = t + float(j) * L / float(n) + salt * 0.31
		var u: float = fposmod(ph, L) / L
		var sd: float = floorf(ph / L) * 977.0 + salt * 131.0 + float(j) + 900.0
		var x: float = pos.x + (_h(sd) - 0.5) * size * 0.9 + sin(ph * 9.0 + float(j)) * 6.0 * u
		var y: float = pos.y - u * float(_P.fireRise) * (0.8 + 0.4 * _h(sd + 1.0)) - 4.0
		var r: float = size * (1.0 - 0.6 * u) * (0.7 + 0.5 * _h(sd + 2.0))
		var a: float = float(_P.fireA) * k * (u / 0.12 if u < 0.12 else (1.0 - u) / 0.88)
		if a < 0.01 or r < 1.0:
			continue
		var w: float = u / 0.35 if u < 0.35 else 1.0
		var v: float = 0.0 if u < 0.35 else (u - 0.35) / 0.65
		var rr: float = 255.0 - 75.0 * v
		var gg: float = 225.0 - 105.0 * w if u < 0.35 else 120.0 - 90.0 * v
		var bb: float = 130.0 - 100.0 * w if u < 0.35 else 30.0 - 15.0 * v
		node.draw_texture_rect(_lin_tex, Rect2(x - r, y - r, r * 2.0, r * 2.0), false, Color(rr / 255.0, gg / 255.0, bb / 255.0, minf(1.0, a)))


func _spark_fx(node: Node2D, pos: Vector2, age: float, sd: float, n: int, spd: float, spread: float, ang0: float) -> void:
	_glow(node, pos, 50.0, 0.9 * maxf(0.0, 1.0 - age / 0.1), Color(1.0, 0.784, 0.471))
	var g: float = float(_P.sparkG)
	for k: int in n:
		var ang: float = ang0 + (_h(sd + float(k) * 3.0) - 0.5) * 2.0 * spread
		var v: float = spd * (0.4 + 0.8 * _h(sd + float(k) * 5.0 + 1.0))
		var life: float = float(_P.sparkLife) * (0.6 + 0.5 * _h(sd + float(k) * 7.0 + 2.0))
		if age > life:
			continue
		var ca: float = cos(ang)
		var sa: float = sin(ang)
		var px: float = pos.x + ca * v * age
		var py: float = pos.y + sa * v * age + 0.5 * g * age * age
		var vx: float = ca * v
		var vy: float = sa * v + g * age
		var f: float = 1.0 - age / life
		node.draw_line(Vector2(px - vx * 0.035, py - vy * 0.035), Vector2(px, py), Color(1.0, (190.0 + 60.0 * f) / 255.0, (60.0 + 120.0 * f) / 255.0, f), _line_w(1.5 + 2.5 * f), true)
		_glow(node, Vector2(px, py), 10.0 + 8.0 * f, 0.7 * f, Color(1.0, 0.745, 0.353))


# ---------------------------------------------------------------- гибель

func _shard_meta(part: String) -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("%s%s_shards.json" % [DIR, part]))
	if parsed is Dictionary:
		return (parsed as Dictionary).get("shards", []) as Array
	return []


func _build_shards() -> void:
	if _shards_built:
		return
	_shards_built = true
	var sets: Array = [["l%d" % level, false], ["module", true]]
	for s: Array in sets:
		var part: String = s[0]
		var is_mod: bool = s[1]
		for m: Variant in _shard_meta(part):
			var d: Dictionary = m as Dictionary
			var rel: String = String(d.get("file", "")).replace(".png", ".webp")
			var tex: Texture2D = _tex(GAME_DIR + rel)
			if tex == null:
				continue
			var sp: Sprite2D = Sprite2D.new()
			sp.texture = tex
			sp.scale = Vector2(float(d["w"]) / float(tex.get_width()), float(d["h"]) / float(tex.get_height()))
			_shard_layer.add_child(sp)
			_shard_nodes.append(sp)
			_shard_state.append({"d": d, "mod": is_mod, "pos": Vector2.ZERO, "a": 1.0})


func _update_death() -> void:
	var t: float = _death_t
	for n: Node2D in [_base, _base_prev, _shadow, _mod_root, _n_idle, _a_idle, _a_beam]:
		n.visible = false
	var sk: float = float(_P.dShake) * exp(-t * float(_P.dShakeDecay))
	_art.position = Vector2(sk * sin(t * 70.0), sk * cos(t * 53.0)) * _k
	var a_sc: float = float(_P.dScorchA) * _ez(_cl((t - 0.1) / maxf(float(_P.dScorchIn), 0.01))) * (1.0 - _cl((t - (float(_P.dDur) - float(_P.dScorchOut))) / maxf(float(_P.dScorchOut), 0.01)))
	_scorch.modulate.a = a_sc
	var mx: float = _mod_x()
	var m_top: float = _mod_off_y(level)
	var fly: float = float(_P.dFly)
	var drag: float = float(_P.dDrag)
	for i: int in _shard_nodes.size():
		var sp: Sprite2D = _shard_nodes[i]
		var st: Dictionary = _shard_state[i]
		var d: Dictionary = st["d"]
		var is_mod: bool = st["mod"]
		var k: int = int(d["i"])
		var sd: float = float(k * 17) + (500.0 if is_mod else 0.0)
		var c0: Vector2 = Vector2(555.0, 300.0) if is_mod else Vector2(627.0, 720.0)
		var ang: float = atan2(float(d["cy"]) - c0.y, float(d["cx"]) - c0.x) + (_h(sd) - 0.5) * 0.5
		var spd: float = float(_P.dSpeed) * (float(_P.dModSpeed) if is_mod else 1.0) * (0.5 + 0.7 * _h(sd + 1.0))
		var pp: float = (1.0 - exp(-t * drag)) / drag
		var dx: float = cos(ang) * spd * pp
		var dy: float = sin(ang) * spd * pp - (spd * float(_P.dUp) * pp if is_mod else 0.0)
		var rot: float = (_h(sd + 2.0) - 0.5) * 2.0 * float(_P.dSpin) * (1.0 - exp(-t * 1.5)) / 1.5
		var z: float = sin(PI * _cl(t / fly))
		var sc: float = 1.0 + (float(_P.dPeakMod) if is_mod else float(_P.dPeakBase)) * z
		var al: float = 1.0 - _cl((t - fly) / maxf(float(_P.dFade), 0.01))
		var origin: Vector2 = Vector2(mx, m_top) if is_mod else Vector2.ZERO
		var center: Vector2 = origin + Vector2(float(d["x"]) + float(d["w"]) * 0.5, float(d["y"]) + float(d["h"]) * 0.5)
		sp.position = center + Vector2(dx, dy)
		sp.rotation = rot
		var base_sc: Vector2 = Vector2(float(d["w"]) / float(sp.texture.get_width()), float(d["h"]) / float(sp.texture.get_height()))
		sp.scale = base_sc * sc
		sp.modulate.a = al
		st["pos"] = origin + Vector2(float(d["cx"]), float(d["cy"])) + Vector2(dx, dy)
		st["a"] = al
		sp.visible = al > 0.0


func _death_center() -> Vector2:
	return Vector2(627.0, 700.0)


func _draw_death_n(node: Node2D) -> void:
	var t: float = _death_t
	_ring(node, t, 50, 5.0)
	_ring(node, t - 0.25, 36, 6.0)
	var cc: Vector2 = _death_center()
	var n: int = int(_P.dSmokeN)
	var L: float = float(_P.dSmokeLife)
	for k: int in n:
		var age: float = t - _h(float(k) + 1.0) * 1.4
		if age < 0.0 or age > L:
			continue
		var u: float = age / L
		var rad: float = float(_P.dSmokeR0) + (float(_P.dSmokeR1) - float(_P.dSmokeR0)) * pow(u, 0.7)
		var a: float = float(_P.dSmokeA) * (u / 0.1 if u < 0.1 else pow((1.0 - u) / 0.9, 1.3))
		var x: float = cc.x + (_h(float(k) + 50.0) - 0.5) * 620.0
		var y: float = cc.y + (_h(float(k) + 80.0) - 0.5) * 300.0 - u * L * float(_P.dSmokeRise)
		node.draw_texture_rect(_steam_tex, Rect2(x - rad, y - rad, rad * 2.0, rad * 2.0), false, Color(0.361, 0.353, 0.376, minf(1.0, a)))


func _ring(node: Node2D, age: float, n: int, salt: float) -> void:
	if age < 0.0 or age > 2.0:
		return
	var u: float = age / 2.0
	for i: int in n:
		var an: float = _h(float(i) * 3.0 + salt) * TAU
		var k: float = 0.95 + 0.1 * _ez(u)
		var x: float = 630.0 + cos(an) * 505.0 * k
		var y: float = 790.0 + sin(an) * 250.0 * k - 30.0 * u
		var r: float = (40.0 + 60.0 * _h(float(i) + 7.0)) * (0.5 + u)
		var a: float = 0.38 * (1.0 - u) * (1.0 - u)
		node.draw_texture_rect(_lin_tex, Rect2(x - r, y - r, r * 2.0, r * 2.0), false, Color(0.773, 0.588, 0.451, a))


func _draw_death_a(node: Node2D) -> void:
	var t: float = _death_t
	var cc: Vector2 = _death_center()
	for st: Dictionary in _shard_state:
		if t < 1.2 and float(st["a"]) > 0.0:
			_glow(node, st["pos"], 70.0, 0.45 * (1.0 - t / 1.2) * float(st["a"]), Color(1.0, 0.549, 0.196))
	var ft: float = float(_P.dFlashT)
	if t < ft:
		_glow(node, cc, float(_P.dFlashR), float(_P.dFlashA) * (1.0 - t / ft), Color(1.0, 0.96, 0.863))
	var bt: float = float(_P.dBallT)
	if t < bt:
		var u: float = t / bt
		var r: float = float(_P.dBallR0) + (float(_P.dBallR1) - float(_P.dBallR0)) * _ez(_cl(t / 0.5))
		_glow(node, cc, r, 0.95 * float(_P.dBallA) * (1.0 - u), Color(1.0, 0.667, 0.235))
		_glow(node, cc, r * 0.55, 0.8 * float(_P.dBallA) * (1.0 - u), Color(1.0, 0.902, 0.588))
	for k2: int in int(_P.dSparks):
		var age: float = t - _h(float(k2) + 3.0) * 0.25
		if age < 0.0:
			continue
		_spark_fx(node, cc + Vector2((_h(float(k2) + 9.0) - 0.5) * 300.0, (_h(float(k2) + 19.0) - 0.5) * 180.0), age, float(k2) * 53.0 + 7.0, 1, 300.0 + 500.0 * _h(float(k2) + 29.0), PI, -PI * 0.5)
	var dfk: float = float(_P.dFireK)
	for k3: int in int(_P.dFireN):
		var kk: float = _ez(_cl((t - float(_P.dFireFrom)) / 0.5)) * (1.0 - _cl((t - 3.2) / 1.6))
		if kk > 0.01:
			_fire_fx(node, cc + Vector2((_h(float(k3) + 120.0) - 0.5) * 560.0, (_h(float(k3) + 130.0) - 0.5) * 240.0), kk * dfk, t, float(k3 + 20))
