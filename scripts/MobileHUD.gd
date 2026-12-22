class_name MobileHUD
extends CanvasLayer
## Text-first, thumb-friendly UI: large choice buttons at the bottom, adjustable text size,
## high-contrast theme, read-aloud (text-to-speech), optional 3D panel, menus and story log.
## Keyboard: 1-4 choose, M menu, L log, C calm, R read aloud, V toggle 3D.

signal choice_selected(index: int)
signal story_chosen(index: int)
signal next_story_requested
signal replay_requested
signal calm_requested
signal blocking_changed(blocked: bool)
signal avatar_selected(value: String)
signal accessibility_sound_requested(sound_name: String)
signal gameplay_tutorial_start_requested(story_index: int)

const ACCENT := Color(1.0, 0.86, 0.1)
const GOOD := Color(0.45, 1.0, 0.65)

var view_container: SubViewportContainer
var view_vp: SubViewport

var _bg: ColorRect
var _title: Label
var _status: Label
var _scroll: ScrollContainer
var _text: Label
var _feedback: Label
var _choices: VBoxContainer
var _btn_view: Button
var _dim: ColorRect
var _modal_box: VBoxContainer
var _modal_kind: String = ""
var _blocked: bool = false
var _in_story: bool = false
var _choice_count: int = 0
var _current_text: String = ""
var _current_options: Array = []
var _current_child_line: String = ""
var _current_female_line: String = ""
var _current_male_line: String = ""
var _log_lines: Array = []
var _fb_tween: Tween
var _calm_tween: Tween
var _erase_armed: bool = false
var _listen_button: Button
var _last_accessibility_announcement: String = ""
var _tutorial_step: int = 0
var _tutorial_return_to_setup: bool = false

const SCREEN_READER_TUTORIAL := [
	{"title": "Phone screen reader notice", "body": "For the game screen reader, turn TalkBack off using your phone's configured Volume Up and Volume Down shortcut. Please do not turn it off from Accessibility Settings for this game. Keep the shortcut available so you can turn TalkBack back on after leaving the game. The shortcut may need to be enabled first and can vary by phone."},
	{"title": "Welcome to Jungle Guardian", "body": "The game has its own spoken guidance. It reads controls, menus, story information and choices using the speech voice installed on your phone. You can close this tutorial now if you have already read it. You can open it again any time from Settings."},
	{"title": "Move through menus and controls", "body": "On menus and setup screens, swipe one finger left or right to move focus between controls. Swipe up or down to move through the available controls. The focused control is spoken. Tap to activate it. A gentle tone can confirm focus and button presses when sound effects are enabled."},
	{"title": "Read stories and choices", "body": "When a story scene appears, its title, story text and available choices can be read aloud. Turn on Read each scene aloud in Settings for automatic reading. Choose Listen to hear the current story and choices again. Gameplay movement has a separate tutorial before each story begins."}
]


func _ready() -> void:
	layer = 10
	_build()
	GameManager.settings_changed.connect(apply_style)
	apply_style()


# ------------------------------------------------------------ helpers

