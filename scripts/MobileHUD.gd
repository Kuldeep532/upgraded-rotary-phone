class_name MobileHUD
extends CanvasLayer

class TouchVirtualJoystick extends Control:
	signal axis_changed(value: Vector2)
	const RADIUS := 66.0
	var direction := Vector2.ZERO
	var _knob_offset := Vector2.ZERO
	var _touch_index := -1
	var _mouse_active := false

	func _ready() -> void:
		custom_minimum_size = Vector2(168.0, 168.0)
		mouse_filter = Control.MOUSE_FILTER_STOP
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			if event.pressed and _touch_index == -1:
				_touch_index = event.index
				_update_from_position(event.position)
			elif not event.pressed and event.index == _touch_index:
				_touch_index = -1
				_set_axis(Vector2.ZERO)
			accept_event()
		elif event is InputEventScreenDrag and event.index == _touch_index:
			_update_from_position(event.position)
			accept_event()
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			_mouse_active = event.pressed
			if _mouse_active:
				_update_from_position(event.position)
			else:
				_set_axis(Vector2.ZERO)
			accept_event()
		elif event is InputEventMouseMotion and _mouse_active:
			_update_from_position(event.position)
			accept_event()

	func _update_from_position(point: Vector2) -> void:
		var offset := point - size * 0.5
		if offset.length() > RADIUS:
			offset = offset.normalized() * RADIUS
		_knob_offset = offset
		var next_direction := offset / RADIUS
		if next_direction.length() < 0.18:
			next_direction = Vector2.ZERO
		_set_axis(next_direction)

	func _set_axis(value: Vector2) -> void:
		direction = value
		if direction == Vector2.ZERO:
			_knob_offset = Vector2.ZERO
		axis_changed.emit(direction)
		queue_redraw()

	func _draw() -> void:
		var center := size * 0.5
		draw_circle(center, RADIUS + 6.0, Color(0.02, 0.06, 0.03, 0.58))
		draw_arc(center, RADIUS, 0.0, TAU, 64, Color(0.88, 0.96, 0.84, 0.92), 4.0, true)
		draw_circle(center + _knob_offset, 24.0, Color(0.72, 0.88, 0.68, 0.96))

## Full-screen third-person action HUD with context-sensitive mission choices and swipe accessibility.

signal choice_selected(index: int)
signal story_chosen(index: int)
signal next_story_requested
signal replay_requested
signal blocking_changed(blocked: bool)
signal avatar_selected(value: String)
signal accessibility_sound_requested(sound_name: String)
signal gameplay_tutorial_start_requested(story_index: int)
signal safety_extension_requested
signal movement_requested(direction: Vector2)
signal movement_axis_changed(direction: Vector2)
signal action_prompt_changed(paused: bool)
signal jump_requested
signal inspect_requested
signal rescue_requested
signal weapon_requested
signal vehicle_travel_requested
signal building_requested
signal station_service_requested(service_id: String)
signal guardian_power_requested
signal flight_requested
signal teleport_requested
signal teleport_back_requested
signal firecraft_requested
signal pickup_requested
signal equip_requested
signal attack_requested
signal fire_requested
signal weapon_cycle_requested
signal weapon_loadout_requested
signal weapon_select_requested(weapon_name: String)
signal nearby_shops_requested
signal eat_requested
signal drink_requested
signal rest_requested
signal inventory_item_use_requested(item_id: String)
signal shop_purchase_requested(item_id: String, quantity: int)
signal camera_view_requested
signal mission_guide_requested
signal teleport_room_requested
signal exit_requested
signal native_accessibility_setup_requested
signal login_requested
signal guest_requested
signal profile_completion_requested
signal location_requested
signal animal_companion_changed
signal team_requested
signal offline_squad_requested
signal marriage_requested
signal ceremony_hall_requested(kind: String)
signal team_mission_start_requested(seed: int)
signal team_voice_pressed
signal team_voice_released
signal admin_account_create_requested(username: String, password: String, gender: String, full_name: String)
signal password_change_requested
signal admin_account_list_requested
signal admin_account_status_requested(username: String, disabled: bool)
signal power_application_requested(power_id: String)
signal power_admin_list_requested
signal power_assignment_requested(username: String, power_id: String, enabled: bool)
signal power_review_requested(application_id: String, username: String, power_id: String, decision: String)

const ACCENT := Color(1.0, 0.86, 0.1)
const GOOD := Color(0.45, 1.0, 0.65)

# Prepared contextual control families for current and future story scenes.
const CONTEXT_ACTION_PRESETS := {
	"explore": ["interact", "jump"], "rescue": ["rescue", "interact"],
	"decision": ["decide", "interact"], "conversation": ["talk", "listen", "interact"],
	"observation": ["inspect", "photograph", "interact"], "navigation": ["map", "compass", "interact"],
	"wildlife": ["observe", "record", "interact"], "first_aid": ["first_aid", "call_help", "interact"],
	"river": ["jump", "cross", "rescue"], "climb": ["climb", "balance", "interact"],
	"vehicle": ["enter_vehicle", "exit_vehicle", "interact"], "boat": ["board_boat", "paddle", "leave_boat"],
	"weather": ["shelter", "check_weather", "interact"], "camp": ["rest", "light", "interact"],
	"repair": ["repair", "collect", "interact"], "planting": ["plant", "water", "interact"],
	"cleanup": ["collect", "sort", "dispose"], "tracking": ["track", "follow", "mark"],
	"photography": ["photograph", "zoom", "review"], "puzzle": ["inspect", "choose", "confirm"],
	"dialogue": ["talk", "listen", "decide"], "medical": ["first_aid", "reassure", "call_help"],
	"teamwork": ["signal_team", "guide", "assist"], "finish": ["confirm", "continue", "review"]
}

var view_container: SubViewportContainer
var view_vp: SubViewport

var _bg: ColorRect
var _title: Label
var _status: Label
var _scroll: ScrollContainer
var _text: Label
var _feedback: Label
var _feedback_panel: PanelContainer
var _feedback_heading: Label
var _choices: VBoxContainer
var _choices_panel: PanelContainer
var _dim: ColorRect
var _modal_box: VBoxContainer
var _modal_kind: String = ""
var _blocked: bool = false
var _in_story: bool = false
var _choice_count: int = 0
var _current_text: String = ""
var _current_options: Array = []
var _fb_tween: Tween
var _summary_auto_advance: Tween
var _erase_armed: bool = false
var _last_accessibility_announcement: String = ""
var _tutorial_step: int = 0
var _tutorial_return_to_setup: bool = false
var _safety_label: Label
var _safety_update_elapsed: float = 0.0
var _movement_controls: HBoxContainer
var _direction_pad: VBoxContainer
var _action_column: GridContainer
var _jump_button: Button
var _interact_button: Button
var _reader_toggle_button: Button
var _rescue_button: Button
var _weapon_button: Button
var _pickup_button: Button
var _equip_button: Button
var _attack_button: Button
var _fire_button: Button
var _vehicle_button: Button
var _building_button: Button
var _station_service_button: Button
var _power_button: Button
var _flight_button: Button
var _teleport_button: Button
var _teleport_back_button: Button
var _firecraft_button: Button
var _last_contextual_actions: Dictionary = {}
var _weapon_cycle_button: Button
var _eat_button: Button
var _drink_button: Button
var _rest_button: Button
var _camera_button: Button
var _more_button: Button
var _mission_guide_button: Button
var _team_voice_button: Button
var _team_voice_available: bool = false
var _team_voice_transmitting: bool = false
var _quick_actions_panel: PanelContainer
var _quick_actions_open: bool = false
var _current_scene_id: String = ""
var _top_bar: HBoxContainer
var _decision_active: bool = false
var _scene_action_timer: float = 0.0
var _touch_joystick: TouchVirtualJoystick
var _objective_panel: PanelContainer
var _objective_label: Label
var _objective_fx_tween: Tween
var _world_map_panel: PanelContainer
var _world_map_label: Label
var _current_objective_display: String = ""
var _site_hint_tween: Tween
var _avatar_preview_viewport: SubViewport
var _avatar_preview_heading: Label
var _avatar_preview: ProceduralRanger
var _team_http: HTTPRequest
var _team_poll_timer: Timer
var _team_access_token := ""
var _team_action := ""
var _team_busy := false
var _leave_team_after_failure: bool = false
var _team_status_label: Label
var _team_results: VBoxContainer
var _team_following: VBoxContainer
var _start_online_players: VBoxContainer
var _start_selected_players: Dictionary = {}
var _team_selected_members: Dictionary = {}
var _team_following_loaded: bool = false
var _team_invite_queue: Array[String] = []
var _team_invites: VBoxContainer
var _team_members: VBoxContainer
var _team_search_input: LineEdit
var _team_ready_button: Button
var _team_play_button: Button
var _team_leave_button: Button
var _team_create_button: Button
var _team_current_id := ""
var _team_is_leader := false
var _team_is_ready := false
var _team_last_seed := 0
var _team_last_signature := ""
var _team_popup: ConfirmationDialog
var _marriage_http: HTTPRequest
var _marriage_timer: Timer
var _marriage_token: String = ""
var _marriage_busy: bool = false
var _marriage_action: String = ""
var _marriage_status_label: Label
var _marriage_results: VBoxContainer
var _connection_name_picker: OptionButton
var _connection_search_input: LineEdit
var _connection_status_label: Label
var _connections_data: Dictionary = {}
var _connections_tab: String = "followers"

const SCREEN_READER_TUTORIAL := [
	{"title": "The game's own screen reader", "body": "The built-in Game Screen Reader is off by default. You can turn it on in Profile and Settings. Android TalkBack remains available and is never switched off by the game. For gameplay, use either Android TalkBack with the standard accessible controls or the game's built-in reader; running both gesture systems together can cause touch gestures to compete. In the built-in reader, menus use swipe navigation and double tap to activate."},
	{"title": "Move and activate", "body": "In Game Screen Reader Mode, use the same single joystick as normal mode. Keep one finger on the joystick and hold it while moving from the centre toward the direction you want to travel. Slide the same finger to steer without lifting it; release to stop. There are no separate directional movement buttons. The right side has action controls. Tap an action once to hear its name, then double tap that same action to activate it. During a mission decision, swipe up or down to move through choices and double tap the selected choice."},
	{"title": "Screen reader safety gestures", "body": "Use the single joystick for all player movement; one-finger swipes do not move the player. Two-finger swipes browse or repeat spoken guidance. Four-finger swipe left turns the game reader off; right opens exit confirmation; down opens Quick Actions; up reads the Mission Guide. The Android hardware Back button opens the game's back or pause confirmation. Touching an action control never moves the player. Use one screen reader gesture system at a time during gameplay: Android TalkBack or the built-in Game Screen Reader. You can switch between them in Android or the game settings; the game never changes Android TalkBack."},
	{"title": "Play and explore", "body": "Walk toward the glowing gold mission marker. Mission choices open automatically when you arrive. In Game Screen Reader Mode, use the same single joystick on the left and double tap right-side action controls. In normal mode, hold and move the joystick on the left to travel, and tap action controls once on the right. Movement and action areas are kept separate so a quick movement gesture does not trigger an action. The world pauses while choices are open."},
	{"title": "Mission speech and voice speed", "body": "The game reader announces important controls, choices and nearby hazards. It avoids repeating ordinary scenery. The game controls its own speech speed and announcement timing. Character dialogue may use a separate voice. You can adjust sound and voice options in Profile and Settings."}
]


func set_performance_profile(profile_name: String) -> void:
	if view_vp == null:
		return
	# Keep the original geometry and materials; scale only the internal 3D
	# render target when the phone is under sustained load.
	view_vp.size = Vector2i(960, 540) if profile_name == "cool" else (Vector2i(1920, 1080) if profile_name == "high" else Vector2i(1280, 720))

func _ready() -> void:
	layer = 10
	_build()
	_marriage_http = HTTPRequest.new()
	_marriage_http.timeout = 20.0
	add_child(_marriage_http)
	_marriage_http.request_completed.connect(_on_marriage_request_completed)
	_marriage_timer = Timer.new()
	_marriage_timer.wait_time = 30.0
	_marriage_timer.one_shot = false
	add_child(_marriage_timer)
	_marriage_timer.timeout.connect(_send_marriage_presence)
	_marriage_timer.start()
	_team_http = HTTPRequest.new()
	_team_http.timeout = 20.0
	add_child(_team_http)
	_team_http.request_completed.connect(_on_team_request_completed)
	_team_poll_timer = Timer.new()
	_team_poll_timer.wait_time = 8.0
	_team_poll_timer.one_shot = false
	add_child(_team_poll_timer)
	_team_poll_timer.timeout.connect(_poll_team_status)
	_team_popup = ConfirmationDialog.new()
	_team_popup.title = "Team invitation"
	_team_popup.dialog_text = "A player has invited you to join an online team."
	_team_popup.confirmed.connect(func(): team_requested.emit())
	add_child(_team_popup)
	GameManager.settings_changed.connect(apply_style)
	apply_style()
	get_viewport().size_changed.connect(_update_responsive_layout)
	_update_responsive_layout()


func _update_responsive_layout() -> void:
	if _movement_controls == null or _action_column == null or _touch_joystick == null:
		return
	var viewport_width := get_viewport().get_visible_rect().size.x
	var compact_layout := viewport_width < 720.0
	# Keep the joystick and action controls inside the screen on narrow phones.
	# A single action column is easier to reach and prevents horizontal clipping.
	_action_column.columns = 1 if compact_layout else 2
	_touch_joystick.custom_minimum_size = Vector2(124.0, 124.0) if compact_layout else Vector2(168.0, 168.0)
	_movement_controls.add_theme_constant_override("separation", 6 if compact_layout else 12)
	if _choices_panel != null:
		var side_margin := 12.0 if compact_layout else 96.0
		_choices_panel.offset_left = side_margin
		_choices_panel.offset_right = -side_margin
		_choices_panel.offset_top = -minf(420.0, get_viewport().get_visible_rect().size.y * 0.48)
		_choices_panel.offset_bottom = -12.0 if compact_layout else -104.0
	if _objective_panel != null:
		_objective_panel.offset_left = 10.0 if compact_layout else 20.0
		_objective_panel.offset_right = -10.0 if compact_layout else -20.0
		_objective_panel.offset_top = 10.0
		_objective_panel.offset_bottom = 104.0 if compact_layout else 112.0


func _process(delta: float) -> void:
	if is_instance_valid(_avatar_preview):
		_avatar_preview.animate(delta, false, false)
	if _modal_kind != "safety_break" or _safety_label == null:
		return
	_safety_update_elapsed += delta
	if _safety_update_elapsed < 1.0:
		return
	_safety_update_elapsed = 0.0
	var remaining: int = GameManager.get_safety_remaining()
	if remaining <= 0:
		close_modal()
		show_menu(false)
		return
	_safety_label.text = "Your play break is still active.\nTime remaining: %d hours, %d minutes and %d seconds.\nThe saved journey will be available when the break ends." % [remaining / 3600, (remaining % 3600) / 60, remaining % 60]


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
	b.accessibility_name = text
	b.accessibility_description = text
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
	b.pressed.connect(func():
		if not b.has_focus():
			announce_action(b.text)
	)
	b.pressed.connect(cb)
	b.pressed.connect(func(): accessibility_sound_requested.emit("click"))
	return b


func _style_gameplay_button(button: Button) -> void:
	# Compact translucent tactical-forest surfaces with a clear gold focus ring.
	button.focus_entered.connect(func(): accessibility_sound_requested.emit("focus"))
	button.add_theme_stylebox_override("normal", _box(Color(0.018, 0.030, 0.052, 0.94), Color(0.56, 0.68, 0.82, 0.96), 2, 14, 8))
	button.add_theme_stylebox_override("hover", _box(Color(0.08, 0.15, 0.24, 0.98), Color(0.42, 0.78, 0.98), 3, 14, 8))
	button.add_theme_stylebox_override("pressed", _box(Color(0.72, 0.58, 0.2, 0.98), Color.WHITE, 3, 12, 6))
	button.add_theme_stylebox_override("focus", _box(Color(0.08, 0.15, 0.24, 0.98), Color(0.72, 0.88, 1.0), 4, 14, 8))


func _clear(box: Control) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()



func is_in_joystick_area(screen_position: Vector2) -> bool:
	if not is_instance_valid(_touch_joystick) or not _touch_joystick.is_visible_in_tree():
		return false
	var local_position := _touch_joystick.get_global_transform_with_canvas().affine_inverse() * screen_position
	return _touch_joystick.get_rect().has_point(local_position)


func is_in_swipe_area(screen_position: Vector2) -> bool:
	# Menus use their normal full-screen swipe navigation. During gameplay,
	# visible buttons always take priority over gestures, wherever they sit.
	if not _in_story:
		return true
	for node in find_children("*", "Control", true, false):
		var control := node as Control
		if control == null or not control.is_visible_in_tree() or not (control is BaseButton):
			continue
		var local_position := control.get_global_transform_with_canvas().affine_inverse() * screen_position
		if control.get_rect().has_point(local_position):
			return false
	var viewport_size := get_viewport().get_visible_rect().size
	return screen_position.y >= 0.0 and screen_position.y <= viewport_size.y * 0.62


func _context_button(label: String, description: String, callback: Callable) -> Button:
	var button := _button(label, callback, 17, 58.0)
	button.custom_minimum_size = Vector2(136.0, 58.0)
	_style_gameplay_button(button)
	button.accessibility_name = label.capitalize()
	button.accessibility_description = description
	button.visible = false
	return button


func update_contextual_actions(actions: Dictionary) -> void:
	if not _in_story or _decision_active:
		return
	var newly_available: Array[String] = []
	var action_names := {
		"teleport":"Teleport",
		"teleport_return":"Teleport Back",
		"flight":"Fly Over",
		"firecraft":"Signal Fire",
		"fire":"Tactical net",
		"attack":"Close restraint"
	}
	for action_id in action_names.keys():
		if bool(actions.get(action_id, false)) and not bool(_last_contextual_actions.get(action_id, false)):
			newly_available.append(String(action_names[action_id]))
	var building_name := String(actions.get("building_name", "Building"))
	var entering_building := bool(actions.get("building_enter", false))
	var leaving_building := bool(actions.get("building_exit", false))
	var previous_building_name := String(_last_contextual_actions.get("building_name", ""))
	if entering_building and (not bool(_last_contextual_actions.get("building_enter", false)) or previous_building_name != building_name):
		newly_available.append("Enter " + building_name)
	if leaving_building and not bool(_last_contextual_actions.get("building_exit", false)):
		newly_available.append("Leave " + building_name)
	var service_id := String(actions.get("station_service", ""))
	var previous_service_id := String(_last_contextual_actions.get("station_service", ""))
	if not service_id.is_empty() and service_id != previous_service_id:
		var service_names := {"mission_board":"mission board","rest":"resting bed","first_aid":"first-aid cabinet","supplies":"supply locker","workbench":"ammunition workbench","building_task":"marked building mission task","building_rescue":"person waiting for rescue","building_handoff":"safe rescue hand-off","building_delivery":"building task hand-off"}
		newly_available.append(building_name + " " + String(service_names.get(service_id, "service")) )
	if not newly_available.is_empty():
		var announcement := ", ".join(PackedStringArray(newly_available)) + " now available for this mission."
		announce_action(announcement)
		accessibility_sound_requested.emit("action_ready")
	_last_contextual_actions = actions.duplicate(true)
	if _firecraft_button != null:
		_firecraft_button.text = "LIGHT SIGNAL FIRE"
		_firecraft_button.tooltip_text = "Light a controlled signal fire at a marked dry and sheltered camp or rescue point. It never harms people or wildlife."
		_firecraft_button.accessibility_name = "Light signal fire"
	if _pickup_button != null: _pickup_button.visible = bool(actions.get("pickup", false))
	if _equip_button != null: _equip_button.visible = bool(actions.get("equip", false))
	if _attack_button != null: _attack_button.visible = bool(actions.get("attack", false))
	if _fire_button != null: _fire_button.visible = bool(actions.get("fire", false))
	if _power_button != null: _power_button.visible = false
	if _flight_button != null: _flight_button.visible = bool(actions.get("flight", false))
	if _teleport_button != null: _teleport_button.visible = bool(actions.get("teleport", false))
	if _teleport_back_button != null: _teleport_back_button.visible = bool(actions.get("teleport_return", false))
	if _firecraft_button != null: _firecraft_button.visible = bool(actions.get("firecraft", false)) and String(GameManager.settings.get("avatar", "kuldeep")).to_lower() != "kavya"
	# Keep the live action area calm: during a hostile encounter show only the
	# two relevant restraint controls. Travel and supply actions stay in Quick Actions.
	var combat_active := bool(actions.get("attack", false)) or bool(actions.get("fire", false))
	if combat_active:
		if _flight_button != null: _flight_button.visible = false
		if _teleport_button != null: _teleport_button.visible = false
		if _teleport_back_button != null: _teleport_back_button.visible = false
		if _firecraft_button != null: _firecraft_button.visible = false
	if _weapon_cycle_button != null: _weapon_cycle_button.visible = bool(actions.get("weapons", false))
	if _eat_button != null: _eat_button.visible = bool(actions.get("eat", false))
	if _drink_button != null: _drink_button.visible = bool(actions.get("drink", false))
	if _rest_button != null: _rest_button.visible = bool(actions.get("rest", false))
	if _station_service_button != null:
		var service_id := String(actions.get("station_service", ""))
		var service_labels := {"mission_board":"READ MISSION BOARD","bank":"OPEN BANK DETAILS","rest":"REST AT STATION","first_aid":"USE FIRST AID KIT","supplies":"COLLECT STATION SUPPLIES","workbench":"CRAFT AMMUNITION","building_task":"START BUILDING TASK","building_rescue":"START BUILDING RESCUE","building_handoff":"CONFIRM SAFE HANDOFF","building_delivery":"CONFIRM TASK HANDOFF","shop_counter":"OPEN SHOP CHECKOUT"}
		var service_descriptions := {"mission_board":"Read the current field operation and objective aloud. This does not change mission progress.","rest":"Rest on the station bed. This uses one food portion and one clean-water flask and restores up to 30 health, if the area is safe.","first_aid":"Use the station first-aid kit to restore up to 35 health. One kit is available per field operation.","supplies":"Collect one food portion and one sealed clean-water flask. The station locker can be collected once per field operation.","workbench":"Use one recovered supply crate to craft 12 rounds for your currently equipped ranger weapon. A weapon and one recovered supply crate are required.","building_task":"Complete the highlighted building objective. Depending on the task, this may involve recovering supplies, securing evidence, or completing a repair. Then return to the front entrance and confirm the hand-off.","building_rescue":"Reach the waiting person and begin the rescue. After contact, guide them to the front entrance and confirm the hand-off.","building_handoff":"Confirm the rescued person has reached the front entrance. This completes the rescue mission.","building_delivery":"Return to the front entrance and confirm the task hand-off to complete this building mission.","shop_counter":"Use this physical checkout counter to browse this city shop and buy field supplies. Purchases use only earned NIGHTRIFT Credits."}
		_station_service_button.visible = not service_id.is_empty()
		_station_service_button.text = String(service_labels.get(service_id, "STATION SERVICE"))
		_station_service_button.accessibility_name = String(service_labels.get(service_id, "Building service")).capitalize()
		_station_service_button.accessibility_description = String(service_descriptions.get(service_id, "Use the nearby building mission point."))
	if _building_button != null:
		var entering_building := bool(actions.get("building_enter", false))
		var leaving_building := bool(actions.get("building_exit", false))
		_building_button.visible = entering_building or leaving_building
		_building_button.text = "LEAVE BUILDING" if leaving_building else "ENTER " + building_name.to_upper()
		_building_button.accessibility_name = "Leave " + building_name if leaving_building else "Enter " + building_name
		_building_button.accessibility_description = "Return to the exact outdoor position where you entered." if leaving_building else "Enter " + building_name + ". Complete its marked side mission, then use this control to return outside."
	if _vehicle_button != null:
		var workshop_ready := bool(actions.get("vehicle_workshop", false))
		_vehicle_button.visible = bool(actions.get("vehicle", false)) or bool(actions.get("vehicle_exit", false)) or workshop_ready
		var leaving_vehicle := bool(actions.get("vehicle_exit", false))
		var aircraft_ready := bool(actions.get("aircraft", false))
		_vehicle_button.text = "SERVICE VEHICLE" if workshop_ready else ("EXIT VEHICLE" if leaving_vehicle else ("BOARD AIRCRAFT" if aircraft_ready else "USE VEHICLE"))
		_vehicle_button.accessibility_name = "Repair the nearby vehicle at the Vehicle Workshop" if workshop_ready else ("Exit current vehicle" if leaving_vehicle else ("Board the nearby aircraft" if aircraft_ready else "Use the nearby vehicle"))
		_vehicle_button.accessibility_description = "Repair the nearest vehicle. One recovered supply crate is used only when repairs are needed." if workshop_ready else ("Leave the vehicle and continue on foot." if leaving_vehicle else "Board the nearby vehicle and drive using the movement control.")


