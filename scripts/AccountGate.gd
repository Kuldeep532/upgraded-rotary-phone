extends CanvasLayer
## Accessible username-and-password sign-in for Jungle Survival.
## The Supabase service key stays on the server; this screen uses only the public key.

signal authenticated(profile: Dictionary)
signal play_offline_requested

const SUPABASE_URL := "https://cpbwiarqlvtlnwbkmpws.supabase.co"
const SUPABASE_PUBLISHABLE_KEY := "sb_publishable_7uUT1Hx6rRj7Nv6N9qa7og_-dqxZ4j3"
const ACCOUNT_FUNCTION_URL := SUPABASE_URL + "/functions/v1/jungle-account"
const SESSION_PATH := "user://jungle_online_session.cfg"

var _request: HTTPRequest
var _username: LineEdit
var _password: LineEdit
var _gender: OptionButton
var _gender_row: VBoxContainer
var _status: Label
var _title: Label
var _description: Label
var _main_button: Button
var _switch_button: Button
var _offline_button: Button
var _mode := "login"
var _pending_action := ""
var _busy := false
var _profile: Dictionary = {}


func _ready() -> void:
	layer = 100
	_build_screen()
	_request = HTTPRequest.new()
	_request.timeout = 25.0
	add_child(_request)
	_request.request_completed.connect(_on_request_completed)
	_restore_saved_session()


func open_gate() -> void:
	show()


func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = Color(0.012, 0.035, 0.055, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(center)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(640, 650)
	scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	scroll.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	center.add_child(scroll)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(600, 0)
	panel.add_theme_stylebox_override("panel", _panel_style())
	scroll.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	margin.add_child(content)

	_title = _label("Jungle Survival", 38, Color(0.95, 0.82, 0.42))
	content.add_child(_title)

	_description = _label("Sign in with your username and password. You do not need an email address.", 22, Color(0.9, 0.94, 0.96))
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_description)

	var username_label := _label("Username", 22, Color.WHITE)
	content.add_child(username_label)
	_username = LineEdit.new()
	_username.name = "UsernameField"
	_username.placeholder_text = "Enter username"
	_username.custom_minimum_size = Vector2(0, 66)
	_username.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_username.focus_mode = Control.FOCUS_ALL
	_username.accessibility_name = "Username"
	_username.accessibility_description = "Enter your game username."
	_username.virtual_keyboard_enabled = true
	content.add_child(_username)

	var password_label := _label("Password", 22, Color.WHITE)
	content.add_child(password_label)
	_password = LineEdit.new()
	_password.name = "PasswordField"
	_password.placeholder_text = "Enter password"
	_password.secret = true
	_password.custom_minimum_size = Vector2(0, 66)
	_password.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_password.focus_mode = Control.FOCUS_ALL
	_password.accessibility_name = "Password"
	_password.accessibility_description = "Enter your account password. The characters are hidden while typing."
	_password.virtual_keyboard_enabled = true
	content.add_child(_password)

	_gender_row = VBoxContainer.new()
	_gender_row.add_theme_constant_override("separation", 8)
	var gender_label := _label("Choose your character type", 22, Color.WHITE)
	_gender_row.add_child(gender_label)
	_gender = OptionButton.new()
	_gender.custom_minimum_size = Vector2(0, 66)
	_gender.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gender.focus_mode = Control.FOCUS_ALL
	_gender.accessibility_name = "Character type"
	_gender.accessibility_description = "Choose Male or Female. The game selects a character automatically."
	_gender.add_item("Male", 0)
	_gender.add_item("Female", 1)
	_gender_row.add_child(_gender)
	_gender_row.visible = false
	content.add_child(_gender_row)

	_status = _label("", 20, Color(1.0, 0.83, 0.5))
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.accessibility_name = "Sign-in message"
	_status.accessibility_description = "Messages about signing in or creating an account appear here."
	content.add_child(_status)

	_main_button = _make_button("Log in", _submit)
	content.add_child(_main_button)

	_switch_button = _make_button("Create a new account", _switch_mode)
	content.add_child(_switch_button)

	_offline_button = _make_button("Continue offline", _continue_offline)
	content.add_child(_offline_button)

	var note := _label("Offline play keeps your existing story progress on this phone. An online account is used for future online features.", 18, Color(0.72, 0.82, 0.86))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(note)


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.085, 0.105, 0.98)
	style.border_color = Color(0.3, 0.55, 0.55, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style


func _label(value: String, font_size: int, colour: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _make_button(value: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(0, 68)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 22)
	button.accessibility_name = value
	button.pressed.connect(action)
	return button


func _switch_mode() -> void:
	if _busy:
		return
	if _mode == "login":
		_mode = "register"
		_title.text = "Create your account"
		_description.text = "Choose a username and password. No email address is needed. The game selects your character from your choice."
		_gender_row.visible = true
		_main_button.text = "Create account"
		_main_button.accessibility_name = "Create account"
		_switch_button.text = "Back to log in"
		_switch_button.accessibility_name = "Back to log in"
	else:
		_mode = "login"
		_title.text = "Jungle Survival"
		_description.text = "Sign in with your username and password. You do not need an email address."
		_gender_row.visible = false
		_main_button.text = "Log in"
		_main_button.accessibility_name = "Log in"
		_switch_button.text = "Create a new account"
		_switch_button.accessibility_name = "Create a new account"
	_status.text = ""


func _submit() -> void:
	if _busy:
		return
	var username_value := _username.text.strip_edges()
	var password_value := _password.text
	if username_value.is_empty() or password_value.is_empty():
		_status.text = "Enter both your username and password."
		return
	var payload := {
		"action": _mode,
		"username": username_value,
		"password": password_value
	}
	if _mode == "register":
		payload["gender"] = "female" if _gender.selected == 1 else "male"
	_send_request(payload, _mode)


func _restore_saved_session() -> void:
	var config := ConfigFile.new()
	if config.load(SESSION_PATH) != OK:
		return
	var refresh_token := String(config.get_value("session", "refresh_token", ""))
	if refresh_token.is_empty():
		return
	_status.text = "Checking your saved account…"
	_send_request({"action": "refresh", "refresh_token": refresh_token}, "refresh")


func _send_request(payload: Dictionary, action: String) -> void:
	_busy = true
	_pending_action = action
	_set_controls_enabled(false)
	if action != "refresh":
		_status.text = "Please wait. Connecting securely…"
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"apikey: " + SUPABASE_PUBLISHABLE_KEY,
		"Authorization: Bearer " + SUPABASE_PUBLISHABLE_KEY
	])
	var error := _request.request(
		ACCOUNT_FUNCTION_URL,
		headers,
		HTTPClient.METHOD_POST,
		JSON.stringify(payload)
	)
	if error != OK:
		_busy = false
		_set_controls_enabled(true)
		_status.text = "Could not connect. Check your internet connection and try again."


