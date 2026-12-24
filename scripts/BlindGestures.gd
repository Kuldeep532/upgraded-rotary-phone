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
var _last_tap_msec := 0
var _reader_close_pending := false
const ROUTINE_ANNOUNCEMENT_GAP := 4.0
const DOUBLE_TAP_WINDOW_MSEC := 550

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
		_handle_builtin_reader_input(event)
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

func _handle_builtin_reader_input(event: InputEvent) -> void:
	# The game reader owns its own touch gestures; no phone TalkBack service is needed.
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if _points.is_empty():
				_gesture_start = touch.position
				_gesture_end = touch.position
				_finger_count = 0
			_points[touch.index] = touch.position
			_finger_count = maxi(_finger_count, _points.size())
			get_viewport().set_input_as_handled()
			return
		if _points.has(touch.index):
			_gesture_end = touch.position
			_points.erase(touch.index)
			if not _points.is_empty():
				_gesture_end = _centroid(_points)
		if _points.is_empty():
			var delta := _gesture_end - _gesture_start
			var fingers := _finger_count
			_finger_count = 0
			if fingers >= 2 and delta.y > _threshold and absf(delta.y) > absf(delta.x):
				_close_builtin_reader()
			elif fingers == 1:
				if delta.length() >= _threshold:
					var next := delta.x > 0.0 if absf(delta.x) >= absf(delta.y) else delta.y > 0.0
					_move_focus(1 if next else -1)
				else:
					_handle_reader_tap(delta)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and _points.has(event.index):
		_points[event.index] = event.position
		_gesture_end = _centroid(_points)
		get_viewport().set_input_as_handled()


func _handle_reader_tap(delta: Vector2) -> void:
	if delta.length() > 24.0:
		return
	var now := Time.get_ticks_msec()
	if _last_tap_msec > 0 and now - _last_tap_msec <= DOUBLE_TAP_WINDOW_MSEC:
		_last_tap_msec = 0
		_activate_focused_control()
		return
	_last_tap_msec = now
	if get_viewport().gui_get_focus_owner() == null:
		_move_focus(1)


func _activate_focused_control() -> void:
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null or not focused.is_visible_in_tree():
		hud.speak("No control is selected. Swipe to move between controls.", false)
		return
	if focused is CheckBox or focused is CheckButton:
		var check := focused as BaseButton
		check.button_pressed = not check.button_pressed
		check.toggled.emit(check.button_pressed)
	elif focused is BaseButton:
		(focused as BaseButton).pressed.emit()
	elif focused is LineEdit:
		(focused as LineEdit).grab_focus()
	else:
		hud.announce_action(String(focused.accessibility_name))


func _close_builtin_reader() -> void:
	if _reader_close_pending:
		return
	_reader_close_pending = true
	hud.speak("Game screen reader is turning off.", true, 0.85)
	get_tree().create_timer(1.2).timeout.connect(func():
		GameManager.complete_accessibility_setup(true, false)
		_reader_close_pending = false
	)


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

func _available_buttons() -> Array[Control]:
	var result: Array[Control] = []
	var search_root: Node = hud._modal_box if hud._dim.visible else hud
	for node in search_root.find_children("*", "Control", true, false):
		var control := node as Control
		if control == null or not control.is_visible_in_tree() or control.focus_mode == Control.FOCUS_NONE:
			continue
		if control is BaseButton or control is LineEdit or control is Range:
			if control is BaseButton and (control as BaseButton).disabled:
				continue
			result.append(control)
	return result


func _move_focus(direction: int) -> void:
	var controls := _available_buttons()
	if controls.is_empty():
		hud.speak("No available controls.")
		return
	var current := -1
	var focused := get_viewport().gui_get_focus_owner()
	for i in controls.size():
		if controls[i] == focused:
			current = i
			break
	var next := 0 if current == -1 and direction > 0 else (controls.size() - 1 if current == -1 else posmod(current + direction, controls.size()))
	controls[next].grab_focus()
	if controls[next] is CheckBox or controls[next] is CheckButton:
		var check := controls[next] as BaseButton
		hud.announce_action(check.text + (", on" if check.button_pressed else ", off"))
	elif controls[next] is LineEdit:
		hud.announce_action("Text field. " + (controls[next] as LineEdit).placeholder_text)
	elif controls[next] is Range:
		hud.announce_action(String(controls[next].accessibility_name))

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_points.clear()