func set_world_map_open(is_open: bool, summary: String = "") -> void:
	if _world_map_panel == null or _world_map_label == null:
		return
	_world_map_panel.visible = is_open
	if is_open:
		_world_map_label.text = summary
		_world_map_label.accessibility_description = summary
	else:
		_world_map_label.text = ""


func _screen_reader_active() -> bool:
	# The game's own reader remains active during gameplay as well as menus.
	# Android TalkBack remains an independent service controlled by Android.
	return bool(GameManager.settings.get("accessibility_enabled", false)) and bool(GameManager.settings.get("voice_enabled", false))


func _toggle_game_reader() -> void:
	var turn_on := not _screen_reader_active()
	GameManager.complete_accessibility_setup(true, turn_on)
	if _quick_actions_panel != null:
		_quick_actions_panel.visible = _quick_actions_open and _in_story and not _decision_active
	if _reader_toggle_button != null:
		_reader_toggle_button.text = "Game Reader: ON" if turn_on else "Game Reader: OFF"
		_reader_toggle_button.accessibility_name = "Game screen reader " + ("on" if turn_on else "off")
	if turn_on:
		speak("Game screen reader on. Android TalkBack remains independent.", true)
	else:
		DisplayServer.tts_stop()


func _request_move(direction: Vector2) -> void:
	movement_requested.emit(direction)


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
	_top_bar = top
	top.add_theme_constant_override("separation", 10)
	vb.add_child(top)
	_title = _label(32, ACCENT)
	_title.text = "NIGHTRIFT"
	top.add_child(_title)
	var menu_btn := _button("GAME MENU", toggle_menu, 26, 72.0)
	menu_btn.custom_minimum_size = Vector2(150, 72)
	top.add_child(menu_btn)

	_status = _label(22, Color(0.8, 0.95, 1.0))
	vb.add_child(_status)

	view_container = SubViewportContainer.new()
	view_container.stretch = true
	view_container.custom_minimum_size = Vector2.ZERO
	view_container.mouse_filter = Control.MOUSE_FILTER_STOP
	view_container.visible = false
	view_vp = SubViewport.new()
	view_vp.own_world_3d = true
	view_vp.transparent_bg = false
	view_vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	view_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	view_vp.size = Vector2i(1280, 720)
	view_container.add_child(view_vp)
	add_child(view_container)
	view_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	move_child(view_container, 1)

	_objective_panel = PanelContainer.new()
	_objective_panel.name = "MissionObjective"
	_objective_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_objective_panel.add_theme_stylebox_override("panel", _box(Color(0.018, 0.028, 0.048, 0.94), Color(0.96, 0.70, 0.24, 0.98), 2, 16, 12))
	_objective_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_objective_panel.offset_left = 20.0
	_objective_panel.offset_right = -20.0
	_objective_panel.offset_top = 18.0
	_objective_panel.offset_bottom = 112.0
	_objective_panel.visible = false
	_objective_panel.pivot_offset = Vector2(480.0, 48.0)
	add_child(_objective_panel)
	_objective_label = _label(24, Color(1.0, 0.96, 0.78))
	_objective_label.name = "MissionObjectiveText"
	_objective_label.max_lines_visible = 2
	_objective_panel.add_child(_objective_label)

	_world_map_panel = PanelContainer.new()
	_world_map_panel.name = "NearbyWorldMap"
	_world_map_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_world_map_panel.add_theme_stylebox_override("panel", _box(Color(0.012, 0.045, 0.055, 0.94), Color(0.3, 0.82, 0.76, 0.96), 2, 12, 12))
	_world_map_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_world_map_panel.offset_left = -390.0
	_world_map_panel.offset_right = -18.0
	_world_map_panel.offset_top = 132.0
	_world_map_panel.offset_bottom = 470.0
	_world_map_panel.visible = false
	_world_map_panel.accessibility_name = "World map terminal information"
	_world_map_panel.accessibility_description = "The map opens when you approach the physical terminal and closes when you walk away."
	add_child(_world_map_panel)
	var world_map_content := VBoxContainer.new()
	world_map_content.add_theme_constant_override("separation", 6)
	_world_map_panel.add_child(world_map_content)
	_world_map_label = _label(18, Color(0.88, 1.0, 0.96))
	_world_map_label.name = "WorldMapDetails"
	_world_map_label.focus_mode = Control.FOCUS_ALL
	world_map_content.add_child(_world_map_label)
	var map_travel_title := _label(15, Color(0.76, 0.9, 0.86))
	map_travel_title.text = "Plan a physical route to a nearby region"
	world_map_content.add_child(map_travel_title)
	var travel_rows := [
		[{"label":"North","direction":Vector2i(0, -1)}, {"label":"South","direction":Vector2i(0, 1)}],
		[{"label":"East","direction":Vector2i(1, 0)}, {"label":"West","direction":Vector2i(-1, 0)}]
	]
	for travel_row in travel_rows:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		world_map_content.add_child(row)
		for item in travel_row:
			var travel_button := Button.new()
			var travel_label := String(item["label"])
			var travel_direction: Vector2i = item["direction"]
			travel_button.text = travel_label
			travel_button.accessibility_name = "Plan a route " + travel_label + " toward the next region"
			travel_button.accessibility_description = "Set a route direction. Then close the map and physically walk, run or drive across the region boundary. This does not teleport you."
			travel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			travel_button.pressed.connect(func(): world_map_travel_requested.emit(travel_direction))
			row.add_child(travel_button)
			_world_map_travel_buttons.append(travel_button)
	var return_button := Button.new()
	return_button.text = "Plan Route Back to Base Camp"
	return_button.accessibility_name = "Plan a physical route back to base camp"
	return_button.accessibility_description = "Set a return route. Close the map and physically travel back to the safe starting hub. This does not teleport you."
	return_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return_button.pressed.connect(func(): world_map_travel_requested.emit(Vector2i(99, 99)))
	world_map_content.add_child(return_button)
	_world_map_travel_buttons.append(return_button)
	var close_map_button := Button.new()
	close_map_button.text = "Close Map"
	close_map_button.accessibility_name = "Close world map"
	close_map_button.pressed.connect(func(): world_map_close_requested.emit())
	world_map_content.add_child(close_map_button)
	_world_map_travel_buttons.append(close_map_button)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.add_theme_stylebox_override("panel", _box(Color(0.025, 0.075, 0.035, 0.78), Color(0.28, 0.48, 0.24, 0.78), 2, 12, 14))
	vb.add_child(_scroll)
	_text = _label(36, Color.WHITE)
	_text.text = "Enter the living world, take on a mission, and keep exploring. Every completed operation leads to another adventure."
	_scroll.add_child(_text)

	# Compact in-world event card: gameplay results are presented as HUD
	# events rather than a plain notification sentence.
	_feedback_panel = PanelContainer.new()
	_feedback_panel.name = "GameplayEventCard"
	_feedback_panel.visible = false
	_feedback_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_feedback_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_feedback_panel.add_theme_stylebox_override("panel", _box(Color(0.012, 0.026, 0.042, 0.96), ACCENT, 2, 14, 12))
	vb.add_child(_feedback_panel)
	var event_content := VBoxContainer.new()
	event_content.add_theme_constant_override("separation", 4)
	_feedback_panel.add_child(event_content)
	_feedback_heading = _label(20, ACCENT)
	_feedback_heading.text = "FIELD UPDATE"
	event_content.add_child(_feedback_heading)
	_feedback = _label(25, Color.WHITE)
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	event_content.add_child(_feedback)

	_choices_panel = PanelContainer.new()
	_choices_panel.name = "MissionChoiceCard"
	_choices_panel.visible = false
	_choices_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_choices_panel.add_theme_stylebox_override("panel", _box(Color(0.014, 0.024, 0.042, 0.985), Color(0.96, 0.70, 0.24, 0.98), 2, 18, 16))
	_choices_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_choices_panel.offset_left = 96.0
	_choices_panel.offset_right = -96.0
	_choices_panel.offset_top = -420.0
	_choices_panel.offset_bottom = -104.0
	add_child(_choices_panel)
	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 10)
	_choices.visible = true
	_choices_panel.add_child(_choices)

	_movement_controls = HBoxContainer.new()
	_movement_controls.name = "ActionHUD"
	_movement_controls.add_theme_constant_override("separation", 8)
	_movement_controls.visible = false
	_movement_controls.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_movement_controls)
	_movement_controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_movement_controls.offset_left = 16.0
	_movement_controls.offset_right = -16.0
	_movement_controls.offset_top = -252.0
	_movement_controls.offset_bottom = -12.0
	_touch_joystick = TouchVirtualJoystick.new()
	_touch_joystick.name = "MovementJoystick"
	_touch_joystick.accessibility_name = "Joystick"
	_touch_joystick.accessibility_description = "Use this joystick to walk around the game world. Move your finger from the centre toward the direction you want to travel, then release to stop."
	_touch_joystick.focus_mode = Control.FOCUS_ALL
	_touch_joystick.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_touch_joystick.size_flags_vertical = Control.SIZE_SHRINK_END
	_touch_joystick.axis_changed.connect(func(axis: Vector2): movement_axis_changed.emit(axis))
	_movement_controls.add_child(_touch_joystick)
	# Build the contextual action grid before adding any action buttons.
	# Without this container, the first button registration dereferences a null node
	# and prevents the HUD (and therefore the game) from starting.
	_action_column = GridContainer.new()
	_action_column.name = "ContextualActionGrid"
	_action_column.columns = 2
	_action_column.add_theme_constant_override("h_separation", 8)
	_action_column.add_theme_constant_override("v_separation", 8)
	_action_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_action_column.size_flags_vertical = Control.SIZE_SHRINK_END
	_action_column.mouse_filter = Control.MOUSE_FILTER_PASS
	_movement_controls.add_child(_action_column)
	# One movement control in every gameplay mode: the virtual joystick.
	# Keep the mission action first in the focus order. Contextual actions
	# appear only when their scene needs them.
	_interact_button = _button("INTERACT", func(): inspect_requested.emit(), 18, 68.0)
	_interact_button.custom_minimum_size = Vector2(152.0, 72.0)
	_style_gameplay_button(_interact_button)
	_interact_button.add_theme_stylebox_override("normal", _box(Color(0.22, 0.16, 0.035, 0.96), Color(1.0, 0.82, 0.25), 3, 18, 10))
	_interact_button.add_theme_stylebox_override("focus", _box(Color(0.30, 0.22, 0.04, 0.99), Color(1.0, 0.92, 0.42), 5, 18, 10))
	_interact_button.accessibility_description = "Walk to the glowing gold mission marker. Mission choices open automatically when you arrive."
	_action_column.add_child(_interact_button)
	_interact_button.visible = false
	_jump_button = _button("JUMP", func(): jump_requested.emit(), 18, 58.0)
	_jump_button.custom_minimum_size = Vector2(132.0, 68.0)
	_style_gameplay_button(_jump_button)
	_jump_button.accessibility_description = "Jump over a safe obstacle or perform the available jump action."
	_action_column.add_child(_jump_button)
	_rescue_button = _button("RESCUE", func(): rescue_requested.emit(), 16, 58.0)
	_rescue_button.custom_minimum_size = Vector2(132.0, 68.0)
	_style_gameplay_button(_rescue_button)
	_rescue_button.accessibility_description = "Throw the rescue line from the safe bank and pull the volunteer to safety. Do not enter the moving water."
	_rescue_button.visible = false
	_action_column.add_child(_rescue_button)
	_weapon_button = _button("WILDLIFE DETERRENT", func(): weapon_requested.emit(), 16, 58.0)
	_weapon_button.custom_minimum_size = Vector2(132.0, 68.0)
	_style_gameplay_button(_weapon_button)
	_weapon_button.accessibility_name = "Activate wildlife deterrent"
	_weapon_button.accessibility_description = "Send a harmless sound-and-light signal that guides a dangerous animal away. No animal is injured."
	_weapon_button.visible = false
	_action_column.add_child(_weapon_button)
	_pickup_button = _context_button("COLLECT SUPPLIES", "Collect nearby food, clean water or useful supplies.", func(): pickup_requested.emit())
	_action_column.add_child(_pickup_button)
	_equip_button = _context_button("COLLECT EQUIPMENT", "Collect the nearby ranger equipment case and equip its weapon.", func(): equip_requested.emit())
	_action_column.add_child(_equip_button)
	_attack_button = _context_button("CLOSE DEFENCE", "Use the close-range defensive move to stop a hostile attacker. This action protects the player and nearby civilians.", func(): attack_requested.emit())
	_action_column.add_child(_attack_button)
	_fire_button = _context_button("TACTICAL NET", "Launch the restraint net at a hostile attacker from a safe distance. It is for hostile people only; never target civilians or wildlife.", func(): fire_requested.emit())
	_action_column.add_child(_fire_button)
	_teleport_button = _context_button("GUARDIAN TELEPORT", "Cross a marked blocked route or reach a stranded rescue point. This action appears only when the mission requires it.", func(): teleport_requested.emit())
	_teleport_button.accessibility_name = "Teleport"
	_action_column.add_child(_teleport_button)
	_teleport_back_button = _context_button("TELEPORT BACK", "Return to the exact place where your last teleport began. Mission progress is preserved.", func(): teleport_back_requested.emit())
	_teleport_back_button.accessibility_name = "Teleport Back"
	_action_column.add_child(_teleport_back_button)
	_flight_button = _context_button("GUARDIAN FLIGHT", "Fly over a marked elevated obstacle or reach a high rescue platform. This action appears only when the mission requires it.", func(): flight_requested.emit())
	_flight_button.accessibility_name = "Fly over"
	_action_column.add_child(_flight_button)
	_firecraft_button = _context_button("LIGHT SIGNAL FIRE", "Light a controlled signal fire at a marked dry and sheltered camp or rescue point. It never harms people or wildlife.", func(): firecraft_requested.emit())
	_firecraft_button.accessibility_name = "Light signal fire"
	_action_column.add_child(_firecraft_button)
	_vehicle_button = _context_button("USE VEHICLE", "Board the nearby vehicle and drive with the normal movement controls. Exit the vehicle to leave it parked beside you.", func(): vehicle_travel_requested.emit())
	_action_column.add_child(_vehicle_button)
	_building_button = _context_button("ENTER RANGER STATION", "Enter the nearby Ranger Station. The same control lets you leave from inside.", func(): building_requested.emit())
	_action_column.add_child(_building_button)
	_station_service_button = _context_button("STATION SERVICE", "Use the nearby Ranger Station facility. The available service is announced when you approach it.", func():
		var service := String(_last_contextual_actions.get("station_service", ""))
		if service == "bank":
			show_feedback("Banking and property purchases have been removed. Mission progress uses experience and survival points.", true, 4.0)
		else:
			station_service_requested.emit(service)
	)
	_action_column.add_child(_station_service_button)
	_power_button = _context_button("GUARDIAN POWER", "Use the guardian action unlocked for your current level.", func(): guardian_power_requested.emit())
	_power_button.visible = false
	_action_column.add_child(_power_button)
	_weapon_cycle_button = _context_button("RESCUE TOOLS", "Choose between the non-lethal rescue tools you have collected.", func(): weapon_cycle_requested.emit())
	_action_column.add_child(_weapon_cycle_button)
	_eat_button = _context_button("EAT FOOD", "Eat gathered, verified in-game forest food. No animal is harmed.", func(): eat_requested.emit())
	_action_column.add_child(_eat_button)
	_drink_button = _context_button("DRINK WATER", "Drink clean water collected in a sealed flask.", func(): drink_requested.emit())
	_action_column.add_child(_drink_button)
	_rest_button = _context_button("REST AT SAFE CAMP", "Rest only at the marked ranger point when no danger is nearby. Uses one food portion and one clean-water flask to restore health.", func(): rest_requested.emit())
	_action_column.add_child(_rest_button)
	_camera_button = _button("LOOK AROUND", func(): camera_view_requested.emit(), 16, 58.0)
	_camera_button.custom_minimum_size = Vector2(112.0, 58.0)
	_camera_button.accessibility_name = "Look Around"
	_camera_button.accessibility_description = "Change the camera view around the ranger."
	_style_gameplay_button(_camera_button)
	_action_column.add_child(_camera_button)
	_more_button = _button("MORE", toggle_quick_actions, 18, 64.0)
	_more_button.name = "MoreActionsButton"
	_more_button.custom_minimum_size = Vector2(128.0, 64.0)
	_more_button.add_theme_stylebox_override("normal", _box(Color(0.035, 0.075, 0.12, 0.96), Color(0.48, 0.76, 0.92), 2, 18, 10))
	_more_button.add_theme_stylebox_override("focus", _box(Color(0.06, 0.14, 0.21, 0.99), Color(0.72, 0.9, 1.0), 4, 18, 10))
	_more_button.accessibility_name = "More actions"
	_more_button.accessibility_description = "Open the mission guide, camera and settings."
	_style_gameplay_button(_more_button)
	_action_column.add_child(_more_button)
	_mission_guide_button = _button("MISSION GUIDE", _quick_mission_guide, 16, 58.0)
	_mission_guide_button.name = "MissionGuideButton"
	_mission_guide_button.custom_minimum_size = Vector2(148.0, 58.0)
	_mission_guide_button.accessibility_name = "Mission Guide"
	_mission_guide_button.accessibility_description = "Hear your current objective, the direction of the next marker, nearby hazards and the next action to take."
	_style_gameplay_button(_mission_guide_button)
	_action_column.add_child(_mission_guide_button)
	_team_voice_button = _button("HOLD TO TALK", func():
		if _screen_reader_active():
			if _team_voice_transmitting:
				team_voice_released.emit()
			else:
				team_voice_pressed.emit()
	, 16, 58.0)
	_team_voice_button.name = "TeamVoiceMicrophone"
	_team_voice_button.custom_minimum_size = Vector2(148.0, 58.0)
	_team_voice_button.accessibility_name = "Team microphone, muted"
	_team_voice_button.accessibility_description = "Press and hold to speak to your online team. Release to mute. In screen reader mode, double tap to turn the microphone on or off."
	_style_gameplay_button(_team_voice_button)
	_team_voice_button.visible = false
	_team_voice_button.button_down.connect(func():
		if not _screen_reader_active():
			team_voice_pressed.emit()
	)
	_team_voice_button.button_up.connect(func():
		if not _screen_reader_active():
			team_voice_released.emit()
	)
	_action_column.add_child(_team_voice_button)

	_quick_actions_panel = PanelContainer.new()
	_quick_actions_panel.name = "QuickActionsPanel"
	_quick_actions_panel.visible = false
	_quick_actions_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_quick_actions_panel.add_theme_stylebox_override("panel", _box(Color(0.015, 0.045, 0.03, 0.96), ACCENT, 2, 12, 10))
	_quick_actions_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_quick_actions_panel.offset_left = -260.0
	_quick_actions_panel.offset_right = -12.0
	_quick_actions_panel.offset_top = -600.0
	_quick_actions_panel.offset_bottom = -100.0
	add_child(_quick_actions_panel)
	var quick_scroll := ScrollContainer.new()
	quick_scroll.custom_minimum_size = Vector2(0, 460)
	quick_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_quick_actions_panel.add_child(quick_scroll)
	var quick_actions := VBoxContainer.new()
	quick_actions.add_theme_constant_override("separation", 8)
	quick_actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quick_scroll.add_child(quick_actions)
	var nearby_shops_button := _button("NEARBY SHOPS", func(): nearby_shops_requested.emit(), 17, 64.0)
	nearby_shops_button.accessibility_name = "Nearby city shops"
	nearby_shops_button.accessibility_description = "Find the closest physical city shops and hear their direction and distance."
	quick_actions.add_child(nearby_shops_button)
	var loadout_button := _button("FIELD LOADOUT", func(): weapon_loadout_requested.emit(), 17, 64.0)
	loadout_button.accessibility_name = "Field Loadout"
	loadout_button.accessibility_description = "Review and equip the non-lethal rescue tools you own. Your selected tool and available charges are saved with your profile."
	quick_actions.add_child(loadout_button)
	var storage_button := _button("MY STORAGE", show_field_inventory, 17, 64.0)
	storage_button.accessibility_name = "My Storage"
	storage_button.accessibility_description = "Open your personal field storage to review and use supplies you already own. Visit a city supply store to buy more."
	quick_actions.add_child(storage_button)
	var guide_button := _button("MISSION GUIDE", _quick_mission_guide, 17, 58.0)
	guide_button.accessibility_name = "Mission Guide"
	guide_button.accessibility_description = "Speak the current objective, route direction and nearby hazards."
	quick_actions.add_child(guide_button)
	var teleport_room_button := _button("RETRACE YOUR ROUTE", func(): teleport_room_requested.emit(), 17, 58.0)
	teleport_room_button.accessibility_name = "Retrace Your Route"
	teleport_room_button.accessibility_description = "Walk back along the route you actually travelled. The game does not skip the mission or teleport you to a safe point."
	quick_actions.add_child(teleport_room_button)
	var camera_button := _button("LOOK AROUND", _quick_camera_view, 17, 58.0)
	camera_button.accessibility_name = "Look Around"
	camera_button.accessibility_description = "Change the camera view around the ranger."
	quick_actions.add_child(camera_button)
	quick_actions.add_child(_button("SETTINGS", _quick_open_settings, 17, 58.0))
	quick_actions.add_child(_button("GAME MENU", _quick_open_menu, 17, 58.0))
	quick_actions.add_child(_button("CLOSE", _close_quick_actions, 17, 58.0))
	# Keep secondary survival tools out of the always-visible action cluster.
	# They remain one tap away in the compact Quick Actions drawer.
	for secondary in [_pickup_button, _equip_button, _vehicle_button, _weapon_cycle_button, _eat_button, _drink_button, _rest_button]:
		if secondary.get_parent() == _action_column:
			_action_column.remove_child(secondary)
			quick_actions.add_child(secondary)

	# One-tap switch for the game's own reader; never changes Android TalkBack.
	_reader_toggle_button = _button("Game Reader: OFF", _toggle_game_reader, 18, 58.0)
	_reader_toggle_button.name = "GameReaderToggle"
	_reader_toggle_button.custom_minimum_size = Vector2(190.0, 58.0)
	_reader_toggle_button.accessibility_name = "Game screen reader off"
	_reader_toggle_button.accessibility_description = "Turns only the game's spoken guidance on or off. Android TalkBack is not changed."
	_style_gameplay_button(_reader_toggle_button)
	_reader_toggle_button.visible = true
	quick_actions.add_child(_reader_toggle_button)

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
	# The live world is shown during play; the menu surface stays forest green.
	_bg.color = Color(0.025, 0.075, 0.035, 0.88)
	var sz: int = int(GameManager.settings["text_size"]) if bool(GameManager.settings.get("accessibility_enabled", false)) else 36
	if _quick_actions_panel != null:
		_quick_actions_panel.visible = _quick_actions_open and _in_story and not _decision_active
	if _reader_toggle_button != null:
		_reader_toggle_button.text = "Game Reader: ON" if _screen_reader_active() else "Game Reader: OFF"
		_reader_toggle_button.visible = false
	if _more_button != null:
		_more_button.visible = _in_story and not _decision_active
	if _mission_guide_button != null:
		_mission_guide_button.visible = false
	if _team_voice_button != null:
		_team_voice_button.visible = _team_voice_available and _in_story and not _decision_active
	if _movement_controls != null:
		_movement_controls.visible = _in_story and not _decision_active
		# Keep essential controls visible even when spoken guidance is enabled.
		_movement_controls.modulate = Color.WHITE
		_movement_controls.mouse_filter = Control.MOUSE_FILTER_STOP
		_touch_joystick.visible = true
		_touch_joystick.accessibility_description = "Single joystick for all gameplay modes. Move one finger from the centre toward the direction you want to travel, then release to stop."
		_action_column.visible = true
		if _camera_button != null:
			_camera_button.visible = false
	if _choices != null and _decision_active:
		_choices.modulate = Color.WHITE
		_choices.mouse_filter = Control.MOUSE_FILTER_IGNORE if _screen_reader_active() else Control.MOUSE_FILTER_STOP
	_text.add_theme_font_size_override("font_size", sz)
	_feedback.add_theme_font_size_override("font_size", maxi(24, sz - 6))
	if _feedback_heading != null:
		_feedback_heading.add_theme_font_size_override("font_size", maxi(18, sz - 12))
	for b in _choices.get_children():
		(b as Button).add_theme_font_size_override("font_size", _btn_font())
	view_container.visible = _in_story and not _dim.visible
	if not bool(GameManager.settings.get("voice_enabled", false)):
		DisplayServer.tts_stop()


