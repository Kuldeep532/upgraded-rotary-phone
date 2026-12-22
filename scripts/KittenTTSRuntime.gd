class_name KittenTTSRuntime
extends Node
## Requests offline Kitten TTS narration through the Android plugin.
## The plugin must run one model at a time and fall back from Pico to Nano.

signal runtime_unavailable
signal speech_started
signal speech_finished
signal model_fallback_requested

const ANDROID_PLUGIN_NAME := "KittenTTSAndroid"
const SYNTHESIZE_METHOD := "synthesizeTextWithFallback"
const STOP_METHOD := "stopSpeech"
const PRIMARY_MODEL := "pico"
const FALLBACK_MODEL := "nano"

var _plugin: Object


func _ready() -> void:
	if not OS.has_feature("android"):
		return
	if Engine.has_singleton(ANDROID_PLUGIN_NAME):
		_plugin = Engine.get_singleton(ANDROID_PLUGIN_NAME)


func speak(text: String, voice_role: String, speed: float = 1.0) -> bool:
	var clean_text := text.strip_edges()
	if clean_text.is_empty():
		return false
	if _plugin == null or not _plugin.has_method(SYNTHESIZE_METHOD):
		runtime_unavailable.emit()
		return false
	_plugin.call(SYNTHESIZE_METHOD, clean_text, voice_role, clampf(speed, 0.7, 1.3), PRIMARY_MODEL, FALLBACK_MODEL)
	return true


func stop() -> void:
	if _plugin != null and _plugin.has_method(STOP_METHOD):
		_plugin.call(STOP_METHOD)


func is_available() -> bool:
	return _plugin != null and _plugin.has_method(SYNTHESIZE_METHOD)
