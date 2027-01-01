extends Node
## Autoload "GameManager": offline operation progress, healthy play-time tracker,
## local JSON save/load in user://, accessibility settings, and a no-op online-sync stub.

signal story_started(index: int)
signal story_completed(index: int, result: Dictionary)
signal settings_changed
signal rest_cue(message: String)
signal safety_warning(seconds_remaining: int)
signal safety_lock_started(until_unix: int)
signal safety_lock_expired

const SAVE_PATH := "user://jungle_guardian_save.json"
const SAVE_TMP := "user://jungle_guardian_save.tmp"
const SAVE_BACKUP := "user://jungle_guardian_save.backup"
const SAVE_VERSION := 13
const CLOUD_SAVE_URL := "https://cpbwiarqlvtlnwbkmpws.supabase.co/rest/v1/game_player_saves"
const CLOUD_PUBLISHABLE_KEY := "sb_publishable_7uUT1Hx6rRj7Nv6N9qa7og_-dqxZ4j3"

const AVATAR_CATALOG := {
	"arjun": {"id": "arjun", "name": "Arjun", "gender": "male", "role": "Family Adventurer", "description": "A brave family adventurer with a forest-green outfit."},
	"kuldeep": {"id": "kuldeep", "name": "Kuldeep", "gender": "male", "role": "Family Guardian", "description": "A thoughtful family guardian with controlled flight, marked-route teleportation and a safe signal-fire ability, accompanied by a permanent guardian protector."},
	"vedansh": {"id": "vedansh", "name": "Vedansh", "gender": "male", "role": "Young Explorer", "description": "A curious young explorer with a bright teal outfit."},
	"shreyansh": {"id": "shreyansh", "name": "Shreyansh", "gender": "male", "role": "Squad Specialist", "description": "A confident trail adventurer with a warm amber outfit."},
	"kavyanshu": {"id": "kavyanshu", "name": "Kavyanshu", "gender": "male", "role": "Teleporting Web Guardian", "description": "A specialist guardian with web skills, controlled flight, marked-route teleportation and a controlled signal-fire ability."},
	"sahadiya": {"id": "sahadiya", "name": "Sahadiya", "gender": "female", "role": "Solo Adventure Survivor", "description": "A skilled solo survivor who relies on equipment, vehicles, strategy and rescue training rather than superpowers."},
	"custom": {"id": "custom", "name": "Custom Character", "gender": "male", "role": "Your Own Hero", "description": "Create your own character identity by entering a name."},
	"kavya": {"id": "kavya", "name": "Kavya", "gender": "female", "role": "Field Support Partner", "description": "Kavya is a capable field partner who helps her team with recovery, practical survival support and safe rescue coordination. She does not have Spider-Man-style powers, flight, teleportation, Guardian Aegis or the private Nexus bond."},
	"aarohi": {"id": "aarohi", "name": "Aarohi", "gender": "female", "role": "Family Explorer", "description": "A resourceful family explorer with a braided hairstyle and an emerald field outfit."},
	"niharika": {"id": "niharika", "name": "Guardian Companion", "gender": "female", "role": "Guardian Protector", "description": "Kuldeep's trusted protector. Her Guardian Aegis shields the team and supports safe rescues."},
	"aanya": {"id": "aanya", "name": "Aanya", "gender": "female", "role": "Field Medic", "description": "A calm rescue medic who organises first aid, triage and safe evacuation."},
	"dev": {"id": "dev", "name": "Dev", "gender": "male", "role": "Wildlife Ranger", "description": "A wildlife ranger who reads animal tracks and protects safe habitat corridors."},
	"rehan": {"id": "rehan", "name": "Rehan", "gender": "male", "role": "Rescue Pilot", "description": "A rescue pilot who coordinates safe landing areas and emergency supply drops."},
	"mira": {"id": "mira", "name": "Mira", "gender": "female", "role": "Wildlife Scientist", "description": "A field scientist who records rare species and habitat changes without disturbing wildlife."},
	"ishaan": {"id": "ishaan", "name": "Ishaan", "gender": "male", "role": "Field Engineer", "description": "A field engineer who checks bridges, beacons and rescue equipment."},
	"tara": {"id": "tara", "name": "Tara", "gender": "female", "role": "Trail Scout", "description": "A trail scout who maps safe routes and watches for changing weather."}
}

const POWER_CATALOG := {
	"verdant_rift": {"name": "Verdant Rift", "description": "You open a short green portal to cross a blocked route or reach a rescue point.", "mission": "Rift Crossing"},
	"guardian_pulse": {"name": "Guardian Pulse", "description": "A wide protective pulse briefly pushes danger away from nearby survivors.", "mission": "Crowd Protection"},
	"chrono_veil": {"name": "Chrono Veil", "description": "A short slow-motion veil creates time to escape a dangerous encounter.", "mission": "Timed Escape"},
	"nature_bind": {"name": "Nature Bind", "description": "Living vines hold a hostile target in place without harming wildlife.", "mission": "Safe Capture"},
	"aegis_link": {"name": "Guardian Aegis Link", "description": "Your guardian companion links her protective shield with Kuldeep.", "mission": "Companion Rescue"},
	"skybreak_flight": {"name": "Skybreak Flight", "description": "A controlled flight burst reaches elevated rescue platforms and rooftops.", "mission": "High-Rise Rescue"},
	"rescue_beacon": {"name": "Rescue Beacon", "description": "Highlights the mission rescue point and marks the safest route.", "mission": "Evacuation"},
	"nexus_surge": {"name": "Nexus Surge", "description": "You and your guardian companion combine your energy for a strong team-wide recovery.", "mission": "Final Guardian Mission"},
	"guardian_teleport": {"name": "Guardian Teleport", "description": "Kuldeep crosses a marked rescue gap or blocked route. It cannot skip ordinary challenges or team objectives.", "mission": "Marked Rescue Crossing"},
	"embercraft": {"name": "Guardian Firecraft", "description": "You and your guardian companion kindle a brief, controlled signal fire at a safe dry location to guide rescuers and warm the camp.", "mission": "Camp and Rescue Signal"}
}

const TOTAL_TARGET_SECONDS := 72000.0
const AUTOSAVE_INTERVAL := 30.0
const SURVIVAL_MISSIONS_PER_LEVEL := 5
const DIAMOND_MISSIONS_REQUIRED := 240
const DIAMOND_QUALITY_RUNS_REQUIRED := 60
const DIAMOND_RESCUES_REQUIRED := 25
const DIAMOND_KARMA_REQUIRED := 500
const DIAMOND_SCORE_REQUIRED := 50000
const SURVIVAL_RANK_NAMES := [
	"Trail Scout", "Forest Runner", "Path Finder", "River Guardian",
	"Canopy Ranger", "Rescue Sentinel", "Storm Keeper", "Wildland Protector",
	"Horizon Warden", "Apex Guardian", "Mythic Guardian", "Eternal Guardian",
	"Diamond Guardian"
]
const REST_CUE_INTERVAL := 600.0
const SAFETY_WARNING_SECONDS := 1200.0
const SAFETY_LIMIT_SECONDS := 1800.0
const SAFETY_BREAK_SECONDS := 86400
const SAFETY_MAX_SESSIONS := 1
const SAFETY_WINDOW_SECONDS := 86400
const SAFETY_IDLE_RESET_SECONDS := 7200

var current_story_index: int = 0
var total_play_seconds: float = 0.0
var story_results: Dictionary = {}
var journey_checkpoint: Dictionary = {}
var achievements: Dictionary = {}
var survival_score: int = 0
var experience_points: int = 0
var survival_runs: int = 0
var completed_mission_run_ids: Array[String] = []
var karma_score: int = 0
var wallet_cash: int = NightriftEconomy.STARTING_WALLET_CASH
var bank_balance: int = NightriftEconomy.STARTING_BANK_BALANCE
var bank_account_id: String = ""
var economy_accounts: Dictionary = {}
var _active_economy_key: String = "guest"
var settings: Dictionary = {}
var clock_running: bool = false
var session_play_seconds: float = 0.0
var safety_break_until_unix: int = 0
var safety_window_started_unix: int = 0
var safety_sessions_completed: int = 0
var safety_last_active_unix: int = 0
var safety_accounts: Dictionary = {}
var _safety_warning_sent: bool = false
var _safety_lock_was_active: bool = false

var _autosave_t: float = 0.0
var _rest_t: float = 0.0
var _sync_provider: RefCounted = null
var _cloud_request: HTTPRequest = null
var _cloud_access_token := ""
var _cloud_user_id := ""
var _cloud_request_action := ""
var _cloud_request_in_flight := false
var _cloud_sync_pending := false


func _ready() -> void:
	settings = _default_settings()
	load_game()
	_cloud_request = HTTPRequest.new()
	_cloud_request.timeout = 30.0
	add_child(_cloud_request)
	_cloud_request.request_completed.connect(_on_cloud_request_completed)
	# Keep the built-in reader off by default. Players can enable it later
	# from Settings; this migration also turns off older saves that enabled it by default.
	if not bool(settings.get("screen_reader_default_off_migrated", false)):
		settings["accessibility_enabled"] = false
		settings["voice_enabled"] = false
		settings["auto_read"] = false
		settings["view_3d"] = false
		settings["screen_reader_preference_set"] = true
		settings["screen_reader_default_off_migrated"] = true
		save_game()
	# Create local storage on first launch, before the player finishes setup.
	if not FileAccess.file_exists(SAVE_PATH):
		initialize_economy()
		save_game()


