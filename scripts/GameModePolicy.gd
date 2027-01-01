class_name GameModePolicy
extends RefCounted
## Shared rules for local play. Guest/local play is a self-contained Survivor
## experience; it never participates in shared ownership or online commerce.

const OFFLINE_SURVIVOR_DAILY_MISSION_LIMIT := 5
const DAY_KEY := "offline_survivor_day"
const USED_KEY := "offline_survivor_missions_used"

static func is_offline_survivor_mode(settings: Dictionary) -> bool:
	return String(settings.get("account_mode", "guest")).strip_edges().to_lower() != "online"

static func missions_used(settings: Dictionary) -> int:
	var today := Time.get_date_string_from_system()
	if String(settings.get(DAY_KEY, "")) != today:
		return 0
	return clampi(int(settings.get(USED_KEY, 0)), 0, OFFLINE_SURVIVOR_DAILY_MISSION_LIMIT)

static func can_start_mission(settings: Dictionary) -> bool:
	if not is_offline_survivor_mode(settings):
		return true
	return missions_used(settings) < OFFLINE_SURVIVOR_DAILY_MISSION_LIMIT

static func record_mission_start(settings: Dictionary) -> void:
	if not is_offline_survivor_mode(settings):
		return
	var today := Time.get_date_string_from_system()
	if String(settings.get(DAY_KEY, "")) != today:
		settings[DAY_KEY] = today
		settings[USED_KEY] = 0
	settings[USED_KEY] = missions_used(settings) + 1

static func missions_remaining(settings: Dictionary) -> int:
	if not is_offline_survivor_mode(settings):
		return -1
	return maxi(0, OFFLINE_SURVIVOR_DAILY_MISSION_LIMIT - missions_used(settings))