# ------------------------------------------------------------ public API

func set_in_story(value: bool) -> void:
	_in_story = value
	_quick_actions_open = false
	if _quick_actions_panel != null:
		_quick_actions_panel.visible = false
	if _objective_panel != null:
		# Keep the current mission title and objective visible during exploration.
		# This gives players a quiet visual reminder without adding another control.
		_objective_panel.visible = value and not _dim.visible
	if _team_voice_button != null:
		_team_voice_button.visible = _team_voice_available and value and not _decision_active
	if _movement_controls != null:
		_movement_controls.visible = value and not _decision_active
		# Keep essential controls visible even when spoken guidance is enabled.
		_movement_controls.modulate = Color.WHITE
		_movement_controls.mouse_filter = Control.MOUSE_FILTER_STOP
		_touch_joystick.visible = true
		_action_column.visible = true
		if _camera_button != null:
			_camera_button.visible = false
	if _scroll != null:
		_scroll.visible = not value
		_scroll.size_flags_vertical = Control.SIZE_SHRINK_BEGIN if value else Control.SIZE_EXPAND_FILL
		_scroll.custom_minimum_size = Vector2.ZERO
	if _status != null:
		_status.visible = not value
	if _title != null:
		_title.visible = not value
	if _feedback_panel != null:
		_feedback_panel.visible = false
	if _choices != null:
		_choices.visible = false
	_choices_panel.visible = false
	if _decision_active:
		action_prompt_changed.emit(false)
	_decision_active = false
	_scene_action_timer = 0.0
	if _top_bar != null:
		_top_bar.visible = not value
	if _more_button != null:
		_more_button.visible = value and not _decision_active
	if _mission_guide_button != null:
		_mission_guide_button.visible = false
	if _reader_toggle_button != null:
		# Screen reader controls are available only in Settings.
		_reader_toggle_button.visible = false
	if _bg != null:
		_bg.color = Color(0.0, 0.0, 0.0, 0.0) if value else Color(0.025, 0.075, 0.035, 0.88)
	if view_container != null:
		view_container.visible = value and not _dim.visible


func _quick_mission_guide() -> void:
	_close_quick_actions()
	mission_guide_requested.emit()


func _quick_camera_view() -> void:
	_close_quick_actions()
	camera_view_requested.emit()


func _quick_open_settings() -> void:
	_close_quick_actions()
	show_settings()


func _quick_open_menu() -> void:
	_close_quick_actions()
	toggle_menu()


func toggle_quick_actions() -> void:
	if not _in_story or _decision_active:
		return
	_quick_actions_open = not _quick_actions_open
	if _quick_actions_panel != null:
		_quick_actions_panel.visible = _quick_actions_open
	if _quick_actions_open:
		speak("Quick actions opened. Mission Guide, Look Around, Settings, Game Menu and Close are available. Touch an action to hear its name, then double tap to open it.", true)
	else:
		speak("Quick actions closed.", true)


func open_quick_actions() -> void:
	if not _in_story or _decision_active:
		return
	_quick_actions_open = true
	if _quick_actions_panel != null:
		_quick_actions_panel.visible = true
	speak("Quick actions opened. Mission Guide, Look Around, Settings and Close are available.", true)


func _close_quick_actions() -> void:
	_quick_actions_open = false
	if _quick_actions_panel != null:
		_quick_actions_panel.visible = false


func show_scene(info: Dictionary) -> void:
	_last_contextual_actions.clear()
	# Gameplay is a clean full-screen world: no main-menu or profile controls remain visible.
	if _top_bar != null:
		_top_bar.visible = false
	if _more_button != null:
		_more_button.visible = false
	if _reader_toggle_button != null:
		_reader_toggle_button.visible = false
	if _quick_actions_panel != null:
		_quick_actions_panel.visible = false
	if _objective_panel != null:
		# Keep the active objective visible while the player navigates the 3D world.
		_objective_panel.visible = true
	# Mission choices open automatically when the player reaches the marked mission location.
	_decision_active = false
	_quick_actions_open = false
	if _quick_actions_panel != null:
		_quick_actions_panel.visible = false
	_scene_action_timer = 0.0
	_scroll.visible = false
	_status.visible = bool(info.get("fresh_adventure", false))
	_title.visible = false
	_feedback_panel.visible = false
	_movement_controls.visible = true
	_choices.visible = false
	_choices_panel.visible = false
	_current_text = String(info["text"])
	_current_scene_id = String(info.get("scene_id", ""))
	if _objective_label != null:
		var mission_title := String(info.get("header", "NIGHTRIFT Operation"))
		var objective_text := String(info.get("objective", "Reach the marked mission location."))
		var active_task_value: Variant = info.get("active_task", {})
		var active_task: Dictionary = active_task_value if typeof(active_task_value) == TYPE_DICTIONARY else {}
		if not active_task.is_empty():
			objective_text = String(active_task.get("objective", objective_text))
		var mission_interface: Dictionary = info.get("mission_interface", {})
		var operation_label := String(mission_interface.get("operation_label", "FIELD OPERATION"))
		var stage_number := maxi(1, int(info.get("mission_task_index", info.get("mission_stage", 1))))
		var stage_total := maxi(stage_number, int(info.get("mission_task_count", info.get("mission_stage_count", stage_number))))
		var stage_line := operation_label.capitalize() + " | Objective " + str(stage_number) + " of " + str(stage_total)
		var task_kind := String(active_task.get("kind", ""))
		var task_names := {
			"combat": "Combat",
			"sprint": "Running Route",
			"flight": "Aerial Movement",
			"teleport": "Guardian Movement",
			"airlift": "Aircraft Route",
			"vehicle": "Driving",
			"water": "Water Crossing",
			"rescue": "Rescue",
			"extraction": "Extraction",
			"search": "Search",
			"repair": "Repair",
			"delivery": "Supply Delivery",
			"observation": "Reconnaissance",
			"wildlife": "Wildlife Protection",
			"exploration": "Exploration",
			"construction": "Field Engineering",
			"general": "Field Task",
			"swimming": "Swimming Route",
			"survival": "Survival",
			"evacuation": "Evacuation",
			"interact": "Field Interaction"
		}
		var task_label := String(task_names.get(task_kind, "FIELD TASK"))
		if bool(active_task.get("optional", false)):
			task_label = "Optional " + task_label
		var next_objective_display := mission_title + "\n" + stage_line + (("\n" + task_label) if not active_task.is_empty() else "") + "\n" + objective_text
		var objective_changed := _current_scene_id != String(info.get("scene_id", "")) or _current_objective_display != next_objective_display
		_current_objective_display = next_objective_display
		_objective_label.text = _current_objective_display
		_objective_panel.visible = true
		if objective_changed:
			_play_objective_intro_fx()
	var context_actions: Array = info.get("available_actions", ["interact"])
	if _jump_button != null:
		_jump_button.visible = context_actions.has("jump")
	if _rescue_button != null:
		_rescue_button.visible = context_actions.has("rescue")
	if _weapon_button != null:
		_weapon_button.visible = context_actions.has("shoot")
	if _interact_button != null:
		_interact_button.visible = false
	_scene_action_timer = 0.0
	_text.text = _current_text
	_scroll.scroll_vertical = 0
	_title.text = String(info.get("header", ""))
	_status.text = String(info.get("status", ""))
	_clear(_choices)
	_current_options = info["choices"]
	_choice_count = _current_options.size()
	for i in _choice_count:
		var b := _button(String(_current_options[i]), _on_choice.bind(i), 0, 64.0)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_choices.add_child(b)
	# Story narration is separate. Options open automatically when the player reaches the marked mission location.


func update_survival_clock(status: String) -> void:
	if _in_story and _status != null:
		_status.text = status
		_status.visible = true


func open_action_prompt() -> void:
	if not _in_story or _decision_active or _choices.get_child_count() == 0:
		return
	_scene_action_timer = 0.0
	_quick_actions_open = false
	if _quick_actions_panel != null:
		_quick_actions_panel.visible = false
	_decision_active = true
	accessibility_sound_requested.emit("choice")
	action_prompt_changed.emit(true)
	_movement_controls.visible = false
	_choices.visible = true
	_choices_panel.visible = true
	_choices.modulate = Color.WHITE
	_choices.mouse_filter = Control.MOUSE_FILTER_IGNORE if _screen_reader_active() else Control.MOUSE_FILTER_STOP
	call_deferred("_announce_action_prompt")


func _announce_action_prompt() -> void:
	_announce_screen_content()
	if _screen_reader_active() and _choices.get_child_count() > 0:
		# Opening a list never changes the user's focus. The player chooses an option explicitly.
		announce_action("Mission actions opened. " + str(_choices.get_child_count()) + " options are available. Touch an option to hear its name, then double tap that option to select it.")


func show_site_hint(message: String, seconds: float = 3.2) -> void:
	if _objective_label == null or _objective_panel == null:
		return
	_objective_label.text = message
	_objective_panel.visible = true
	if _site_hint_tween != null and _site_hint_tween.is_valid():
		_site_hint_tween.kill()
	_site_hint_tween = create_tween()
	_site_hint_tween.tween_interval(seconds)
	_site_hint_tween.tween_callback(func():
		if _objective_panel != null:
			if _in_story and not _current_objective_display.is_empty():
				_objective_label.text = _current_objective_display
				_objective_panel.visible = false
			else:
				_objective_panel.visible = false
	)


func _play_objective_intro_fx() -> void:
	if _objective_panel == null or not is_instance_valid(_objective_panel):
		return
	if _objective_fx_tween != null and _objective_fx_tween.is_valid():
		_objective_fx_tween.kill()
	_objective_panel.pivot_offset = _objective_panel.size * 0.5
	_objective_panel.scale = Vector2(0.97, 0.97)
	_objective_panel.modulate = Color(1.28, 1.16, 0.72, 1.0)
	_objective_fx_tween = create_tween()
	_objective_fx_tween.set_parallel(true)
	_objective_fx_tween.tween_property(_objective_panel, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_objective_fx_tween.tween_property(_objective_panel, "modulate", Color.WHITE, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func show_feedback(text: String, good: bool = true, seconds: float = 6.0) -> void:
	if not is_instance_valid(_feedback_panel) or not is_instance_valid(_feedback):
		return
	_feedback.text = text.strip_edges()
	_feedback_heading.text = "ACTION COMPLETE" if good else "FIELD ALERT"
	_feedback_heading.add_theme_color_override("font_color", GOOD if good else ACCENT)
	_feedback.add_theme_color_override("font_color", Color.WHITE)
	_feedback_panel.add_theme_stylebox_override("panel", _box(Color(0.012, 0.026, 0.042, 0.96), GOOD if good else ACCENT, 2, 14, 12))
	_feedback_panel.visible = true
	_feedback_panel.modulate.a = 1.0
	if _fb_tween != null and _fb_tween.is_valid():
		_fb_tween.kill()
	_fb_tween = create_tween()
	_fb_tween.tween_interval(seconds)
	_fb_tween.tween_property(_feedback_panel, "modulate:a", 0.0, 0.22)
	_fb_tween.tween_callback(func():
		_feedback_panel.visible = false
		_feedback_panel.modulate.a = 1.0
	)


func show_rest_banner(message: String) -> void:
	show_feedback(message + " Take a moment to rest before continuing.", true, 9.0)


func show_safety_break() -> void:
	var box := _open_modal("safety_break")
	box.add_child(_head("Time for a break", 46, GOOD))
	_safety_label = _label(32, Color.WHITE)
	_safety_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_safety_label)
	var remaining: int = GameManager.get_safety_remaining()
	var rest_message := "You have reached your daily play limit. Your saved journey will be ready after a 24-hour rest. Your progress is safe on this device."
	_safety_label.text = rest_message + "\nTime remaining: %d hours, %d minutes and %d seconds." % [remaining / 3600, (remaining % 3600) / 60, remaining % 60]


func _announce_screen_content(force: bool = false) -> void:
	if not _screen_reader_active():
		return

	# Read requested tutorial text, but never grab focus just because a screen opened.
	if _modal_kind == "screen_reader_tutorial" and _dim.visible:
		var lesson_parts: Array[String] = []
		for node in _modal_box.find_children("*", "Label", true, false):
			var lesson_label := node as Label
			if lesson_label != null and lesson_label.is_visible_in_tree() and lesson_label.text.strip_edges() != "":
				lesson_parts.append(lesson_label.text.strip_edges())
		if not lesson_parts.is_empty():
			speak(". ".join(lesson_parts), force, 0.82)
		return

	# Focus is user-owned: swipe or touch selects a control. Opening a menu,
	# announcement, or speech completion must never move it automatically.



func announce_action(text: String) -> void:
	# Announcements use the in-game reader when enabled. If Android TalkBack is
	# active on its own, use the phone's speech engine without changing focus.
	_last_accessibility_announcement = ""
	if _screen_reader_active():
		speak(text)
		return
	if OS.has_feature("android") and Engine.has_singleton("KittenTTSAndroid"):
		var accessibility_bridge: Object = Engine.get_singleton("KittenTTSAndroid")
		if accessibility_bridge.has_method("isTalkBackEnabled") and bool(accessibility_bridge.call("isTalkBackEnabled")):
			_speak_system_voice(text, 0.82)


func speak(text: String, force: bool = false, speech_rate: float = 0.85) -> void:
	# The in-game reader provides fast control feedback during gameplay.
	# TalkBack itself remains independent and is never toggled by the game.
	if not _screen_reader_active():
		return
	_speak_system_voice(text, speech_rate)


func speak_story_narration(text: String, speech_rate: float = 0.9) -> void:
	# Story fallback voice is independent from the optional screen reader.
	# This keeps Hindi narration audible even when accessibility mode is off.
	if not bool(GameManager.settings.get("live_narration_enabled", true)):
		return
	_speak_system_voice(text, speech_rate)


func _speak_system_voice(text: String, speech_rate: float) -> void:
	if text.strip_edges().is_empty():
		return
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return
	# Android may expose the installed voice under a regional language code.
	var voice_id := ""
	var has_hindi_text := false
	for char_index in range(text.length()):
		var codepoint := text.unicode_at(char_index)
		if codepoint >= 0x0900 and codepoint <= 0x097F:
			has_hindi_text = true
			break
	var languages := ["hi-IN", "hi", "en-IN", "en-US", "en"] if has_hindi_text else ["en-IN", "en-US", "en", "hi-IN", "hi"]
	for language in languages:
		var language_voices := DisplayServer.tts_get_voices_for_language(language)
		if not language_voices.is_empty():
			voice_id = language_voices[0]
			break
	if voice_id.is_empty():
		for voice_info in DisplayServer.tts_get_voices():
			if voice_info is Dictionary:
				var candidate := String(voice_info.get("id", voice_info.get("name", "")))
				if not candidate.is_empty():
					voice_id = candidate
					break
	if voice_id.is_empty():
		return
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(
		text,
		voice_id,
		clampi(int(float(GameManager.settings.get("volume", 0.7)) * 100.0), 0, 100),
		1.0,
		clampf(speech_rate, 0.65, 1.0)
	)


func handle_system_back() -> void:
	# Back always moves one level up; it never passes through to a button underneath.
	if _dim.visible:
		var previous_modal := _modal_kind
		if previous_modal == "exit_confirmation":
			close_modal()
			return
		if previous_modal == "menu":
			if _in_story:
				close_modal()
			else:
				show_exit_confirmation()
			return
		close_modal()
		if previous_modal in ["privacy", "terms", "about"]:
			show_profile()
		elif previous_modal in ["contact", "awards", "credits", "accessibility_settings", "gameplay_controls_settings", "audio_settings"]:
			show_settings()
		elif previous_modal in ["settings", "admin_dashboard", "achievements"]:
			show_profile()
		elif previous_modal in ["admin_account_controls", "admin_panel", "power_admin"]:
			show_admin_dashboard() if bool(GameManager.settings.get("is_admin", false)) else show_profile()
		elif previous_modal == "admin_account_list":
			show_admin_account_controls()
		elif previous_modal == "profile_name":
			if bool(GameManager.settings.get("setup_completed", false)):
				show_menu(_in_story)
			else:
				show_exit_confirmation()
		elif previous_modal == "avatar":
			if bool(GameManager.settings.get("setup_completed", false)):
				show_menu(_in_story)
			else:
				show_avatar_setup(true)
		else:
			show_menu(_in_story)
		return
	if _in_story:
		show_menu(true)
	else:
		show_exit_confirmation()


func show_exit_confirmation() -> void:
	if _dim.visible and _modal_kind == "exit_confirmation":
		close_modal()
		return
	if _dim.visible and _modal_kind != "menu":
		var previous_modal := _modal_kind
		close_modal()
		if previous_modal in ["summary", "decision_failure"]:
			show_menu(false)
		return
	var box := _open_modal("exit_confirmation")
	box.add_child(_head("Leave the game?", 42, ACCENT))
	var message := _label(28, Color.WHITE)
	message.text = "Your progress is saved on this device. You can return to the game later."
	box.add_child(message)
	box.add_child(_button("Stay in the game", close_modal, 28, 96.0))
	box.add_child(_button("Exit game", func(): exit_requested.emit(), 28, 96.0))
	call_deferred("_announce_screen_content")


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
	accessibility_sound_requested.emit("menu_open")
	_clear(_modal_box)
	_dim.visible = true
	if view_container != null and _in_story:
		view_container.visible = false
	_update_blocked()
	return _modal_box


func close_modal() -> void:
	if _in_story and DisplayServer.has_feature(DisplayServer.FEATURE_ORIENTATION):
		var keep_portrait := bool(GameManager.settings.get("accessibility_enabled", false)) or bool(GameManager.settings.get("gameplay_portrait_mode", false))
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT if keep_portrait else DisplayServer.SCREEN_LANDSCAPE)
	if _summary_auto_advance != null and _summary_auto_advance.is_valid():
		_summary_auto_advance.kill()
	_summary_auto_advance = null
	_dim.visible = false
	_modal_kind = ""
	accessibility_sound_requested.emit("menu_back")
	if view_container != null:
		view_container.visible = _in_story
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
	cb.disabled = key in ["high_contrast", "auto_read", "voice_enabled"] and not bool(GameManager.settings.get("accessibility_enabled", false))
	cb.custom_minimum_size = Vector2(0, 72)
	cb.add_theme_font_size_override("font_size", 30)
	cb.add_theme_color_override("font_color", Color.WHITE)
	cb.toggled.connect(func(on: bool):
		GameManager.set_setting(key, on)
		if key == "voice_enabled":
			GameManager.set_setting("auto_read", on)
		announce_action(text + (", on" if on else ", off"))
		accessibility_sound_requested.emit("click")
	)
	box.add_child(cb)