func _default_settings() -> Dictionary:
	return {
		"high_contrast": true,
		"rest_cues": true,
		"sound": true,
		"vibration": true,
		"action_vibration": true,
		"warning_vibration": true,
		"volume": 0.7,
		"text_size": 36,
		"auto_read": false,
		"view_3d": true,
		"reduce_motion": true,
		"avatar": "kuldeep",
		"animal_companion": "",
		"animal_owner": "",
		"animal_choice_set": false,
		"is_admin": false,
		"power_entitlements": [],
		"power_entitlements_username": "",
		"offline_power_entitlements": [],
		"offline_power_username": "",
		"offline_profile_username": "",
		"offline_profile_is_admin": false,
		"selected_power": "verdant_rift",
		"player_name": "",
		"profile_bio": "I explore with courage, build with purpose, and believe every journey is better when we protect one another. Guardian of NIGHTRIFT — here for discovery, courage, kindness and the next operation.",
		"profile_connections": {},
		"gameplay_portrait_mode": false,
		"setup_completed": false,
		"economy_initialized": false,
		"accessibility_enabled": false,
		"voice_enabled": false,
		"live_narration_enabled": true,
		"gameplay_tutorial_seen": false,
		"screen_reader_intro_seen": false,
		"screen_reader_preference_set": false,
		"screen_reader_default_off_migrated": false,
	}


func normalize_avatar_id(value: String) -> String:
	var clean := value.strip_edges().to_lower()
	if clean == "male":
		return "arjun"
	if clean == "female":
		return "aarohi"
	return clean if AVATAR_CATALOG.has(clean) else ""


func get_avatar_data(value: String = "") -> Dictionary:
	var avatar_id := normalize_avatar_id(value if value != "" else String(settings.get("avatar", "")))
	return AVATAR_CATALOG.get(avatar_id, {}).duplicate(true)


func get_avatar_options(gender: String) -> Array:
	var options: Array = []
	for avatar_id in AVATAR_CATALOG:
		if avatar_id == "niharika":
			continue
		var item: Dictionary = AVATAR_CATALOG[avatar_id]
		if String(item.get("gender", "")) == gender:
			options.append(item.duplicate(true))
	return options


func is_female_avatar(value: String = "") -> bool:
	var data := get_avatar_data(value)
	return String(data.get("gender", "")) == "female" or value in ["niharika", "sanya", "sita", "leela", "school_girl", "visitor_woman", "elder_woman", "female_volunteer", "female_ranger", "tara", "meera"]


func get_avatar_gender(value: String = "") -> String:
	var data := get_avatar_data(value)
	if not data.is_empty():
		return String(data.get("gender", "male"))
	return "female" if is_female_avatar(value) else "male"


func get_player_name() -> String:
	var chosen: String = String(settings.get("player_name", "")).strip_edges()
	if chosen != "":
		return chosen
	var account_mode := String(settings.get("account_mode", "guest")).to_lower()
	if String(settings.get("avatar", "kuldeep")).to_lower() == "kuldeep" and account_mode == "guest":
		return "Kuldeep"
	return "Ranger"


func get_profile_bio() -> String:
	var bio := String(settings.get("profile_bio", "")).strip_edges()
	if bio.is_empty():
		bio = "I explore with courage, build with purpose, and believe every journey is better when we protect one another. Guardian of NIGHTRIFT — here for discovery, kindness and the next operation."
	return bio


func set_profile_bio(value: String) -> void:
	settings["profile_bio"] = value.strip_edges().substr(0, 240)
	save_game()
	settings_changed.emit()


func get_story_partner_profile() -> Dictionary:
	return {
		"id": "niharika_story_partner",
		"display_name": "Niharika",
		"label": "Squad Companion · Fictional Game Character",
		"is_real_player": false,
		"has_username": false,
		"has_password": false,
		"follows_player": true,
		"player_follows_character": true,
		"level": get_survival_level(),
		"rank": get_survival_rank_name(),
		"bio": "I am a recurring squad companion in NIGHTRIFT. I stand beside the field team during combat, rescue, survival and exploration operations. I am a fictional game character, not a real player."
	}


func set_profile_connection(target_id: String, relationship: String) -> void:
	var connections: Dictionary = settings.get("profile_connections", {}).duplicate(true)
	connections[target_id] = relationship
	settings["profile_connections"] = connections
	save_game()
	settings_changed.emit()


func has_niharika_guardian_access() -> bool:
	# Special powers remain tied to the authenticated owner account.
	return (
		String(settings.get("account_mode", "guest")).to_lower() == "online"
		and String(settings.get("account_username", "")).to_lower() == "kuldeep"
		and bool(settings.get("is_admin", false))
	)


func has_niharika_companion() -> bool:
	# The unnamed companion is part of Kuldeep's character identity, not an
	# online privilege. She follows this character in guest, solo and team play.
	return String(settings.get("avatar", "kuldeep")).strip_edges().to_lower() == "kuldeep"


func set_power_entitlements(power_ids: Array, cache_for_offline: bool = true) -> void:
	var allowed: Array[String] = []
	var cache_username := String(settings.get("offline_profile_username", "")).to_lower()
	if cache_username.is_empty():
		cache_username = String(settings.get("account_username", "")).to_lower()
	var previous_username := String(settings.get("offline_power_username", "")).to_lower()
	if previous_username == cache_username and not cache_username.is_empty():
		for previous_id in settings.get("offline_power_entitlements", []):
			var clean_previous := String(previous_id).strip_edges().to_lower()
			if POWER_CATALOG.has(clean_previous) and not allowed.has(clean_previous):
				allowed.append(clean_previous)
	var current_grants_owner := String(settings.get("power_entitlements_username", "")).to_lower()
	if current_grants_owner == cache_username or (current_grants_owner.is_empty() and previous_username == cache_username and not cache_username.is_empty()):
		for previous_id in settings.get("power_entitlements", []):
			var clean_current := String(previous_id).strip_edges().to_lower()
			if POWER_CATALOG.has(clean_current) and not allowed.has(clean_current):
				allowed.append(clean_current)
	for value in power_ids:
		var power_id := String(value).strip_edges().to_lower()
		if POWER_CATALOG.has(power_id) and not allowed.has(power_id):
			allowed.append(power_id)
	settings["power_entitlements"] = allowed.duplicate()
	settings["power_entitlements_username"] = cache_username
	if cache_for_offline:
		settings["offline_power_entitlements"] = allowed.duplicate()
		settings["offline_power_username"] = cache_username
	if not allowed.has(String(settings.get("selected_power", ""))) and not allowed.is_empty():
		settings["selected_power"] = allowed[0]
	settings_changed.emit()
	save_game()


func get_power_entitlement_ids() -> Array:
	var account_mode := String(settings.get("account_mode", "guest")).to_lower()
	var active_username := String(settings.get("account_username", "")).to_lower()
	var combined: Array = []
	if account_mode == "online" and String(settings.get("power_entitlements_username", "")).to_lower() == active_username:
		for power_id in settings.get("power_entitlements", []):
			if not combined.has(power_id):
				combined.append(power_id)
	# A profile that has already signed in on this device keeps every previously
	# downloaded power for offline play. The cache is isolated by username.
	var cached_username := String(settings.get("offline_power_username", "")).to_lower()
	var cached_profile := String(settings.get("offline_profile_username", "")).to_lower()
	if not active_username.is_empty() and active_username == cached_username and active_username == cached_profile:
		for power_id in settings.get("offline_power_entitlements", []):
			if not combined.has(power_id):
				combined.append(power_id)
	return combined


func has_power(power_id: String) -> bool:
	return get_power_entitlement_ids().has(power_id)


func get_granted_power_options() -> Array:
	var options: Array = []
	for power_id in get_power_entitlement_ids():
		if POWER_CATALOG.has(String(power_id)):
			var item: Dictionary = POWER_CATALOG[String(power_id)].duplicate(true)
			item["id"] = String(power_id)
			options.append(item)
	return options


func get_selected_power() -> String:
	var selected := String(settings.get("selected_power", ""))
	return selected if has_power(selected) else ""


func select_power(power_id: String) -> bool:
	if not has_power(power_id):
		return false
	settings["selected_power"] = power_id
	settings_changed.emit()
	save_game()
	return true


func get_player_role() -> String:
	if has_niharika_guardian_access():
		return "Field Guardian"
	return "Field Guardian"


func has_selected_avatar() -> bool:
	# The player no longer selects a character. A default ranger model is used internally.
	return true


func _process(delta: float) -> void:
	var release_safety_enabled := not OS.has_feature("debug") and not has_niharika_guardian_access()
	if release_safety_enabled and get_safety_remaining() > 0:
		return
	if release_safety_enabled and _safety_lock_was_active:
		_safety_lock_was_active = false
		session_play_seconds = 0.0
		_safety_warning_sent = false
		safety_lock_expired.emit()
	if not clock_running:
		return
	total_play_seconds += delta
	if release_safety_enabled:
		session_play_seconds += delta
	_autosave_t += delta
	if release_safety_enabled and not _safety_warning_sent and session_play_seconds >= SAFETY_WARNING_SECONDS:
		_safety_warning_sent = true
		safety_warning.emit(int(SAFETY_LIMIT_SECONDS - session_play_seconds))
	if release_safety_enabled and session_play_seconds >= SAFETY_LIMIT_SECONDS:
		clock_running = false
		safety_sessions_completed += 1
		safety_break_until_unix = int(Time.get_unix_time_from_system()) + SAFETY_BREAK_SECONDS
		if safety_sessions_completed >= SAFETY_MAX_SESSIONS:
			safety_break_until_unix = maxi(safety_break_until_unix, safety_window_started_unix + SAFETY_WINDOW_SECONDS)
		_safety_lock_was_active = true
		save_game()
		safety_lock_started.emit(safety_break_until_unix)
		return
	if _autosave_t >= AUTOSAVE_INTERVAL:
		_autosave_t = 0.0
		save_game()
	if bool(settings.get("rest_cues", true)):
		_rest_t += delta
		if _rest_t >= REST_CUE_INTERVAL:
			_rest_t = 0.0
			rest_cue.emit("A little rest for your eyes and a gentle stretch can feel good. There is no rush.")

