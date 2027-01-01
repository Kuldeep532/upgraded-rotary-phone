extends Node
## Builds and wires HUD, 3D view, mission flow and audio. Everything is created in code.

var world: WorldCity
var _active_ceremony_hall: CeremonyHall
var _ceremony_world_was_active: bool = false
var mission: MissionController
var hud: MobileHUD
var audio: ProceduralAudio
var performance_governor: MobilePerformanceGovernor
var team_voice
var live_announcer: LiveAnnouncer
var kitten_tts: TTSBackend
var blind_gestures: Node
var _swim_action_busy: bool = false
var _application_paused: bool = false
var _current_scene_info: Dictionary = {}
var _last_narration_text: String = ""
var _mobile_move_axis := Vector2.ZERO
var _mobile_move_elapsed: float = 0.0
var _mission_sprint_elapsed: float = 0.0
var _mission_vehicle_elapsed: float = 0.0
var _mission_vehicle_distance: float = 0.0
var _mission_vehicle_last_position: Vector3 = Vector3.ZERO
var _mission_vehicle_tracking: bool = false
var _mission_vehicle_arrival_ready: bool = false
var _mission_swim_elapsed: float = 0.0
var _mission_swim_was_in_water: bool = false
var _mission_flight_was_active: bool = false
var _mission_flight_landing_pending: bool = false
var _free_vehicle_finish_announced: bool = false
var _last_vehicle_checkpoint: int = 0
var _presence_elapsed: float = 0.0
var _native_accessibility_plugin: Object
var _location_plugin: Object
var _auto_prompt_scene_id: String = ""
var _action_prompt_scene_id: String = ""
var _system_screen_reader_active: bool = false
var account_gate
var _online_profile: Dictionary = {}
var _team_mission_active: bool = false
var _offline_squad_active: bool = false
var _accessibility_poll_elapsed: float = 0.0
var _context_action_elapsed: float = 0.0
var _recent_blocked_moves: int = 0
var _last_reported_health: int = -1
var _map_terminal_open: bool = false
var _map_terminal_dismissed: bool = false


func _process(delta: float) -> void:
	_accessibility_poll_elapsed += delta
	if _accessibility_poll_elapsed >= 1.0:
		_accessibility_poll_elapsed = 0.0
		var detected_reader := false
		if OS.has_feature("android") and Engine.has_singleton("KittenTTSAndroid"):
			var accessibility_bridge: Object = Engine.get_singleton("KittenTTSAndroid")
			if accessibility_bridge.has_method("isTalkBackEnabled"):
				detected_reader = bool(accessibility_bridge.call("isTalkBackEnabled"))
		if detected_reader != _system_screen_reader_active:
			_system_screen_reader_active = detected_reader
			if hud != null and mission != null and mission.active:
				hud.speak("Phone screen reader detected. Movement speed has been reduced." if detected_reader else "Phone screen reader is no longer active. Normal movement speed restored.", true)
	if String(GameManager.settings.get("account_mode", "guest")) == "online" and hud != null:
		_presence_elapsed += delta
		if _presence_elapsed >= 30.0:
			_presence_elapsed = 0.0
			hud.send_presence_ping()
	else:
		_presence_elapsed = 0.0
	if world != null and audio != null:
		if world.is_free_vehicle_mode_active():
			var active_vehicle: Dictionary = world.get_free_vehicle_status()
			audio.set_vehicle_engine(String(active_vehicle.get("kind", "")), _mobile_move_axis.length())
		elif world.is_boarded_vehicle_active():
			var boarded_vehicle: Dictionary = world.get_boarded_vehicle_status()
			var vehicle_kind := String(boarded_vehicle.get("kind", ""))
			var engine_mode := "truck" if vehicle_kind in ["truck", "van", "bus", "tractor", "crawler"] else ("bike" if vehicle_kind in ["bike", "atv", "snowmobile"] else "car")
			audio.set_vehicle_engine(engine_mode, _mobile_move_axis.length())
		else:
			audio.stop_vehicle_engine()
	if _mobile_move_axis != Vector2.ZERO and world != null and mission != null and mission.active and not mission.paused and hud != null and not hud._blocked and not hud._decision_active and not _swim_action_busy:
		var reader_mode := _system_screen_reader_active or hud._screen_reader_active()
		var movement_pace := "walk"
		if not reader_mode and _mobile_move_axis.length() >= 0.92:
			movement_pace = "run"
		var movement_speed := 0.85 if reader_mode else (1.25 if movement_pace == "run" else 1.0)
		world.move_with_joystick(_mobile_move_axis, delta, movement_speed)
		world.consume_endless_region_change()
		_mobile_move_elapsed += delta
		if mission.required_action_for_current_scene() == "sprint" and not mission.is_required_action_complete():
			if _mobile_move_axis.length() >= 0.92 and world.last_move_succeeded and not world.is_boarded_vehicle_active() and not world.is_guardian_flight_active():
				_mission_sprint_elapsed += delta
				if _mission_sprint_elapsed >= 3.5 and mission.register_mission_action("sprint"):
					_mission_sprint_elapsed = 0.0
			else:
				_mission_sprint_elapsed = 0.0
		elif mission.required_action_for_current_scene() == "vehicle" and not mission.is_required_action_complete():
			if world.is_boarded_vehicle_active() and _mobile_move_axis.length() >= 0.35 and world.last_move_succeeded:
				var vehicle_position: Vector3 = world.get_player_world_position()
				if not _mission_vehicle_tracking:
					_mission_vehicle_last_position = vehicle_position
					_mission_vehicle_tracking = true
				else:
					_mission_vehicle_distance += Vector2(vehicle_position.x - _mission_vehicle_last_position.x, vehicle_position.z - _mission_vehicle_last_position.z).length()
					_mission_vehicle_last_position = vehicle_position
				_mission_vehicle_elapsed += delta
				# Require real driving distance, sustained movement and arrival;
				# simply boarding or waiting at the marker cannot complete this task.
				if _mission_vehicle_elapsed >= 12.0 and _mission_vehicle_distance >= 18.0 and world.is_at_mission_site():
					_mission_vehicle_arrival_ready = true
					hud.show_feedback("Route reached. Park the vehicle here and step out to confirm the transport hand-off. The operation itself is not finished yet.", true, 4.0)
			else:
				_mission_vehicle_elapsed = 0.0
				_mission_vehicle_distance = 0.0
				_mission_vehicle_tracking = false
				_mission_vehicle_arrival_ready = false
		else:
			_mission_sprint_elapsed = 0.0
			_mission_vehicle_elapsed = 0.0
			_mission_vehicle_distance = 0.0
			_mission_vehicle_tracking = false
			_mission_vehicle_arrival_ready = false
		if world.last_move_succeeded:
			_recent_blocked_moves = 0
			if world.is_free_vehicle_mode_active():
				var vehicle_status: Dictionary = world.get_free_vehicle_status()
				var checkpoint_count := int(vehicle_status.get("checkpoints", 0))
				if checkpoint_count > _last_vehicle_checkpoint:
					_last_vehicle_checkpoint = checkpoint_count
					hud.announce_action("Checkpoint %d of %d reached." % [checkpoint_count, int(vehicle_status.get("checkpoint_total", 5))])
				if bool(vehicle_status.get("finished", false)) and not _free_vehicle_finish_announced:
					_free_vehicle_finish_announced = true
					audio.play_cue("rescue_success")
					var elapsed_seconds := int(vehicle_status.get("elapsed", 0.0))
					hud.announce_action("You completed the %s in %d minutes and %d seconds." % [String(vehicle_status.get("label", "race")), int(elapsed_seconds / 60.0), elapsed_seconds % 60])
			elif _mobile_move_elapsed >= (0.44 if reader_mode else 0.32) and not world.is_guardian_flight_active():
				audio.play_movement_step(world.get_footstep_surface(), movement_pace)
				_mobile_move_elapsed = 0.0
		else:
			_mobile_move_elapsed = 0.0
			_recent_blocked_moves += 1
			if _recent_blocked_moves >= 45:
				_recent_blocked_moves = 0
				var recovery_hint := "Movement is blocked here. Turn slightly and try the open ground, or use Retrace Your Route if you are stuck."
				hud.show_feedback(recovery_hint, false, 5.0)
				hud.announce_action(recovery_hint)
	else:
		_mobile_move_elapsed = 0.0
		_recent_blocked_moves = 0
		if world != null and world.is_guardian_flight_active():
			world.move_with_joystick(Vector2.ZERO, delta)
	# Vehicle transport has two distinct stages: drive to the destination,
	# then park and exit before the transport hand-off can be registered.
	if _mission_vehicle_arrival_ready and world != null and mission != null and mission.active and not mission.paused and mission.required_action_for_current_scene() == "vehicle" and not mission.is_required_action_complete():
		if not world.is_boarded_vehicle_active() and world.is_parked_vehicle_at_mission_site():
			if mission.register_mission_action("vehicle"):
				_mission_vehicle_arrival_ready = false
				_mission_vehicle_elapsed = 0.0
				_mission_vehicle_distance = 0.0
				_mission_vehicle_tracking = false
				hud.show_feedback("Vehicle parked and transport hand-off confirmed. Continue the remaining mission objectives and extraction.", true, 5.0)
				hud.announce_action("Transport leg complete. The vehicle is parked. The full mission still needs its remaining objectives and final extraction.")
	# Swimming is completed only after the player steers through the water and
	# reaches the actual far-bank mission marker. No scripted swim animation.
	if world != null and mission != null and mission.active and not mission.paused and mission.required_action_for_current_scene() == "swim" and not mission.is_required_action_complete():
		if world.is_player_in_water():
			_mission_swim_was_in_water = true
			if _mobile_move_axis.length() >= 0.35 and world.last_move_succeeded:
				_mission_swim_elapsed += delta
		elif _mission_swim_was_in_water:
			if _mission_swim_elapsed >= 3.0 and world.is_at_mission_site():
				if mission.register_mission_action("swim"):
					hud.show_feedback("You swam to the far bank and reached the mission point.", true, 4.0)
					hud.announce_action("Swimming objective complete. You reached the far bank.")
			_mission_swim_was_in_water = false
			_mission_swim_elapsed = 0.0
	else:
		_mission_swim_was_in_water = false
		_mission_swim_elapsed = 0.0
	# Flight is complete only after landing and reaching the active mission site.
	if world != null and mission != null and mission.active and not mission.paused and mission.required_action_for_current_scene() == "flight" and not mission.is_required_action_complete():
		if world.is_guardian_flight_active():
			_mission_flight_was_active = true
		elif _mission_flight_was_active:
			_mission_flight_was_active = false
			_mission_flight_landing_pending = true
		if _mission_flight_landing_pending and not world.is_guardian_flight_active() and world.is_at_mission_site():
			if mission.register_mission_action("flight"):
				_mission_flight_landing_pending = false
				hud.show_feedback("You landed safely and reached the mission platform. The flight objective is complete.", true, 4.0)
				hud.announce_action("Flight objective complete. You landed safely at the mission marker.")
	else:
		_mission_flight_was_active = false
		_mission_flight_landing_pending = false
		if mission == null or not mission.active or mission.required_action_for_current_scene() != "vehicle":
			_mission_vehicle_arrival_ready = false
	_context_action_elapsed += delta
	if _context_action_elapsed >= 0.22:
		_context_action_elapsed = 0.0
		if world != null and hud != null and mission != null and mission.active and not mission.paused and hud._in_story and not hud._decision_active:
			hud.update_contextual_actions(world.get_contextual_actions())
			_update_map_terminal_proximity()
	_try_auto_open_mission_options()


