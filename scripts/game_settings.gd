extends Node
## Настройки игры (UI-1, шаг U5b): громкость звука и музыки, звук тревоги, вибрация.
## Автозагрузка GameSettings. Хранится в user://settings.cfg (отдельно от сохранения игры).
## Громкость идёт через шины Sound и Music (создаются кодом, выход в Master).
## Звука тревоги в виде файла пока нет: короткий двухтональный сигнал генерируется кодом (AudioStreamWAV).
## Когда появится файл, достаточно подставить его в ALARM_STREAM_PATH.

signal changed

const SETTINGS_PATH: String = "user://settings.cfg"
const BUS_SOUND: String = "Sound"
const BUS_MUSIC: String = "Music"
## Если по этому пути лежит готовый звук тревоги, он заменит сгенерированный сигнал.
const ALARM_STREAM_PATH: String = "res://assets/audio/alarm.ogg"
## Не чаще одного сигнала тревоги за это время (мигалка может загораться несколько раз за атаку).
const ALARM_COOLDOWN_MS: int = 8000
const ALARM_VIBRATE_MS: int = 300
const MIX_RATE: int = 22050

var sound_volume: float = 1.0
var music_volume: float = 0.7
var alarm_enabled: bool = true
var vibration_enabled: bool = true

var _alarm_player: AudioStreamPlayer
var _last_alarm_ms: int = -ALARM_COOLDOWN_MS
var _save_pending: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus(BUS_SOUND)
	_ensure_bus(BUS_MUSIC)
	_load()
	_alarm_player = AudioStreamPlayer.new()
	_alarm_player.bus = BUS_SOUND
	_alarm_player.stream = _load_alarm_stream()
	add_child(_alarm_player)
	_apply()


func set_sound_volume(value: float) -> void:
	sound_volume = clampf(value, 0.0, 1.0)
	_changed()


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	_changed()


func set_alarm_enabled(value: bool) -> void:
	alarm_enabled = value
	_changed()


func set_vibration_enabled(value: bool) -> void:
	vibration_enabled = value
	_changed()


## Тревога по атаке жуков: звук (если включён) и вибрация (если включена), не чаще раза в ALARM_COOLDOWN_MS.
func trigger_alarm() -> void:
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _last_alarm_ms < ALARM_COOLDOWN_MS:
		return
	_last_alarm_ms = now_ms
	if alarm_enabled:
		play_alarm_sound()
	vibrate(ALARM_VIBRATE_MS)


## Проигрывает сигнал тревоги (и для пробы в окне настроек), если общая громкость звука не нулевая.
func play_alarm_sound() -> void:
	if _alarm_player != null and sound_volume > 0.001:
		_alarm_player.play()


func vibrate(duration_ms: int) -> void:
	if vibration_enabled:
		Input.vibrate_handheld(duration_ms)


func _changed() -> void:
	_apply()
	changed.emit()
	if not _save_pending:
		_save_pending = true
		get_tree().create_timer(0.4, true).timeout.connect(_save)


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var index: int = AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, "Master")


func _apply() -> void:
	_apply_bus(BUS_SOUND, sound_volume)
	_apply_bus(BUS_MUSIC, music_volume)


func _apply_bus(bus_name: String, volume: float) -> void:
	var index: int = AudioServer.get_bus_index(bus_name)
	if index == -1:
		return
	AudioServer.set_bus_mute(index, volume <= 0.001)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.001)))


func _load() -> void:
	var config: ConfigFile = ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	sound_volume = clampf(float(config.get_value("audio", "sound_volume", sound_volume)), 0.0, 1.0)
	music_volume = clampf(float(config.get_value("audio", "music_volume", music_volume)), 0.0, 1.0)
	alarm_enabled = bool(config.get_value("audio", "alarm_enabled", alarm_enabled))
	vibration_enabled = bool(config.get_value("device", "vibration_enabled", vibration_enabled))


func _save() -> void:
	_save_pending = false
	var config: ConfigFile = ConfigFile.new()
	config.set_value("audio", "sound_volume", sound_volume)
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("audio", "alarm_enabled", alarm_enabled)
	config.set_value("device", "vibration_enabled", vibration_enabled)
	config.save(SETTINGS_PATH)


func _load_alarm_stream() -> AudioStream:
	if ResourceLoader.exists(ALARM_STREAM_PATH):
		var custom: AudioStream = load(ALARM_STREAM_PATH) as AudioStream
		if custom != null:
			return custom
	return _make_alarm_stream()


## Двухтональный сигнал «ти-ду-ти-ду» (880 и 660 Гц, ~0.6 с) без файлов.
func _make_alarm_stream() -> AudioStreamWAV:
	var tones: Array[Vector2] = [
		Vector2(880.0, 0.13), Vector2(0.0, 0.04), Vector2(660.0, 0.13), Vector2(0.0, 0.06),
		Vector2(880.0, 0.13), Vector2(0.0, 0.04), Vector2(660.0, 0.13),
	]
	var total: int = 0
	for tone: Vector2 in tones:
		total += int(MIX_RATE * tone.y)
	var data: PackedByteArray = PackedByteArray()
	data.resize(total * 2)
	var written: int = 0
	for tone: Vector2 in tones:
		var count: int = int(MIX_RATE * tone.y)
		for i: int in count:
			var sample: float = 0.0
			if tone.x > 0.0:
				var phase: float = float(i) / float(MIX_RATE) * tone.x
				var attack: float = float(i) / (MIX_RATE * 0.008)
				var release: float = float(count - i) / (MIX_RATE * 0.025)
				var envelope: float = minf(1.0, minf(attack, release))
				sample = (sin(TAU * phase) * 0.6 + sin(TAU * phase * 2.0) * 0.2 + sin(TAU * phase * 3.0) * 0.1) * envelope * 0.6
			data.encode_s16(written * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
			written += 1
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = data
	return stream