func can_use_safety_extension() -> bool:
	# Healthy-play mode intentionally has no session-extension button.
	return false


func use_safety_extension() -> bool:
	if not can_use_safety_extension():
		return false
	safety_break_until_unix = 0
	session_play_seconds = SAFETY_LIMIT_SECONDS - 900.0
	_safety_warning_sent = true
	_safety_lock_was_active = false
	clock_running = true
	save_game()
	return true


func get_safety_remaining() -> int:
	if OS.has_feature("debug") or has_niharika_guardian_access():
		return 0
	var now: int = int(Time.get_unix_time_from_system())
	# Keep the full 24-hour rest period measured from the moment the lock began.
	# Do not shorten it by resetting at the start of the daily play window.
	if safety_break_until_unix > 0 and now >= safety_break_until_unix:
		safety_window_started_unix = 0
		safety_sessions_completed = 0
		session_play_seconds = 0.0
		_safety_warning_sent = false
		safety_break_until_unix = 0
		safety_last_active_unix = 0
		_safety_lock_was_active = false
	if safety_sessions_completed >= SAFETY_MAX_SESSIONS and safety_window_started_unix > 0:
		safety_break_until_unix = maxi(safety_break_until_unix, safety_window_started_unix + SAFETY_WINDOW_SECONDS)
	var remaining: int = maxi(0, safety_break_until_unix - now)
	if remaining > 0:
		_safety_lock_was_active = true
	return remaining


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		save_game()


func set_clock_running(value: bool) -> void:
	var now := int(Time.get_unix_time_from_system())
	if OS.has_feature("debug") or has_niharika_guardian_access():
		clock_running = value
		return
	if not value:
		if clock_running:
			safety_last_active_unix = now
		clock_running = false
		save_game()
		return
	if get_safety_remaining() > 0:
		clock_running = false
		return
	# A genuine two-hour break starts a fresh play session. Short pauses keep
	# the remaining minutes, so stopping at 20 minutes never triggers a lock.
	if safety_last_active_unix > 0 and now - safety_last_active_unix >= SAFETY_IDLE_RESET_SECONDS:
		session_play_seconds = 0.0
		_safety_warning_sent = false
	if safety_window_started_unix == 0:
		safety_window_started_unix = now
	safety_last_active_unix = now
	clock_running = safety_sessions_completed < SAFETY_MAX_SESSIONS


# ---------------------------------------------------------------- progression and ranks

func add_karma(points: int, reason: String = "") -> Dictionary:
	var before := karma_title()
	karma_score = clampi(karma_score + points, -1000, 1000)
	if points != 0:
		achievements["karma_last_action"] = reason
	save_game()
	return {"score": karma_score, "title": karma_title(), "previous_title": before}


func karma_title() -> String:
	if karma_score >= 500:
		return "Compassionate Guardian"
	if karma_score >= 150:
		return "Trusted Guardian"
	if karma_score <= -500:
		return "Ruthless Outlaw"
	if karma_score <= -150:
		return "Feared Ranger"
	return "Balanced Guardian"


func karma_status() -> String:
	return "Karma: %s (%d)" % [karma_title(), karma_score]


func get_story_count() -> int:
	return StoryData.count()


func get_survival_level() -> int:
	# Twelve named guardian ranks lead to a separately judged, difficult Diamond gate.
	if is_diamond_eligible():
		return 13
	return mini(12, 1 + int(floor(float(maxi(0, survival_runs)) / float(SURVIVAL_MISSIONS_PER_LEVEL))))


func get_survival_rank_name() -> String:
	var rank_index := clampi(get_survival_level() - 1, 0, SURVIVAL_RANK_NAMES.size() - 1)
	return String(SURVIVAL_RANK_NAMES[rank_index])


func is_diamond_eligible() -> bool:
	return survival_runs >= DIAMOND_MISSIONS_REQUIRED \
		and survival_score >= DIAMOND_SCORE_REQUIRED \
		and int(achievements.get("diamond_quality_runs", 0)) >= DIAMOND_QUALITY_RUNS_REQUIRED \
		and int(achievements.get("rescues_completed", 0)) >= DIAMOND_RESCUES_REQUIRED \
		and karma_score >= DIAMOND_KARMA_REQUIRED


func get_diamond_progress_report() -> String:
	return "Diamond trial: %d/%d successful missions; %d/%d high-quality missions; %d/%d rescues; %d/%d guardian points; %d/%d score." % [
		mini(survival_runs, DIAMOND_MISSIONS_REQUIRED), DIAMOND_MISSIONS_REQUIRED,
		mini(int(achievements.get("diamond_quality_runs", 0)), DIAMOND_QUALITY_RUNS_REQUIRED), DIAMOND_QUALITY_RUNS_REQUIRED,
		mini(int(achievements.get("rescues_completed", 0)), DIAMOND_RESCUES_REQUIRED), DIAMOND_RESCUES_REQUIRED,
		mini(karma_score, DIAMOND_KARMA_REQUIRED), DIAMOND_KARMA_REQUIRED,
		mini(survival_score, DIAMOND_SCORE_REQUIRED), DIAMOND_SCORE_REQUIRED
	]


func get_survival_score_to_next_level() -> int:
	if get_survival_level() >= 13:
		return 0
	if get_survival_level() == 12:
		return maxi(0, DIAMOND_MISSIONS_REQUIRED - survival_runs)
	return SURVIVAL_MISSIONS_PER_LEVEL - posmod(maxi(0, survival_runs), SURVIVAL_MISSIONS_PER_LEVEL)


func award_survival_points(points: int) -> Dictionary:
	var old_level := get_survival_level()
	survival_score += maxi(0, points)
	var new_level := get_survival_level()
	save_game()
	return {"level": new_level, "old_level": old_level, "level_up": new_level > old_level, "to_next": get_survival_score_to_next_level()}


func record_survival_run(score: int, scenes_completed: int, mission_run_id: String = "", mission_size: String = "small") -> Dictionary:
	var clean_run_id := mission_run_id.strip_edges()
	if not clean_run_id.is_empty() and completed_mission_run_ids.has(clean_run_id):
		return {"duplicate": true, "earned": 0, "experience_earned": 0, "experience_total": experience_points, "cash_reward": 0, "total": survival_score, "level": get_survival_level(), "level_up": false, "to_next": get_survival_score_to_next_level()}
	if not clean_run_id.is_empty():
		_remember_completed_mission_run(clean_run_id)
	var safe_score := clampi(score, 0, 100)
	var earned_points := safe_score * 4 + maxi(0, scenes_completed) * 12
	var cash_reward := NightriftEconomy.mission_reward({"score": safe_score, "size": mission_size})
	cash_reward = add_wallet_cash(cash_reward)
	var stars := 3 if safe_score >= 85 else (2 if safe_score >= 65 else 1)
	var earned_experience := safe_score + stars * 40 + maxi(0, scenes_completed) * 15
	experience_points += earned_experience
	var old_level := get_survival_level()
	survival_score += earned_points
	survival_runs += 1
	if safe_score >= 95 and scenes_completed >= 3:
		achievements["diamond_quality_runs"] = int(achievements.get("diamond_quality_runs", 0)) + 1
	var new_level := get_survival_level()
	achievements["survival_runs"] = survival_runs
	save_game()
	return {"earned": earned_points, "experience_earned": earned_experience, "experience_total": experience_points, "cash_reward": cash_reward, "total": survival_score, "old_level": old_level, "level": new_level, "level_up": new_level > old_level, "to_next": get_survival_score_to_next_level()}


func record_world_activity(activity_id: String) -> bool:
	var clean_id := activity_id.strip_edges().to_lower()
	if clean_id.is_empty():
		return false
	var completed: Array = achievements.get("world_activity_ids", [])
	if completed.has(clean_id):
		return false
	completed.append(clean_id)
	achievements["world_activity_ids"] = completed
	achievements["world_activities_completed"] = completed.size()
	survival_score += 30
	save_game()
	return true


func record_hostile_defeat() -> void:
	achievements["hostiles_defeated"] = int(achievements.get("hostiles_defeated", 0)) + 1
	if int(achievements["hostiles_defeated"]) >= 10:
		achievements["ten_hostiles_defeated"] = true
	save_game()


func record_rescue_completed() -> void:
	achievements["rescues_completed"] = int(achievements.get("rescues_completed", 0)) + 1
	if int(achievements["rescues_completed"]) >= 5:
		achievements["five_rescues"] = true
	save_game()


func get_achievement_entries() -> Array:
	var runs := survival_runs
	var kills := int(achievements.get("hostiles_defeated", 0))
	var rescues := int(achievements.get("rescues_completed", 0))
	var activities := int(achievements.get("world_activities_completed", 0))
	return [
		{"name":"First Mission","description":"Complete your first endless operation.","unlocked":runs >= 1,"progress":str(runs) + "/1 missions"},
		{"name":"Seasoned Explorer","description":"Complete five endless operations.","unlocked":runs >= 5,"progress":str(runs) + "/5 missions"},
		{"name":"Veteran Explorer","description":"Complete twenty-five endless operations.","unlocked":runs >= 25,"progress":str(runs) + "/25 missions"},
		{"name":"Master Pathfinder","description":"Complete one hundred endless operations.","unlocked":runs >= 100,"progress":str(runs) + "/100 missions"},
		{"name":"First Rescue","description":"Complete a rescue operation.","unlocked":rescues >= 1,"progress":str(rescues) + "/1 rescues"},
		{"name":"Rescue Specialist","description":"Complete five rescue operations.","unlocked":rescues >= 5,"progress":str(rescues) + "/5 rescues"},
		{"name":"Defender","description":"Defeat ten hostile attackers.","unlocked":kills >= 10,"progress":str(kills) + "/10 hostile attackers"},
		{"name":"World Explorer","description":"Complete five different optional world activities.","unlocked":activities >= 5,"progress":str(activities) + "/5 activities"},
		{"name":"Compassionate Guardian","description":"Build a strong record of helpful decisions.","unlocked":karma_score >= 500,"progress":str(maxi(0, karma_score)) + "/500 guardian points"},
		{"name":"Diamond Guardian","description":"Earn the elite Diamond rank through exceptional survival, rescue work and high-quality missions.","unlocked":is_diamond_eligible(),"progress":get_diamond_progress_report()}
	]


