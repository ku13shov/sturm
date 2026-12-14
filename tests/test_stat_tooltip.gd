class_name StatTooltipTests
extends Node

const STAT_TOOLTIP: Script = preload("res://scripts/ui/stat_tooltip.gd")
const BUILDING_CARD: Script = preload("res://scripts/ui/building_card.gd")

func test_texts_for_all_stats() -> void:
	assert(STAT_TOOLTIP.text_for("health") == "Здоровье: сколько урона выдержит постройка")
	assert(STAT_TOOLTIP.text_for("armor") == "Защита: уменьшает получаемый урон")
	assert(STAT_TOOLTIP.text_for("attack") == "Атака: сила урона по врагам")
	assert(STAT_TOOLTIP.text_for("range") == "Радиус: дальность поражения")
	assert(STAT_TOOLTIP.text_for("unknown").is_empty())

func test_bind_makes_touch_zone() -> void:
	var anchor: Control = Control.new()
	anchor.custom_minimum_size = Vector2(40.0, 20.0)
	add_child(anchor)
	var tooltip = STAT_TOOLTIP.new()
	add_child(tooltip)
	tooltip.bind(anchor, "attack")
	assert(anchor.mouse_filter == Control.MOUSE_FILTER_STOP)
	assert(anchor.custom_minimum_size.y >= float(STAT_TOOLTIP.MIN_TOUCH_HEIGHT))
	tooltip.queue_free()
	anchor.queue_free()
	await get_tree().process_frame

func test_toggle_show_and_hide() -> void:
	var host: Control = Control.new()
	host.size = Vector2(408.0, 600.0)
	add_child(host)
	var tooltip = STAT_TOOLTIP.new()
	host.add_child(tooltip)
	var first: Control = Control.new()
	first.size = Vector2(80.0, 44.0)
	first.position = Vector2(20.0, 300.0)
	host.add_child(first)
	var second: Control = Control.new()
	second.size = Vector2(80.0, 44.0)
	second.position = Vector2(140.0, 300.0)
	host.add_child(second)
	await get_tree().process_frame
	tooltip.bind(first, "health")
	tooltip.bind(second, "armor")
	assert(not tooltip.is_showing())
	tooltip.toggle_for(first, "health")
	assert(tooltip.is_showing())
	assert(tooltip.current_key() == "health")
	tooltip.toggle_for(first, "health")
	assert(not tooltip.is_showing())
	tooltip.toggle_for(first, "health")
	tooltip.toggle_for(second, "armor")
	assert(tooltip.is_showing())
	assert(tooltip.current_key() == "armor")
	assert(tooltip.get_parent() == host)
	tooltip.hide_tooltip()
	assert(not tooltip.is_showing())
	host.queue_free()
	await get_tree().process_frame

func test_auto_hide_after_delay() -> void:
	var host: Control = Control.new()
	host.size = Vector2(408.0, 600.0)
	add_child(host)
	var tooltip = STAT_TOOLTIP.new()
	tooltip.auto_hide_seconds = 0.05
	host.add_child(tooltip)
	var anchor: Control = Control.new()
	anchor.size = Vector2(80.0, 44.0)
	anchor.position = Vector2(20.0, 300.0)
	host.add_child(anchor)
	await get_tree().process_frame
	tooltip.bind(anchor, "range")
	tooltip.toggle_for(anchor, "range")
	assert(tooltip.is_showing())
	await get_tree().create_timer(0.2).timeout
	assert(not tooltip.is_showing())
	host.queue_free()
	await get_tree().process_frame

func test_card_tap_zone_is_content_sized() -> void:
	var card = BUILDING_CARD.new()
	card.size = Vector2(800.0, 600.0)
	add_child(card)
	card.open()
	card.update_data({
		"title": "ТЕСТ",
		"level": 1,
		"max_level": 3,
		"health": 50.0,
		"max_health": 100.0,
		"stats": [
			{"key": "health", "value": 80.0, "next": 100.0},
			{"key": "armor", "value": 10.0, "next": 12.0},
			{"key": "attack", "value": 5.0},
			{"key": "range", "value": 4.0},
		],
	})
	await get_tree().process_frame
	await get_tree().process_frame
	var tip = card.find_child("StatTooltip", true, false)
	var hit: Control = card.find_child("Stat_armor", true, false) as Control
	var hp_hit: Control = card.find_child("HealthHit", true, false) as Control
	assert(tip != null and hit != null and hp_hit != null)
	var cell: Control = hit.get_parent() as Control
	assert(cell != null and cell.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	assert(hit.mouse_filter == Control.MOUSE_FILTER_STOP)
	assert(hp_hit.mouse_filter == Control.MOUSE_FILTER_STOP)
	assert(hp_hit.get_parent().mouse_filter == Control.MOUSE_FILTER_IGNORE)
	assert(hit.size.x < cell.size.x)
	assert(hp_hit.size.x < hp_hit.get_parent().size.x)
	assert(hit.get_global_rect().size.y >= 44.0)
	tip.show_for(hit, "armor")
	assert(tip.is_showing())
	var frame: Control = tip.get_parent() as Control
	var cell_rect: Rect2 = cell.get_global_rect()
	var far_right_global: Vector2 = Vector2(cell_rect.end.x - 2.0, cell_rect.get_center().y)
	assert(not hit.get_global_rect().has_point(far_right_global))
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = far_right_global - frame.global_position
	assert(not tip.get_rect().has_point(event.position))
	card._on_frame_input(event)
	assert(not tip.is_showing())
	card.queue_free()
	await get_tree().process_frame
