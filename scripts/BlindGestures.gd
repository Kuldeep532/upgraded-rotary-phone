extends Node
## Accessible menu and gameplay gestures. Four-finger shortcuts are available only while the game reader is on.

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
var _observed_scene_text := ""
var _scene_start_position := Vector3.ZERO
var _last_announcement_time := -10.0
var _reader_close_pending := false
var _reader_disable_armed_until_msec := 0
var _last_reader_tap_msec := 0
var _last_reader_tap_control_id := 0
var _drag_accumulator := Vector2.ZERO
var _drag_moved := false
var _drag_last_direction := ""
var _drag_last_report := ""
const DOUBLE_TAP_WINDOW_MSEC := 1000
const ROUTINE_ANNOUNCEMENT_GAP := 4.0
const READER_DISABLE_CONFIRM_WINDOW_MSEC := 5000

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
	if hud._current_text != _observed_scene_text:
		_observed_scene_text = hud._current_text
		_scene_start_position = world._player_position
		_last_surroundings = ""
	var surroundings := world.describe_priority_surroundings()
	if surroundings.is_empty():
		_last_surroundings = ""
		return
	var now := float(Time.get_ticks_msec()) / 1000.0
	var urgent := (
		surroundings.contains("High cliff")
		or surroundings.contains("River on your")
		or surroundings.contains("River ahead")
		or surroundings.contains("Tree ahead")
	)
	if surroundings == _last_surroundings or DisplayServer.tts_is_speaking():
		return
	var minimum_gap := 1.5 if urgent else ROUTINE_ANNOUNCEMENT_GAP
	if now - _last_announcement_time < minimum_gap:
		return
	_last_surroundings = surroundings
	_last_announcement_time = now
	hud.speak(surroundings, false, 0.82)

func _input(event: InputEvent) -> void:
	if hud == null:
		return
	# The built-in reader handles gestures only while explicitly enabled.
	# Otherwise Android TalkBack and the normal controls receive untouched input.
	if not (bool(GameManager.settings.get("accessibility_enabled", false)) and bool(GameManager.settings.get("voice_enabled", false))):
		return
	_handle_builtin_reader_input(event)

func _handle_builtin_reader_input(event: InputEvent) -> void:
	# The game reader owns its own touch gestures; no phone TalkBack service is needed.
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if _points.is_empty():
				_gesture_start = touch.position
				_gesture_end = touch.position
				_finger_count = 0
				_drag_accumulator = Vector2.ZERO
				_drag_moved = false
				_drag_last_direction = ""
				_drag_last_report = ""
			_points[touch.index] = touch.position
			if _points.size() > 1:
				_gesture_start = _centroid(_points)
			_finger_count = maxi(_finger_count, _points.size())
			get_viewport().set_input_as_handled()
			return
		if _points.has(touch.index):
			_points[touch.index] = touch.position
			_gesture_end = _centroid(_points)
			_points.erase(touch.index)
		if _points.is_empty():
			var delta := _gesture_end - _gesture_start
			var fingers := _finger_count
			_finger_count = 0
			if _drag_moved and fingers == 1 and hud._in_story and not hud._decision_active:
				hud.speak("Moving " + _drag_last_direction + ". " + _drag_last_report, false, 0.82)
			elif fingers == 1 and not hud._in_story and delta.length() <= 72.0:
				# Menu taps are classified separately from swipes. A little finger
				# drift must not turn a deliberate double tap into navigation.
				_handle_reader_tap(delta, _gesture_end)
			elif delta.length() >= _threshold:
				_handle_reader_swipe(delta, fingers)
			elif fingers == 1:
				_handle_reader_tap(delta, _gesture_end)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and _points.has(event.index):
		var previous_position: Vector2 = _points[event.index]
		_points[event.index] = event.position
		_gesture_end = _centroid(_points)
		if _points.size() == 1 and hud._in_story and not hud._blocked and not hud._decision_active:
			_drag_accumulator += event.position - previous_position
			if _drag_accumulator.length() >= 14.0:
				_move_reader_by_drag(_drag_accumulator)
				_drag_accumulator = Vector2.ZERO
		get_viewport().set_input_as_handled()


