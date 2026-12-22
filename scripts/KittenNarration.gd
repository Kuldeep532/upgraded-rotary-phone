class_name KittenNarration
extends Node
## Plays pre-generated offline story narration made with the official Kitten TTS 2 Nano model.
## Phone system TTS remains reserved for screen-reader guidance and interface controls.

const AUDIO_ROOT := "res://assets/tts/narration/"

var _player: AudioStreamPlayer
var _queue: Array[String] = []
var _paused: bool = false


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.bus = "Master"
	add_child(_player)
	_player.finished.connect(_play_next)
	GameManager.settings_changed.connect(_apply_volume)
	_apply_volume()


func play_scene(info: Dictionary) -> void:
	stop()
	var scene_id := String(info.get("scene_id", ""))
	if scene_id.is_empty():
		return

	_enqueue(scene_id + "_narration.wav")
	_enqueue_optional(scene_id + "_child.wav", String(info.get("child_line", "")))
	_enqueue_optional(scene_id + "_female.wav", String(info.get("female_line", "")))
	_enqueue_optional(scene_id + "_male.wav", String(info.get("male_line", "")))
	_play_next()


func _enqueue(filename: String) -> void:
	var path := AUDIO_ROOT + filename
	if ResourceLoader.exists(path):
		_queue.append(path)


func _enqueue_optional(filename: String, line: String) -> void:
	if not line.strip_edges().is_empty():
		_enqueue(filename)


func _play_next() -> void:
	if _paused or _queue.is_empty():
		return
	var path: String = _queue.pop_front()
	var stream := load(path) as AudioStream
	if stream == null:
		_play_next()
		return
	_player.stream = stream
	_player.play()


func set_paused(value: bool) -> void:
	_paused = value
	if _player != null:
		_player.stream_paused = value
	if not value and not _player.playing:
		_play_next()


func stop() -> void:
	_queue.clear()
	if _player != null:
		_player.stop()


func _apply_volume() -> void:
	if _player == null:
		return
	var volume := clampf(float(GameManager.settings.get("volume", 1.0)), 0.0, 1.0)
	_player.volume_db = -80.0 if volume <= 0.001 else linear_to_db(volume)