func _box(bg: Color, border: Color, bw: int, radius: int, margin: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	return sb


func _label(size: int, col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _btn_font() -> int:
	return clampi(int(GameManager.settings["text_size"]) - 4, 24, 52)


func _button(text: String, cb: Callable, size: int = 0, height: float = 96.0) -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = text
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(0, height)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", size if size > 0 else _btn_font())
	b.add_theme_stylebox_override("normal", _box(Color(0.08, 0.08, 0.1), Color.WHITE, 3, 14, 12))
	b.add_theme_stylebox_override("hover", _box(Color(0.2, 0.2, 0.0), ACCENT, 4, 14, 12))
	b.add_theme_stylebox_override("pressed", _box(ACCENT, Color.WHITE, 4, 14, 12))
	b.add_theme_stylebox_override("focus", _box(Color(0.2, 0.2, 0.0), ACCENT, 5, 14, 12))
	b.add_theme_stylebox_override("disabled", _box(Color(0.1, 0.1, 0.1), Color(0.4, 0.4, 0.4), 2, 14, 12))
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", ACCENT)
	b.add_theme_color_override("font_pressed_color", Color.BLACK)
	b.add_theme_color_override("font_disabled_color", Color(0.5, 0.5, 0.5))
	b.pressed.connect(cb)
	b.pressed.connect(func(): accessibility_sound_requested.emit("click"))
	b.focus_entered.connect(func():
		announce_action(b.text)
		accessibility_sound_requested.emit("focus")
	)
	return b


func _clear(box: Control) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()


# ------------------------------------------------------------ build

func _build() -> void:
	_bg = ColorRect.new()
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 56)
	margin.add_theme_constant_override("margin_bottom", 40)
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	margin.add_child(vb)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	vb.add_child(top)
	_title = _label(32, ACCENT)
	_title.text = "Jungle Guardian"
	top.add_child(_title)
	var log_btn := _button("LOG", _open_log, 26, 72.0)
	log_btn.custom_minimum_size = Vector2(130, 72)
	top.add_child(log_btn)
	var menu_btn := _button("MENU", toggle_menu, 26, 72.0)
	menu_btn.custom_minimum_size = Vector2(150, 72)
	top.add_child(menu_btn)

	_status = _label(22, Color(0.8, 0.95, 1.0))
	vb.add_child(_status)

	view_container = SubViewportContainer.new()
	view_container.stretch = true
	view_container.custom_minimum_size = Vector2(0, 480)
	view_container.mouse_filter = Control.MOUSE_FILTER_STOP
	view_container.visible = false
	view_vp = SubViewport.new()
	view_vp.own_world_3d = true
	view_vp.size = Vector2i(1032, 480)
	view_container.add_child(view_vp)
	vb.add_child(view_container)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(_scroll)
	_text = _label(36, Color.WHITE)
	_text.text = "Welcome, guardian. Open the MENU and choose a story to begin. Everything is text first, and every sound has a written caption."
	_scroll.add_child(_text)

	_feedback = _label(28, Color.WHITE)
	_feedback.add_theme_stylebox_override("normal", _box(Color(0, 0, 0, 0.9), ACCENT, 3, 14, 14))
	_feedback.visible = false
	vb.add_child(_feedback)

	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 10)
	vb.add_child(_choices)

	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 10)
	vb.add_child(bottom)
	_listen_button = _button("LISTEN", speak_current, 24, 76.0)
	_listen_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(_listen_button)
	_btn_view = _button("3D VIEW: OFF", _toggle_view, 24, 76.0)
	_btn_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(_btn_view)
	var calm := _button("CALM", func(): calm_requested.emit(), 24, 76.0)
	calm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(calm)

	_dim = ColorRect.new()
	_dim.color = Color(0, 0, 0, 0.88)
	_dim.visible = false
	add_child(_dim)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var mm := MarginContainer.new()
	mm.add_theme_constant_override("margin_left", 24)
	mm.add_theme_constant_override("margin_right", 24)
	mm.add_theme_constant_override("margin_top", 64)
	mm.add_theme_constant_override("margin_bottom", 48)
	_dim.add_child(mm)
	mm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _box(Color(0.02, 0.03, 0.03), ACCENT, 5, 20, 24))
	mm.add_child(pc)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pc.add_child(sc)
	_modal_box = VBoxContainer.new()
	_modal_box.add_theme_constant_override("separation", 14)
	_modal_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_modal_box)


func apply_style() -> void:
	if _bg == null:
		return
	var hc: bool = bool(GameManager.settings.get("accessibility_enabled", false)) and bool(GameManager.settings["high_contrast"])
	_bg.color = Color.BLACK if hc else Color(0.07, 0.15, 0.13)
	var sz: int = int(GameManager.settings["text_size"]) if bool(GameManager.settings.get("accessibility_enabled", false)) else 36
	_text.add_theme_font_size_override("font_size", sz)
	_feedback.add_theme_font_size_override("font_size", maxi(24, sz - 6))
	for b in _choices.get_children():
		(b as Button).add_theme_font_size_override("font_size", _btn_font())
	var on: bool = bool(GameManager.settings["view_3d"])
	view_container.visible = on
	_btn_view.text = "3D VIEW: ON" if on else "3D VIEW: OFF"
	if _listen_button != null:
		_listen_button.disabled = not (bool(GameManager.settings.get("accessibility_enabled", false)) and bool(GameManager.settings.get("voice_enabled", false)))
	if not bool(GameManager.settings.get("voice_enabled", false)):
		DisplayServer.tts_stop()


# ------------------------------------------------------------ public API

func set_in_story(value: bool) -> void:
	_in_story = value


