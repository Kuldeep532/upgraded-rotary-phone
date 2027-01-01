extends CanvasLayer
## Online accounts are optional; your NIGHTRIFT adventure and progress remain on this phone.

signal authenticated(profile: Dictionary)
signal cached_profile_restored(profile: Dictionary)
signal play_offline_requested
signal admin_account_created(profile: Dictionary)
signal power_action_completed(action: String, result: Dictionary)
signal admin_control_completed(action: String, result: Dictionary)

const SUPABASE_URL := "https://cpbwiarqlvtlnwbkmpws.supabase.co"
const SUPABASE_PUBLISHABLE_KEY := "sb_publishable_7uUT1Hx6rRj7Nv6N9qa7og_-dqxZ4j3"
const ACCOUNT_FUNCTION_URL := SUPABASE_URL + "/functions/v1/jungle-account"
const SESSION_PATH := "user://jungle_online_session.cfg"

var _request: HTTPRequest
var _username: LineEdit
var _email: LineEdit
var _full_name: LineEdit
var _password: LineEdit
var _full_name_row: VBoxContainer
var _email_row: VBoxContainer
var _username_row: VBoxContainer
var _password_row: VBoxContainer
var _screen_reader_toggle: CheckButton
var _status: Label
var _title: Label
var _description: Label
var _main_button: Button
var _switch_button: Button
var _guest_button: Button
var _reset_button: Button
var _mode := "welcome"
var _pending_action := ""
var _busy := false
var _profile: Dictionary = {}
var _access_token := ""
var _email_dialog: ConfirmationDialog
var _email_prompt_field: LineEdit
var _password_recovery_flow: bool = false


func _ready() -> void:
	layer = 100
	_build_screen()
	_request = HTTPRequest.new()
	_request.timeout = 25.0
	add_child(_request)
	_request.request_completed.connect(_on_request_completed)
	var recovery_token := _read_password_recovery_token()
	if not recovery_token.is_empty():
		open_password_recovery(recovery_token)
	else:
		hide()
		_restore_saved_session()


func _read_password_recovery_token() -> String:
	for argument in OS.get_cmdline_args():
		var candidate := String(argument)
		if not candidate.begins_with("junglesurvival://auth/reset"):
			continue
		var fragment_at := candidate.find("#")
		if fragment_at < 0:
			return ""
		var values := {}
		for pair in candidate.substr(fragment_at + 1).split("&"):
			var separator := pair.find("=")
			if separator > 0:
				var key := pair.substr(0, separator).uri_decode()
				var value := pair.substr(separator + 1).uri_decode()
				values[key] = value
		if String(values.get("type", "")) == "recovery":
			return String(values.get("access_token", ""))
	return ""


func get_access_token() -> String:
	return _access_token

func request_my_powers() -> void:
	_send_request({"action": "my_powers"}, "my_powers", true)


func apply_for_power(power_id: String) -> void:
	_send_request({"action": "apply_power", "power_id": power_id}, "apply_power", true)


func load_power_admin() -> void:
	_send_request({"action": "admin_power_list"}, "admin_power_list", true)


func assign_power(username: String, power_id: String, enabled: bool = true) -> void:
	_send_request({"action": "admin_assign_power", "username": username, "power_id": power_id, "enabled": enabled}, "admin_assign_power", true)


func review_power(application_id: String, username: String, power_id: String, decision: String) -> void:
	_send_request({"action": "admin_review_power", "application_id": application_id, "username": username, "power_id": power_id, "decision": decision}, "admin_review_power", true)


func load_admin_accounts() -> void:
	_send_request({"action": "admin_list_accounts"}, "admin_list_accounts", true)


func set_account_status(username: String, disabled: bool) -> void:
	_send_request({"action": "admin_set_account_status", "username": username, "disabled": disabled}, "admin_set_account_status", true)


func create_family_account(username: String, password: String, gender: String, full_name: String) -> void:
	if _access_token.is_empty():
		admin_account_created.emit({"error": "ADMIN_ACCESS_REQUIRED"})
		return
	_send_request({"action": "admin_create", "username": username, "password": password, "gender": gender, "full_name": full_name}, "admin_create", true)