func _on_world_map_travel_requested(direction: Vector2i) -> void:
	if world == null or hud == null:
		return
	var report := world.travel_to_adjacent_region(direction)
	# Map selections now plan a physical route. The player must close the map
	# and cross the region boundary with normal movement or a usable vehicle.
	_map_terminal_open = false
	var route_report := report + " " + world.get_region_route_guidance()
	hud.set_world_map_open(true, route_report)
	audio.play_cue("discovery")
	hud.show_feedback(route_report, true, 7.0)
	hud.announce_action(route_report)


func _on_world_map_close_requested() -> void:
	_map_terminal_open = false
	_map_terminal_dismissed = true
	if hud != null:
		hud.set_world_map_open(false, "")



func _update_map_terminal_proximity() -> void:
	if world == null or hud == null or mission == null:
		return
	var near_terminal := world.is_near_map_terminal()
	if not near_terminal:
		_map_terminal_dismissed = false
	var should_open := mission.active and not mission.paused and not hud._blocked and not hud._decision_active and near_terminal and not _map_terminal_dismissed
	if should_open == _map_terminal_open:
		return
	_map_terminal_open = should_open
	if should_open:
		hud.set_world_map_open(true, world.get_map_terminal_summary())
		hud.announce_action(world.get_map_terminal_summary() + " Map opened automatically. Choose a neighbouring region or close the map.")
	else:
		hud.set_world_map_open(false, "")
		hud.announce_action("World map closed.")


func _try_auto_open_mission_options() -> void:
	if world == null or mission == null or hud == null:
		return
	if not mission.active or mission.paused or hud._blocked or hud._decision_active or _swim_action_busy:
		return
	var scene_id := mission.current_scene_id()
	if scene_id.is_empty() or scene_id == _auto_prompt_scene_id:
		return
	if world.is_at_mission_site():
		if not mission.is_required_action_complete():
			if _action_prompt_scene_id != scene_id:
				_action_prompt_scene_id = scene_id
				var required_action := mission.required_action_for_current_scene()
				var action_hint := "Use the nearby rescue restraint or approved rescue tool on a hostile attacker. Mission choices will open after the action is complete." if required_action == "combat" else ("Keep the joystick pushed toward its outer edge and move continuously along the route to complete the sprint segment." if required_action == "sprint" else ("Use the marked Skybreak Flight route and land safely before continuing." if required_action == "flight" else ("Use Guardian Teleport at the marked crossing before continuing." if required_action == "teleport" else ("Use the RESCUE action from firm ground to complete the rescue before continuing." if required_action == "rescue" else "Complete the required field action before continuing."))))
				hud.show_feedback(action_hint, false, 6.0)
				hud.announce_action(action_hint)
			return
		_action_prompt_scene_id = ""
		_auto_prompt_scene_id = scene_id
		if scene_id in ["c20", "s_rescue_plan"]:
			hud.show_feedback("Rescue point reached. Use the RESCUE action from firm ground to help the waiting volunteer.", true, 5.0)
			hud.announce_action("Rescue point reached. Use the RESCUE action from firm ground.")
			return
		audio.play_cue("discovery")
		hud.open_action_prompt()

func _ready() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_ORIENTATION):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
	audio = ProceduralAudio.new()
	audio.name = "ProceduralAudio"
	add_child(audio)
	kitten_tts = TTSBackendFactory.create_backend()
	if kitten_tts != null:
		kitten_tts.name = "StoryTTSBackend"
		# Connect before add_child: the backend can report that Android's native
		# bridge is missing during _ready(), which runs as soon as it is added.
		kitten_tts.runtime_unavailable.connect(_on_tts_unavailable)
		kitten_tts.model_failed.connect(_on_tts_model_failed)
		kitten_tts.speech_failed.connect(_on_tts_speech_failed)
		add_child(kitten_tts)
	live_announcer = LiveAnnouncer.new()
	live_announcer.name = "LiveAnnouncer"
	add_child(live_announcer)
	live_announcer.narration_requested.connect(_on_narration_requested)
	mission = MissionController.new()
	mission.name = "MissionController"
	add_child(mission)
	hud = MobileHUD.new()
	hud.name = "MobileHUD"
	add_child(hud)
	team_voice = load("res://scripts/TeamVoiceChat.gd").new()
	team_voice.name = "TeamVoiceChat"
	add_child(team_voice)
	team_voice.voice_ready.connect(_on_team_voice_ready)
	team_voice.voice_status_changed.connect(_on_team_voice_status_changed)
	blind_gestures = load("res://scripts/BlindGestures.gd").new()
	blind_gestures.name = "BlindGestures"
	add_child(blind_gestures)
	world = WorldCity.new()
	world.name = "WorldCity"
	hud.view_vp.add_child(world)
	performance_governor = MobilePerformanceGovernor.new()
	performance_governor.name = "MobilePerformanceGovernor"
	add_child(performance_governor)
	performance_governor.profile_changed.connect(_on_performance_profile_changed)
	world.set_performance_profile(performance_governor.profile)
	hud.set_performance_profile(performance_governor.profile)
	blind_gestures.setup(hud, world, audio)

	hud.view_container.gui_input.connect(world.on_view_input)
	hud.choice_selected.connect(_on_choice)
	hud.story_chosen.connect(_start_story)
	hud.next_story_requested.connect(_on_next_story)
	hud.replay_requested.connect(_on_replay)
	hud.blocking_changed.connect(_on_blocking)
	hud.avatar_selected.connect(_on_avatar_selected)
	hud.accessibility_sound_requested.connect(_on_accessibility_sound_requested)
	hud.movement_requested.connect(_on_movement_requested)
	hud.movement_axis_changed.connect(_on_movement_axis_changed)
	hud.world_map_travel_requested.connect(_on_world_map_travel_requested)
	hud.world_map_close_requested.connect(_on_world_map_close_requested)
	hud.action_prompt_changed.connect(_on_action_prompt_changed)
	hud.jump_requested.connect(_on_jump_requested)
	hud.inspect_requested.connect(_on_inspect_requested)
	hud.rescue_requested.connect(_on_rescue_requested)
	hud.weapon_requested.connect(_on_weapon_requested)
	hud.pickup_requested.connect(_on_pickup_requested)
	hud.equip_requested.connect(_on_equip_requested)
	hud.attack_requested.connect(_on_attack_requested)
	hud.fire_requested.connect(_on_fire_requested)
	hud.guardian_power_requested.connect(_on_guardian_power_requested)
	hud.flight_requested.connect(func(): _on_contextual_profile_power_requested("skybreak_flight"))
	hud.teleport_requested.connect(func(): _on_contextual_profile_power_requested("guardian_teleport"))
	hud.teleport_back_requested.connect(_on_teleport_back_requested)
	hud.firecraft_requested.connect(func(): _on_contextual_profile_power_requested("embercraft"))
	hud.vehicle_travel_requested.connect(_on_vehicle_travel_requested)
	hud.building_requested.connect(_on_building_requested)
	hud.station_service_requested.connect(_on_station_service_requested)
	hud.weapon_cycle_requested.connect(_on_weapon_cycle_requested)
	hud.weapon_loadout_requested.connect(_on_weapon_loadout_requested)
	hud.weapon_select_requested.connect(_on_weapon_select_requested)
	hud.nearby_shops_requested.connect(_on_nearby_shops_requested)
	hud.eat_requested.connect(_on_eat_requested)
	hud.drink_requested.connect(_on_drink_requested)
	hud.rest_requested.connect(_on_rest_requested)
	hud.inventory_item_use_requested.connect(_on_inventory_item_use_requested)
	hud.shop_purchase_requested.connect(_on_shop_purchase_requested)
	hud.camera_view_requested.connect(_on_camera_view_requested)
	hud.mission_guide_requested.connect(_on_mission_guide_requested)
	hud.teleport_room_requested.connect(_on_teleport_room_requested)
	hud.exit_requested.connect(_exit_game)
	hud.native_accessibility_setup_requested.connect(_show_native_accessibility_setup)
	hud.login_requested.connect(_on_profile_login_requested)
	hud.guest_requested.connect(_on_profile_guest_requested)
	hud.profile_completion_requested.connect(_on_profile_completion_requested)
	hud.password_change_requested.connect(_on_password_change_requested)
	hud.location_requested.connect(_on_location_requested)
	hud.animal_companion_changed.connect(_on_animal_companion_changed)
	hud.gameplay_tutorial_start_requested.connect(_begin_story)
	hud.safety_extension_requested.connect(_on_safety_extension_requested)
	mission.scene_shown.connect(_on_scene)
	mission.survival_clock_updated.connect(hud.update_survival_clock)
	mission.feedback.connect(_on_feedback)
	mission.story_finished.connect(_on_story_finished)
	mission.story_failed.connect(_on_story_failed)

	world.thunder.connect(_on_thunder)
	world.wildlife_call_requested.connect(_on_wildlife_call_requested)
	world.daisy_alert_requested.connect(_on_daisy_alert_requested)
	world.survival_health_changed.connect(_on_survival_health_changed)
	world.wildlife_threat_state_changed.connect(_on_wildlife_threat_state_changed)
	world.vehicle_sound_requested.connect(_on_vehicle_sound_requested)
	world.vehicle_nearby_changed.connect(_on_vehicle_nearby_changed)
	world.impact_sound_requested.connect(_on_impact_sound_requested)
	world.water_state_changed.connect(_on_water_state_changed)
	world.endless_region_discovered.connect(_on_endless_region_discovered)
	world.combat_event.connect(_on_world_combat_event)
	GameManager.rest_cue.connect(hud.show_rest_banner)
	GameManager.safety_warning.connect(_on_safety_warning)
	GameManager.safety_lock_started.connect(_on_safety_lock_started)
	GameManager.safety_lock_expired.connect(_on_safety_lock_expired)
	GameManager.settings_changed.connect(_apply_settings)
	_apply_settings()

	world.show_setting("jungle")
	world.active = false
	hud.visible = false

	# Online account sign-in is the first screen. Offline play remains available
	# so solo operations remain playable without an internet connection.
	account_gate = load("res://scripts/AccountGate.gd").new()
	account_gate.name = "AccountGate"
	account_gate.authenticated.connect(_on_online_account_authenticated)
	account_gate.cached_profile_restored.connect(_on_cached_profile_restored)
	account_gate.play_offline_requested.connect(_on_play_offline_requested)
	account_gate.admin_account_created.connect(_on_admin_account_created)
	account_gate.power_action_completed.connect(_on_power_action_completed)
	account_gate.admin_control_completed.connect(_on_admin_control_completed)
	hud.team_requested.connect(_on_team_requested)
	hud.offline_squad_requested.connect(_on_offline_squad_requested)
	hud.marriage_requested.connect(_on_marriage_requested)
	hud.ceremony_hall_requested.connect(_on_ceremony_hall_requested)
	hud.team_mission_start_requested.connect(_on_team_mission_start_requested)
	hud.team_voice_pressed.connect(_on_team_voice_pressed)
	hud.team_voice_released.connect(_on_team_voice_released)
	hud.admin_account_create_requested.connect(_on_admin_account_create_requested)
	hud.admin_account_list_requested.connect(_on_admin_account_list_requested)
	hud.admin_account_status_requested.connect(_on_admin_account_status_requested)
	hud.power_application_requested.connect(_on_power_application_requested)
	hud.power_admin_list_requested.connect(_on_power_admin_list_requested)
	hud.power_assignment_requested.connect(_on_power_assignment_requested)
	hud.power_review_requested.connect(_on_power_review_requested)
	# Establish the guest fallback before AccountGate attempts saved-session restore.
	# A cached signed-in profile can then safely replace the guest fallback.
	_on_play_offline_requested()
	add_child(account_gate)
	_setup_location_plugin()


