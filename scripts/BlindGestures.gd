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
var _move_timer := 0.0
var _last_surroundings := ""
var _observed_scene_text := ""
var _reader_close_pending := false
var _last_reader_tap_msec := 0
var _last_reader_tap_control_id := 0
var _drag_accumulator := Vector2.ZERO
var _drag_moved := false
var _drag_last_direction := ""
var _drag_last_report := ""
var _last_spoken_navigation := ""
var _gesture_started_in_swipe_area := false
var _joystick_touch_index := -1
# Keep the confirmation window long enough for deliberate, screen-reader-led interaction.
# This matches the 1.8-second timing described in the in-game tutorial.
const DOUBLE_TAP_WINDOW_MSEC := 1800

func setup(target: MobileHUD, world_target: WorldCity, audio_target: ProceduralAudio) -> void:
	hud = target
	world = world_target
	audio = audio_target
	set_process_input(true)
	set_process(false)

func _input(event: InputEvent) -> void:
	if hud == null:
		return
	# When enabled, the game's reader owns gameplay touch exploration and
	# action selection. TalkBack remains a separate Android accessibility service.
	if not hud._screen_reader_active():
		return
	# Let the joystick receive its own touch and drag events. The built-in
	# screen reader handles every other gameplay gesture, but must not swallow
	# the single joystick's movement input.
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and hud.is_in_joystick_area(touch.position):
			_joystick_touch_index = touch.index
			return
		if not touch.pressed and touch.index == _joystick_touch_index:
			_joystick_touch_index = -1
			return
	elif event is InputEventScreenDrag and event.index == _joystick_touch_index:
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
			if _points.size() == 1:
				_gesture_started_in_swipe_area = hud.is_in_swipe_area(touch.position)
			else:
				_gesture_started_in_swipe_area = _gesture_started_in_swipe_area and hud.is_in_swipe_area(touch.position)
			if _points.size() > 1:
				_gesture_start = _centroid(_points)
			_finger_count = maxi(_finger_count, _points.size())
			get_viewport().set_input_as_handled()
			return
		if _points.has(touch.index):
			_points[touch.index] = touch.position
			# Capture the final centroid while every finger is still down.
			# Later finger releases must not replace it with a single-finger point.
			if _points.size() == _finger_count:
				_gesture_end = _centroid(_points)
			_points.erase(touch.index)
		if _points.is_empty():
			var delta := _gesture_end - _gesture_start
			var fingers := _finger_count
			_finger_count = 0
			if _drag_moved and fingers == 1 and hud._in_story and not hud._decision_active:
				_announce_navigation_change(_drag_last_report)
			elif fingers == 1 and not hud._in_story and delta.length() <= 72.0:
				# Menu taps are classified separately from swipes. A little finger
				# drift must not turn a deliberate double tap into navigation.
				_handle_reader_tap(delta, _gesture_end)
			elif delta.length() >= _threshold and _gesture_started_in_swipe_area:
				_handle_reader_swipe(delta, fingers)
			elif fingers == 1 and not _drag_moved:
				_handle_reader_tap(delta, _gesture_end)
			_gesture_started_in_swipe_area = false
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and _points.has(event.index):
		var previous_position: Vector2 = _points[event.index]
		_points[event.index] = event.position
		_gesture_end = _centroid(_points)
		if _points.size() == 1 and _gesture_started_in_swipe_area and hud._in_story and not hud._blocked and not hud._decision_active:
			_drag_accumulator += event.position - previous_position
			if _drag_accumulator.length() >= 22.0:
				_move_reader_by_drag(_drag_accumulator)
				_drag_accumulator = Vector2.ZERO
		get_viewport().set_input_as_handled()


