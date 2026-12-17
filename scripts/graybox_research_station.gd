class_name GrayboxResearchStation
extends GrayboxTower
## Станция исследования (профиль 175): логика от GrayboxTower (ОЖ, ремонт, модернизация, продажа),
## вид рисует ResearchStationVisual из assets/sprites/buildings/research.
## 2x2, база уровня 2, ширина вида 144 px (как площадка стройки для footprint 2).
## Уровни ОЖ берутся из profile.level_health: уровни стоят на месте, но max_health растёт.

const VISUAL_NAME := "ResearchVisual"
const BUILDING_WIDTH_PX := 124.0
const REPAIR_FX_HEIGHT_K := 0.8

var research_visual: ResearchStationVisual


func _ready() -> void:
	super._ready()
	_apply_profile_level_stats(false)
	_setup_research_visual()
	_add_research_decal()


func _apply_profile_level_stats(gain_health: bool) -> void:
	var level: int = clampi(upgrade_level + 1, 1, 3)
	var healths: Variant = profile.get("level_health", [])
	if healths is Array and (healths as Array).size() >= level:
		var target_max: float = float((healths as Array)[level - 1])
		if target_max > 0.0 and not is_equal_approx(target_max, max_health):
			if gain_health:
				health += maxf(target_max - max_health, 0.0)
			max_health = target_max
			health = clampf(health, 0.0, max_health)
			health_changed.emit(health, max_health)
	defense_value = float(profile.get("defense", defense_value))


func _visual_active() -> bool:
	return is_instance_valid(research_visual) and research_visual.available


func _setup_research_visual() -> void:
	var level: int = upgrade_level + 1
	if not ResearchStationVisual.assets_available(level):
		return
	var v := ResearchStationVisual.new()
	v.name = VISUAL_NAME
	v.z_index = 1
	v.game_width_px = BUILDING_WIDTH_PX
	v.offset_game_px = Vector2.ZERO
	v.set_level(level)
	add_child(v)
	if not v.available:
		remove_child(v)
		v.queue_free()
		return
	research_visual = v
	research_visual.set_health(health, max_health)
	health_changed.connect(research_visual.set_health)
	var fallback := get_node_or_null("RetroSprite") as CanvasItem
	if fallback != null:
		fallback.visible = false
	repair_fx_offset = Vector2(0.0, -research_visual.top_offset_px() * REPAIR_FX_HEIGHT_K)


func _add_research_decal() -> void:
	if is_instance_valid(ground_decal):
		return
	var building_width: float = BUILDING_WIDTH_PX
	var center := Vector2.ZERO
	if _visual_active():
		building_width = research_visual.game_width_px
		center = research_visual.offset_game_px
	ground_decal = GroundDecal.new()
	ground_decal.width_px = building_width * GROUND_DECAL_WIDTH_OF_CELL
	ground_decal.position = center + Vector2(0.0, 4.0)
	ground_decal.z_index = -4
	add_child(ground_decal)
	move_child(ground_decal, 0)


func _set_state(next_state: String) -> void:
	super._set_state(next_state)
	if _visual_active():
		modulate = Color.WHITE


func take_damage(amount: float) -> void:
	if amount <= 0.0 or health <= 0.0:
		return
	var health_before: float = health
	super.take_damage(amount)
	if health >= health_before or not _visual_active():
		return
	if health <= 0.0 and is_instance_valid(get_parent()):
		research_visual.detach_and_destroy(get_parent())
	else:
		research_visual.on_hit()


func repair_by(amount: float) -> void:
	var before: float = health
	super.repair_by(amount)
	if health > before and _visual_active():
		research_visual.on_repair()


func upgrade(animate_visual: bool = true) -> bool:
	var ok: bool = super.upgrade(animate_visual)
	if ok:
		_apply_profile_level_stats(true)
		if _visual_active():
			research_visual.set_level(upgrade_level + 1)
			upgrade_accent.visible = false
			repair_fx_offset = Vector2(0.0, -research_visual.top_offset_px() * REPAIR_FX_HEIGHT_K)
	return ok