func _setup_location_plugin() -> void:
	if not OS.has_feature("android") or not Engine.has_singleton("KittenTTSAndroid"):
		return
	_location_plugin = Engine.get_singleton("KittenTTSAndroid")
	if _location_plugin.has_signal("location_permission_result"):
		var permission_callback := Callable(self, "_on_location_permission_result")
		if not _location_plugin.is_connected("location_permission_result", permission_callback):
			_location_plugin.connect("location_permission_result", permission_callback)
	if _location_plugin.has_signal("location_updated"):
		var location_callback := Callable(self, "_on_location_updated")
		if not _location_plugin.is_connected("location_updated", location_callback):
			_location_plugin.connect("location_updated", location_callback)


func _on_animal_companion_changed() -> void:
	if world != null:
		world.refresh_avatar()


func _on_location_requested() -> void:
	if _location_plugin == null or not _location_plugin.has_method("requestCurrentLocation"):
		hud.show_feedback("Current location is available on supported Android builds. You can continue playing without it.", false, 5.0)
		return
	_location_plugin.call("requestCurrentLocation")
	hud.show_feedback("Requesting your current location. You can deny access and continue playing normally.", true, 4.0)


func _on_location_permission_result(granted: bool) -> void:
	if not granted and hud != null:
		hud.show_feedback("Location access was not allowed. The game will continue normally, and no location is required.", false, 5.0)


func _on_location_updated(payload: String) -> void:
	if hud == null:
		return
	var parsed: Variant = JSON.parse_string(payload)
	if typeof(parsed) != TYPE_DICTIONARY or parsed.has("error"):
		hud.show_feedback("Your device could not provide a location right now. Check that Location is turned on and try again.", false, 5.0)
		return
	var latitude := snappedf(float(parsed.get("latitude", 0.0)), 0.0001)
	var longitude := snappedf(float(parsed.get("longitude", 0.0)), 0.0001)
	var accuracy := int(round(float(parsed.get("accuracy", 0.0))))
	var area := String(parsed.get("address", "")).strip_edges()
	var place_text := "Nearby area: " + area + ". " if not area.is_empty() else "The device could not identify a street or city name. " 
	hud.show_feedback(place_text + "Latitude " + str(latitude) + ", longitude " + str(longitude) + ". Accuracy is about " + str(accuracy) + " metres. This location is shown only on this phone and is not sent to online teams.", true, 12.0)


func _on_offline_squad_requested() -> void:
	if mission == null or world == null:
		return
	var account_mode := String(GameManager.settings.get("account_mode", "guest"))
	var has_signed_in_before := bool(GameManager.settings.get("offline_profile_previously_authenticated", false))
	var active_login := account_mode == "online" and account_gate != null and not account_gate.get_access_token().is_empty()
	if not has_signed_in_before or not (account_mode == "offline" or active_login):
		hud.show_feedback("Offline Squad is available only to a profile that has signed in successfully before.", false, 5.0)
		return
	_stop_team_voice()
	_offline_squad_active = true
	_team_mission_active = true
	world.set_team_mission_active(true)
	hud.close_modal()
	var player_key := String(GameManager.settings.get("offline_profile_username", "player"))
	var squad_seed := abs(hash(player_key + ":offline-squad:" + str(Time.get_ticks_msec())))
	mission.start_free_adventure(maxi(1, squad_seed), {}, false)
	hud.show_feedback("Offline Squad started. Your local companion characters will accompany you. Other real players need an internet connection.", true, 6.0)


func _on_team_requested() -> void:
	if account_gate == null or String(GameManager.settings.get("account_mode", "guest")) != "online":
		hud.show_feedback("Sign in to an online account to unlock team play.", false, 5.0)
		hud.announce_action("Team play is available after online login.")
		return
	var access_token := account_gate.get_access_token()
	if access_token.is_empty():
		hud.show_feedback("Your online session needs to be refreshed. Please sign in again.", false, 5.0)
		return
	hud.show_team_screen(access_token)


func _on_ceremony_hall_requested(kind: String) -> void:
	if not is_instance_valid(hud) or not is_instance_valid(world):
		return
	if is_instance_valid(_active_ceremony_hall):
		hud.show_feedback("A celebration hall is already open.", false, 3.0)
		return
	_active_ceremony_hall = load("res://scripts/CeremonyHall.gd").new() as CeremonyHall
	if _active_ceremony_hall == null:
		hud.show_feedback("The celebration hall could not be opened. Please try again.", false, 4.0)
		return
	_ceremony_world_was_active = world.active
	world.visible = false
	world.active = false
	hud.view_vp.add_child(_active_ceremony_hall)
	_active_ceremony_hall.begin(kind)
	_active_ceremony_hall.close_requested.connect(func():
		if is_instance_valid(_active_ceremony_hall):
			_active_ceremony_hall.queue_free()
		_active_ceremony_hall = null
		world.visible = true
		world.active = _ceremony_world_was_active
		hud.close_modal()
		hud.show_menu(false)
	)
	hud.show_ceremony_hall_controls(_active_ceremony_hall)


func _on_marriage_requested() -> void:
	if account_gate == null:
		hud.show_marriage_screen("")
		return
	hud.show_marriage_screen(account_gate.get_access_token())


func _on_team_mission_start_requested(seed: int) -> void:
	if mission == null or seed <= 0:
		return
	# Team missions use the same repeatable endless mission generator as solo play.
	_launch_team_mission(seed)


func _launch_team_mission(seed: int) -> void:
	if mission == null or seed <= 0 or account_gate == null or String(GameManager.settings.get("account_mode", "guest")) != "online" or account_gate.get_access_token().is_empty():
		if hud != null:
			hud.show_feedback("Sign in again before starting a shared team mission.", false, 5.0)
		return
	hud.close_modal()
	if team_voice != null:
		var team_id := hud.get_current_team_id()
		if not team_id.is_empty() and account_gate != null:
			team_voice.connect_to_team(team_id, account_gate.get_access_token(), GameManager.get_player_name())
		else:
			hud.show_feedback("Your team voice room could not be identified. You can still play the team mission.", false, 5.0)
	_offline_squad_active = false
	_team_mission_active = true
	world.set_team_mission_active(true)
	mission.start_free_adventure(seed, {}, false)


func _on_team_voice_ready() -> void:
	if hud != null:
		hud.set_team_voice_available(true)
		hud.set_team_voice_status("Connected. Hold the microphone button to speak; release it to mute.", true, false)


func _on_team_voice_status_changed(message: String, ready: bool, transmitting: bool) -> void:
	if hud == null:
		return
	if ready:
		hud.set_team_voice_available(true)
		hud.set_team_voice_status(message, ready, transmitting)
		hud.announce_action(message)
	elif not message.to_lower().contains("connecting"):
		hud.set_team_voice_available(false)
		hud.show_feedback(message, false, 5.0)
		hud.announce_action(message)


func _on_team_voice_pressed() -> void:
	if team_voice != null:
		team_voice.begin_transmitting()


func _on_team_voice_released() -> void:
	if team_voice != null:
		team_voice.stop_transmitting()


func _stop_team_voice() -> void:
	if team_voice != null:
		team_voice.leave_team()
	if hud != null:
		hud.set_team_voice_available(false)


func _on_password_change_requested() -> void:
	if account_gate != null:
		account_gate.open_password_change()


func _on_admin_account_list_requested() -> void:
	if account_gate != null:
		account_gate.load_admin_accounts()


func _on_admin_account_status_requested(username: String, disabled: bool) -> void:
	if account_gate != null:
		account_gate.set_account_status(username, disabled)


func _on_admin_control_completed(action: String, result: Dictionary) -> void:
	if action == "admin_list_accounts":
		hud.show_admin_account_list(result)
		return
	if result.has("error"):
		hud.show_feedback("The account access change could not be completed. Check the username and your administrator access.", false, 5.0)
	else:
		hud.show_feedback("Player access has been " + ("suspended." if bool(result.get("disabled", false)) else "restored."), true, 5.0)
		hud.show_admin_account_controls()


func _on_admin_account_create_requested(username: String, password: String, gender: String, full_name: String) -> void:
	if account_gate == null:
		hud.show_feedback("The administrator account is not ready. Please log in again.", false)
		return
	account_gate.create_family_account(username, password, gender, full_name)


func _on_admin_account_created(result: Dictionary) -> void:
	if result.has("error"):
		hud.show_feedback("The family account could not be created. Check administrator access and the account details.", false)
		return
	hud.show_feedback("Player account created. Share the username and temporary password privately with that player.", true, 6.0)
	hud.show_profile()



func _on_power_application_requested(power_id: String) -> void:
	if account_gate != null:
		account_gate.apply_for_power(power_id)


func _on_power_admin_list_requested() -> void:
	if account_gate != null:
		account_gate.load_power_admin()


func _on_power_assignment_requested(username: String, power_id: String, enabled: bool) -> void:
	if account_gate != null:
		account_gate.assign_power(username, power_id, enabled)


func _on_power_review_requested(application_id: String, username: String, power_id: String, decision: String) -> void:
	if account_gate != null:
		account_gate.review_power(application_id, username, power_id, decision)