func _on_request_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_busy = false
	_set_controls_enabled(true)
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if response_code == 200 and typeof(parsed) == TYPE_DICTIONARY and parsed.has("session") and parsed.has("profile"):
		_save_session(parsed)
		_profile = parsed["profile"]
		_status.text = "Your account is ready."
		hide()
		authenticated.emit(_profile.duplicate(true))
		return

	var error_key := ""
	if typeof(parsed) == TYPE_DICTIONARY:
		error_key = String(parsed.get("error", ""))
	if _pending_action == "refresh":
		if response_code == 401 or response_code == 404:
			_clear_saved_session()
			_status.text = "Please sign in again. Your saved account has expired."
		else:
			_status.text = "We could not reach your online account. You can continue offline or try again later."
	else:
		_status.text = _friendly_error(error_key)


func _friendly_error(error_key: String) -> String:
	match error_key:
		"LOGIN_DETAILS_NOT_MATCH":
			return "The username or password is incorrect."
		"USERNAME_FORMAT":
			return "Use 3 to 20 letters, numbers or underscores for your username."
		"PASSWORD_LENGTH":
			return "Your password must contain at least 8 characters."
		"USERNAME_TAKEN":
			return "That username is already in use. Choose another one."
		"SPECIAL_PROFILE_PASSWORD_INCORRECT":
			return "This special profile needs the password assigned to it."
		"SPECIAL_PROFILE_ALREADY_CLAIMED":
			return "This special profile has already been activated."
		"CHOOSE_GENDER":
			return "Choose Male or Female."
		_:
			return "We could not connect to your account. Check your internet connection and try again."


func _save_session(data: Dictionary) -> void:
	var session: Dictionary = data.get("session", {})
	var config := ConfigFile.new()
	config.set_value("session", "refresh_token", String(session.get("refresh_token", "")))
	config.set_value("session", "username", String(data.get("profile", {}).get("username", "")))
	config.save(SESSION_PATH)


func _clear_saved_session() -> void:
	var config := ConfigFile.new()
	config.set_value("session", "refresh_token", "")
	config.set_value("session", "username", "")
	config.save(SESSION_PATH)


func _set_controls_enabled(enabled: bool) -> void:
	_username.editable = enabled
	_password.editable = enabled
	_gender.disabled = not enabled
	_main_button.disabled = not enabled
	_switch_button.disabled = not enabled
	_offline_button.disabled = not enabled


func _continue_offline() -> void:
	if _busy:
		return
	hide()
	play_offline_requested.emit()