func is_story_completed(index: int) -> bool:
	var s: Dictionary = StoryData.get_story(index)
	var res: Dictionary = story_results.get(String(s["id"]), {})
	return bool(res.get("completed", false))


func is_story_unlocked(index: int) -> bool:
	return index == 0 or is_story_completed(index - 1) or is_story_completed(index)


func completed_count() -> int:
	var n := 0
	for i in StoryData.count():
		if is_story_completed(i):
			n += 1
	return n


func total_stars() -> int:
	var n := 0
	for k in story_results:
		var r: Dictionary = story_results[k]
		n += int(r.get("stars", 0))
	return n


func next_story_index_after(index: int) -> int:
	return index + 1 if index + 1 < StoryData.count() else -1


func save_journey_checkpoint(snapshot: Dictionary) -> void:
	journey_checkpoint = snapshot.duplicate(true)
	save_game()


func get_journey_checkpoint() -> Dictionary:
	return journey_checkpoint.duplicate(true)


func initialize_economy() -> void:
	if bool(settings.get("economy_initialized", false)):
		return
	wallet_cash = NightriftEconomy.STARTING_WALLET_CASH
	bank_balance = NightriftEconomy.STARTING_BANK_BALANCE
	bank_account_id = "NR-" + str(abs(hash("NIGHTRIFT:guest"))).pad_zeros(10)
	settings["economy_initialized"] = true


func get_currency_name() -> String:
	return NightriftEconomy.CURRENCY_NAME


func get_debit_card_name() -> String:
	return NightriftEconomy.CARD_NAME


func bind_economy_to_account(account_username: String) -> void:
	var account_key := account_username.strip_edges().to_lower()
	if account_key.is_empty():
		account_key = "guest"
	if account_key == _active_economy_key:
		if bank_account_id.is_empty():
			bank_account_id = "NR-" + str(abs(hash("NIGHTRIFT:" + account_key))).pad_zeros(10)
		grant_main_profile_starter_package(account_key)
		migrate_legacy_shop_inventory(account_key)
		save_game()
		return
	# Keep play-time limits separate for each profile on this device.
	safety_accounts[_active_economy_key] = {
		"session_play_seconds": session_play_seconds,
		"safety_break_until_unix": safety_break_until_unix,
		"safety_window_started_unix": safety_window_started_unix,
		"safety_sessions_completed": safety_sessions_completed,
		"safety_last_active_unix": safety_last_active_unix
	}
	# Save the previous player's wallet separately before switching identities.
	economy_accounts[_active_economy_key] = {
		"wallet_cash": wallet_cash,
		"bank_balance": bank_balance,
		"bank_account_id": bank_account_id,
		"owned_properties": settings.get("owned_properties", []).duplicate(true),
		"profile_resources": settings.get("profile_resources", []).duplicate(true),
		"shop_inventory": settings.get("shop_inventory", {}).duplicate(true),
		"rescue_tool_loadout": settings.get("rescue_tool_loadout", {}).duplicate(true),
		"city_building_missions": settings.get("city_building_missions", {}).duplicate(true)
	}
	if economy_accounts.has(account_key):
		var saved_account: Dictionary = economy_accounts[account_key]
		wallet_cash = maxi(0, int(saved_account.get("wallet_cash", NightriftEconomy.STARTING_WALLET_CASH)))
		bank_balance = maxi(0, int(saved_account.get("bank_balance", NightriftEconomy.STARTING_BANK_BALANCE)))
		_clamp_active_profile_cash()
		bank_account_id = String(saved_account.get("bank_account_id", ""))
		settings["owned_properties"] = saved_account.get("owned_properties", []).duplicate(true)
		settings["profile_resources"] = saved_account.get("profile_resources", []).duplicate(true)
		settings["shop_inventory"] = saved_account.get("shop_inventory", {}).duplicate(true)
		settings["rescue_tool_loadout"] = saved_account.get("rescue_tool_loadout", {}).duplicate(true)
		settings["city_building_missions"] = saved_account.get("city_building_missions", {}).duplicate(true)
	else:
		# First sign-in adopts the existing starter wallet. Every later new
		# profile receives its own independent starter balance on this device.
		if not economy_accounts.is_empty():
			wallet_cash = NightriftEconomy.STARTING_WALLET_CASH
			bank_balance = NightriftEconomy.STARTING_BANK_BALANCE
		bank_account_id = ""
		settings["owned_properties"] = []
		settings["shop_inventory"] = {}
		settings["rescue_tool_loadout"] = {}
		settings["city_building_missions"] = {}
	# Developer identity grants no in-game economic privileges. Legacy creator assets
	# are removed once so the Kuldeep profile follows the same starting rules as others.
	var fairness_migrated := bool(settings.get("fair_economy_migrated_" + account_key, false))
	if account_key == "kuldeep" and not fairness_migrated:
		var clean_properties: Array = []
		for legacy_property in settings.get("owned_properties", []):
			if typeof(legacy_property) != TYPE_DICTIONARY:
				continue
			var legacy_id := String(legacy_property.get("id", ""))
			if legacy_id.begins_with("creator-") or String(legacy_property.get("name", "")).contains("Creator"):
				continue
			clean_properties.append(legacy_property)
		settings["owned_properties"] = clean_properties
		wallet_cash = NightriftEconomy.STARTING_WALLET_CASH
		bank_balance = NightriftEconomy.STARTING_BANK_BALANCE
		settings["fair_economy_migrated_" + account_key] = true
		var migrated_account: Dictionary = economy_accounts.get(account_key, {})
		migrated_account["wallet_cash"] = wallet_cash
		migrated_account["bank_balance"] = bank_balance
		migrated_account["bank_account_id"] = bank_account_id
		migrated_account["owned_properties"] = settings.get("owned_properties", []).duplicate(true)
		economy_accounts[account_key] = migrated_account
	if bank_account_id.is_empty():
		bank_account_id = "NR-" + str(abs(hash("NIGHTRIFT:" + account_key))).pad_zeros(10)
	_active_economy_key = account_key
	_clamp_active_profile_cash()
	grant_main_profile_starter_package(account_key)
	migrate_legacy_shop_inventory(account_key)
	var account_safety: Dictionary = safety_accounts.get(account_key, {})
	safety_accounts[account_key] = account_safety
	session_play_seconds = maxf(0.0, float(account_safety.get("session_play_seconds", 0.0)))
	safety_break_until_unix = maxi(0, int(account_safety.get("safety_break_until_unix", 0)))
	safety_window_started_unix = maxi(0, int(account_safety.get("safety_window_started_unix", 0)))
	safety_sessions_completed = clampi(int(account_safety.get("safety_sessions_completed", 0)), 0, SAFETY_MAX_SESSIONS)
	safety_last_active_unix = maxi(0, int(account_safety.get("safety_last_active_unix", 0)))
	_safety_warning_sent = session_play_seconds >= SAFETY_WARNING_SECONDS
	_safety_lock_was_active = get_safety_remaining() > 0
	save_game()


func migrate_legacy_shop_inventory(account_key: String) -> void:
	var clean_account := account_key.strip_edges().to_lower()
	if clean_account.is_empty():
		clean_account = "guest"
	var migration_key := "shop_inventory_v2_migrated_" + clean_account
	if bool(settings.get(migration_key, false)):
		return
	var inventory := get_shop_inventory()
	var refund_total := 0
	for item_id_value in inventory.keys():
		var item_id := String(item_id_value)
		if NightriftEconomy.SHOP_CATALOG.has(item_id):
			continue
		var quantity := maxi(0, int(inventory.get(item_id, 0)))
		var unit_refund := maxi(0, int(NightriftEconomy.LEGACY_SHOP_ITEM_REFUNDS.get(item_id, 0)))
		refund_total += quantity * unit_refund
		inventory.erase(item_id)
	settings["shop_inventory"] = inventory
	if refund_total > 0:
		var credited := add_wallet_cash(refund_total)
		var remaining_refund := maxi(0, refund_total - credited)
		if remaining_refund > 0:
			var bank_room := maxi(0, NightriftEconomy.MAX_PROFILE_LIQUID_WEALTH - wallet_cash - bank_balance)
			var bank_credit := mini(remaining_refund, mini(bank_room, get_remaining_global_cash_supply()))
			bank_balance += bank_credit
	settings[migration_key] = true
	save_game()


func grant_main_profile_starter_package(_account_key: String = "") -> void:
	# Building ownership and large starter-credit grants have been retired.
	settings.erase("owned_properties")
	settings.erase("profile_resources")


func get_property_catalog(_city: String = "Korba") -> Array[Dictionary]:
	return []


func get_owned_properties(_username: String = "") -> Array[Dictionary]:
	return []


func get_property_net_worth() -> int:
	var total := 0
	for item in get_owned_properties():
		total += maxi(0, int(item.get("price", 0)))
	return total