func _on_power_action_completed(action: String, result: Dictionary) -> void:
	if action == "my_powers":
		if not bool(result.get("success", false)):
			if hud != null and hud.visible:
				hud.show_feedback("Your saved powers have been kept on this phone. Connect to the internet later to check for new assignments.", false, 6.0)
			return
		var granted: Array = []
		for entry in result.get("powers", []):
			if typeof(entry) == TYPE_DICTIONARY:
				granted.append(String(entry.get("power_id", "")))
		GameManager.set_power_entitlements(granted)
		if hud != null and hud.visible:
			hud.show_feedback("Your assigned guardian powers have been checked against your online profile.", true, 4.0)
	elif action == "apply_power":
		var application: Dictionary = result.get("application", {})
		var status := String(application.get("status", result.get("status", "pending")))
		var message := String(application.get("review_note", result.get("message", "Your power request has been received.")))
		if not bool(result.get("success", false)):
			message = "Your power request could not be checked right now. Please reconnect and try again."
			if String(result.get("error", "")) == "VERIFIED_TEAM_MISSION_REQUIRED":
				message = "Complete a team mission yourself with another signed-in player before requesting this power."
		elif status == "needs_team":
			message = "Your request is saved. First complete a team mission yourself with another signed-in player. " + message
		elif status == "eligible":
			message = "Your profile passed the team-mission check. Kuldeep's approval is still required. " + message
		if hud != null:
			hud.show_feedback(message, bool(result.get("success", false)), 7.0)
			hud.announce_action(message)
	elif action in ["admin_assign_power", "admin_review_power"]:
		if bool(result.get("success", false)):
			hud.show_feedback("The power assignment has been updated.", true, 5.0)
			account_gate.request_my_powers()
		else:
			var assignment_error := String(result.get("error", ""))
			var assignment_message := "The power assignment could not be changed. Only Kuldeep's administrator profile can assign powers."
			if assignment_error == "VERIFIED_TEAM_MISSION_REQUIRED":
				assignment_message = "This player must first complete a team mission with another signed-in player. An account alone is not enough."
			elif assignment_error == "POWER_RESERVED_FOR_KULDEEP":
				assignment_message = "Guardian Aegis Link and Nexus Surge are reserved for your own Kuldeep profile and cannot be assigned to another player."
			hud.show_feedback(assignment_message, false, 7.0)
	elif action == "admin_power_list":
		if bool(result.get("success", false)):
			hud.show_power_admin_results(result)
		else:
			hud.show_feedback("Only Kuldeep's administrator profile can review power requests.", false, 5.0)

func _on_cached_profile_restored(profile: Dictionary) -> void:
	if hud == null:
		return
	_online_profile = profile.duplicate(true)
	var username := String(profile.get("username", "")).strip_edges()
	if username.is_empty():
		return
	# A restored cached profile is still local play until the server confirms a
	# fresh session. Never let an offline save act like an online purchase ledger.
	GameManager.clear_online_session()
	GameManager.set_setting("account_mode", "offline", false)
	GameManager.set_setting("account_username", username, false)
	GameManager.set_setting("account_full_name", String(profile.get("full_name", "")), false)
	GameManager.set_setting("account_email", String(profile.get("email", "")), false)
	GameManager.set_setting("is_admin", bool(profile.get("is_admin", false)), false)
	GameManager.set_setting("is_account_manager", bool(profile.get("is_account_manager", false)), false)
	GameManager.set_setting("offline_profile_username", username.to_lower(), false)
	GameManager.set_setting("offline_profile_is_admin", bool(profile.get("is_admin", false)), false)
	GameManager.set_setting("offline_profile_previously_authenticated", bool(profile.get("previously_authenticated", false)), false)
	var character_id := String(profile.get("character_id", "")).strip_edges()
	if not character_id.is_empty():
		GameManager.set_setting("avatar", character_id, false)
	GameManager.set_setting("player_name", username, false)
	GameManager.bind_economy_to_account(username)
	world.reload_rescue_tool_loadout()
	world.reload_city_building_missions()
	GameManager.set_setting("setup_completed", true, false)
	GameManager.save_game()
	hud.set_team_access_token("")
	hud.visible = true
	world.refresh_avatar()
	hud.show_menu(false)
	var offline_team_note := " Offline Squad is also available with local companion support." if bool(profile.get("previously_authenticated", false)) else " Sign in once while connected to unlock Offline Squad."
	hud.show_feedback("Welcome back, " + username + ". Your saved profile is ready for offline Survivor Mode." + offline_team_note, true, 8.0)


func _on_online_account_authenticated(profile: Dictionary) -> void:
	if hud == null:
		return
	_online_profile = profile.duplicate(true)
	GameManager.set_setting("account_mode", "online", false)
	GameManager.set_setting("account_username", String(profile.get("username", "")), false)
	GameManager.set_setting("account_full_name", String(profile.get("full_name", "")), false)
	GameManager.set_setting("account_email", String(profile.get("email", "")), false)
	GameManager.set_setting("is_admin", bool(profile.get("is_admin", false)), false)
	GameManager.set_setting("is_account_manager", bool(profile.get("is_account_manager", false)), false)
	GameManager.set_setting("offline_profile_username", String(profile.get("username", "")).to_lower(), false)
	GameManager.set_setting("offline_profile_is_admin", bool(profile.get("is_admin", false)), false)
	GameManager.set_setting("offline_profile_previously_authenticated", true, false)
	GameManager.save_game()
	account_gate.request_my_powers()
	hud.set_team_access_token(account_gate.get_access_token())
	hud.send_presence_ping()
	hud.visible = true
	var username := String(profile.get("username", "Ranger"))
	var profile_character := String(profile.get("character_id", GameManager.settings.get("avatar", "kuldeep")))
	if username.to_lower() == "kuldeep":
		profile_character = "kuldeep"
	GameManager.set_setting("player_name", username, false)
	GameManager.set_setting("avatar", profile_character, false)
	GameManager.bind_economy_to_account(username)
	world.reload_rescue_tool_loadout()
	world.reload_city_building_missions()
	var member_identity := (username + " " + String(profile.get("full_name", ""))).to_lower()
	var assigned_animal := String(profile.get("animal_companion", ""))
	if assigned_animal.is_empty():
		if member_identity.contains("kavya") or profile_character.to_lower() == "kavya":
			assigned_animal = "aira"
		elif member_identity.contains("kavyanshu"):
			assigned_animal = "kavyanshu_german_shepherd"
	GameManager.set_setting("animal_owner", username.to_lower(), false)
	GameManager.set_setting("animal_companion", assigned_animal, false)
	GameManager.set_setting("animal_choice_set", not assigned_animal.is_empty(), false)
	GameManager.set_setting("setup_completed", true, false)
	GameManager.save_game()
	world.refresh_avatar()
	hud.show_menu(false)
	var character_data := GameManager.get_avatar_data(profile_character)
	var character_name := String(character_data.get("name", profile_character))
	var badge_label := String(profile.get("badge_label", "Player"))
	hud.show_feedback("Welcome, " + username + ". " + badge_label + ". Your character is " + character_name + ".", true, 4.0)
	if GameManager.get_safety_remaining() > 0:
		hud.show_safety_break()


func _on_play_offline_requested() -> void:
	_stop_team_voice()
	_offline_squad_active = false
	_team_mission_active = false
	if world != null:
		world.set_team_mission_active(false)
	if hud == null:
		return
	GameManager.set_setting("account_mode", "guest", false)
	GameManager.set_setting("account_username", "Guest", false)
	GameManager.bind_economy_to_account("guest")
	world.reload_rescue_tool_loadout()
	world.reload_city_building_missions()
	GameManager.set_setting("account_full_name", "", false)
	GameManager.set_setting("account_email", "", false)
	GameManager.set_setting("is_admin", false, false)
	GameManager.set_setting("is_account_manager", false, false)
	# Never carry privileged identity or power grants into Guest Mode.
	# Device-local saves are not a trusted source of authorization.
	# Keep the last signed-in profile and downloaded powers on this device.
	# Guest mode will not use them unless that same account is restored.
	GameManager.save_game()
	hud.set_team_access_token("")
	hud.visible = true
	if bool(GameManager.settings.get("setup_completed", false)):
		if GameManager.has_selected_avatar():
			hud.show_menu(false)
		else:
			hud.show_avatar_setup(true)
	else:
		hud.show_accessibility_setup()
	var offline_powers := GameManager.get_power_entitlement_ids()
	var offline_message := "Solo operations, wildlife, exploration and local progress work offline. Team invitations and shared missions need an internet connection."
	if not offline_powers.is_empty():
		offline_message += " Your previously verified guardian powers are also available for this saved profile."
	hud.show_feedback(offline_message, true, 7.0)
	if GameManager.get_safety_remaining() > 0:
		hud.show_safety_break()


func _on_profile_login_requested() -> void:
	if account_gate != null:
		account_gate.open_gate()


func _on_profile_guest_requested() -> void:
	if account_gate != null:
		account_gate.continue_as_guest()


func _on_profile_completion_requested() -> void:
	if account_gate == null:
		return
	if _online_profile.is_empty() or String(GameManager.settings.get("account_mode", "guest")) != "online":
		hud.show_feedback("Log in to an online account to complete its profile. Guest details stay on this phone.", true, 4.0)
		return
	account_gate.open_profile_completion(_online_profile)


