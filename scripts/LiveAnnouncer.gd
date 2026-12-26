class_name LiveAnnouncer
extends Node
## Accessibility announcements are handled by the game's own MobileHUD speech reader.
## This class intentionally does not duplicate story text with generated dialogue audio.

signal narration_requested(text: String, voice_role: String, speed: float)

var _paused: bool = false
var _active: bool = true


func _screen_reader_requested() -> bool:
	if bool(GameManager.settings.get("accessibility_enabled", false)) and bool(GameManager.settings.get("voice_enabled", false)):
		return true
	if OS.has_feature("android") and Engine.has_singleton("KittenTTSAndroid"):
		var accessibility_bridge: Object = Engine.get_singleton("KittenTTSAndroid")
		if accessibility_bridge.has_method("isTalkBackEnabled"):
			return bool(accessibility_bridge.call("isTalkBackEnabled"))
	return false


func announce_scene(info: Dictionary) -> void:
	# Ordinary play stays quiet. Full scene narration is reserved for players
	# who explicitly enabled the game reader or Android TalkBack.
	if not _active or _paused or not _screen_reader_requested():
		return
	var scene_text := String(info.get("text", "")).strip_edges()
	if scene_text.is_empty():
		return
	# Include the selected ranger's authored dialogue so each scene is spoken
	# as a complete moment, not just its descriptive paragraph.
	var avatar := String(GameManager.settings.get("avatar", "male"))
	var female_selected := GameManager.is_female_avatar(avatar)
	var character_line := String(info.get("female_line", "") if female_selected else info.get("male_line", "")).strip_edges()
	if not character_line.is_empty():
		scene_text += "\n\n" + character_line
	var spoken_choices: Array[String] = []
	for choice in info.get("choices", []):
		spoken_choices.append(String(choice))
	if not spoken_choices.is_empty():
		scene_text += "\n\nYour choices are: " + ". ".join(PackedStringArray(spoken_choices))
	var voice_role := "female_character" if female_selected else "male_character"
	narration_requested.emit(scene_text, voice_role, 1.0)


func announce_event(_message: String) -> void:
	pass


func announce_character(message: String, character_role: String) -> void:
	if not _active or _paused or not _screen_reader_requested():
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