func show_menu(in_story: bool) -> void:
	_in_story = in_story
	if DisplayServer.has_feature(DisplayServer.FEATURE_ORIENTATION):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
	_erase_armed = false
	var box := _open_modal("menu")
	box.add_child(_head("NIGHTRIFT", 48, ACCENT))
	var info := _label(24, Color(0.82, 0.94, 0.86))
	info.text = "Player: %s  |  Guardian Rank: %s  |  Missions completed: %d" % [
		GameManager.get_player_name(), GameManager.get_survival_rank_name(), GameManager.survival_runs]
	box.add_child(info)
	if GameManager.has_niharika_companion():
		var guardian_status := _label(22, Color(0.78, 0.92, 1.0))
		guardian_status.text = "GUARDIAN COMPANION: NIHARIKA — Always beside your Kuldeep profile in solo, team and offline play."
		guardian_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		guardian_status.accessibility_name = "Guardian companion Niharika"
		guardian_status.accessibility_description = "Niharika remains attached to your Kuldeep profile in solo, team and offline play."
		box.add_child(guardian_status)
	var operations_heading := _label(22, ACCENT)
	operations_heading.text = "WHAT WOULD YOU LIKE TO DO?"
	box.add_child(operations_heading)
	var profile := _button("SETTINGS", show_profile, 28, 96.0)
	profile.accessibility_name = "Settings"
	profile.accessibility_description = "Open player profile, achievements, accessibility, privacy and game settings."
	box.add_child(profile)
	var solo := _button("START GAME", show_start_game_screen, 30, 108.0)
	solo.accessibility_name = "Start Game"
	solo.accessibility_description = "Start a new NIGHTRIFT operation immediately. No campaign selection or extra setup is needed."
	box.add_child(solo)
	# Keep the Team entry visible for discoverability, but lock it for guests.
	# Only an active online session can open live team play.
	var can_use_online_teams := not _team_access_token.is_empty() and String(GameManager.settings.get("account_mode", "guest")) == "online"
	var team := _button("PLAY WITH TEAMS" if can_use_online_teams else "PLAY WITH TEAMS — LOGIN REQUIRED", func():
		if can_use_online_teams:
			team_requested.emit()
		else:
			announce_action("Log in to enable team play.")
			login_requested.emit()
	, 28, 100.0)
	team.accessibility_name = "Play with Teams" if can_use_online_teams else "Play with Teams, locked. Log in required."
	team.accessibility_description = "Open your online squad room." if can_use_online_teams else "Team play is disabled until you log in. Activate this button to open login."
	team.disabled = not can_use_online_teams
	box.add_child(team)
	if not can_use_online_teams:
		var team_login := _button("LOG IN TO ENABLE TEAMS", func(): login_requested.emit(), 26, 84.0)
		team_login.accessibility_name = "Log in to enable team play"
		team_login.accessibility_description = "Sign in to unlock online teams and invitations."
		box.add_child(team_login)
	if String(GameManager.settings.get("account_mode", "guest")) in ["online", "offline"] and bool(GameManager.settings.get("offline_profile_previously_authenticated", false)):
		var offline_team := _button("OFFLINE SQUAD", func(): offline_squad_requested.emit(), 28, 100.0)
		offline_team.accessibility_name = "Offline Squad"
		offline_team.accessibility_description = "Start a local companion-supported mission without connecting to other players. Available only to a profile that has signed in before."
		box.add_child(offline_team)
	if in_story:
		var resume_note := _label(22, Color(0.8, 0.95, 1.0))
		resume_note.text = "Your current operation is active. Choose Start Game to continue exploring."
		box.add_child(resume_note)
	call_deferred("_announce_screen_content")


func show_start_game_screen() -> void:
	# One tap starts a new standalone operation. No campaign or chapter selection is needed.
	close_modal()
	story_chosen.emit(-3)


func show_solo_journey_options() -> void:
	# Kept for older menu calls; NIGHTRIFT has no chapter-selection screen.
	show_start_game_screen()


func _start_fresh_journey() -> void:
	GameManager.clear_journey_checkpoint()
	close_modal()
	story_chosen.emit(-3)


func show_free_adventure_screen() -> void:
	var box := _open_modal("free_adventure")
	box.add_child(_head("DRIVING AND FLYING", 42, ACCENT))
	var intro := _label(24, Color.WHITE)
	intro.text = "Choose a vehicle, steer through five glowing route gates and reach the finish. Your time is recorded for each run."
	box.add_child(intro)
	var car := _button("CAR RACE", func():
		close_modal()
		story_chosen.emit(-4)
	, 28, 94.0)
	car.accessibility_name = "Car racing"
	car.accessibility_description = "Drive through five visible route gates, steer between lanes and reach the finish. Your time is recorded."
	box.add_child(car)
	var bike := _button("BIKE RIDE", func():
		close_modal()
		story_chosen.emit(-5)
	, 28, 94.0)
	bike.accessibility_name = "Bike racing"
	bike.accessibility_description = "Ride through five visible route gates, steer between lanes and reach the finish. Your time is recorded."
	box.add_child(bike)
	var flight := _button("AIRPLANE FLIGHT", func():
		close_modal()
		story_chosen.emit(-6)
	, 27, 94.0)
	flight.accessibility_name = "Airport and airplane flight"
	flight.accessibility_description = "Fly through five sky gates, steer the aircraft and reach the finish. Your flight time is recorded."
	box.add_child(flight)
	box.add_child(_button("BACK", show_start_game_screen, 24, 78.0))
	call_deferred("_announce_screen_content")

func _continue_campaign() -> void:
	close_modal()
	story_chosen.emit(-3)


func show_achievements() -> void:
	var box := _open_modal("achievements")
	box.add_child(_head("ACHIEVEMENTS", 44, ACCENT))
	var entries: Array = GameManager.get_achievement_entries()
	var unlocked := 0
	for entry in entries:
		if bool(entry.get("unlocked", false)):
			unlocked += 1
	var summary := _label(25, GOOD)
	summary.text = "Achievements unlocked: %d of %d" % [unlocked, entries.size()]
	box.add_child(summary)
	var intro := _label(21, Color(0.82, 0.9, 0.86))
	intro.text = "This is your personal progress. Completed achievements are marked Unlocked; the others show what remains."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(intro)
	for entry in entries:
		var unlocked_now := bool(entry.get("unlocked", false))
		var title := _label(24, GOOD if unlocked_now else Color(0.76, 0.8, 0.82))
		title.text = String(entry.get("name", "Achievement")) + " — " + ("Unlocked" if unlocked_now else "Locked")
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(title)
		var description := _label(20, Color.WHITE)
		description.text = String(entry.get("description", "")) + " Progress: " + String(entry.get("progress", ""))
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(description)
	box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_profile() -> void:
	var box := _open_modal("profile")
	box.add_child(_head("MY ACCOUNT", 44, ACCENT))
	var account_mode := String(GameManager.settings.get("account_mode", "guest"))
	var username := String(GameManager.settings.get("account_username", GameManager.get_player_name()))
	var full_name := String(GameManager.settings.get("account_full_name", ""))
	if account_mode != "online":
		var guest_note := _label(24, Color.WHITE)
		guest_note.text = "You are playing without an active online session. Sign in to access your online profile and live teams. Previously signed-in profiles can still use Offline Squad."
		box.add_child(guest_note)
		box.add_child(_button("LOG IN FOR ONLINE TEAMS", func(): login_requested.emit(), 27, 88.0))
		box.add_child(_button("Settings", show_settings, 28, 88.0))
		box.add_child(_button("Privacy Policy", _show_privacy_policy, 26, 84.0))
		box.add_child(_button("Terms and Conditions", _show_terms, 26, 84.0))
		box.add_child(_button("Celebration Hall", show_celebration_options, 25, 82.0))
		box.add_child(_button("Back to Main Menu", func(): show_menu(_in_story), 26, 84.0))
		call_deferred("_announce_screen_content")
		return
	var status := _label(25, Color.WHITE)
	status.text = "Player: " + (full_name if not full_name.is_empty() else username if not username.is_empty() else "Guest")
	status.text += "\nUsername: " + (username if not username.is_empty() else "Guest")
	status.text += "\nAccount: " + ("Invited online account" if account_mode == "online" else "Guest — basic local play")
	if account_mode == "online":
		var recovery_email := String(GameManager.settings.get("account_email", ""))
		status.text += "\nRecovery email: " + (recovery_email if not recovery_email.is_empty() else "Not added")
	status.text += "\nCharacter: " + String(GameManager.get_avatar_data().get("name", "Explorer"))
	box.add_child(status)
	box.add_child(_button("EDIT PROFILE", func(): profile_completion_requested.emit(), 26, 84.0))
	box.add_child(_button("PLAYER CONNECTIONS", func(): show_connections_screen(), 26, 86.0))
	box.add_child(_button("CEREMONY HALL", func(): marriage_requested.emit(), 25, 82.0))
	box.add_child(_button("CELEBRATION HALL", show_celebration_options, 25, 82.0))
	var bio_heading := _label(23, ACCENT)
	bio_heading.text = "ABOUT ME"
	box.add_child(bio_heading)
	var bio_editor_label := _label(22, Color.WHITE)
	bio_editor_label.text = "Your introduction"
	box.add_child(bio_editor_label)
	var bio_editor := TextEdit.new()
	bio_editor.text = GameManager.get_profile_bio()
	bio_editor.placeholder_text = "Write a few lines about yourself"
	bio_editor.accessibility_name = "Your profile introduction"
	bio_editor.custom_minimum_size = Vector2(0, 150)
	bio_editor.add_theme_font_size_override("font_size", 23)
	box.add_child(bio_editor)
	box.add_child(_button("SAVE MY INTRODUCTION", func():
		var value := bio_editor.text.strip_edges().substr(0, 240)
		GameManager.set_profile_bio(value)
		if not _marriage_token.is_empty():
			_marriage_request("update_bio", {"bio": value})
		show_feedback("Your introduction has been saved.", true, 3.0)
		show_profile()
	, 24, 78.0))
	box.add_child(_button("ADD CONNECTIONS", func(): show_connections_screen(), 26, 90.0))
	box.add_child(_button("FOLLOWERS", func(): show_connections_screen_for_tab("followers"), 25, 78.0))
	box.add_child(_button("FOLLOWING", func(): show_connections_screen_for_tab("following"), 25, 78.0))
	var story_partner: Dictionary = GameManager.get_story_partner_profile()
	var partner_heading := _label(24, ACCENT)
	partner_heading.text = "GUARDIAN COMPANION"
	box.add_child(partner_heading)
	var partner_info := _label(21, Color.WHITE)
	partner_info.text = "Niharika\nFictional Game Character — not a real player.\nNo username or password.\nFollows you: Yes. You follow her: Yes.\nLevel: %d — %s (mirrors your level).\n\n%s" % [int(story_partner.get("level", 1)), String(story_partner.get("rank", "Trail Scout")), String(story_partner.get("bio", ""))]
	box.add_child(partner_info)
	if GameManager.has_niharika_companion():
		_add_guardian_profile_preview(box)
	var achievement_entries: Array = GameManager.get_achievement_entries()
	var achievements_unlocked := 0
	for achievement in achievement_entries:
		if bool(achievement.get("unlocked", false)):
			achievements_unlocked += 1
	var achievement_summary := _label(23, GOOD)
	achievement_summary.text = "Achievements unlocked: %d of %d" % [achievements_unlocked, achievement_entries.size()]
	box.add_child(achievement_summary)
	var name_label := _label(25, Color.WHITE)
	name_label.text = "Your name"
	box.add_child(name_label)
	var profile_name := LineEdit.new()
	profile_name.placeholder_text = "Enter your name"
	profile_name.accessibility_name = "Your name"
	profile_name.accessibility_description = "Enter or edit your player name."
	profile_name.text = String(GameManager.settings.get("player_name", ""))
	profile_name.custom_minimum_size = Vector2(0, 76)
	profile_name.add_theme_font_size_override("font_size", 28)
	profile_name.focus_mode = Control.FOCUS_ALL
	box.add_child(profile_name)
	box.add_child(_button("Save Name", func():
		GameManager.set_setting("player_name", profile_name.text.strip_edges())
		announce_action("Name saved")
		show_profile()
	, 26, 84.0))
	var animal_label := _label(25, Color.WHITE)
	animal_label.text = "Animal companion (optional)"
	box.add_child(animal_label)
	var animal_choice := OptionButton.new()
	var animal_ids := ["", "aira", "kavyanshu_german_shepherd", "labrador", "golden_retriever", "red_fox", "owl", "pony", "wolf", "red_panda", "deer", "falcon", "camel"]
	var animal_labels := ["No animal companion", "Arrow — Cat", "German Shepherd", "Labrador Retriever", "Golden Retriever", "Red Fox Scout", "Owl Scout", "Pony", "Wolf Scout", "Red Panda Scout", "Deer Companion", "Falcon Scout", "Camel — owner not assigned yet"]
	for animal_index in range(animal_ids.size()):
		animal_choice.add_item(animal_labels[animal_index], animal_index)
	animal_choice.custom_minimum_size = Vector2(0, 76)
	animal_choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	animal_choice.accessibility_name = "Choose animal companion"
	animal_choice.accessibility_description = "Animal companions are optional. Choose no animal, Arrow the cat, a German Shepherd, a Labrador, a Golden Retriever, a fox, an owl, a pony, a wolf, a red panda, a deer, or a falcon. The camel is visible in the companion store but cannot be assigned until its owner is decided."
	var camel_index := animal_ids.find("camel")
	if camel_index >= 0:
		animal_choice.set_item_disabled(camel_index, true)
	var current_animal := String(GameManager.settings.get("animal_companion", ""))
	var current_animal_index := animal_ids.find(current_animal)
	animal_choice.select(current_animal_index if current_animal_index >= 0 else 0)
	var is_kuldeep_account := String(GameManager.settings.get("account_username", "")).to_lower() == "kuldeep"
	if is_kuldeep_account:
		for animal_index in range(1, animal_ids.size()):
			animal_choice.set_item_disabled(animal_index, true)
		animal_choice.select(0)
	box.add_child(animal_choice)
	if not is_kuldeep_account:
		box.add_child(_button("Save Animal Choice", func():
			var selected_animal := String(animal_ids[animal_choice.selected])
			GameManager.set_setting("animal_companion", selected_animal, false)
			GameManager.set_setting("animal_owner", String(GameManager.settings.get("account_username", "Guest")).to_lower(), false)
			GameManager.set_setting("animal_choice_set", true, false)
			GameManager.save_game()
			animal_companion_changed.emit()
			announce_action("Animal choice saved")
			show_profile()
		, 26, 84.0))
	else:
		var no_animal_note := _label(21, Color(0.72, 0.88, 0.8))
		no_animal_note.text = "Your character has a permanent guardian companion. No animal is assigned to this character."
		box.add_child(no_animal_note)
	if account_mode != "online":
		box.add_child(_button("Sign in to an invited account", func(): login_requested.emit(), 27, 88.0))
	else:
		box.add_child(_button("Edit profile information", func(): profile_completion_requested.emit(), 26, 84.0))
		box.add_child(_button("Change Password", func(): password_change_requested.emit(), 26, 84.0))
		var granted_options := GameManager.get_granted_power_options()
		if not granted_options.is_empty():
			var power_label := _label(22, Color(0.82, 0.94, 0.9))
			power_label.text = "Assigned Guardian Power"
			box.add_child(power_label)
			var power_picker := OptionButton.new()
			power_picker.custom_minimum_size = Vector2(0, 72)
			power_picker.accessibility_name = "Choose assigned guardian power"
			for option_index in range(granted_options.size()):
				var power_data: Dictionary = granted_options[option_index]
				power_picker.add_item(String(power_data.get("name", power_data.get("id", "Guardian Power"))))
				power_picker.set_item_metadata(option_index, String(power_data.get("id", "")))
				if String(power_data.get("id", "")) == GameManager.get_selected_power():
					power_picker.select(option_index)
			power_picker.item_selected.connect(func(index: int):
					GameManager.select_power(String(power_picker.get_item_metadata(index)))
					announce_action("Selected " + power_picker.get_item_text(index))
			)
			box.add_child(power_picker)
		if bool(GameManager.settings.get("is_admin", false)):
			box.add_child(_button("Manage Guardian Powers", show_power_admin_panel, 25, 84.0))
		else:
			box.add_child(_button("Request a Guardian Power", show_power_application_panel, 25, 84.0))
	if bool(GameManager.settings.get("is_admin", false)):
		box.add_child(_button("Admin Control Dashboard", show_admin_dashboard, 27, 88.0))
	elif bool(GameManager.settings.get("is_account_manager", false)):
		box.add_child(_button("Create Invited Player Account", show_admin_panel, 25, 84.0))
	box.add_child(_button("Settings", show_settings, 28, 88.0))
	box.add_child(_button("Achievements", show_achievements, 28, 88.0))
	box.add_child(_button("Privacy Policy", _show_privacy_policy, 26, 84.0))
	box.add_child(_button("Terms and Conditions", _show_terms, 26, 84.0))
	box.add_child(_button("About Us", _show_about, 26, 84.0))
	box.add_child(_button("Back to Main Menu", func(): show_menu(_in_story), 26, 84.0))
	call_deferred("_announce_screen_content")




func show_celebration_options() -> void:
	var box := _open_modal("celebration_options")
	box.add_child(_head("CHOOSE A CELEBRATION", 38, ACCENT))
	var intro := _label(21, Color.WHITE)
	intro.text = "Choose an occasion to prepare the hall. You can celebrate with friends and family in the game."
	box.add_child(intro)
	var occasions := [
		["Birthday Celebration", "birthday"],
		["Wedding Reception", "wedding"],
		["Engagement Celebration", "engagement"],
		["Anniversary", "anniversary"],
		["Graduation", "graduation"],
		["Baby Shower", "baby_shower"],
		["Family Reunion", "family_reunion"],
		["Festival Gathering", "festival"],
		["Housewarming", "housewarming"],
		["Farewell Celebration", "farewell"]
	]
	for occasion in occasions:
		var kind := String(occasion[1])
		box.add_child(_button(String(occasion[0]), func(): ceremony_hall_requested.emit(kind), 23, 76.0))
	box.add_child(_button("Back to Profile", show_profile, 24, 78.0))
	call_deferred("_announce_screen_content")


func show_ceremony_hall_controls(hall: Node) -> void:
	var box := _open_modal("ceremony_hall_controls")
	var is_wedding := is_instance_valid(hall) and String(hall.get("celebration_kind")) in ["wedding", "marriage"]
	box.add_child(_head("CELEBRATION HALL", 38, ACCENT))
	var info := _label(21, Color.WHITE)
	info.text = "The wedding mandap is ready inside the Celebration Hall. Guests can enjoy the ceremony, meal and refreshments." if is_wedding else "The hall is ready. Enjoy the celebration food, cake and refreshments."
	box.add_child(info)
	if not is_wedding:
		box.add_child(_button("Enjoy a Slice of Cake", func():
			if is_instance_valid(hall): show_feedback(String(hall.enjoy_cake()), true, 4.0)
		, 23, 76.0))
	box.add_child(_button("Enjoy Celebration Meal", func():
		if is_instance_valid(hall): show_feedback(String(hall.enjoy_food()), true, 4.0)
	, 23, 76.0))
	box.add_child(_button("Enjoy a Refreshing Drink", func():
		if is_instance_valid(hall): show_feedback(String(hall.enjoy_drink()), true, 4.0)
	, 23, 76.0))
	box.add_child(_button("Leave Hall", func():
		if is_instance_valid(hall): hall.finish_ceremony()
	, 24, 82.0))
	call_deferred("_announce_screen_content")


func _add_guardian_profile_preview(parent: Control) -> void:
	var heading := _label(24, Color(0.82, 0.94, 0.9))
	heading.text = "Your characters"
	parent.add_child(heading)
	var character_row := HBoxContainer.new()
	character_row.add_theme_constant_override("separation", 18)
	character_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(character_row)
	var character_ids := ["kuldeep", "niharika"]
	var character_labels := ["PLAYER", "GUARDIAN COMPANION"]
	for index in range(character_ids.size()):
		var character_card := VBoxContainer.new()
		character_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		character_card.custom_minimum_size = Vector2(0, 230)
		var portrait_container := SubViewportContainer.new()
		portrait_container.custom_minimum_size = Vector2(0, 210)
		portrait_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		portrait_container.stretch = true
		portrait_container.accessibility_name = character_labels[index]
		portrait_container.accessibility_description = "Three-dimensional character preview for the " + character_labels[index].to_lower() + "."
		var portrait_viewport := SubViewport.new()
		portrait_viewport.size = Vector2i(240, 240)
		portrait_viewport.transparent_bg = true
		portrait_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		portrait_container.add_child(portrait_viewport)
		var portrait_stage := Node3D.new()
		portrait_viewport.add_child(portrait_stage)
		var portrait_light := DirectionalLight3D.new()
		portrait_light.rotation_degrees = Vector3(-32.0, -28.0, 0.0)
		portrait_light.light_energy = 1.25
		portrait_stage.add_child(portrait_light)
		var portrait_camera := Camera3D.new()
		portrait_camera.position = Vector3(0.0, 1.12, 4.8)
		portrait_camera.look_at(Vector3(0.0, 1.05, 0.0), Vector3.UP)
		portrait_camera.current = true
		portrait_stage.add_child(portrait_camera)
		var portrait_model := ProceduralRanger.new()
		portrait_model.name = "ProfileCharacterModel"
		portrait_stage.add_child(portrait_model)
		portrait_model.build(String(character_ids[index]))
		portrait_model.position = Vector3(0.0, 0.0, 0.0)
		var character_label := _label(20, Color.WHITE)
		character_label.text = character_labels[index]
		character_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		character_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		character_card.add_child(portrait_container)
		character_card.add_child(character_label)
		character_row.add_child(character_card)