func _on_performance_profile_changed(profile: String, message: String) -> void:
	if world != null:
		world.set_performance_profile(profile)
	if hud != null:
		hud.set_performance_profile(profile)
	if hud != null and mission != null and mission.active and not mission.paused:
		hud.show_feedback(message, true, 4.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and hud != null:
		hud.handle_system_back()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		_application_paused = true
		if performance_governor != null:
			performance_governor.set_app_active(false)
		if team_voice != null:
			team_voice.stop_transmitting()
		audio.stop_ambience()
		if kitten_tts != null:
			kitten_tts.stop()
		live_announcer.set_paused(true)
		if mission != null:
			mission.paused = true
		world.active = false
		GameManager.set_clock_running(false)
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_application_paused = false
		if performance_governor != null:
			performance_governor.set_app_active(true)
		var still_blocked := hud != null and hud._blocked
		live_announcer.set_paused(still_blocked)
		if mission != null:
			mission.paused = still_blocked
		world.active = not still_blocked and mission != null and mission.active
		GameManager.set_clock_running(not still_blocked and mission != null and mission.active)
		if mission != null and mission.active and not still_blocked:
			audio.begin_gameplay()
			if not _current_scene_info.is_empty():
				audio.set_ambience(world.current, String(_current_scene_info.get("text", "")))


func _show_native_accessibility_setup() -> bool:
	if not OS.has_feature("android") or not Engine.has_singleton("KittenTTSAndroid"):
		return false
	_native_accessibility_plugin = Engine.get_singleton("KittenTTSAndroid")
	if not _native_accessibility_plugin.has_method("showAccessibilitySetup"):
		return false
	if _native_accessibility_plugin.has_signal("accessibility_setup_completed"):
		var callback := Callable(self, "_on_native_accessibility_setup_completed")
		if not _native_accessibility_plugin.is_connected("accessibility_setup_completed", callback):
			_native_accessibility_plugin.connect("accessibility_setup_completed", callback)
	hud.hide_all_panels()
	_native_accessibility_plugin.call("showAccessibilitySetup",
		String(GameManager.settings.get("player_name", "")),
		GameManager.get_avatar_gender(),
		bool(GameManager.settings.get("accessibility_enabled", false)) and bool(GameManager.settings.get("voice_enabled", false)))
	return true


func _on_native_accessibility_setup_completed(player_name: String, avatar: String, screen_reader_enabled: bool) -> void:
	GameManager.set_setting("player_name", player_name.strip_edges(), false)
	GameManager.set_setting("avatar", "arjun", false)
	GameManager.complete_accessibility_setup(screen_reader_enabled, screen_reader_enabled)
	GameManager.save_game()
	hud.close_modal()
	hud.show_menu(false)
	world.refresh_avatar()
	hud.show_feedback("Your profile is ready. " + ("Screen Reader Mode is enabled." if screen_reader_enabled else "Screen Reader Mode is off."), true)


func _exit_game() -> void:
	_stop_team_voice()
	GameManager.save_game()
	get_tree().quit()


func _apply_settings() -> void:
	audio.volume = float(GameManager.settings["volume"])
	audio.set_enabled(bool(GameManager.settings["sound"]))
	world.reduce_motion = bool(GameManager.settings.get("reduce_motion", true))
	if not bool(GameManager.settings.get("live_narration_enabled", true)):
		if kitten_tts != null:
			kitten_tts.stop()
		# Stop an already-playing system-voice story line as soon as the option is turned off.
		DisplayServer.tts_stop()


func _on_narration_requested(text: String, voice_role: String, speed: float) -> void:
	if world != null:
		world.animate_dialogue(maxf(1.0, float(text.length()) / 13.0 / maxf(0.6, speed)))
	if not bool(GameManager.settings.get("live_narration_enabled", true)):
		return
	# Story character voices must work in ordinary gameplay too; they are
	# separate from the optional spoken screen-reader controls.
	_last_narration_text = text
	# Prefer offline Kitten speech for English. Hindi dialogue uses the
	# installed Hindi phone voice because the bundled Kitten frontend is English-only.
	var contains_devanagari := false
	for char_index in range(text.length()):
		var codepoint := text.unicode_at(char_index)
		if codepoint >= 0x0900 and codepoint <= 0x097F:
			contains_devanagari = true
			break
	var accepted := false
	if not contains_devanagari and kitten_tts != null:
		accepted = kitten_tts.speak(text, voice_role, speed)
	if not accepted and hud != null:
		hud.speak_story_narration(text)


func _on_tts_unavailable() -> void:
	if hud != null and not _last_narration_text.is_empty():
		hud.speak_story_narration(_last_narration_text)


func _on_tts_model_failed(_message: String) -> void:
	if hud != null and not _last_narration_text.is_empty():
		hud.speak_story_narration(_last_narration_text)


func _on_tts_speech_failed(_message: String) -> void:
	if hud != null and not _last_narration_text.is_empty():
		hud.speak_story_narration(_last_narration_text)


func _on_accessibility_sound_requested(sound_name: String) -> void:
	if bool(GameManager.settings.get("sound", true)):
		audio.play_cue(sound_name)
	if sound_name == "focus" or not bool(GameManager.settings.get("vibration", true)):
		return
	var warning_cue := sound_name in ["warning", "danger", "blocked", "combat_hit"]
	var vibration_enabled := bool(GameManager.settings.get("warning_vibration", true)) if warning_cue else bool(GameManager.settings.get("action_vibration", true))
	if vibration_enabled and OS.has_feature("mobile"):
		Input.vibrate_handheld(35 if warning_cue else 20)


func _on_action_prompt_changed(paused: bool) -> void:
	if mission == null:
		return
	var should_pause := paused or _application_paused or (hud != null and hud._blocked)
	mission.paused = should_pause
	if world != null:
		world.active = not should_pause and mission.active
	GameManager.set_clock_running(not should_pause and mission.active)


func _on_movement_axis_changed(direction: Vector2) -> void:
	_mobile_move_axis = direction.limit_length(1.0)
	_mobile_move_elapsed = 0.38 if _mobile_move_axis != Vector2.ZERO else 0.0


func _on_jump_requested() -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active or _swim_action_busy:
		return
	var report := world.jump_player()
	if report.to_lower().contains("jumped"):
		mission.register_mission_action("jump")
	if world.last_move_succeeded:
		audio.play_cue("splash")
	hud.show_feedback(report, world.last_move_succeeded, 2.5)
	hud.announce_action(report)


func _on_rescue_requested() -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active or _swim_action_busy:
		return
	if mission.current_scene_id() not in ["c20", "s_rescue_plan"]:
		hud.speak("The rescue line is available only when a rescue volunteer is waiting at the marked rescue point.", true)
		return
	if not world.is_at_mission_site():
		hud.speak("Reach the marked rescue point before throwing the rescue line.", true)
		return
	_swim_action_busy = true
	mission.paused = true
	audio.play_cue("choice")
	hud.speak("Rescue line thrown from firm ground. Pulling the volunteer to the marked safe point. Stay on firm ground.", true)
	var rescue_completed: bool = await world.animate_bank_rescue()
	mission.paused = false
	_swim_action_busy = false
	if rescue_completed and mission.register_mission_action("rescue"):
		GameManager.record_rescue_completed()
		audio.play_cue("rescue_success")
		mission.choose_safest_option()
	elif not rescue_completed:
		hud.speak("The rescue could not be completed. Return to the marked rescue point and try again.", true)



func _show_world_action_result(result: Dictionary, sound_name: String = "choice") -> void:
	var success := bool(result.get("success", false))
	if success:
		audio.play_cue(sound_name)
	elif bool(GameManager.settings.get("vibration", true)) and bool(GameManager.settings.get("warning_vibration", true)) and OS.has_feature("mobile"):
		Input.vibrate_handheld(35)
	var message := String(result.get("message", "The action is complete."))
	hud.show_feedback(message, success, 4.0)
	hud.announce_action(message)


func _on_pickup_requested() -> void:
	if world == null or not mission.active or hud._blocked or hud._decision_active or mission.paused or _swim_action_busy:
		return
	var result := world.collect_nearby_item()
	if bool(result.get("success", false)):
		mission.register_mission_action("pickup")
	_show_world_action_result(result, "choice")


func _on_equip_requested() -> void:
	if world == null or not mission.active or hud._blocked or hud._decision_active or mission.paused or _swim_action_busy:
		return
	_show_world_action_result(world.pickup_nearby_weapon(), "open")



func _on_attack_requested() -> void:
	if world == null or not mission.active or hud._blocked or hud._decision_active or mission.paused or _swim_action_busy:
		return
	var result := world.attack_nearby_bandit()
	if bool(result.get("success", false)) and bool(result.get("hostile_person", false)) and bool(result.get("encounter_complete", false)):
		mission.register_mission_action("attack")
	_show_world_action_result(result, "web_shot")

func _on_vehicle_travel_requested() -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active or mission.paused:
		return
	var actions := world.get_contextual_actions()
	var result: Dictionary
	if bool(actions.get("vehicle_workshop", false)):
		result = world.service_nearby_vehicle()
		if bool(result.get("success", false)) and bool(result.get("action_performed", false)) and mission.required_action_for_current_scene() == "repair":
			mission.register_mission_action("service")
	else:
		result = world.use_nearby_vehicle()
	_show_world_action_result(result, "choice" if bool(result.get("success", false)) else "warning")


func _on_building_requested() -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active or mission.paused:
		return
	var result := world.use_building_door()
	_show_world_action_result(result, "discovery")


func _on_station_service_requested(service_id: String) -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active or mission.paused:
		return
	var result := world.perform_station_service(service_id)
	if bool(result.get("success", false)) and service_id == "shop_counter":
		hud.show_field_supply_shop(world.get_active_shop_stock(), true)
		hud.announce_action("Shop checkout opened. Available shelf stock is shown. Choose supplies and confirm the quantity.")
		return
	if bool(result.get("success", false)) and service_id in ["building_handoff", "building_delivery"] and mission.required_action_for_current_scene() in ["repair", "construction", "engineering", "delivery"]:
		# These reusable field-work tasks count only after the actual work and
		# the final entrance hand-off have both succeeded.
		mission.register_mission_action("service")
	_show_world_action_result(result, "choice" if bool(result.get("success", false)) else "warning")


func _on_guardian_power_requested() -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active or mission.paused or _swim_action_busy:
		return
	if String(GameManager.settings.get("account_mode", "guest")).to_lower() != "online":
		var account_message := "Advanced hero abilities are reserved for invited player accounts. Guest Mode keeps the basic adventure available."
		hud.show_feedback(account_message, false, 5.0)
		hud.announce_action(account_message)
		return
	var power_level := maxi(1, GameManager.get_survival_level())
	if mission.story_index >= 0:
		power_level = maxi(power_level, mission.story_index + 1)
	var active_scene := mission.current_scene_id()
	var verdant_power_levels := {"vg1":1,"vg2":1,"vg3":2,"vg4":3,"vg5":4,"vg6":5,"vg7":5,"vg8":5}
	if verdant_power_levels.has(active_scene):
		power_level = int(verdant_power_levels[active_scene])
	var selected_hero := String(GameManager.settings.get("avatar", "kuldeep")).to_lower()
	var selected_power := GameManager.get_selected_power()
	var result: Dictionary
	if not selected_power.is_empty():
		result = await world.activate_exclusive_power(selected_power, selected_hero)
	else:
		result = world.activate_guardian_power(power_level, GameManager.has_niharika_guardian_access(), selected_hero)
	var message := String(result.get("message", "Guardian Power is unavailable."))
	var power_name := String(result.get("name", ""))
	if not bool(result.get("success", false)):
		audio.play_cue("warning")
	elif not selected_power.is_empty():
		var power_sound_map := {
			"verdant_rift": "verdant_rift",
			"guardian_pulse": "guardian_pulse",
			"chrono_veil": "chrono_veil",
			"nature_bind": "nature_bind",
			"aegis_link": "aegis_link",
			"skybreak_flight": "skybreak_flight",
			"rescue_beacon": "rescue_beacon",
			"nexus_surge": "nexus_surge",
			"guardian_teleport": "web_shot",
			"embercraft": "discovery"
		}
		audio.play_cue(String(power_sound_map.get(selected_power, "discovery")))
	elif power_name in ["Web Swing", "Super Jump", "Wall Climb", "Guardian Flight"]:
		audio.play_cue("web_swing")
	elif power_name == "Web Shot" or power_name == "Web Trap" or power_name == "Rescue Teleport":
		audio.play_cue("web_shot")
	elif power_name.begins_with("Fairy") or power_name in ["Starlight Dash", "Royal Aegis", "Moonbeam Leap", "Queen's Radiance"]:
		audio.play_cue("fairy_magic")
	else:
		audio.play_cue("discovery")
	hud.show_feedback(message, bool(result.get("success", false)), 4.5)
	hud.announce_action(message)


func _on_contextual_profile_power_requested(power_id: String) -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active or mission.paused or _swim_action_busy:
		return
	if String(GameManager.settings.get("account_mode", "guest")).to_lower() != "online":
		var account_message := "Sign in with an invited special profile to use flight, teleport and signal-fire abilities. Guest Mode keeps the basic adventure available."
		hud.show_feedback(account_message, false, 5.0)
		hud.announce_action(account_message)
		return
	var avatar_id := String(GameManager.settings.get("avatar", "kuldeep")).to_lower()
	if power_id == "skybreak_flight":
		audio.play_cue("flight_launch")
	elif power_id == "guardian_teleport":
		audio.play_cue("verdant_rift")
	var result: Dictionary = await world.activate_profile_context_power(power_id, avatar_id)
	if bool(result.get("success", false)):
		# Teleport returns only after its checked destination is reached.
		# Flight is registered later, after landing at the mission marker.
		if power_id == "guardian_teleport":
			mission.register_mission_action("teleport")
		if power_id == "skybreak_flight":
			audio.play_cue("soft_landing")
		elif power_id == "guardian_teleport":
			audio.play_cue("teleport_arrive")
		elif power_id == "embercraft":
			audio.play_cue("kavya_flame" if avatar_id == "kavya" else "fire_ignite")
			audio.set_fire_active(true)
	else:
		audio.play_cue("warning")
	var message := String(result.get("message", "That action is not available here."))
	hud.show_feedback(message, bool(result.get("success", false)), 5.0)
	hud.announce_action(message)



func _on_fire_requested() -> void:
	if world == null or not mission.active or hud._blocked or hud._decision_active or mission.paused or _swim_action_busy:
		return
	var result := world.fire_at_bandit()
	if bool(result.get("success", false)) and bool(result.get("hostile_person", false)) and bool(result.get("encounter_complete", false)):
		mission.register_mission_action("fire")
	_show_world_action_result(result, String(result.get("sound", "warning_soft")))

func _on_weapon_cycle_requested() -> void:
	if world == null or not mission.active or hud._blocked or hud._decision_active or mission.paused or _swim_action_busy:
		return
	_show_world_action_result(world.cycle_weapon(), "click")


func _on_nearby_shops_requested() -> void:
	if world == null or hud == null:
		return
	var shops := world.get_nearby_shop_directory()
	hud.show_nearby_shops(shops)
	if shops.is_empty():
		hud.announce_action("No supported city shops are nearby. Travel into the city district and try again.")
	else:
		var nearest: Dictionary = shops[0]
		hud.announce_action("Nearest shop: " + String(nearest.get("name", "City shop")) + ", " + String(nearest.get("direction", "nearby")) + ", " + str(int(nearest.get("distance", 0))) + " metres away. Enter the building and approach its checkout counter.")


func _on_weapon_loadout_requested() -> void:
	if world == null or hud == null:
		return
	hud.show_field_loadout(world.get_weapon_loadout())


func _on_weapon_select_requested(weapon_name: String) -> void:
	if world == null or hud == null:
		return
	var result := world.select_weapon(weapon_name)
	hud.show_field_loadout(world.get_weapon_loadout())
	hud.announce_action(String(result.get("message", "Field loadout updated.")))


func _on_eat_requested() -> void:
	if world == null or not mission.active or hud._blocked or hud._decision_active or mission.paused or _swim_action_busy:
		return
	var result := world.use_food()
	if bool(result.get("success", false)):
		mission.register_mission_action("eat")
	_show_world_action_result(result, "choice")


func _on_drink_requested() -> void:
	if world == null or not mission.active or hud._blocked or hud._decision_active or mission.paused or _swim_action_busy:
		return
	var result := world.drink_clean_water()
	if bool(result.get("success", false)):
		mission.register_mission_action("drink")
	_show_world_action_result(result, "water")


func _on_rest_requested() -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active or mission.paused or _swim_action_busy:
		return
	var result := world.rest_at_safe_camp()
	if bool(result.get("success", false)):
		mission.register_mission_action("rest")
	_show_world_action_result(result, "choice")


func _on_inventory_item_use_requested(item_id: String) -> void:
	if hud == null or world == null or hud._decision_active or mission == null or not mission.active or mission.paused:
		return
	var catalogue_item := NightriftEconomy.shop_item(item_id)
	var item_effect := String(catalogue_item.get("use", ""))
	if item_effect in ["weapon_unlock", "ammo"]:
		var tool_result: Dictionary = GameManager.use_shop_item(item_id)
		if bool(tool_result.get("success", false)):
			world.reload_rescue_tool_loadout()
	world.reload_city_building_missions()
		hud.close_modal()
		_show_world_action_result(tool_result, "choice")
		if bool(tool_result.get("success", false)):
			hud.show_field_loadout(world.get_weapon_loadout())
		return
	if item_effect == "vehicle_repair":
		hud.close_modal()
		hud.show_feedback("Take this repair supply to the Vehicle Workshop in the city and choose SERVICE VEHICLE.", true, 5.0)
		hud.announce_action(String(catalogue_item.get("name", "Repair supply")) + " is reserved for a damaged vehicle at the city Vehicle Workshop.")
		return
	if world == null or not world.can_use_purchased_supply(item_id):
		hud.close_modal()
		hud.show_feedback("You do not need this supply right now.", false, 4.0)
		hud.announce_action("This supply is not needed at the moment. It remains in your field bag.")
		return
	var purchase_use: Dictionary = GameManager.use_shop_item(item_id)
	if not bool(purchase_use.get("success", false)):
		hud.close_modal()
		_show_world_action_result(purchase_use, "choice")
		return
	var world_result: Dictionary = world.apply_purchased_supply(item_id)
	hud.close_modal()
	_show_world_action_result(world_result, "choice")


func _on_shop_purchase_requested(item_id: String, quantity: int = 1) -> void:
	if hud == null or world == null:
		return
	if String(world.current).to_lower() != "city":
		hud.show_feedback("Travel to the city before buying field supplies.", false, 4.5)
		hud.announce_action("The supply shop is available in the city. Your credits have not been used.")
		return
	if not world.has_active_shop_stock(item_id, quantity):
		hud.show_feedback("This store does not have enough of that item in stock. Check another shop or choose a smaller quantity.", false, 4.5)
		hud.announce_action("That item is unavailable in this store. Your credits have not been used.")
		return
	if not world.consume_active_shop_stock(item_id, quantity):
		hud.show_feedback("The store stock could not be updated. No purchase was made and your credits were not used.", false, 4.5)
		hud.announce_action("Purchase cancelled. Your credits have not been used.")
		return
	var result: Dictionary = GameManager.purchase_shop_item(item_id, quantity)
	if bool(result.get("success", false)):
		audio.play_cue("choice")
		hud.show_field_supply_shop(world.get_active_shop_stock(), true)
		hud.announce_action(String(result.get("message", "Supply purchased.")) + " Store stock updated. Remaining credits: " + str(GameManager.wallet_cash) + ".")
	else:
		world.restore_active_shop_stock(item_id, quantity)
		hud.show_feedback(String(result.get("message", "Purchase unavailable.")), false, 4.5)
		hud.announce_action(String(result.get("message", "Purchase unavailable.")))


func _on_world_combat_event(message: String, sound_name: String) -> void:
	if audio != null:
		audio.play_cue(sound_name)
	if hud != null:
		hud.show_feedback(message, false, 2.8)
		hud.announce_action(message)


func _on_weapon_requested() -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active or _swim_action_busy:
		return
	var result: Dictionary = world.activate_wildlife_deterrent()
	audio.play_cue("warning")
	var message := String(result.get("message", "The wildlife deterrent is ready."))
	if bool(result.get("hit", false)):
		var progress: Dictionary = GameManager.award_survival_points(35)
		message += " 35 survival points earned. Survival Level " + str(progress.get("level", 1)) + "."
		if bool(progress.get("level_up", false)):
			message += " New Survival Level unlocked!"
	hud.show_feedback(message, bool(result.get("hit", false)), 4.5)
	hud.announce_action(message)


func _on_camera_view_requested() -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active:
		return
	hud.speak(world.cycle_camera_view(), true)


func _on_mission_guide_requested() -> void:
	if world == null or mission == null or not mission.active or hud._blocked:
		return
	var objective := String(_current_scene_info.get("objective", "Follow the marked route and complete the current field operation.")).strip_edges()
	var route := world.describe_mission_route()
	var site_guidance := world.get_mission_site_guidance() if world != null else ""
	var nearby := world.describe_priority_surroundings()
	if not nearby.is_empty():
		route += " Nearby guidance: " + nearby
	if hud._decision_active:
		hud.announce_action("Mission choices are open. Use a two-finger swipe in the upper swipe area to move focus. Touch an option to hear its name, then double tap it to confirm.")
		return
	hud.announce_action("Mission guide. " + mission.status_text() + ". Current task: " + objective + ". Mission location: " + site_guidance + ". Route guidance: " + route + ". Use the upper swipe area to move or browse controls. Touch action buttons and double tap to activate them.")


func _on_teleport_room_requested() -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active:
		return
	if world.is_free_vehicle_mode_active():
		hud.announce_action("Leave the vehicle challenge before retracing your route.")
		return
	hud.announce_action("Retracing your actual travelled route. The game will not skip the mission or move you directly to a safe point.")
	var report: String = await world.retrace_travelled_route()
	_recent_blocked_moves = 0
	if world.last_move_succeeded:
		audio.play_movement_step("dirt", "walk")
	if hud != null:
		hud.show_feedback(report, world.last_move_succeeded, 6.0)
		hud.announce_action(report)


func _on_teleport_back_requested() -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active:
		return
	var report: String = await world.return_from_teleport()
	if world.last_move_succeeded:
		audio.play_cue("teleport_arrive")
	hud.show_feedback(report, world.last_move_succeeded, 5.0)
	hud.announce_action(report)


func _on_inspect_requested() -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active:
		return
	if not world.is_at_mission_site():
		var guidance := world.get_mission_site_guidance()
		hud.show_site_hint(guidance, 3.2)
		hud.announce_action(guidance)
		return
	# Search, observation and field-survey tasks require a real inspection at
	# the mission site before the player can choose how to proceed.
	var required_action := mission.required_action_for_current_scene()
	if required_action == "delivery":
		# Reaching the hand-off marker is not enough: the player must first
		# collect a real supply crate and then return to this destination.
		if not world.has_recovered_delivery_supply():
			var delivery_hint := "Collect a marked supply crate with the Collect control, then return to this destination for the hand-off."
			hud.show_feedback(delivery_hint, false, 5.0)
			hud.announce_action(delivery_hint)
			return
		if mission.register_mission_action("delivery"):
			world.consume_delivery_supply_for_handoff()
	elif required_action in ["search", "observation", "wildlife", "exploration", "evacuation", "interact", "companion", "plant", "cave", "storm", "community", "engineering"]:
		mission.register_mission_action("inspect")
	# Choices open only at the physical site. The world pauses until a choice is made.
	hud.open_action_prompt()


func _on_movement_requested(direction: Vector2) -> void:
	if world == null or mission == null or not mission.active or hud._blocked or hud._decision_active or _swim_action_busy:
		return
	# Keep single-tap movement responsive in spoken mode; ordinary movement
	# does not need a long spoken report after every step.
	var reader_mode := _system_screen_reader_active or (hud != null and hud._screen_reader_active())
	var move_scale := 0.85 if reader_mode else 1.0
	var report := world.move_with_direction(direction, move_scale)
	if world.last_move_succeeded:
		_recent_blocked_moves = 0
	else:
		_recent_blocked_moves += 1
		if _recent_blocked_moves == 2:
			var route_hint := world.get_mission_site_guidance()
			hud.show_feedback("Route guidance. " + route_hint, false, 4.0)
			hud.announce_action("Route guidance. " + route_hint)
		if _recent_blocked_moves >= 3:
			var recovery_report: String = await world.use_teleport_room(true)
			_recent_blocked_moves = 0
			audio.play_cue("teleport_arrive")
			hud.show_feedback("Path recovery. " + recovery_report, true, 6.0)
			hud.announce_action("Path recovery. " + recovery_report)
			return
	var region_changed := world.consume_endless_region_change()
	if world.last_move_succeeded:
		if report.to_lower().contains("jumped") or report.to_lower().contains("crossed the river"):
			audio.play_cue("splash")
		else:
			audio.play_movement_step(world.get_footstep_surface(), "walk")
	hud.show_feedback(report, world.last_move_succeeded, 1.5)
	if not region_changed and not reader_mode:
		hud.announce_action(report)


func _on_avatar_selected(_value: String) -> void:
	world.refresh_avatar()
	hud.show_feedback("Your ranger is ready. Welcome to the Guardian journey, " + GameManager.get_player_name() + ".", true)


func _start_story(index: int) -> void:
	if GameManager.get_safety_remaining() > 0:
		hud.show_safety_break()
		return
	# Starting a level always enters gameplay immediately. Tutorials are optional
	# and are opened only from their dedicated main-menu buttons.
	_begin_story(index)


func _begin_story(index: int) -> void:
	if GameManager.get_safety_remaining() > 0:
		hud.show_safety_break()
		return
	# Local play is deliberately restricted to the self-contained Survivor mode.
	# Its daily mission allowance is recorded in the local save, never shared.
	var offline_survivor := GameManager.is_offline_survivor_mode()
	if offline_survivor and not GameManager.can_start_offline_survivor_mission():
		var limit_message := "Today's five offline Survivor missions are complete. Your next set will be available tomorrow."
		hud.show_feedback(limit_message, false, 6.0)
		hud.announce_action(limit_message)
		return
	# Vehicle free-roam and every other mode remain online-only.
	var activity_index := -3 if offline_survivor else (index if index in [-4, -5, -6] else -3)
	_launch_story(activity_index)
	if offline_survivor and mission != null and mission.active:
		GameManager.record_offline_survivor_mission_start()


func _launch_story(index: int) -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_ORIENTATION):
		var reader_active := bool(GameManager.settings.get("accessibility_enabled", false))
		var keep_portrait := reader_active or bool(GameManager.settings.get("gameplay_portrait_mode", false))
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT if keep_portrait else DisplayServer.SCREEN_LANDSCAPE)
	if GameManager.get_safety_remaining() > 0:
		hud.show_safety_break()
		return
	hud.hide_all_panels()
	if not bool(GameManager.settings.get("gameplay_tutorial_seen", false)):
		GameManager.set_setting("gameplay_tutorial_seen", true)
	hud.set_in_story(true)
	world.active = true
	audio.begin_gameplay()
	audio.play_cue("open")
	audio.play_cue("mission_alert")
	if index < 0:
		world.reset_survival_state()
		var seed_value := 0
		if index == -2:
			seed_value = Time.get_date_string_from_system().hash()
		elif index == -3:
			seed_value = int(Time.get_unix_time_from_system()) ^ 0x51A7
		world.begin_endless_exploration()
		if index in [-4, -5, -6]:
			_free_vehicle_finish_announced = false
			_last_vehicle_checkpoint = 0
			var vehicle_kind := "car" if index == -4 else ("bike" if index == -5 else "aircraft")
			var vehicle_result: Dictionary = world.begin_free_vehicle_mode(vehicle_kind)
			hud.announce_action(String(vehicle_result.get("message", "Free vehicle activity is ready.")))
			if not bool(vehicle_result.get("success", false)):
				hud.show_feedback(String(vehicle_result.get("message", "Vehicle activity could not start.")), false, 5.0)
		var current_region := world.get_current_endless_region()
		mission.start_free_adventure(seed_value, current_region)
		_on_endless_region_discovered(world.get_current_endless_region())
		world.consume_endless_region_change()
	else:
		# Compatibility fallback: every non-vehicle activity is an endless mission.
		world.begin_endless_exploration()
		mission.start_free_adventure(0, world.get_current_endless_region())