func get_property_status_score() -> int:
	return int(floor(sqrt(float(get_property_net_worth()))))


func is_offline_survivor_mode() -> bool:
	return GameModePolicy.is_offline_survivor_mode(settings)


func can_start_offline_survivor_mission() -> bool:
	return GameModePolicy.can_start_mission(settings)


func record_offline_survivor_mission_start() -> void:
	GameModePolicy.record_mission_start(settings)
	save_game()


func get_offline_survivor_missions_remaining() -> int:
	return GameModePolicy.missions_remaining(settings)


func get_debit_card_details() -> Dictionary:
	if bank_account_id.is_empty():
		bank_account_id = "NR-" + str(abs(hash("NIGHTRIFT:" + _active_economy_key))).pad_zeros(10)
	return NightriftEconomy.card_details(bank_account_id)


func get_total_cash_supply() -> int:
	return NightriftEconomy.TOTAL_CASH_SUPPLY


func get_total_cash_in_circulation() -> int:
	var total := 0
	for account_key in economy_accounts:
		if String(account_key) == _active_economy_key:
			continue
		var account_value: Variant = economy_accounts[account_key]
		if typeof(account_value) != TYPE_DICTIONARY:
			continue
		var account: Dictionary = account_value
		var account_cash := maxi(0, int(account.get("wallet_cash", 0)))
		var account_bank := maxi(0, int(account.get("bank_balance", 0)))
		var remaining := NightriftEconomy.TOTAL_CASH_SUPPLY - total
		if remaining <= 0:
			return NightriftEconomy.TOTAL_CASH_SUPPLY
		total += mini(remaining, account_cash)
		remaining = NightriftEconomy.TOTAL_CASH_SUPPLY - total
		if remaining <= 0:
			return NightriftEconomy.TOTAL_CASH_SUPPLY
		total += mini(remaining, account_bank)
		if total >= NightriftEconomy.TOTAL_CASH_SUPPLY:
			return NightriftEconomy.TOTAL_CASH_SUPPLY
	var remaining_active := NightriftEconomy.TOTAL_CASH_SUPPLY - total
	total += mini(remaining_active, maxi(0, wallet_cash))
	remaining_active = NightriftEconomy.TOTAL_CASH_SUPPLY - total
	total += mini(remaining_active, maxi(0, bank_balance))
	return total


func get_remaining_global_cash_supply() -> int:
	return maxi(0, NightriftEconomy.TOTAL_CASH_SUPPLY - get_total_cash_in_circulation())


func _clamp_active_profile_cash() -> void:
	wallet_cash = clampi(wallet_cash, 0, NightriftEconomy.MAX_PROFILE_LIQUID_WEALTH)
	var bank_room := maxi(0, NightriftEconomy.MAX_PROFILE_LIQUID_WEALTH - wallet_cash)
	bank_balance = clampi(bank_balance, 0, bank_room)


func add_wallet_cash(amount: int) -> int:
	if amount <= 0:
		return 0
	var available := get_remaining_global_cash_supply()
	var profile_room := maxi(0, NightriftEconomy.MAX_PROFILE_LIQUID_WEALTH - wallet_cash - bank_balance)
	var credited := mini(amount, mini(available, profile_room))
	wallet_cash += credited
	_clamp_active_profile_cash()
	return credited


func deposit_cash(amount: int) -> bool:
	if amount <= 0 or wallet_cash < amount:
		return false
	var bank_room := maxi(0, NightriftEconomy.MAX_PROFILE_LIQUID_WEALTH - wallet_cash - bank_balance)
	if amount > bank_room:
		return false
	wallet_cash -= amount
	bank_balance += amount
	save_game()
	return true


func withdraw_cash(amount: int) -> bool:
	if amount <= 0 or bank_balance < amount:
		return false
	var wallet_room := maxi(0, NightriftEconomy.MAX_PROFILE_LIQUID_WEALTH - wallet_cash - bank_balance)
	if amount > wallet_room:
		return false
	bank_balance -= amount
	wallet_cash += amount
	save_game()
	return true


func pay_city_access_fee() -> bool:
	# City exploration is free in every game mode.
	return true


func pay_city_purchase(amount: int) -> bool:
	if amount <= 0 or wallet_cash < amount:
		return false
	wallet_cash -= amount
	save_game()
	return true


func get_city_shop_stock(building_id: String) -> Dictionary:
	var clean_id := building_id.strip_edges()
	if clean_id.is_empty():
		return {}
	var all_stock: Variant = settings.get("city_shop_stock", {})
	if typeof(all_stock) != TYPE_DICTIONARY:
		return {}
	var stock: Variant = all_stock.get(clean_id, {})
	return stock.duplicate(true) if typeof(stock) == TYPE_DICTIONARY else {}


func save_city_shop_stock(building_id: String, stock: Dictionary) -> bool:
	var clean_id := building_id.strip_edges()
	if clean_id.is_empty():
		return false
	var all_stock_value: Variant = settings.get("city_shop_stock", {})
	var all_stock: Dictionary = all_stock_value.duplicate(true) if typeof(all_stock_value) == TYPE_DICTIONARY else {}
	var previous := all_stock.duplicate(true)
	all_stock[clean_id] = stock.duplicate(true)
	while all_stock.size() > 256:
		var oldest_key := String(all_stock.keys()[0])
		all_stock.erase(oldest_key)
	settings["city_shop_stock"] = all_stock
	if not save_game():
		settings["city_shop_stock"] = previous
		return false
	return true


func get_city_building_mission(building_id: String) -> Dictionary:
	var clean_id := building_id.strip_edges()
	if clean_id.is_empty():
		return {}
	var saved_value: Variant = settings.get("city_building_missions", {})
	if typeof(saved_value) != TYPE_DICTIONARY:
		return {}
	var mission_value: Variant = saved_value.get(clean_id, {})
	return mission_value.duplicate(true) if typeof(mission_value) == TYPE_DICTIONARY else {}


func save_city_building_mission(building_id: String, mission: Dictionary) -> bool:
	var clean_id := building_id.strip_edges()
	if clean_id.is_empty() or mission.is_empty():
		return false
	var saved_value: Variant = settings.get("city_building_missions", {})
	var saved: Dictionary = saved_value.duplicate(true) if typeof(saved_value) == TYPE_DICTIONARY else {}
	var previous := saved.duplicate(true)
	saved[clean_id] = mission.duplicate(true)
	while saved.size() > 1024:
		saved.erase(saved.keys()[0])
	settings["city_building_missions"] = saved
	if not save_game():
		settings["city_building_missions"] = previous
		return false
	return true


func get_mission_supply_shop_id(mission_run_id: String) -> String:
	var clean_run_id := mission_run_id.strip_edges()
	if clean_run_id.is_empty():
		return ""
	var assignments_value: Variant = settings.get("mission_supply_shop_by_run", {})
	if typeof(assignments_value) != TYPE_DICTIONARY:
		return ""
	return String(assignments_value.get(clean_run_id, ""))


func set_mission_supply_shop_id(mission_run_id: String, building_id: String) -> bool:
	var clean_run_id := mission_run_id.strip_edges()
	var clean_building_id := building_id.strip_edges()
	if clean_run_id.is_empty() or clean_building_id.is_empty():
		return false
	var assignments_value: Variant = settings.get("mission_supply_shop_by_run", {})
	var assignments: Dictionary = assignments_value.duplicate(true) if typeof(assignments_value) == TYPE_DICTIONARY else {}
	if assignments.has(clean_run_id):
		return String(assignments[clean_run_id]) == clean_building_id
	var previous := assignments.duplicate(true)
	assignments[clean_run_id] = clean_building_id
	while assignments.size() > 128:
		assignments.erase(assignments.keys()[0])
	settings["mission_supply_shop_by_run"] = assignments
	if not save_game():
		settings["mission_supply_shop_by_run"] = previous
		return false
	return true


func get_rescue_tool_loadout() -> Dictionary:
	var stored: Variant = settings.get("rescue_tool_loadout", {})
	return stored.duplicate(true) if typeof(stored) == TYPE_DICTIONARY else {}


func get_shop_catalog() -> Array[Dictionary]:
	return NightriftEconomy.shop_catalog()


func get_shop_inventory() -> Dictionary:
	var stored: Variant = settings.get("shop_inventory", {})
	return stored.duplicate(true) if typeof(stored) == TYPE_DICTIONARY else {}


func purchase_shop_item(item_id: String, quantity: int = 1) -> Dictionary:
	var clean_id := item_id.strip_edges().to_lower()
	var item := NightriftEconomy.shop_item(clean_id)
	if item.is_empty():
		return {"success": false, "message": "This item is not available in the shop."}
	if quantity < 1 or quantity > 10:
		return {"success": false, "message": "Choose between one and ten items."}
	var inventory := get_shop_inventory()
	var current_quantity := maxi(0, int(inventory.get(clean_id, 0)))
	if bool(item.get("unique", false)):
		var loadout := get_rescue_tool_loadout()
		var owned: Array = loadout.get("owned", [])
		if owned.has(clean_id) or current_quantity > 0:
			return {"success":false,"message":"This rescue tool is already in your loadout. Choose another tool."}
		if quantity != 1:
			return {"success":false,"message":"Rescue tools are unique. Buy one at a time."}
	if current_quantity + quantity > NightriftEconomy.SHOP_MAX_STACK_PER_ITEM:
		return {"success": false, "message": "You cannot carry more of this item."}
	var total_cost := int(item.get("price", 0)) * quantity
	if total_cost <= 0 or wallet_cash < total_cost:
		return {"success": false, "message": "You do not have enough NIGHTRIFT Credits."}
	wallet_cash -= total_cost
	inventory[clean_id] = current_quantity + quantity
	settings["shop_inventory"] = inventory
	if not save_game():
		wallet_cash += total_cost
		inventory[clean_id] = current_quantity
		settings["shop_inventory"] = inventory
		return {"success": false, "message": "Purchase could not be saved. Your credits were returned."}
	return {"success": true, "item": item, "quantity": quantity, "total_cost": total_cost, "wallet_balance": wallet_cash, "message": "%d %s added to your inventory." % [quantity, String(item.get("name", "item"))]}



