class_name KittenTTSRuntime
extends TTSBackend
## Sends story narration to the offline Kitten TTS 2 Nano Android plugin.
## Android/system TTS remains reserved for screen-reader guidance and menus.

const ANDROID_PLUGIN_NAME := "KittenTTSAndroid"
const SYNTHESIZE_METHOD := "synthesizeText"
const STOP_METHOD := "stopSpeech"
const LOAD_MODEL_METHOD := "loadModel"
const MODEL_ID := "nano"
const NANO_MODEL_RESOURCE := "res://assets/tts/kitten_tts_2_nano/en/kitten_tts_2_nano_en_int4.onnx"
const NANO_MODEL_USER_PATH := "user://KittenTTS/kitten_tts_2_nano_en_int4.onnx"
const VOICES_RESOURCE := "res://assets/tts/kitten_tts_2_nano/en/voices_en.npz"
const VOICES_USER_PATH := "user://KittenTTS/voices_en.npz"
const VOCAB_RESOURCE := "res://assets/tts/kitten_tts_2_nano/en/vocab.json"
const VOCAB_USER_PATH := "user://KittenTTS/vocab.json"
const LEXICON_RESOURCE := "res://assets/tts/kitten_tts_2_nano/en/g2p/cmu_misaki_us.json"
const LEXICON_USER_PATH := "user://KittenTTS/cmu_misaki_us.json"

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
var _model_failed_state := false
var _pending_text := ""
var _pending_voice_role := "narrator"
var _pending_speed := 1.0


func _ready() -> void:
	if not OS.has_feature("android"):
		runtime_unavailable.emit()
		return
	# Copy the offline voice pack even if the optional Android speech bridge
	# is missing. This keeps the local model files ready for a later plugin build.
	_prepare_and_load_nano_model()


func _connect_plugin_signal(signal_name: String, callback: Callable) -> void:
	if _plugin != null and _plugin.has_signal(signal_name):
		if not _plugin.is_connected(signal_name, callback):
			_plugin.connect(signal_name, callback)


func _prepare_and_load_nano_model() -> void:
	if _model_loading:
		return
	_model_failed_state = false
	_model_loading = true
	var model_path := _copy_asset_if_missing(NANO_MODEL_RESOURCE, NANO_MODEL_USER_PATH)
	var voices_path := _copy_asset_if_missing(VOICES_RESOURCE, VOICES_USER_PATH)
	var vocab_path := _copy_asset_if_missing(VOCAB_RESOURCE, VOCAB_USER_PATH)
	var lexicon_path := _copy_asset_if_missing(LEXICON_RESOURCE, LEXICON_USER_PATH)
	if model_path.is_empty() or voices_path.is_empty() or vocab_path.is_empty() or lexicon_path.is_empty():
		_model_loading = false
		model_failed.emit("The offline voice files could not be copied into game storage. Please reinstall the game and try again.")
		return

	if not Engine.has_singleton(ANDROID_PLUGIN_NAME):
		_model_loading = false
		runtime_unavailable.emit()
		return
	_plugin = Engine.get_singleton(ANDROID_PLUGIN_NAME)
	_connect_plugin_signal("model_ready", _on_model_ready)
	_connect_plugin_signal("model_failed", _on_model_failed)
	_connect_plugin_signal("speech_started", _on_plugin_speech_started)
	_connect_plugin_signal("speech_finished", _on_plugin_speech_finished)
	_connect_plugin_signal("speech_failed", _on_plugin_speech_failed)
	if not _plugin.has_method(LOAD_MODEL_METHOD):
		_model_loading = false
		runtime_unavailable.emit()
		return
	var accepted: bool = _plugin.call(
		LOAD_MODEL_METHOD, model_path, voices_path, vocab_path, lexicon_path
	)
	if not accepted:
		_model_loading = false
		if not _plugin.call("isModelReady"):
			_model_failed_state = true
			model_failed.emit("The offline voice engine could not start. Please try again after installing the voice component.")


func _copy_asset_if_missing(source_path: String, target_path: String) -> String:
	var absolute_target := ProjectSettings.globalize_path(target_path)
	var directory_error := DirAccess.make_dir_recursive_absolute(absolute_target.get_base_dir())
	if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
		return ""
	var source := FileAccess.open(source_path, FileAccess.READ)
	if source == null:
		return ""
	var expected_size := source.get_length()
	if FileAccess.file_exists(target_path):
		var existing := FileAccess.open(target_path, FileAccess.READ)
		if existing != null:
			var existing_size := existing.get_length()
			existing.close()
			if existing_size == expected_size:
				source.close()
				return absolute_target
	var bytes := source.get_buffer(expected_size)
	source.close()
	if bytes.size() != expected_size:
		return ""
	var destination := FileAccess.open(target_path, FileAccess.WRITE)
	if destination == null:
		return ""
	destination.store_buffer(bytes)
	destination.flush()
	var write_ok := destination.get_error() == OK
	destination.close()
	if not write_ok:
		return ""
	var verification := FileAccess.open(target_path, FileAccess.READ)
	if verification == null:
		return ""
	var saved_size := verification.get_length()
	verification.close()
	return absolute_target if saved_size == expected_size else ""

func speak(text: String, voice_role: String, speed: float = 1.0) -> bool:
	var clean_text := text.strip_edges()
	if clean_text.is_empty():
		return false
	if not is_available():
		runtime_unavailable.emit()
		return false
	if not _plugin.call("isModelReady"):
		_pending_text = clean_text
		_pending_voice_role = voice_role
		_pending_speed = speed
		return true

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
	_pending_text = ""
	if _plugin != null and _plugin.has_method(STOP_METHOD):
		_plugin.call(STOP_METHOD)


func backend_name() -> String:
	return "kitten_nano_android"


func is_available() -> bool:
	return (
		_plugin != null
		and _plugin.has_method(SYNTHESIZE_METHOD)
		and _plugin.has_method("isModelReady")
		and not _model_failed_state
	)


func _on_model_ready(description: String) -> void:
	_model_loading = false
	model_ready.emit(description)
	if not _pending_text.is_empty():
		var queued_text := _pending_text
		var queued_role := _pending_voice_role
		var queued_speed := _pending_speed
		_pending_text = ""
		speak(queued_text, queued_role, queued_speed)


func _on_model_failed(message: String) -> void:
	_model_loading = false
	_model_failed_state = true
	_pending_text = ""
	model_failed.emit(message)


func _on_plugin_speech_started() -> void:
	speech_started.emit()


func _on_plugin_speech_finished() -> void:
	speech_finished.emit()


func _on_plugin_speech_failed(message: String) -> void:
	speech_failed.emit(message)