func open_password_recovery(access_token: String) -> void:
	if access_token.is_empty():
		return
	_access_token = access_token
	_password_recovery_flow = true
	_mode = "change_password"
	_render_mode()
	_password.text = ""
	_password.placeholder_text = "New password (at least 8 characters)"
	_status.text = "Choose a new password for your account."
	show()


func open_password_change() -> void:
	_password_recovery_flow = false
	if _access_token.is_empty():
		return
	_mode = "change_password"
	_render_mode()
	_password.text = ""
	_password.placeholder_text = "New password (at least 8 characters)"
	show()


func open_gate() -> void:
	_mode = "welcome"
	_render_mode()
	show()


func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = Color(0.012, 0.035, 0.055, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_left = 12
	center.offset_right = -12
	center.offset_top = 12
	center.offset_bottom = -12
	add_child(center)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	center.add_child(scroll)

	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel_style())
	scroll.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 22)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	margin.add_child(content)

	_title = _label("NIGHTRIFT", 40, Color(0.98, 0.84, 0.42))
	content.add_child(_title)
	_description = _label("", 22, Color(0.9, 0.94, 0.96))
	content.add_child(_description)

	_screen_reader_toggle = CheckButton.new()
	_screen_reader_toggle.text = "Enable Screen Reader Mode"
	_screen_reader_toggle.button_pressed = bool(GameManager.settings.get("accessibility_enabled", false))
	_screen_reader_toggle.custom_minimum_size = Vector2(0, 64)
	_screen_reader_toggle.add_theme_font_size_override("font_size", 21)
	_screen_reader_toggle.accessibility_name = "Enable Screen Reader Mode"
	_screen_reader_toggle.accessibility_description = "This game reading mode is off by default. Turn it on for spoken game controls and guidance."
	_screen_reader_toggle.toggled.connect(_on_screen_reader_toggled)
	content.add_child(_screen_reader_toggle)

	_username_row = _field_row(content, "Username", "Your username", "Username")
	_username = _username_row.get_child(1) as LineEdit
	_email_row = _field_row(content, "Email address", "Your email address", "Email address")
	_email = _email_row.get_child(1) as LineEdit
	_email.virtual_keyboard_type = LineEdit.KEYBOARD_EMAIL
	_full_name_row = _field_row(content, "Full name", "Enter your full name", "Full name")
	_full_name = _full_name_row.get_child(1) as LineEdit
	_password_row = _field_row(content, "Password", "Your password", "Password")
	_password = _password_row.get_child(1) as LineEdit
	_password.secret = true

	_status = _label("", 20, Color(1.0, 0.83, 0.5))
	content.add_child(_status)
	_main_button = _make_button("Log in", _on_main_button_pressed)
	content.add_child(_main_button)
	_switch_button = _make_button("Back", _switch_mode)
	content.add_child(_switch_button)
	_reset_button = _make_button("Reset password", _show_reset_mode)
	content.add_child(_reset_button)
	_guest_button = _make_button("Continue with Guest", _on_guest_button_pressed)
	content.add_child(_guest_button)
	_render_mode()


func _field_row(parent: Control, caption: String, hint: String, accessible_name: String) -> VBoxContainer:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	var label := _label(caption, 19, Color.WHITE)
	row.add_child(label)
	var field := LineEdit.new()
	field.placeholder_text = hint
	field.custom_minimum_size = Vector2(0, 64)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.focus_mode = Control.FOCUS_ALL
	field.accessibility_name = accessible_name
	field.accessibility_description = caption + ". " + hint
	field.virtual_keyboard_enabled = true
	field.add_theme_font_size_override("font_size", 21)
	field.add_theme_color_override("font_color", Color.WHITE)
	field.add_theme_color_override("font_placeholder_color", Color(0.72, 0.78, 0.82))
	field.add_theme_stylebox_override("normal", _input_style())
	field.add_theme_stylebox_override("focus", _input_focus_style())
	row.add_child(field)
	parent.add_child(row)
	return row


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.085, 0.105, 0.99)
	style.border_color = Color(0.3, 0.55, 0.55, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.set_content_margin_all(8)
	return style


func _input_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.015, 0.035, 0.045, 1.0)
	style.border_color = Color(0.62, 0.76, 0.78, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(12)
	return style


func _input_focus_style() -> StyleBoxFlat:
	var style := _input_style()
	style.border_color = Color(1.0, 0.82, 0.25, 1.0)
	style.set_border_width_all(4)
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
	button.custom_minimum_size = Vector2(0, 64)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 21)
	button.accessibility_name = value
	button.accessibility_description = value
	button.pressed.connect(action)
	return button