func get_field_status() -> Dictionary:
	var stored: Variant = settings.get("field_status", {})
	var status: Dictionary = stored.duplicate(true) if typeof(stored) == TYPE_DICTIONARY else {}
	for key in ["health", "hydration", "hunger", "warmth", "equipment_condition"]:
		status[key] = clampi(int(status.get(key, 100)), 0, 100)
	return status


func use_shop_item(item_id: String) -> Dictionary:
	var clean_id := item_id.strip_edges().to_lower()
	var item := NightriftEconomy.shop_item(clean_id)
	if item.is_empty():
		return {"success": false, "message": "This item cannot be used here."}
	var inventory := get_shop_inventory()
	var quantity := maxi(0, int(inventory.get(clean_id, 0)))
	if quantity < 1:
		return {"success": false, "message": "This item is not in your inventory."}

	var status := get_field_status()
	var equipment: Dictionary = get_field_equipment()
	var previous_status := status.duplicate(true)
	var previous_equipment := equipment.duplicate(true)
	var previous_inventory := inventory.duplicate(true)
	var previous_loadout := get_rescue_tool_loadout()
	var effect := String(item.get("use", ""))
	var amount := maxi(0, int(item.get("amount", 0)))
	var consumed := true
	var result_message := String(item.get("name", "Item")) + " used successfully."

	match effect:
		"heal":
			status["health"] = mini(100, int(status["health"]) + amount)
		"hydrate":
			status["hydration"] = mini(100, int(status["hydration"]) + amount)
		"feed":
			status["hunger"] = mini(100, int(status["hunger"]) + amount)
		"coconut":
			status["hunger"] = mini(100, int(status["hunger"]) + amount)
			status["hydration"] = mini(100, int(status["hydration"]) + 8)
		"warm":
			status["warmth"] = mini(100, int(status["warmth"]) + amount)
		"vehicle_repair":
			result_message = "Repair Kit consumed for the damaged vehicle at the Vehicle Workshop."
		"ammo":
			var ammo_loadout := get_rescue_tool_loadout()
			var ammo_owned: Array = ammo_loadout.get("owned", [])
			if ammo_owned.is_empty():
				return {"success":false,"message":"Buy or collect a rescue tool before using charge packs. The charge pack was not consumed."}
			ammo_loadout["ammo"] = clampi(int(ammo_loadout.get("ammo", 0)) + amount, 0, 9999)
			settings["rescue_tool_loadout"] = ammo_loadout
			result_message = String(item.get("name", "Charge pack")) + " added " + str(amount) + " charges to your field loadout."
		"weapon_unlock":
			var loadout := get_rescue_tool_loadout()
			var owned: Array = loadout.get("owned", [])
			if owned.has(clean_id):
				return {"success":false,"message":"This rescue tool is already in your loadout. The item was not consumed."}
			owned.append(clean_id)
			loadout["owned"] = owned
			loadout["selected"] = clean_id
			loadout["ammo"] = clampi(int(loadout.get("ammo", 0)) + 12, 0, 9999)
			settings["rescue_tool_loadout"] = loadout
			result_message = String(item.get("name", "Rescue tool")) + " added to your field loadout, selected and supplied with 12 charges."
		"rest":
			status["health"] = mini(100, int(status["health"]) + amount)
			status["warmth"] = mini(100, int(status["warmth"]) + 8)
			equipment["rest_ready"] = true
		"purify":
			equipment["water_purified"] = true
			status["hydration"] = mini(100, int(status["hydration"]) + 10)
			result_message = "Water treatment supplies prepared. Your next water collection is marked as treated."
		"fire":
			equipment["campfire_ready"] = true
			result_message = "Fire starter ready. A safe campfire can now be prepared at camp."
		"fire_fuel":
			equipment["fire_fuel"] = int(equipment.get("fire_fuel", 0)) + 1
			result_message = "Firewood added to your camp supplies."
		"shelter":
			equipment["shelter_ready"] = true
			status["warmth"] = mini(100, int(status["warmth"]) + amount)
			result_message = "Shelter kit prepared. Your camp shelter is ready."
		"signal":
			equipment["signal_charges"] = int(equipment.get("signal_charges", 0)) + 1
			result_message = "Emergency signal prepared and added to your field equipment."
		"recharge", "recharge_light":
			var charge_key := "radio_charge" if effect == "recharge" else "light_charge"
			equipment[charge_key] = mini(100, int(equipment.get(charge_key, 0)) + 50)
		"radio":
			equipment["radio_ready"] = true
			result_message = "Emergency radio is ready for communication."
		"rescue":
			equipment["rescue_ready"] = true
			result_message = "Rescue rope prepared for a marked rescue interaction."
		"light":
			equipment["light_ready"] = true
			equipment["light_charge"] = maxi(1, int(equipment.get("light_charge", 0)))
		"navigation":
			equipment["navigation_ready"] = true
			result_message = "Navigation aid ready. Your local route guidance is available."
		"traversal":
			equipment["traversal_gear"] = true
			result_message = "Traversal equipment equipped for suitable marked routes."
		"storage":
			equipment["dry_storage"] = true
			result_message = "Waterproof storage equipped to protect carried supplies."
		"tool":
			equipment["field_tool_ready"] = true
			result_message = "Field tool equipped for compatible gathering and repair tasks."
		"observe":
			equipment["observation_ready"] = true
			result_message = "Observation equipment ready for distant inspection."
		"record":
			equipment["field_notebook_ready"] = true
			result_message = "Field notebook opened. Your discoveries can now be recorded."
		"identify":
			equipment["identification_guide_ready"] = true
			result_message = "Identification guide ready for checking plants and animal tracks."
		"camp_tool":
			equipment["camp_tools_ready"] = true
			result_message = "Camp utensil added to your reusable equipment."
		"cook":
			equipment["cooking_ready"] = true
			result_message = "Cooking pot prepared. Gathered food can be prepared at a suitable camp."
		_:
			return {"success": false, "message": "This item is not usable yet. It has not been consumed."}

	if not consumed:
		return {"success": false, "message": "This item is not usable yet."}
	quantity -= 1
	if quantity == 0:
		inventory.erase(clean_id)
	else:
		inventory[clean_id] = quantity
	settings["shop_inventory"] = inventory
	settings["field_status"] = status
	settings["field_equipment"] = equipment
	if not save_game():
		settings["shop_inventory"] = previous_inventory
		settings["field_status"] = previous_status
		settings["field_equipment"] = previous_equipment
		settings["rescue_tool_loadout"] = previous_loadout
		return {"success": false, "message": "Your item could not be saved. It remains in your field bag."}
	return {"success": true, "item": item, "status": status, "equipment": equipment, "remaining": quantity, "message": result_message}


func collect_field_item(item_id: String, quantity: int = 1) -> Dictionary:
	var clean_id := item_id.strip_edges().to_lower()
	var free_finds := ["apple", "banana", "mango", "guava", "orange", "papaya", "coconut", "jamun", "wood_apple", "lemon", "rainwater", "firewood", "fallen_branch", "clean_cloth"]
	if not free_finds.has(clean_id):
		return {"success": false, "message": "This resource cannot be collected in this area."}
	if quantity < 1 or quantity > 10:
		return {"success": false, "message": "Choose a collection amount from one to ten."}
	var inventory := get_shop_inventory()
	var current := maxi(0, int(inventory.get(clean_id, 0)))
	if current + quantity > NightriftEconomy.SHOP_MAX_STACK_PER_ITEM:
		return {"success": false, "message": "Your carried amount is full."}
	inventory[clean_id] = current + quantity
	settings["shop_inventory"] = inventory
	if not save_game():
		return {"success": false, "message": "The collected items could not be saved. Please try again."}
	return {"success": true, "item_id": clean_id, "quantity": quantity, "total": current + quantity, "message": "%d collected and added to your field bag." % quantity}


func get_field_equipment() -> Dictionary:
	var stored: Variant = settings.get("field_equipment", {})
	return stored.duplicate(true) if typeof(stored) == TYPE_DICTIONARY else {}


func get_forest_food_resources(region_seed: int, tree_count: int = 1200) -> Array[Dictionary]:
	return NightriftEconomy.generated_forest_food(region_seed, tree_count)


func _remember_completed_mission_run(run_id: String) -> void:
	if run_id.is_empty() or completed_mission_run_ids.has(run_id):
		return
	completed_mission_run_ids.append(run_id)
	# Keep a bounded history while comfortably covering recent interrupted sessions.
	while completed_mission_run_ids.size() > 512:
		completed_mission_run_ids.pop_front()


func clear_journey_checkpoint() -> void:
	journey_checkpoint.clear()
	save_game()