func _handle_reader_tap(delta: Vector2, tap_position: Vector2) -> void:
	if delta.length() > 72.0:
		return
	# Focus follows the finger and remains there until another control is touched
	# or the player deliberately moves focus with a swipe.
	var target := _reader_control_at(tap_position)
	if target == null:
		_last_reader_tap_msec = 0
		_last_reader_tap_control_id = 0
		hud.speak("No control is under your finger. Swipe to move between controls, or touch the control you want.", false)
		return
	target.grab_focus()
	# Direction buttons are movement controls: one tap moves once.
	if hud._in_story and hud._reader_move_buttons.has(target):
		_last_reader_tap_msec = 0
		_last_reader_tap_control_id = 0
		(target as BaseButton).pressed.emit()
		return
	var target_id := target.get_instance_id()
	var now := Time.get_ticks_msec()
	if _last_reader_tap_control_id == target_id and _last_reader_tap_msec > 0 and now - _last_reader_tap_msec <= DOUBLE_TAP_WINDOW_MSEC:
		_last_reader_tap_msec = 0
		_last_reader_tap_control_id = 0
		_activate_focused_control()
	else:
		_last_reader_tap_msec = now
		_last_reader_tap_control_id = target_id
		var label := String(target.accessibility_name)
		if label.is_empty() and target is BaseButton:
			label = (target as BaseButton).text
		if label.is_empty():
			label = "selected control"
		hud.speak("Selected " + label + ". Double tap this same control to activate it.", false)


func _reader_control_at(position: Vector2) -> Control:
	var root: Node = hud._modal_box if hud._dim.visible else (hud._choices if hud._in_story and hud._decision_active else hud)
	var best: Control = null
	var best_area := INF
	for node in root.find_children("*", "Control", true, false):
		var control := node as Control
		if control == null or not control.is_visible_in_tree():
			continue
		# Touch positions are viewport coordinates; Control rectangles are canvas-local.
		# Convert explicitly so taps remain accurate inside scaled CanvasLayers/SubViewports.
		var local_position := control.get_global_transform_with_canvas().affine_inverse() * position
		if not control.get_rect().has_point(local_position):
			continue
		if not (control is BaseButton or control is LineEdit or control is Range):
			continue
		if control is BaseButton and (control as BaseButton).disabled:
			continue
		var area := control.size.x * control.size.y
		if area < best_area:
			best = control
			best_area = area
	return best

func _activate_focused_control() -> void:
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null or not focused.is_visible_in_tree():
		hud.speak("No control is selected. Swipe to move between controls.", false)
		return
	if focused is CheckBox or focused is CheckButton:
		var check := focused as BaseButton
		check.set_pressed_no_signal(not check.button_pressed)
		check.toggled.emit(check.button_pressed)
	elif focused is BaseButton:
		(focused as BaseButton).pressed.emit()
	elif focused is LineEdit:
		(focused as LineEdit).grab_focus()
	else:
		hud.announce_action(String(focused.accessibility_name))


func _move_reader_by_drag(delta: Vector2) -> void:
	var direction := delta.normalized()
	var report := world.move_with_direction(direction)
	var direction_name := ""
	if absf(direction.x) >= absf(direction.y):
		direction_name = "right" if direction.x > 0.0 else "left"
	else:
		direction_name = "back" if direction.y > 0.0 else "forward"
	_drag_moved = true
	_drag_last_direction = direction_name
	_drag_last_report = report
	if audio != null and world.last_move_succeeded:
		if report.to_lower().contains("jump"):
			audio.play_cue("splash")
		else:
			audio.play_cue("footstep")
	_last_surroundings = world.describe_priority_surroundings()