func show_scene(info: Dictionary) -> void:
	_current_text = String(info["text"])
	_text.text = _current_text
	_scroll.scroll_vertical = 0
	_title.text = String(info.get("header", ""))
	_status.text = String(info.get("status", ""))
	_clear(_choices)
	_current_options = info["choices"]
	_current_child_line = String(info.get("child_line", ""))
	_current_female_line = String(info.get("female_line", ""))
	_current_male_line = String(info.get("male_line", ""))
	_choice_count = _current_options.size()
	for i in _choice_count:
		var b := _button("%d. %s" % [i + 1, String(_current_options[i])], _on_choice.bind(i))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_choices.add_child(b)
	call_deferred("_announce_screen_content")


func set_log(lines: Array) -> void:
	_log_lines = lines


func show_feedback(text: String, good: bool = true, seconds: float = 6.0) -> void:
	_feedback.text = text
	_feedback.add_theme_color_override("font_color", GOOD if good else ACCENT)
	_feedback.visible = true
	if _fb_tween != null and _fb_tween.is_valid():
		_fb_tween.kill()
	_fb_tween = create_tween()
	_fb_tween.tween_interval(seconds)
	_fb_tween.tween_callback(func(): _feedback.visible = false)


func show_rest_banner(message: String) -> void:
	show_feedback(message + " Tap CALM for a breathing break.", true, 9.0)


func _announce_screen_content() -> void:
	if not bool(GameManager.settings.get("accessibility_enabled", false)):
		return
	if not bool(GameManager.settings.get("voice_enabled", false)) or not bool(GameManager.settings.get("auto_read", false)):
		return
	var parts: Array[String] = []
	if _title != null and _title.is_visible_in_tree() and _title.text.strip_edges() != "":
		parts.append(_title.text.strip_edges())
	if _status != null and _status.is_visible_in_tree() and _status.text.strip_edges() != "":
		parts.append(_status.text.strip_edges())
	if _text != null and _text.is_visible_in_tree() and _text.text.strip_edges() != "":
		parts.append(_text.text.strip_edges())
	if _modal_box != null and _dim.visible:
		for node in _modal_box.find_children("*", "Label", true, false):
			var modal_label := node as Label
			if modal_label != null and modal_label.is_visible_in_tree() and modal_label.text.strip_edges() != "":
				parts.append(modal_label.text.strip_edges())
	var buttons: Array[String] = []
	for node in find_children("*", "Button", true, false):
		var button := node as Button
		if button != null and button.is_visible_in_tree() and not button.disabled and button.text.strip_edges() != "":
			buttons.append(button.text.strip_edges())
	if not buttons.is_empty():
		parts.append("Available actions. " + ". ".join(buttons))
	var announcement := ". ".join(parts)
	if announcement == "" or announcement == _last_accessibility_announcement:
		return
	_last_accessibility_announcement = announcement
	speak(announcement)
	if _current_female_line != "":
		speak(_current_female_line, "female", false)
	if _current_male_line != "":
		speak(_current_male_line, "male", false)
	if _current_child_line != "":
		speak(_current_child_line, "child", false)


func announce_action(text: String) -> void:
	_last_accessibility_announcement = ""
	speak(text)


func _available_tts_voices() -> Array[Dictionary]:
	var all_voices: Array[Dictionary] = DisplayServer.tts_get_voices()
	var english: Array[Dictionary] = []
	for voice_info in all_voices:
		if String(voice_info.get("language", "")).to_lower().begins_with("en"):
			english.append(voice_info)
	return english if not english.is_empty() else all_voices


func _default_voice_for_role(voices: Array[Dictionary], role: String) -> String:
	for voice_info in voices:
		var identity := (String(voice_info.get("name", "")) + " " + String(voice_info.get("id", ""))).to_lower()
		var matches := false
		if role == "female":
			matches = identity.contains("female") or identity.contains("woman") or identity.contains("feminine")
		elif role == "male":
			matches = (identity.contains("male") and not identity.contains("female")) or identity.contains("masculine")
		elif role == "child":
			matches = identity.contains("child") or identity.contains("kid") or identity.contains("young")
		if matches:
			return String(voice_info.get("id", ""))
	return String(voices[0].get("id", "")) if not voices.is_empty() else ""