func record_story_result(story_id: String, result: Dictionary) -> Array:
	var run_id := String(result.get("mission_run_id", "")).strip_edges()
	if not run_id.is_empty() and completed_mission_run_ids.has(run_id):
		return []
	if not run_id.is_empty():
		_remember_completed_mission_run(run_id)
	# Mission rewards use the single NIGHTRIFT economy ruleset. A run ID prevents
	# the same completed run from paying out more than once.
	var experience_reward := maxi(0, int(result.get("experience_reward", 0)))
	experience_points += experience_reward
	var mission_reward_data := result.duplicate(true)
	mission_reward_data["score"] = clampi(int(result.get("score", 0)), 0, 100)
	var credit_reward := NightriftEconomy.mission_reward(mission_reward_data)
	var credits_added := add_wallet_cash(credit_reward)
	achievements["last_nightrift_credit_reward"] = credits_added
	var newly_unlocked: Array = []
	var prev: Dictionary = story_results.get(story_id, {})
	var t: float = float(result.get("time", 0.0))
	var prev_t: float = float(prev.get("best_time", 0.0))
	var best_time: float = t
	if prev_t > 0.0:
		best_time = minf(prev_t, t) if t > 0.0 else prev_t
	story_results[story_id] = {
		"completed": true,
		"best_score": maxi(int(prev.get("best_score", 0)), int(result.get("score", 0))),
		"stars": maxi(int(prev.get("stars", 0)), int(result.get("stars", 0))),
		"best_time": best_time,
		"runs": int(prev.get("runs", 0)) + 1,
		"last_tips": int(result.get("tips", 0)),
	}
	if not bool(achievements.get("first_journey", false)):
		achievements["first_journey"] = true
		newly_unlocked.append("First Guardian: completed your first journey.")
	if int(result.get("stars", 0)) >= 3 and not bool(achievements.get("three_star", false)):
		achievements["three_star"] = true
		newly_unlocked.append("Careful Guardian: earned three stars in a journey.")
	if completed_count() >= 3 and not bool(achievements.get("halfway_guardian", false)):
		achievements["halfway_guardian"] = true
		newly_unlocked.append("Forest Friend: completed three journeys.")
	if completed_count() >= StoryData.count() and not bool(achievements.get("all_journeys", false)):
		achievements["all_journeys"] = true
		newly_unlocked.append("Guardian of the Forest: completed every journey.")
	save_game()
	return newly_unlocked


func get_chapter_label() -> String:
	return "Operation %d" % (survival_runs + 1)


func get_pacing_report() -> Dictionary:
	return {
		"operation": survival_runs + 1,
		"completed_operations": survival_runs,
		"played": total_play_seconds,
		"target": TOTAL_TARGET_SECONDS,
		"percent": clampf(total_play_seconds / TOTAL_TARGET_SECONDS, 0.0, 1.0) * 100.0,
	}


func format_time(seconds: float) -> String:
	var s: int = maxi(0, int(seconds))
	return "%02d:%02d" % [s / 60, s % 60]


# ---------------------------------------------------------------- settings

func set_setting(key: String, value: Variant, save: bool = true) -> void:
	settings[key] = value
	settings_changed.emit()
	if save:
		save_game()


func complete_accessibility_setup(accessibility_on: bool, voice_on: bool) -> void:
	settings["setup_completed"] = true
	settings["accessibility_enabled"] = accessibility_on
	settings["voice_enabled"] = voice_on
	settings["auto_read"] = accessibility_on and voice_on
	settings["screen_reader_preference_set"] = true
	if not accessibility_on:
		settings["high_contrast"] = false
		settings["reduce_motion"] = false
		settings["text_size"] = 36
	settings_changed.emit()
	save_game()


func reset_progress() -> void:
	story_results.clear()
	achievements.clear()
	survival_score = 0
	experience_points = 0
	survival_runs = 0
	completed_mission_run_ids.clear()
	journey_checkpoint.clear()
	total_play_seconds = 0.0
	current_story_index = 0
	save_game()


# ---------------------------------------------------------------- world discovery

func record_discovered_region(region: Dictionary) -> bool:
	var chunk_x := int(region.get("chunk_x", 0))
	var chunk_z := int(region.get("chunk_z", 0))
	var region_seed := int(region.get("seed", 0))
	var region_id := "%d:%d:%d" % [region_seed, chunk_x, chunk_z]
	var stored: Variant = achievements.get("discovered_world_regions", [])
	var discovered: Array = stored if typeof(stored) == TYPE_ARRAY else []
	for entry in discovered:
		if typeof(entry) == TYPE_DICTIONARY and String(entry.get("id", "")) == region_id:
			achievements["current_world_region_id"] = region_id
			return false
	var record := {
		"id": region_id,
		"region_name": String(region.get("region_name", "Discovered region")),
		"biome_name": String(region.get("biome_name", "Wildlands")),
		"setting": String(region.get("setting", "jungle")),
		"continent": String(region.get("continent", "Unknown region")),
		"latitude": float(region.get("latitude", 0.0)),
		"longitude": float(region.get("longitude", 0.0)),
		"landmark": String(region.get("landmark", "Ranger landmark")),
		"chunk_x": chunk_x,
		"chunk_z": chunk_z,
		"discovered_unix": int(Time.get_unix_time_from_system())
	}
	discovered.append(record)
	while discovered.size() > 300:
		discovered.pop_front()
	achievements["discovered_world_regions"] = discovered
	achievements["current_world_region_id"] = region_id
	achievements["world_regions_discovered"] = discovered.size()
	save_game()
	return true


func get_discovered_world_regions() -> Array:
	var stored: Variant = achievements.get("discovered_world_regions", [])
	if typeof(stored) != TYPE_ARRAY:
		return []
	return stored.duplicate(true)


func get_current_discovered_world_region() -> Dictionary:
	var current_id := String(achievements.get("current_world_region_id", ""))
	for entry in get_discovered_world_regions():
		if typeof(entry) == TYPE_DICTIONARY and String(entry.get("id", "")) == current_id:
			return entry
	var discovered := get_discovered_world_regions()
	if not discovered.is_empty() and typeof(discovered.back()) == TYPE_DICTIONARY:
		return discovered.back()
	return {}


# ---------------------------------------------------------------- local save

func save_game() -> bool:
	if not OS.has_feature("debug") and not has_niharika_guardian_access():
		if clock_running:
			safety_last_active_unix = int(Time.get_unix_time_from_system())
		safety_accounts[_active_economy_key] = {
			"session_play_seconds": session_play_seconds,
			"safety_break_until_unix": safety_break_until_unix,
			"safety_window_started_unix": safety_window_started_unix,
			"safety_sessions_completed": safety_sessions_completed,
			"safety_last_active_unix": safety_last_active_unix
		}
	var user_directory := ProjectSettings.globalize_path("user://")
	var directory_result := DirAccess.make_dir_recursive_absolute(user_directory)
	if directory_result != OK and directory_result != ERR_ALREADY_EXISTS:
		return false
	var data := {
		"version": SAVE_VERSION,
		"saved_unix": Time.get_unix_time_from_system(),
		"current_story_index": current_story_index,
		"total_play_seconds": total_play_seconds,
		"session_play_seconds": session_play_seconds,
		"safety_break_until_unix": safety_break_until_unix,
		"safety_window_started_unix": safety_window_started_unix,
		"safety_sessions_completed": safety_sessions_completed,
		"safety_last_active_unix": safety_last_active_unix,
		"safety_accounts": safety_accounts,
		"story_results": story_results,
		"journey_checkpoint": journey_checkpoint,
		"achievements": achievements,
		"survival_score": survival_score,
		"experience_points": experience_points,
		"survival_runs": survival_runs,
		"completed_mission_run_ids": completed_mission_run_ids,
		"karma_score": karma_score,
		"wallet_cash": wallet_cash,
		"bank_balance": bank_balance,
		"bank_account_id": bank_account_id,
		"shop_inventory": settings.get("shop_inventory", {}),
		"owned_properties": settings.get("owned_properties", []),
		"active_economy_key": _active_economy_key,
		"economy_accounts": economy_accounts,
		"settings": settings,
	}
	var f := FileAccess.open(SAVE_TMP, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	var dir := DirAccess.open("user://")
	if dir == null:
		return false
	# Keep the last good save until the new file has been moved into place.
	if dir.file_exists(SAVE_BACKUP.get_file()):
		dir.remove(SAVE_BACKUP.get_file())
	if dir.file_exists(SAVE_PATH.get_file()):
		if dir.rename(SAVE_PATH.get_file(), SAVE_BACKUP.get_file()) != OK:
			return false
	if dir.rename(SAVE_TMP.get_file(), SAVE_PATH.get_file()) != OK:
		if dir.file_exists(SAVE_BACKUP.get_file()) and not dir.file_exists(SAVE_PATH.get_file()):
			dir.rename(SAVE_BACKUP.get_file(), SAVE_PATH.get_file())
		return false
	if not _cloud_user_id.is_empty() and not _cloud_access_token.is_empty():
		_queue_cloud_save(_read_save_dictionary(SAVE_PATH))
	return true



# Online accounts get a private cloud backup. Guest play remains local-only.
# The database Row Level Security policy binds every save to the signed-in user.
func set_online_session(access_token: String) -> void:
	_cloud_access_token = access_token.strip_edges()
	_cloud_user_id = _user_id_from_access_token(_cloud_access_token)
	if _cloud_access_token.is_empty() or _cloud_user_id.is_empty():
		clear_online_session()
		return
	_start_cloud_sync()


func clear_online_session() -> void:
	_cloud_access_token = ""
	_cloud_user_id = ""
	_cloud_sync_pending = false


func _user_id_from_access_token(token: String) -> String:
	var parts := token.split(".")
	if parts.size() < 2:
		return ""
	var encoded := String(parts[1]).replace("-", "+").replace("_", "/")
	while encoded.length() % 4 != 0:
		encoded += "="
	var decoded := Marshalls.base64_to_raw(encoded).get_string_from_utf8()
	var claims: Variant = JSON.parse_string(decoded)
	if typeof(claims) != TYPE_DICTIONARY:
		return ""
	return String(claims.get("sub", "")).strip_edges()


func _cloud_headers(prefer: String = "") -> PackedStringArray:
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"apikey: " + CLOUD_PUBLISHABLE_KEY,
		"Authorization: Bearer " + _cloud_access_token
	])
	if not prefer.is_empty():
		headers.append("Prefer: " + prefer)
	return headers


