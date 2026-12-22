class_name KittenTTSRuntime
extends Node
## Sends story narration to the offline Kitten TTS 2 Nano Android plugin.
## Android/system TTS remains reserved for screen-reader guidance and menus.

signal runtime_unavailable
signal model_ready(description: String)
signal model_failed(message: String)
signal speech_started
signal speech_finished
signal speech_failed(message: String)

const ANDROID_PLUGIN_NAME := "KittenTTSAndroid"
const SYNTHESIZE_METHOD := "synthesizeText"
const STOP_METHOD := "stopSpeech"
const LOAD_MODEL_METHOD := "loadModel"
const MODEL_ID := "nano"
const NANO_MODEL_RESOURCE := "res://assets/tts/kitten_tts_2_nano/en/kitten_tts_2_nano_en_int4.onnx"
const NANO_MODEL_USER_PATH := "user://KittenTTS/kitten_tts_2_nano_en_int4.onnx"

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
var _model_loading := false


func _ready() -> void:
	if not OS.has_feature("android"):
		return
	if not Engine.has_singleton(ANDROID_PLUGIN_NAME):
		runtime_unavailable.emit()
		return

	_plugin = Engine.get_singleton(ANDROID_PLUGIN_NAME)
	_connect_plugin_signal("model_ready", _on_model_ready)
	_connect_plugin_signal("model_failed", _on_model_failed)
	_connect_plugin_signal("speech_started", _on_plugin_speech_started)
	_connect_plugin_signal("speech_finished", _on_plugin_speech_finished)
	_connect_plugin_signal("speech_failed", _on_plugin_speech_failed)
	_prepare_and_load_nano_model()


func _connect_plugin_signal(signal_name: String, callback: Callable) -> void:
	if _plugin != null and _plugin.has_signal(signal_name):
		if not _plugin.is_connected(signal_name, callback):
			_plugin.connect(signal_name, callback)


func _prepare_and_load_nano_model() -> void:
	if _model_loading or _plugin == null or not _plugin.has_method(LOAD_MODEL_METHOD):
		return
	_model_loading = true

	var target_path := ProjectSettings.globalize_path(NANO_MODEL_USER_PATH)
	var target_directory := target_path.get_base_dir()
	var directory_error := DirAccess.make_dir_recursive_absolute(target_directory)
	if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
		_model_loading = false
		model_failed.emit("The local voice model folder could not be prepared.")
		return

	if not FileAccess.file_exists(NANO_MODEL_USER_PATH):
		var source := FileAccess.open(NANO_MODEL_RESOURCE, FileAccess.READ)
		if source == null:
			_model_loading = false
			model_failed.emit("The bundled Nano voice model is missing from the game.")
			return
		var model_bytes := source.get_buffer(source.get_length())
		source.close()

		var destination := FileAccess.open(NANO_MODEL_USER_PATH, FileAccess.WRITE)
		if destination == null:
			_model_loading = false
			model_failed.emit("The bundled Nano voice model could not be copied for offline use.")
			return
		destination.store_buffer(model_bytes)
		destination.close()

	var accepted: bool = _plugin.call(LOAD_MODEL_METHOD, target_path)
	if not accepted:
		_model_loading = false
		if not _plugin.call("isModelReady"):
			model_failed.emit("The Nano voice model could not start loading.")


func speak(text: String, voice_role: String, speed: float = 1.0) -> bool:
	var clean_text := text.strip_edges()
	if clean_text.is_empty():
		return false
	if not is_available():
		runtime_unavailable.emit()
		return false
	if not _plugin.call("isModelReady"):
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
	return bool(accepted)


func stop() -> void:
	if _plugin != null and _plugin.has_method(STOP_METHOD):
		_plugin.call(STOP_METHOD)


func is_available() -> bool:
	return (
		_plugin != null
		and _plugin.has_method(SYNTHESIZE_METHOD)
		and _plugin.has_method("isModelReady")
	)


func _on_model_ready(description: String) -> void:
	_model_loading = false
	model_ready.emit(description)


func _on_model_failed(message: String) -> void:
	_model_loading = false
	model_failed.emit(message)


func _on_plugin_speech_started() -> void:
	speech_started.emit()


func _on_plugin_speech_finished() -> void:
	speech_finished.emit()


func _on_plugin_speech_failed(message: String) -> void:
	speech_failed.emit(message)
