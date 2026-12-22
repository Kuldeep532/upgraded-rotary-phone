extends Node
## Large, predictable touch gestures for blind players.
var hud: MobileHUD
var _points: Dictionary = {}
var _start: Vector2 = Vector2.ZERO
var _fingers := 0
var _last_tap_ms := 0
var _last_tap_pos := Vector2.ZERO
var _threshold := 72.0

func setup(target: MobileHUD) -> void:
	hud = target
	set_process_input(true)

func _input(event: InputEvent) -> void:
	if hud == null or not bool(GameManager.settings.get("accessibility_enabled", false)):
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			_points[t.index] = t.position
			if _points.size() == 1:
				_start = t.position
			_fingers = _points.size()
		else:
			var fingers := maxi(_fingers, _points.size())
			var delta := t.position - _start
			_points.erase(t.index)
			if not _points.is_empty():
				return
			if fingers >= 2:
				_handle_multi(delta, fingers)
			elif delta.length() < _threshold:
				_handle_tap(t.position)
			else:
				_handle_swipe(delta)
			_fingers = _points.size()
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		_points[event.index] = event.position

func _handle_tap(pos: Vector2) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_tap_ms < 420 and pos.distance_to(_last_tap_pos) < 90:
		_activate_focused()
		_last_tap_ms = 0
	else:
		_last_tap_ms = now
		_last_tap_pos = pos
		_announce_focus()

func _handle_swipe(delta: Vector2) -> void:
	if absf(delta.x) > absf(delta.y):
		_focus_choice(1 if delta.x < 0.0 else -1)
	elif delta.y < 0.0:
		_focus_choice(1)
	else:
		_focus_choice(-1)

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

func _focus_choice(direction: int) -> void:
	if hud._blocked:
		return
	var buttons: Array[Button] = []
	for child in hud._choices.get_children():
		if child is Button and not child.disabled:
			buttons.append(child)
	if buttons.is_empty():
		hud.speak("No game choices are available.")
		return
	var current := -1
	for i in buttons.size():
		if buttons[i].has_focus():
			current = i
			break
	var next := posmod(current + direction, buttons.size())
	buttons[next].grab_focus()
	hud.speak(String(buttons[next].text))

func _announce_focus() -> void:
	var focused := hud.get_viewport().gui_get_focus_owner()
	if focused is Button:
		hud.speak(String(focused.text))
	elif hud._in_story:
		hud.speak(hud._current_text)

func _activate_focused() -> void:
	var focused := hud.get_viewport().gui_get_focus_owner()
	if focused is Button and focused.is_visible_in_tree() and not focused.disabled:
		focused.emit_signal("pressed")
	else:
		_focus_choice(1)

func _select_action(words: Array[String]) -> void:
	for i in hud._current_options.size():
		var choice := String(hud._current_options[i]).to_lower()
		for word in words:
			if choice.contains(word):
				hud.call("_on_choice", i)
				return
	hud.speak("That action is not available in this scene. Swipe left or right to explore the choices.")
