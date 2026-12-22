class_name TTSBackend
extends Node
## Stable speech interface used by the game.
## A new engine only needs to implement this contract; gameplay stays unchanged.

signal runtime_unavailable
signal model_ready(description: String)
signal model_failed(message: String)
signal speech_started
signal speech_finished
signal speech_failed(message: String)


func initialize() -> void:
	pass


func speak(_text: String, _voice_role: String, _speed: float = 1.0) -> bool:
	return false


func stop() -> void:
	pass


func is_available() -> bool:
	return false


func backend_name() -> String:
	return "unavailable"