func _add_voice_selector(box: Control, title: String, setting_key: String, role: String) -> void:
	var label := _label(24, Color.WHITE)
	label.text = title
	box.add_child(label)
	var selector := OptionButton.new()
	selector.custom_minimum_size = Vector2(0, 76)
	selector.add_theme_font_size_override("font_size", 24)
	var voices := _available_tts_voices()
	var chosen := String(GameManager.settings.get(setting_key, ""))
	if voices.is_empty():
		selector.add_item("No installed voices found")
		selector.disabled = true
	else:
		var chosen_index := -1
		for voice_info in voices:
			var voice_id := String(voice_info.get("id", ""))
			var voice_name := String(voice_info.get("name", voice_id))
			var language := String(voice_info.get("language", ""))
			selector.add_item(voice_name + " (" + language + ")")
			selector.set_item_metadata(selector.item_count - 1, voice_id)
			if voice_id == chosen:
				chosen_index = selector.item_count - 1
		if chosen_index < 0:
			var default_id := _default_voice_for_role(voices, role)
			for item_index in selector.item_count:
				if String(selector.get_item_metadata(item_index)) == default_id:
					chosen_index = item_index
					break
		if chosen_index >= 0:
			selector.select(chosen_index)
			if chosen == "":
				GameManager.set_setting(setting_key, String(selector.get_item_metadata(chosen_index)))
		selector.item_selected.connect(func(item_index: int):
			GameManager.set_setting(setting_key, String(selector.get_item_metadata(item_index)))
			announce_action(title + ": " + selector.get_item_text(item_index))
		)
		selector.focus_entered.connect(func():
			if selector.selected >= 0:
				announce_action(title + ": " + selector.get_item_text(selector.selected))
		)
	selector.disabled = selector.disabled or not bool(GameManager.settings.get("voice_enabled", false))
	box.add_child(selector)
	var test_button := _button("Test selected voice", func():
		if selector.item_count > 0:
			_test_tts_voice(String(selector.get_item_metadata(selector.selected)), title)
	, 24, 72.0)
	test_button.disabled = selector.disabled or selector.item_count == 0
	box.add_child(test_button)


func _test_tts_voice(voice_id: String, title: String) -> void:
	if voice_id == "" or not bool(GameManager.settings.get("voice_enabled", false)):
		return
	DisplayServer.tts_stop()
	DisplayServer.tts_speak("This is the selected voice for " + title + ".", voice_id, int(float(GameManager.settings["volume"]) * 100.0))


func speak_current() -> void:
	var s := _current_text
	for i in _current_options.size():
		s += " Option %d. %s." % [i + 1, String(_current_options[i])]
	speak(s)
	if _current_child_line != "":
		speak(_current_child_line, "child", false)


func speak(text: String, voice_role: String = "", interrupt: bool = true) -> void:
	if not bool(GameManager.settings.get("accessibility_enabled", false)) or not bool(GameManager.settings.get("voice_enabled", false)):
		return
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		show_feedback("Read-aloud is not available on this device.", false)
		return
	var voices: Array[Dictionary] = _available_tts_voices()
	if voices.is_empty():
		show_feedback("No speech voice is installed on this device. Open your phone's text-to-speech settings and install a voice.", false)
		return
	var wanted_role := voice_role
	if wanted_role == "":
		wanted_role = "male" if String(GameManager.settings.get("avatar", "")) == "male" else "female"
	var voice_key := "tts_voice_" + wanted_role
	var selected_voice := String(GameManager.settings.get(voice_key, ""))
	var voice_exists := false
	for voice_info in voices:
		if String(voice_info.get("id", "")) == selected_voice:
			voice_exists = true
			break
	if not voice_exists:
		selected_voice = _default_voice_for_role(voices, wanted_role)
	if selected_voice == "":
		show_feedback("No compatible speech voice is available. Check your phone's text-to-speech settings.", false)
		return
	if interrupt:
		DisplayServer.tts_stop()
	DisplayServer.tts_speak(text, selected_voice, int(float(GameManager.settings["volume"]) * 100.0), 1.0, 1.0, 0, interrupt)


func toggle_menu() -> void:
	if _dim.visible and _modal_kind == "menu" and _in_story:
		close_modal()
	elif not _dim.visible:
		show_menu(_in_story)


func hide_all_panels() -> void:
	close_modal()


# ------------------------------------------------------------ modal

func _open_modal(kind: String) -> VBoxContainer:
	_modal_kind = kind
	_clear(_modal_box)
	_dim.visible = true
	_update_blocked()
	return _modal_box


func close_modal() -> void:
	if _calm_tween != null and _calm_tween.is_valid():
		_calm_tween.kill()
	_dim.visible = false
	_modal_kind = ""
	_update_blocked()


func _update_blocked() -> void:
	var b: bool = _dim.visible
	if b != _blocked:
		_blocked = b
		blocking_changed.emit(_blocked)