func show_admin_dashboard() -> void:
	if not bool(GameManager.settings.get("is_admin", false)):
		show_profile()
		return
	var box := _open_modal("admin_dashboard")
	box.add_child(_head("ADMIN CONTROL DASHBOARD", 40, ACCENT))
	var note := _label(22, Color.WHITE)
	note.text = "Owner controls are available only to Kuldeep's administrator account. Kavya can create invited player accounts but cannot ban players or change administrator settings."
	box.add_child(note)
	box.add_child(_button("Create New Player Account", show_admin_panel, 26, 86.0))
	box.add_child(_button("Manage Player Access", show_admin_account_controls, 26, 86.0))
	box.add_child(_button("Manage Guardian Powers", show_power_admin_panel, 26, 86.0))
	box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_admin_account_controls() -> void:
	if not bool(GameManager.settings.get("is_admin", false)):
		show_profile()
		return
	var box := _open_modal("admin_account_controls")
	box.add_child(_head("PLAYER ACCOUNT ACCESS", 40, ACCENT))
	var note := _label(22, Color.WHITE)
	note.text = "Enter a player's username to suspend or restore access. Kuldeep's owner account is protected."
	box.add_child(note)
	var username := LineEdit.new()
	username.placeholder_text = "Player username"
	username.accessibility_name = "Player username"
	username.custom_minimum_size = Vector2(0, 72)
	box.add_child(username)
	box.add_child(_button("Suspend Player", func():
		if username.text.strip_edges().is_empty():
			show_feedback("Enter a player username first.", false)
			return
		admin_account_status_requested.emit(username.text.strip_edges(), true)
	, 25, 82.0))
	box.add_child(_button("Restore Player Access", func():
		if username.text.strip_edges().is_empty():
			show_feedback("Enter a player username first.", false)
			return
		admin_account_status_requested.emit(username.text.strip_edges(), false)
	, 25, 82.0))
	box.add_child(_button("View All Player Accounts", func(): admin_account_list_requested.emit(), 25, 82.0))
	box.add_child(_button("Back to Admin Dashboard", show_admin_dashboard, 25, 82.0))
	call_deferred("_announce_screen_content")


func show_admin_account_list(result: Dictionary) -> void:
	if not bool(GameManager.settings.get("is_admin", false)):
		return
	var box := _open_modal("admin_account_list")
	box.add_child(_head("PLAYER ACCOUNTS", 40, ACCENT))
	if result.has("error"):
		var error_note := _label(22, Color.WHITE)
		error_note.text = "The account list could not be loaded. Check your connection and try again."
		box.add_child(error_note)
	else:
		var accounts: Array = result.get("accounts", [])
		var summary := _label(22, Color(0.82, 0.94, 0.9))
		summary.text = "Registered invited accounts: " + str(accounts.size())
		box.add_child(summary)
		for account in accounts:
			var entry := _label(21, Color.WHITE)
			entry.text = String(account.get("username", "Player")) + " — " + ("Suspended" if bool(account.get("disabled", false)) else "Active") + " — " + String(account.get("role", "player"))
			box.add_child(entry)
	box.add_child(_button("Back to Player Access", show_admin_account_controls, 25, 82.0))
	call_deferred("_announce_screen_content")


func show_admin_panel() -> void:
	var box := _open_modal("admin_panel")
	box.add_child(_head("ADD PLAYER ACCOUNT", 42, ACCENT))
	var intro := _label(22, Color.WHITE)
	intro.text = "Only authorised game account managers can create accounts for invited players. Public account creation is closed. Share the username and temporary password privately."
	box.add_child(intro)
	var username := LineEdit.new()
	username.placeholder_text = "Username"
	username.accessibility_name = "New member username"
	username.custom_minimum_size = Vector2(0, 72)
	box.add_child(username)
	var full_name := LineEdit.new()
	full_name.placeholder_text = "Full name (optional)"
	full_name.accessibility_name = "New member full name"
	full_name.custom_minimum_size = Vector2(0, 72)
	box.add_child(full_name)
	var password := LineEdit.new()
	password.placeholder_text = "Temporary password (at least 8 characters)"
	password.secret = true
	password.accessibility_name = "Temporary password"
	password.custom_minimum_size = Vector2(0, 72)
	box.add_child(password)
	var gender := OptionButton.new()
	gender.add_item("Male", 0)
	gender.add_item("Female", 1)
	gender.custom_minimum_size = Vector2(0, 72)
	gender.accessibility_name = "Member character type"
	box.add_child(gender)
	box.add_child(_button("Create Player Account", func():
		if username.text.strip_edges().length() < 3 or password.text.length() < 8:
			show_feedback("Enter a username with at least 3 characters and a password with at least 8 characters.", false)
			return
		admin_account_create_requested.emit(username.text.strip_edges(), password.text, "female" if gender.selected == 1 else "male", full_name.text.strip_edges())
	, 26, 84.0))
	box.add_child(_button("Back", func(): show_admin_dashboard() if bool(GameManager.settings.get("is_admin", false)) else show_profile(), 26, 84.0))
	call_deferred("_announce_screen_content")


func show_power_application_panel() -> void:
	var box := _open_modal("power_application")
	box.add_child(_head("REQUEST A SUPER POWER", 40, ACCENT))
	var note := _label(21, Color.WHITE)
	note.text = "Creating an account does not grant powers. Your profile must complete at least one finished team mission with another signed-in player. Kuldeep then reviews every request."
	box.add_child(note)
	var picker := OptionButton.new()
	picker.custom_minimum_size = Vector2(0, 72)
	picker.accessibility_name = "Choose a power to request"
	for power_id in GameManager.POWER_CATALOG:
		if power_id in ["aegis_link", "nexus_surge"]:
			continue
		var data: Dictionary = GameManager.POWER_CATALOG[power_id]
		picker.add_item(String(data.get("name", power_id)))
		picker.set_item_metadata(picker.item_count - 1, power_id)
	box.add_child(picker)
	box.add_child(_button("Submit Power Request", func():
		power_application_requested.emit(String(picker.get_item_metadata(picker.selected)))
	, 26, 84.0))
	box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_power_admin_panel() -> void:
	var box := _open_modal("power_admin")
	box.add_child(_head("SUPER POWER CONTROL", 40, ACCENT))
	var note := _label(20, Color.WHITE)
	note.text = "Only Kuldeep's administrator profile can assign or remove powers. Kavya can create invited player accounts but cannot change powers."
	box.add_child(note)
	var username := LineEdit.new()
	username.placeholder_text = "Player username"
	username.accessibility_name = "Player username for power assignment"
	username.custom_minimum_size = Vector2(0, 72)
	box.add_child(username)
	var picker := OptionButton.new()
	picker.custom_minimum_size = Vector2(0, 72)
	picker.accessibility_name = "Choose a super power"
	for power_id in GameManager.POWER_CATALOG:
		var data: Dictionary = GameManager.POWER_CATALOG[power_id]
		picker.add_item(String(data.get("name", power_id)))
		picker.set_item_metadata(picker.item_count - 1, power_id)
	box.add_child(picker)
	box.add_child(_button("Assign Power", func():
		if username.text.strip_edges().is_empty():
			show_feedback("Enter the player's username first.", false)
			return
		power_assignment_requested.emit(username.text.strip_edges(), String(picker.get_item_metadata(picker.selected)), true)
	, 26, 84.0))
	box.add_child(_button("Remove Power", func():
		if username.text.strip_edges().is_empty():
			show_feedback("Enter the player's username first.", false)
			return
		power_assignment_requested.emit(username.text.strip_edges(), String(picker.get_item_metadata(picker.selected)), false)
	, 26, 84.0))
	box.add_child(_button("Review Power Requests", func(): power_admin_list_requested.emit(), 26, 84.0))
	box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_power_admin_results(result: Dictionary) -> void:
	var box := _open_modal("power_admin_results")
	box.add_child(_head("POWER REQUESTS", 40, ACCENT))
	var profiles_by_id: Dictionary = {}
	for profile in result.get("profiles", []):
		if typeof(profile) == TYPE_DICTIONARY:
			profiles_by_id[String(profile.get("user_id", ""))] = String(profile.get("username", "Player"))
	var applications: Array = result.get("applications", [])
	if applications.is_empty():
		var empty_note := _label(21, Color.WHITE)
		empty_note.text = "There are no power requests yet."
		box.add_child(empty_note)
	for application in applications:
		if typeof(application) != TYPE_DICTIONARY:
			continue
		var app_id := String(application.get("id", ""))
		var user_id := String(application.get("user_id", ""))
		var username := String(profiles_by_id.get(user_id, "Player"))
		var power_id := String(application.get("power_id", ""))
		var power_data: Dictionary = GameManager.POWER_CATALOG.get(power_id, {})
		var app_note := _label(20, Color.WHITE)
		app_note.text = username + " — " + String(power_data.get("name", power_id)) + "\nStatus: " + String(application.get("status", "pending")) + "\n" + String(application.get("review_note", ""))
		box.add_child(app_note)
		if String(application.get("status", "")) == "eligible":
			box.add_child(_button("Approve " + username, func():
				power_review_requested.emit(app_id, username, power_id, "approve")
			, 23, 76.0))
		if String(application.get("status", "")) in ["eligible", "needs_team", "pending"]:
			box.add_child(_button("Decline " + username, func():
				power_review_requested.emit(app_id, username, power_id, "decline")
			, 23, 76.0))
	box.add_child(_button("Back to Power Control", show_power_admin_panel, 24, 80.0))
	call_deferred("_announce_screen_content")


