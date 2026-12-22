class_name KittenTTSRuntime
extends Node
## Sends story narration to the offline Kitten TTS 2 Nano Android plugin.
## Android/system TTS must remain reserved for screen-reader guidance and menus.

signal runtime_unavailable
signal speech_started
signal speech_finished
signal speech_failed(message: String)

const ANDROID_PLUGIN_NAME := "KittenTTSAndroid"
const SYNTHESIZE_METHOD := "synthesizeText"
const STOP_METHOD := "stopSpeech"
const MODEL_ID := "nano"

const VOICE_BY_ROLE := {
	"narrator": "Eleanor",
	"female_character": "Serena",
	"female_alternate": "Iris",
	"male_character": "Vincent",
	"male_alternate": "Danny",
	"martha": "Martha",
	"grace": "Grace",
	"edith": "Edith",
	"otis": "Otis",
	"max": "Max",
	"eleanor": "Eleanor",
	"serena": "Serena",
	"iris": "Iris",
	"vincent": "Vincent",
	"danny": "Danny",
}

var _plugin: Object


func _ready() -> void:
	if not OS.has_feature("android"):
		return
	if Engine.has_singleton(ANDROID_PLUGIN_NAME):
		_plugin = Engine.get_singleton(ANDROID_PLUGIN_NAME)
		_connect_plugin_signal("speech_started", _on_plugin_speech_started)
		_connect_plugin_signal("speech_finished", _on_plugin_speech_finished)
		_connect_plugin_signal("speech_failed", _on_plugin_speech_failed)


func _connect_plugin_signal(signal_name: String, callback: Callable) -> void:
	if _plugin != null and _plugin.has_signal(signal_name):
		if not _plugin.is_connected(signal_name, callback):
			_plugin.connect(signal_name, callback)


func speak(text: String, voice_role: String, speed: float = 1.0) -> bool:
	var clean_text := text.strip_edges()
	if clean_text.is_empty():
		return false
	if not is_available():
		runtime_unavailable.emit()
		return false

	var voice_name: String = VOICE_BY_ROLE.get(voice_role, VOICE_BY_ROLE["narrator"])
	var accepted: Variant = _plugin.call(
		SYNTHESIZE_METHOD,
		clean_text,
		voice_name,
		clampf(speed, 0.7, 1.3),
		MODEL_ID
	)
	return accepted == null or bool(accepted)


func stop() -> void:
	if _plugin != null and _plugin.has_method(STOP_METHOD):
		_plugin.call(STOP_METHOD)


func is_available() -> bool:
	return _plugin != null and _plugin.has_method(SYNTHESIZE_METHOD)


func _on_plugin_speech_started() -> void:
	speech_started.emit()


func _on_plugin_speech_finished() -> void:
	speech_finished.emit()


func _on_plugin_speech_failed(message: String) -> void:
	speech_failed.emit(message)