func _head(text: String, size: int, col: Color) -> Label:
	var l := _label(size, col)
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _add_toggle(box: Control, text: String, key: String) -> void:
	var cb := CheckButton.new()
	cb.text = text
	cb.button_pressed = bool(GameManager.settings[key])
	cb.disabled = key in ["high_contrast", "auto_read", "reduce_motion", "voice_enabled"] and not bool(GameManager.settings.get("accessibility_enabled", false))
	cb.custom_minimum_size = Vector2(0, 72)
	cb.add_theme_font_size_override("font_size", 30)
	cb.add_theme_color_override("font_color", Color.WHITE)
	cb.toggled.connect(func(on: bool):
		GameManager.set_setting(key, on)
		accessibility_sound_requested.emit("click")
		if key == "voice_enabled" and on and not bool(GameManager.settings.get("screen_reader_intro_seen", false)):
			_tutorial_return_to_setup = false
			_tutorial_step = 0
			call_deferred("show_screen_reader_tutorial")
	)
	cb.focus_entered.connect(func():
		announce_action(cb.text + (", on" if cb.button_pressed else ", off"))
		accessibility_sound_requested.emit("focus")
	)
	box.add_child(cb)


func show_menu(in_story: bool) -> void:
	_in_story = in_story
	_erase_armed = false
	var box := _open_modal("menu")
	box.add_child(_head("JUNGLE GUARDIAN", 48, ACCENT))
	var rep: Dictionary = GameManager.get_pacing_report()
	var info := _label(26, Color.WHITE)
	var ranger_line := "Character: " + GameManager.get_player_name() + " — " + GameManager.get_player_role() if GameManager.has_selected_avatar() else "Character not selected"
	info.text = ranger_line + "\n" + "%s | Played %s of about %s | Stories done %d/%d | Stars %d | Saved only on this device" % [
		GameManager.get_chapter_label(), GameManager.format_time(float(rep["played"])), GameManager.format_time(float(rep["target"])),
		GameManager.completed_count(), StoryData.count(), GameManager.total_stars()]
	box.add_child(info)
	box.add_child(_button("Choose or change your character", show_avatar_setup))
	box.add_child(_button("Voice and accessibility setup", show_accessibility_setup))
	box.add_child(_button("Screen reader tutorial", _open_tutorial_from_menu, 28, 92.0))
	box.add_child(_button("Gameplay gesture tutorial", _open_gameplay_tutorial_from_menu, 28, 92.0))
	if in_story:
		box.add_child(_button("Resume", close_modal))
	box.add_child(_head("STORY LEVELS", 36, ACCENT))
	var level_note := _label(23, Color(0.8, 0.95, 1.0))
	level_note.text = "Complete each level to unlock the next one. Completed levels stay available for replay."
	box.add_child(level_note)
	for i in StoryData.count():
		var s: Dictionary = StoryData.get_story(i)
		var res: Dictionary = GameManager.story_results.get(String(s["id"]), {})
		var unlocked: bool = GameManager.is_story_unlocked(i)
		var completed: bool = bool(res.get("completed", false))
		var line := "Level %d: %s" % [i + 1, String(s["title"])]
		if completed:
			line += " — Completed, %d stars" % int(res.get("stars", 1))
		elif unlocked:
			line += " — Unlocked"
		else:
			line += " — Locked; complete Level %d first" % i
		var b := _button(line, _on_story_button.bind(i))
		b.disabled = not unlocked
		box.add_child(b)
	box.add_child(HSeparator.new())
	box.add_child(_head("Accessibility", 36, ACCENT))
	var access_note := _label(23, Color(0.8, 0.95, 1.0))
	access_note.text = "Accessibility controls are " + ("enabled." if bool(GameManager.settings.get("accessibility_enabled", false)) else "off. Reopen Voice and accessibility setup to enable them.")
	box.add_child(access_note)
	_add_toggle(box, "Game screen reader", "voice_enabled")
	_add_toggle(box, "Read each scene aloud", "auto_read")
	_add_toggle(box, "High contrast", "high_contrast")
	_add_toggle(box, "Show 3D view (optional)", "view_3d")
	_add_toggle(box, "Reduce motion and light flashes", "reduce_motion")
	_add_toggle(box, "Sound effects", "sound")
	_add_toggle(box, "Gentle rest reminders", "rest_cues")
	box.add_child(_head("Speech voice matching", 30, ACCENT))
	var voice_note := _label(21, Color(0.8, 0.95, 1.0))
	voice_note.text = "Choose an installed phone voice for each character type. Voice names do not always reveal gender or age, so you can select the closest voice yourself. A child voice is available only if your phone has one installed."
	box.add_child(voice_note)
	_add_voice_selector(box, "Male characters and male guide", "tts_voice_male", "male")
	_add_voice_selector(box, "Female characters and female guide", "tts_voice_female", "female")
	_add_voice_selector(box, "Child characters", "tts_voice_child", "child")
	var tl := _label(26, Color.WHITE)
	tl.text = "Text size"
	box.add_child(tl)
	var ts := HSlider.new()
	ts.min_value = 26.0
	ts.max_value = 60.0
	ts.step = 2.0
	ts.value = float(GameManager.settings["text_size"])
	ts.editable = bool(GameManager.settings.get("accessibility_enabled", false))
	ts.custom_minimum_size = Vector2(0, 56)
	ts.value_changed.connect(func(v: float): GameManager.set_setting("text_size", int(v), false))
	ts.drag_ended.connect(func(_c: bool): GameManager.save_game())
	box.add_child(ts)
	var vl := _label(26, Color.WHITE)
	vl.text = "Volume"
	box.add_child(vl)
	var vs := HSlider.new()
	vs.min_value = 0.0
	vs.max_value = 1.0
	vs.step = 0.05
	vs.value = float(GameManager.settings["volume"])
	vs.custom_minimum_size = Vector2(0, 56)
	vs.value_changed.connect(func(v: float): GameManager.set_setting("volume", v, false))
	vs.drag_ended.connect(func(_c: bool): GameManager.save_game())
	box.add_child(vs)
	var eb := _button("Erase local progress", Callable(), 28)
	eb.pressed.connect(_on_erase.bind(eb))
	box.add_child(eb)


	call_deferred("_announce_screen_content")