func show_settings() -> void:
	var box := _open_modal("settings")
	box.add_child(_head("SETTINGS", 44, ACCENT))
	var intro := _label(24, Color(0.82, 0.94, 0.9))
	intro.text = "Choose a settings area. Each area has its own screen and a clear way back."
	box.add_child(intro)
	if String(GameManager.settings.get("account_mode", "guest")) != "online":
		box.add_child(_button("Login to an invited account", func(): login_requested.emit(), 27, 88.0))
	box.add_child(_button("Accessibility", show_accessibility_settings, 27, 88.0))
	box.add_child(_button("Gameplay Controls", show_gameplay_controls_settings, 27, 88.0))
	box.add_child(_button("Audio and Comfort", show_audio_settings, 27, 88.0))
	box.add_child(_button("Awards and Achievements", _open_awards, 26, 84.0))
	box.add_child(_button("Credits", _show_game_credits, 26, 84.0))
	box.add_child(_button("Contact Support", _show_contact, 26, 84.0))
	box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_accessibility_settings() -> void:
	var box := _open_modal("accessibility_settings")
	box.add_child(_head("ACCESSIBILITY", 42, ACCENT))
	var reader_on := _screen_reader_active()
	box.add_child(_button("Turn Game Screen Reader " + ("OFF" if reader_on else "ON"), func():
		GameManager.complete_accessibility_setup(true, not reader_on)
		show_accessibility_settings()
		if not reader_on:
			speak("Game Screen Reader is on. Accessibility settings.", true)
		else:
			DisplayServer.tts_stop()
	, 27, 88.0))
	var reader_note := _label(23, Color.WHITE)
	reader_note.text = "The game reader provides spoken control names and guidance. Android TalkBack remains separate and is never changed by the game."
	box.add_child(reader_note)
	_add_toggle(box, "Keep gameplay in portrait orientation", "gameplay_portrait_mode")
	var orientation_note := _label(20, Color(0.82, 0.9, 0.86))
	orientation_note.text = "Menus always use portrait. Gameplay uses landscape by default, but stays in portrait when the Game Screen Reader is on or when you enable this option."
	box.add_child(orientation_note)
	if bool(GameManager.settings.get("accessibility_enabled", false)):
		var text_label := _label(25, Color.WHITE)
		text_label.text = "Text size"
		box.add_child(text_label)
		var text_slider := HSlider.new()
		text_slider.min_value = 26.0
		text_slider.max_value = 60.0
		text_slider.step = 2.0
		text_slider.value = float(GameManager.settings["text_size"])
		text_slider.custom_minimum_size = Vector2(0, 56)
		text_slider.accessibility_name = "Text size"
		text_slider.value_changed.connect(func(value: float): GameManager.set_setting("text_size", int(value), false))
		text_slider.drag_ended.connect(func(_changed: bool): GameManager.save_game())
		box.add_child(text_slider)
	box.add_child(_button("Screen Reader Tutorial", _open_tutorial_from_menu, 25, 84.0))
	box.add_child(_button("Back to Settings", show_settings, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_gameplay_controls_settings() -> void:
	var box := _open_modal("gameplay_controls_settings")
	box.add_child(_head("GAMEPLAY CONTROLS", 42, ACCENT))
	var normal := _label(24, Color.WHITE)
	normal.text = "Normal Mode: hold and move the joystick on the left to travel. Tap an action button on the right once to use it."
	box.add_child(normal)
	var reader := _label(24, Color.WHITE)
	reader.text = "Game Screen Reader Mode uses the same single joystick as normal mode. Hold one finger on the joystick and slide from the centre toward the direction you want to travel. Slide that same finger to steer without lifting it; release to stop. There are no separate directional movement buttons. On the right, tap an action once to hear its name, then double tap it to activate it."
	box.add_child(reader)
	var navigation := _label(23, Color(0.82, 0.94, 0.9))
	navigation.text = "Menus: swipe up or down to move through controls, then double tap the selected control. During a mission decision, swipe up or down to browse choices and double tap to confirm."
	box.add_child(navigation)
	box.add_child(_button("Open Full Gameplay Tutorial", _open_gameplay_tutorial_from_menu, 25, 84.0))
	box.add_child(_button("Back to Settings", show_settings, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_audio_settings() -> void:
	var box := _open_modal("audio_settings")
	box.add_child(_head("AUDIO AND COMFORT", 42, ACCENT))
	_add_toggle(box, "Reduce movement and visual effects", "reduce_motion")
	_add_toggle(box, "Optional 3D mission scenes", "view_3d")
	_add_toggle(box, "Gentle rest reminders", "rest_cues")
	_add_toggle(box, "Sound and background music", "sound")
	_add_toggle(box, "Vibration feedback", "vibration")
	_add_toggle(box, "Action button vibration", "action_vibration")
	_add_toggle(box, "Warning vibration", "warning_vibration")
	_add_toggle(box, "Mission spoken audio", "live_narration_enabled")
	var volume_label := _label(25, Color.WHITE)
	volume_label.text = "Sound volume"
	box.add_child(volume_label)
	var volume_slider := HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.05
	volume_slider.value = float(GameManager.settings["volume"])
	volume_slider.custom_minimum_size = Vector2(0, 56)
	volume_slider.accessibility_name = "Sound volume"
	volume_slider.value_changed.connect(func(value: float): GameManager.set_setting("volume", value, false))
	volume_slider.drag_ended.connect(func(_changed: bool): GameManager.save_game())
	box.add_child(volume_slider)
	var comfort_note := _label(22, Color(0.8, 0.95, 1.0))
	comfort_note.text = "Take regular breaks and stop playing if your eyes or body feel uncomfortable. These options can reduce visual activity but cannot guarantee that screen use will never cause discomfort."
	box.add_child(comfort_note)
	box.add_child(_button("Back to Settings", show_settings, 26, 84.0))
	call_deferred("_announce_screen_content")


func show_field_inventory() -> void:
	var box := _open_modal("field_inventory")
	box.add_child(_head("MY STORAGE", 40, ACCENT))
	var intro := _label(22, Color(0.82, 0.94, 0.9))
	intro.text = "Your personal field storage. Supplies stay here until you use them. Medical, food and water items help you recover during difficult runs; a Repair Kit restores a damaged vehicle at the city workshop."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(intro)
	var inventory: Dictionary = GameManager.get_shop_inventory()
	var catalog: Dictionary = NightriftEconomy.SHOP_CATALOG
	var found := false
	for item_id in catalog.keys():
		var item: Dictionary = catalog[item_id]
		var quantity := maxi(0, int(inventory.get(String(item_id), 0)))
		if quantity <= 0:
			continue
		var selected_item_id := String(item_id)
		found = true
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		var item_label := _label(24, Color.WHITE)
		item_label.text = String(item.get("name", String(item_id))) + " — " + str(quantity)
		item_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(item_label)
		var description := _label(19, Color(0.78, 0.88, 0.82))
		description.text = String(item.get("category", "FIELD EQUIPMENT")).to_upper() + " — " + String(item.get("description", "Field supply"))
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(description)
		row.add_child(_button("USE " + String(item.get("name", String(item_id))), func(): inventory_item_use_requested.emit(selected_item_id), 21, 68.0))
		box.add_child(row)
		box.add_child(HSeparator.new())
	if not found:
		var empty := _label(25, Color.WHITE)
		empty.text = "Your supply storage is empty. Gather basic resources during jungle runs, or earn NIGHTRIFT Credits and visit a physical city shop. Your owned rescue tools appear in FIELD LOADOUT."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(empty)
	box.add_child(_button("OPEN FIELD LOADOUT", func(): weapon_loadout_requested.emit(), 22, 72.0))
	box.add_child(_button("FIND NEARBY CITY SHOPS", func(): nearby_shops_requested.emit(), 22, 72.0))
	box.add_child(_button("BACK TO GAME", close_modal, 24, 76.0))
	call_deferred("_announce_screen_content")


func show_nearby_shops(shops: Array[Dictionary]) -> void:
	var box := _open_modal("nearby_shops")
	box.add_child(_head("NEARBY CITY SHOPS", 40, ACCENT))
	var intro := _label(20, Color(0.82, 0.9, 0.94))
	intro.text = "The closest supported physical shops in the currently loaded city area. Follow the spoken direction and distance, enter the building, then approach its checkout counter to buy supplies or rescue tools."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(intro)
	if shops.is_empty():
		var empty := _label(23, Color.WHITE)
		empty.text = "No supported city shop is nearby. Travel into the city district and try again."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(empty)
	else:
		for shop in shops:
			var card := PanelContainer.new()
			card.add_theme_stylebox_override("panel", _box(Color(0.035, 0.055, 0.075), Color(0.22, 0.48, 0.58), 2, 12, 12))
			var content := VBoxContainer.new()
			content.add_theme_constant_override("separation", 5)
			card.add_child(content)
			var name_label := _label(24, Color.WHITE)
			name_label.text = String(shop.get("name", "City shop"))
			content.add_child(name_label)
			var direction_label := _label(20, Color(0.55, 0.9, 0.96))
			direction_label.text = String(shop.get("direction", "Nearby")) + " · " + str(int(shop.get("distance", 0))) + " metres away"
			content.add_child(direction_label)
			var type_label := _label(18, Color(0.78, 0.86, 0.9))
			type_label.text = String(shop.get("building_type", "shop")).replace("_", " ").capitalize()
			content.add_child(type_label)
			box.add_child(card)
	box.add_child(_button("BACK TO MY STORAGE", show_field_inventory, 21, 68.0))
	box.add_child(_button("RETURN TO GAME", close_modal, 21, 68.0))
	call_deferred("_announce_screen_content")


func show_field_loadout(loadout: Dictionary) -> void:
	var box := _open_modal("field_loadout")
	box.add_child(_head("FIELD LOADOUT", 40, ACCENT))
	var intro := _label(20, Color(0.82, 0.9, 0.94))
	intro.text = "Your personal rescue-tool locker. Every tool uses non-lethal restraint and is available only for authorised hostile encounters. Tools never target civilians or wildlife."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(intro)
	var status := _label(24, Color(1.0, 0.86, 0.1))
	status.text = "SELECTED: " + String(loadout.get("selected", "None")) + "    CHARGES: " + str(int(loadout.get("ammo", 0)))
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(status)
	var items_value: Variant = loadout.get("items", [])
	var items: Array = items_value if typeof(items_value) == TYPE_ARRAY else []
	if items.is_empty():
		var empty := _label(24, Color.WHITE)
		empty.text = "No rescue tools owned yet. Visit a Ranger Lodge, Police Station, Fire Station or supported city equipment shop to purchase a tool, or collect a ranger equipment case during an operation."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(empty)
	else:
		for item_value in items:
			if typeof(item_value) != TYPE_DICTIONARY:
				continue
			var item: Dictionary = item_value
			var item_name := String(item.get("name", "Rescue tool"))
			var selected := bool(item.get("selected", false))
			var card := PanelContainer.new()
			card.add_theme_stylebox_override("panel", _box(Color(0.035, 0.055, 0.075), Color(0.22, 0.48, 0.58) if selected else Color(0.22, 0.32, 0.4), 2, 12, 12))
			var content := VBoxContainer.new()
			content.add_theme_constant_override("separation", 6)
			card.add_child(content)
			var heading := _label(24, Color.WHITE)
			heading.text = item_name + ("  •  EQUIPPED" if selected else "")
			content.add_child(heading)
			var detail := _label(18, Color(0.76, 0.84, 0.9))
			var safe_range := int(round(float(item.get("range", 0.0))))
			detail.text = String(item.get("description", "Non-lethal rescue tool.")) + (" Safe operating range: " + str(safe_range) + " metres." if safe_range > 0 else "")
			detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			content.add_child(detail)
			var equip := _button("EQUIPPED" if selected else "EQUIP " + item_name, func(): weapon_select_requested.emit(item_name), 20, 64.0)
			equip.disabled = selected
			equip.accessibility_name = "Currently equipped: " + item_name if selected else "Equip " + item_name
			content.add_child(equip)
			box.add_child(card)
	box.add_child(_button("BACK TO MY STORAGE", show_field_inventory, 21, 68.0))
	box.add_child(_button("RETURN TO GAME", close_modal, 21, 68.0))
	call_deferred("_announce_screen_content")


func show_field_supply_shop(store_stock: Array[Dictionary] = [], at_checkout: bool = false) -> void:
	var box := _open_modal("field_supply_shop")
	box.add_child(_head("TACTICAL SUPPLY STORE", 40, ACCENT))
	var balance_panel := PanelContainer.new()
	balance_panel.add_theme_stylebox_override("panel", _box(Color(0.025, 0.07, 0.09), Color(0.25, 0.75, 0.86), 3, 14, 14))
	var balance_row := HBoxContainer.new()
	balance_row.add_theme_constant_override("separation", 12)
	balance_panel.add_child(balance_row)
	var balance_title := _label(22, Color(0.78, 0.9, 0.94))
	balance_title.text = "YOUR CREDITS"
	balance_row.add_child(balance_title)
	var balance := _label(28, Color(1.0, 0.86, 0.1))
	balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	balance.text = str(GameManager.wallet_cash) + " NIGHTRIFT"
	balance_row.add_child(balance)
	box.add_child(balance_panel)
	var intro := _label(19, Color(0.82, 0.9, 0.94))
	intro.text = "56 ACTIVE ITEMS • MEDICAL • WATER • FOOD • VEHICLE REPAIR • RESCUE TOOLS • CHARGES\nThis checkout is inside a city shop. Buy 1 or Buy 5 using earned NIGHTRIFT Credits. Unique rescue tools are purchased one at a time, then equipped from MY STORAGE. Every item uses a working supply, repair or loadout action."
	box.add_child(intro)
	var inventory: Dictionary = GameManager.get_shop_inventory()
	var loadout := GameManager.get_rescue_tool_loadout()
	var owned_tools: Array = loadout.get("owned", [])
	var available_items: Array[Dictionary] = store_stock
	if available_items.is_empty():
		var empty_stock := _label(22, Color(0.82, 0.9, 0.94))
		empty_stock.text = "THIS STORE IS OUT OF STOCK. Visit another city shop to find the supplies you need." if at_checkout else "Purchases are available only at a physical city shop checkout counter. Use MY STORAGE to review and use the supplies you already own."
		empty_stock.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(empty_stock)
	for item in available_items:
		var item_id := String(item.get("id", ""))
		var selected_item_id := item_id
		var item_name := String(item.get("name", item_id))
		var price := maxi(0, int(item.get("price", 0)))
		var quantity := maxi(0, int(inventory.get(item_id, 0)))
		var store_quantity := maxi(0, int(item.get("quantity", 0)))
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _box(Color(0.035, 0.055, 0.075), Color(0.22, 0.38, 0.48), 2, 12, 12))
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 7)
		card.add_child(content)
		var heading_row := HBoxContainer.new()
		heading_row.add_theme_constant_override("separation", 8)
		content.add_child(heading_row)
		var heading := _label(24, Color.WHITE)
		heading.text = item_name
		heading_row.add_child(heading)
		var owned := _label(19, Color(0.55, 0.9, 0.72))
		owned.text = "IN STORAGE: " + str(quantity)
		owned.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		heading_row.add_child(owned)
		var category_label := _label(16, Color(0.55, 0.82, 0.9))
		category_label.text = String(item.get("category", "FIELD EQUIPMENT")).to_upper()
		content.add_child(category_label)
		var description := _label(18, Color(0.76, 0.84, 0.9))
		description.text = String(item.get("description", "Field supply"))
		content.add_child(description)
		var stock_label := _label(19, Color(0.55, 0.85, 0.95))
		var is_unique_tool := bool(item.get("unique", false))
		var tool_owned_or_stored := is_unique_tool and (owned_tools.has(item_id) or quantity > 0)
		if tool_owned_or_stored:
			stock_label.text = "ALREADY OWNED OR IN MY STORAGE"
		else:
			stock_label.text = "AVAILABLE IN THIS STORE: " + str(store_quantity)
		content.add_child(stock_label)
		var price_label := _label(21, Color(1.0, 0.86, 0.1))
		price_label.text = "PRICE  " + str(price) + " NIGHTRIFT CREDITS"
		content.add_child(price_label)
		var purchase_row := HBoxContainer.new()
		purchase_row.add_theme_constant_override("separation", 8)
		content.add_child(purchase_row)
		var buy_one := _button("BUY 1", func(): shop_purchase_requested.emit(selected_item_id, 1), 19, 62.0)
		buy_one.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buy_one.disabled = (store_quantity < 1) or tool_owned_or_stored
		buy_one.accessibility_description = "Buy one " + item_name + " for " + str(price) + " NIGHTRIFT Credits."
		purchase_row.add_child(buy_one)
		var buy_five := _button("BUY 5", func(): shop_purchase_requested.emit(selected_item_id, 5), 19, 62.0)
		buy_five.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buy_five.disabled = bool(item.get("unique", false)) or tool_owned_or_stored or price * 5 > GameManager.wallet_cash or quantity + 5 > NightriftEconomy.SHOP_MAX_STACK_PER_ITEM or store_quantity < 5
		buy_five.accessibility_description = "Buy five " + item_name + " for " + str(price * 5) + " NIGHTRIFT Credits."
		purchase_row.add_child(buy_five)
		box.add_child(card)
	var note := _label(17, Color(0.68, 0.78, 0.84))
	note.text = "WHY BUY? First Aid Kits, Water Bottles and Food Packs support survival; Repair Kits restore damaged vehicles at the city workshop. Non-lethal rescue tools add different restraint options for authorised hostile encounters. Earn NIGHTRIFT Credits through completed operations and city building missions. Buying is optional: basic food and water can still be gathered in the wild."
	box.add_child(note)
	box.add_child(_button("BACK TO MY STORAGE", show_field_inventory, 21, 68.0))
	box.add_child(_button("RETURN TO GAME", close_modal, 21, 68.0))
	call_deferred("_announce_screen_content")

func _show_information_page(page: String, heading: String, content: String) -> void:
	var box := _open_modal(page)
	box.add_child(_head(heading, 42, ACCENT))
	var body := _label(27, Color.WHITE)
	body.text = content
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(body)
	if page == "contact":
		box.add_child(_button("Email support", func(): OS.shell_open("mailto:kuldeepky538@gmail.com?subject=Jungle%20Survival%20Support"), 26, 84.0))
		box.add_child(_button("Open GitHub support page", func(): OS.shell_open("https://github.com/Kuldeep532/upgraded-rotary-phone/issues"), 26, 84.0))
		box.add_child(_button("Back to Settings", show_settings, 26, 84.0))
	else:
		box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func _show_social_media() -> void:
	_show_about()




func _open_awards() -> void:
	var box := _open_modal("awards")
	box.add_child(_head("AWARDS AND ACHIEVEMENTS", 42, ACCENT))
	var intro := _label(25, Color(0.8, 0.95, 1.0))
	intro.text = "Earn these awards by completing journeys and making thoughtful choices."
	box.add_child(intro)
	var names := {
		"first_journey": "First Guardian — complete your first journey",
		"three_star": "Careful Guardian — earn three stars",
		"halfway_guardian": "Forest Friend — complete three journeys",
		"all_journeys": "Guardian of the Forest — complete every journey"
	}
	var unlocked_count := 0
	for key in names:
		var unlocked := bool(GameManager.achievements.get(key, false))
		if unlocked:
			unlocked_count += 1
		var item := _label(26, GOOD if unlocked else Color(0.72, 0.76, 0.78))
		item.text = ("Unlocked: " if unlocked else "Locked: ") + String(names[key])
		box.add_child(item)
	var progress := _label(24, Color.WHITE)
	progress.text = "Awards unlocked: %d of %d" % [unlocked_count, names.size()]
	box.add_child(progress)
	box.add_child(_button("Back to Settings", show_settings, 26, 84.0))
	call_deferred("_announce_screen_content")



func _show_game_credits() -> void:
	var box := _open_modal("credits")
	box.add_child(_head("GAME CREDITS", 42, ACCENT))

	var developer := _label(30, GOOD)
	developer.text = "App Developer\nKuldeep Kumar Yadav"
	box.add_child(developer)

	box.add_child(HSeparator.new())
	box.add_child(_head("ART AND 3D ASSETS", 30, ACCENT))
	var tree_credit := _label(25, Color.WHITE)
	tree_credit.text = "This work is based on \"Gravel Rally tree pack (27 trees, 3 seasons)\" by deni_spa (Deni S.). Used under the Creative Commons Attribution 4.0 International licence (CC BY 4.0)."
	tree_credit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(tree_credit)
	box.add_child(_button("Open tree pack source and licence", func():
		OS.shell_open("https://sketchfab.com/3d-models/gravel-rally-tree-pack-27-trees-3-seasons-65da19fc1a4449a988f8dbaf2513ae59")
	, 24, 84.0))
	box.add_child(_button("Open creator profile: deni_spa", func():
		OS.shell_open("https://sketchfab.com/deni_spa")
	, 24, 76.0))
	box.add_child(_button("Open CC BY 4.0 licence", func():
		OS.shell_open("https://creativecommons.org/licenses/by/4.0/")
	, 24, 76.0))

	var old_tree_credit := _label(25, Color.WHITE)
	old_tree_credit.text = "Big Old Tree model by iGauravRajput. Sketchfab lists this model under Creative Commons Attribution (CC BY). Credit the creator and link to the original model."
	old_tree_credit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(old_tree_credit)
	box.add_child(_button("Open Big Old Tree source and licence", func():
		OS.shell_open("https://sketchfab.com/3d-models/low-poly-big-old-tree-3d-model-free-0fa336169ce544cd9125cb8103cc228c")
	, 24, 84.0))
	box.add_child(_button("Open creator profile: iGauravRajput", func():
		OS.shell_open("https://sketchfab.com/iGauravRajput")
	, 24, 76.0))
	box.add_child(_button("Open Creative Commons Attribution licence", func():
		OS.shell_open("https://creativecommons.org/licenses/by/4.0/")
	, 24, 76.0))

	var terrain_credit := _label(25, Color.WHITE)
	terrain_credit.text = "This work is based on \"Low Poly Terrain Pack | 750+ Modular Assets\" by Mister Cheese. Used under the Creative Commons Attribution 4.0 International licence (CC BY 4.0)."
	terrain_credit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(terrain_credit)
	box.add_child(_button("Open 750+ Terrain Pack source and licence", func():
		OS.shell_open("https://sketchfab.com/3d-models/low-poly-terrain-pack-750-modular-assets-5628e41aaedf4355bec30fb2f13d8354")
	, 24, 84.0))
	box.add_child(_button("Open creator profile: Mister Cheese", func():
		OS.shell_open("https://sketchfab.com/Mister-Cheese")
	, 24, 76.0))
	box.add_child(_button("Open CC BY 4.0 licence", func():
		OS.shell_open("https://creativecommons.org/licenses/by/4.0/")
	, 24, 76.0))

	var bark_credit := _label(24, Color(0.8, 0.95, 1.0))
	bark_credit.text = "Bark texture scans: Poly Haven — CC0."
	box.add_child(bark_credit)
	box.add_child(_button("Open Poly Haven", func():
		OS.shell_open("https://polyhaven.com/")
	, 24, 76.0))

	box.add_child(HSeparator.new())
	var note := _label(22, Color(0.8, 0.95, 1.0))
	note.text = "Third-party artwork and environment resources are acknowledged here with their creators and licence details."
	box.add_child(note)
	box.add_child(_button("Back to Settings", show_settings, 26, 84.0))
	call_deferred("_announce_screen_content")


func _show_privacy_policy() -> void:
	_show_information_page("privacy", "PRIVACY POLICY",
		"Last updated: 30 December 2026\n\nNIGHTRIFT is designed for offline-first play. You can explore and play solo without creating an online account. Local information such as player settings, accessibility and audio preferences, offline progress, achievements, discovered regions and healthy-play reminders is stored in the app's private storage on your device. It is not automatically uploaded during ordinary offline solo play. Clearing app storage or uninstalling the game may permanently remove it.\n\nPublic self-registration is disabled. If you use an invited online account, the game may process your username, account identifier, selected character, account status and access permissions. A name or recovery email is processed only if you choose to add it to your private profile. Online team features process team membership, invitations, readiness and shared mission-completion records. Power applications, reviews and approved assignments are linked to the relevant account. Passwords are handled by Supabase Authentication.\n\nOnline account, database and real-time team features use Supabase. The connected project is hosted in the Asia-Pacific region. Supabase processes information needed to provide authentication, database and real-time services under its own service terms and privacy practices. External websites and social services opened from the game are operated independently and follow their own privacy policies.\n\nMicrophone access is optional and is requested only when you choose push-to-talk during an online team mission. While you hold the control, live audio packets are sent to the private team room through Supabase Realtime so current team members can hear you. The game does not intentionally record or store voice messages. Other team members may independently record what they hear. Releasing the control stops transmission; leaving the team closes the voice session. Solo play does not need microphone permission.\n\nLocation access is optional. If you request your current location, the game can display the device-provided location on that device. The game does not add those coordinates to your online player profile or send them to your team. You can deny location permission and continue playing.\n\nNIGHTRIFT does not require your phone number, home address, contact list, personal photographs or off-game contact details for ordinary play. The fictional in-game wedding does not require legal identity documents or real-world marriage information.\n\nLocal information remains in app storage until you clear it or uninstall the game, subject to Android device and backup behaviour. Online account and game records are retained as needed to provide online features, maintain account security and meet applicable legal requirements. To ask about, correct or request deletion of an online game account and associated profile or team information, contact kuldeepky538@gmail.com. Some limited records may need to be retained for security, dispute handling or legal reasons. Deleting the app does not automatically delete an online account.\n\nKeep your password private. No internet service or device can be guaranteed completely secure. Public registration, public matchmaking and open public text chat are not available. Parents or guardians should supervise a child's use of invited online accounts and voice chat where appropriate.\n\nFor privacy questions or data requests, contact kuldeepky538@gmail.com. This policy may be updated when features or data practices change.")

func _show_terms() -> void:
	_show_information_page("terms", "TERMS AND CONDITIONS",
		"Last updated: 27 December 2026\n\nNIGHTRIFT is a fictional adventure game for entertainment, exploration and general learning. Its characters, missions, wildlife encounters and action scenes are fictional. The game is not professional training, and its guidance is not a substitute for emergency services, medical advice, wildlife experts or instructions from local authorities. Never copy a risky action from a game scene. In a real emergency, move to safety and contact the appropriate trained responders.\n\nGuest Mode provides endless solo missions and local progress. Online teams and account-linked powers require an invited account and any required approval or entitlement. Public registration is disabled. Keep your password private and do not use another player's account without permission. Access to advanced features may be suspended if account security or fair play is compromised.\n\nCombat is designed as stylised defensive action to protect people, companions and the environment. Do not use the game to encourage real-world violence, harassment, threats or harm to peaceful wildlife. Treat other players respectfully. Do not share passwords, private addresses or sensitive information in team chat.\n\nPush-to-talk voice chat is optional. You control when your microphone transmits, but other team members can hear and may independently record live audio. Do not transmit private or sensitive information. You are responsible for having permission to use the microphone and for following applicable laws.\n\nDo not attempt to break into accounts, bypass access controls, exploit online services, disrupt other players or misuse the game. Online access may be limited when needed to protect players, accounts or the service.\n\nYour local progress and settings are stored on your device. Online account, team and power information is processed by the game's service providers when you use those features. Clearing app storage or uninstalling the game may remove local progress. External links are provided for convenience; their content and availability are controlled by their owners.\n\nThe game is provided as available. Features may change, be unavailable on some devices or require an internet connection. You are responsible for using the game in a way that is appropriate for your age, health and surroundings. Do not play while driving, crossing roads or doing anything that requires your full attention. Take breaks and stop if you feel discomfort.\n\nThese terms apply subject to applicable law. For questions, contact kuldeepky538@gmail.com.")


func _show_about() -> void:
	var box := _open_modal("about")
	box.add_child(_head("ABOUT US", 42, ACCENT))
	var intro := _label(26, Color.WHITE)
	intro.text = "NIGHTRIFT is an endless action-adventure built around standalone story-driven operations. Every operation has its own briefing, squad roles, objectives and extraction. Take on combat, rescue, survival and exploration missions. There is no fixed campaign or final chapter. Your strength is for surviving and protecting others, not eliminating every other player."
	box.add_child(intro)
	var features := _label(24, Color(0.82, 0.94, 0.9))
	features.text = "Explore forests, cities, mountains and islands. Sprint, climb, swim, use vehicles, fly, teleport and complete action-led rescue objectives. Play solo or join invited friends in shared missions. Use spoken guidance, clear controls, adjustable text and reduced-motion options."
	box.add_child(features)
	var creator := _label(25, GOOD)
	creator.text = "App Developer\nKuldeep Kumar Yadav"
	box.add_child(creator)
	box.add_child(HSeparator.new())
	box.add_child(_head("CONNECT", 30, ACCENT))
	var links := [
		["Instagram", "https://www.instagram.com/_kuldeep_kumar_yadav?gwpx=bG83bDFlazllYXZn"],
		["LinkedIn", "https://www.linkedin.com/in/kuldeep-kumar-yadav-36042421b?utm_source=share_via&utm_content=profile&utm_medium=member_android"],
		["Discord Community", "https://discord.gg/8yNMps5g"],
		["Reddit", "https://www.reddit.com/u/kuldeep839/s/GotxpSJeCa"],
		["Facebook", "https://www.facebook.com/share/1GD7x52DNn/"]
	]
	for item in links:
		var link_title: String = String(item[0])
		var link_url: String = String(item[1])
		box.add_child(_button("Open " + link_title, _open_social_link.bind(link_url), 25, 78.0))
	box.add_child(_button("Contact Support", _show_contact, 25, 80.0))
	box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
	call_deferred("_announce_screen_content")


func _open_social_link(url: String) -> void:
	OS.shell_open(url)


func _show_contact() -> void:
	_show_information_page("contact", "CONTACT US",
		"Need help, want to report a problem or share a suggestion? Contact the game support address or open the project's support page. Please do not include passwords or private personal information in a support message.")

func show_accessibility_setup() -> void:
	var box := _open_modal("welcome")
	box.add_child(_head("WELCOME TO NIGHTRIFT", 42, ACCENT))
	var intro := _label(28, Color.WHITE)
	intro.text = "Welcome. Choose Keep Screen Reader ON for spoken controls and guided movement. Android TalkBack remains independent and is never switched off by the game. You can change this setting later in Profile."
	box.add_child(intro)
	var keep_reader := _button("Keep Screen Reader ON", _enable_screen_reader_from_welcome, 28, 104.0)
	keep_reader.accessibility_name = "Keep Screen Reader On"
	keep_reader.accessibility_description = "Enable spoken game controls and movement guidance. Android TalkBack remains independent."
	box.add_child(keep_reader)
	var disable_reader := _button("Disable Screen Reader", _continue_in_normal_mode, 28, 104.0)
	disable_reader.accessibility_name = "Disable Screen Reader"
	disable_reader.accessibility_description = "Turn off the game's built-in spoken screen reader. Android TalkBack will not be changed."
	box.add_child(disable_reader)
	box.add_child(_button("Enter Name", _enter_name_from_welcome, 30, 104.0))
	# Focus the spoken-guidance choice first; players can still select normal mode.
	call_deferred("_focus_setup_reader_choice", keep_reader)
	call_deferred("_announce_welcome_screen")


func _focus_setup_reader_choice(control: Control) -> void:
	if control != null and control.is_visible_in_tree():
		control.grab_focus()


func _announce_welcome_screen() -> void:
	_speak_system_voice("Welcome to NIGHTRIFT. The game's built-in screen reader can be enabled for spoken controls. Choose Keep Screen Reader On for spoken gameplay guidance, Disable Screen Reader for normal touch controls, or Enter Name to continue setup.", 0.82)


func _continue_in_normal_mode() -> void:
	GameManager.complete_accessibility_setup(false, false)
	close_modal()
	if not GameManager.has_selected_avatar():
		show_avatar_setup(true)
	else:
		show_menu(false)


func _enable_screen_reader_from_welcome() -> void:
	GameManager.complete_accessibility_setup(true, true)
	close_modal()
	if not GameManager.has_selected_avatar():
		show_avatar_setup(true)
	else:
		show_menu(false)
	call_deferred("_announce_screen_content")


func _enter_name_from_welcome() -> void:
	GameManager.set_setting("setup_completed", true)
	close_modal()
	show_avatar_setup(true)


func _finish_accessibility_setup(accessibility_on: bool, voice_on: bool) -> void:
	GameManager.complete_accessibility_setup(accessibility_on, voice_on)
	close_modal()
	if not GameManager.has_selected_avatar():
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
	body.text = "Explore the full-screen 3D world. In normal mode, hold and move the joystick on the left to travel, then tap an action on the right once. In Game Screen Reader Mode, the left side keeps the same single joystick used in normal mode. Hold one finger on the joystick and slide from the centre toward the direction you want to travel. Slide that same finger to steer without lifting it; release to stop. There are no separate directional movement buttons. On the right side, tap an action once to hear its name, then double tap that same action to activate it. Mission choices also use double tap. Walk toward the glowing gold mission marker; choices open automatically when you arrive. Movement and action controls stay in separate areas to prevent accidental actions. Android TalkBack remains available independently. For reliable gameplay gestures, use either Android TalkBack or the built-in Game Screen Reader at a time. Four-finger left turns the built-in reader off, right opens exit confirmation, down opens Quick Actions, and up reads the Mission Guide. The Android hardware Back button opens the game's back confirmation."
	box.add_child(body)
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


func _resume_saved_journey() -> void:
	# Legacy story checkpoints are not resumed as fixed chapters.
	close_modal()
	story_chosen.emit(-3)


func _open_gameplay_tutorial_from_menu() -> void:
	show_gameplay_tutorial(-1)

func show_avatar_setup(_first_time: bool = false) -> void:
	show_name_setup()


func _select_setup_avatar(value: String, status: Label) -> void:
	var avatar_id := GameManager.normalize_avatar_id(value)
	if avatar_id.is_empty():
		announce_action("Please choose one of the available characters.")
		return
	GameManager.set_setting("avatar", avatar_id, false)
	var data := GameManager.get_avatar_data(avatar_id)
	if status != null:
		status.text = "Selected: " + String(data.get("name", "Character")) + " — " + String(data.get("role", ""))
	_refresh_avatar_preview(avatar_id)
	announce_action(status.text if status != null else "Character selected.")


func _build_avatar_preview(parent: VBoxContainer, avatar_id: String) -> void:
	_avatar_preview_heading = _label(22, Color(0.8, 0.95, 1.0))
	var data := GameManager.get_avatar_data(avatar_id)
	_avatar_preview_heading.text = "3D character preview: " + String(data.get("name", "Arjun"))
	parent.add_child(_avatar_preview_heading)
	var preview_container := SubViewportContainer.new()
	preview_container.name = "AvatarPreviewContainer"
	preview_container.stretch = true
	preview_container.custom_minimum_size = Vector2(0, 280)
	preview_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(preview_container)
	_avatar_preview_viewport = SubViewport.new()
	_avatar_preview_viewport.name = "AvatarPreviewViewport"
	_avatar_preview_viewport.size = Vector2i(720, 420)
	_avatar_preview_viewport.own_world_3d = true
	_avatar_preview_viewport.transparent_bg = false
	_avatar_preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	preview_container.add_child(_avatar_preview_viewport)
	var environment := WorldEnvironment.new()
	var world_environment := Environment.new()
	world_environment.background_mode = Environment.BG_COLOR
	world_environment.background_color = Color(0.025, 0.07, 0.06)
	world_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world_environment.ambient_light_color = Color(0.78, 0.84, 0.9)
	world_environment.ambient_light_energy = 0.85
	environment.environment = world_environment
	_avatar_preview_viewport.add_child(environment)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-32.0, -28.0, 0.0)
	key_light.light_energy = 1.25
	_avatar_preview_viewport.add_child(key_light)
	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(2.0, 2.4, 2.2)
	fill_light.light_energy = 0.55
	fill_light.omni_range = 8.0
	_avatar_preview_viewport.add_child(fill_light)
	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 1.35, 4.7)
	camera.fov = 34.0
	camera.current = true
	camera.look_at(Vector3(0.0, 1.05, 0.0), Vector3.UP)
	_avatar_preview_viewport.add_child(camera)
	_refresh_avatar_preview(avatar_id)


