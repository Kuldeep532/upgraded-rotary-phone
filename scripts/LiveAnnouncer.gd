class_name LiveAnnouncer
extends Node
## Prepares live story announcements for the Kitten TTS runtime.
## Android system TTS is intentionally not used here; it is reserved for screen-reader guidance.

signal narration_requested(text: String, voice: String, speed: float)

var _paused: bool = false
var _active: bool = true

const NARRATOR_VOICE := "Eleanor"
const FEMALE_VOICE := "Edith"
const MALE_VOICE := "Otis"
const ALTERNATE_MALE_VOICE := "Frank"


func announce_scene(info: Dictionary) -> void:
	if not _can_announce():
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
	_request_speech(". ".join(parts), NARRATOR_VOICE)


func announce_event(message: String) -> void:
	if _can_announce():
		_request_speech(message, NARRATOR_VOICE)


func announce_character(message: String, character_voice: String) -> void:
	if _can_announce():
		var selected_voice := character_voice
		if selected_voice not in [NARRATOR_VOICE, FEMALE_VOICE, MALE_VOICE, ALTERNATE_MALE_VOICE]:
			selected_voice = NARRATOR_VOICE
		_request_speech(message, selected_voice)


func _can_announce() -> bool:
	return _active and not _paused and bool(GameManager.settings.get("live_narration_enabled", true))


func _request_speech(message: String, voice: String) -> void:
	var clean := message.strip_edges()
	if clean.is_empty() or not _can_announce():
		return
	# The Android Kitten Pico runtime will consume this signal once its native bridge is installed.
	narration_requested.emit(clean, voice, 1.0)


func set_paused(value: bool) -> void:
	_paused = value


func stop() -> void:
	_active = false


func resume() -> void:
	_active = true