func _on_choice(index: int) -> void:
	if _swim_action_busy:
		return
	if world == null or mission == null or not world.is_at_mission_site():
		if world != null:
			var location_hint := world.get_mission_site_guidance()
			hud.show_site_hint(location_hint, 3.2)
			hud.announce_action("Reach the mission location before choosing an option. " + location_hint)
		return
	var required_travel := String(_current_scene_info.get("required_travel_mode", "walk"))
	if required_travel == "vehicle" and not world.is_boarded_vehicle_active():
		hud.show_feedback("This mission requires a vehicle. Board a nearby ranger vehicle and drive to the gold marker.", false, 5.0)
		hud.announce_action("Vehicle required. Board a nearby ranger vehicle and drive to the gold mission marker.")
		return
	if required_travel == "vehicle" and mission.required_action_for_current_scene() == "vehicle" and not mission.is_required_action_complete():
		hud.show_feedback("Drive the vehicle along the route for a few seconds before choosing to continue.", false, 5.0)
		hud.announce_action("Driving task incomplete. Stay in the vehicle and drive along the marked route.")
		return
	if required_travel == "teleport" and not world.has_completed_scene_teleport():
		hud.show_feedback("This mission requires the authorised Guardian teleport. Use it to reach the marked landing point.", false, 5.0)
		hud.announce_action("Teleport required. Use your authorised Guardian teleport to reach the marked landing point.")
		return
	if required_travel == "aircraft" and not world.has_completed_mission_airlift():
		hud.show_feedback("This mission requires the rescue aircraft. Wait for it and use the vehicle action when it reaches the landing route.", false, 5.0)
		hud.announce_action("Aircraft required. Wait for the rescue aircraft and use the vehicle action to take the airlift to the marked landing point.")
		return
	if mission.required_action_for_current_scene() == "swim" and not mission.is_required_action_complete():
		hud.show_feedback("Enter the water and use the movement control to swim to the far-bank marker. The crossing is not automatic.", false, 5.0)
		hud.announce_action("Swimming required. Use the movement control in the water and reach the far bank.")
		return
	# Interact pauses the world while choices are open. Release the pause before
	# applying the selected choice; MissionController.choose() rejects paused input.
	mission.paused = false
	world.active = mission.active and not hud._blocked and not _application_paused
	mission.choose(index)


