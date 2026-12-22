class_name LiveAnnouncer
extends Node
## Speaks story text and event announcements through the phone's installed TTS voice.
## No generated narration files or bundled speech model are required.

var _voice_id: String = ""
var _paused: bool = false


func _ready() -> void:
	_refresh_voice()
	GameManager.settings_changed.connect(_refresh_voice)


func _refresh_voice() -> void:
	_voice_id = ""
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return
	var voices: PackedStringArray = DisplayServer.tts_get_voices_for_language("en")
	if not voices.is_empty():
		_voice_id = voices[0]


func announce_scene(info: Dictionary) -> void:
	if not _can_speak():
		return
	var parts: Array[String] = []
	var story_text := String(info.get("text", "")).replace("{PLAYER}", GameManager.get_player_name()).strip_edges()
	if not story_text.is_empty():
		parts.append(story_text)
	var choices: Variant = info.get("choices", [])
	if choices is Array and not choices.is_empty():
		var spoken_choices: Array[String] = []
		for i in choices.size():
			spoken_choices.append("Option %d. %s" % [i + 1, String(choices[i])])
		parts.append("Available choices. " + ". ".join(spoken_choices))
	_speak(". ".join(parts))


func announce_event(message: String) -> void:
	if _can_speak():
		_speak(message)


func _can_speak() -> bool:
	return not _paused and bool(GameManager.settings.get("live_narration_enabled", true)) and not _voice_id.is_empty()


func _speak(message: String) -> void:
	var clean := message.strip_edges()
	if clean.is_empty() or not _can_speak():
		return
	DisplayServer.tts_stop()
	var volume := int(round(clampf(float(GameManager.settings.get("volume", 0.7)), 0.0, 1.0) * 100.0))
	DisplayServer.tts_speak(clean, _voice_id, volume, 1.0, 1.0)


func set_paused(value: bool) -> void:
	_paused = value
	if value:
		DisplayServer.tts_stop()


func stop() -> void:
	DisplayServer.tts_stop()
