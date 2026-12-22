class_name LiveAnnouncer
extends Node
## Prepares story speech requests for the Kitten TTS runtime.
## Android system TTS remains reserved for screen-reader guidance and controls.

signal narration_requested(text: String, voice_role: String, speed: float)

var _paused: bool = false
var _active: bool = true

const NARRATOR_ROLE := "narrator"
const FEMALE_ROLE := "female_character"
const FEMALE_ALT_ROLE := "female_alternate"
const MALE_ROLE := "male_character"
const MALE_ALT_ROLE := "male_alternate"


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
	_request_speech(". ".join(parts), NARRATOR_ROLE)


func announce_event(message: String) -> void:
	if _can_announce():
		_request_speech(message, NARRATOR_ROLE)


func announce_character(message: String, character_role: String) -> void:
	if not _can_announce():
		return
	var role := character_role if character_role in [NARRATOR_ROLE, FEMALE_ROLE, FEMALE_ALT_ROLE, MALE_ROLE, MALE_ALT_ROLE, "martha", "grace", "edith", "otis", "max", "eleanor", "serena", "iris", "vincent", "danny"] else NARRATOR_ROLE
	_request_speech(message, role)


func _can_announce() -> bool:
	return _active and not _paused and bool(GameManager.settings.get("accessibility_enabled", false)) and bool(GameManager.settings.get("voice_enabled", false)) and bool(GameManager.settings.get("live_narration_enabled", true))


func _request_speech(message: String, voice_role: String) -> void:
	var clean := message.strip_edges()
	if clean.is_empty() or not _can_announce():
		return
	narration_requested.emit(clean, voice_role, 1.0)


func set_paused(value: bool) -> void:
	_paused = value


func stop() -> void:
	_active = false


func resume() -> void:
	_active = true