func _on_scene(info: Dictionary) -> void:
	if audio != null:
		audio.set_fire_active(false)
	_auto_prompt_scene_id = ""
	_action_prompt_scene_id = ""
	var scene_id := String(info.get("scene_id", ""))
	_mission_sprint_elapsed = 0.0
	_mission_vehicle_elapsed = 0.0
	var field_challenge := String(info.get("field_challenge", ""))
	var learning_card := String(info.get("learning_card", ""))
	if scene_id == "s1" and int(info.get("estimated_minutes", 0)) > 0:
		info["text"] = String(info.get("text", "")) + " This is a short expedition designed for about " + str(int(info.get("estimated_minutes", 12))) + " minutes. You can stop whenever you need; completed expedition results are recorded."
	if scene_id == "s2_bonus" and not field_challenge.is_empty():
		info["text"] = String(info.get("text", "")) + " Optional field challenge: " + field_challenge
	if scene_id in ["s5", "s7"] and not learning_card.is_empty():
		info["text"] = String(info.get("text", "")) + " Field lesson: " + learning_card
	if scene_id in ["s5", "s7"]:
		var completion_prompt := String(info.get("completion_prompt", ""))
		if not completion_prompt.is_empty():
			info["text"] = String(info.get("text", "")) + " " + completion_prompt
	var animal_owner := String(GameManager.settings.get("animal_owner", "")).to_lower()
	var animal_id := String(GameManager.settings.get("animal_companion", ""))
	if animal_id == "aira" and (animal_owner == "kavya" or String(GameManager.settings.get("avatar", "")).to_lower() == "kavya"):
		info["text"] = String(info.get("text", "")) + " Arrow, Kavya's stylish cat companion and Trail Scout, pads beside her, watches the path and gives an early warning when danger approaches."
	elif animal_owner == "kavyanshu" and animal_id == "kavyanshu_german_shepherd":
		info["text"] = String(info.get("text", "")) + " Kavyanshu's German Shepherd stays close, scans the forest trail and warns the team when a dangerous creature approaches."
	elif animal_id == "aira":
		info["text"] = String(info.get("text", "")) + " Arrow, your chosen cat companion, follows the trail and watches for nearby danger."
	elif animal_id == "kavyanshu_german_shepherd":
		info["text"] = String(info.get("text", "")) + " Your German Shepherd companion follows close by, scans the trail and warns you about danger."
	elif animal_id != "":
		var companion_names := {"labrador": "Labrador Retriever", "golden_retriever": "Golden Retriever", "red_fox": "Red Fox Scout", "owl": "Owl Scout", "pony": "Pony"}
		info["text"] = String(info.get("text", "")) + " Your " + String(companion_names.get(animal_id, "animal")) + " companion follows the route and helps you stay aware of the forest."
	var is_kuldeep_profile := GameManager.has_niharika_companion()
	info["text"] = String(info.get("text", "")) + " Kavyanshu is your trusted human field teammate. He coordinates the radio, supplies and rescue team. His German Shepherd Daisy stays with the group, listens for movement and gives an early warning."
	if is_kuldeep_profile:
		info["text"] = String(info.get("text", "")) + " Your guardian companion remains beside you as your protector and assistant in every solo and team mission. She stays assigned only to your Kuldeep character and never switches to another player."
	if is_kuldeep_profile:
		info["text"] = String(info.get("text", "")) + " Your profile carries the Guardian insignia. Your companion remains your permanent protector and her Aegis support stays exclusive to your character. Advanced hero movement and rescue abilities are available only to the authorised Kuldeep and Kavyanshu profiles. Kavya provides practical field support and team recovery without Spider-Man-style powers. Kuldeep’s private Guardian bond and permanent guardian companion remain exclusive to his character."
	_current_scene_info = info.duplicate(true)
	# A new scene replaces any unfinished narration from the previous scene.
	if kitten_tts != null:
		kitten_tts.stop()
	hud.show_scene(info)
	live_announcer.resume()
	if hud._screen_reader_active():
		live_announcer.announce_scene(info)
	else:
		var avatar_for_voice := String(GameManager.settings.get("avatar", "male"))
		var female_selected := GameManager.is_female_avatar(avatar_for_voice)
		var character_line := String(info.get("female_line", "") if female_selected else info.get("male_line", ""))
		var talkback_scene_text := String(info.get("text", "")) + " " + String(info.get("objective", "")) + " " + character_line
		hud.announce_action(talkback_scene_text)
	world.set_scene_context(info)
	world.show_setting(String(info["setting"]))
	world.show_story_scene(info)
	if world.is_in_safe_lobby():
		world.ensure_safe_lobby()
	audio.set_ambience(world.current, String(info.get("text", "")))
	if world.current == "city":
		audio.play_cue("city_market")