func _render_mode() -> void:
	_status.text = ""
	_guest_button.text = "Continue with Guest"
	_screen_reader_toggle.visible = _mode == "welcome"
	_username_row.visible = _mode in ["login", "reset"]
	_email_row.visible = _mode in ["login", "reset", "complete"]
	_full_name_row.visible = _mode == "complete"
	_password_row.visible = _mode in ["login", "change_password"]
	_main_button.visible = _mode != "welcome"
	_switch_button.visible = _mode in ["login", "reset"]
	_reset_button.visible = _mode == "login"
	_guest_button.visible = _mode == "welcome"
	match _mode:
		"welcome":
			_title.text = "Welcome to NIGHTRIFT"
			_description.text = "Explore the forest, protect people and wildlife, and continue your saved adventure. You can play as a guest without an account."
			_main_button.text = "Log in"
			_main_button.visible = true
			_reset_button.visible = false
		"login":
			_title.text = "Log in"
			_description.text = "Sign in to connect with other players and join a team. Niharika's exclusive companion support and advanced web-hero abilities are available only through Kuldeep's private profile. Your saved story progress stays on this phone."
			_main_button.text = "Log in"
			_switch_button.text = "Back"
		"reset":
			_title.text = "Reset password"
			_description.text = "Enter your username or recovery email. If an email is saved, a secure link will return to NIGHTRIFT so you can choose a new password."
			_main_button.text = "Send reset email"
			_switch_button.text = "Back to log in"
		"change_password":
			_title.text = "Change password"
			_description.text = "Choose a new password with at least 8 characters. Your account will stay signed in."
			_main_button.text = "Update password"
			_switch_button.text = "Back to Profile"
			_switch_button.visible = true
			_guest_button.visible = false
			_reset_button.visible = false
		"complete":
			_title.text = "Complete your profile"
			_description.text = "Add only the details needed for your game account. Your email is private. Age and date of birth are not required."
			_main_button.text = "Save profile"
			_switch_button.visible = false
			_guest_button.visible = false
			_reset_button.visible = false
	_main_button.accessibility_name = _main_button.text
	_switch_button.accessibility_name = _switch_button.text


func _switch_mode() -> void:
	if _busy:
		return
	if _mode in ["login", "change_password"]:
		hide()
		return
	if _mode == "reset":
		_mode = "login"
	else:
		_mode = "login"
	_render_mode()


func _on_main_button_pressed() -> void:
	if _mode == "welcome":
		_mode = "login"
		_render_mode()
	elif _mode == "email_prompt":
		_save_recovery_email()
	else:
		_submit()


func _on_guest_button_pressed() -> void:
	if _mode == "email_prompt":
		_skip_email_prompt()
	else:
		_continue_offline()




func open_profile_completion(profile: Dictionary) -> void:
	_profile = profile.duplicate(true)
	var config := ConfigFile.new()
	if config.load(SESSION_PATH) == OK:
		_access_token = String(config.get_value("session", "access_token", ""))
	_mode = "complete"
	_render_mode()
	_full_name.text = String(_profile.get("full_name", ""))
	_email.text = String(_profile.get("email", ""))
	show()


func continue_as_guest() -> void:
	_continue_offline()


func _show_reset_mode() -> void:
	if _busy:
		return
	_mode = "reset"
	_render_mode()


func _on_screen_reader_toggled(enabled: bool) -> void:
	GameManager.complete_accessibility_setup(true, enabled)
	GameManager.set_setting("screen_reader_preference_set", true)
	if enabled:
		DisplayServer.tts_speak("Game screen reader mode enabled.")
	else:
		DisplayServer.tts_stop()