func show_accessibility_setup() -> void:
	var box := _open_modal("accessibility_setup")
	box.add_child(_head("Voice and accessibility", 44, ACCENT))
	var intro := _label(28, Color.WHITE)
	intro.text = "Would you like spoken guidance and accessibility features while playing? Your choice is saved on this device. Menus, tabs and ordinary settings remain available either way."
	box.add_child(intro)
	box.add_child(_button("Enable voice and accessibility", _finish_accessibility_setup.bind(true, true), 28, 104.0))
	box.add_child(_button("Enable accessibility without spoken guidance", _finish_accessibility_setup.bind(true, false), 28, 104.0))
	box.add_child(_button("Continue without voice or accessibility features", _finish_accessibility_setup.bind(false, false), 28, 104.0))
	box.add_child(_button("Read screen reader tutorial", _open_tutorial_from_setup, 28, 104.0))
	box.add_child(_button("Read gameplay gesture tutorial", _open_gameplay_tutorial_from_menu, 28, 104.0))
	if bool(GameManager.settings.get("setup_completed", false)):
		box.add_child(_button("Cancel", close_modal))

	call_deferred("_announce_screen_content")

func _finish_accessibility_setup(accessibility_on: bool, voice_on: bool) -> void:
	GameManager.complete_accessibility_setup(accessibility_on, voice_on)
	close_modal()
	if voice_on and not bool(GameManager.settings.get("screen_reader_intro_seen", false)):
		_tutorial_return_to_setup = false
		_tutorial_step = 0
		show_screen_reader_tutorial()
	elif not GameManager.has_selected_avatar():
		show_avatar_setup(true)
	else:
		show_menu(_in_story)



func _open_tutorial_from_menu() -> void:
	_tutorial_return_to_setup = false
	_tutorial_step = 0
	show_screen_reader_tutorial()


func _open_tutorial_from_setup() -> void:
	_tutorial_return_to_setup = true
	_tutorial_step = 0
	show_screen_reader_tutorial()


