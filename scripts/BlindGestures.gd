extends Node
## Predictable touch navigation for the game's accessible interface.

var hud: MobileHUD
var _points: Dictionary = {}
var _gesture_start: Vector2 = Vector2.ZERO
var _gesture_end: Vector2 = Vector2.ZERO
var _finger_count := 0
var _threshold := 76.0
var _focused_index := -1

func setup(target: MobileHUD) -> void:
	hud = target
	set_process_input(true)

func _input(event: InputEvent) -> void:
	if hud == null or not bool(GameManager.settings.get("accessibility_enabled", false)):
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

		if fingers >= 2:
			_handle_multi(delta, fingers)
		else:
			_handle_swipe(delta)
		get_viewport().set_input_as_handled()

	elif event is InputEventScreenDrag and _points.has(event.index):
		_points[event.index] = event.position
		_gesture_end = _centroid(_points)

func _centroid(points: Dictionary) -> Vector2:
	var total := Vector2.ZERO
	for value in points.values():
		total += value
	return total / float(maxi(1, points.size()))

func _handle_swipe(delta: Vector2) -> void:
	if absf(delta.x) >= absf(delta.y):
		_move_focus(1 if delta.x < 0.0 else -1)
	elif delta.y < 0.0:
		_move_focus(1)
	else:
		_move_focus(-1)

func _handle_multi(delta: Vector2, fingers: int) -> void:
	if fingers >= 3:
		hud.show_menu(hud._in_story)
	elif delta.y < -_threshold:
		_select_action(["jump", "leap", "hop", "cross"])
	elif delta.y > _threshold:
		_select_action(["run", "sprint", "escape", "flee"])
	elif delta.x < -_threshold:
		hud.toggle_menu()
	elif delta.x > _threshold:
		hud.show_menu(false)

func _available_buttons() -> Array[Button]:
	var result: Array[Button] = []
	var candidates := hud.find_children("*", "Button", true, false)
	for node in candidates:
		var button := node as Button
		if button != null and button.is_visible_in_tree() and button.is_inside_tree() and not button.disabled:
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

	if current == -1:
		_focused_index = 0 if direction > 0 else buttons.size() - 1
	else:
		_focused_index = posmod(current + direction, buttons.size())

	var target := buttons[_focused_index]
	target.grab_focus()
	hud.speak(String(target.text))

func _select_action(words: Array[String]) -> void:
	for i in hud._current_options.size():
		var choice := String(hud._current_options[i]).to_lower()
		for word in words:
			if choice.contains(word):
				hud.call("_on_choice", i)
				return
	hud.speak("That action is not available in this scene. Swipe up or down to explore the available controls.")

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_points.clear()