func _submit() -> void:
	if _busy:
		return
	var username_value := _username.text.strip_edges()
	var email_value := _email.text.strip_edges().to_lower()
	var password_value := _password.text
	var payload: Dictionary = {}
	match _mode:
		"login":
			if username_value.is_empty() and email_value.is_empty():
				_status.text = "Enter your username or email address."
				return
			if password_value.is_empty():
				_status.text = "Enter your password."
				return
			payload = {"action": "login", "username": username_value, "email": email_value, "password": password_value}
		"reset":
			if username_value.is_empty() and email_value.is_empty():
				_status.text = "Enter your username or recovery email."
				return
			payload = {"action": "request_password_reset", "username": username_value, "email": email_value}
		"change_password":
			if _access_token.is_empty():
				_status.text = "Please sign in again before changing your password."
				return
			if password_value.length() < 8:
				_status.text = "Choose a password with at least 8 characters."
				return
			_send_request({"action": "update_password", "password": password_value}, "update_password", true)
			return
		"complete":
			if _access_token.is_empty():
				_status.text = "Please log in again to update your profile."
				return
			payload = {"action": "update_profile", "email": email_value, "full_name": _full_name.text.strip_edges()}
			_send_request(payload, "update_profile", true)
			return
	_send_request(payload, _mode)


func _restore_saved_session() -> void:
	var config := ConfigFile.new()
	if config.load(SESSION_PATH) != OK:
		_restore_cached_profile_offline()
		return
	var refresh_token := String(config.get_value("session", "refresh_token", ""))
	if refresh_token.is_empty():
		_restore_cached_profile_offline()
		return
	_status.text = "Checking your saved account…"
	_send_request({"action": "refresh", "refresh_token": refresh_token}, "refresh")


func _restore_cached_profile_offline() -> void:
	var config := ConfigFile.new()
	if config.load("user://jungle_player_profile.cfg") != OK:
		return
	var username := String(config.get_value("profile", "username", "")).strip_edges()
	if username.is_empty():
		return
	var cached := {
		"username": username,
		"full_name": String(config.get_value("profile", "full_name", "")),
		"email": String(config.get_value("profile", "email", "")),
		"character_id": String(config.get_value("profile", "character_id", "")),
		"badge_label": String(config.get_value("profile", "badge_label", "Player")),
		"profile_kind": String(config.get_value("profile", "profile_kind", "player")),
		"is_admin": bool(GameManager.settings.get("offline_profile_is_admin", false)),
		"is_account_manager": bool(GameManager.settings.get("is_account_manager", false)),
		"offline_cached": true,
		"previously_authenticated": bool(config.get_value("profile", "previously_authenticated", false))
	}
	cached_profile_restored.emit(cached)