func _handle_reader_tap(delta: Vector2, tap_position: Vector2) -> void:
	if delta.length() > 24.0:
		return
	# Focus follows the finger and remains there until another control is touched
	# or the player deliberately moves focus with a swipe.
	var target := _reader_control_at(tap_position)
	if target == null:
		_last_reader_tap_msec = 0
		_last_reader_tap_control_id = 0
		return
	target.grab_focus()
	hud.accessibility_sound_requested.emit("focus")
	if hud._in_story:
		var gameplay_id := target.get_instance_id()
		var gameplay_now := Time.get_ticks_msec()
		if _last_reader_tap_control_id == gameplay_id and _last_reader_tap_msec > 0 and gameplay_now - _last_reader_tap_msec <= DOUBLE_TAP_WINDOW_MSEC:
			_last_reader_tap_msec = 0
			_last_reader_tap_control_id = 0
			_activate_focused_control(target)
		else:
			_last_reader_tap_msec = gameplay_now
			_last_reader_tap_control_id = gameplay_id
			var gameplay_name := String(target.accessibility_name)
			if gameplay_name.is_empty() and target is BaseButton:
				gameplay_name = (target as BaseButton).text
			if gameplay_name.is_empty():
				gameplay_name = "Control"
			hud.speak(gameplay_name + ". Double tap to activate.", false)
		return
	var target_id := target.get_instance_id()
	var now := Time.get_ticks_msec()
	if _last_reader_tap_control_id == target_id and _last_reader_tap_msec > 0 and now - _last_reader_tap_msec <= DOUBLE_TAP_WINDOW_MSEC:
		_last_reader_tap_msec = 0
		_last_reader_tap_control_id = 0
		_activate_focused_control(target)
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

func _activate_focused_control(control: Control = null) -> void:
	# Use the exact control under the user's finger. Focus ownership can update
	# one frame later on Android, so querying the viewport here can activate
	# nothing (or a previously focused control).
	var focused: Control = control if control != null else get_viewport().gui_get_focus_owner()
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
	var report := world.move_with_direction(direction, 0.8)
	var direction_name := ""
	if absf(direction.x) >= absf(direction.y):
		direction_name = "right" if direction.x > 0.0 else "left"
	else:
		direction_name = "back" if direction.y > 0.0 else "forward"
	_drag_moved = true
	_drag_last_direction = direction_name
	_drag_last_report = report
	if audio != null and world.last_move_succeeded:
		if report.to_lower().contains("jump") or report.to_lower().contains("crossed the river"):
			audio.play_cue("splash")
		else:
			audio.play_cue("footstep")
	_last_surroundings = report
	_announce_navigation_change(report)



func _announce_navigation_change(report: String) -> void:
	var clean := report.strip_edges()
	if clean.is_empty():
		_last_spoken_navigation = ""
		return
	var scene_id := hud._current_scene_id
	if scene_id != _observed_scene_text:
		_observed_scene_text = scene_id
		_last_spoken_navigation = ""
	if clean == _last_spoken_navigation:
		return
	_last_spoken_navigation = clean
	# Movement narration is reserved for actionable hazards or a meaningful route change.
	var lower := clean.to_lower()
	var actionable := (
		lower.contains("river")
		or lower.contains("tree ahead")
		or lower.contains("high cliff")
		or lower.contains("stairs")
		or lower.contains("jump")
		or lower.contains("waterfall")
		or lower.contains("narva")
		or lower.contains("climbing")
		or lower.contains("gold marker")
		or lower.contains("mission site")
	)
	if actionable:
		hud.speak(clean, false, 0.88)


func _handle_reader_swipe(delta: Vector2, fingers: int) -> void:
	var vertical := absf(delta.y) > absf(delta.x)
	if fingers >= 4:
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
	# Three-finger gestures are deliberately left without game actions so
	# Android accessibility gestures are not repurposed by the game.
	if fingers == 3:
		return
	if fingers == 2:
		if vertical and delta.y < -_threshold:
			if hud._in_story and not hud._decision_active:
				hud.mission_guide_requested.emit()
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
			var report := world.move_with_direction(direction, 0.8)
			if audio != null and world.last_move_succeeded:
				if report.to_lower().contains("jump") or report.to_lower().contains("crossed the river"):
					audio.play_cue("splash")
				else:
					audio.play_cue("footstep")
			_last_surroundings = report
			_announce_navigation_change(report)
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
	_last_surroundings = report
	_announce_navigation_change(report)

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
	hud.accessibility_sound_requested.emit("focus")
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
	hud.accessibility_sound_requested.emit("focus")
	var label := String(controls[next].accessibility_name)
	if controls[next] is BaseButton:
		var button := controls[next] as BaseButton
		if label.is_empty():
			label = button.text
		if button is CheckBox or button is CheckButton:
			label += ", " + ("on" if button.button_pressed else "off")
	elif controls[next] is LineEdit:
		label = "Text field. " + (controls[next] as LineEdit).placeholder_text
	elif controls[next] is Range and label.is_empty():
		label = "Adjustable control"
	if label.is_empty():
		label = "Control"
	hud.announce_action(label + ". Double tap to activate.")

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_points.clear()
