extends Node
## Accessible menu and gameplay gestures. Four-finger gestures are never used.

var hud: MobileHUD
var world: WorldCity
var audio: ProceduralAudio
var _points: Dictionary = {}
var _gesture_start: Vector2 = Vector2.ZERO
var _gesture_end: Vector2 = Vector2.ZERO
var _finger_count := 0
var _threshold := 44.0
var _announce_timer := 0.0
var _move_timer := 0.0
var _last_surroundings := ""
var _last_announcement_time := -10.0
const ROUTINE_ANNOUNCEMENT_GAP := 4.0

func setup(target: MobileHUD, world_target: WorldCity, audio_target: ProceduralAudio) -> void:
	hud = target
	world = world_target
	audio = audio_target
	set_process_input(true)
	set_process(true)

func _process(delta: float) -> void:
	if hud == null or not hud._in_story or hud._blocked:
		_announce_timer = 0.0
		_last_surroundings = ""
		return
	if not bool(GameManager.settings.get("accessibility_enabled", false)) or not bool(GameManager.settings.get("voice_enabled", false)):
		return
	_announce_timer += delta
	if _announce_timer < 0.5:
		return
	_announce_timer = 0.0
	var surroundings := world.describe_priority_surroundings()
	if surroundings.is_empty():
		_last_surroundings = ""
		return
	if surroundings == _last_surroundings or DisplayServer.tts_is_speaking():
		return
	var now := float(Time.get_ticks_msec()) / 1000.0
	var urgent := (
		surroundings.contains("High cliff")
		or surroundings.contains("River on your")
		or surroundings.contains("River ahead")
		or surroundings.contains("Tree ahead")
	)
	var minimum_gap := 1.5 if urgent else ROUTINE_ANNOUNCEMENT_GAP
	if now - _last_announcement_time < minimum_gap:
		return
	_last_surroundings = surroundings
	_last_announcement_time = now
	hud.speak(surroundings, false, 0.82)

func _input(event: InputEvent) -> void:
	if hud == null:
		return
	if bool(GameManager.settings.get("accessibility_enabled", false)) and bool(GameManager.settings.get("voice_enabled", false)):
		# Do not turn a TalkBack swipe or touch-exploration movement into a game action.
		# Native Android accessibility handles focus and activates only on its click action.
		_points.clear()
		_finger_count = 0
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if _points.is_empty():
				_gesture_start = touch.position
				_gesture_end = touch.position
			_points[touch.index] = touch.position
			_finger_count = maxi(_finger_count, _points.size())
			return
		if _points.has(touch.index):
			_points.erase(touch.index)
			_gesture_end = touch.position
		if not _points.is_empty():
			return
		var delta := _gesture_end - _gesture_start
		var fingers := _finger_count
		_finger_count = 0
		if delta.length() < _threshold:
			return
		if hud._in_story and not hud._blocked:
			_handle_gameplay_gesture(delta, fingers)
		elif bool(GameManager.settings.get("accessibility_enabled", false)) and bool(GameManager.settings.get("voice_enabled", false)):
			_handle_menu_gesture(delta, fingers)
		if hud._in_story or (bool(GameManager.settings.get("accessibility_enabled", false)) and bool(GameManager.settings.get("voice_enabled", false))):
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and _points.has(event.index):
		_points[event.index] = event.position
		_gesture_end = _centroid(_points)

func _centroid(points: Dictionary) -> Vector2:
	var total := Vector2.ZERO
	for value in points.values():
		total += value
	return total / float(maxi(1, points.size()))

func _handle_gameplay_gesture(delta: Vector2, fingers: int) -> void:
	# TalkBack owns its navigation gestures. In Screen Reader Mode, use the
	# labelled fallback controls instead; normal play keeps swipe-to-walk.
	if bool(GameManager.settings.get("accessibility_enabled", false)) and bool(GameManager.settings.get("voice_enabled", false)):
		return
	if fingers != 1:
		return
	var direction := Vector2.ZERO
	var direction_name := ""
	if absf(delta.x) >= absf(delta.y):
		direction = Vector2.LEFT if delta.x < 0.0 else Vector2.RIGHT
		direction_name = "left" if delta.x < 0.0 else "right"
	else:
		direction = Vector2(0.0, -1.0) if delta.y < 0.0 else Vector2(0.0, 1.0)
		direction_name = "forward" if delta.y < 0.0 else "back"
	var report := world.move_with_direction(direction)
	if audio != null and world.last_move_succeeded:
		if report.to_lower().contains("jumped"):
			audio.play_cue("splash")
		else:
			audio.play_cue("footstep")
	_last_surroundings = world.describe_surroundings()
	hud.speak("Moving " + direction_name + ". " + report)

func _handle_menu_gesture(delta: Vector2, fingers: int) -> void:
	if fingers >= 3 and absf(delta.y) > _threshold:
		hud.toggle_menu()
	elif fingers == 1:
		if absf(delta.x) >= absf(delta.y):
			_move_focus(1 if delta.x < 0.0 else -1)
		elif delta.y < 0.0:
			_move_focus(1)
		else:
			_move_focus(-1)

func _available_buttons() -> Array[Button]:
	var result: Array[Button] = []
	for node in hud.find_children("*", "Button", true, false):
		var button := node as Button
		if button != null and button.is_visible_in_tree() and not button.disabled:
			result.append(button)
	return result

func _move_focus(direction: int) -> void:
	var buttons := _available_buttons()
	if buttons.is_empty():
		hud.speak("No available controls.")
		return
	var current := -1
	var focused := get_viewport().gui_get_focus_owner()
	for i in buttons.size():
		if buttons[i] == focused:
			current = i
			break
	var next := 0 if current == -1 and direction > 0 else (buttons.size() - 1 if current == -1 else posmod(current + direction, buttons.size()))
	buttons[next].grab_focus()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_points.clear()