func _refresh_avatar_preview(avatar_id: String) -> void:
	if _avatar_preview_viewport == null or not is_instance_valid(_avatar_preview_viewport):
		return
	var preview_data := GameManager.get_avatar_data(avatar_id)
	if is_instance_valid(_avatar_preview_heading):
		_avatar_preview_heading.text = "3D character preview: " + String(preview_data.get("name", "Character"))
	if is_instance_valid(_avatar_preview):
		_avatar_preview.queue_free()
	_avatar_preview = ProceduralRanger.new()
	_avatar_preview.name = "SelectedAvatarPreview"
	_avatar_preview_viewport.add_child(_avatar_preview)
	_avatar_preview.build(avatar_id)
	_avatar_preview.position = Vector3(0.0, 0.0, 0.0)
	_avatar_preview.rotation.y = 0.12


func _continue_to_name_setup() -> void:
	if not GameManager.has_selected_avatar():
		announce_action("Please select a character first.")
		return
	show_name_setup()


func show_name_setup() -> void:
	var box := _open_modal("profile_name")
	box.add_child(_head("YOUR PLAYER NAME", 44, ACCENT))
	var intro := _label(26, Color.WHITE)
	intro.text = "Choose the player name that will appear in mission briefings and story dialogue."
	box.add_child(intro)
	var name_input := LineEdit.new()
	name_input.placeholder_text = "Enter your name"
	name_input.accessibility_name = "Your player name"
	name_input.accessibility_description = "Enter the name you want your selected character to use."
	name_input.text = String(GameManager.settings.get("player_name", ""))
	name_input.custom_minimum_size = Vector2(0, 76)
	name_input.add_theme_font_size_override("font_size", 28)
	name_input.focus_mode = Control.FOCUS_ALL
	box.add_child(name_input)
	if bool(GameManager.settings.get("setup_completed", false)):
		box.add_child(_button("Back to menu", func(): show_menu(false), 26, 88.0))
	box.add_child(_button("Save profile and continue", _continue_profile_setup.bind(name_input), 30, 100.0))
	call_deferred("_announce_screen_content")


func _continue_profile_setup(name_input: LineEdit) -> void:
	GameManager.set_setting("player_name", name_input.text.strip_edges(), false)
	GameManager.set_setting("setup_completed", true, false)
	GameManager.save_game()
	var selected_avatar := String(GameManager.settings.get("avatar", "arjun"))
	close_modal()
	avatar_selected.emit(selected_avatar)
	show_menu(false)


func _choose_avatar(value: String, name_input: LineEdit = null, screen_reader_option: CheckBox = null) -> void:
	var avatar_id := GameManager.normalize_avatar_id(value)
	if avatar_id.is_empty():
		avatar_id = "arjun"
	GameManager.set_setting("avatar", avatar_id, false)
	if name_input != null:
		GameManager.set_setting("player_name", name_input.text.strip_edges(), false)
	if screen_reader_option != null:
		GameManager.complete_accessibility_setup(screen_reader_option.button_pressed, screen_reader_option.button_pressed)
	GameManager.save_game()
	close_modal()
	avatar_selected.emit(avatar_id)
	show_menu(_in_story)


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


func show_failure(result: Dictionary) -> void:
	_in_story = false
	var box := _open_modal("decision_failure")
	var setback := String(result.get("failure_kind", "critical")) == "setback"
	var heading := "DEFEAT — OPERATION ENDED" if not setback else "MISSION SETBACK — RECOVER AND RETRY"
	box.add_child(_head(heading, 44, ACCENT))
	box.add_child(_head(String(result.get("title", "Forest journey")), 32, GOOD))
	var decision := _label(27, Color.WHITE)
	decision.text = "Your decision: " + String(result.get("decision", ""))
	box.add_child(decision)
	var consequence := _label(27, Color.WHITE)
	consequence.text = String(result.get("consequence", "The team returns to a safe point. You can retry this level or return to the main menu."))
	box.add_child(consequence)
	var lesson := _label(28, Color(0.8, 0.95, 1.0))
	lesson.text = "REAL-LIFE LESSON\n" + String(result.get("lesson", "Pause, check the situation and ask trained people for help."))
	box.add_child(lesson)
	if String(result.get("failure_kind", "")) == "survival":
		box.add_child(_button("RETRY OPERATION", _on_next, 28, 96.0))
	else:
		box.add_child(_button("RETRY OPERATION", func():
			close_modal()
			story_chosen.emit(-3)
		, 28, 96.0))
	box.add_child(_button("Return to main menu", func(): show_menu(false), 26, 84.0))
	call_deferred("_announce_screen_content")


func show_summary(r: Dictionary) -> void:
	_in_story = false
	var box := _open_modal("summary")
	box.add_child(_head("VICTORY — OPERATION COMPLETE", 46, GOOD))
	box.add_child(_head(String(r.get("title", "")), 34, ACCENT))
	var stars: int = int(r.get("stars", 1))
	var body := _label(30, Color.WHITE)
	body.text = "Operation performance: %d%%  (%s%s)\nOperation time: %s\nHelpful guidance used: %d" % [
		int(r.get("score", 0)), "*".repeat(stars), "-".repeat(3 - stars),
		GameManager.format_time(float(r.get("time", 0.0))),
		int(r.get("tips", 0))]
	body.text += "\nObjectives completed: %d\nExperience earned: %d XP\nTotal experience: %d XP" % [
		int(r.get("tasks_completed", 0)),
		int(r.get("experience_reward", 0)),
		int(r.get("experience_total", GameManager.experience_points))]

	if bool(r.get("fresh_adventure", false)):
		var progress: Dictionary = r.get("survival_progress", {})
		body.text += "\nSurvival points earned: %d\nTotal survival score: %d\nSurvival Level: %d\nMissions to next level: %d" % [int(progress.get("earned", 0)), GameManager.survival_score, GameManager.get_survival_level(), GameManager.get_survival_score_to_next_level()]
	box.add_child(body)
	var fact := _label(28, Color(0.8, 0.95, 1.0))
	fact.text = "OPERATION INTEL: " + String(r.get("fact", ""))
	box.add_child(fact)
	var learning_card := String(r.get("learning_card", "")).strip_edges()
	if not learning_card.is_empty():
		var lesson := _label(30, GOOD)
		lesson.text = "What you learned: " + learning_card
		box.add_child(lesson)
	var completion_prompt := String(r.get("completion_prompt", "")).strip_edges()
	if not completion_prompt.is_empty():
		var next_step := _label(27, Color(0.8, 0.95, 1.0))
		next_step.text = completion_prompt
		box.add_child(next_step)
	var unlocked: Array = r.get("new_achievements", [])
	if not unlocked.is_empty():
		var award := _label(28, GOOD)
		award.text = "New achievement unlocked:\n" + "\n".join(PackedStringArray(unlocked))
		box.add_child(award)
	box.add_child(_button("NEXT OPERATION", _on_next, 28, 96.0))
	box.add_child(_button("REPLAY OPERATION", _on_replay, 24, 84.0))

	call_deferred("_announce_screen_content")

func _on_next() -> void:
	close_modal()
	next_story_requested.emit()


func _on_replay() -> void:
	close_modal()
	replay_requested.emit()



func _on_choice(index: int) -> void:
	if _blocked:
		return
	_decision_active = false
	action_prompt_changed.emit(false)
	_choices.visible = false
	_choices_panel.visible = false
	_movement_controls.visible = _in_story
	choice_selected.emit(index)


# ------------------------------------------------------------ keyboard fallback

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var k: InputEventKey = event
	if not k.pressed or k.echo:
		return
	match k.keycode:
		KEY_M, KEY_ESCAPE:
			toggle_menu()

func get_current_team_id() -> String:
	return _team_current_id


func set_team_voice_available(value: bool) -> void:
	_team_voice_available = value
	if not value:
		_team_voice_transmitting = false
	if _team_voice_button != null:
		_team_voice_button.visible = value and _in_story and not _decision_active
		_team_voice_button.text = "HOLD TO TALK"
		_team_voice_button.accessibility_name = "Team microphone, muted"
		_team_voice_button.accessibility_description = "Press and hold to speak to your online team. Release to mute. In screen reader mode, double tap to turn the microphone on or off."


func set_team_voice_status(message: String, ready: bool, transmitting: bool) -> void:
	_team_voice_transmitting = transmitting
	if _team_voice_button == null:
		return
	_team_voice_button.text = "MIC: LIVE" if transmitting else ("HOLD TO TALK" if ready else "MIC: CONNECTING")
	_team_voice_button.accessibility_name = "Team microphone, transmitting" if transmitting else ("Team microphone, muted" if ready else "Team microphone, connecting")
	_team_voice_button.accessibility_description = message


func set_team_access_token(token: String) -> void:
	_team_access_token = token
	_marriage_token = token
	if _team_access_token.is_empty():
		_team_poll_timer.stop()
		return
	_team_poll_timer.start()
	_poll_team_status()
	_send_marriage_presence()


func show_connections_screen_for_tab(tab_name: String) -> void:
	_connections_tab = "following" if tab_name == "following" else "followers"
	show_connections_screen()
	_render_connections_tab()


func show_connections_screen() -> void:
	var box := _open_modal("connections")
	box.add_child(_head("ADD CONNECTIONS", 38, ACCENT))
	var note := _label(21, Color.WHITE)
	note.text = "Choose a player, choose how you know each other, then tap Add Connection. You can follow back separately. Basic solo play stays open to everyone."
	box.add_child(note)
	_connection_status_label = _label(20, GOOD)
	_connection_status_label.text = "Search for a player's game name."
	box.add_child(_connection_status_label)
	_connection_search_input = LineEdit.new()
	_connection_search_input.placeholder_text = "Type a player's game name"
	_connection_search_input.accessibility_name = "Search for a player by game name"
	_connection_search_input.custom_minimum_size = Vector2(0, 76)
	_connection_search_input.add_theme_font_size_override("font_size", 24)
	box.add_child(_connection_search_input)
	box.add_child(_button("FIND PLAYER", func():
		var query := _connection_search_input.text.strip_edges()
		if query.length() < 2:
			_connection_status_label.text = "Type at least two letters of the player's game name."
			return
		_marriage_request("search_players", {"query": query})
	, 24, 78.0))
	var choose_label := _label(21, Color.WHITE)
	choose_label.text = "Choose the player"
	box.add_child(choose_label)
	_connection_name_picker = OptionButton.new()
	_connection_name_picker.custom_minimum_size = Vector2(0, 76)
	_connection_name_picker.accessibility_name = "Choose a player"
	_connection_name_picker.add_item("Search for a player first")
	box.add_child(_connection_name_picker)
	var relation_label := _label(21, Color.WHITE)
	relation_label.text = "Choose your relationship"
	box.add_child(relation_label)
	var relation := OptionButton.new()
	var relation_names := ["Friend", "Brother", "Sister", "Father", "Mother", "Son", "Daughter", "Parent", "Child", "Spouse", "Grandfather", "Grandmother", "Grandchild", "Other"]
	for item in relation_names:
		relation.add_item(item)
	relation.custom_minimum_size = Vector2(0, 76)
	relation.accessibility_name = "Choose your relationship"
	box.add_child(relation)
	box.add_child(_button("ADD CONNECTION", func():
		if _connection_name_picker.item_count == 0 or _connection_name_picker.selected < 0 or _connection_name_picker.get_item_text(_connection_name_picker.selected) == "Search for a player first" or _connection_name_picker.get_item_text(_connection_name_picker.selected) == "No players found":
			_connection_status_label.text = "Find and choose a player first."
			return
		var selected_name := _connection_name_picker.get_item_text(_connection_name_picker.selected)
		_marriage_request("follow_player", {"username": selected_name, "relationship_type": relation.get_item_text(relation.selected)})
	, 25, 88.0))
	var tabs := HBoxContainer.new()
	var followers_tab := _button("FOLLOWERS", func(): _connections_tab = "followers"; _render_connections_tab(), 22, 76.0)
	var following_tab := _button("FOLLOWING", func(): _connections_tab = "following"; _render_connections_tab(), 22, 76.0)
	tabs.add_child(followers_tab)
	tabs.add_child(following_tab)
	box.add_child(tabs)
	box.add_child(_button("REFRESH LIST", func(): _marriage_request("connections"), 23, 78.0))
	_marriage_results = VBoxContainer.new()
	_marriage_results.add_theme_constant_override("separation", 10)
	box.add_child(_marriage_results)
	box.add_child(_button("BACK TO PROFILE", show_profile, 24, 78.0))
	if _marriage_token.is_empty():
		_connection_status_label.text = "Sign in to find and add online players. Guest play remains available."
	else:
		_marriage_request("connections")
	call_deferred("_announce_screen_content")


func _render_connections_tab() -> void:
	if not is_instance_valid(_marriage_results):
		return
	for child in _marriage_results.get_children():
		child.queue_free()
	var is_following_tab := _connections_tab == "following"
	var heading := _label(24, ACCENT)
	heading.text = "FOLLOWING" if is_following_tab else "FOLLOWERS"
	_marriage_results.add_child(heading)
	var count := 0
	for connection in _connections_data.get("connections", []):
		var visible := bool(connection.get("following", false)) if is_following_tab else bool(connection.get("followed_by", false))
		if visible:
			count += 1
			var item := _label(22, Color.WHITE)
			item.text = String(connection.get("username", "Player")) + " — " + String(connection.get("relationship_type", "Connection"))
			_marriage_results.add_child(item)
	if count == 0:
		var empty := _label(21, Color(0.8, 0.85, 0.9))
		empty.text = "You are not following anyone yet." if is_following_tab else "You do not have followers yet."
		_marriage_results.add_child(empty)


func show_marriage_screen(access_token: String = "") -> void:
	_marriage_token = access_token
	var box := _open_modal("marriage")
	box.add_child(_head("MARRIAGE AND WEDDING", 42, ACCENT))
	var intro := _label(22, Color.WHITE)
	intro.text = "An optional, family-friendly Hindu wedding ceremony for two players. Both players must agree independently. This is an in-game celebration, not a legal marriage or a real-world commitment. No private contact details are needed."
	box.add_child(intro)
	_marriage_status_label = _label(22, GOOD)
	_marriage_status_label.text = "Checking your wedding invitations…"
	box.add_child(_marriage_status_label)
	if _marriage_token.is_empty():
		_marriage_status_label.text = "Sign in with an invited online account to send or accept a wedding proposal. Guest mode can still enjoy every other part of the game."
		box.add_child(_button("Back to Profile", show_profile, 25, 82.0))
		call_deferred("_announce_screen_content")
		return
	var username_label := _label(22, Color.WHITE)
	username_label.text = "Player username"
	box.add_child(username_label)
	var target := LineEdit.new()
	target.placeholder_text = "Enter the other player's username"
	target.accessibility_name = "Other player's username"
	target.custom_minimum_size = Vector2(0, 72)
	target.add_theme_font_size_override("font_size", 25)
	box.add_child(target)
	box.add_child(_button("FIRST STORY WEDDING WITH NIHARIKA", func(): _marriage_request("story_marriage_status"), 24, 84.0))
	box.add_child(_button("CREATE OUR STORY WEDDING", func(): _marriage_request("story_marriage_start"), 23, 78.0))
	box.add_child(_button("SEND WEDDING PROPOSAL", func():
		var name := target.text.strip_edges()
		if name.length() < 3:
			_marriage_status_label.text = "Enter a valid player username first."
			return
		_marriage_request("propose", {"username": name})
	, 24, 82.0))
	box.add_child(_button("REFRESH WEDDING INVITATIONS", func(): _marriage_request("status"), 23, 76.0))
	_marriage_results = VBoxContainer.new()
	_marriage_results.add_theme_constant_override("separation", 12)
	box.add_child(_marriage_results)
	box.add_child(_button("Back to Profile", show_profile, 24, 78.0))
	_marriage_request("status")
	call_deferred("_announce_screen_content")


func _send_marriage_presence() -> void:
	if not _marriage_token.is_empty() and not _marriage_busy:
		_marriage_request("presence")


func _marriage_request(action: String, payload: Dictionary = {}) -> void:
	if _marriage_busy or _marriage_token.is_empty() or not is_instance_valid(_marriage_http):
		return
	_marriage_busy = true
	_marriage_action = action
	var data := payload.duplicate(true)
	data["action"] = action
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"apikey: sb_publishable_7uUT1Hx6rRj7Nv6N9qa7og_-dqxZ4j3",
		"Authorization: Bearer " + _marriage_token
	])
	var error := _marriage_http.request("https://cpbwiarqlvtlnwbkmpws.supabase.co/functions/v1/jungle-marriage", headers, HTTPClient.METHOD_POST, JSON.stringify(data))
	if error != OK:
		_marriage_busy = false
		if is_instance_valid(_marriage_status_label):
			_marriage_status_label.text = "Could not connect to the wedding service. Check your internet connection and try again."


func _on_marriage_request_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_marriage_busy = false
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if response_code < 200 or response_code >= 300 or typeof(parsed) != TYPE_DICTIONARY:
		if is_instance_valid(_marriage_status_label) and _modal_kind == "marriage":
			var error_key := String(parsed.get("error", "")) if typeof(parsed) == TYPE_DICTIONARY else ""
			var friendly := {
				"PLAYER_NOT_FOUND": "That player could not be found. Check the username and try again.",
				"PLAYER_ALREADY_MARRIED": "One of these players already has an active in-game marriage.",
				"PROPOSAL_ALREADY_PENDING": "A wedding proposal is already waiting for a response.",
				"PROPOSAL_NOT_AVAILABLE": "That proposal is no longer available.",
				"SIGN_IN_REQUIRED": "Your online session has expired. Please sign in again.",
				"CEREMONY_TOO_SHORT": "Please complete the wedding rituals before ending the ceremony.",
				"CONNECTION_REQUIRED": "Add this player in Profile > Add Connections before sending a wedding proposal."
			}
			_marriage_status_label.text = String(friendly.get(error_key, "The wedding request could not be completed. Please try again."))
		return
	var data: Dictionary = parsed
	match _marriage_action:
		"presence":
			return
		"story_invitations":
			if is_instance_valid(_marriage_results):
				var invitation_heading := _label(23, ACCENT)
				invitation_heading.text = "STORY WEDDING INVITATIONS"
				_marriage_results.add_child(invitation_heading)
				for invitation in data.get("invitations", []):
					var invitation_id := String(invitation.get("story_marriage_id", ""))
					var invitation_text := _label(20, Color.WHITE)
					invitation_text.text = "You are invited to witness a story wedding. This is a fictional game-character ceremony."
					_marriage_results.add_child(invitation_text)
					_marriage_results.add_child(_button("Send Story Wedding Blessing", func(): _marriage_request("story_bless", {"marriage_id": invitation_id}), 21, 72.0))
				if data.get("invitations", []).is_empty():
					var no_invites := _label(20, Color(0.8, 0.85, 0.9))
					no_invites.text = "No story wedding invitations right now."
					_marriage_results.add_child(no_invites)
		"story_bless":
			if is_instance_valid(_marriage_status_label): _marriage_status_label.text = "Your blessing has been sent to the story wedding."
			_marriage_request("story_invitations")
		"story_marriage_start":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "Your fictional story wedding has been created. This partner is a game character, not a real player."
			_marriage_request("story_marriage_status")
		"story_marriage_status":
			if is_instance_valid(_marriage_status_label):
				var story_marriage: Dictionary = data.get("marriage", {})
				_marriage_status_label.text = "Niharika is a fictional story character, not a real player. Wedding status: " + String(story_marriage.get("status", "not started")) + ". Ritual stages: " + str(int(story_marriage.get("ceremony_step", 0))) + " of 7."
			if is_instance_valid(_marriage_results):
				for child in _marriage_results.get_children(): child.queue_free()
				var story_marriage: Dictionary = data.get("marriage", {})
				if story_marriage.is_empty():
					var no_story_wedding := _label(20, Color(0.8, 0.85, 0.9))
					no_story_wedding.text = "No story wedding has been created yet. Niharika is a fictional character with no login or password."
					_marriage_results.add_child(no_story_wedding)
				else:
					var story_id := String(story_marriage.get("id", ""))
					var story_state := String(story_marriage.get("status", ""))
					var story_step := int(story_marriage.get("ceremony_step", 0))
					if story_state == "scheduled":
						_marriage_results.add_child(_button("Begin First Hindu Wedding", func(): _marriage_request("story_marriage_begin", {"marriage_id": story_id}), 22, 76.0))
					elif story_state == "live" and story_step < 7:
						_marriage_results.add_child(_button("Continue Wedding Ritual %d of 7" % (story_step + 1), func(): _marriage_request("story_marriage_advance", {"marriage_id": story_id}), 22, 76.0))
					elif story_state == "live":
						_marriage_results.add_child(_button("Complete First Story Wedding", func(): _marriage_request("story_marriage_complete", {"marriage_id": story_id}), 22, 76.0))
					var blessings := _label(20, GOOD)
					blessings.text = "Guest blessings received: %d" % int(data.get("blessings", 0))
					_marriage_results.add_child(blessings)
		"story_marriage_begin":
			if is_instance_valid(_marriage_status_label): _marriage_status_label.text = "The first story wedding has begun. Continue the seven Hindu wedding stages."
			_marriage_request("story_marriage_status")
		"story_marriage_advance":
			if is_instance_valid(_marriage_status_label): _marriage_status_label.text = "The next Hindu wedding ritual has been completed."
			_marriage_request("story_marriage_status")
		"story_marriage_complete":
			if is_instance_valid(_marriage_status_label): _marriage_status_label.text = "Your in-game story wedding with Niharika is complete."
			_marriage_request("story_marriage_status")
		"follow_player":
			if is_instance_valid(_connection_status_label): _connection_status_label.text = "Connection added. You can now invite this player to shared activities."
			_marriage_request("connections")
		"search_players":
			if is_instance_valid(_connection_name_picker):
				_connection_name_picker.clear()
				for player in data.get("players", []):
					_connection_name_picker.add_item(String(player.get("username", "")))
				if _connection_name_picker.item_count == 0:
					_connection_name_picker.add_item("No players found")
				if is_instance_valid(_connection_status_label):
					_connection_status_label.text = "Choose a name from the list, then choose your relationship."
		"update_bio":
			if is_instance_valid(_connection_status_label):
				_connection_status_label.text = "Your introduction has been saved."
		"connections":
			_connections_data = data.duplicate(true)
			_render_connections_tab()
		"propose":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "Your proposal has been sent. The other player must accept it before a wedding can be scheduled."
			_marriage_request("status")
		"respond":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "The proposal response has been saved."
			_marriage_request("status")
		"start_ceremony":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "The wedding has begun. Online players were invited. Complete the seven ceremony stages together."
			_marriage_request("status")
		"advance_stage":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "The next wedding ritual has been completed together."
			_marriage_request("status")
		"complete_ceremony":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "The Hindu wedding ceremony has been completed in the game. May the couple's journey be filled with kindness and respect."
			_marriage_request("status")
		"bless":
			if is_instance_valid(_marriage_status_label):
				_marriage_status_label.text = "Your blessing has been sent."
			_marriage_request("status")
		"view":
			if is_instance_valid(_marriage_status_label):
				var wedding: Dictionary = data.get("marriage", {})
				_marriage_status_label.text = "Wedding ceremony status: " + String(wedding.get("status", "unknown")) + ". Ritual stages completed: " + str(int(wedding.get("ceremony_step", 0))) + " of 7. Blessings received: " + str(int(data.get("blessings", 0))) + ". Opening the wedding hall."
			ceremony_hall_requested.emit("wedding")
			_marriage_request("status")
		"status":
			_render_marriage_status(data)
			_marriage_request("story_invitations")