func show_screen_reader_tutorial() -> void:
	var box := _open_modal("screen_reader_tutorial")
	var page: Dictionary = SCREEN_READER_TUTORIAL[_tutorial_step]
	box.add_child(_head("SCREEN READER TUTORIAL", 40, ACCENT))
	var progress := _label(24, Color(0.8, 0.95, 1.0))
	progress.text = "Lesson %d of %d" % [_tutorial_step + 1, SCREEN_READER_TUTORIAL.size()]
	box.add_child(progress)
	box.add_child(_head(String(page["title"]), 34, GOOD))
	var body := _label(28, Color.WHITE)
	body.text = String(page["body"])
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(body)
	box.add_child(_button("Read this lesson aloud", func(): speak(String(page["title"]) + ". " + String(page["body"])), 26, 84.0))
	var navigation := HBoxContainer.new()
	navigation.add_theme_constant_override("separation", 10)
	box.add_child(navigation)
	var previous := _button("Previous lesson", _tutorial_previous, 24, 88.0)
	previous.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	previous.disabled = _tutorial_step == 0
	navigation.add_child(previous)
	var next := _button("Next lesson", _tutorial_next, 24, 88.0)
	next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next.disabled = _tutorial_step >= SCREEN_READER_TUTORIAL.size() - 1
	navigation.add_child(next)
	box.add_child(_button("Close tutorial", _tutorial_back, 26, 84.0))
	call_deferred("_announce_screen_content")


func _tutorial_previous() -> void:
	_tutorial_step = maxi(0, _tutorial_step - 1)
	show_screen_reader_tutorial()


func _tutorial_next() -> void:
	_tutorial_step = mini(SCREEN_READER_TUTORIAL.size() - 1, _tutorial_step + 1)
	show_screen_reader_tutorial()


func _tutorial_back() -> void:
	GameManager.set_setting("screen_reader_intro_seen", true)
	if _tutorial_return_to_setup:
		show_accessibility_setup()
	else:
		show_menu(_in_story)


func show_gameplay_tutorial(story_index: int) -> void:
	var box := _open_modal("gameplay_tutorial")
	box.add_child(_head("GAMEPLAY CONTROLS", 42, ACCENT))
	var body := _label(30, Color.WHITE)
	body.text = "Before the story starts, learn the movement gestures. Swipe left to move left. Swipe right to move right. Swipe up to move forward. Swipe down to move back. Up and down never trigger a jump. If a mountain or cliff blocks the path, listen for the direction of the safe stairs and move that way. If a river is beside you, the game announces left or right. Swipe in the announced direction to jump across the river. You can close this lesson and read it again from Settings."
	box.add_child(body)
	box.add_child(_button("Read gameplay instructions aloud", func(): speak(body.text), 26, 84.0))
	if story_index >= 0:
		box.add_child(_button("Start game", func():
			close_modal()
			gameplay_tutorial_start_requested.emit(story_index)
		, 28, 96.0))
		box.add_child(_button("Close tutorial and start game", func():
			close_modal()
			gameplay_tutorial_start_requested.emit(story_index)
		, 26, 84.0))
	else:
		box.add_child(_button("Close tutorial", func(): show_menu(_in_story), 26, 84.0))
	call_deferred("_announce_screen_content")


func _open_after_game_tutorial() -> void:
	_open_tutorial_from_menu()


func _open_gameplay_tutorial_from_menu() -> void:
	show_gameplay_tutorial(-1)

func show_avatar_setup(_first_time: bool = false) -> void:
	var box := _open_modal("avatar")
	box.add_child(_head("Choose your ranger", 46, ACCENT))
	var intro := _label(28, Color.WHITE)
	intro.text = "Choose the playable character for your journey. Your choice is saved on this device and can be changed later in the menu."
	box.add_child(intro)
	var name_label := _label(26, Color.WHITE)
	name_label.text = "Your character name (optional)"
	box.add_child(name_label)
	var name_input := LineEdit.new()
	name_input.placeholder_text = "Enter your own name or keep the suggested name"
	name_input.text = String(GameManager.settings.get("player_name", ""))
	name_input.custom_minimum_size = Vector2(0, 76)
	name_input.add_theme_font_size_override("font_size", 28)
	name_input.focus_mode = Control.FOCUS_ALL
	box.add_child(name_input)
	var note := _label(23, Color(0.8, 0.95, 1.0))
	note.text = "Choose an avatar. The character's role and story lines will follow your choice. You can change both later."
	box.add_child(note)
	box.add_child(_button("Male avatar — Arjun, Field Ranger", _choose_avatar.bind("male", name_input), 30, 112.0))
	box.add_child(_button("Female avatar — Aarohi, Field Guide", _choose_avatar.bind("female", name_input), 30, 112.0))
	if GameManager.has_selected_avatar():
		box.add_child(_button("Keep current character", close_modal))

	call_deferred("_announce_screen_content")