func _start_cloud_sync() -> void:
	if _cloud_request == null or _cloud_request_busy() or _cloud_user_id.is_empty():
		return
	_cloud_request_action = "download"
	_cloud_request_in_flight = true
	var url := CLOUD_SAVE_URL + "?user_id=eq." + _cloud_user_id.uri_encode() + "&select=save_data,saved_unix&limit=1"
	var error := _cloud_request.request(url, _cloud_headers(), HTTPClient.METHOD_GET)
	if error != OK:
		_cloud_request_action = ""
		_cloud_request_in_flight = false


func _cloud_request_busy() -> bool:
	return _cloud_request_in_flight


func _queue_cloud_save(snapshot: Dictionary) -> void:
	if snapshot.is_empty() or _cloud_user_id.is_empty() or _cloud_access_token.is_empty():
		return
	if _cloud_request_busy():
		_cloud_sync_pending = true
		return
	_cloud_request_action = "upload"
	_cloud_request_in_flight = true
	var payload := {"user_id": _cloud_user_id, "save_data": snapshot, "saved_unix": int(snapshot.get("saved_unix", Time.get_unix_time_from_system()))}
	var error := _cloud_request.request(CLOUD_SAVE_URL + "?on_conflict=user_id", _cloud_headers("resolution=merge-duplicates,return=minimal"), HTTPClient.METHOD_POST, JSON.stringify(payload))
	if error != OK:
		_cloud_request_action = ""
		_cloud_request_in_flight = false


func _on_cloud_request_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var action := _cloud_request_action
	_cloud_request_action = ""
	_cloud_request_in_flight = false
	if action == "download" and response_code >= 200 and response_code < 300:
		var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
		var cloud_snapshot: Dictionary = {}
		if typeof(parsed) == TYPE_ARRAY and not parsed.is_empty() and typeof(parsed[0]) == TYPE_DICTIONARY:
			var candidate: Variant = parsed[0].get("save_data", {})
			if typeof(candidate) == TYPE_DICTIONARY:
				cloud_snapshot = candidate
		var local_snapshot := _read_save_dictionary(SAVE_PATH)
		if not cloud_snapshot.is_empty() and int(cloud_snapshot.get("saved_unix", 0)) > int(local_snapshot.get("saved_unix", 0)):
			var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
			if file != null:
				file.store_string(JSON.stringify(cloud_snapshot, "\t"))
				file.close()
				load_game()
		else:
			_queue_cloud_save(local_snapshot)
	elif action == "upload" and (response_code < 200 or response_code >= 300):
		push_warning("NIGHTRIFT cloud backup could not be updated. Local progress is still saved on this device.")
	if _cloud_sync_pending:
		_cloud_sync_pending = false
		_queue_cloud_save(_read_save_dictionary(SAVE_PATH))


func _read_save_dictionary(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var data: Dictionary = parsed
	var version := int(data.get("version", 0))
	if version < 1 or version > SAVE_VERSION:
		return {}
	return data


func load_game() -> bool:
	var d := _read_save_dictionary(SAVE_PATH)
	if d.is_empty():
		d = _read_save_dictionary(SAVE_BACKUP)
	if d.is_empty():
		return false
	current_story_index = clampi(int(d.get("current_story_index", 0)), 0, StoryData.count() - 1)
	total_play_seconds = maxf(0.0, float(d.get("total_play_seconds", 0.0)))
	session_play_seconds = maxf(0.0, float(d.get("session_play_seconds", 0.0)))
	safety_break_until_unix = maxi(0, int(d.get("safety_break_until_unix", 0)))
	safety_window_started_unix = maxi(0, int(d.get("safety_window_started_unix", 0)))
	safety_sessions_completed = clampi(int(d.get("safety_sessions_completed", 0)), 0, SAFETY_MAX_SESSIONS)
	safety_last_active_unix = maxi(0, int(d.get("safety_last_active_unix", 0)))
	var saved_safety_accounts: Variant = d.get("safety_accounts", {})
	if typeof(saved_safety_accounts) == TYPE_DICTIONARY:
		safety_accounts = saved_safety_accounts
	_safety_lock_was_active = get_safety_remaining() > 0
	if not _safety_lock_was_active and session_play_seconds >= SAFETY_LIMIT_SECONDS:
		session_play_seconds = 0.0
		_safety_warning_sent = false
	var sr: Variant = d.get("story_results", {})
	if typeof(sr) == TYPE_DICTIONARY:
		story_results = sr
	var cp: Variant = d.get("journey_checkpoint", {})
	if typeof(cp) == TYPE_DICTIONARY:
		journey_checkpoint = cp
	var saved_achievements: Variant = d.get("achievements", {})
	if typeof(saved_achievements) == TYPE_DICTIONARY:
		achievements = saved_achievements
	var legacy_discoveries: Variant = d.get("field_discoveries", {})
	if typeof(legacy_discoveries) == TYPE_DICTIONARY:
		var migrated_ids: Array = achievements.get("world_activity_ids", [])
		for legacy_id in (legacy_discoveries as Dictionary).keys():
			var clean_legacy_id := String(legacy_id)
			if not migrated_ids.has(clean_legacy_id):
				migrated_ids.append(clean_legacy_id)
		achievements["world_activity_ids"] = migrated_ids
		achievements["world_activities_completed"] = maxi(int(achievements.get("world_activities_completed", 0)), migrated_ids.size())
		achievements.erase("field_discoveries")
	survival_score = maxi(0, int(d.get("survival_score", 0)))
	experience_points = maxi(0, int(d.get("experience_points", 0)))
	survival_runs = maxi(0, int(d.get("survival_runs", 0)))
	completed_mission_run_ids.clear()
	var saved_run_ids: Variant = d.get("completed_mission_run_ids", [])
	if typeof(saved_run_ids) == TYPE_ARRAY:
		for saved_run_id in saved_run_ids:
			var clean_run_id := String(saved_run_id).strip_edges()
			if not clean_run_id.is_empty() and not completed_mission_run_ids.has(clean_run_id):
				completed_mission_run_ids.append(clean_run_id)
	karma_score = clampi(int(d.get("karma_score", 0)), -1000, 1000)
	wallet_cash = maxi(0, int(d.get("wallet_cash", NightriftEconomy.STARTING_WALLET_CASH)))
	bank_balance = maxi(0, int(d.get("bank_balance", NightriftEconomy.STARTING_BANK_BALANCE)))
	_clamp_active_profile_cash()
	bank_account_id = String(d.get("bank_account_id", ""))
	var saved_shop_inventory: Variant = d.get("shop_inventory", {})
	settings["shop_inventory"] = saved_shop_inventory.duplicate(true) if typeof(saved_shop_inventory) == TYPE_DICTIONARY else {}
	settings["owned_properties"] = d.get("owned_properties", settings.get("owned_properties", [])).duplicate(true)
	_active_economy_key = String(d.get("active_economy_key", "guest")).strip_edges().to_lower()
	if _active_economy_key.is_empty():
		_active_economy_key = "guest"
	var saved_economy_accounts: Variant = d.get("economy_accounts", {})
	if typeof(saved_economy_accounts) == TYPE_DICTIONARY:
		economy_accounts = saved_economy_accounts
	if safety_accounts.is_empty():
		safety_accounts[_active_economy_key] = {
			"session_play_seconds": session_play_seconds,
			"safety_break_until_unix": safety_break_until_unix,
			"safety_window_started_unix": safety_window_started_unix,
			"safety_sessions_completed": safety_sessions_completed,
			"safety_last_active_unix": safety_last_active_unix
		}
	# Preserve the old score-based level when upgrading saves created before mission-based levels.
	if int(d.get("version", 1)) < 3 and survival_runs == 0 and survival_score >= 250:
		survival_runs = int(floor(float(survival_score) / 250.0)) * SURVIVAL_MISSIONS_PER_LEVEL
	var st: Variant = d.get("settings", {})
	if typeof(st) == TYPE_DICTIONARY:
		for k in st:
			if settings.has(k):
				settings[k] = st[k]
	if not bool(settings.get("economy_initialized", false)):
		settings["economy_initialized"] = true
		if not d.has("wallet_cash"):
			wallet_cash = NightriftEconomy.STARTING_WALLET_CASH
	if bank_account_id.is_empty():
		bank_account_id = "NR-" + str(abs(hash("NIGHTRIFT:" + _active_economy_key))).pad_zeros(10)
	var saved_avatar := String(settings.get("avatar", ""))
	if saved_avatar in ["male", "female"]:
		settings["avatar"] = normalize_avatar_id(saved_avatar)
	elif saved_avatar != "" and normalize_avatar_id(saved_avatar) == "":
		settings["avatar"] = "aarohi" if saved_avatar in ["nira", "anaya"] else "arjun"
	settings_changed.emit()
	return true


# ------------------------------------------- future online sync (STUB ONLY)
# No networking exists in this build. These methods only define the seam.

func register_sync_provider(provider: RefCounted) -> void:
	_sync_provider = provider


func is_sync_available() -> bool:
	return false


func build_sync_snapshot() -> Dictionary:
	return {
		"schema": SAVE_VERSION,
		"story_results": story_results.duplicate(true),
		"total_play_seconds": total_play_seconds,
	}


func request_sync() -> Dictionary:
	return {"ok": false, "status": "offline_build", "message": "Progress stays on this device."}


func apply_sync_snapshot(_snapshot: Dictionary) -> bool:
	return false