func _render_marriage_status(data: Dictionary) -> void:
	if not is_instance_valid(_marriage_results):
		return
	for child in _marriage_results.get_children():
		child.queue_free()
	var proposals: Array = data.get("proposals", [])
	var marriages: Array = data.get("marriages", [])
	var invitations: Array = data.get("invitations", [])
	var heading := _label(24, ACCENT)
	heading.text = "WEDDING PROPOSALS"
	_marriage_results.add_child(heading)
	for proposal in proposals:
		var proposal_id := String(proposal.get("id", ""))
		var is_recipient := String(proposal.get("recipient_id", "")) == String(data.get("user_id", ""))
		var row := VBoxContainer.new()
		var line := _label(21, Color.WHITE)
		line.text = "A wedding proposal is waiting for your response." if is_recipient else "Your wedding proposal is awaiting the other player's decision."
		row.add_child(line)
		if is_recipient and String(proposal.get("status", "")) == "pending":
			row.add_child(_button("Accept Proposal", func(): _marriage_request("respond", {"proposal_id": proposal_id, "accept": true}), 22, 72.0))
			row.add_child(_button("Decline Proposal", func(): _marriage_request("respond", {"proposal_id": proposal_id, "accept": false}), 22, 72.0))
		_marriage_results.add_child(row)
	heading = _label(24, ACCENT)
	heading.text = "YOUR WEDDING"
	_marriage_results.add_child(heading)
	for marriage in marriages:
		var marriage_id := String(marriage.get("id", ""))
		var state := String(marriage.get("status", "scheduled"))
		var row := VBoxContainer.new()
		var line := _label(21, Color.WHITE)
		line.text = "Wedding status: " + state.capitalize() + ". The ceremony includes welcome, garland exchange, sacred fire, seven steps, vows, blessings and closing." 
		row.add_child(line)
		if state == "scheduled":
			row.add_child(_button("Begin Hindu Wedding Ceremony", func(): _marriage_request("start_ceremony", {"marriage_id": marriage_id}), 22, 76.0))
		elif state == "live":
			row.add_child(_button("Go to Wedding Hall", func(): ceremony_hall_requested.emit("wedding"), 22, 72.0))
			var stage := int(marriage.get("ceremony_step", 0))
			var ritual_names := ["Welcome and family gathering", "Varamala — garland exchange", "Sacred fire and prayers", "Saptapadi — seven steps together", "Mutual vows and promises", "Blessings from invited guests", "Closing and celebration"]
			var progress := _label(21, GOOD)
			progress.text = "Wedding rituals completed: %d of 7" % stage
			row.add_child(progress)
			if stage < 7:
				var next_ritual := _label(20, Color.WHITE)
				next_ritual.text = "Next ritual: " + ritual_names[stage]
				row.add_child(next_ritual)
				row.add_child(_button("Continue Next Wedding Ritual", func(): _marriage_request("advance_stage", {"marriage_id": marriage_id}), 22, 76.0))
			else:
				row.add_child(_button("Complete Wedding Ceremony", func(): _marriage_request("complete_ceremony", {"marriage_id": marriage_id}), 22, 76.0))
		_marriage_results.add_child(row)
	heading = _label(24, ACCENT)
	heading.text = "WEDDING INVITATIONS"
	_marriage_results.add_child(heading)
	for invitation in invitations:
		var marriage_id := String(invitation.get("marriage_id", ""))
		var row := VBoxContainer.new()
		var line := _label(21, Color.WHITE)
		line.text = "You are invited to an online Hindu wedding ceremony. You may watch or send a blessing."
		row.add_child(line)
		row.add_child(_button("Go to Hall", func(): _marriage_request("view", {"marriage_id": marriage_id}), 22, 72.0))
		row.add_child(_button("Send Blessing", func(): _marriage_request("bless", {"marriage_id": marriage_id}), 22, 72.0))
		_marriage_results.add_child(row)
	if proposals.is_empty() and marriages.is_empty() and invitations.is_empty():
		var empty := _label(21, Color(0.8, 0.86, 0.88))
		empty.text = "No wedding proposals or invitations yet. Marriage is optional; you can continue enjoying every other game mode."
		_marriage_results.add_child(empty)


func show_team_screen(access_token: String = "") -> void:
	if not access_token.is_empty():
		set_team_access_token(access_token)
	if _team_access_token.is_empty() or String(GameManager.settings.get("account_mode", "guest")) != "online":
		show_profile()
		announce_action("Sign in to an online account to unlock team play.")
		return
	var box := _open_modal("team")
	box.add_child(_head("PLAY WITH OTHERS", 42, ACCENT))
	var team_help := _label(20, Color(0.82, 0.92, 0.88))
	team_help.text = "Playing with others is optional. Create a team, choose people you follow or find a player by name, send invitations and start when everyone is ready. Your own story and private guardian companions remain separate."
	box.add_child(team_help)
	_team_status_label = _label(23, Color.WHITE)
	_team_status_label.text = "Checking your online team…"
	box.add_child(_team_status_label)
	if _team_access_token.is_empty():
		_team_status_label.text = "Online teams are available to signed-in players. Open Profile to sign in. Guest players do not appear in online team search."
		box.add_child(_button("Back to Profile", show_profile, 26, 84.0))
		call_deferred("_announce_screen_content")
		return
	_team_create_button = _button("CREATE NEW TEAM", func(): _team_request("create_team"), 26, 84.0)
	box.add_child(_team_create_button)
	var following_heading := _label(24, ACCENT)
	following_heading.text = "PEOPLE YOU FOLLOW"
	box.add_child(following_heading)
	box.add_child(_button("VIEW FOLLOWING PLAYERS", func(): _team_request("following_players"), 23, 76.0))
	_team_following = VBoxContainer.new()
	_team_following.add_theme_constant_override("separation", 8)
	box.add_child(_team_following)
	var search_label := _label(22, Color.WHITE)
	search_label.text = "FIND A PLAYER BY USERNAME"
	box.add_child(search_label)
	_team_search_input = LineEdit.new()
	_team_search_input.placeholder_text = "Enter at least 2 characters"
	_team_search_input.accessibility_name = "Search player username"
	_team_search_input.custom_minimum_size = Vector2(0, 72)
	box.add_child(_team_search_input)
	box.add_child(_button("FIND PLAYERS", func():
		var query := _team_search_input.text.strip_edges()
		if query.length() < 2:
			_team_status_label.text = "Enter at least 2 characters to search."
			return
		_team_request("search_players", {"query": query})
	, 25, 80.0))
	_team_results = VBoxContainer.new()
	_team_results.add_theme_constant_override("separation", 8)
	box.add_child(_team_results)
	var invite_heading := _label(24, ACCENT)
	invite_heading.text = "TEAM INVITATIONS"
	box.add_child(invite_heading)
	_team_invites = VBoxContainer.new()
	_team_invites.add_theme_constant_override("separation", 8)
	box.add_child(_team_invites)
	var member_heading := _label(24, ACCENT)
	member_heading.text = "CURRENT SQUAD"
	box.add_child(member_heading)
	_team_members = VBoxContainer.new()
	_team_members.add_theme_constant_override("separation", 8)
	box.add_child(_team_members)
	_team_ready_button = _button("MARK ME READY", func(): _team_request("ready", {"ready": not _team_is_ready}), 26, 84.0)
	_team_ready_button.visible = false
	box.add_child(_team_ready_button)
	_team_play_button = _button("START SQUAD MISSION", func(): _team_request("start"), 28, 96.0)
	_team_play_button.visible = false
	_team_play_button.disabled = true
	box.add_child(_team_play_button)
	_team_leave_button = _button("LEAVE CURRENT TEAM", func(): _team_request("leave_team"), 24, 78.0)
	_team_leave_button.visible = false
	box.add_child(_team_leave_button)
	box.add_child(_button("BACK TO MAIN MENU", func():
		_team_poll_timer.start()
		show_menu(_in_story)
	, 26, 84.0))
	_team_last_signature = ""
	_team_following_loaded = false
	_team_request("status")
	call_deferred("_announce_screen_content")


func _team_request(action: String, data: Dictionary = {}) -> void:
	if _team_busy or _team_access_token.is_empty() or not is_instance_valid(_team_http):
		return
	_team_busy = true
	_team_action = action
	var payload := data.duplicate(true)
	payload["action"] = action
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"apikey: sb_publishable_7uUT1Hx6rRj7Nv6N9qa7og_-dqxZ4j3",
		"Authorization: Bearer " + _team_access_token
	])
	var error := _team_http.request("https://cpbwiarqlvtlnwbkmpws.supabase.co/functions/v1/jungle-team", headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
	if error != OK:
		_team_busy = false
		if is_instance_valid(_team_status_label):
			_team_status_label.text = "Could not connect to the team service. Check your internet connection and try again."


func finish_team_mission(completed: bool) -> void:
	if _team_access_token.is_empty():
		return
	_leave_team_after_failure = not completed
	_team_request("finish", {"completed": completed, "mission_seed": _team_last_seed})


func _poll_team_status() -> void:
	if _team_access_token.is_empty() or _team_busy:
		return
	_team_request("status")


func _on_team_request_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_team_busy = false
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if response_code < 200 or response_code >= 300 or typeof(parsed) != TYPE_DICTIONARY:
		if is_instance_valid(_team_status_label) and _modal_kind == "team":
			_team_status_label.text = "The team request could not be completed. Please try again."
		return
	var data: Dictionary = parsed
	if data.has("error"):
		var error_key := String(data.get("error", ""))
		var friendly := {
			"NEED_MORE_PLAYERS": "Invite at least one more player before starting the team mission.",
			"TEAM_NOT_READY": "Every team member must select Ready before the mission can start.",
			"PLAYER_NOT_FOUND": "No player with that username was found.",
			"TEAM_FULL": "A team can have up to four players.",
			"ALREADY_IN_TEAM": "You are already in an active team.",
			"PLAYER_ALREADY_IN_TEAM": "That player is already in another team.",
			"INVITATION_ALREADY_SENT": "An invitation has already been sent to that player.",
			"TEAM_LEADER_REQUIRED": "Only the team leader can start the mission after everyone is ready.",
			"ONLINE_ACCOUNT_REQUIRED": "Only signed-in player accounts can join online teams.",
			"TEAM_MEMBERSHIP_REQUIRED": "Join or accept the team before inviting another player.",
			"SIGN_IN_REQUIRED": "Your online session has expired. Please log in again.",
			"MISSION_SESSION_MISMATCH": "This mission session could not be verified. Return to the team lobby and start a new mission.",
			"MISSION_COMPLETION_TOO_EARLY": "The mission result is not ready to submit yet. Continue the mission and try again after a little more play.",
			"MISSION_ALREADY_RECORDED": "Your result for this team mission has already been recorded."
		}
		if is_instance_valid(_team_status_label):
			_team_status_label.text = String(friendly.get(error_key, "The team action could not be completed. Please try again."))
		if error_key == "CONNECTION_REQUIRED" and is_instance_valid(_team_status_label):
			_team_status_label.text = "Add this player in Profile > Add Connections first. Then you can invite them to your team."
		if _team_action == "invite" and not _team_invite_queue.is_empty():
			call_deferred("_invite_next_selected_member")
		return
	match _team_action:
		"search_players":
			_render_team_search(data.get("players", []))
		"following_players":
			_render_following_players(data.get("players", []))
		"following_online_players":
			_render_start_online_players(data.get("players", []))
		"create_team", "respond_invite", "ready", "leave_team":
			if is_instance_valid(_team_status_label):
				_team_status_label.text = "Your team has been updated."
			_team_request("status")
		"invite":
			if not _team_invite_queue.is_empty():
				call_deferred("_invite_next_selected_member")
			else:
				if is_instance_valid(_team_status_label):
					_team_status_label.text = "The player invitation has been sent."
				_team_request("status")
		"finish":
			if bool(data.get("awaiting_teammates", false)) and is_instance_valid(_team_status_label):
				_team_status_label.text = "Your result has been recorded. Waiting for the other team members to finish."
			if _leave_team_after_failure:
				_leave_team_after_failure = false
				_team_request("leave_team")
			else:
				_team_request("status")
		"start":
			if int(data.get("mission_seed", 0)) > 0:
				_start_team_mission(int(data["mission_seed"]))
		"status":
			_render_team_status(data)
			if _modal_kind == "team" and not _team_following_loaded:
				_team_following_loaded = true
				call_deferred("_team_request", "following_players")


func _on_start_online_player_toggled(selected: bool, username: String) -> void:
	if selected:
		_start_selected_players[username] = true
	else:
		_start_selected_players.erase(username)


func _continue_with_selected_online_players() -> void:
	if _team_access_token.is_empty():
		show_feedback("Sign in to invite people to an online game.", false, 5.0)
		return
	if _start_selected_players.is_empty():
		show_feedback("Select at least one person who is online.", false, 4.0)
		return
	_team_selected_members.clear()
	for username in _start_selected_players.keys():
		if _team_selected_members.size() < 3:
			_team_selected_members[String(username)] = true
	show_team_screen(_team_access_token)


func send_presence_ping() -> void:
	if not _team_access_token.is_empty():
		_team_request("presence_ping")


func _render_start_online_players(players: Array) -> void:
	if not is_instance_valid(_start_online_players):
		return
	for child in _start_online_players.get_children():
		child.queue_free()
	if players.is_empty():
		var empty := _label(20, Color(0.82, 0.9, 0.86))
		empty.text = "No one you follow is online right now. You can still play alone or invite someone from the player room."
		_start_online_players.add_child(empty)
		return
	for player in players:
		var online_name := String(player.get("username", "Player"))
		var online_check := CheckButton.new()
		online_check.text = online_name + " — Online"
		online_check.button_pressed = _start_selected_players.has(online_name)
		online_check.custom_minimum_size = Vector2(0, 72)
		online_check.add_theme_font_size_override("font_size", 22)
		online_check.accessibility_name = "Select " + online_name + " to play together"
		online_check.toggled.connect(_on_start_online_player_toggled.bind(online_name))
		_start_online_players.add_child(online_check)


func _render_following_players(players: Array) -> void:
	if not is_instance_valid(_team_following):
		return
	for child in _team_following.get_children():
		child.queue_free()
	if players.is_empty():
		var empty := _label(20, Color(0.8, 0.86, 0.88))
		empty.text = "Your Following list is empty, or no eligible online accounts are available yet. Use Search to find a connected player."
		_team_following.add_child(empty)
		return
	for player in players:
		var username := String(player.get("username", "Player"))
		var member_check := CheckButton.new()
		member_check.text = username
		member_check.button_pressed = _team_selected_members.has(username)
		member_check.custom_minimum_size = Vector2(0, 72)
		member_check.add_theme_font_size_override("font_size", 23)
		member_check.accessibility_name = "Select " + username + " for your team"
		member_check.toggled.connect(_on_following_member_toggled.bind(username))
		_team_following.add_child(member_check)
	_team_following.add_child(_button("INVITE SELECTED PEOPLE", _queue_selected_team_members, 24, 82.0))


func _on_following_member_toggled(selected: bool, username: String) -> void:
	if selected:
		_team_selected_members[username] = true
	else:
		_team_selected_members.erase(username)


func _queue_selected_team_members() -> void:
	if _team_current_id.is_empty():
		if is_instance_valid(_team_status_label):
			_team_status_label.text = "Create your team first, then add the selected members."
		return
	if _team_selected_members.is_empty():
		if is_instance_valid(_team_status_label):
			_team_status_label.text = "Select at least one person from your Following list first."
		return
	_team_invite_queue.clear()
	for username in _team_selected_members.keys():
		if _team_invite_queue.size() >= 3:
			break
		_team_invite_queue.append(String(username))
	_team_selected_members.clear()
	_invite_next_selected_member()


func _invite_next_selected_member() -> void:
	if _team_invite_queue.is_empty():
		if is_instance_valid(_team_status_label):
			_team_status_label.text = "Selected invitations have been processed. Wait for each person to accept, then everyone can choose Ready."
		_team_request("status")
		return
	var next_username := _team_invite_queue.pop_front()
	if is_instance_valid(_team_status_label):
		_team_status_label.text = "Sending team invitation to " + next_username + "."
	_team_request("invite", {"username": next_username})


func _render_team_search(players: Array) -> void:
	if not is_instance_valid(_team_results):
		return
	for child in _team_results.get_children():
		child.queue_free()
	if players.is_empty():
		var empty := _label(21, Color(0.8, 0.86, 0.88))
		empty.text = "No matching players were found."
		_team_results.add_child(empty)
		return
	for player in players:
		var username := String(player.get("username", "Player"))
		var line := HBoxContainer.new()
		var name_label := _label(22, Color.WHITE)
		name_label.text = username
		line.add_child(name_label)
		var invite_button := _button("SEND TEAM INVITE", func(): _team_request("invite", {"username": username}), 22, 68.0)
		line.add_child(invite_button)
		_team_results.add_child(line)


func _render_team_status(data: Dictionary) -> void:
	var invites: Array = data.get("invitations", [])
	var team: Variant = data.get("team", null)
	var signature := JSON.stringify(data)
	if signature == _team_last_signature:
		return
	_team_last_signature = signature
	if is_instance_valid(_team_invites):
		for child in _team_invites.get_children():
			child.queue_free()
	for invite in invites:
		var invitation_id := String(invite.get("id", ""))
		var inviter := String(invite.get("inviter_username", "A player"))
		var row := VBoxContainer.new()
		var invitation_label := _label(21, Color.WHITE)
		invitation_label.text = inviter + " invited you to join a team."
		row.add_child(invitation_label)
		row.add_child(_button("Accept Invitation", func(): _team_request("respond_invite", {"invitation_id": invitation_id, "accept": true}), 22, 72.0))
		row.add_child(_button("Decline Invitation", func(): _team_request("respond_invite", {"invitation_id": invitation_id, "accept": false}), 22, 72.0))
		_team_invites.add_child(row)
	if not invites.is_empty() and _modal_kind != "team":
		if not _team_popup.visible:
			var first_inviter := String(invites[0].get("inviter_username", "A player"))
			_team_popup.dialog_text = first_inviter + " invited you to join an online team. Open the team screen to accept or decline."
			_team_popup.popup_centered()
			announce_action("New team invitation from " + first_inviter + ".")
	if team == null:
		_team_current_id = ""
		_team_is_leader = false
		_team_is_ready = false
		if is_instance_valid(_team_status_label):
			_team_status_label.text = "You are not currently in a team. Create a team or accept an invitation."
		if is_instance_valid(_team_members):
			for child in _team_members.get_children():
				child.queue_free()
		if is_instance_valid(_team_ready_button):
			_team_ready_button.visible = false
		if is_instance_valid(_team_play_button):
			_team_play_button.visible = false
		if is_instance_valid(_team_leave_button):
			_team_leave_button.visible = false
		if is_instance_valid(_team_create_button):
			_team_create_button.visible = true
		return
	_team_current_id = String(team.get("id", ""))
	_team_is_leader = bool(team.get("is_leader", false))
	var members: Array = team.get("members", [])
	var all_ready := bool(team.get("all_ready", false))
	var my_state := String(team.get("my_state", "accepted"))
	_team_is_ready = my_state == "ready"
	if is_instance_valid(_team_status_label):
		_team_status_label.text = "Team status: " + String(team.get("status", "lobby")).capitalize() + ". " + str(members.size()) + " of 4 players."
	if is_instance_valid(_team_members):
		for child in _team_members.get_children():
			child.queue_free()
		for member in members:
			var member_label := _label(21, Color.WHITE)
			var state := String(member.get("member_state", "accepted")).capitalize()
			member_label.text = String(member.get("username", "Player")) + " — " + state
			_team_members.add_child(member_label)
	if is_instance_valid(_team_ready_button):
		_team_ready_button.visible = String(team.get("status", "")) == "lobby"
		_team_ready_button.text = "Cancel Ready" if _team_is_ready else "I am Ready"
	if is_instance_valid(_team_play_button):
		_team_play_button.visible = _team_is_leader and String(team.get("status", "")) == "lobby"
		_team_play_button.disabled = not all_ready or members.size() < 2
	if is_instance_valid(_team_leave_button):
		_team_leave_button.visible = true
	if is_instance_valid(_team_create_button):
		_team_create_button.visible = false
	if String(team.get("status", "")) == "started":
		var seed := int(team.get("mission_seed", 0))
		if seed > 0:
			_start_team_mission(seed)


func _start_team_mission(seed: int) -> void:
	if seed <= 0 or seed == _team_last_seed:
		return
	_team_last_seed = seed
	_team_poll_timer.stop()
	team_mission_start_requested.emit(seed)