func _handle_reader_swipe(delta: Vector2, fingers: int) -> void:
	var vertical := absf(delta.y) > absf(delta.x)
	var now := Time.get_ticks_msec()
	if fingers >= 4:
		_reader_disable_armed_until_msec = 0
		_last_reader_tap_msec = 0
		_last_reader_tap_control_id = 0
		if vertical and delta.y < -_threshold:
			hud.mission_guide_requested.emit()
		elif vertical and delta.y > _threshold:
			hud.open_quick_actions()
		elif not vertical and delta.x < -_threshold:
			_close_builtin_reader()
		elif not vertical and delta.x > _threshold:
			hud.speak("Exit confirmation opened. Swipe to focus Stay in the game or Exit game, then double tap.", true)
			hud.show_exit_confirmation()
		return
	if fingers == 3 and vertical:
		if delta.y > _threshold:
			_reader_disable_armed_until_msec = now + READER_DISABLE_CONFIRM_WINDOW_MSEC
			hud.speak("Screen reader off request started. To confirm, swipe up with three fingers within five seconds. Swipe left or right to cancel.", true)
			return
		if delta.y < -_threshold:
			if _reader_disable_armed_until_msec > now:
				_reader_disable_armed_until_msec = 0
				_close_builtin_reader()
			else:
				hud.speak("No screen reader off request is waiting. Swipe down with three fingers first.", true)
			return
	if fingers == 3 and not vertical:
		_reader_disable_armed_until_msec = 0
		hud.speak("Screen reader off request cancelled.", true)
		return
	if fingers == 2:
		_reader_disable_armed_until_msec = 0
		if vertical and delta.y < -_threshold:
			if hud._in_story and not hud._decision_active:
				_focus_control(hud._interact_button, "Mission Interact")
			else:
				_move_focus(1)
		elif not vertical and delta.x < -_threshold:
			_move_focus(-1)
		elif not vertical and delta.x > _threshold:
			_move_focus(1)
		elif vertical and delta.y > _threshold:
			var repeat_text := _last_surroundings
			if repeat_text.is_empty():
				repeat_text = "No new nearby hazard or direction has been announced."
			hud.speak(repeat_text, true)
		return
	if fingers == 1:
		_reader_disable_armed_until_msec = 0
		_last_reader_tap_msec = 0
		if hud._in_story and not hud._blocked and not hud._decision_active:
			# Free-roam movement is immediate: no button focus or confirmation step.
			var direction := Vector2.ZERO
			var direction_name := ""
			if absf(delta.x) >= absf(delta.y):
				direction = Vector2.LEFT if delta.x < 0.0 else Vector2.RIGHT
				direction_name = "left" if delta.x < 0.0 else "right"
			else:
				direction = Vector2.UP if delta.y < 0.0 else Vector2.DOWN
				direction_name = "forward" if delta.y < 0.0 else "back"
			var report := world.move_with_direction(direction)
			if audio != null and world.last_move_succeeded:
				if report.to_lower().contains("jump"):
					audio.play_cue("splash")
				else:
					audio.play_cue("footstep")
			_last_surroundings = world.describe_priority_surroundings()
			hud.speak("Moving " + direction_name + ". " + report, false, 0.82)
			return
		# During a decision, swipes browse the choices; no movement is possible.
		var next := delta.x > 0.0 if absf(delta.x) >= absf(delta.y) else delta.y > 0.0
		_move_focus(1 if next else -1)



func _close_builtin_reader() -> void:
	if _reader_close_pending:
		return
	_reader_close_pending = true
	hud.speak("Screen reader is turning off. You can turn it on again in Profile and Settings.", true, 0.85)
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
	# Mission prompts stop movement so the player can complete the required action.
	if hud._decision_active:
		return
	# The built-in reader handles its own directional swipes.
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
	var search_root: Node = hud._modal_box if hud._dim.visible else (hud._choices if hud._decision_active else hud)
	for node in search_root.find_children("*", "Control", true, false):
		var control := node as Control
		if control == null or not control.is_visible_in_tree() or control.focus_mode == Control.FOCUS_NONE:
			continue
		if hud._in_story and not hud._decision_active and hud._reader_move_buttons.has(control):
			continue
		if control is BaseButton or control is LineEdit or control is Range:
			if control is BaseButton and (control as BaseButton).disabled:
				continue
			result.append(control)
	return result


func _focus_control(control: Control, spoken_name: String) -> void:
	if control == null or not control.is_visible_in_tree() or control.focus_mode == Control.FOCUS_NONE:
		hud.speak(spoken_name + " is not available in this scene.", true)
		return
	control.grab_focus()
	_last_reader_tap_msec = 0
	_last_reader_tap_control_id = 0
	hud.speak(spoken_name + ". Double tap to activate.", true)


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
