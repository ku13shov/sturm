class_name CommanderIntro
extends Control

## Диалог командира: портрет в «окошке связи», печать текста и лёгкая анимация.
## Все эффекты строятся на четырёх кадрах: спокойный, моргание, говорит, встревожен.

signal typing_finished

enum Mood { CALM, ALERT }

const TEX_IDLE: Texture2D = preload("res://assets/characters/commander/commander_idle.png")
const TEX_BLINK: Texture2D = preload("res://assets/characters/commander/commander_blink.png")
const TEX_TALK: Texture2D = preload("res://assets/characters/commander/commander_talk.png")
const TEX_WORRIED: Texture2D = preload("res://assets/characters/commander/commander_worried.png")

const CHARS_PER_SECOND: float = 40.0
const MOUTH_RUN: int = 5
const OPEN_TIME: float = 0.34
const BLINK_TIME: float = 0.12
const BLINK_MIN: float = 3.2
const BLINK_MAX: float = 6.0
const DOUBLE_BLINK_CHANCE: float = 0.22
const BREATH_AMPLITUDE: float = 1.6
const BREATH_SPEED: float = 1.7
const NOD_AMPLITUDE: float = 1.3
const NOD_SPEED: float = 9.0

@onready var dim: ColorRect = $Dim
@onready var dialog: Panel = $Dialog
@onready var live_dot: ColorRect = $Dialog/LiveDot
@onready var frame: Control = $Dialog/PortraitFrame
@onready var portrait: TextureRect = $Dialog/PortraitFrame/Portrait
@onready var headset_glow: TextureRect = $Dialog/PortraitFrame/HeadsetGlow
@onready var message: Label = $Dialog/Message
@onready var confirm_button: Button = $Dialog/ConfirmButton

var mood: Mood = Mood.CALM
var full_text: String = ""
var shown_chars: float = 0.0
var typing: bool = false
var time: float = 0.0
var blink_left: float = 0.0
var next_blink_in: float = 4.0
var flicker_timer: float = 0.0
var flicker: float = 1.0
var talk_weight: float = 0.0
var portrait_base_y: float = 0.0
var open_tween: Tween

func _ready() -> void:
	portrait_base_y = portrait.position.y
	full_text = message.text
	dialog.gui_input.connect(_on_tap_input)
	dim.gui_input.connect(_on_tap_input)
	visibility_changed.connect(_on_visibility_changed)
	if is_visible_in_tree():
		_begin()
	else:
		set_process(false)

func say(text: String, new_mood: Mood = Mood.CALM) -> void:
	mood = new_mood
	full_text = text
	message.text = text
	if is_visible_in_tree():
		_start_typing()

func set_mood(new_mood: Mood) -> void:
	mood = new_mood

func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		_begin()
	else:
		_stop()

func _begin() -> void:
	typing = false
	shown_chars = 0.0
	blink_left = 0.0
	next_blink_in = randf_range(BLINK_MIN, BLINK_MAX)
	message.visible_characters = 0
	portrait.texture = TEX_WORRIED if mood == Mood.ALERT else TEX_IDLE
	set_process(true)
	_play_open()

func _stop() -> void:
	typing = false
	set_process(false)
	if open_tween != null:
		open_tween.kill()
	dialog.modulate.a = 1.0
	frame.scale = Vector2.ONE
	frame.modulate = Color.WHITE

func _play_open() -> void:
	if open_tween != null:
		open_tween.kill()
	frame.pivot_offset = frame.size * 0.5
	frame.scale = Vector2(1.0, 0.04)
	frame.modulate = Color(2.2, 2.2, 2.2, 1.0)
	dialog.modulate.a = 0.0
	open_tween = create_tween()
	open_tween.set_parallel(true)
	open_tween.tween_property(dialog, "modulate:a", 1.0, 0.14)
	open_tween.tween_property(frame, "scale:y", 1.0, OPEN_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	open_tween.tween_property(frame, "modulate", Color.WHITE, OPEN_TIME + 0.12)
	open_tween.chain().tween_callback(_start_typing)

func _start_typing() -> void:
	shown_chars = 0.0
	message.visible_characters = 0
	typing = true

func _finish_typing() -> void:
	typing = false
	message.visible_characters = -1
	typing_finished.emit()

func _on_tap_input(event: InputEvent) -> void:
	if not typing:
		return
	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if mouse_event != null and mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
		shown_chars = float(full_text.length())
		_finish_typing()

func _process(delta: float) -> void:
	time += delta
	_update_typing(delta)
	_update_blink(delta)
	_update_frame()
	_update_motion(delta)
	_update_lights()

func _update_typing(delta: float) -> void:
	if not typing:
		return
	shown_chars += CHARS_PER_SECOND * delta
	var count: int = mini(int(shown_chars), full_text.length())
	message.visible_characters = count
	if count >= full_text.length():
		_finish_typing()

func _mouth_open() -> bool:
	if not typing or mood == Mood.ALERT:
		return false
	var count: int = int(shown_chars)
	if count <= 0 or count > full_text.length():
		return false
	var letter: String = full_text.substr(count - 1, 1)
	if letter == " " or ",.!?:;-".contains(letter):
		return false
	return floori(count / float(MOUTH_RUN)) % 2 == 0

func _update_blink(delta: float) -> void:
	if blink_left > 0.0:
		blink_left -= delta
		return
	next_blink_in -= delta
	if next_blink_in <= 0.0:
		blink_left = BLINK_TIME
		if randf() < DOUBLE_BLINK_CHANCE:
			next_blink_in = 0.2
		else:
			next_blink_in = randf_range(BLINK_MIN, BLINK_MAX)

func _update_frame() -> void:
	var texture: Texture2D = TEX_WORRIED if mood == Mood.ALERT else TEX_IDLE
	if blink_left > 0.0:
		texture = TEX_BLINK
	elif _mouth_open():
		texture = TEX_TALK
	if portrait.texture != texture:
		portrait.texture = texture

func _update_motion(delta: float) -> void:
	talk_weight = move_toward(talk_weight, 1.0 if typing else 0.0, delta * 5.0)
	var breath: float = sin(time * BREATH_SPEED) * BREATH_AMPLITUDE
	var nod: float = (0.5 + 0.5 * sin(time * NOD_SPEED)) * NOD_AMPLITUDE * talk_weight
	portrait.position.y = portrait_base_y + breath + nod
	flicker_timer -= delta
	if flicker_timer <= 0.0:
		flicker_timer = randf_range(0.05, 0.11)
		flicker = 1.0 + randf_range(-0.025, 0.035)
		if randf() < 0.03:
			flicker = 0.82
	portrait.modulate = Color(flicker, flicker, flicker, 1.0)

func _update_lights() -> void:
	var glow: float = 0.14 + 0.1 * sin(time * 2.5)
	if typing:
		glow = 0.9 if sin(time * 14.0) > 0.0 else 0.28
	headset_glow.modulate.a = glow
	live_dot.modulate.a = 1.0 if fmod(time, 1.2) < 0.7 else 0.25
