class_name MobilePerformanceGovernor
extends Node
## Conservative frame pacing for phones. It uses only public Godot runtime
## signals (frame rate and battery percentage); Android thermal sensors are not
## exposed by the current project, so this is a protective load governor, not a
## certified temperature monitor.

signal profile_changed(profile: String, message: String)

const SAMPLE_INTERVAL := 4.0
const LOW_FPS_THRESHOLD := 27.0
const RECOVERY_FPS_THRESHOLD := 36.0
const LOW_BATTERY_PERCENT := 20

var profile: String = "balanced"
var app_active: bool = true
var _sample_elapsed: float = 0.0
var _low_samples: int = 0
var _stable_samples: int = 0
var _last_fps: float = 0.0
var _last_battery_percent: int = -1


func _ready() -> void:
	# 40 FPS keeps movement responsive while avoiding an unnecessary 60 FPS
	# workload on phones that have limited cooling or battery capacity.
	Engine.max_fps = 40
	Engine.max_physics_steps_per_frame = 4
	set_process(true)


func _process(delta: float) -> void:
	if not app_active:
		return
	_sample_elapsed += delta
	if _sample_elapsed < SAMPLE_INTERVAL:
		return
	_sample_elapsed = 0.0
	_last_fps = Engine.get_frames_per_second()
	_last_battery_percent = OS.get_power_percent()
	var battery_is_low := _last_battery_percent >= 0 and _last_battery_percent <= LOW_BATTERY_PERCENT
	if battery_is_low or (_last_fps > 0.0 and _last_fps < LOW_FPS_THRESHOLD):
		_low_samples += 1
		_stable_samples = 0
	else:
		_low_samples = 0
		if (profile == "cool" and _last_fps >= 28.0 or profile == "balanced" and _last_fps >= RECOVERY_FPS_THRESHOLD) and not battery_is_low:
			_stable_samples += 1
		else:
			_stable_samples = 0
	if _low_samples >= 2 and profile != "cool":
		_apply_profile("cool", "Phone load is being reduced to keep gameplay steady and conserve battery.")
	elif _stable_samples >= 4 and profile == "cool":
		_apply_profile("balanced", "Performance is stable. Normal visual effects are restored.")
	elif _stable_samples >= 4 and profile == "balanced":
		_apply_profile("high", "Your phone has stable performance. Full visual resolution is enabled.")


func set_app_active(value: bool) -> void:
	app_active = value
	if not app_active:
		Engine.max_fps = 5
	else:
		_sample_elapsed = 0.0
		_low_samples = 0
		_stable_samples = 0
		Engine.max_fps = 30 if profile == "cool" else 40


func _apply_profile(next_profile: String, message: String) -> void:
	profile = next_profile
	Engine.max_fps = 30 if profile == "cool" else 40
	profile_changed.emit(profile, message)


func get_status() -> Dictionary:
	return {
		"profile": profile,
		"frame_limit": Engine.max_fps,
		"frames_per_second": _last_fps,
		"battery_percent": _last_battery_percent,
		"active": app_active
	}