func _send_request(payload: Dictionary, action: String, use_user_token: bool = false) -> void:
	_busy = true
	_pending_action = action
	_set_controls_enabled(false)
	if action != "refresh":
		_status.text = "Connecting securely. Please wait…"
	var bearer := _access_token if use_user_token else SUPABASE_PUBLISHABLE_KEY
	var headers := PackedStringArray(["Content-Type: application/json", "apikey: " + SUPABASE_PUBLISHABLE_KEY, "Authorization: Bearer " + bearer])
	var error := _request.request(ACCOUNT_FUNCTION_URL, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
	if error != OK:
		_busy = false
		_set_controls_enabled(true)
		_status.text = "Could not connect. Check your internet connection and try again."
		if action == "refresh":
			_restore_cached_profile_offline()
		if action in ["my_powers", "apply_power", "admin_power_list", "admin_assign_power", "admin_review_power"]:
			power_action_completed.emit(action, {"success": false, "error": "NETWORK_UNAVAILABLE"})
		elif action in ["admin_list_accounts", "admin_set_account_status"]:
			admin_control_completed.emit(action, {"success": false, "error": "NETWORK_UNAVAILABLE"})


func _on_request_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_busy = false
	_set_controls_enabled(true)
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if response_code == 200 and typeof(parsed) == TYPE_DICTIONARY:
		if _pending_action in ["my_powers", "apply_power", "admin_power_list", "admin_assign_power", "admin_review_power"]:
			power_action_completed.emit(_pending_action, parsed)
			return
		if _pending_action in ["admin_list_accounts", "admin_set_account_status"]:
			admin_control_completed.emit(_pending_action, parsed)
			return
		if _pending_action == "update_password" and bool(parsed.get("success", false)):
			_password.clear()
			if _password_recovery_flow:
				_password_recovery_flow = false
				_access_token = ""
				_clear_saved_session()
				_mode = "login"
				_render_mode()
				_status.text = "Your password has been reset. Please sign in with your new password."
			else:
				_status.text = "Your password has been changed successfully."
			return
		if _pending_action == "admin_create" and bool(parsed.get("success", false)):
			admin_account_created.emit(parsed)
			_status.text = "Player account created successfully."
			return
		if parsed.has("session") and parsed.has("profile"):
			_save_session(parsed)
			_access_token = String(parsed["session"].get("access_token", ""))
			_profile = parsed["profile"]
			if String(_profile.get("email", "")).is_empty() and _pending_action != "refresh":
				_show_add_email_prompt()
			else:
				_finish_sign_in()
			return
		if _pending_action == "reset" or parsed.has("message"):
			_mode = "login"
			_render_mode()
			_status.text = "If this account has a recovery email, a reset message has been sent."
			return
		if _pending_action == "update_profile" and parsed.has("profile"):
			_profile = parsed["profile"]
			_save_profile_locally()
			_finish_sign_in()
			return

	var error_key := ""
	if typeof(parsed) == TYPE_DICTIONARY:
		error_key = String(parsed.get("error", ""))
	if _pending_action in ["my_powers", "apply_power", "admin_power_list", "admin_assign_power", "admin_review_power"]:
		power_action_completed.emit(_pending_action, {"error": error_key, "success": false})
		return
	if _pending_action in ["admin_list_accounts", "admin_set_account_status"]:
		admin_control_completed.emit(_pending_action, {"error": error_key, "success": false})
		return
	if _pending_action == "admin_create":
		admin_account_created.emit({"error": error_key})
	if _pending_action == "refresh":
		_restore_cached_profile_offline()
		if response_code == 401 or response_code == 404:
			_clear_saved_session()
			_status.text = "Your saved profile is available for offline play. Sign in again when you have internet access."
		else:
			_status.text = "Your saved profile is available on this phone. You can continue playing offline."
	else:
		var friendly_message := _friendly_error(error_key)
		_status.text = friendly_message
		if _pending_action == "update_profile" and is_instance_valid(_email_dialog):
			_email_dialog.dialog_text = friendly_message


func _show_add_email_prompt() -> void:
	_username_row.visible = false
	_email_row.visible = false
	_full_name_row.visible = false
	_password_row.visible = false
	_screen_reader_toggle.visible = false
	_main_button.visible = false
	_switch_button.visible = false
	_reset_button.visible = false
	_guest_button.visible = false
	_title.text = "Welcome to NIGHTRIFT"
	_description.text = "Your account is ready."

	_email_dialog = ConfirmationDialog.new()
	_email_dialog.title = "Please add your email"
	_email_dialog.dialog_text = "Add an email address so you can reset your password if you forget it. You can choose No thanks and add it later. Your email is private."
	_email_dialog.get_ok_button().text = "Save email"
	_email_dialog.get_cancel_button().text = "No thanks"
	_email_dialog.min_size = Vector2i(440, 320)
	var popup_content := VBoxContainer.new()
	popup_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup_content.offset_left = 22
	popup_content.offset_right = -22
	popup_content.offset_top = 112
	popup_content.offset_bottom = -76
	popup_content.add_theme_constant_override("separation", 8)
	_email_dialog.add_child(popup_content)
	var popup_label := _label("Recovery email address", 19, Color.WHITE)
	popup_content.add_child(popup_label)
	_email_prompt_field = LineEdit.new()
	_email_prompt_field.placeholder_text = "Enter your email address"
	_email_prompt_field.custom_minimum_size = Vector2(0, 64)
	_email_prompt_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_email_prompt_field.virtual_keyboard_enabled = true
	_email_prompt_field.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	_email_prompt_field.accessibility_name = "Recovery email address"
	_email_prompt_field.accessibility_description = "Enter a private email address for password recovery."
	_email_prompt_field.add_theme_font_size_override("font_size", 20)
	popup_content.add_child(_email_prompt_field)
	_email_dialog.confirmed.connect(func():
		_email.text = _email_prompt_field.text.strip_edges().to_lower()
		_save_recovery_email()
	)
	_email_dialog.canceled.connect(_skip_email_prompt)
	add_child(_email_dialog)
	_email_dialog.popup_centered()


func _save_recovery_email() -> void:
	var value := _email.text.strip_edges().to_lower()
	if value.is_empty():
		_status.text = "Enter your email address."
		return
	_send_request({"action": "update_profile", "email": value, "full_name": String(_profile.get("full_name", ""))}, "update_profile", true)


func _skip_email_prompt() -> void:
	if is_instance_valid(_email_dialog):
		_email_dialog.queue_free()
		_email_dialog = null
	_finish_sign_in()


func _finish_sign_in() -> void:
	GameManager.set_online_session(_access_token)
	if is_instance_valid(_email_dialog):
		_email_dialog.queue_free()
		_email_dialog = null
	_save_profile_locally()
	hide()
	authenticated.emit(_profile.duplicate(true))


func _save_session(data: Dictionary) -> void:
	var session: Dictionary = data.get("session", {})
	_access_token = String(session.get("access_token", ""))
	var config := ConfigFile.new()
	config.set_value("session", "refresh_token", String(session.get("refresh_token", "")))
	config.set_value("session", "access_token", _access_token)
	config.set_value("session", "username", String(data.get("profile", {}).get("username", "")))
	config.save(SESSION_PATH)
	_save_profile_locally()


func _save_profile_locally() -> void:
	var config := ConfigFile.new()
	config.set_value("profile", "username", String(_profile.get("username", "")))
	config.set_value("profile", "full_name", String(_profile.get("full_name", "")))
	config.set_value("profile", "email", String(_profile.get("email", "")))
	config.set_value("profile", "character_id", String(_profile.get("character_id", "")))
	config.set_value("profile", "badge_label", String(_profile.get("badge_label", "Player")))
	config.set_value("profile", "profile_kind", String(_profile.get("profile_kind", "player")))
	# Written only after a successful account-service response.
	config.set_value("profile", "previously_authenticated", true)
	config.save("user://jungle_player_profile.cfg")


func _clear_saved_session() -> void:
	var config := ConfigFile.new()
	config.set_value("session", "refresh_token", "")
	config.set_value("session", "access_token", "")
	config.set_value("session", "username", "")
	config.save(SESSION_PATH)


func _friendly_error(error_key: String) -> String:
	match error_key:
		"LOGIN_DETAILS_NOT_MATCH":
			return "The username, email or password is incorrect."
		"SPECIAL_PROFILE_PASSWORD_INCORRECT":
			return "The password for this special profile is incorrect."
		"SPECIAL_PROFILE_ALREADY_CLAIMED":
			return "This special profile has already been activated."
		"EMAIL_FORMAT":
			return "Enter a valid email address."
		"EMAIL_ALREADY_USED":
			return "This email address is already linked to another account."
		"RECOVERY_EMAIL_REQUIRED":
			return "Add a recovery email to your profile before resetting your password."
		"ACCOUNT_DISABLED":
			return "This account has been suspended by the game administrator. Contact game support if you think this is a mistake."
		_:
			return "We could not complete this request. Check your connection and try again."


func _set_controls_enabled(enabled: bool) -> void:
	for control in [_username, _email, _full_name, _password, _main_button, _switch_button, _reset_button, _guest_button, _screen_reader_toggle]:
		if is_instance_valid(control):
			if control is LineEdit:
				control.editable = enabled
			elif control is BaseButton:
				control.disabled = not enabled


func _continue_offline() -> void:
	if _busy:
		return
	GameManager.clear_online_session()
	hide()
	play_offline_requested.emit()