func _on_feedback(text: String, good: bool) -> void:
	hud.show_feedback(text, good)
	live_announcer.announce_event(text)


func _on_wildlife_call_requested(species: String, _kind: String, distance: float) -> void:
	audio.play_wildlife_call(species, distance)




func _on_wildlife_threat_state_changed(state: String, species: String, distance: float) -> void:
	if hud == null or mission == null or not mission.active:
		return
	if state == "clear":
		hud.show_feedback("The immediate threat has moved away. Stay aware of your surroundings.", true, 3.0)
		return
	if state in ["alert", "stalking", "charging", "attack"]:
		audio.play_cue("warning_soft")
	var distance_text := str(snappedf(distance, 0.1)) + " metres"
	var message := ""
	match state:
		"alert":
			message = species + " has noticed you at about " + distance_text + ". Keep your distance and watch its behaviour."
		"stalking":
			message = species + " is following your movement at about " + distance_text + ". Move toward cover and keep an escape route open."
		"charging":
			message = species + " is approaching quickly. Move away, use cover or choose a defensive action now."
		"attack":
			message = species + " is within striking distance. Your guardian companion is helping protect you. Use a defensive action and move away."
		_:
			return
	hud.show_feedback(message, false, 4.0)
	hud.announce_action(message)


func _on_vehicle_nearby_changed(vehicle_name: String, distance: float) -> void:
	if hud == null or mission == null or not mission.active:
		return
	var message := "A rescue aircraft is passing overhead." if distance <= 0.0 else "Nearby vehicle: " + vehicle_name + ", about " + str(snappedf(distance, 0.1)) + " metres away."
	hud.show_feedback(message, true, 3.5)
	hud.announce_action(message)


func _on_impact_sound_requested(sound_name: String) -> void:
	if audio != null:
		audio.play_cue(sound_name)


func _on_water_state_changed(is_in_water: bool) -> void:
	if hud == null or audio == null:
		return
	if is_in_water:
		hud.announce_action("You are in the water. Keep the joystick moving to swim; steer toward the nearest bank to climb out.")
	else:
		hud.announce_action("You are back on dry ground.")

func _on_vehicle_sound_requested(sound_kind: String) -> void:
	if audio == null:
		return
	audio.play_cue(sound_kind)


func _on_survival_health_changed(current_health: int, maximum_health: int) -> void:
	if hud == null or mission == null or not mission.active:
		return
	if _last_reported_health >= 0 and current_health > _last_reported_health:
		audio.play_cue("heal")
	elif current_health <= 0:
		audio.play_cue("guardian_damage")
	elif current_health < _last_reported_health or _last_reported_health < 0:
		audio.play_cue("warning_soft" if current_health * 3 <= maximum_health else "guardian_damage")
	_last_reported_health = current_health
	var message := "Guardian health: %d out of %d." % [current_health, maximum_health]
	if current_health <= 0:
		message += " The survival mission has ended."
		hud.show_feedback(message, false, 5.0)
		hud.announce_action(message)
		mission.fail_survival_run()
	else:
		message += " Use the available defensive controls, move to cover and keep the team safe."
		hud.show_feedback(message, false, 3.5)
		hud.announce_action(message)


func _on_daisy_alert_requested(message: String) -> void:
	audio.play_cue("daisy_bark")
	if hud != null and mission != null and mission.active:
		hud.show_feedback(message, false, 6.0)
		hud.announce_action(message)


func _on_endless_region_discovered(region: Dictionary) -> void:
	# Persist a compact record as soon as a new procedural region is reached.
	# The atlas can then show only places the player has actually discovered.
	GameManager.record_discovered_region(region)
	if hud == null or mission == null or not mission.active:
		return
	var region_name := String(region.get("region_name", "New region"))
	var biome := String(region.get("biome_name", "wild area"))
	var water := String(region.get("water_name", "nearby water"))
	var landmark := String(region.get("landmark", "ranger landmark"))
	var weather := String(region.get("weather", "changing weather"))
	var species: Array = region.get("species", [])
	var wildlife := ", ".join(PackedStringArray(species.slice(0, 3)))
	var fish_species: Array = region.get("fish_species", [])
	var fish_text := ", ".join(PackedStringArray(fish_species))
	var depth := int(region.get("water_depth", 1))
	var water_depth_text := "shallow" if depth == 1 else ("medium-depth" if depth == 2 else "deep")
	var message := "The Wildlands — new global region: %s, %s. Approximate coordinates: latitude %.3f degrees, longitude %.3f degrees. Habitat: %s. Waterbody: %s, %s water. Freshwater fish include %s. Landmark: %s. Weather: %s. Wildlife signs: %s. Your guardian companion is checking the map. Kavyanshu is coordinating the radio. Daisy is listening for movement. Use Mission Guide to hear the route and nearby details." % [String(region.get("continent", "Open Ocean")), region_name, float(region.get("latitude", 0.0)), float(region.get("longitude", 0.0)), biome, water, water_depth_text, fish_text, landmark, weather, wildlife]
	if world != null:
		audio.set_ambience(world.current, String(_current_scene_info.get("text", "")))
	hud.show_feedback(message, true, 6.0)
	hud.announce_action(message)


func _on_thunder() -> void:
	audio.play_cue("thunder")
	if mission.active:
		hud.show_feedback("Distant thunder rumbles.", true, 4.0)


func _on_next_story() -> void:
	# Each completed operation leads to a fresh standalone assignment.
	_start_story(-3)


func _on_replay() -> void:
	_start_story(mission.story_index)


func _on_story_failed(result: Dictionary) -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_ORIENTATION):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
	if _team_mission_active:
		if not _offline_squad_active:
			hud.finish_team_mission(false)
		_offline_squad_active = false
		_team_mission_active = false
		world.set_team_mission_active(false)
	_stop_team_voice()
	audio.stop_ambience()
	live_announcer.stop()
	if kitten_tts != null:
		kitten_tts.stop()
	hud.set_in_story(false)
	world.active = false
	audio.play_cue("warning")
	hud.show_failure(result)
	if account_gate != null and String(GameManager.settings.get("account_mode", "guest")) == "online":
		hud.set_team_access_token(account_gate.get_access_token())


func _on_story_finished(result: Dictionary) -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_ORIENTATION):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
	if _team_mission_active:
		if not _offline_squad_active:
			hud.finish_team_mission(true)
		_offline_squad_active = false
		_team_mission_active = false
		world.set_team_mission_active(false)
	_stop_team_voice()
	audio.stop_ambience()
	live_announcer.stop()
	if kitten_tts != null:
		kitten_tts.stop()
	hud.set_in_story(false)
	world.active = false
	audio.play_cue("rescue_success")
	audio.play_cue("success")
	hud.show_summary(result)
	if account_gate != null and String(GameManager.settings.get("account_mode", "guest")) == "online":
		hud.set_team_access_token(account_gate.get_access_token())


func _on_blocking(blocked: bool) -> void:
	if blocked and _map_terminal_open:
		_map_terminal_open = false
		if hud != null:
			hud.set_world_map_open(false, "")
	if (blocked or _application_paused) and team_voice != null:
		team_voice.stop_transmitting()
	if mission != null and mission.active:
		if blocked or _application_paused:
			audio.stop_ambience()
		else:
			audio.begin_gameplay()
			if not _current_scene_info.is_empty():
				audio.set_ambience(String(_current_scene_info.get("setting", "jungle")), String(_current_scene_info.get("text", "")))
	mission.paused = blocked or _application_paused
	live_announcer.set_paused(blocked or _application_paused)
	if (blocked or _application_paused) and kitten_tts != null:
		kitten_tts.stop()
	world.active = (not blocked) and (not _application_paused) and mission.active
	GameManager.set_clock_running((not blocked) and (not _application_paused) and mission.active)

func _on_safety_warning(seconds_remaining: int) -> void:
	var message := "Play-time reminder: about " + str(maxi(1, int(ceil(float(seconds_remaining) / 60.0)))) + " minutes remain before your break."
	hud.show_feedback(message, true, 12.0)
	live_announcer.announce_event(message)


func _on_safety_lock_started(_until_unix: int) -> void:
	audio.stop_ambience()
	mission.paused = true
	world.active = false
	live_announcer.set_paused(true)
	if kitten_tts != null:
		kitten_tts.stop()
	hud.show_safety_break()


func _on_safety_extension_requested() -> void:
	if not GameManager.use_safety_extension():
		hud.show_feedback("This extra play period is no longer available. Please enjoy your rest.", false, 8.0)
		return
	hud.close_modal()
	hud.show_feedback("Your one-time 15-minute extension has started. Please rest when it ends.", true, 8.0)


func _on_safety_lock_expired() -> void:
	if hud != null and hud._modal_kind == "safety_break":
		hud.close_modal()
		hud.show_menu(false)
