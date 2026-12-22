class_name TTSBackendFactory
extends RefCounted
## Creates the selected speech engine without coupling gameplay to its implementation.

static func create_backend() -> TTSBackend:
	var backend_script: Script = load(TTSConfig.ACTIVE_BACKEND_SCRIPT)
	if backend_script == null:
		push_warning("The selected story voice engine could not be found.")
		return null
	var instance: Node = backend_script.new()
	if not instance is TTSBackend:
		push_warning("The selected story voice engine does not implement the speech interface.")
		instance.free()
		return null
	return instance as TTSBackend