func _choose_avatar(value: String, name_input: LineEdit = null) -> void:
	GameManager.set_setting("avatar", value, false)
	if name_input != null:
		GameManager.set_setting("player_name", name_input.text.strip_edges(), false)
	GameManager.save_game()
	close_modal()
	avatar_selected.emit(value)
	show_menu(_in_story)
	if bool(GameManager.settings.get("voice_enabled", false)) and not bool(GameManager.settings.get("screen_reader_intro_seen", false)):
		_tutorial_return_to_setup = false
		_tutorial_step = 0
		show_screen_reader_tutorial()


func _on_story_button(index: int) -> void:
	close_modal()
	story_chosen.emit(index)


func _on_erase(btn: Button) -> void:
	if not _erase_armed:
		_erase_armed = true
		btn.text = "Tap again to erase saved progress"
		return
	GameManager.reset_progress()
	show_menu(_in_story)


func show_summary(r: Dictionary) -> void:
	_in_story = false
	var box := _open_modal("summary")
	box.add_child(_head("Story complete!", 46, GOOD))
	box.add_child(_head(String(r.get("title", "")), 34, ACCENT))
	var stars: int = int(r.get("stars", 1))
	var body := _label(30, Color.WHITE)
	body.text = "Safety mastery: %d%%  (%s%s)\nTime: %s (story target about %s)\nGentle tips used: %d\nSaved on this device." % [
		int(r.get("score", 0)), "*".repeat(stars), "-".repeat(3 - stars),
		GameManager.format_time(float(r.get("time", 0.0))), GameManager.format_time(float(r.get("target_seconds", 0.0))),
		int(r.get("tips", 0))]
	box.add_child(body)
	var fact := _label(28, Color(0.8, 0.95, 1.0))
	fact.text = "Nature note: " + String(r.get("fact", ""))
	box.add_child(fact)
	if bool(r.get("all_done", false)):
		var fin := _label(32, GOOD)
		fin.text = "You finished every story. Thank you for being a Forest Guardian!"
		box.add_child(fin)
	if bool(r.get("fresh_adventure", false)):
		box.add_child(_button("Start another fresh adventure", _on_replay))
	elif int(r.get("next_index", -1)) >= 0:
		box.add_child(_button("Next story", _on_next))
	box.add_child(_button("Replay this story", _on_replay))
	box.add_child(_button("Menu", func(): show_menu(false)))

	call_deferred("_announce_screen_content")

func _on_next() -> void:
	close_modal()
	next_story_requested.emit()


func _on_replay() -> void:
	close_modal()
	replay_requested.emit()


func _open_log() -> void:
	if _dim.visible and _modal_kind == "log":
		close_modal()
		return
	if _dim.visible or not _in_story:
		return
	var box := _open_modal("log")
	box.add_child(_head("STORY LOG", 40, ACCENT))
	var l := _label(28, Color.WHITE)
	l.text = "\n".join(PackedStringArray(_log_lines))
	box.add_child(l)
	box.add_child(_button("Close", close_modal))

	call_deferred("_announce_screen_content")

func show_calm() -> void:
	var box := _open_modal("calm")
	var lbl := _head("Take a calm moment", 46, GOOD)
	box.add_child(lbl)
	box.add_child(_button("I feel ready", close_modal))
	_calm_tween = create_tween()
	for n in 3:
		_calm_tween.tween_callback(func(): lbl.text = "Breathe in...")
		_calm_tween.tween_interval(4.0)
		_calm_tween.tween_callback(func(): lbl.text = "Breathe out...")
		_calm_tween.tween_interval(4.0)
	_calm_tween.tween_callback(func(): lbl.text = "Nicely done. Ready when you are.")

	call_deferred("_announce_screen_content")

func _toggle_view() -> void:
	GameManager.set_setting("view_3d", not bool(GameManager.settings["view_3d"]))


func _on_choice(index: int) -> void:
	if _blocked:
		return
	choice_selected.emit(index)


# ------------------------------------------------------------ keyboard fallback

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var k: InputEventKey = event
	if not k.pressed or k.echo:
		return
	match k.keycode:
		KEY_1, KEY_2, KEY_3, KEY_4:
			var idx: int = int(k.keycode) - int(KEY_1)
			if not _blocked and idx < _choice_count:
				_on_choice(idx)
		KEY_M, KEY_ESCAPE:
			toggle_menu()
		KEY_L:
			_open_log()
		KEY_C:
			if not _blocked and _in_story:
				calm_requested.emit()
		KEY_R:
			if bool(GameManager.settings.get("accessibility_enabled", false)) and bool(GameManager.settings.get("voice_enabled", false)):
				speak_current()
		KEY_V:
			_toggle_view()
