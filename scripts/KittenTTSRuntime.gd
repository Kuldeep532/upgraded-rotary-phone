class_name KittenTTSRuntime
extends Node
## Android bridge for live Kitten TTS narration.
## Android system TTS is never used as a narration fallback.

signal runtime_unavailable
signal speech_started
signal speech_finished

const ANDROID_PLUGIN_NAME := "KittenTTSAndroid"
const SYNTHESIZE_METHOD := "synthesizeText"
const STOP_METHOD := "stopSpeech"

var _plugin: Object


func _ready() -> void:
	if not OS.has_feature("android"):
		return
	if Engine.has_singleton(ANDROID_PLUGIN_NAME):
		_plugin = Engine.get_singleton(ANDROID_PLUGIN_NAME)


func speak(text: String, voice: String, speed: float = 1.0) -> bool:
	var clean_text := text.strip_edges()
	if clean_text.is_empty():
		return false
	if _plugin == null or not _plugin.has_method(SYNTHESIZE_METHOD):
		runtime_unavailable.emit()
		return false
	_plugin.call(SYNTHESIZE_METHOD, clean_text, voice, clampf(speed, 0.7, 1.3))
	return true


func stop() -> void:
	if _plugin != null and _plugin.has_method(STOP_METHOD):
		_plugin.call(STOP_METHOD)


func is_available() -> bool:
	return _plugin != null and _plugin.has_method(SYNTHESIZE_METHOD)
