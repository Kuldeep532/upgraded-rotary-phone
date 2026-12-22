class_name LiveAnnouncer
extends Node
## Accessibility announcements are handled by MobileHUD using the phone screen reader.
## This class intentionally does not duplicate story text with generated dialogue audio.

signal narration_requested(text: String, voice_role: String, speed: float)

var _paused: bool = false
var _active: bool = true


func announce_scene(_info: Dictionary) -> void:
	pass


func announce_event(_message: String) -> void:
	pass


func announce_character(message: String, character_role: String) -> void:
	if not _active or _paused:
		return
	var clean := message.strip_edges()
	if clean.is_empty():
		return
	narration_requested.emit(clean, character_role, 1.0)


func set_paused(value: bool) -> void:
	_paused = value


func stop() -> void:
	_active = false


func resume() -> void:
	_active = true
