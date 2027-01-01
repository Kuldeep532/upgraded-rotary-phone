class_name WorldCity
extends Node3D

const CinematicBeatDirector = preload("res://scripts/CinematicBeatDirector.gd")
const RESCUE_TOOL_NAMES := {
	"ranger_sidearm":"Ranger Sidearm",
	"ranger_carbine":"Ranger Carbine",
	"ranger_shotgun":"Ranger Shotgun",
	"guardian_pulse_launcher":"Guardian Pulse Launcher",
	"ranger_bow":"Ranger Bow",
	"rescue_net_launcher":"Rescue Net Launcher"
}
const RESCUE_TOOL_RULES := {
	"ranger_sidearm":{"range":16.0,"strength":1,"method":"Precision Restraint"},
	"ranger_carbine":{"range":24.0,"strength":2,"method":"Tether Restraint"},
	"ranger_shotgun":{"range":9.0,"strength":3,"method":"Wide Net Restraint"},
	"guardian_pulse_launcher":{"range":22.0,"strength":2,"method":"Guardian Pulse Restraint"},
	"ranger_bow":{"range":20.0,"strength":1,"method":"Quiet Tether Restraint"},
	"rescue_net_launcher":{"range":24.0,"strength":2,"method":"Rescue Net"}
}
## Full-screen third-person 3D world for the story adventure.
## Fully procedural: primitive meshes, two tiny shaders, CPU rain. No image files.
## Drag horizontally to adjust the camera angle. Reduce motion stops ambient movement.

signal thunder
signal wildlife_call_requested(species: String, kind: String, distance: float)
signal daisy_alert_requested(message: String)
signal survival_health_changed(current_health: int, maximum_health: int)
signal impact_sound_requested(sound_name: String)
signal water_state_changed(is_in_water: bool)
signal wildlife_threat_state_changed(state: String, species: String, distance: float)
signal vehicle_sound_requested(sound_kind: String)
signal vehicle_nearby_changed(vehicle_name: String, distance: float)
signal endless_region_discovered(region: Dictionary)
signal combat_event(message: String, sound_name: String)

const SETTINGS := {
	"desert": {"sky": Color(0.78, 0.67, 0.48), "ground": Color(0.72, 0.53, 0.29), "trees": 0, "river": false, "fall": false, "rain": false, "hut": false, "flash": false, "light": 1.18, "sun": Color(1.0, 0.82, 0.56)},
	"jungle": {"sky": Color(0.55, 0.8, 0.72), "ground": Color(0.1, 0.36, 0.16), "trees": 60, "river": false, "fall": false, "rain": false, "hut": false, "flash": false, "light": 1.0, "sun": Color(1.0, 0.97, 0.85)},
	"city": {"sky": Color(0.42, 0.58, 0.72), "ground": Color(0.19, 0.22, 0.25), "trees": 0, "river": false, "fall": false, "rain": false, "hut": false, "flash": false, "light": 0.95, "sun": Color(1.0, 0.91, 0.76)},
	"island": {"sky": Color(0.42, 0.72, 0.86), "ground": Color(0.72, 0.62, 0.38), "trees": 10, "river": false, "fall": false, "rain": false, "hut": false, "flash": false, "light": 1.05, "sun": Color(1.0, 0.96, 0.82)},
	"waterfall": {"sky": Color(0.62, 0.82, 0.88), "ground": Color(0.14, 0.4, 0.2), "trees": 32, "river": true, "fall": true, "rain": false, "hut": false, "flash": false, "light": 1.0, "sun": Color(1.0, 0.98, 0.9)},
	"river": {"sky": Color(0.6, 0.8, 0.9), "ground": Color(0.16, 0.42, 0.2), "trees": 26, "river": true, "fall": false, "rain": false, "hut": false, "flash": false, "light": 1.0, "sun": Color(1.0, 0.97, 0.88)},
	"deep_river": {"sky": Color(0.32, 0.48, 0.58), "ground": Color(0.12, 0.25, 0.19), "trees": 20, "river": true, "fall": false, "rain": false, "hut": false, "flash": false, "light": 0.82, "sun": Color(0.78, 0.86, 0.9)},
	"swamp": {"sky": Color(0.38, 0.58, 0.55), "ground": Color(0.16, 0.29, 0.18), "trees": 30, "river": true, "fall": false, "rain": false, "hut": false, "flash": false, "light": 0.88, "sun": Color(0.78, 0.88, 0.72)},
	"storm": {"sky": Color(0.12, 0.14, 0.2), "ground": Color(0.07, 0.2, 0.11), "trees": 38, "river": false, "fall": false, "rain": true, "hut": false, "flash": true, "light": 0.35, "sun": Color(0.7, 0.75, 0.9)},
	"hut": {"sky": Color(0.14, 0.16, 0.22), "ground": Color(0.07, 0.2, 0.11), "trees": 22, "river": false, "fall": false, "rain": true, "hut": true, "flash": false, "light": 0.4, "sun": Color(0.7, 0.75, 0.9)},
	"dawn": {"sky": Color(0.98, 0.72, 0.55), "ground": Color(0.18, 0.5, 0.22), "trees": 32, "river": true, "fall": false, "rain": false, "hut": false, "flash": false, "light": 1.1, "sun": Color(1.0, 0.8, 0.6)},
	"mountain": {"sky": Color(0.48, 0.72, 0.88), "ground": Color(0.25, 0.34, 0.25), "trees": 18, "river": true, "fall": false, "rain": false, "hut": false, "flash": false, "light": 1.0, "sun": Color(1.0, 0.96, 0.86)},
	"snow": {"sky": Color(0.66, 0.78, 0.9), "ground": Color(0.78, 0.84, 0.9), "trees": 12, "river": true, "fall": false, "rain": false, "hut": false, "flash": false, "light": 0.92, "sun": Color(0.82, 0.9, 1.0)},
	"meadow": {"sky": Color(0.62, 0.82, 0.92), "ground": Color(0.24, 0.48, 0.18), "trees": 12, "river": false, "fall": false, "rain": false, "hut": false, "flash": false, "light": 1.12, "sun": Color(1.0, 0.98, 0.84)},
	"forest_night": {"sky": Color(0.035, 0.07, 0.15), "ground": Color(0.035, 0.16, 0.09), "trees": 42, "river": false, "fall": false, "rain": false, "hut": false, "flash": false, "light": 0.28, "sun": Color(0.35, 0.48, 0.82)},
	"lakeside": {"sky": Color(0.5, 0.72, 0.82), "ground": Color(0.18, 0.38, 0.2), "trees": 24, "river": true, "fall": false, "rain": false, "hut": false, "flash": false, "light": 0.92, "sun": Color(0.92, 0.94, 0.88)},
	"bamboo_grove": {"sky": Color(0.58, 0.78, 0.7), "ground": Color(0.12, 0.32, 0.14), "trees": 42, "river": false, "fall": false, "rain": false, "hut": false, "flash": false, "light": 0.96, "sun": Color(0.95, 0.98, 0.82)},
	"sunset_ridge": {"sky": Color(0.96, 0.48, 0.32), "ground": Color(0.28, 0.28, 0.2), "trees": 10, "river": false, "fall": false, "rain": false, "hut": false, "flash": false, "light": 0.88, "sun": Color(1.0, 0.62, 0.36)},
	"crystal_lake": {"sky": Color(0.45, 0.78, 0.88), "ground": Color(0.16, 0.34, 0.24), "trees": 18, "river": true, "fall": false, "rain": false, "hut": false, "flash": false, "light": 1.04, "sun": Color(0.88, 0.98, 1.0)},
	"autumn_forest": {"sky": Color(0.78, 0.65, 0.48), "ground": Color(0.32, 0.25, 0.14), "trees": 34, "river": false, "fall": false, "rain": false, "hut": false, "flash": false, "light": 0.9, "sun": Color(1.0, 0.78, 0.5)},
}

const ProceduralFloraLibrary = preload("res://scripts/ProceduralFloraLibrary.gd")
const ProceduralThornLibrary = preload("res://scripts/ProceduralThornLibrary.gd")

const WATER_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 col = vec3(0.12, 0.45, 0.7);
uniform float flow_speed = 1.0;
uniform float wave_strength = 0.08;
void fragment() {
	float w = sin(UV.x * 24.0 + TIME * 1.8 * flow_speed) * 0.5 + sin(UV.y * 18.0 - TIME * 1.2 * flow_speed) * 0.5;
	ALBEDO = col + vec3(wave_strength) * w;
	ALPHA = 0.85;
	ROUGHNESS = 0.15;
}
"""

const FALL_SHADER := """
shader_type spatial;
render_mode cull_disabled, unshaded;
void fragment() {
	float s = fract(UV.y * 5.0 - TIME * 1.2 + sin(UV.x * 30.0) * 0.2);
	vec3 c = mix(vec3(0.55, 0.8, 0.95), vec3(1.0), smoothstep(0.55, 1.0, s));
	ALBEDO = c;
	ALPHA = 0.9;
}
"""

var active: bool = true
var last_move_succeeded: bool = false
var reduce_motion: bool = false
var current: String = ""
var _performance_profile: String = "balanced"
var _surface_hazard_zones: Array[Dictionary] = []
var _well_positions: Array[Vector3] = []
var _surface_slide_velocity := Vector3.ZERO
var _surface_slide_remaining: float = 0.0
var _surface_slide_kind: String = ""
var _flight_active: bool = false
var _flight_velocity := Vector3.ZERO
var _flight_remaining: float = 0.0
var _flight_control_axis := Vector2.ZERO
var _flight_opens_special_crossing: bool = false

var _stage: Node3D = null
var _cam: Camera3D
var _env: Environment
var _sun: DirectionalLight3D
var _cfg: Dictionary = {}
var _angle: float = 0.0
var _camera_view_index: int = 0
var _flash: float = 0.0
var _flash_timer: float = 8.0
var _base_ambient: float = 0.6
var _avatar_body: MeshInstance3D
var _avatar_head: MeshInstance3D
var _avatar_rig: ProceduralRanger
var _niharika_rig: ProceduralRanger
var _kavyanshu_rig: ProceduralRanger
var _daisy_root: Node3D
var _aira_root: Node3D
var _daisy_body: MeshInstance3D
var _daisy_head: MeshInstance3D
var _daisy_muzzle: MeshInstance3D
var _daisy_tail: MeshInstance3D
var _daisy_legs: Array[MeshInstance3D] = []
var _daisy_animation_time: float = 0.0
var _weapon_cooldown: float = 0.0
var _guardian_power_cooldown: float = 0.0
var _guardian_shield_timer: float = 0.0
var _guardian_auto_rescue_cooldown: float = 0.0
var _guardian_auto_intercept_cooldown: float = 0.0
var _selected_deterrent_name: String = "Sonic Deterrent"
var _daisy_threat_alerted: bool = false
var _survival_health: int = 100
var _fall_in_progress: bool = false
var _impact_cooldown: float = 0.0
var _was_in_water: bool = false
var _water_exposure_time: float = 0.0
var _water_damage_timer: float = 0.0
var _wildlife_attack_cooldown: float = 0.0
var _nagini_rescue_cooldown: float = 0.0
var _wildlife_threat_state: String = "clear"
var _vehicle_roots: Array[Dictionary] = []
var _aircraft_root: Node3D
var _aircraft_propellers: Array[Node3D] = []
var _aircraft_pass_timer: float = 24.0
var _aircraft_pass_active: bool = false
var _vehicle_audio_cooldown: float = 0.0
var _last_vehicle_nearby_name: String = ""
var _boarded_vehicle: Node3D
var _boarded_vehicle_kind: String = ""
var _travel_history: Array[Vector3] = []
var _mission_teleport_completed: bool = false
var _mission_airlift_completed: bool = false
const MAX_TRAVEL_HISTORY_POINTS := 240
const SURVIVAL_MAX_HEALTH := 100
const VEHICLE_WORKSHOP_POSITION := Vector3(34.0, 0.0, 0.0)
const VEHICLE_MAX_CONDITION := 100
var _avatar_moving_timer: float = 0.0
var _avatar_move_tween: Tween
var _player_position := Vector3.ZERO
var _last_non_city_position := Vector3.ZERO
var _tree_positions: Array[Vector3] = []
var _building_collision_obstacles: Array[Dictionary] = []
var _city_district_root: Node3D
var _city_district_seed: int = 0
var _city_district_center := Vector2i(999999, 999999)
var _city_completed_buildings: Dictionary = {}
var _city_shop_stock_by_id: Dictionary = {}
var _inside_building: bool = false
var _building_return_position: Vector3 = Vector3.ZERO
var _interior_root: Node3D
var _active_building_data: Dictionary = {}
var _active_building_obstacle_index: int = -1
var _active_building_service_position: Vector3 = Vector3.ZERO
var _active_building_cover_obstacles: Array[Dictionary] = []
var _station_medkit_used: bool = false
var _station_supplies_claimed: bool = false
var _interior_exit_position: Vector3 = Vector3.ZERO
var _tree_pack_variants: Dictionary = {}
var _tree_pack_loaded: bool = false
const TREE_PACK_SCENE := "res://assets/Sketch/GravelRallyTrees/scene.gltf"
var _sway_nodes: Array[MeshInstance3D] = []
var _clouds: Array[MeshInstance3D] = []
var _avatar_eyes: Array[MeshInstance3D] = []
var _avatar_mouth: MeshInstance3D
var _world_time: float = 0.0
var _climb_in_progress: bool = false
var _scene_info: Dictionary = {}
var _cast_rigs: Array[ProceduralRanger] = []
var _rescue_victim: ProceduralRanger = null
var _episode_key: String = ""
var _episode_elapsed: float = 0.0
var _weather_timer: float = 42.0
var _weather_state: String = "clear"
var _day_hour: float = 8.0
var _is_night: bool = false
var _is_cold: bool = false
var _rain_particles: CPUParticles3D
var _cold_breath: CPUParticles3D
var _water_materials: Array[ShaderMaterial] = []
var _campfire_root: Node3D
var _campfire_light: OmniLight3D
var _signal_fire_active: bool = false
var _campfire_flames: Array[MeshInstance3D] = []
var _animal_roots: Array[Dictionary] = []
var _visible_animal_names: Array[String] = []
var _wildlife_call_timer: float = 6.0
var _trail_points: Array[Vector3] = []
var _trail_width: float = 3.0
var _mission_site_position := Vector3.ZERO
var _teleport_return_position := Vector3.ZERO
var _teleport_return_available: bool = false
var _special_crossing_open: bool = false
var _mission_site_marker: MeshInstance3D
var _mission_site_beacon: MeshInstance3D
var _mission_site_light: OmniLight3D
var _endless_roaming: bool = false
var _endless_seed: int = 20261226
var _endless_chunks: Dictionary = {}
var _endless_pending_chunks: Array[Dictionary] = []
var _endless_center_chunk := Vector2i(999999, 999999)
var _endless_region: Dictionary = {}
var _endless_region_changed: bool = false
var _safe_lobby_built: bool = false
var _region_route_active: bool = false
var _region_route_target := Vector3.ZERO
var _region_route_target_chunk := Vector2i.ZERO
var _region_route_is_return: bool = false
var _bandit_nodes: Array[Dictionary] = []
var _pickup_nodes: Array[Dictionary] = []
var _fish_nodes: Array[Dictionary] = []
var _selected_weapon: String = ""
var _owned_weapons: Array[String] = []
var _weapon_ammo: int = 0
var _food_count: int = 0
var _water_count: int = 0
var _hunger_level: int = 100
var _thirst_level: int = 100
var _needs_tick: float = 0.0
var _deprivation_tick: float = 0.0
var _recovered_supply_count: int = 0
var _mission_delivery_crates_collected: int = 0
var _bandit_attack_cooldown: float = 0.0
var _combat_cooldown: float = 0.0
var _fish_animation_time: float = 0.0
var _team_mission_active: bool = false
var _free_vehicle_mode: String = ""
var _free_vehicle_root: Node3D
var _free_vehicle_distance: float = 0.0
var _free_vehicle_elapsed: float = 0.0
var _free_vehicle_race_finished: bool = false
var _free_vehicle_audio_cooldown: float = 0.0
var _free_vehicle_checkpoints: Array[Vector3] = []
var _free_vehicle_checkpoint_nodes: Array[Node3D] = []
var _free_vehicle_checkpoint_index: int = 0
var _free_vehicle_propellers: Array[Node3D] = []
const FREE_RACE_DISTANCE := 850.0
const FREE_RACE_CHECKPOINT_COUNT := 5


func _ready() -> void:
	_load_rescue_tool_loadout()
	var we := WorldEnvironment.new()
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(1, 1, 1)
	we.environment = _env
	add_child(we)
	_sun = DirectionalLight3D.new()
	_sun.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	_sun.shadow_enabled = true
	_sun.directional_shadow_max_distance = 70.0
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	_sun.shadow_bias = 0.045
	_sun.shadow_normal_bias = 1.2
	add_child(_sun)
	_cam = Camera3D.new()
	_cam.fov = 60.0
	add_child(_cam)
	_cam.current = true
	_cam.near = 0.1
	_cam.far = 180.0
	show_setting("jungle")
	call_deferred("_load_tree_pack")


func _weapon_id_for_name(weapon_name: String) -> String:
	for item_id in RESCUE_TOOL_NAMES:
		if String(RESCUE_TOOL_NAMES[item_id]) == weapon_name:
			return String(item_id)
	return ""


func _weapon_name_for_id(item_id: String) -> String:
	return String(RESCUE_TOOL_NAMES.get(item_id, ""))


func _load_rescue_tool_loadout() -> void:
	_owned_weapons.clear()
	var saved := GameManager.get_rescue_tool_loadout()
	var owned: Variant = saved.get("owned", [])
	if typeof(owned) == TYPE_ARRAY:
		for item_id in owned:
			var weapon_name := _weapon_name_for_id(String(item_id))
			if not weapon_name.is_empty() and not _owned_weapons.has(weapon_name):
				_owned_weapons.append(weapon_name)
	_selected_weapon = _weapon_name_for_id(String(saved.get("selected", "")))
	if not _owned_weapons.has(_selected_weapon):
		_selected_weapon = _owned_weapons[0] if not _owned_weapons.is_empty() else ""
	_weapon_ammo = clampi(int(saved.get("ammo", 0)), 0, 9999)


func _save_rescue_tool_loadout() -> void:
	var owned_ids: Array[String] = []
	for weapon_name in _owned_weapons:
		var item_id := _weapon_id_for_name(weapon_name)
		if not item_id.is_empty() and not owned_ids.has(item_id):
			owned_ids.append(item_id)
	GameManager.settings["rescue_tool_loadout"] = {
		"owned": owned_ids,
		"selected": _weapon_id_for_name(_selected_weapon),
		"ammo": clampi(_weapon_ammo, 0, 9999)
	}
	GameManager.save_game()


func reload_rescue_tool_loadout() -> void:
	_load_rescue_tool_loadout()


func reload_city_building_missions() -> void:
	_city_completed_buildings.clear()
	_city_district_center = Vector2i(999999, 999999)
	if current == "city" and not _inside_building:
		_ensure_city_district(true)


func get_weapon_loadout() -> Dictionary:
	var items: Array[Dictionary] = []
	for weapon_name in _owned_weapons:
		var item_id := _weapon_id_for_name(weapon_name)
		var rules: Dictionary = RESCUE_TOOL_RULES.get(item_id, {})
		items.append({
			"id":item_id,
			"name":weapon_name,
			"description":String(NightriftEconomy.shop_item(item_id).get("description", "Non-lethal rescue restraint tool.")),
			"selected":weapon_name == _selected_weapon,
			"range":float(rules.get("range", 0.0))
		})
	return {"items":items,"selected":_selected_weapon,"ammo":_weapon_ammo}


func select_weapon(weapon_name: String) -> Dictionary:
	if not _owned_weapons.has(weapon_name):
		return {"success":false,"message":"That rescue tool is not in your loadout."}
	_selected_weapon = weapon_name
	_save_rescue_tool_loadout()
	return {"success":true,"message":weapon_name + " selected. Available charges: " + str(_weapon_ammo) + "."}


func on_view_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var m: InputEventMouseMotion = event
		if (m.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_angle = wrapf(_angle - m.relative.x * 0.006, -PI, PI)
	elif event is InputEventScreenDrag:
		var touch_drag := event as InputEventScreenDrag
		_angle = wrapf(_angle - touch_drag.relative.x * 0.004, -PI, PI)


func cycle_camera_view() -> String:
	_camera_view_index = (_camera_view_index + 1) % 4
	var views := [0.0, PI * 0.5, PI, -PI * 0.5]
	var labels := ["behind the ranger", "on the ranger's right", "in front of the ranger", "on the ranger's left"]
	_angle = views[_camera_view_index]
	return "Camera changed. You are now viewing the forest from " + String(labels[_camera_view_index]) + "."


func refresh_avatar() -> void:
	var active_setting := current if current != "" else "jungle"
	current = ""
	show_setting(active_setting)


func set_scene_context(info: Dictionary) -> void:
	_scene_info = info.duplicate(true)


func set_performance_profile(profile_name: String) -> void:
	_performance_profile = "cool" if profile_name == "cool" else "balanced"
	if is_instance_valid(_sun):
		_sun.shadow_enabled = _performance_profile != "cool"
	if is_instance_valid(_rain_particles):
		_rain_particles.emitting = _performance_profile != "cool" and not reduce_motion
	if is_instance_valid(_cold_breath):
		_cold_breath.emitting = _performance_profile != "cool" and not reduce_motion
	for material in _water_materials:
		if is_instance_valid(material):
			material.set_shader_parameter("wave_strength", 0.045 if _performance_profile == "cool" else 0.08)


func set_team_mission_active(active_value: bool) -> void:
	_team_mission_active = active_value


func show_story_scene(info: Dictionary) -> void:
	_scene_info = info.duplicate(true)
	_mission_teleport_completed = false
	_mission_airlift_completed = false
	_rebuild_scene_cast()
	var episode_name := String(_scene_info.get("header", ""))
	if episode_name != _episode_key:
		_teleport_return_available = false
		_teleport_return_position = Vector3.ZERO
		_special_crossing_open = false
		_episode_key = episode_name
		_episode_elapsed = 0.0
		_weather_state = "clear"
		_weather_timer = randf_range(24.0, 65.0)
	_build_water_scene_landmarks(String(_scene_info.get("scene_id", "")))
	_populate_wildlife(String(_scene_info.get("scene_id", "")))
	_refresh_bandit_encounter()
	_apply_scene_performance()
	var cinematic_value: Variant = _scene_info.get("cinematic_event", {})
	if typeof(cinematic_value) == TYPE_DICTIONARY and not cinematic_value.is_empty():
		var cinematic_director := get_node_or_null("CinematicBeatDirector") as CinematicBeatDirector
		if cinematic_director == null:
			cinematic_director = CinematicBeatDirector.new()
			cinematic_director.name = "CinematicBeatDirector"
			add_child(cinematic_director)
		cinematic_director.play(cinematic_value, _player_position)


func animate_dialogue(seconds: float) -> void:
	if not _cast_rigs.is_empty() and is_instance_valid(_cast_rigs[0]):
		_cast_rigs[0].set_talking_for(seconds)
	elif is_instance_valid(_avatar_rig):
		_avatar_rig.set_talking_for(seconds)


func _build_water_scene_landmarks(scene_id: String) -> void:
	if _stage == null:
		return
	# Each approved water activity gets a recognisable launch, rescue or exit
	# landmark, so the three sequences do not look like the same jump repeated.
	if scene_id == "p3" or scene_id == "s_water_crossing":
		var platform := BoxMesh.new()
		platform.size = Vector3(2.8, 0.35, 1.8)
		_mi(platform, Color(0.48, 0.34, 0.2), Vector3(2.7, 0.22, 2.0))
		for side in [-1.0, 1.0]:
			var marker := CylinderMesh.new()
			marker.top_radius = 0.08
			marker.bottom_radius = 0.08
			marker.height = 1.4
			_mi(marker, Color(0.94, 0.72, 0.2), Vector3(4.1 + (side + 1.0) * 1.3, 0.72, 1.5))
	elif scene_id == "p4":
		var buoy := SphereMesh.new()
		buoy.radius = 0.42
		buoy.height = 0.72
		var buoy_node := _mi(buoy, Color(0.96, 0.42, 0.12), Vector3(0.0, 0.48, -2.4))
		buoy_node.scale = Vector3(1.0, 0.72, 1.0)
		var tether_post := CylinderMesh.new()
		tether_post.top_radius = 0.09
		tether_post.bottom_radius = 0.12
		tether_post.height = 1.5
		_mi(tether_post, Color(0.82, 0.76, 0.56), Vector3(5.2, 0.75, 1.8))
	elif scene_id == "p8":
		for lane_index in range(5):
			var lane_buoy := SphereMesh.new()
			lane_buoy.radius = 0.2
			lane_buoy.height = 0.32
			var side := -1.0 if lane_index % 2 == 0 else 1.0
			_mi(lane_buoy, Color(0.96, 0.78, 0.24), Vector3(side * 2.0, 0.28, -5.0 + float(lane_index) * 2.2))
		var exit_deck := BoxMesh.new()
		exit_deck.size = Vector3(2.6, 0.3, 1.6)
		_mi(exit_deck, Color(0.54, 0.4, 0.25), Vector3(0.0, 0.18, -8.5))


func _apply_scene_performance() -> void:
	var scene_id := String(_scene_info.get("scene_id", ""))
	# Scene-level beats keep characters from repeating one generic pose for an
	# entire chapter. The authored dialogue and recorded voices are untouched.
	var action_by_scene := {
		"a1": "inspect", "a2": "inspect", "a3": "reassure",
		"a6": "prepare", "a11": "investigate", "a12": "warning",
		"b1": "inspect", "b4": "listen", "b5": "clear",
		"b6": "warning", "b8": "reassure", "b9": "wait",
		"c1": "inspect", "c2": "measure", "c3": "prepare",
		"c3b": "warning", "c4": "prepare", "c5": "cross",
		"c9": "celebrate", "c10": "record", "c20": "throw",
		"d3": "shelter", "d4": "reassure", "d6": "count",
		"e2": "warning", "e3": "care", "e6": "plant",
		"e7": "clear", "f8": "listen", "f10": "investigate",
		"s1": "inspect", "s2": "prepare", "s3": "warning", "s_water_crossing": "cross", "s_rescue_plan": "help",
		"s4": "help", "s5": "investigate", "s6": "warning", "s7": "celebrate",
		"m1": "inspect", "m2": "warning", "m3": "listen", "m4": "help",
		"m5": "warning", "m6": "help", "m7": "record", "m8": "celebrate"
	}
	var action := String(action_by_scene.get(scene_id, "listen"))
	if is_instance_valid(_avatar_rig):
		_avatar_rig.apply_scene_action(action)
	if is_instance_valid(_niharika_rig):
		var companion_action := action
		if scene_id in ["c20", "d3", "d4"]:
			companion_action = "help"
		elif scene_id in ["a12", "b6", "e2", "f10"]:
			companion_action = "warning"
		_niharika_rig.apply_scene_action(companion_action)
	for index in range(_cast_rigs.size()):
		var actor := _cast_rigs[index]
		if not is_instance_valid(actor):
			continue
		actor.rotation.y = 0.22 if index % 2 == 0 else -0.22
		var cast_action := action
		if scene_id == "a3" or scene_id == "b8" or scene_id == "d4":
			cast_action = "reassure" if index > 0 else "listen"
		elif scene_id == "c20":
			cast_action = "warning" if index > 0 else "throw"
		elif scene_id == "e7":
			cast_action = "clear" if index == 0 else "listen"
		actor.apply_scene_action(cast_action)

func show_setting(setting_name: String) -> void:
	# The active expedition chooses its environment automatically.
	# No player-facing environment picker is used.
	_safe_lobby_built = false
	_station_medkit_used = false
	_station_supplies_claimed = false
	if _inside_building:
		_player_position = _building_return_position
	_inside_building = false
	_interior_root = null
	_active_building_data.clear()
	_active_building_obstacle_index = -1
	_active_building_service_position = Vector3.ZERO
	_active_building_cover_obstacles.clear()
	_building_return_position = Vector3.ZERO
	_travel_history.clear()
	_boarded_vehicle = null
	_boarded_vehicle_kind = ""
	var scene_key := String(_scene_info.get("scene_id", "opening"))
	_endless_roaming = scene_key.begins_with("s")
	_endless_chunks.clear()
	_endless_pending_chunks.clear()
	_endless_center_chunk = Vector2i(999999, 999999)
	if SnowWorldEnvironment.is_snow_region(setting_name, _scene_info):
		setting_name = "snow"
	var label_profiles := {
		"desert": "desert", "desert_region": "desert", "sand_dunes": "desert", "arid": "desert", "thar_desert": "desert",
				"snow_city": "snow", "snow_forest": "snow", "alpine": "snow", "glacier": "snow", "tundra": "snow", "winter": "snow",
		"pond": "lakeside", "pond_forest": "lakeside", "wetland": "lakeside",
		"marsh": "lakeside", "swamp": "swamp", "stream": "river",
		"forest_stream": "river", "dense_forest": "jungle",
		"bamboo": "bamboo_grove", "bamboo_grove": "bamboo_grove",
		"autumn_woodland": "autumn_forest", "night_forest": "forest_night"
	}
	setting_name = String(label_profiles.get(setting_name, setting_name))
	if setting_name == "jungle":
		var forest_variants := ["jungle", "bamboo_grove", "autumn_forest", "jungle", "meadow"]
		var story_seed := String(_scene_info.get("header", "")) + scene_key
		setting_name = forest_variants[absi(story_seed.hash()) % forest_variants.size()]
	if is_instance_valid(_cam):
		_cam.current = true
	current = setting_name
	_cfg = SETTINGS.get(setting_name, SETTINGS["jungle"])
	if _stage != null:
		_stage.queue_free()
	_stage = Node3D.new()
	add_child(_stage)
	_env.background_color = _cfg["sky"]
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.fog_enabled = true
	_env.fog_light_color = _cfg["sky"].lightened(0.08)
	_env.fog_density = 0.006 if setting_name not in ["storm", "forest_night"] else 0.012
	_env.fog_sky_affect = 0.72
	_sun.light_color = _cfg["sun"]
	_sun.light_energy = float(_cfg["light"])
	_base_ambient = 0.3 + 0.4 * float(_cfg["light"])
	_env.ambient_light_energy = _base_ambient
	_flash_timer = 1.0 if setting_name == "storm" else 6.0

	var rng := RandomNumberGenerator.new()
	var scene_seed := ProceduralAssetSeeds.seed_for(setting_name, String(_scene_info.get("scene_id", "")), "landscape")
	rng.seed = scene_seed
	_tree_positions.clear()
	_building_collision_obstacles.clear()
	_city_district_root = null
	_city_district_seed = 0
	_city_district_center = Vector2i(999999, 999999)
	_city_completed_buildings.clear()
	_sway_nodes.clear()
	_clouds.clear()
	_water_materials.clear()
	_surface_hazard_zones.clear()
	_well_positions.clear()
	_surface_slide_velocity = Vector3.ZERO
	_surface_slide_remaining = 0.0
	_surface_slide_kind = ""
	_flight_active = false
	_flight_velocity = Vector3.ZERO
	_flight_remaining = 0.0
	_flight_control_axis = Vector2.ZERO
	_flight_opens_special_crossing = false
	_animal_roots.clear()
	_visible_animal_names.clear()
	_rain_particles = null
	_cold_breath = null
	_campfire_root = null
	_campfire_light = null
	_signal_fire_active = false
	_campfire_flames.clear()
	_avatar_eyes.clear()
	_avatar_mouth = null
	var has_river: bool = bool(_cfg["river"])
	var has_fall: bool = bool(_cfg["fall"])
	var has_hut: bool = bool(_cfg["hut"])

	var ground := PlaneMesh.new()
	ground.size = Vector2(100000.0, 100000.0) if _endless_roaming else (Vector2(350.0, 350.0) if setting_name == "city" else Vector2(90.0, 90.0))
	_mi(ground, _cfg["ground"], Vector3.ZERO)
	if setting_name == "city":
		_build_cityscape(rng)
	if setting_name == "desert":
		ProceduralSurvivalWorld.build_desert(_stage, rng)
		_well_positions = ProceduralSurvivalWorld.build_wells(_stage, rng, 4)

	if has_river:
		var deep_channel := setting_name == "deep_river"
		var water_color := Color(0.025, 0.12, 0.19) if deep_channel else (Color(0.18, 0.72, 0.82) if setting_name == "crystal_lake" else Color(0.12, 0.45, 0.7))
		_build_river_surface(rng, setting_name, water_color, has_fall)
		if deep_channel:
			for side in [-1.0, 1.0]:
				for n in 8:
					var bank_rock := SphereMesh.new()
					bank_rock.radius = rng.randf_range(0.45, 0.9)
					bank_rock.height = bank_rock.radius * 0.7
					_mi(bank_rock, Color(0.28, 0.3, 0.27), Vector3(side * rng.randf_range(6.1, 7.3), 0.25, -18.0 + float(n) * 5.0))
			var launch_bank := BoxMesh.new()
			launch_bank.size = Vector3(3.2, 0.7, 4.0)
			_mi(launch_bank, Color(0.35, 0.3, 0.22), Vector3(7.2, 0.2, 2.0))
			var safety_post := CylinderMesh.new()
			safety_post.top_radius = 0.08
			safety_post.bottom_radius = 0.08
			safety_post.height = 1.8
			_mi(safety_post, Color(0.9, 0.72, 0.18), Vector3(6.0, 0.9, 0.0))
	if has_fall:
		# Two clearly marked stair routes make the high cliff reachable from either side.
		for side in [-1.0, 1.0]:
			for step in 10:
				var stair := BoxMesh.new()
				stair.size = Vector3(2.2, 0.35, 0.9)
				_mi(stair, Color(0.42, 0.34, 0.25), Vector3(side * 7.0, 0.35 + float(step) * 0.82, -3.0 - float(step) * 0.62))
		var cliff := BoxMesh.new()
		cliff.size = Vector3(12.0, 9.0, 3.0)
		_mi(cliff, Color(0.35, 0.33, 0.3), Vector3(0.0, 4.5, -9.0))
		var fm := PlaneMesh.new()
		fm.size = Vector2(3.2, 8.5)
		var fall := _mi(fm, Color.WHITE, Vector3(0.0, 4.4, -7.45))
		fall.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		var fs := Shader.new()
		fs.code = FALL_SHADER
		var fmat := ShaderMaterial.new()
		fmat.shader = fs
		fall.material_override = fmat
		var pool := CylinderMesh.new()
		pool.top_radius = 4.5
		pool.bottom_radius = 4.5
		pool.height = 0.1
		var pm := _mi(pool, Color.WHITE, Vector3(0.0, 0.06, -5.5))
		pm.material_override = _water_mat()

	if has_river:
		_build_riverbanks(rng, setting_name)
	if setting_name == "snow":
		SnowWorldEnvironment.build(_stage, rng, String(_scene_info.get("city", _scene_info.get("region_name", "Alpine region"))))
	_build_clouds(rng, setting_name)

	var count: int = int(_cfg["trees"])
	var placed := 0
	var tries := 0
	while placed < count and tries < 500:
		tries += 1
		var a: float = rng.randf() * TAU
		var r: float = rng.randf_range(6.0, 30.0)
		var p := Vector3(cos(a) * r, 0.0, sin(a) * r)
		if has_river and absf(p.x) < (9.0 if setting_name == "deep_river" else (6.0 if setting_name == "swamp" else 4.0)):
			continue
		# Keep the marked night campfire clearing free of trees and low branches.
		if Vector2(p.x + 10.5, p.z - 5.5).length() < 5.0:
			continue
		if has_fall and p.z < -6.0 and absf(p.x) < 9.0:
			continue
		if has_hut and Vector2(p.x - 5.0, p.z + 2.0).length() < 4.0:
			continue
		_tree(p, rng)
		placed += 1

	_build_mountains(rng, setting_name)
	if setting_name == "sunset_ridge":
		_surface_hazard_zones = ProceduralSurfaceHazards.build(_stage, rng, setting_name)
	_build_trail_route(rng, setting_name)
	_configure_mission_site()
	_build_ground_details(rng, setting_name)
	_build_wildlife_habitat(rng, setting_name)
	_build_daisy_companion()
	_build_campfire()
	_build_vehicle_fleet()
	if setting_name == "bamboo_grove":
		_build_bamboo_grove(rng)

	if has_river and setting_name != "deep_river":
		var bridge_deck := BoxMesh.new()
		bridge_deck.size = Vector3(9.0, 0.28, 1.7)
		_mi(bridge_deck, Color(0.42, 0.27, 0.14), Vector3(0.0, 0.48, 0.0))
		for side in [-1.0, 1.0]:
			var rail := BoxMesh.new()
			rail.size = Vector3(9.0, 0.16, 0.16)
			_mi(rail, Color(0.3, 0.2, 0.12), Vector3(0.0, 1.05, side * 0.72))
			for post_index in range(7):
				var post := BoxMesh.new()
				post.size = Vector3(0.16, 0.8, 0.16)
				_mi(post, Color(0.34, 0.22, 0.13), Vector3(-4.0 + float(post_index) * 1.33, 0.85, side * 0.72))

	if has_hut:
		var hb := BoxMesh.new()
		hb.size = Vector3(3.0, 2.0, 3.0)
		_mi(hb, Color(0.45, 0.3, 0.18), Vector3(5.0, 1.0, -2.0))
		var roof := PrismMesh.new()
		roof.size = Vector3(3.6, 1.2, 3.6)
		_mi(roof, Color(0.55, 0.2, 0.15), Vector3(5.0, 2.6, -2.0))
		var lamp := SphereMesh.new()
		lamp.radius = 0.18
		lamp.height = 0.36
		var lm := _mi(lamp, Color(1.0, 0.85, 0.4), Vector3(3.4, 1.3, -0.4))
		(lm.material_override as StandardMaterial3D).emission_enabled = true
		(lm.material_override as StandardMaterial3D).emission = Color(1.0, 0.8, 0.3)
		var ol := OmniLight3D.new()
		ol.light_color = Color(1.0, 0.85, 0.5)
		ol.omni_range = 7.0
		ol.position = Vector3(3.4, 1.4, -0.4)
		_stage.add_child(ol)

	var scene_id := String(_scene_info.get("scene_id", ""))
	var avatar_x := 8.1 if bool(_cfg.get("river", false)) else 1.5
	var avatar_z := 10.0 if scene_id.begins_with("c") and bool(_cfg.get("river", false)) else 3.0
	if not _endless_roaming or _player_position == Vector3.ZERO:
		_player_position = Vector3(avatar_x, 0.0, avatar_z)
	if current == "city" and not _endless_roaming:
		_ensure_city_district(true)
	_record_travel_position()
	_build_aira_companion()
	_avatar_rig = ProceduralRanger.new()
	_avatar_rig.name = "StoryRanger"
	_stage.add_child(_avatar_rig)
	_avatar_rig.build(String(GameManager.settings.get("avatar", "male")))
	_avatar_rig.position = _player_position
	_avatar_rig.set_equipment(_equipment_for_scene(String(_scene_info.get("scene_id", ""))))
	if scene_id.begins_with("s"):
		_build_wildlife_deterrent()
	# Keep non-null movement anchors for the existing gameplay checks.
	_avatar_body = _avatar_rig.get_child(0) as MeshInstance3D
	_avatar_head = _avatar_body
	_avatar_moving_timer = 0.0
	if setting_name == "storm" or setting_name == "deep_river" or setting_name == "hut":
		_avatar_rig.set_expression("scared")
	elif setting_name == "dawn" or setting_name == "meadow":
		_avatar_rig.set_expression("happy")
	else:
		_avatar_rig.set_expression("focused")

	_make_rain()
	_make_cold_breath()
	_rebuild_scene_cast()
	if _endless_roaming:
		_ensure_endless_chunks(true)


	
func _build_wildlife_deterrent() -> void:
	if not is_instance_valid(_avatar_rig):
		return
	# Three fictional non-contact sound devices are assembled from procedural meshes.
	var story_text := String(_scene_info.get("text", "")).to_lower()
	var weapon_name := _selected_deterrent_name
	var receiver_size := Vector3(0.16, 0.17, 0.42)
		var cell_colour := Color(0.12, 0.78, 0.92)
	if story_text.contains("resonance beacon"):
		weapon_name = "Resonance Beacon"
		receiver_size = Vector3(0.22, 0.2, 0.34)
		cell_colour = Color(0.96, 0.58, 0.18)
	elif story_text.contains("guardian sound emitter"):
		weapon_name = "Guardian Sound Emitter"
		receiver_size = Vector3(0.18, 0.22, 0.3)
		cell_colour = Color(0.38, 0.92, 0.58)
	_selected_deterrent_name = weapon_name
	var receiver := BoxMesh.new()
	receiver.size = receiver_size
	_animal_part(_avatar_rig, receiver, Color(0.12, 0.2, 0.22), Vector3(0.38, 0.88, 0.22))
	var energy_cell := SphereMesh.new()
	energy_cell.radius = 0.095
	energy_cell.height = 0.16
	var cell := _animal_part(_avatar_rig, energy_cell, cell_colour, Vector3(0.38, 0.75, 0.22))
	var cell_material := cell.material_override as StandardMaterial3D
	cell_material.emission_enabled = true
	cell_material.emission = cell_colour.darkened(0.12)
	# A visible speaker ring makes this a sound emitter, not a firearm.
	var emitter_ring := TorusMesh.new()
	emitter_ring.inner_radius = 0.12 if weapon_name == "Resonance Beacon" else 0.09
	emitter_ring.outer_radius = 0.22 if weapon_name == "Resonance Beacon" else 0.17
	var ring_node := _animal_part(_avatar_rig, emitter_ring, cell_colour, Vector3(0.38, 0.94, -0.16))
	ring_node.rotation.x = PI * 0.5
	var speaker_core := SphereMesh.new()
	speaker_core.radius = 0.09
	speaker_core.height = 0.12
	_animal_part(_avatar_rig, speaker_core, cell_colour.lightened(0.2), Vector3(0.38, 0.94, -0.16))



func _get_deterrent_name() -> String:
	var story_text := String(_scene_info.get("text", "")).to_lower()
	if story_text.contains("resonance beacon"):
		_selected_deterrent_name = "Resonance Beacon"
	elif story_text.contains("guardian sound emitter"):
		_selected_deterrent_name = "Guardian Sound Emitter"
	return _selected_deterrent_name


func reset_survival_state() -> void:
	_survival_health = SURVIVAL_MAX_HEALTH
	_wildlife_attack_cooldown = 0.0
	_wildlife_threat_state = "clear"
	_selected_deterrent_name = "Sonic Deterrent"
	_selected_weapon = ""
	_owned_weapons.clear()
	_weapon_ammo = 0
	_food_count = 0
	_water_count = 0
	_hunger_level = 100
	_thirst_level = 100
	_needs_tick = 0.0
	_deprivation_tick = 0.0
	_recovered_supply_count = 0
	_mission_delivery_crates_collected = 0
	_clear_bandits()
	survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)



func _apply_guardian_damage(amount: int) -> void:
	# Permanent non-injury rule: encounters can create pressure and require a
	# response, but incoming impacts are absorbed by a protective field.
	var protection_duration := clampf(float(maxi(1, amount)) * 0.35, 1.5, 5.0)
	_guardian_shield_timer = maxf(_guardian_shield_timer, protection_duration)
	if GameManager.has_niharika_companion() and _guardian_auto_intercept_cooldown <= 0.0:
		_guardian_auto_intercept_cooldown = 12.0
		if is_instance_valid(_niharika_rig):
			_spawn_combat_flash(_niharika_rig.position + Vector3(0.0, 1.1, 0.0), Color(0.25, 0.75, 1.0))
		combat_event.emit("Your guardian companion raised her protective Aegis. The impact was absorbed and no one was injured.", "aegis_link")
	else:
		combat_event.emit("A protective field absorbed the impact. No one was injured.", "combat_block")
	survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)


func _spawn_web_line(target: Vector3) -> void:
	if _stage == null:
		return
	var line_material := StandardMaterial3D.new()
	line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line_material.albedo_color = Color(0.88, 0.96, 1.0)
	var line_mesh := ImmediateMesh.new()
	line_mesh.surface_begin(Mesh.PRIMITIVE_LINES, line_material)
	line_mesh.surface_add_vertex(_stage.to_local(_player_position + Vector3(0.0, 1.35, 0.0)))
	line_mesh.surface_add_vertex(_stage.to_local(target))
	line_mesh.surface_end()
	var line_node := MeshInstance3D.new()
	line_node.mesh = line_mesh
	_stage.add_child(line_node)
	var fade := create_tween()
	fade.tween_interval(0.95)
	fade.tween_callback(func():
		if is_instance_valid(line_node):
			line_node.queue_free()
	)


func _web_trap_nearest_bandit(max_distance: float, duration: float) -> Dictionary:
	var best_index := -1
	var best_distance := max_distance
	for index in range(_bandit_nodes.size()):
		var actor := _bandit_nodes[index].get("node") as Node3D
		if is_instance_valid(actor):
			var distance := _player_position.distance_to(actor.position)
			if distance < best_distance:
				best_distance = distance
				best_index = index
	if best_index < 0:
		return {"success":false,"message":"No hostile target is close enough for a Web Shot."}
	var entry: Dictionary = _bandit_nodes[best_index]
	var target_actor := entry.get("node") as Node3D
	entry["web_trapped_timer"] = duration
	_bandit_nodes[best_index] = entry
	if is_instance_valid(target_actor):
		_spawn_web_line(target_actor.position + Vector3(0.0, 1.0, 0.0))
		_spawn_combat_flash(target_actor.position + Vector3(0.0, 1.0, 0.0), Color(0.88, 0.96, 1.0))
	return {"success":true,"message":"Web Shot catches the nearest hostile in a bright web. The target is held for %.0f seconds while you protect the route." % duration}


func _web_trap_nearby_bandits(max_distance: float, duration: float) -> Dictionary:
	var trapped_count := 0
	for index in range(_bandit_nodes.size()):
		var entry: Dictionary = _bandit_nodes[index]
		var actor := entry.get("node") as Node3D
		if not is_instance_valid(actor):
			continue
		if _player_position.distance_to(actor.position) <= max_distance:
			entry["web_trapped_timer"] = duration
			_bandit_nodes[index] = entry
			_spawn_web_line(actor.position + Vector3(0.0, 1.0, 0.0))
			_spawn_combat_flash(actor.position + Vector3(0.0, 1.0, 0.0), Color(0.88, 0.96, 1.0))
			trapped_count += 1
	if trapped_count == 0:
		return {"success":false,"message":"No hostile group is within the Web Trap radius."}
	return {"success":true,"message":"Web Trap catches %d nearby hostile target(s) for %.0f seconds. Move to protect the people and secure the area." % [trapped_count, duration]}


func _guardian_web_swing() -> String:
	if not _endless_roaming:
		last_move_succeeded = false
		return "Web Swing is available during Endless Survival."
	if _climb_in_progress:
		last_move_succeeded = false
		return "Your current movement action is still in progress."
	var start_position := _player_position
	var web_anchor := start_position + Vector3(0.0, 10.0, -7.0)
	var swing_peak := start_position + Vector3(0.0, 4.8 if not reduce_motion else 2.2, -6.5)
	var landing_position := start_position + Vector3(0.0, 0.0, -13.0)
	_spawn_web_line(web_anchor)
	_player_position = landing_position
	_climb_in_progress = true
	last_move_succeeded = true
	_avatar_moving_timer = 0.95
	if is_instance_valid(_avatar_rig):
		if _avatar_move_tween != null and _avatar_move_tween.is_valid():
			_avatar_move_tween.kill()
		var starting_rotation := _avatar_rig.rotation
		_avatar_move_tween = create_tween()
		var lift_time := 0.34 if not reduce_motion else 0.22
		var travel_time := 0.48 if not reduce_motion else 0.28
		_avatar_move_tween.tween_property(_avatar_rig, "position", swing_peak, lift_time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_avatar_move_tween.parallel().tween_property(_avatar_rig, "rotation:x", -0.24, lift_time)
		_avatar_move_tween.tween_property(_avatar_rig, "position", landing_position, travel_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_avatar_move_tween.parallel().tween_property(_avatar_rig, "rotation", starting_rotation, travel_time)
		_avatar_move_tween.tween_callback(func():
			_climb_in_progress = false
			_ensure_endless_chunks()
		)
	else:
		_climb_in_progress = false
		_ensure_endless_chunks()
	return "Web Swing sends a bright line to an overhead anchor, carries you through a smooth aerial arc and lands you farther along the trail."


func _guardian_wall_climb() -> String:
	if _climb_in_progress:
		last_move_succeeded = false
		return "The current climb is still in progress."
	if not _endless_roaming:
		jump_player()
		return move_player(Vector2(0.0, -1.0), 8.0)
	var start_position := _player_position
	var reduced := reduce_motion
	var wall_contact := start_position + Vector3(0.0, 1.4 if not reduced else 0.7, -1.2)
	var climb_peak := start_position + Vector3(0.0, 4.8 if not reduced else 2.4, -3.0)
	var landing_position := start_position + Vector3(0.0, 0.0, -5.5)
	_player_position = landing_position
	_climb_in_progress = true
	last_move_succeeded = true
	_avatar_moving_timer = 0.9 if not reduced else 0.55
	if is_instance_valid(_avatar_rig):
		if _avatar_move_tween != null and _avatar_move_tween.is_valid():
			_avatar_move_tween.kill()
		var starting_rotation := _avatar_rig.rotation
		_avatar_move_tween = create_tween()
		var contact_time := 0.16 if not reduced else 0.1
		var climb_time := 0.3 if not reduced else 0.18
		var landing_time := 0.34 if not reduced else 0.22
		_avatar_move_tween.tween_property(_avatar_rig, "position", wall_contact, contact_time).set_trans(Tween.TRANS_SINE)
		_avatar_move_tween.parallel().tween_property(_avatar_rig, "rotation:x", 0.22, contact_time)
		_avatar_move_tween.tween_property(_avatar_rig, "position", climb_peak, climb_time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_avatar_move_tween.parallel().tween_property(_avatar_rig, "rotation:x", -0.2, climb_time)
		_avatar_move_tween.tween_property(_avatar_rig, "position", landing_position, landing_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_avatar_move_tween.parallel().tween_property(_avatar_rig, "rotation", starting_rotation, landing_time)
		_avatar_move_tween.tween_callback(func():
			_climb_in_progress = false
			_ensure_endless_chunks()
		)
	else:
		_climb_in_progress = false
		_sync_avatar()
		_ensure_endless_chunks()
	return "Wall Climb grips the rock face, pulls you over the ledge and settles into a controlled landing."


func activate_guardian_power(level: int, niharika_guardian_access: bool = false, avatar_id: String = "kuldeep") -> Dictionary:
	var hero_id := avatar_id.strip_edges().to_lower()
	if hero_id == "sahadiya":
		return {"success":false,"message":"Survivor Mode has no superpowers. Use equipment, vehicles, cover and rescue skills to complete the mission."}
	if hero_id not in ["kuldeep", "kavyanshu", "kavya"]:
		return {"success":false,"message":"This character uses standard adventure skills. Choose equipment and work with the rescue team."}
	# Kuldeep, Kavyanshu and Kavya can use the advanced hero movement set. Kuldeep-only guardian bonds remain separate.
	# The caller also requires a live signed-in account before invoking this ability cycle.
	var tier_limit := 26
	var tier := 1 + posmod(maxi(1, level) - 1, tier_limit)
	if hero_id in ["kavyanshu", "kavya"] and tier == 22:
		var teleport_block_reason := _teleport_block_reason()
		if not teleport_block_reason.is_empty():
			return {"success":false,"message":teleport_block_reason}
	if _guardian_power_cooldown > 0.0:
		return {"success":false,"message":"Your Guardian Power is recharging. Wait a moment and try again."}
	_guardian_power_cooldown = 4.0
	_spawn_combat_flash(_player_position + Vector3(0.0, 1.1, 0.0), Color(0.16, 0.95, 0.58))
	match tier:
		1:
			var pulse_result := activate_wildlife_deterrent()
			var pulse_message := String(pulse_result.get("message", ""))
			if not bool(pulse_result.get("hit", false)):
				pulse_message = "Root Pulse released. Its green wave scans the nearby forest and creates a protective warning ring. " + pulse_message
			return {"success":true,"name":"Root Pulse","tier":tier,"message":pulse_message}
		2:
			var dash_result := move_player(Vector2(0.0, -1.0), 7.0)
			return {"success":last_move_succeeded,"name":"Vine Dash","tier":tier,"message":"Vine Dash: a controlled burst carries you along the forest route. " + dash_result}
		3:
			_guardian_shield_timer = 10.0
			if is_instance_valid(_niharika_rig):
				_spawn_combat_flash(_niharika_rig.position + Vector3(0.0, 1.0, 0.0), Color(0.22, 0.72, 1.0))
			return {"success":true,"name":"Bark Shield","tier":tier,"message":"Bark Shield and your companion's Aegis field are active for ten seconds. The living energy layer reduces incoming damage while you move toward safety."}
		4:
			var nearest_name := "no nearby threat"
			var nearest_distance := 999.0
			for entry in _animal_roots:
				var animal := entry.get("node") as Node3D
				if is_instance_valid(animal):
					var distance := _player_position.distance_to(animal.position)
					if distance < nearest_distance:
						nearest_distance = distance
						nearest_name = String(entry.get("species", "wildlife"))
			for entry in _bandit_nodes:
				var bandit := entry.get("node") as Node3D
				if is_instance_valid(bandit):
					var distance := _player_position.distance_to(bandit.position)
					if distance < nearest_distance:
						nearest_distance = distance
						nearest_name = "hostile person"
			var echo_report := "Echo Sense maps the nearby forest. "
			if nearest_distance < 900.0:
				echo_report += nearest_name + " detected about " + str(snappedf(nearest_distance, 0.5)) + " metres away. "
			else:
				echo_report += "No nearby threat was detected. "
			echo_report += "Your companion's Aegis display shares the warning with you."
			return {"success":true,"name":"Echo Sense","tier":tier,"message":echo_report}
		5:
			jump_player()
			var leap_result := move_player(Vector2(0.0, -1.0), 9.0)
			return {"success":last_move_succeeded,"name":"Canopy Leap","tier":tier,"message":"Canopy Leap: you spring forward toward the next safe section of trail. " + leap_result}
		6:
			var health_before := _survival_health
			_survival_health = mini(SURVIVAL_MAX_HEALTH, _survival_health + 22)
			survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
			return {"success":_survival_health > health_before,"name":"Verdant Renewal","tier":tier,"message":"Verdant Renewal restores up to twenty-two guardian health points. Current health: " + str(_survival_health) + " out of " + str(SURVIVAL_MAX_HEALTH) + "."}
		7:
			_guardian_shield_timer = 15.0
			if is_instance_valid(_niharika_rig):
				_spawn_combat_flash(_niharika_rig.position + Vector3(0.0, 1.0, 0.0), Color(0.22, 0.72, 1.0))
			return {"success":true,"name":"Thorn Ward","tier":tier,"message":"Thorn Ward and your companion's Aegis field create a stronger fifteen-second protective barrier. Incoming damage is reduced while the ward holds."}
		8:
			var windstep_result := move_player(Vector2(1.0, 0.0), 8.0)
			return {"success":last_move_succeeded,"name":"Windstep","tier":tier,"message":"Windstep sends a quick green gust across the trail to help you evade a blocked route. " + windstep_result}
		9:
			var nearest_life := "no nearby wildlife"
			var nearest_life_distance := 999.0
			for entry in _animal_roots:
				var life_node := entry.get("node") as Node3D
				if is_instance_valid(life_node):
					var life_distance := _player_position.distance_to(life_node.position)
					if life_distance < nearest_life_distance:
						nearest_life_distance = life_distance
						nearest_life = String(entry.get("species", "wildlife"))
			var wild_echo_message := "Wild Echo reads the living forest. "
			if nearest_life_distance < 900.0:
				wild_echo_message += nearest_life + " detected about " + str(snappedf(nearest_life_distance, 0.5)) + " metres away. Keep a respectful distance."
			else:
				wild_echo_message += "No nearby animal movement detected."
			return {"success":true,"name":"Wild Echo","tier":tier,"message":wild_echo_message}
		10:
			_guardian_shield_timer = 7.0
			var nova_result := activate_wildlife_deterrent()
			var nova_message := String(nova_result.get("message", ""))
			return {"success":true,"name":"Guardian Nova","tier":tier,"message":"Guardian Nova combines a protective shield with a wide warning pulse. " + nova_message}
		11:
			var swing_result := _guardian_web_swing()
			return {"success":last_move_succeeded,"name":"Web Swing","tier":tier,"message":swing_result}
		12:
			var web_shot := _web_trap_nearest_bandit(16.0, 5.0)
			return {"success":bool(web_shot.get("success", false)),"name":"Web Shot","tier":tier,"message":String(web_shot.get("message", "No target is in range."))}
		13:
			var sensed_name := "no nearby threat"
			var sensed_distance := 999.0
			for entry in _bandit_nodes:
				var sensed_actor := entry.get("node") as Node3D
				if is_instance_valid(sensed_actor):
					var sensed_gap := _player_position.distance_to(sensed_actor.position)
					if sensed_gap < sensed_distance:
						sensed_distance = sensed_gap
						sensed_name = "hostile group"
			for entry in _animal_roots:
				var sensed_animal := entry.get("node") as Node3D
				if is_instance_valid(sensed_animal):
					var sensed_gap := _player_position.distance_to(sensed_animal.position)
					if sensed_gap < sensed_distance:
						sensed_distance = sensed_gap
						sensed_name = String(entry.get("species", "wildlife"))
			var spider_report := "Spider Sense scans the nearby area. "
			spider_report += sensed_name + " detected about " + str(snappedf(sensed_distance, 0.5)) + " metres away." if sensed_distance < 900.0 else "No nearby movement detected."
			return {"success":true,"name":"Spider Sense","tier":tier,"message":spider_report}
		14:
			_guardian_shield_timer = 14.0
			_spawn_combat_flash(_player_position + Vector3(0.0, 1.3, 0.0), Color(0.88, 0.96, 1.0))
			return {"success":true,"name":"Web Shield","tier":tier,"message":"Web Shield surrounds you with a protective layer for fourteen seconds, reducing incoming damage."}
		15:
			var reflex_result := move_player(Vector2(1.0, 0.0), 9.0)
			return {"success":last_move_succeeded,"name":"Reflex Burst","tier":tier,"message":"Reflex Burst moves you sharply sideways to evade an incoming threat. " + reflex_result}
		16:
			jump_player()
			var super_jump_result := move_player(Vector2(0.0, -1.0), 12.0)
			return {"success":last_move_succeeded,"name":"Super Jump","tier":tier,"message":"Super Jump sends you high and forward toward the next safe landing area. " + super_jump_result}
		17:
			var climb_message := _guardian_wall_climb()
			return {"success":last_move_succeeded,"name":"Wall Climb","tier":tier,"message":climb_message}
		18:
			var health_before_rescue := _survival_health
			_survival_health = mini(SURVIVAL_MAX_HEALTH, _survival_health + 12)
			_guardian_shield_timer = maxf(_guardian_shield_timer, 6.0)
			survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
			if is_instance_valid(_niharika_rig):
				_spawn_web_line(_niharika_rig.position + Vector3(0.0, 1.0, 0.0))
			return {"success":_survival_health > health_before_rescue,"name":"Rescue Line","tier":tier,"message":"Rescue Line sends a protective tether to your companion, restores up to twelve health points and raises a short defensive shield."}
		19:
			var area_trap := _web_trap_nearby_bandits(13.0, 7.0)
			return {"success":bool(area_trap.get("success", false)),"name":"Web Trap","tier":tier,"message":String(area_trap.get("message", "No nearby hostile group was caught."))}
		20:
			jump_player()
			_guardian_shield_timer = 8.0
			var landing_pulse := activate_wildlife_deterrent()
			_spawn_combat_flash(_player_position + Vector3(0.0, 0.15, 0.0), Color(0.2, 0.95, 0.65))
			return {"success":true,"name":"Hero Landing","tier":tier,"message":"Hero Landing ends with a wide protective pulse and an eight-second shield. " + String(landing_pulse.get("message", ""))}
		21:
			var flight_report := _guardian_power_flight()
			return {"success":last_move_succeeded,"name":"Guardian Flight","tier":tier,"message":flight_report}
		22:
			if hero_id in ["kavyanshu", "kavya"]:
				var teleport_report := _guardian_teleport()
				return {"success":last_move_succeeded,"name":"Rescue Teleport","tier":tier,"message":teleport_report}
			var health_before_nexus := _survival_health
			_survival_health = mini(SURVIVAL_MAX_HEALTH, _survival_health + 24)
			_guardian_shield_timer = maxf(_guardian_shield_timer, 18.0)
			survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
			_spawn_combat_flash(_player_position + Vector3(0.0, 1.4, 0.0), Color(0.18, 0.95, 0.72))
			return {"success":true,"name":"Verdant Nexus","tier":tier,"message":"Verdant Nexus is Kuldeep's signature power. It restores up to twenty-four health points and creates an eighteen-second guardian shield to protect the whole team."}
		23:
			var zipline_report := _guardian_web_swing()
			return {"success":last_move_succeeded,"name":"Web Zipline","tier":tier,"message":"Web Zipline anchors a safe line ahead and carries you across a short gap. " + zipline_report}
		24:
			_guardian_shield_timer = maxf(_guardian_shield_timer, 22.0)
			var dome_pulse := activate_wildlife_deterrent()
			_spawn_combat_flash(_player_position + Vector3(0.0, 1.4, 0.0), Color(0.42, 0.82, 1.0))
			return {"success":true,"name":"Spider Guard Dome","tier":tier,"message":"A wide web-energy dome protects nearby teammates for twenty-two seconds and pushes immediate danger away. " + String(dome_pulse.get("message", ""))}
		25:
			_guardian_shield_timer = maxf(_guardian_shield_timer, 5.0)
			var reflex_dash := move_player(Vector2(1.0, 0.0), 11.0)
			return {"success":last_move_succeeded,"name":"Spider Reflex","tier":tier,"message":"Spider Reflex combines a rapid evasive dash with a brief protective shield. " + reflex_dash}
		26:
			var rescue_net := _web_trap_nearby_bandits(22.0, 10.0)
			return {"success":bool(rescue_net.get("success", false)),"name":"Web Rescue Net","tier":tier,"message":"Web Rescue Net safely restrains nearby hostile attackers so the rescue team can secure the area without injury. " + String(rescue_net.get("message", ""))}
	return {"success":false,"message":"Guardian Power is unavailable in this scene."}


func activate_profile_context_power(power_id: String, avatar_id: String) -> Dictionary:
	var hero_id := avatar_id.strip_edges().to_lower()
	if hero_id not in ["kuldeep", "kavyanshu", "kavya"]:
		return {"success":false,"message":"This profile does not have these special movement abilities."}
	if hero_id == "kavya":
		return {"success":false,"message":"Kavya uses field-support and rescue skills, not flight, teleportation or signal-fire powers."}
	if power_id not in ["skybreak_flight", "guardian_teleport", "embercraft"]:
		return {"success":false,"message":"That special action is not available to this profile."}
	if _guardian_power_cooldown > 0.0:
		return {"success":false,"message":"Your special ability is recharging. Wait a moment and try again."}
	var mission_text := (String(_scene_info.get("header", "")) + " " + String(_scene_info.get("objective", "")) + " " + String(_scene_info.get("text", ""))).to_lower()
	var keywords: Array = []
	match power_id:
		"skybreak_flight":
			keywords = ["roof", "high-rise", "tower", "airlift", "cliff", "ravine", "ridge", "canopy", "broken bridge", "collapsed bridge", "elevated platform", "upper platform"]
		"guardian_teleport":
			keywords = ["blocked route", "sealed passage", "rift gate", "teleport window", "across the ravine", "stranded teammate beyond", "rescue point across the gap", "broken bridge", "collapsed bridge", "river crossing", "across the gorge", "cut-off rescue team"]
		"embercraft":
			keywords = ["signal fire", "light a fire", "campfire", "cold camp", "fire beacon", "sheltered camp", "rescue signal"]
	var matched := false
	for keyword in keywords:
		if mission_text.contains(String(keyword)):
			matched = true
			break
	var emergency_movement := power_id in ["guardian_teleport", "skybreak_flight"] and (_surface_slide_remaining > 0.0 or is_player_in_water())
	if not matched and not emergency_movement:
		return {"success":false,"message":"This action is not needed in the current mission. It will appear when the route or rescue objective calls for it."}
	if power_id == "guardian_teleport":
		var teleport_reason := _teleport_block_reason()
		if not teleport_reason.is_empty():
			return {"success":false,"message":teleport_reason}
	if power_id == "embercraft" and current in ["deep_river", "river", "storm", "waterfall"]:
		return {"success":false,"message":"The ground is too wet or exposed. Wait until you reach a dry, sheltered signal point."}
	_spawn_combat_flash(_player_position + Vector3(0.0, 1.2, 0.0), Color(0.18, 0.95, 0.72))
	match power_id:
		"skybreak_flight":
			var flight_message := _guardian_power_flight()
			if last_move_succeeded:
				_guardian_power_cooldown = 18.0
			return {"success":last_move_succeeded,"name":"Skybreak Flight","message":flight_message}
		"guardian_teleport":
			var teleport_message := await _guardian_teleport()
			if last_move_succeeded:
				_guardian_power_cooldown = 18.0
			return {"success":last_move_succeeded,"name":"Guardian Teleport","message":teleport_message}
		"embercraft":
			var fire_result := _ignite_guardian_signal_fire()
			if bool(fire_result.get("success", false)):
				_guardian_power_cooldown = 4.0
			fire_result["message"] = String(fire_result.get("message", "")).replace("You and your guardian companion kindle", hero_id.capitalize() + " kindles")
			return fire_result
	return {"success":false,"message":"That special action is unavailable right now."}


func activate_exclusive_power(power_id: String, avatar_id: String = "") -> Dictionary:
	var hero_id := avatar_id.strip_edges().to_lower()
	if power_id in ["aegis_link", "nexus_surge"] and hero_id != "kuldeep":
		return {"success":false,"message":"This private Guardian bond is available only to Kuldeep’s own character."}
	if hero_id == "kavya" and power_id == "embercraft":
		return {"success":false,"message":"Signal Fire is not part of Kavya’s ability set."}
	if power_id == "verdant_rift":
		var teleport_block_reason := _teleport_block_reason()
		if not teleport_block_reason.is_empty():
			return {"success":false,"message":teleport_block_reason}
	if _guardian_power_cooldown > 0.0:
		return {"success":false,"message":"Your exclusive guardian power is recharging. Please wait a moment."}
	if power_id not in ["verdant_rift", "guardian_pulse", "chrono_veil", "nature_bind", "aegis_link", "skybreak_flight", "rescue_beacon", "nexus_surge", "guardian_teleport", "embercraft"]:
		return {"success":false,"message":"This power is not assigned to the current profile."}
	var mission_text := (String(_scene_info.get("header", "")) + " " + String(_scene_info.get("objective", "")) + " " + String(_scene_info.get("text", ""))).to_lower()
	var mission_keywords := {
		"verdant_rift": ["blocked route", "broken bridge", "collapsed bridge", "sealed passage", "across the ravine", "cut-off rescue team"],
		"guardian_pulse": ["protect", "evacuat", "defend", "shelter", "crowd"],
		"chrono_veil": ["escape", "timed", "chase", "urgent", "danger"],
		"nature_bind": ["bandit", "hostile", "capture", "threat"],
		"aegis_link": ["companion", "niharika", "guardian", "rescue", "protect"],
		"skybreak_flight": ["roof rescue", "rooftop rescue", "high-rise rescue", "tower rescue", "airlift", "cliff rescue", "ravine rescue", "ridge rescue", "high canopy flight rescue", "elevated platform", "upper platform"],
		"rescue_beacon": ["lost", "search", "rescue", "evacuat", "radio", "beacon"],
		"nexus_surge": ["final", "emergency", "crisis", "team", "mission"],
		"guardian_teleport": ["blocked route", "sealed passage", "rift gate", "teleport window", "across the ravine", "stranded teammate beyond", "rescue point across the gap"],
		"embercraft": ["camp", "shelter", "signal", "rescue", "cold", "fire"]
	}
	var matched := false
	for keyword in mission_keywords[power_id]:
		if mission_text.contains(keyword):
			matched = true
			break
	var emergency_movement := power_id in ["guardian_teleport", "skybreak_flight", "verdant_rift"] and (_surface_slide_remaining > 0.0 or is_player_in_water())
	if not matched and not emergency_movement:
		return {"success":false,"message":"This power is linked to its own mission type. Complete a matching " + String(GameManager.POWER_CATALOG[power_id].get("mission", "guardian")) + " mission to use it."}
	# Failed movement attempts do not consume recharge. Successful movement powers do.
	_guardian_power_cooldown = 4.0 if power_id not in ["skybreak_flight", "guardian_teleport", "verdant_rift"] else 0.0
	_spawn_combat_flash(_player_position + Vector3(0.0, 1.2, 0.0), Color(0.18, 0.95, 0.72))
	match power_id:
		"verdant_rift":
			var teleport_message := await _guardian_teleport()
			if last_move_succeeded:
				_guardian_power_cooldown = 18.0
			return {"success":last_move_succeeded,"name":"Verdant Rift","message":"You open a green rift and cross the blocked route. " + teleport_message}
		"guardian_teleport":
			var guardian_teleport_report := await _guardian_teleport()
			if last_move_succeeded:
				_guardian_power_cooldown = 18.0
			return {"success":last_move_succeeded,"name":"Guardian Teleport","message":guardian_teleport_report}
		"embercraft":
			return _ignite_guardian_signal_fire()
		"guardian_pulse":
			_guardian_shield_timer = maxf(_guardian_shield_timer, 14.0)
			var pulse_result := activate_wildlife_deterrent()
			return {"success":true,"name":"Guardian Pulse","message":"A protective pulse surrounds nearby survivors and pushes immediate danger back. " + String(pulse_result.get("message", ""))}
		"chrono_veil":
			_guardian_shield_timer = maxf(_guardian_shield_timer, 10.0)
			_bandit_attack_cooldown = maxf(_bandit_attack_cooldown, 3.5)
			_wildlife_attack_cooldown = maxf(_wildlife_attack_cooldown, 3.5)
			var veil_move := move_player(Vector2(0.0, -1.0), 5.0)
			return {"success":last_move_succeeded,"name":"Chrono Veil","message":"Time seems to slow around nearby threats while a short shield protects your escape. " + veil_move}
		"nature_bind":
			var bind_result := _web_trap_nearby_bandits(15.0, 8.0)
			return {"success":bool(bind_result.get("success", false)),"name":"Nature Bind","message":"Living vines safely restrain nearby hostile attackers without harming wildlife. " + String(bind_result.get("message", ""))}
		"aegis_link":
			_guardian_shield_timer = maxf(_guardian_shield_timer, 20.0)
			_survival_health = mini(SURVIVAL_MAX_HEALTH, _survival_health + 18)
			survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
			if is_instance_valid(_niharika_rig):
				_spawn_combat_flash(_niharika_rig.position + Vector3(0.0, 1.1, 0.0), Color(0.25, 0.75, 1.0))
				_spawn_web_line(_niharika_rig.position + Vector3(0.0, 1.0, 0.0))
			return {"success":true,"name":"Guardian Aegis Link","message":"Your guardian companion links her protective field with you for twenty seconds."}
		"skybreak_flight":
			var flight_message := _guardian_power_flight()
			if last_move_succeeded:
				_guardian_power_cooldown = 18.0
			return {"success":last_move_succeeded,"name":"Skybreak Flight","message":"You rise above the danger and reach the elevated rescue route. " + flight_message}
		"rescue_beacon":
			_spawn_combat_flash(_mission_site_position + Vector3(0.0, 1.0, 0.0), Color(1.0, 0.78, 0.22))
			var beacon_pulse := activate_wildlife_deterrent()
			return {"success":true,"name":"Rescue Beacon","message":"A bright rescue beacon highlights the mission point and marks the safest route. " + String(beacon_pulse.get("message", ""))}
		"nexus_surge":
			_survival_health = mini(SURVIVAL_MAX_HEALTH, _survival_health + 30)
			_guardian_shield_timer = maxf(_guardian_shield_timer, 24.0)
			survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
			_spawn_combat_flash(_player_position + Vector3(0.0, 1.5, 0.0), Color(0.2, 1.0, 0.72))
			if is_instance_valid(_niharika_rig):
				_spawn_combat_flash(_niharika_rig.position + Vector3(0.0, 1.2, 0.0), Color(0.2, 1.0, 0.72))
			return {"success":true,"name":"Nexus Surge","message":"You and your guardian companion combine your guardian energy, restoring up to thirty health points and shielding the team for twenty-four seconds."}
	return {"success":false,"message":"This guardian power is unavailable right now."}


func _guardian_power_flight(soft_landing: bool = false) -> String:
	if _flight_active or _climb_in_progress or not is_instance_valid(_avatar_rig):
		last_move_succeeded = false
		return "Guardian Flight is unavailable while another movement is active."
	_surface_slide_remaining = 0.0
	_surface_slide_velocity = Vector3.ZERO
	_surface_slide_kind = ""
	_flight_active = true
	_flight_remaining = 5.0 if not soft_landing else 3.8
	_flight_control_axis = Vector2.ZERO
	var flight_mission_text := (String(_scene_info.get("header", "")) + " " + String(_scene_info.get("objective", "")) + " " + String(_scene_info.get("text", ""))).to_lower()
	_flight_opens_special_crossing = flight_mission_text.contains("high canopy flight rescue")
	var forward := Vector3(sin(_angle), 0.0, -cos(_angle))
	_flight_velocity = forward * 4.2 + Vector3(0.0, 7.8, 0.0)
	_player_position.y = maxf(_player_position.y, 0.35)
	_avatar_moving_timer = 0.0
	last_move_succeeded = true
	_sync_avatar()
	return "Guardian Flight is active. Keep the movement control held to steer and stay aloft. Releasing it removes lift, so gravity will bring you down onto the ground, rocks or water below. Steer toward a clear landing area before releasing."


func _process_guardian_flight(delta: float) -> void:
	if not _flight_active or delta <= 0.0:
		return
	_flight_remaining = maxf(0.0, _flight_remaining - delta)
	if _flight_control_axis.length() >= 0.08 and _flight_remaining > 0.0:
		var steer := _flight_control_axis.normalized()
		var desired_horizontal := Vector3(steer.x, 0.0, steer.y) * 7.2
		_flight_velocity.x = move_toward(_flight_velocity.x, desired_horizontal.x, 18.0 * delta)
		_flight_velocity.z = move_toward(_flight_velocity.z, desired_horizontal.z, 18.0 * delta)
		_flight_velocity.y = 2.0 if _player_position.y < 5.0 else 0.0
	else:
		_flight_velocity.x = move_toward(_flight_velocity.x, 0.0, 5.0 * delta)
		_flight_velocity.z = move_toward(_flight_velocity.z, 0.0, 5.0 * delta)
		_flight_velocity.y -= 18.0 * delta
	_player_position += _flight_velocity * delta
	if _flight_remaining <= 0.0:
		_flight_velocity.y -= 12.0 * delta
	if _player_position.y <= 0.0:
		_player_position.y = 0.0
		_flight_active = false
		_flight_velocity = Vector3.ZERO
		_flight_control_axis = Vector2.ZERO
		if _flight_opens_special_crossing:
			_special_crossing_open = true
		_flight_opens_special_crossing = false
		_sync_avatar()
		_record_travel_position()
		_update_water_state()
		_try_start_surface_slide(_player_position, _player_position)
		if _endless_roaming:
			_ensure_endless_chunks()
	else:
		_sync_avatar()


func _teleport_block_reason() -> String:
	if _surface_slide_remaining > 0.0 or is_player_in_water():
		return ""
	if _team_mission_active:
		return "Teleport is locked during team missions. Stay with your teammates and complete the shared objective together."
	var mission_text := (String(_scene_info.get("header", "")) + " " + String(_scene_info.get("objective", "")) + " " + String(_scene_info.get("text", ""))).to_lower()
	for required_context in ["blocked route", "sealed passage", "rift gate", "teleport window", "across the ravine", "stranded teammate beyond", "rescue point across the gap", "broken bridge", "collapsed bridge", "river crossing", "across the gorge", "cut-off rescue team"]:
		if mission_text.contains(required_context):
			return ""
	return "Teleport is unavailable here because the mission does not require it. Save this ability for a marked rescue crossing or blocked route."


func _guardian_teleport() -> String:
	var block_reason := _teleport_block_reason()
	if not block_reason.is_empty():
		last_move_succeeded = false
		return block_reason
	if _climb_in_progress or not is_instance_valid(_avatar_rig):
		last_move_succeeded = false
		return "Rescue Teleport is unavailable while another movement is active."
	var was_in_water := is_player_in_water()
	var was_slipping := _surface_slide_remaining > 0.0
	var slip_direction := _surface_slide_velocity.normalized()
	var emergency_escape := was_in_water or was_slipping
	var mission_text := (String(_scene_info.get("header", "")) + " " + String(_scene_info.get("objective", "")) + " " + String(_scene_info.get("text", ""))).to_lower()
	var route_requires_teleport := false
	for required_context in ["blocked route", "sealed passage", "rift gate", "teleport window", "across the ravine", "stranded teammate beyond", "rescue point across the gap", "broken bridge", "collapsed bridge", "river crossing", "across the gorge", "cut-off rescue team"]:
		if mission_text.contains(required_context):
			route_requires_teleport = true
			break
	_climb_in_progress = true
	_flight_active = false
	_flight_velocity = Vector3.ZERO
	_flight_control_axis = Vector2.ZERO
	_surface_slide_remaining = 0.0
	_surface_slide_velocity = Vector3.ZERO
	_surface_slide_kind = ""
	var origin := _player_position
	# Emergency use returns to a nearby dry bank; normal mission use targets the checked marker.
	var destination := _mission_site_position
	if emergency_escape:
		if bool(_cfg.get("river", false)):
			var bank_width := 7.0 if current == "lakeside" else (6.0 if current == "deep_river" else (4.5 if current == "swamp" else 2.25))
			var bank_side := -1.0 if origin.x < 0.0 else 1.0
			destination = Vector3(bank_side * (bank_width + 3.2), 0.0, origin.z)
		else:
			var escape_direction := -slip_direction if slip_direction.length_squared() > 0.01 else Vector3(0.0, 0.0, -1.0)
			destination = origin + escape_direction * 4.5
			destination.y = 0.0
	_special_crossing_open = route_requires_teleport
	_teleport_return_position = origin
	_teleport_return_available = true
	_mission_teleport_completed = route_requires_teleport
	_spawn_combat_flash(origin + Vector3(0.0, 1.0, 0.0), Color(0.35, 0.8, 1.0))
	var fade := create_tween()
	fade.tween_property(_avatar_rig, "scale", Vector3(0.12, 0.12, 0.12), 0.12)
	fade.tween_callback(func():
		if is_instance_valid(_avatar_rig):
			_avatar_rig.position = destination
			_spawn_combat_flash(destination + Vector3(0.0, 1.0, 0.0), Color(0.35, 0.8, 1.0))
	)
	fade.tween_property(_avatar_rig, "scale", Vector3.ONE, 0.16)
	await fade.finished
	_player_position = destination
	_sync_avatar()
	_climb_in_progress = false
	if _endless_roaming:
		_ensure_endless_chunks()
	last_move_succeeded = true
	return "Teleport complete. You are at the marked mission route. A Teleport Back button is now available if you need to return to the exact place where you started."



func has_completed_scene_teleport() -> bool:
	return _mission_teleport_completed


func has_completed_mission_airlift() -> bool:
	return _mission_airlift_completed


func can_return_from_teleport() -> bool:
	return _teleport_return_available and not _team_mission_active and active


func return_from_teleport() -> String:
	last_move_succeeded = false
	if not can_return_from_teleport():
		return "There is no saved teleport return point right now."
	if _climb_in_progress or not is_instance_valid(_avatar_rig):
		return "Teleport return is waiting for the current movement to finish."
	_climb_in_progress = true
	var destination := _teleport_return_position
	_spawn_combat_flash(_player_position + Vector3.UP, Color(0.35, 0.8, 1.0))
	var fade := create_tween()
	fade.tween_property(_avatar_rig, "scale", Vector3(0.12, 0.12, 0.12), 0.12)
	fade.tween_callback(func():
		if is_instance_valid(_avatar_rig):
			_avatar_rig.position = destination
			_spawn_combat_flash(destination + Vector3.UP, Color(0.35, 0.8, 1.0))
	)
	fade.tween_property(_avatar_rig, "scale", Vector3.ONE, 0.16)
	await fade.finished
	_player_position = destination
	_teleport_return_available = false
	_sync_avatar()
	_climb_in_progress = false
	last_move_succeeded = true
	return "You have returned to the exact place where you started. Your mission progress is unchanged."





func use_teleport_room(_confirmed_stuck: bool = true) -> String:
	# Keep older callers on the same real-route recovery behaviour.
	return await retrace_travelled_route()





func _ignite_guardian_signal_fire() -> Dictionary:
	if current in ["deep_river", "river", "storm", "waterfall"]:
		return {"success":false,"name":"Guardian Firecraft","message":"The ground is too wet or exposed for a safe fire. Find a dry, sheltered camp first."}
	if _stage == null:
		return {"success":false,"name":"Guardian Firecraft","message":"There is no safe place to light a signal fire here."}
	if _signal_fire_active:
		return {"success":false,"name":"Guardian Firecraft","message":"The signal fire is already burning. Use its light to guide the rescue team."}
	_signal_fire_active = true
	var fire_root := Node3D.new()
	fire_root.name = "GuardianSignalFire"
	fire_root.position = _player_position + Vector3(0.0, 0.08, 0.0)
	_stage.add_child(fire_root)
	var wood_material := StandardMaterial3D.new()
	wood_material.albedo_color = Color(0.24, 0.13, 0.07)
	wood_material.roughness = 1.0
	for index in range(3):
		var log := MeshInstance3D.new()
		var log_mesh := CylinderMesh.new()
		log_mesh.top_radius = 0.055
		log_mesh.bottom_radius = 0.055
		log_mesh.height = 0.78
		log.mesh = log_mesh
		log.material_override = wood_material
		log.position = Vector3(0.0, 0.08 + float(index) * 0.025, 0.0)
		log.rotation.y = float(index) * PI / 3.0
		log.rotation.z = 0.12 if index == 1 else -0.12
		fire_root.add_child(log)
	for index in range(2):
		var flame := MeshInstance3D.new()
		var flame_mesh := SphereMesh.new()
		flame_mesh.radius = 0.22
		flame_mesh.height = 0.62
		flame.mesh = flame_mesh
		var flame_material := StandardMaterial3D.new()
		flame_material.albedo_color = Color(1.0, 0.34 + float(index) * 0.2, 0.06, 0.92)
		flame_material.emission_enabled = true
		flame_material.emission = Color(1.0, 0.22, 0.025)
		flame_material.emission_energy_multiplier = 1.8
		flame_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		flame.material_override = flame_material
		flame.position = Vector3(0.0, 0.42 + float(index) * 0.08, 0.0)
		flame.scale = Vector3(0.72, 1.0, 0.72) if index == 0 else Vector3(0.48, 0.78, 0.48)
		fire_root.add_child(flame)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.42, 0.12)
	glow.light_energy = 1.6
	glow.omni_range = 8.0
	glow.position = Vector3(0.0, 0.9, 0.0)
	fire_root.add_child(glow)
	var lifetime := create_tween()
	lifetime.tween_interval(22.0)
	lifetime.tween_callback(func():
		if is_instance_valid(fire_root):
			fire_root.queue_free()
		_signal_fire_active = false
	)
	return {"success":true,"name":"Guardian Firecraft","message":"A controlled signal fire is burning at the safe rescue point. Its light can guide rescuers and warm the team. It will fade after a short time; it cannot burn people or wildlife."}

func _activate_kavya_support(level: int) -> Dictionary:
	if _guardian_power_cooldown > 0.0:
		return {"success":false,"message":"Kavya's support ability is recharging. Try again shortly."}
	_guardian_power_cooldown = 4.0
	var tier := 1 + posmod(maxi(1, level) - 1, 4)
	_spawn_combat_flash(_player_position + Vector3(0.0, 1.2, 0.0), Color(0.35, 0.82, 0.72))
	match tier:
		1:
			var before := _survival_health
			_survival_health = mini(SURVIVAL_MAX_HEALTH, _survival_health + 18)
			survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
			return {"success":_survival_health > before,"name":"Field Recovery","tier":tier,"message":"Kavya uses a small recovery boost to restore up to eighteen health points."}
		2:
			_guardian_shield_timer = maxf(_guardian_shield_timer, 8.0)
			return {"success":true,"name":"Team Cover","tier":tier,"message":"Kavya activates a short eight-second protective field to help her survive beside the team."}
		3:
			return {"success":true,"name":"Rescue Focus","tier":tier,"message":"Kavya checks nearby rescue markers and safe routes so the team can reach people safely."}
		4:
			var quick_step := move_player(Vector2(0.0, -1.0), 4.0)
			return {"success":last_move_succeeded,"name":"Quick Escape","tier":tier,"message":"Kavya makes a short evasive move to reach cover. " + quick_step}
	return {"success":false,"message":"Kavya's support ability is unavailable in this scene."}


func activate_wildlife_deterrent() -> Dictionary:
	var device_name := "Guardian Sonic Deterrent"
	if _weapon_cooldown > 0.0:
		return {"hit":false,"weapon":device_name,"message":"The harmless deterrent is recharging. Wait a moment."}
	_weapon_cooldown = 0.8
	var target_index := -1
	var nearest_distance := 999.0
	for index in range(_animal_roots.size()):
		var entry: Dictionary = _animal_roots[index]
		if String(entry.get("kind", "")) not in ["crocodile", "wild_boar"]:
			continue
		var target := entry.get("node") as Node3D
		if not is_instance_valid(target):
			continue
		var distance := _player_position.distance_to(target.position)
		if distance < nearest_distance:
			nearest_distance = distance
			target_index = index
	if target_index < 0 or nearest_distance > 22.0:
		return {"hit":false,"weapon":device_name,"message":"No animal needs guidance nearby. Keep exploring without disturbing wildlife."}
	var target_entry: Dictionary = _animal_roots[target_index]
	var target_node := target_entry.get("node") as Node3D
	var target_species := String(target_entry.get("species", "wild animal"))
	var pulse := MeshInstance3D.new()
	var pulse_mesh := SphereMesh.new()
	pulse_mesh.radius = 0.42
	pulse_mesh.height = 0.42
	pulse.mesh = pulse_mesh
	var pulse_material := StandardMaterial3D.new()
	pulse_material.albedo_color = Color(0.2, 0.85, 1.0, 0.72)
	pulse_material.emission_enabled = true
	pulse_material.emission = Color(0.1, 0.6, 1.0)
	pulse_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pulse.material_override = pulse_material
	pulse.position = target_node.position + Vector3(0.0, 0.9, 0.0)
	_stage.add_child(pulse)
	var pulse_tween := create_tween()
	pulse_tween.tween_property(pulse, "scale", Vector3.ONE * 2.0, 0.24)
	pulse_tween.tween_callback(pulse.queue_free)
	# The sound-and-light signal creates distance. It never strikes, injures or kills wildlife.
	var retreat_direction := (target_node.position - _player_position).normalized()
	var retreat_tween := create_tween()
	retreat_tween.tween_property(target_node, "position", target_node.position + retreat_direction * 24.0, 1.8)
	retreat_tween.tween_callback(target_node.queue_free)
	_animal_roots.remove_at(target_index)
	return {"hit":true,"defeated":true,"species":target_species,"weapon":device_name,"message":target_species + " has been safely guided away by a harmless sound-and-light signal. No animal is touched, injured or killed."}


func _equipment_for_scene(scene_id: String) -> Array:
	if scene_id.begins_with("a"):
		if scene_id == "a1": return ["map", "whistle", "water_bottle", "first_aid"]
		if scene_id in ["a2", "a3"]: return ["map", "compass", "whistle"]
		if scene_id in ["a4", "a5", "a6", "a7"]: return ["water_bottle", "first_aid"]
		if scene_id in ["a8", "a9"]: return ["radio", "flashlight", "whistle"]
		return ["notebook", "radio"]
	if scene_id.begins_with("b"):
		if scene_id in ["b1", "b2", "b3"]: return ["radio", "binoculars", "camera"]
		if scene_id == "b5": return ["rake", "radio"]
		if scene_id in ["b6", "b7", "b8", "b9"]: return ["radio", "walking_stick", "first_aid"]
		return ["notebook", "radio"]
	if scene_id.begins_with("c"):
		if scene_id in ["c1", "c2", "c3", "c3b", "c4"]: return ["rope", "depth_stick", "whistle"]
		if scene_id in ["c5", "c6", "c7", "c8"]: return ["rope", "first_aid", "radio"]
		return ["notebook", "radio"]
	if scene_id.begins_with("d"):
		if scene_id in ["d1", "d2", "d3", "d4", "d5", "d6"]: return ["radio", "flashlight", "rope", "first_aid"]
		return ["notebook", "radio"]
	if scene_id.begins_with("e"):
		if scene_id in ["e1", "e2", "e3", "e4", "e5", "e6", "e7"]: return ["notebook", "pruning_shears", "water_bottle"]
		return ["camera", "notebook"]
	if scene_id.begins_with("f"):
		return ["camera", "notebook", "radio", "compass"]
	return ["map", "radio", "water_bottle"]


func _rebuild_scene_cast() -> void:
	for old_rig in _cast_rigs:
		if is_instance_valid(old_rig):
			old_rig.queue_free()
	_cast_rigs.clear()
	_rescue_victim = null
	if is_instance_valid(_niharika_rig):
		_niharika_rig.queue_free()
	_niharika_rig = null
	if is_instance_valid(_kavyanshu_rig):
		_kavyanshu_rig.queue_free()
	_kavyanshu_rig = null
	if _stage == null or _scene_info.is_empty():
		return
	var scene_id := String(_scene_info.get("scene_id", ""))
	var cast: Array[Dictionary] = []
	if scene_id.begins_with("s"):
		var kavya_expression := "focused"
		if scene_id in ["s3", "s6"]:
			kavya_expression = "warning"
		elif scene_id in ["s4", "s7"]:
			kavya_expression = "reassure"
		cast = [
			{"type": "kavya", "position": Vector3(4.7, 0.0, 1.2), "expression": kavya_expression, "gear": ["radio", "map", "first_aid"]}
		]
		if scene_id in ["s4", "s7", "s_rescue_plan"]:
			cast.append({"type": "female_volunteer", "position": Vector3(-4.2, 0.0, 2.1), "expression": "worried", "gear": ["water_bottle", "first_aid"]})
	elif scene_id.begins_with("a"):
		cast = [
			{"type": "kavya", "position": Vector3(4.7, 0.0, 1.2), "expression": "focused", "gear": ["radio", "map", "whistle"]},
			{"type": "tara", "position": Vector3(-4.2, 0.0, 2.1), "expression": "curious", "gear": ["water_bottle"]}
		]
	elif scene_id.begins_with("b"):
		cast = [
			{"type": "kavya", "position": Vector3(4.7, 0.0, 1.2), "expression": "focused", "gear": ["radio", "notebook"]},
			{"type": "elder_man", "position": Vector3(-4.2, 0.0, 2.1), "expression": "worried", "gear": ["walking_stick", "camera"]}
		]
	elif scene_id.begins_with("c"):
		cast = [
			{"type": "kavya", "position": Vector3(4.7, 0.0, 1.2), "expression": "focused", "gear": ["radio", "rope"]},
			{"type": "elder_woman", "position": Vector3(-4.2, 0.0, 2.1), "expression": "worried", "gear": ["walking_stick", "water_bottle"]}
		]
	elif scene_id.begins_with("d"):
		cast = [
			{"type": "kavya", "position": Vector3(4.7, 0.0, 1.2), "expression": "scared", "gear": ["radio", "flashlight"]},
			{"type": "female_volunteer", "position": Vector3(-4.2, 0.0, 2.1), "expression": "worried", "gear": ["first_aid", "water_bottle"]}
		]
	elif scene_id.begins_with("e"):
		cast = [
			{"type": "kavya", "position": Vector3(4.7, 0.0, 1.2), "expression": "happy", "gear": ["notebook", "pruning_shears"]},
			{"type": "male_volunteer", "position": Vector3(-4.2, 0.0, 2.1), "expression": "calm", "gear": ["water_bottle", "walking_stick"]}
		]
	elif scene_id.begins_with("f"):
		cast = [
			{"type": "kavya", "position": Vector3(4.7, 0.0, 1.2), "expression": "focused", "gear": ["camera", "notebook"]},
			{"type": "elder_man", "position": Vector3(-4.2, 0.0, 2.1), "expression": "surprised", "gear": ["notebook", "walking_stick"]}
		]
	# Add the people explicitly present in key story moments, rather than reusing one crowd model.
	if scene_id == "a3":
		cast.append({"type": "teacher", "position": Vector3(-6.2, 0.0, -0.4), "expression": "worried", "gear": ["map", "water_bottle"]})
		cast.append({"type": "school_boy", "position": Vector3(6.4, 0.0, -0.6), "expression": "curious", "gear": ["water_bottle"]})
		cast.append({"type": "school_girl", "position": Vector3(6.2, 0.0, -3.2), "expression": "worried", "gear": ["water_bottle"]})
	if scene_id == "b3" or scene_id == "b8":
		cast.append({"type": "school_boy", "position": Vector3(-6.1, 0.0, -0.2), "expression": "curious", "gear": ["camera"]})
	if scene_id == "b6":
		cast.append({"type": "visitor_woman", "position": Vector3(-6.1, 0.0, -0.2), "expression": "worried", "gear": ["water_bottle"]})
	if scene_id.begins_with("c") and scene_id != "c20":
		cast.append({"type": "sita", "position": Vector3(-6.1, 0.0, -0.2), "expression": "worried", "gear": ["walking_stick", "water_bottle"]})
	if scene_id == "c20":
		cast.append({"type": "female_volunteer", "position": Vector3(-0.65, -0.12, -1.7), "expression": "scared", "gear": ["first_aid"]})
	if scene_id in ["c1", "c2", "c3", "c4", "c5"]:
		cast.append({"type": "school_boy", "position": Vector3(6.4, 0.0, -0.6), "expression": "curious", "gear": ["water_bottle"]})
		cast.append({"type": "school_girl", "position": Vector3(6.2, 0.0, -3.2), "expression": "worried", "gear": ["water_bottle"]})
	for entry in cast:
		var actor := ProceduralRanger.new()
		actor.name = "StoryCharacter_" + String(entry["type"])
		_stage.add_child(actor)
		actor.build(String(entry["type"]))
		actor.position = entry["position"]
		actor.set_equipment(entry["gear"])
		actor.set_expression(String(entry["expression"]))
		if scene_id in ["c20", "s_rescue_plan"] and String(entry["type"]) == "female_volunteer":
			if scene_id == "c20":
				actor.set_water_pose(true)
				actor.set_expression("scared")
			_rescue_victim = actor
		_cast_rigs.append(actor)

	# The unnamed female protector is always present beside Kuldeep's male
	# character, including offline guest play, solo missions and team missions.
	# Other player characters never receive this companion.
	if GameManager.has_selected_avatar():
		if GameManager.has_niharika_companion():
			_niharika_rig = ProceduralRanger.new()
			_niharika_rig.name = "Guardian_Protector_Companion"
			_stage.add_child(_niharika_rig)
			_niharika_rig.build("niharika")
			_niharika_rig.position = _player_position + Vector3(-1.5, 0.0, 1.0)
			_niharika_rig.set_equipment(["radio", "first_aid", "water_bottle"])
			_niharika_rig.set_expression("calm")
		_kavyanshu_rig = ProceduralRanger.new()
		_kavyanshu_rig.name = "Kavyanshu_Field_Team_Companion"
		_stage.add_child(_kavyanshu_rig)
		_kavyanshu_rig.build("kavyanshu")
		_kavyanshu_rig.position = _player_position + Vector3(1.55, 0.0, 1.0)
		_kavyanshu_rig.set_equipment(["radio", "map", "first_aid", "flashlight"])
		_kavyanshu_rig.set_expression("focused")


func _mi(mesh: Mesh, col: Color, pos: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.86
	mat.metallic = 0.0
	m.material_override = mat
	m.position = pos
	_stage.add_child(m)
	return m


func _water_mat(col: Color = Color(0.12, 0.45, 0.7)) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = WATER_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("col", Vector3(col.r, col.g, col.b))
	mat.set_shader_parameter("flow_speed", 3.2 if current == "deep_river" or current == "storm" else 1.0)
	mat.set_shader_parameter("wave_strength", 0.16 if current == "deep_river" or current == "storm" else 0.08)
	_water_materials.append(mat)
	return mat


func _load_tree_pack() -> void:
	if _tree_pack_loaded:
		return
	if not FileAccess.file_exists(TREE_PACK_SCENE):
		push_warning("Prepared Sketch tree scene is missing; using the built-in forest trees.")
		return

	var gltf_document := GLTFDocument.new()
	var gltf_state := GLTFState.new()
	if gltf_document.append_from_file(TREE_PACK_SCENE, gltf_state) != OK:
		push_warning("Prepared Sketch tree scene could not be loaded; using the built-in forest trees.")
		return
	var imported_scene := gltf_document.generate_scene(gltf_state)
	if imported_scene == null:
		push_warning("Prepared Sketch tree scene could not be created; using the built-in forest trees.")
		return

	var seasonal_groups := {
		"spring": _find_tree_group(imported_scene, "Spring_"),
		"summer": _find_tree_group(imported_scene, "Summer_"),
		"autumn": _find_tree_group(imported_scene, "Autumn_")
	}
	for season_name in seasonal_groups:
		var group: Node = seasonal_groups[season_name]
		var variants: Array[Node3D] = []
		if group != null:
			for child in group.get_children():
				if child is Node3D:
					var tree_variant := (child as Node3D).duplicate() as Node3D
					tree_variant.transform = Transform3D.IDENTITY
					variants.append(tree_variant)
		if not variants.is_empty():
			_tree_pack_variants[season_name] = variants

	imported_scene.free()
	if _tree_pack_variants.size() != 3:
		_tree_pack_variants.clear()
		push_warning("One or more Sketch seasons are unavailable; using the built-in forest trees.")
		return
	_tree_pack_loaded = true
	show_setting(current if not current.is_empty() else "jungle")

func _find_tree_group(root: Node, name_prefix: String) -> Node:
	if root.name.begins_with(name_prefix):
		return root
	for child in root.get_children():
		var found := _find_tree_group(child, name_prefix)
		if found != null:
			return found
	return null


func _tree(p: Vector3, rng: RandomNumberGenerator) -> void:
	_tree_positions.append(p)
	if _tree_pack_loaded:
		var season_name := "autumn" if current in ["autumn_forest", "sunset_ridge"] else ("spring" if current in ["jungle", "meadow", "bamboo_grove", "waterfall", "lakeside"] else "summer")
		var variants: Array = _tree_pack_variants.get(season_name, [])
		if not variants.is_empty():
			var tree_model := (variants[rng.randi_range(0, variants.size() - 1)] as Node3D).duplicate() as Node3D
			tree_model.transform = Transform3D.IDENTITY
			tree_model.name = "SketchfabTree"
			_stage.add_child(tree_model)
			tree_model.position = p
			tree_model.rotation.y = rng.randf_range(0.0, TAU)
			var tree_scale := rng.randf_range(0.72, 1.08)
			tree_model.scale = Vector3.ONE * tree_scale
			return
	var h: float = rng.randf_range(2.5, 5.0)
	var tm := CylinderMesh.new()
	tm.top_radius = 0.18
	tm.bottom_radius = 0.3
	tm.height = h
	_mi(tm, Color(0.35, 0.22, 0.12), p + Vector3(0.0, h * 0.5, 0.0))
	for side in [-1.0, 1.0]:
		var branch := CylinderMesh.new()
		branch.top_radius = 0.055
		branch.bottom_radius = 0.12
		branch.height = h * 0.34
		var branch_node := _mi(branch, Color(0.29, 0.18, 0.1), p + Vector3(side * 0.52, h * 0.68, 0.0))
		branch_node.rotation_degrees.z = side * 42.0
	var cm := SphereMesh.new()
	cm.radial_segments = 32
	cm.rings = 20
	var rad: float = rng.randf_range(1.2, 2.0)
	cm.radius = rad
	cm.height = rad * 2.0
	var g: float = rng.randf_range(0.35, 0.6)
	var canopy_color := Color(0.72, rng.randf_range(0.25, 0.48), 0.08) if current == "autumn_forest" else Color(0.08, g, 0.2)
	var crown := _mi(cm, canopy_color, p + Vector3(0.0, h + rad * 0.5, 0.0))
	_sway_nodes.append(crown)
	for offset in [Vector3(-rad * 0.55, h + rad * 0.3, 0.0), Vector3(rad * 0.55, h + rad * 0.28, 0.08), Vector3(0.0, h + rad * 0.65, -rad * 0.42)]:
		var cluster := SphereMesh.new()
		cluster.radial_segments = 24
		cluster.rings = 16
		cluster.radius = rad * 0.62
		cluster.height = rad * 1.2
		var cluster_color := Color(0.82, rng.randf_range(0.3, 0.52), 0.06) if current == "autumn_forest" else Color(0.07, minf(0.72, g + 0.08), 0.18)
		var leaf_cluster := _mi(cluster, cluster_color, p + offset)
		_sway_nodes.append(leaf_cluster)


func _build_river_surface(rng: RandomNumberGenerator, setting_name: String, water_color: Color, has_fall: bool) -> void:
	# A triangulated, gently winding channel gives the river a real 3D surface
	# instead of a single flat PlaneMesh. The shader adds moving highlights.
	var half_width := 7.0 if setting_name == "lakeside" else (6.0 if setting_name == "deep_river" else (4.5 if setting_name == "swamp" else 2.25))
	var half_length := 7.0 if setting_name == "lakeside" else (24.0 if setting_name == "deep_river" else (22.0 if setting_name == "swamp" else 20.0))
	var center_z := 14.0 if has_fall else 0.0
	var columns := 15
	var rows := 49
	var phase := rng.randf_range(0.0, TAU)
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for row in range(rows):
		var along := float(row) / float(rows - 1)
		var z := center_z - half_length + along * half_length * 2.0
		var bend := sin(along * TAU * 1.25 + phase) * (0.42 if setting_name != "lakeside" else 0.8)
		var width := half_width * (0.88 + 0.12 * sin(along * TAU * 2.0 + phase * 0.7))
		for column in range(columns):
			var across := float(column) / float(columns - 1) * 2.0 - 1.0
			var x := bend + across * width
			var shallow_lift := (1.0 - absf(across)) * 0.10
			var ripple_height := sin(along * TAU * 5.0 + across * 7.0 + phase) * 0.018
			vertices.append(Vector3(x, 0.055 + shallow_lift + ripple_height, z))
			normals.append(Vector3.UP)
			uvs.append(Vector2(float(column) / float(columns - 1), along))
	for row in range(rows - 1):
		for column in range(columns - 1):
			var a := row * columns + column
			var b := a + 1
			var c := a + columns
			var d := c + 1
			indices.append_array(PackedInt32Array([a, c, b, b, c, d]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var river_mesh := ArrayMesh.new()
	river_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var river := _mi(river_mesh, Color.WHITE, Vector3.ZERO)
	river.name = "3D_Winding_River_Surface"
	river.material_override = _water_mat(water_color)
	river.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Lightweight current foam keeps river flow readable without external assets.
	var foam_particles := CPUParticles3D.new()
	foam_particles.name = "River_Current_Foam"
	foam_particles.amount = (12 if setting_name == "deep_river" else 8) if _performance_profile == "cool" else (30 if setting_name == "deep_river" else 20)
	foam_particles.lifetime = 4.8
	foam_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	foam_particles.emission_box_extents = Vector3(half_width * 0.72, 0.025, half_length * 0.78)
	foam_particles.direction = Vector3(0.0, 0.0, 1.0)
	foam_particles.spread = 5.0
	foam_particles.initial_velocity_min = 0.35
	foam_particles.initial_velocity_max = 1.1 if setting_name == "deep_river" else 0.8
	foam_particles.gravity = Vector3.ZERO
	foam_particles.position = Vector3(0.0, 0.17, center_z)
	var foam_mesh := SphereMesh.new()
	foam_mesh.radius = 0.055
	foam_mesh.height = 0.035
	var foam_material := StandardMaterial3D.new()
	foam_material.albedo_color = Color(0.82, 0.94, 0.98, 0.72)
	foam_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	foam_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	foam_mesh.material = foam_material
	foam_particles.mesh = foam_mesh
	foam_particles.emitting = not reduce_motion and _performance_profile != "cool"
	_stage.add_child(foam_particles)

	if has_fall:
		var waterfall_mist := CPUParticles3D.new()
		waterfall_mist.name = "Waterfall_Base_Mist"
		waterfall_mist.amount = 24
		waterfall_mist.lifetime = 1.8
		waterfall_mist.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		waterfall_mist.emission_box_extents = Vector3(2.2, 0.08, 0.45)
		waterfall_mist.direction = Vector3(0.0, 0.75, 0.15)
		waterfall_mist.spread = 28.0
		waterfall_mist.initial_velocity_min = 0.35
		waterfall_mist.initial_velocity_max = 0.9
		waterfall_mist.gravity = Vector3(0.0, -0.18, 0.0)
		waterfall_mist.position = Vector3(0.0, 0.35, 14.0)
		var mist_mesh := SphereMesh.new()
		mist_mesh.radius = 0.12
		mist_mesh.height = 0.14
		var mist_material := StandardMaterial3D.new()
		mist_material.albedo_color = Color(0.82, 0.93, 0.98, 0.22)
		mist_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mist_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mist_mesh.material = mist_material
		waterfall_mist.mesh = mist_mesh
		waterfall_mist.emitting = not reduce_motion
		_stage.add_child(waterfall_mist)


func _build_riverbanks(rng: RandomNumberGenerator, setting_name: String) -> void:
	if _stage == null:
		return
	var half_width := 7.0 if setting_name == "lakeside" else (6.0 if setting_name == "deep_river" else (4.5 if setting_name == "swamp" else 2.25))
	var half_length := 7.0 if setting_name == "lakeside" else (24.0 if setting_name == "deep_river" else (22.0 if setting_name == "swamp" else 20.0))
	var center_z := 14.0 if setting_name == "waterfall" else 0.0
	var shore_width := 2.0 if setting_name in ["deep_river", "swamp"] else 1.45
	for side in [-1.0, 1.0]:
		var shore := BoxMesh.new()
		shore.size = Vector3(shore_width, 0.18, half_length * 2.0)
		var shore_node := _mi(shore, Color(0.39, 0.34, 0.23), Vector3(side * (half_width + shore_width * 0.48), 0.035, center_z))
		shore_node.name = "RaisedGravelRiverBank"
		for n in range(13):
			var z := center_z - half_length + 2.0 + float(n) * ((half_length * 2.0 - 4.0) / 12.0)
			var rock := SphereMesh.new()
			var radius := rng.randf_range(0.28, 0.62)
			rock.radius = radius
			rock.height = radius * 0.72
			var rock_node := _mi(rock, Color(0.38, 0.36, 0.31), Vector3(side * (half_width + rng.randf_range(0.12, 0.62)), 0.18, z))
			rock_node.scale = Vector3(1.45, 0.72, 1.1)
		for n in range(5):
			var z := center_z - half_length + 4.0 + float(n) * ((half_length * 2.0 - 8.0) / 4.0)
			for blade in range(3):
				var reed := CylinderMesh.new()
				reed.top_radius = 0.025
				reed.bottom_radius = 0.055
				reed.height = rng.randf_range(0.65, 1.05)
				var reed_node := _mi(reed, Color(0.16, 0.4, 0.14), Vector3(side * (half_width + 0.12 + float(blade) * 0.16), reed.height * 0.5, z + float(blade) * 0.12))
				reed_node.rotation_degrees.z = side * rng.randf_range(4.0, 13.0)
		var marker := CylinderMesh.new()
		marker.top_radius = 0.07
		marker.bottom_radius = 0.11
		marker.height = 1.25
		var post := _mi(marker, Color(0.86, 0.66, 0.18), Vector3(side * (half_width + shore_width * 0.65), 0.64, center_z + half_length * 0.72))
		post.name = "SafeRiverRouteMarker"
		var cap := SphereMesh.new()
		cap.radius = 0.17
		cap.height = 0.2
		var cap_node := _mi(cap, Color(0.95, 0.82, 0.34), post.position + Vector3(0.0, 0.68, 0.0))
		(cap_node.material_override as StandardMaterial3D).emission_enabled = true
		(cap_node.material_override as StandardMaterial3D).emission = Color(0.5, 0.3, 0.06)
	ProceduralRiverbankEcology.build(_stage, rng, setting_name, half_width, half_length, center_z)
	_surface_hazard_zones.append_array(ProceduralSurfaceHazards.build(_stage, rng, setting_name, half_width, half_length, center_z))


func _build_clouds(rng: RandomNumberGenerator, setting_name: String) -> void:
	var cloud_count := 5 if setting_name != "storm" else 7
	for i in range(cloud_count):
		var cloud_position := Vector3(rng.randf_range(-28.0, 28.0), rng.randf_range(12.0, 18.0), rng.randf_range(-25.0, -8.0))
		for puff_index in range(4):
			var puff := SphereMesh.new()
			puff.radius = rng.randf_range(1.0, 1.8)
			puff.height = puff.radius * 0.7
			var cloud_color := Color(0.28, 0.31, 0.38) if setting_name == "storm" or setting_name == "hut" else Color(0.88, 0.93, 0.96)
			var offset := Vector3(float(puff_index - 2) * 1.15, rng.randf_range(-0.25, 0.3), 0.0)
			var cloud_piece := _mi(puff, cloud_color, cloud_position + offset)
			_clouds.append(cloud_piece)


func _set_story_expression(expression_name: String) -> void:
	if is_instance_valid(_avatar_rig):
		_avatar_rig.set_expression(expression_name)


func _build_mountains(rng: RandomNumberGenerator, setting_name: String) -> void:
	var peak_count := 8 if setting_name != "meadow" else 5
	for i in range(peak_count):
		var height := rng.randf_range(12.0, 23.0)
		var radius := rng.randf_range(6.0, 11.0)
		var peak := CylinderMesh.new()
		peak.top_radius = 0.0
		peak.bottom_radius = radius
		peak.height = height
		var x := -34.0 + float(i) * (68.0 / float(maxi(1, peak_count - 1)))
		var z := -34.0 - rng.randf_range(0.0, 7.0)
		_mi(peak, Color(0.25, 0.34, 0.34) if setting_name == "mountain" else Color(0.19, 0.29, 0.22), Vector3(x, height * 0.5 - 1.0, z))
		if setting_name == "mountain" or setting_name == "dawn":
			var snow := CylinderMesh.new()
			snow.top_radius = 0.0
			snow.bottom_radius = radius * 0.34
			snow.height = height * 0.3
			_mi(snow, Color(0.88, 0.92, 0.9), Vector3(x, height * 0.82, z + 0.1))


func _build_trail_route(rng: RandomNumberGenerator, setting_name: String) -> void:
	# Each fresh world gets a genuinely different winding trail. The final
	# section rises onto a nearby mountain instead of leaving every peak decorative.
	_trail_points.clear()
	var scene_id := String(_scene_info.get("scene_id", ""))
	var river_setting := bool(_cfg.get("river", false))
	var start_x := 8.1 if river_setting else (3.8 if scene_id == "c20" else 1.5)
	var current_x := start_x
	var current_z := 3.0
	_trail_points.append(Vector3(current_x, 0.0, current_z))
	for turn_index in range(5):
		if river_setting:
			current_x = clampf(current_x + rng.randf_range(-2.0, 2.0), 6.8, 14.0)
		else:
			current_x = clampf(current_x + rng.randf_range(-7.0, 7.0), -12.0, 12.0)
		current_z -= rng.randf_range(4.5, 6.5)
		_trail_points.append(Vector3(current_x, 0.0, current_z))
	var mountain_x := 15.0 if river_setting else (-15.0 if current_x >= 0.0 else 15.0)
	for climb_step in range(1, 5):
		var fraction := float(climb_step) / 4.0
		_trail_points.append(Vector3(
			lerpf(current_x, mountain_x, fraction),
			fraction * 13.8,
			lerpf(current_z, -25.0, fraction)
		))
	var hill := CylinderMesh.new()
	hill.top_radius = 1.0
	hill.bottom_radius = 10.0
	hill.height = 14.0
	var hill_node := _mi(hill, Color(0.24, 0.32, 0.27), Vector3(mountain_x, 7.0, -25.0))
	hill_node.name = "ClimbableTrailMountain"
	var summit_pad := CylinderMesh.new()
	summit_pad.top_radius = 2.2
	summit_pad.bottom_radius = 2.2
	summit_pad.height = 0.22
	_mi(summit_pad, Color(0.48, 0.43, 0.28), Vector3(mountain_x, 13.72, -25.0))
	var summit_pole := CylinderMesh.new()
	summit_pole.top_radius = 0.055
	summit_pole.bottom_radius = 0.075
	summit_pole.height = 2.1
	_mi(summit_pole, Color(0.86, 0.82, 0.68), Vector3(mountain_x + 0.9, 14.85, -25.0))
	var summit_flag := BoxMesh.new()
	summit_flag.size = Vector3(1.25, 0.72, 0.08)
	_mi(summit_flag, Color(1.0, 0.78, 0.12), Vector3(mountain_x + 1.55, 15.35, -25.0))
	for i in range(_trail_points.size() - 1):
		var a := _trail_points[i]
		var b := _trail_points[i + 1]
		var delta := b - a
		var horizontal_length := Vector2(delta.x, delta.z).length()
		if horizontal_length < 0.1:
			continue
		var trail_mesh := BoxMesh.new()
		trail_mesh.size = Vector3(_trail_width, 0.16, horizontal_length + 0.3)
		var trail_node := _mi(trail_mesh, Color(0.43, 0.32, 0.21), (a + b) * 0.5 + Vector3(0.0, 0.08, 0.0))
		trail_node.name = "WindingTrailSegment"
		trail_node.rotation.y = atan2(-delta.x, -delta.z)
		trail_node.rotation.x = -atan2(delta.y, horizontal_length)
		if i % 2 == 0:
			var marker := CylinderMesh.new()
			marker.top_radius = 0.09
			marker.bottom_radius = 0.12
			marker.height = 0.9
			_mi(marker, Color(0.92, 0.72, 0.22), a + Vector3(-_trail_width * 0.65, 0.45, 0.0))


func _configure_mission_site() -> void:
	var scene_id := String(_scene_info.get("scene_id", ""))
	if _endless_roaming:
		_mission_site_position = _player_position + Vector3(0.0, 0.0, -14.0)
	elif scene_id.begins_with("a"):
		_mission_site_position = _trail_points[mini(2, _trail_points.size() - 1)] if not _trail_points.is_empty() else Vector3(0.0, 0.0, -7.0)
	elif scene_id.begins_with("b"):
		# The opening waterfall mission requires the full climb to the summit.
		# Later waterfall tasks use a nearer marked trail point beside the falls.
		if scene_id == "b1" and not _trail_points.is_empty():
			_mission_site_position = _trail_points[_trail_points.size() - 1]
		else:
			_mission_site_position = _trail_points[mini(2, _trail_points.size() - 1)] if not _trail_points.is_empty() else Vector3(0.0, 0.0, -7.0)
	elif scene_id.begins_with("c"):
		# River tasks begin at a marked launch point on firm ground.
		_mission_site_position = Vector3(7.2, 0.0, 2.0)
	elif scene_id.begins_with("d"):
		var hut_near := _nearest_trail_point(Vector3(5.0, 0.0, -2.0))
		_mission_site_position = hut_near.get("point", Vector3(5.0, 0.0, -2.0))
	elif scene_id.begins_with("e"):
		_mission_site_position = _trail_points[mini(3, _trail_points.size() - 1)] if not _trail_points.is_empty() else Vector3(-5.0, 0.0, -5.0)
	elif scene_id.begins_with("f"):
		_mission_site_position = Vector3(0.0, 0.0, 0.0)
	else:
		_mission_site_position = _trail_points[mini(1, _trail_points.size() - 1)] if not _trail_points.is_empty() else Vector3(0.0, 0.0, -5.0)
	var mission_text := (String(_scene_info.get("header", "")) + " " + String(_scene_info.get("objective", "")) + " " + String(_scene_info.get("text", ""))).to_lower()
	var required_travel_mode := String(_scene_info.get("required_travel_mode", "walk"))
	if required_travel_mode == "aircraft":
		_mission_site_position = _player_position + Vector3(0.0, 0.0, -72.0)
	elif required_travel_mode == "teleport" and _endless_roaming:
		_mission_site_position = _player_position + Vector3(sin(_angle), 0.0, -cos(_angle)) * 42.0
	if mission_text.contains("high canopy flight rescue"):
		_mission_site_position.y = 6.0
		var landing_deck := BoxMesh.new()
		landing_deck.size = Vector3(7.0, 0.42, 7.0)
		_mi(landing_deck, Color(0.32, 0.25, 0.14), _mission_site_position + Vector3(0.0, -0.25, 0.0))
		for deck_side in [-1.0, 1.0]:
			var rail_post := CylinderMesh.new()
			rail_post.top_radius = 0.09
			rail_post.bottom_radius = 0.11
			rail_post.height = 1.35
			_mi(rail_post, Color(0.48, 0.39, 0.24), _mission_site_position + Vector3(deck_side * 3.0, 0.55, -3.0))
			_mi(rail_post, Color(0.48, 0.39, 0.24), _mission_site_position + Vector3(deck_side * 3.0, 0.55, 3.0))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.85
	ring.outer_radius = 1.08
	_mission_site_marker = _mi(ring, Color(1.0, 0.78, 0.18), _mission_site_position + Vector3(0.0, 0.22, 0.0))
	_mission_site_marker.name = "MissionSiteMarker"
	_mission_site_marker.rotation_degrees.x = 90.0
	var beacon := CylinderMesh.new()
	beacon.top_radius = 0.06
	beacon.bottom_radius = 0.06
	beacon.height = 2.2
	var beacon_node := _mi(beacon, Color(1.0, 0.82, 0.28), _mission_site_position + Vector3(0.0, 1.25, 0.0))
	beacon_node.name = "MissionSiteBeacon"
	var marker_material := _mission_site_marker.material_override as StandardMaterial3D
	marker_material.emission_enabled = true
	marker_material.emission = Color(1.0, 0.62, 0.08)
	_mission_site_beacon = beacon_node
	# Show the mission destination as a physical 3D sign in the world, not as
	# another persistent HUD paragraph. Spoken guidance remains available to
	# screen-reader players, while everyone can identify the actual destination.
	var mission_sign := Label3D.new()
	mission_sign.name = "MissionSiteWorldLabel"
	mission_sign.text = String(_scene_info.get("header", "MISSION")).strip_edges().to_upper()
	mission_sign.font_size = 56
	mission_sign.pixel_size = 0.009
	mission_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	mission_sign.no_depth_test = true
	mission_sign.outline_size = 10
	mission_sign.outline_modulate = Color(0.035, 0.055, 0.035, 0.96)
	mission_sign.modulate = Color(1.0, 0.91, 0.48, 1.0)
	mission_sign.position = _mission_site_position + Vector3(0.0, 3.15, 0.0)
	mission_sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mission_sign.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_stage.add_child(mission_sign)
	var material := beacon_node.material_override as StandardMaterial3D
	material.emission_enabled = true
	material.emission = Color(0.9, 0.58, 0.08)
	_mission_site_light = OmniLight3D.new()
	_mission_site_light.name = "MissionSiteGlow"
	_mission_site_light.light_color = Color(1.0, 0.72, 0.2)
	_mission_site_light.light_energy = 1.5
	_mission_site_light.omni_range = 5.5
	_mission_site_light.position = _mission_site_position + Vector3(0.0, 1.6, 0.0)
	_stage.add_child(_mission_site_light)


func get_player_world_position() -> Vector3:
	return _player_position


func is_parked_vehicle_at_mission_site() -> bool:
	# A transport objective is only ready for hand-off when the vehicle itself
	# has been parked at the active marker, not merely when the player is nearby.
	for entry in _vehicle_roots:
		var vehicle := entry.get("node") as Node3D
		if not is_instance_valid(vehicle):
			continue
		var horizontal_distance := Vector2(vehicle.position.x - _mission_site_position.x, vehicle.position.z - _mission_site_position.z).length()
		if horizontal_distance <= 4.5 and absf(vehicle.position.y - _mission_site_position.y) <= 3.2:
			return true
	return false


func is_at_mission_site() -> bool:
	var horizontal_distance := Vector2(_player_position.x - _mission_site_position.x, _player_position.z - _mission_site_position.z).length()
	return horizontal_distance <= 3.0 and absf(_player_position.y - _mission_site_position.y) <= 3.2


func _relative_direction_to(target: Vector3) -> String:
	var offset := target - _player_position
	var forward := Vector3(sin(_angle), 0.0, -cos(_angle))
	var right := forward.cross(Vector3.UP).normalized()
	var forward_amount := offset.dot(forward)
	var right_amount := offset.dot(right)
	if absf(forward_amount) > absf(right_amount) * 1.25:
		return "ahead" if forward_amount >= 0.0 else "behind you"
	if absf(right_amount) > absf(forward_amount) * 1.25:
		return "right" if right_amount >= 0.0 else "left"
	if forward_amount >= 0.0:
		return "ahead and to your right" if right_amount >= 0.0 else "ahead and to your left"
	return "behind you and to your right" if right_amount >= 0.0 else "behind you and to your left"


func get_mission_site_guidance() -> String:
	if is_at_mission_site():
		return "You have reached the mission site. The next mission action is ready."
	var offset := _mission_site_position - _player_position
	var direction := _relative_direction_to(_mission_site_position)
	var distance := int(round(Vector2(offset.x, offset.z).length()))
	if _endless_roaming:
		return "The next mission beacon is about %d metres %s. You may explore freely, turn around at any time, and return to this beacon whenever you are ready." % [distance, direction]
	if _trail_points.size() > 1 and not bool(_cfg.get("river", false)):
		var current_point := _nearest_trail_point(_player_position)
		var target_point := _nearest_trail_point(_mission_site_position)
		if float(current_point.get("distance", 0.0)) > 4.8:
			var nearest_trail_position: Vector3 = current_point.get("point", _player_position)
			return "You have stepped away from the marked trail. Turn %s toward the nearest trail, then follow the gold beacon. You can always move backward to retrace your route." % _relative_direction_to(nearest_trail_position)
		if int(target_point.get("index", 0)) < int(current_point.get("index", 0)):
			return "The mission marker is behind you. Turn around and follow the marked trail back. Keep the gold beacon in front of you."
		return "Follow the marked forest trail %s toward the glowing gold mission marker, about %d metres away. You can move backward at any time to retrace your steps." % [direction, distance]
	if bool(_cfg.get("river", false)):
		return "Stay on firm ground and follow the riverbank %s toward the gold marker, about %d metres away. Do not enter the water unless the marked crossing is active. You can turn back along the same bank." % [direction, distance]
	return "Move %s toward the glowing gold mission marker, about %d metres away. If you overshoot, turn around and walk back; mission choices open automatically when you reach it." % [direction, distance]





func _nearest_trail_point(position: Vector3) -> Dictionary:
	var best_distance := INF
	var best_point := _trail_points[0] if not _trail_points.is_empty() else Vector3.ZERO
	var best_tangent := Vector3(0.0, 0.0, -1.0)
	var best_index := 0
	for i in range(_trail_points.size() - 1):
		var a := _trail_points[i]
		var b := _trail_points[i + 1]
		var segment := Vector2(b.x - a.x, b.z - a.z)
		var length_squared := segment.length_squared()
		if length_squared < 0.001:
			continue
		var relative := Vector2(position.x - a.x, position.z - a.z)
		var amount := clampf(relative.dot(segment) / length_squared, 0.0, 1.0)
		var candidate := a.lerp(b, amount)
		var distance := Vector2(position.x - candidate.x, position.z - candidate.z).length()
		if distance < best_distance:
			best_distance = distance
			best_point = candidate
			best_tangent = Vector3(segment.x, 0.0, segment.y).normalized()
			best_index = i
	return {"point": best_point, "tangent": best_tangent, "distance": best_distance, "index": best_index}


func _move_on_trail(direction: Vector2, distance: float) -> String:
	var nearest := _nearest_trail_point(_player_position)
	var tangent: Vector3 = nearest["tangent"]
	var right := tangent.cross(Vector3.UP).normalized()
	var proposed := _player_position + right * direction.x * distance + tangent * -direction.y * distance
	var mission_text := (String(_scene_info.get("header", "")) + " " + String(_scene_info.get("objective", "")) + " " + String(_scene_info.get("text", ""))).to_lower()
	var requires_special_crossing := mission_text.contains("broken bridge teleport rescue") or mission_text.contains("high canopy flight rescue")
	var current_site_distance := Vector2(_mission_site_position.x - _player_position.x, _mission_site_position.z - _player_position.z).length()
	var next_site_distance := Vector2(_mission_site_position.x - proposed.x, _mission_site_position.z - proposed.z).length()
	if requires_special_crossing and not _special_crossing_open and current_site_distance <= 13.0 and next_site_distance < current_site_distance:
		var required_action := "TELEPORT" if mission_text.contains("broken bridge teleport rescue") else "FLY OVER"
		return "The direct route is closed at the marked crossing. Use the " + required_action + " button to reach the safe landing point. You can still turn around and walk back along the trail."
	var next_nearest := _nearest_trail_point(proposed)
	# Keep the marked route easy to follow without making it a narrow invisible
	# corridor. Players may step aside to explore nearby clear ground and rejoin.
	var off_trail_distance := float(next_nearest["distance"])
	var trail_limit := maxf(_trail_width * 0.5 + 0.65, 4.8)
	if _player_position.y > 1.0:
		trail_limit = 1.8
	var area_limit := 150.0 if current == "city" else 24.0
	var rear_limit := 150.0 if current == "city" else 30.0
	var front_limit := 150.0 if current == "city" else 24.0
	if proposed.x < -area_limit or proposed.x > area_limit or proposed.z < -rear_limit or proposed.z > front_limit:
		return "The open area ends here. Turn back toward the trail or choose another direction."
	if off_trail_distance > trail_limit:
		if _player_position.y > 1.0:
			return _fall_from_mountain_edge(proposed)
		# Ground-level exploration is free; leaving the trail is not an invisible wall.
		proposed.y = 0.0
	else:
		proposed.y = float(next_nearest["point"].y)
	var trail_slip_report := _try_start_surface_slide(_player_position, proposed)
	if not trail_slip_report.is_empty():
		return trail_slip_report
	_player_position = proposed
	last_move_succeeded = true
	_sync_avatar()
	_check_world_impact()
	_update_water_state()
	return describe_priority_surroundings()


func is_guardian_flight_active() -> bool:
	return _flight_active


func move_with_joystick(direction: Vector2, delta: float, pace: float = 1.0) -> String:
	# Continuous, frame-scaled movement: holding and steering the joystick feels
	# like walking rather than taking a new fixed step every few tenths of a second.
	last_move_succeeded = false
	if _flight_active:
		_flight_control_axis = direction
		last_move_succeeded = true
		return "Steering Guardian Flight." if direction.length() >= 0.08 else "You released the flight controls. Gravity is pulling you down."
	if direction.length() < 0.08:
		return "Stopped."
	if _climb_in_progress or _fall_in_progress:
		return "Movement is settling."
	var speed := 2.5 if pace < 0.95 else (3.4 if pace < 1.1 else 5.2)
	var vehicle_multiplier := 1.0
	if is_free_vehicle_mode_active():
		vehicle_multiplier = 5.0 if _free_vehicle_mode == "aircraft" else (4.2 if _free_vehicle_mode == "car" else 3.5)
	elif is_instance_valid(_boarded_vehicle):
		vehicle_multiplier = _boarded_vehicle_speed_multiplier()
	var step_distance := clampf(delta, 0.0, 0.06) * speed * vehicle_multiplier
	var previous_position := _player_position
	var report := move_player(direction.normalized(), step_distance)
	if last_move_succeeded and _region_route_active and _region_route_is_return and Vector2(_player_position.x - SAFE_LOBBY_CENTER.x, _player_position.z - SAFE_LOBBY_CENTER.z).length() <= 12.0:
		_region_route_active = false
		_region_route_is_return = false
	if last_move_succeeded and current == "city" and not _inside_building:
		_ensure_city_district()
	if last_move_succeeded and is_free_vehicle_mode_active():
		_free_vehicle_distance += step_distance
		_update_free_vehicle_route(previous_position)
		if is_instance_valid(_free_vehicle_root):
			_free_vehicle_root.position = _player_position
			_free_vehicle_root.rotation.y = atan2(direction.x, direction.y)
	elif last_move_succeeded and is_instance_valid(_boarded_vehicle):
		_boarded_vehicle.position = _player_position
		_boarded_vehicle.rotation.y = atan2(direction.x, direction.y)
	_update_water_state()
	_check_world_impact()
	return report


func is_player_in_water() -> bool:
	if _inside_building or _flight_active or _player_position.y > 0.8 or not bool(_cfg.get("river", false)):
		return false
	var river_z := 14.0 if bool(_cfg.get("fall", false)) else (14.0 if current == "waterfall" else 0.0)
	var half_width := 7.0 if current == "lakeside" else (6.0 if current == "deep_river" else (4.5 if current == "swamp" else 2.25))
	return absf(_player_position.x) <= half_width and absf(_player_position.z - river_z) <= (7.0 if current == "lakeside" else (22.0 if current == "swamp" else 24.0))


func _update_water_state() -> void:
	var in_water := is_player_in_water()
	if in_water != _was_in_water:
		_was_in_water = in_water
		_water_exposure_time = 0.0
		_water_damage_timer = 0.0
		water_state_changed.emit(in_water)
		if in_water:
			impact_sound_requested.emit("splash")
		else:
			impact_sound_requested.emit("soft_landing")


func _apply_water_current(delta: float) -> void:
	if not is_player_in_water() or delta <= 0.0:
		_water_exposure_time = 0.0
		_water_damage_timer = 0.0
		return
	# Water remains traversable, but a moving river gently carries the player
	# downstream. The player can still steer toward either bank to leave it.
	var current_speed := 0.42
	if current == "deep_river":
		current_speed = 0.72
	elif current == "waterfall":
		current_speed = 0.58
	_player_position.z += delta * current_speed
	_sync_avatar()
	_record_travel_position()
	_water_exposure_time += delta
	if _water_exposure_time >= 18.0:
		_water_damage_timer += delta
		if _water_damage_timer >= 5.0:
			_water_damage_timer = 0.0
			_survival_health = maxi(0, _survival_health - 3)
			survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
			combat_event.emit("The current is tiring you. Swim toward the nearest bank and leave the water.", "combat_hit")


func _fall_from_mountain_edge(destination: Vector3) -> String:
	if _fall_in_progress:
		return "You are already falling."
	_fall_in_progress = true
	_climb_in_progress = true
	var landing := destination
	landing.y = 0.0
	_survival_health = maxi(0, _survival_health - 18)
	survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
	impact_sound_requested.emit("combat_enemy_down")
	_player_position = landing
	_avatar_moving_timer = 0.7
	if is_instance_valid(_avatar_rig):
		if _avatar_move_tween != null and _avatar_move_tween.is_valid():
			_avatar_move_tween.kill()
		_avatar_move_tween = create_tween()
		_avatar_move_tween.tween_property(_avatar_rig, "position", landing, 0.62).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_avatar_move_tween.tween_callback(func():
			_fall_in_progress = false
			_climb_in_progress = false
			_sync_avatar()
		)
	else:
		_fall_in_progress = false
		_climb_in_progress = false
	return "You stepped off the mountain edge and fell to the lower ground. The impact cost 18 health points. Health remaining: %d." % _survival_health


func _check_world_impact() -> void:
	if _inside_building or _impact_cooldown > 0.0 or _fall_in_progress or _climb_in_progress:
		return
	var collided := false
	var impact_label := "tree"
	for tree_position in _tree_positions:
		if Vector2(_player_position.x - tree_position.x, _player_position.z - tree_position.z).length() <= 0.9:
			collided = true
			break
	if not collided:
		for obstacle in _building_collision_obstacles:
			var obstacle_position: Vector3 = obstacle.get("position", Vector3.ZERO)
			var obstacle_radius := float(obstacle.get("radius", 2.0))
			var entrance_position: Vector3 = obstacle.get("entrance", Vector3(99999.0, 0.0, 99999.0))
			if _player_position.distance_to(entrance_position) <= 8.0:
				continue
			if Vector2(_player_position.x - obstacle_position.x, _player_position.z - obstacle_position.z).length() <= obstacle_radius:
				collided = true
				impact_label = "building"
				break
	if not collided and not is_instance_valid(_boarded_vehicle) and not is_free_vehicle_mode_active():
		for entry in _vehicle_roots:
			var vehicle := entry.get("node") as Node3D
			if is_instance_valid(vehicle) and Vector2(_player_position.x - vehicle.position.x, _player_position.z - vehicle.position.z).length() <= 2.2:
				collided = true
				impact_label = String(entry.get("name", "parked vehicle"))
				break
	if not collided:
		for entry in _animal_roots:
			var animal := entry.get("node") as Node3D
			if is_instance_valid(animal) and Vector2(_player_position.x - animal.position.x, _player_position.z - animal.position.z).length() <= 1.25:
				collided = true
				impact_label = "wild animal"
				break
	if not collided and ProceduralSurvivalWorld.is_over_unprotected_well(_player_position, _well_positions):
		collided = true
		impact_label = "unprotected well"
		var escape_direction := Vector3(_player_position.x, 0.0, _player_position.z).normalized()
		if escape_direction.length_squared() < 0.01:
			escape_direction = Vector3(1.0, 0.0, 0.0)
		_player_position += escape_direction * 2.2
		_survival_health = maxi(0, _survival_health - 30)
		survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
		impact_sound_requested.emit("well_fall")
		combat_event.emit("You fell into an unprotected well. You have climbed back to the edge, but the fall caused serious injury.", "well_fall")
		_sync_avatar()
		_record_travel_position()
		_impact_cooldown = 2.0
		return
	if not collided:
		return
	_impact_cooldown = 1.1
	if is_instance_valid(_boarded_vehicle):
		for index in range(_vehicle_roots.size()):
			var vehicle_entry: Dictionary = _vehicle_roots[index]
			if vehicle_entry.get("node") != _boarded_vehicle:
				continue
			var condition := maxi(0, int(vehicle_entry.get("condition", VEHICLE_MAX_CONDITION)) - 20)
			vehicle_entry["condition"] = condition
			_vehicle_roots[index] = vehicle_entry
			combat_event.emit("The " + String(vehicle_entry.get("name", "vehicle")) + " was damaged in the collision. Vehicle condition: " + str(condition) + " percent. Visit the Vehicle Workshop for repairs.", "combat_hit")
			return
	_survival_health = maxi(0, _survival_health - 4)
	survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
	# The combat event plays the existing recorded impact sound exactly once.
	combat_event.emit("You collided with a " + impact_label + ". The impact cost 4 health points. Keep steering to move around it.", "combat_hit")


func _build_bamboo_grove(rng: RandomNumberGenerator) -> void:
	for i in range(34):
		var x := rng.randf_range(-25.0, 25.0)
		var z := rng.randf_range(-24.0, 25.0)
		var height := rng.randf_range(5.0, 9.0)
		var stalk := CylinderMesh.new()
		stalk.top_radius = 0.07
		stalk.bottom_radius = 0.13
		stalk.height = height
		_mi(stalk, Color(0.18, 0.48, 0.2), Vector3(x, height * 0.5, z))
		for level in range(1, 4):
			var node_ring := TorusMesh.new()
			node_ring.inner_radius = 0.105
			node_ring.outer_radius = 0.14
			_mi(node_ring, Color(0.65, 0.72, 0.3), Vector3(x, height * float(level) * 0.25, z))
		for side in [-1.0, 1.0]:
			var leaf := SphereMesh.new()
			leaf.radius = 0.55
			leaf.height = 0.16
			var leaf_node := _mi(leaf, Color(0.12, 0.42, 0.16), Vector3(x + side * 0.38, height * 0.72, z))
			leaf_node.rotation_degrees.z = side * -24.0
			_sway_nodes.append(leaf_node)


func _is_forest_pond_area(position_value: Vector3, setting_name: String) -> bool:
	if setting_name not in ["jungle", "bamboo_grove", "autumn_forest", "meadow", "forest_night", "lakeside", "swamp"]:
		return false
	if Vector2(position_value.x + 15.0, position_value.z + 8.0).length() < 4.6:
		return true
	if setting_name in ["jungle", "lakeside"] and Vector2(position_value.x - 17.0, position_value.z - 8.0).length() < 4.6:
		return true
	return false


func _build_ground_details(rng: RandomNumberGenerator, setting_name: String) -> void:
	# Dense grass is drawn through one MultiMesh instead of hundreds of nodes.
	# This adds natural ground detail while keeping draw calls and scene size low.
	var grass_blade := QuadMesh.new()
	grass_blade.size = Vector2(0.16, 0.62)
	var grass_material := StandardMaterial3D.new()
	grass_material.albedo_color = Color(0.19, 0.39, 0.12)
	grass_material.roughness = 1.0
	grass_material.vertex_color_use_as_albedo = true
	grass_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	grass_blade.material = grass_material
	var grass_multimesh := MultiMesh.new()
	grass_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	grass_multimesh.use_colors = true
	grass_multimesh.mesh = grass_blade
	var grass_positions: Array[Vector3] = []
	var grass_colors: Array[Color] = []
	var grass_amount := 520 if setting_name in ["jungle", "meadow", "bamboo_grove"] else 340
	for blade_index in range(grass_amount):
		var grass_x := rng.randf_range(-29.0, 29.0)
		var grass_z := rng.randf_range(-28.0, 29.0)
		var grass_position := Vector3(grass_x, 0.0, grass_z)
		if bool(_cfg.get("river", false)) and absf(grass_x) < 5.2:
			continue
		if _is_forest_pond_area(grass_position, setting_name):
			continue
		grass_positions.append(Vector3(grass_x, rng.randf_range(0.18, 0.34), grass_z))
		var green_shift := rng.randf_range(-0.07, 0.09)
		grass_colors.append(Color(
			clampf(0.17 + green_shift * 0.35, 0.08, 0.3),
			clampf(0.34 + green_shift, 0.2, 0.52),
			clampf(0.1 + green_shift * 0.2, 0.05, 0.2)
		))
	grass_multimesh.instance_count = grass_positions.size()
	for blade_index in range(grass_positions.size()):
		var blade_scale := rng.randf_range(0.72, 1.42)
		var blade_basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(1.0, blade_scale, 1.0))
		grass_multimesh.set_instance_transform(blade_index, Transform3D(blade_basis, grass_positions[blade_index]))
		grass_multimesh.set_instance_color(blade_index, grass_colors[blade_index])
	var grass_instance := MultiMeshInstance3D.new()
	grass_instance.name = "ProceduralRealisticGrass"
	grass_instance.multimesh = grass_multimesh
	grass_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stage.add_child(grass_instance)

	for i in range(24):
		var p := Vector3(rng.randf_range(-28.0, 28.0), 0.0, rng.randf_range(-25.0, 28.0))
		if bool(_cfg.get("river", false)) and absf(p.x) < 4.0:
			continue
		if _is_forest_pond_area(p, setting_name):
			continue
		var rock := SphereMesh.new()
		var size := rng.randf_range(0.25, 0.8)
		rock.radius = size
		rock.height = size * 0.7
		_mi(rock, Color(0.28, 0.31, 0.29), p + Vector3(0.0, size * 0.25, 0.0))
	for i in range(28):
		var p := Vector3(rng.randf_range(-27.0, 27.0), 0.0, rng.randf_range(-25.0, 28.0))
		if bool(_cfg.get("river", false)) and absf(p.x) < 4.5:
			continue
		if _is_forest_pond_area(p, setting_name):
			continue
		var bush := SphereMesh.new()
		var radius := rng.randf_range(0.45, 0.95)
		bush.radius = radius
		bush.height = radius * 1.5
		var green := rng.randf_range(0.28, 0.52)
		var bush_node := _mi(bush, Color(0.06, green, 0.13), p + Vector3(0.0, radius * 0.5, 0.0))
		_sway_nodes.append(bush_node)
	ProceduralFloraLibrary.build(_stage, rng, setting_name, bool(_cfg.get("river", false)), Callable(self, "_is_forest_pond_area"))
	ProceduralThornLibrary.build(_stage, rng, setting_name, bool(_cfg.get("river", false)), Callable(self, "_is_forest_pond_area"))

	if setting_name == "forest_night":
		for i in range(18):
			var glow := SphereMesh.new()
			glow.radius = 0.09
			glow.height = 0.09
			var firefly := _mi(glow, Color(0.65, 0.95, 0.42), Vector3(rng.randf_range(-18.0, 18.0), rng.randf_range(0.8, 3.5), rng.randf_range(-18.0, 18.0)))
			var glow_material := firefly.material_override as StandardMaterial3D
			glow_material.emission_enabled = true
			glow_material.emission = Color(0.55, 0.9, 0.28)


func _build_wildlife_habitat(rng: RandomNumberGenerator, setting_name: String) -> void:
	# Natural details make the landscape feel inhabited without adding danger.
	for i in range(18):
		var p := Vector3(rng.randf_range(-26.0, 26.0), 0.0, rng.randf_range(-24.0, 25.0))
		if bool(_cfg.get("river", false)) and absf(p.x) < 5.0:
			continue
		var log_mesh := CapsuleMesh.new()
		log_mesh.radius = rng.randf_range(0.12, 0.22)
		log_mesh.height = rng.randf_range(1.2, 2.8)
		var log_node := _mi(log_mesh, Color(0.28, 0.18, 0.1), p + Vector3(0.0, 0.16, 0.0))
		log_node.rotation_degrees.z = 90.0
	for i in range(24):
		var p := Vector3(rng.randf_range(-25.0, 25.0), 0.0, rng.randf_range(-23.0, 24.0))
		var tuft := SphereMesh.new()
		tuft.radius = rng.randf_range(0.22, 0.48)
		tuft.height = rng.randf_range(0.35, 0.7)
		var grass := _mi(tuft, Color(0.12, rng.randf_range(0.3, 0.48), 0.12), p + Vector3(0.0, 0.18, 0.0))
		grass.scale = Vector3(1.5, 0.7, 0.7)
	if setting_name in ["river", "lakeside", "crystal_lake", "waterfall", "swamp"]:
		for i in range(12):
			var reed := CylinderMesh.new()
			reed.top_radius = 0.025
			reed.bottom_radius = 0.045
			reed.height = rng.randf_range(0.8, 1.5)
			var reed_node := _mi(reed, Color(0.28, 0.42, 0.16), Vector3(rng.randf_range(-7.0, 7.0), 0.65, rng.randf_range(-13.0, 13.0)))
			reed_node.rotation_degrees.z = rng.randf_range(-12.0, 12.0)
	if setting_name in ["forest_night", "jungle", "bamboo_grove", "autumn_forest"]:
		for i in range(10):
			var nest := SphereMesh.new()
			nest.radius = 0.22
			nest.height = 0.12
			_mi(nest, Color(0.3, 0.2, 0.12), Vector3(rng.randf_range(-22.0, 22.0), rng.randf_range(3.0, 6.0), rng.randf_range(-22.0, 22.0)))

	# Woodland ponds are independent water features, not replacements for rivers.
	# Their shore details are decorative and do not alter the walkable ground.
	if setting_name in ["jungle", "bamboo_grove", "autumn_forest", "meadow", "forest_night", "lakeside"]:
		var pond_count := 2 if setting_name in ["jungle", "lakeside"] else 1
		for pond_index in range(pond_count):
			var pond_center := Vector3(
				-15.0 if pond_index == 0 else 17.0,
				0.035,
				-8.0 if pond_index == 0 else 8.0
			)
			if pond_center.distance_to(_player_position) < 10.0:
				pond_center.z += 16.0
			if bool(_cfg.get("river", false)) and absf(pond_center.x) < 10.0:
				pond_center.x = 15.0 if pond_center.x >= 0.0 else -15.0
			var pond_radius := rng.randf_range(2.4, 3.8)
			var pond_mesh := CylinderMesh.new()
			pond_mesh.top_radius = pond_radius
			pond_mesh.bottom_radius = pond_radius * 0.94
			pond_mesh.height = 0.08
			var pond_water := _mi(pond_mesh, Color.WHITE, pond_center)
			pond_water.name = "Forest_Pond_Water"
			pond_water.scale = Vector3(1.35, 1.0, 0.82)
			pond_water.material_override = _water_mat(Color(0.08, 0.34, 0.39))
			var shore_ring := TorusMesh.new()
			shore_ring.inner_radius = pond_radius * 0.88
			shore_ring.outer_radius = pond_radius * 1.12
			var shore_node := _mi(shore_ring, Color(0.43, 0.36, 0.23), pond_center + Vector3(0.0, -0.015, 0.0))
			shore_node.scale = Vector3(1.35, 1.0, 0.82)
			for rock_index in range(10):
				var rock_angle := float(rock_index) * TAU / 10.0 + rng.randf_range(-0.18, 0.18)
				var shore_rock := SphereMesh.new()
				var rock_size := rng.randf_range(0.18, 0.42)
				shore_rock.radius = rock_size
				shore_rock.height = rock_size * 0.7
				var rock_node := _mi(shore_rock, Color(0.34, 0.34, 0.29), pond_center + Vector3(cos(rock_angle) * pond_radius * 1.25, 0.13, sin(rock_angle) * pond_radius * 1.25))
				rock_node.scale = Vector3(1.3, 0.75, 1.0)
			for reed_index in range(5):
				var reed := CylinderMesh.new()
				reed.top_radius = 0.018
				reed.bottom_radius = 0.04
				reed.height = rng.randf_range(0.65, 1.15)
				var reed_angle := rng.randf_range(0.0, TAU)
				var reed_node := _mi(reed, Color(0.24, 0.42, 0.14), pond_center + Vector3(cos(reed_angle) * pond_radius * 0.92, reed.height * 0.5, sin(reed_angle) * pond_radius * 0.92))
				reed_node.rotation_degrees.z = rng.randf_range(-12.0, 12.0)
			for pad_index in range(3):
				var lily_pad := CylinderMesh.new()
				lily_pad.top_radius = rng.randf_range(0.22, 0.34)
				lily_pad.bottom_radius = lily_pad.top_radius
				lily_pad.height = 0.035
				var pad_angle := rng.randf_range(0.0, TAU)
				var pad := _mi(lily_pad, Color(0.16, 0.42, 0.2), pond_center + Vector3(cos(pad_angle) * pond_radius * 0.45, 0.09, sin(pad_angle) * pond_radius * 0.45))
				pad.rotation_degrees.y = rng.randf_range(0.0, 360.0)

	# Small forest-floor life: mushrooms, fern-like leaves and fallen twigs.
	for mushroom_index in range(12):
		var mushroom_position := Vector3(rng.randf_range(-24.0, 24.0), 0.0, rng.randf_range(-22.0, 24.0))
		if mushroom_position.distance_to(_player_position) < 3.0:
			continue
		var stem := CylinderMesh.new()
		stem.top_radius = 0.045
		stem.bottom_radius = 0.065
		stem.height = 0.22
		_mi(stem, Color(0.78, 0.72, 0.58), mushroom_position + Vector3(0.0, 0.11, 0.0))
		var cap := SphereMesh.new()
		cap.radius = 0.16
		cap.height = 0.11
		_mi(cap, Color(0.62, 0.28, 0.16) if mushroom_index % 2 == 0 else Color(0.72, 0.58, 0.32), mushroom_position + Vector3(0.0, 0.25, 0.0))
	for fern_index in range(12):
		var fern_position := Vector3(rng.randf_range(-25.0, 25.0), 0.0, rng.randf_range(-23.0, 25.0))
		if fern_position.distance_to(_player_position) < 4.0:
			continue
		for leaf_index in range(4):
			var fern_leaf := SphereMesh.new()
			fern_leaf.radius = 0.32
			fern_leaf.height = 0.08
			var leaf_angle := float(leaf_index) * TAU / 4.0
			var leaf_node := _mi(fern_leaf, Color(0.1, 0.34 + rng.randf_range(0.0, 0.16), 0.12), fern_position + Vector3(cos(leaf_angle) * 0.28, 0.18, sin(leaf_angle) * 0.28))
			leaf_node.rotation_degrees.y = rad_to_deg(leaf_angle)

func _build_aira_companion() -> void:
	var companion_id := String(GameManager.settings.get("animal_companion", ""))
	if companion_id.is_empty() or companion_id == "kavyanshu_german_shepherd" or _stage == null:
		_aira_root = null
		return
	if is_instance_valid(_aira_root):
		_aira_root.queue_free()
	_aira_root = load("res://scripts/AnimalCompanion.gd").new() as Node3D
	if companion_id == "aira":
		_aira_root.call("build_aira")
	else:
		_aira_root.call("build_companion", companion_id)
	_aira_root.name = "Arrow_Companion"
	_aira_root.scale = Vector3(0.58, 0.58, 0.58) if companion_id != "pony" else Vector3(0.48, 0.48, 0.48)
	_aira_root.position = _player_position + Vector3(-2.1, 0.0, 1.25)
	_stage.add_child(_aira_root)


func _build_daisy_companion() -> void:
	# Daisy is Kavyanshu's German Shepherd and stays with the main team.
	# She is never assigned as Kuldeep's personal animal companion.
	var first_daisy_child := _stage.get_child_count()
	var body := CapsuleMesh.new()
	body.radius = 0.34
	body.height = 1.05
	var body_node := _mi(body, Color(0.72, 0.48, 0.27), _player_position + Vector3(-2.4, 0.48, 1.0))
	_daisy_body = body_node
	var saddle := SphereMesh.new()
	saddle.radius = 0.34
	saddle.height = 0.3
	var saddle_node := _mi(saddle, Color(0.08, 0.09, 0.09), _player_position + Vector3(-2.4, 0.69, 1.0))
	saddle_node.scale = Vector3(1.5, 0.75, 1.15)
	_daisy_legs.clear()
	body_node.rotation_degrees.z = 90.0
	body_node.name = "Daisy_Body"
	var head := SphereMesh.new()
	head.radius = 0.31
	head.height = 0.58
	var head_node := _mi(head, Color(0.88, 0.76, 0.58), _player_position + Vector3(-2.95, 0.82, 1.0))
	_daisy_head = head_node
	head_node.name = "Daisy_Head"
	var muzzle := SphereMesh.new()
	muzzle.radius = 0.15
	muzzle.height = 0.2
	var muzzle_node := _mi(muzzle, Color(0.94, 0.87, 0.75), _player_position + Vector3(-3.12, 0.72, 1.23))
	_daisy_muzzle = muzzle_node
	muzzle_node.scale = Vector3(1.0, 0.75, 1.15)
	for side in [-1.0, 1.0]:
		var ear := SphereMesh.new()
		ear.radius = 0.13
		ear.height = 0.34
		var ear_node := _mi(ear, Color(0.48, 0.3, 0.2), _player_position + Vector3(-2.95 + side * 0.22, 1.02, 0.92))
		ear_node.rotation_degrees.z = side * -24.0
		var eye := SphereMesh.new()
		eye.radius = 0.035
		eye.height = 0.045
		_mi(eye, Color(0.035, 0.025, 0.02), _player_position + Vector3(-3.12 + side * 0.12, 0.88, 1.25))
		var leg := CapsuleMesh.new()
		leg.radius = 0.075
		leg.height = 0.42
		var front_leg := _mi(leg, Color(0.72, 0.54, 0.36), _player_position + Vector3(-2.62 + side * 0.2, 0.2, 0.78))
		var rear_leg := _mi(leg, Color(0.72, 0.54, 0.36), _player_position + Vector3(-2.2 + side * 0.16, 0.2, 1.18))
		_daisy_legs.append(front_leg)
		_daisy_legs.append(rear_leg)
	var tail := CapsuleMesh.new()
	tail.radius = 0.065
	tail.height = 0.42
	var tail_node := _mi(tail, Color(0.72, 0.54, 0.36), _player_position + Vector3(-1.92, 0.72, 0.88))
	_daisy_tail = tail_node
	tail_node.rotation_degrees.z = -55.0
	var collar := TorusMesh.new()
	collar.inner_radius = 0.25
	collar.outer_radius = 0.29
	var collar_node := _mi(collar, Color(0.08, 0.68, 0.78), _player_position + Vector3(-2.93, 0.67, 1.0))
	collar_node.rotation_degrees.x = 90.0
	collar_node.name = "Daisy_Reflective_Rescue_Collar"
	var harness := BoxMesh.new()
	harness.size = Vector3(0.22, 0.28, 0.48)
	var harness_node := _mi(harness, Color(0.08, 0.32, 0.28), _player_position + Vector3(-2.4, 0.72, 1.0))
	harness_node.name = "Daisy_Rescue_Harness"
	var rescue_pouch := BoxMesh.new()
	rescue_pouch.size = Vector3(0.3, 0.22, 0.16)
	var pouch_node := _mi(rescue_pouch, Color(0.82, 0.68, 0.32), _player_position + Vector3(-2.42, 0.68, 0.62))
	pouch_node.name = "Daisy_Field_Pouch"
	var beacon := SphereMesh.new()
	beacon.radius = 0.1
	beacon.height = 0.14
	var beacon_node := _mi(beacon, Color(0.18, 0.86, 0.92), _player_position + Vector3(-2.75, 0.88, 0.8))
	beacon_node.name = "Daisy_Audible_Rescue_Beacon"
	var beacon_material := beacon_node.material_override as StandardMaterial3D
	beacon_material.emission_enabled = true
	beacon_material.emission = Color(0.08, 0.5, 0.62)
	# Keep every dog part together so the whole character follows the player.
	var dog_parts: Array[Node] = []
	for child_index in range(first_daisy_child, _stage.get_child_count()):
		dog_parts.append(_stage.get_child(child_index))
	_daisy_root = Node3D.new()
	_daisy_root.name = "Kavyanshu_German_Shepherd"
	_daisy_root.position = _player_position
	_stage.add_child(_daisy_root)
	for dog_part in dog_parts:
		_stage.remove_child(dog_part)
		_daisy_root.add_child(dog_part)
		dog_part.position -= _player_position


func _make_rain() -> void:
	var p := CPUParticles3D.new()
	p.amount = 400
	p.lifetime = 1.1
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(14.0, 0.2, 14.0)
	p.direction = Vector3(0.0, -1.0, 0.0)
	p.spread = 3.0
	p.initial_velocity_min = 14.0
	p.initial_velocity_max = 16.0
	p.gravity = Vector3.ZERO
	var bm := BoxMesh.new()
	bm.size = Vector3(0.025, 0.55, 0.025)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.7, 0.85, 1.0, 0.6)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.material = mat
	p.mesh = bm
	p.position = Vector3(0.0, 14.0, 0.0)
	p.emitting = false
	_rain_particles = p
	_stage.add_child(p)


func _make_cold_breath() -> void:
	if _stage == null:
		return
	_cold_breath = CPUParticles3D.new()
	_cold_breath.name = "ColdNightBreath"
	_cold_breath.amount = 14
	_cold_breath.lifetime = 1.15
	_cold_breath.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_cold_breath.emission_sphere_radius = 0.07
	_cold_breath.direction = Vector3(0.0, 0.15, 1.0)
	_cold_breath.spread = 24.0
	_cold_breath.initial_velocity_min = 0.18
	_cold_breath.initial_velocity_max = 0.42
	_cold_breath.gravity = Vector3(0.0, 0.04, 0.0)
	var puff := SphereMesh.new()
	puff.radius = 0.055
	puff.height = 0.07
	var mist_material := StandardMaterial3D.new()
	mist_material.albedo_color = Color(0.78, 0.88, 0.98, 0.24)
	mist_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mist_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puff.material = mist_material
	_cold_breath.mesh = puff
	_cold_breath.emitting = false
	_stage.add_child(_cold_breath)


func _process(delta: float) -> void:
	if _cam == null or not is_inside_tree() or not active:
		return
	_world_time += delta
	_process_survival_needs(delta)
	_process_surface_slide(delta)
	_process_guardian_flight(delta)
	_apply_water_current(delta)
	_process_endless_chunk_queue()
	if is_free_vehicle_mode_active():
		_free_vehicle_elapsed += delta
		_free_vehicle_audio_cooldown = maxf(0.0, _free_vehicle_audio_cooldown - delta)
		if _free_vehicle_mode == "aircraft":
			for propeller in _free_vehicle_propellers:
				if is_instance_valid(propeller):
					propeller.rotate_object_local(Vector3.RIGHT, delta * 28.0)
	if is_instance_valid(_mission_site_marker):
		_mission_site_marker.rotation.y += delta * 0.42
		_mission_site_marker.position.y = _mission_site_position.y + 0.22 + sin(_world_time * 2.0) * 0.045
	if is_instance_valid(_mission_site_beacon):
		_mission_site_beacon.scale.y = 0.88 + absf(sin(_world_time * 1.8)) * 0.22
	if is_instance_valid(_mission_site_light):
		_mission_site_light.light_energy = 1.0 + absf(sin(_world_time * 2.0)) * 0.9
	_avatar_moving_timer = maxf(0.0, _avatar_moving_timer - delta)
	_weapon_cooldown = maxf(0.0, _weapon_cooldown - delta)
	_guardian_power_cooldown = maxf(0.0, _guardian_power_cooldown - delta)
	_guardian_shield_timer = maxf(0.0, _guardian_shield_timer - delta)
	_guardian_auto_rescue_cooldown = maxf(0.0, _guardian_auto_rescue_cooldown - delta)
	_guardian_auto_intercept_cooldown = maxf(0.0, _guardian_auto_intercept_cooldown - delta)
	_wildlife_attack_cooldown = maxf(0.0, _wildlife_attack_cooldown - delta)
	_nagini_rescue_cooldown = maxf(0.0, _nagini_rescue_cooldown - delta)
	_impact_cooldown = maxf(0.0, _impact_cooldown - delta)
	_bandit_attack_cooldown = maxf(0.0, _bandit_attack_cooldown - delta)
	_combat_cooldown = maxf(0.0, _combat_cooldown - delta)
	_fish_animation_time += delta
	_update_bandits(delta)
	_update_fish_school(delta)
	_daisy_animation_time += delta
	if is_instance_valid(_aira_root):
		_aira_root.position = _player_position + Vector3(-2.1, 0.0, 1.25)
		_aira_root.call("animate", delta, not reduce_motion)
	if is_instance_valid(_daisy_root):
		var dog_walk := _avatar_moving_timer > 0.0 and not reduce_motion
		var dog_phase := _daisy_animation_time * (8.0 if dog_walk else 2.4)
		var dog_bob := absf(sin(dog_phase)) * (0.055 if dog_walk else 0.018)
		_daisy_root.position = _player_position
		_daisy_body.position = Vector3(-2.4, 0.48 + dog_bob, 1.0)
		_daisy_head.position = Vector3(-2.95, 0.82 + dog_bob * 1.25, 1.0)
		_daisy_muzzle.position = Vector3(-3.12, 0.72 + dog_bob * 1.25, 1.23)
		_daisy_tail.position = Vector3(-1.92, 0.72 + dog_bob, 0.88)
		_daisy_tail.rotation.z = deg_to_rad(-55.0 + sin(_daisy_animation_time * 5.2) * 18.0)
		var leg_offsets := [Vector3(-2.82, 0.2, 0.78), Vector3(-2.36, 0.2, 1.18), Vector3(-2.42, 0.2, 0.78), Vector3(-2.04, 0.2, 1.18)]
		for leg_index in range(_daisy_legs.size()):
			var leg_node := _daisy_legs[leg_index]
			if is_instance_valid(leg_node):
				leg_node.position = leg_offsets[leg_index]
				leg_node.rotation.x = sin(dog_phase + float(leg_index % 2) * PI) * (0.48 if dog_walk else 0.035)
	if active:
		_update_episode_environment(delta)
		_update_wildlife_threat(delta)
		_update_vehicle_activity(delta)
		_update_daisy_alerts()
		_update_wildlife_calls(delta)
	if is_instance_valid(_avatar_rig):
		var in_danger := current == "storm" or current == "deep_river" or current == "hut"
		_avatar_rig.set_water_pose(is_player_in_water())
		_avatar_rig.animate(delta, _avatar_moving_timer > 0.0 and not reduce_motion, in_danger)
	if is_instance_valid(_niharika_rig):
		var companion_target := _player_position + Vector3(-1.45, 0.0, 0.9)
		_niharika_rig.position = _niharika_rig.position.lerp(companion_target, clampf(delta * 4.5, 0.0, 1.0))
		_niharika_rig.animate(delta, _avatar_moving_timer > 0.0 and not reduce_motion, current == "storm" or current == "deep_river")
	if is_instance_valid(_kavyanshu_rig):
		var team_target := _player_position + Vector3(1.55, 0.0, 1.0)
		_kavyanshu_rig.position = _kavyanshu_rig.position.lerp(team_target, clampf(delta * 4.2, 0.0, 1.0))
		_kavyanshu_rig.animate(delta, _avatar_moving_timer > 0.0 and not reduce_motion, current == "storm" or current == "deep_river")
	for actor in _cast_rigs:
		if is_instance_valid(actor):
			actor.animate(delta, false, current == "storm" or current == "deep_river")
	# A close follow camera gives the player a genuine third-person view instead
	# of presenting the forest as a distant decorative backdrop.
	var camera_target := _avatar_rig.position if is_instance_valid(_avatar_rig) else _player_position
	_cam.position = camera_target + Vector3(sin(_angle) * 8.0, 4.2, cos(_angle) * 9.5)
	_cam.look_at(camera_target + Vector3(0.0, 1.15, -3.2))
	if not reduce_motion:
		var wind_vector := ProceduralSurvivalWorld.wind_direction(_world_time, current.hash())
		var wind_strength := 0.22 if current == "desert" else (0.55 if current == "storm" or _weather_state == "heavy_rain" else 0.30)
		for i in range(_sway_nodes.size()):
			var leaf_node := _sway_nodes[i]
			if is_instance_valid(leaf_node):
				var gust := sin(_world_time * (1.5 if _weather_state in ["heavy_rain", "cold_wind"] or current == "storm" else 0.8) + float(i) * 0.37)
				leaf_node.rotation.z = gust * wind_strength * 0.16
				leaf_node.rotation.x = wind_vector.z * gust * wind_strength * 0.08
		for i in range(_clouds.size()):
			var cloud := _clouds[i]
			if is_instance_valid(cloud):
				cloud.position.x += wind_vector.x * delta * wind_strength
				cloud.position.z += wind_vector.z * delta * wind_strength
				if cloud.position.x > 34.0:
					cloud.position.x = -34.0
				if cloud.position.x < -34.0:
					cloud.position.x = 34.0
				if cloud.position.z > -5.0:
					cloud.position.z = -38.0
				if cloud.position.z < -42.0:
					cloud.position.z = -8.0
	if active and (bool(_cfg.get("flash", false)) or _weather_state == "heavy_rain"):
		_flash_timer -= delta
		if _flash_timer <= 0.0:
			_flash_timer = randf_range(2.5, 5.5) if current == "storm" else randf_range(9.0, 16.0)
			if not reduce_motion:
				_flash = 1.0
			thunder.emit()
	_flash = maxf(0.0, _flash - delta * 1.2)
	_env.ambient_light_energy = _base_ambient + _flash * 0.9


func move_with_direction(direction: Vector2, speed_scale: float = 1.0) -> String:
	last_move_succeeded = false
	if _avatar_body == null:
		return "The path is not ready."
	if _climb_in_progress:
		return "The climb is already in progress. Please wait."
	if _endless_roaming:
		var vehicle_multiplier := 1.0
		if is_free_vehicle_mode_active():
			vehicle_multiplier = 5.0 if _free_vehicle_mode == "aircraft" else (4.2 if _free_vehicle_mode == "car" else 3.5)
		elif is_instance_valid(_boarded_vehicle):
			vehicle_multiplier = _boarded_vehicle_speed_multiplier()
		var travel_distance := clampf(direction.length(), 0.0, 1.0) * 14.0 * clampf(speed_scale, 0.65, 1.3) * vehicle_multiplier
		var previous_position := _player_position
		var travel_result := move_player(direction, travel_distance)
		if last_move_succeeded and is_free_vehicle_mode_active():
			_free_vehicle_distance += travel_distance
			_update_free_vehicle_route(previous_position)
			if is_instance_valid(_free_vehicle_root):
				_free_vehicle_root.position = _player_position
				_free_vehicle_root.rotation.y = atan2(direction.x, direction.y)
				if _free_vehicle_mode == "aircraft":
					_free_vehicle_root.rotation.z = clampf(-direction.x * 0.22, -0.28, 0.28)
					_free_vehicle_root.rotation.x = clampf(direction.y * 0.08, -0.12, 0.12)
		elif last_move_succeeded and is_instance_valid(_boarded_vehicle):
			_boarded_vehicle.position = _player_position
			_boarded_vehicle.rotation.y = atan2(direction.x, direction.y)
		return travel_result
	var river_z := 14.0 if bool(_cfg.get("fall", false)) else 0.0
	if bool(_cfg.get("river", false)) and _boarded_vehicle_kind not in ["boat", "amphibious"]:
		if bool(_cfg.get("fall", false)):
			if direction.y > 0.5 and _player_position.z < river_z and _player_position.z >= river_z - 7.0:
				jump_player()
				_player_position.z = river_z + 5.0
				_sync_avatar()
				last_move_succeeded = true
				_record_travel_position()
				return "River ahead on the back side. You jumped in that direction and crossed to the far bank."
		else:
			var river_half_width := 6.0 if current == "deep_river" else (4.5 if current == "swamp" else 2.25)
			var landing_offset := river_half_width + 2.5
			var toward_river := Vector2.LEFT if _player_position.x >= 0.0 else Vector2.RIGHT
			var near_bank := absf(absf(_player_position.x) - river_half_width) <= 7.0
			if absf(_player_position.z - river_z) <= 24.0 and near_bank and direction.x * toward_river.x > 0.5:
				jump_player()
				_player_position.x = -landing_offset if _player_position.x >= 0.0 else landing_offset
				_sync_avatar()
				last_move_succeeded = true
				_record_travel_position()
				return "You crossed the river and landed on the firm far bank."
	if bool(_cfg.get("fall", false)) and _trail_points.size() <= 1 and direction.y < -0.5 and _player_position.z > -2.0:
		return "High cliff ahead. Move left or right toward the announced stairs. Forward movement will not jump."
	var walk_distance := clampf(direction.length(), 0.0, 1.0) * 1.2 * clampf(speed_scale, 0.65, 1.3)
	if is_instance_valid(_boarded_vehicle):
		walk_distance *= _boarded_vehicle_speed_multiplier()
	var walk_result := move_player(direction, walk_distance)
	if last_move_succeeded:
		_record_travel_position()
	if last_move_succeeded and is_instance_valid(_boarded_vehicle):
		_boarded_vehicle.position = _player_position
		_boarded_vehicle.rotation.y = atan2(direction.x, direction.y)
	return walk_result


func _try_start_surface_slide(from_position: Vector3, to_position: Vector3) -> String:
	if _inside_building or _surface_slide_remaining > 0.0 or _surface_hazard_zones.is_empty():
		return ""
	var zone := ProceduralSurfaceHazards.sample(_surface_hazard_zones, to_position)
	if zone.is_empty():
		return ""
	var direction: Vector3 = zone.get("direction", Vector3.ZERO)
	if direction.length_squared() < 0.01:
		return ""
	_surface_slide_velocity = direction.normalized() * (7.8 if String(zone.get("kind", "")) == "deep_mud" else 6.4) * float(zone.get("strength", 1.0))
	_surface_slide_remaining = 1.25 if String(zone.get("kind", "")) == "deep_mud" else 0.9
	_surface_slide_kind = String(zone.get("kind", "slick_rock"))
	_player_position = from_position.lerp(to_position, 0.35)
	last_move_succeeded = true
	_avatar_moving_timer = _surface_slide_remaining
	_sync_avatar()
	var slip_message := "Slippery ground! Your boots have lost traction and you are sliding toward " + ("the river water. Use Guardian Flight or an authorised Teleport to escape." if bool(_cfg.get("river", false)) else "lower rocky ground. Use Guardian Flight to recover your landing.")
	combat_event.emit(slip_message, "warning")
	return slip_message


func _process_surface_slide(delta: float) -> void:
	if _surface_slide_remaining <= 0.0 or delta <= 0.0 or _inside_building:
		return
	var step := minf(delta, _surface_slide_remaining)
	_player_position += _surface_slide_velocity * step
	_surface_slide_remaining = maxf(0.0, _surface_slide_remaining - step)
	if bool(_cfg.get("river", false)) and is_player_in_water():
		_surface_slide_remaining = 0.0
		_surface_slide_velocity = Vector3.ZERO
	if _surface_slide_remaining <= 0.0:
		_surface_slide_velocity = Vector3.ZERO
		_surface_slide_kind = ""
	_sync_avatar()
	_record_travel_position()
	_update_water_state()
	if _endless_roaming:
		_ensure_endless_chunks()


func move_player(direction: Vector2, distance: float = 2.0) -> String:
	last_move_succeeded = false
	if _avatar_body == null or _avatar_head == null:
		return "The path is not ready."
	if _inside_building:
		var interior_move := Vector3(direction.x, 0.0, direction.y).normalized() * distance
		var next_interior := _player_position + interior_move
		var room_half_width := 7.0
		var room_half_depth := 5.6
		if not _active_building_data.is_empty():
			room_half_width = clampf(float(_active_building_data.get("width", 10.0)), 8.0, 14.0) * 0.5 - 0.45
			room_half_depth = clampf(float(_active_building_data.get("depth", 10.0)), 8.0, 14.0) * 0.5 - 0.45
		next_interior.x = clampf(next_interior.x, _interior_root.position.x - room_half_width, _interior_root.position.x + room_half_width)
		next_interior.z = clampf(next_interior.z, _interior_root.position.z - room_half_depth, _interior_root.position.z + room_half_depth)
		for cover_obstacle in _active_building_cover_obstacles:
			var cover_position: Vector3 = cover_obstacle.get("position", Vector3.ZERO)
			var cover_radius := float(cover_obstacle.get("radius", 0.7))
			var current_cover_distance := Vector2(_player_position.x - cover_position.x, _player_position.z - cover_position.z).length()
			var next_cover_distance := Vector2(next_interior.x - cover_position.x, next_interior.z - cover_position.z).length()
			if next_cover_distance <= cover_radius and next_cover_distance < current_cover_distance:
				return "A furnishing is in the way. Move around the furniture to reach the mission room."
		if next_interior.distance_to(_player_position) < 0.05:
			return "You are near the room wall. Turn toward the open doorway."
		_player_position = next_interior
		last_move_succeeded = true
		_sync_avatar()
		return "You are inside the building. The front entrance is behind you."
	if _climb_in_progress:
		return "The climb is already in progress."
	if _flight_active:
		return "Keep steering the active Guardian Flight with the movement control."
	if _surface_slide_remaining > 0.0:
		last_move_succeeded = true
		return "Your boots have lost grip. You are sliding; use an authorised flight or teleport power to escape."
	var mission_text := (String(_scene_info.get("header", "")) + " " + String(_scene_info.get("objective", "")) + " " + String(_scene_info.get("text", ""))).to_lower()
	var special_crossing := mission_text.contains("broken bridge teleport rescue") or mission_text.contains("high canopy flight rescue")
	if special_crossing and not _special_crossing_open and (_endless_roaming or _trail_points.size() <= 1 or bool(_cfg.get("river", false))):
		var intended_move := Vector3(direction.x, 0.0, direction.y).normalized() * distance
		var before_distance := Vector2(_mission_site_position.x - _player_position.x, _mission_site_position.z - _player_position.z).length()
		var after_position := _player_position + intended_move
		var after_distance := Vector2(_mission_site_position.x - after_position.x, _mission_site_position.z - after_position.z).length()
		if before_distance <= 13.0 and after_distance < before_distance:
			var required_power := "TELEPORT" if mission_text.contains("broken bridge teleport rescue") else "FLY OVER"
			return "The direct route is closed at this special crossing. Use the " + required_power + " button to reach the marked safe landing point. You can still turn around and retrace your route."
	if current == "city" and not _endless_roaming:
		var city_move := Vector3(direction.x, 0.0, direction.y).normalized() * distance
		var next_city_position := _player_position + city_move
		next_city_position.x = clampf(next_city_position.x, -84.0, 84.0)
		next_city_position.z = clampf(next_city_position.z, -84.0, 84.0)
		if next_city_position.distance_to(_player_position) < 0.05:
			return "You have reached the city district boundary. Turn toward the open streets."
		var city_slip_report := _try_start_surface_slide(_player_position, next_city_position)
		if not city_slip_report.is_empty():
			return city_slip_report
		for obstacle in _building_collision_obstacles:
			var entrance: Vector3 = obstacle.get("entrance", Vector3(99999.0, 0.0, 99999.0))
			if Vector2(next_city_position.x - entrance.x, next_city_position.z - entrance.z).length() <= 8.0:
				continue
			var obstacle_position: Vector3 = obstacle.get("position", Vector3.ZERO)
			var obstacle_radius := float(obstacle.get("radius", 2.0))
			var current_distance := Vector2(_player_position.x - obstacle_position.x, _player_position.z - obstacle_position.z).length()
			var next_distance := Vector2(next_city_position.x - obstacle_position.x, next_city_position.z - obstacle_position.z).length()
			if next_distance <= obstacle_radius and next_distance < current_distance:
				return "A building wall blocks this route. Move toward its marked entrance."
		_player_position = next_city_position
		last_move_succeeded = true
		_sync_avatar()
		_record_travel_position()
		return "You are exploring the city streets."
	if _endless_roaming:
		var endless_move := Vector3(direction.x, 0.0, direction.y).normalized() * distance
		var next_endless_position := _player_position + endless_move
		var endless_slip_report := _try_start_surface_slide(_player_position, next_endless_position)
		if not endless_slip_report.is_empty():
			return endless_slip_report
		for obstacle in _building_collision_obstacles:
			var entrance: Vector3 = obstacle.get("entrance", Vector3(99999.0, 0.0, 99999.0))
			if Vector2(next_endless_position.x - entrance.x, next_endless_position.z - entrance.z).length() <= 8.0:
				continue
			var obstacle_position: Vector3 = obstacle.get("position", Vector3.ZERO)
			var obstacle_radius := float(obstacle.get("radius", 2.0))
			var current_distance := Vector2(_player_position.x - obstacle_position.x, _player_position.z - obstacle_position.z).length()
			var next_distance := Vector2(next_endless_position.x - obstacle_position.x, next_endless_position.z - obstacle_position.z).length()
			if next_distance <= obstacle_radius and next_distance < current_distance:
				return "A building wall blocks this route. Move toward its marked entrance."
		_player_position = next_endless_position
		last_move_succeeded = true
		_sync_avatar()
		_record_travel_position()
		_ensure_endless_chunks()
		return "You continue exploring."
	if _trail_points.size() > 1 and not bool(_cfg.get("river", false)):
		return _move_on_trail(direction, maxf(distance, 0.8))
	var move := Vector3(direction.x, 0.0, direction.y).normalized() * distance
	var next := _player_position + move
	next.x = clampf(next.x, -24.0, 24.0)
	next.z = clampf(next.z, -24.0, 24.0)
	if next.distance_to(_player_position) < 0.05:
		return "You have reached the edge of this area. Choose another direction."
	var slip_report := _try_start_surface_slide(_player_position, next)
	if not slip_report.is_empty():
		return slip_report
	var river_z := 14.0 if bool(_cfg.get("fall", false)) else 0.0
	if bool(_cfg.get("fall", false)) and _player_position.z < -2.0 and _player_position.z > -8.0 and absf(direction.x) > 0.1 and absf(next.x) >= 5.8 and absf(next.x) <= 9.0:
		_player_position = next
		return _climb_cliff(next)
	if bool(_cfg.get("fall", false)) and next.z < -7.0 and _player_position.z >= -7.0:
		if absf(_player_position.x) < 5.8:
			return "Not available stairs. Move to the stairs on the left or right."
		if absf(_player_position.x) > 9.0:
			return "The stairs are not within reach. Move closer to the cliff-side stairs."
		return _climb_cliff(next)
	_player_position = next
	last_move_succeeded = true
	_sync_avatar()
	_record_travel_position()
	return describe_priority_surroundings()


func _sync_avatar() -> void:
	if is_instance_valid(_avatar_rig):
		# The joystick updates every frame. Restarting a long tween on every frame
		# would make the avatar lag behind forever, so continuous movement is direct.
		if _avatar_move_tween != null and _avatar_move_tween.is_valid():
			_avatar_move_tween.kill()
		_avatar_rig.position = _player_position
		_avatar_moving_timer = 0.16


func _record_travel_position() -> void:
	if _travel_history.is_empty():
		_travel_history.append(_player_position)
		return
	if _travel_history[_travel_history.size() - 1].distance_to(_player_position) < 1.0:
		return
	_travel_history.append(_player_position)
	while _travel_history.size() > MAX_TRAVEL_HISTORY_POINTS:
		_travel_history.pop_front()


func _boarded_vehicle_speed_multiplier() -> float:
	var base_multiplier := 1.0
	match _boarded_vehicle_kind:
		"bike", "atv", "snowmobile": base_multiplier = 2.8
		"jeep", "suv", "buggy", "amphibious": base_multiplier = 2.5
		"pickup": base_multiplier = 2.2
		"boat": base_multiplier = 2.2
		"truck", "van", "bus", "tractor", "crawler": base_multiplier = 2.0
	for entry in _vehicle_roots:
		if entry.get("node") == _boarded_vehicle:
			var condition := float(entry.get("condition", VEHICLE_MAX_CONDITION))
			return base_multiplier * maxf(0.4, condition / float(VEHICLE_MAX_CONDITION))
	return base_multiplier


func has_travelled_route_to_retrace() -> bool:
	return _travel_history.size() > 1 and not _team_mission_active and not is_free_vehicle_mode_active()


func is_boarded_vehicle_active() -> bool:
	return is_instance_valid(_boarded_vehicle)


func get_boarded_vehicle_status() -> Dictionary:
	return {"active":is_boarded_vehicle_active(),"kind":_boarded_vehicle_kind}


func get_boarded_vehicle_audio_mode() -> String:
	return "bike" if _boarded_vehicle_kind in ["bike", "atv", "snowmobile"] else "car"


func retrace_travelled_route() -> String:
	last_move_succeeded = false
	if _team_mission_active:
		return "Stay with your team during a shared mission. Ask the team to regroup before retracing your route."
	if is_free_vehicle_mode_active():
		return "Finish or leave the current vehicle challenge before retracing your route."
	if not has_travelled_route_to_retrace():
		return "There is no earlier travelled route to retrace yet. Turn toward another open path and continue exploring."
	if _climb_in_progress or not is_instance_valid(_avatar_rig):
		return "Route return is waiting for your current movement to finish."
	if is_instance_valid(_boarded_vehicle):
		_boarded_vehicle.position = _player_position
		_boarded_vehicle = null
		_boarded_vehicle_kind = ""
		_player_position += Vector3(0.0, 0.0, 2.8)
		_avatar_rig.visible = true
		_avatar_rig.position = _player_position
		_record_travel_position()
	var route: Array[Vector3] = _travel_history.duplicate()
	_climb_in_progress = true
	for index in range(route.size() - 2, -1, -1):
		var target: Vector3 = route[index]
		if not is_instance_valid(_avatar_rig):
			_climb_in_progress = false
			return "The return path was interrupted. You can continue from your current position."
		var tween := create_tween()
		tween.tween_property(_avatar_rig, "position", target, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tween.finished
		_player_position = target
		if _endless_roaming:
			_ensure_endless_chunks()
	_travel_history.clear()
	_travel_history.append(_player_position)
	_climb_in_progress = false
	last_move_succeeded = true
	return "You have retraced the path you actually travelled and returned to your earlier position. Your mission progress and supplies are unchanged."


func _climb_cliff(destination: Vector3) -> String:
	_climb_in_progress = true
	last_move_succeeded = true
	_player_position = destination
	_avatar_moving_timer = 1.0
	var side := "right" if _player_position.x > 0.0 else "left"
	var target := Vector3(_player_position.x, 9.0, -10.0)
	var tween := create_tween()
	if is_instance_valid(_avatar_rig):
		tween.tween_property(_avatar_rig, "position", target, 0.95).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		_player_position = target
		_climb_in_progress = false
	)
	return "Climbing the stairs on the " + side + ". You are moving up the cliff."


func get_footstep_surface() -> String:
	# Surface is sampled at the ranger's feet, not inferred from the story text.
	if _player_position.y > 0.8:
		return "rock"
	var surface_zone := ProceduralSurfaceHazards.sample(_surface_hazard_zones, _player_position)
	if not surface_zone.is_empty():
		return "slick_mud" if String(surface_zone.get("kind", "")) == "deep_mud" else ("slick_ice" if String(surface_zone.get("kind", "")) == "black_ice" else "slick_rock")
	if bool(_cfg.get("river", false)):
		var half_width := 7.0 if current == "lakeside" else (6.0 if current == "deep_river" else (4.5 if current == "swamp" else 2.25))
		if absf(absf(_player_position.x) - half_width) < 2.2 and absf(_player_position.z) < 24.0:
			return "gravel"
	if absf(_player_position.x) < _trail_width * 0.55 and _trail_points.size() > 1:
		var nearest := _nearest_trail_point(_player_position)
		var trail_point: Vector3 = nearest.get("point", _player_position)
		if Vector2(trail_point.x - _player_position.x, trail_point.z - _player_position.z).length() < 2.1:
			return "gravel" if current in ["mountain", "waterfall", "sunset_ridge"] else "dirt"
	if current in ["storm", "hut", "lakeside", "swamp"] or _weather_state in ["rain", "heavy_rain", "drizzle"]:
		return "mud"
	if current in ["bamboo_grove", "autumn_forest"]:
		return "leaves"
	if current in ["deep_river", "river"]:
		return "gravel"
	return "grass"


func get_movement_guidance() -> String:
	if _endless_roaming:
		return get_mission_site_guidance()
	if _trail_points.size() > 1 and not bool(_cfg.get("river", false)):
		var nearest := _nearest_trail_point(_player_position)
		var segment_index := int(nearest["index"])
		if _player_position.y >= 11.5:
			return "You reached the mountain lookout. The gold flag marks the viewpoint. Use Look Around to view the forest from another side, or walk to the gold mission marker to open the next story choices. To return to the lower trail, move backward."
		if segment_index < _trail_points.size() - 2:
			var current_tangent: Vector3 = nearest["tangent"]
			var next_segment := _trail_points[segment_index + 2] - _trail_points[segment_index + 1]
			var next_tangent := Vector3(next_segment.x, 0.0, next_segment.z).normalized()
			var turn := current_tangent.cross(next_tangent).y
			if absf(turn) > 0.12:
				return "Winding trail ahead. Continue forward; the next bend turns " + ("right." if turn < 0.0 else "left.")
		if _player_position.y > 0.5:
			return "You are climbing the marked mountain trail. Continue forward along the rising path."
		return "Follow the marked winding trail. The mountain climbing path is ahead."
	if not bool(_cfg.get("fall", false)):
		return ""
	if _player_position.z < -2.0 and _player_position.z > -8.0:
		if absf(_player_position.x) < 5.8:
			return "High cliff ahead. Move right toward the stairs." if _player_position.x >= 0.0 else "High cliff ahead. Move left toward the stairs."
		if absf(_player_position.x) <= 9.0:
			return "You are beside the stairs. Swipe up to move forward and climb."
		return "Not available stairs. Move closer to the cliff."
	return ""

func jump_player() -> String:
	last_move_succeeded = false
	if _avatar_body == null:
		return "The path is not ready."
	last_move_succeeded = true
	var tween := create_tween()
	if is_instance_valid(_avatar_rig):
		var start_y := _avatar_rig.position.y
		tween.tween_property(_avatar_rig, "position:y", start_y + 1.0, 0.12)
		tween.tween_property(_avatar_rig, "position:y", start_y, 0.14)
		_avatar_moving_timer = 0.28
	return "Jumping."

func describe_mission_route() -> String:
	var scene_id := String(_scene_info.get("scene_id", ""))
	match scene_id:
		"p3":
			return "Water route: use the marked platform, jump forward and move diagonally left with the guide. Alternative route: stay on firm ground and follow the woodland footbridge around the pool."
		"p4":
			return "Rescue route: the guided water route uses the marked pool and safety tether. Alternative route: stay on the bank, focus Rescue and use the rescue line from firm ground."
		"p8":
			return "Swimming route: jump from the marked low platform and swim with the guide. Alternative route: stay dry and follow the lakeside path around the lake."
		"s_water_crossing":
			return "Water crossing: choose the supervised marked swimming lane with a life jacket, or stay dry and follow the marked footbridge. Both routes reach the same mission area."
		"s_rescue_plan":
			return "Rescue route: reach the marked point on firm ground and use the RESCUE action to throw the line. Do not enter dangerous water or unstable ground."
	return get_movement_guidance()


func describe_priority_surroundings() -> String:
	# Only announce an immediate hazard or a route change that affects the next move.
	var parts: Array[String] = []
	var guidance := get_movement_guidance()
	if guidance.to_lower().contains("high cliff") or guidance.to_lower().contains("stairs"):
		parts.append(guidance)

	if bool(_cfg.get("river", false)) and not bool(_cfg.get("fall", false)):
		if absf(_player_position.z) <= 18.0 and absf(_player_position.x) <= 9.0:
			if absf(_player_position.x) <= 2.6:
				parts.append("River ahead. Stop here. Move left or right along the firm bank to find the marked crossing.")
			elif absf(_player_position.x) <= 7.0:
				var river_side := "left" if _player_position.x > 0.0 else "right"
				parts.append("River close on your " + river_side + ". Stay on firm ground and follow the bank.")

	var tree_ahead := false
	for tree_pos in _tree_positions:
		var relative := tree_pos - _player_position
		if relative.length() <= 7.5 and relative.z < 0.0 and absf(relative.x) <= 3.2:
			tree_ahead = true
			break
	if tree_ahead:
		parts.append("Tree ahead. Move left or right.")

	var marker_distance := Vector2(_player_position.x - _mission_site_position.x, _player_position.z - _mission_site_position.z).length()
	if marker_distance <= 9.0:
		parts.append(get_mission_site_guidance())

	return ". ".join(parts) + ("." if not parts.is_empty() else "")


func describe_surroundings() -> String:
	var guidance := get_movement_guidance()
	var left := 0
	var right := 0
	var ahead := 0
	for tree_pos in _tree_positions:
		var relative := tree_pos - _player_position
		if relative.length() > 13.0:
			continue
		if absf(relative.x) > absf(relative.z):
			if relative.x < 0.0:
				left += 1
			else:
				right += 1
		elif relative.z < 0.0:
			ahead += 1
	var parts: Array[String] = []
	if guidance != "":
		parts.append(guidance)
	if ahead > 0:
		parts.append("Trees ahead")
	if left > 0:
		parts.append("Trees on the left")
	if right > 0:
		parts.append("Trees on the right")
	if bool(_cfg.get("river", false)):
		parts.append("River in this area. Raised gravel banks, stones, reeds and gold route markers line the shore. Stay on firm ground and follow the marked safe route.")
	if bool(_cfg.get("fall", false)):
		parts.append("Waterfall in this area")
	if _weather_state in ["drizzle", "rain", "heavy_rain"]:
		parts.append("Rain is falling")
	elif _weather_state == "mist":
		parts.append("Cool mist is moving through the area")
	if _is_cold:
		parts.append("The air is very cold")
	if _is_night:
		parts.append("It is night")
	elif _day_hour < 8.0:
		parts.append("It is early morning")
	if is_instance_valid(_campfire_root) and _campfire_root.visible:
		parts.append("A safe stone-ring campfire is burning at the marked camp")
	parts.append("Wild animals are observed from a distance. Do not feed, touch, chase or approach them.")
	if not _visible_animal_names.is_empty():
		parts.append("Wildlife seen at a safe distance: " + ", ".join(_visible_animal_names))
	if parts.is_empty():
		return "Nothing in the place."
	return ". ".join(parts) + "."


func animate_bank_rescue() -> bool:
	if not is_instance_valid(_avatar_rig) or not is_instance_valid(_rescue_victim):
		return false
	# The volunteer is pulled to shore with a throw line; the player stays on firm ground.
	var bank_position := _player_position
	bank_position.x = 3.8
	bank_position.y = 0.0
	_avatar_rig.position = bank_position
	_player_position = bank_position
	_sync_avatar()
	var start := _avatar_rig.position + Vector3(0.0, 1.15, 0.0)
	var finish := _rescue_victim.position + Vector3(0.0, 0.9, 0.0)
	var rope := MeshInstance3D.new()
	rope.name = "RescueThrowLine"
	var rope_mesh := CylinderMesh.new()
	rope_mesh.top_radius = 0.035
	rope_mesh.bottom_radius = 0.035
	rope_mesh.height = start.distance_to(finish)
	var rope_material := StandardMaterial3D.new()
	rope_material.albedo_color = Color(0.96, 0.76, 0.28)
	rope_material.emission_enabled = true
	rope_material.emission = Color(0.28, 0.15, 0.025)
	rope_mesh.material = rope_material
	rope.mesh = rope_mesh
	rope.position = (start + finish) * 0.5
	rope.quaternion = Quaternion(Vector3.UP, (finish - start).normalized())
	_stage.add_child(rope)
	var safe_position := Vector3(3.25, 0.0, 1.25)
	var pull := create_tween()
	pull.set_trans(Tween.TRANS_SINE)
	pull.set_ease(Tween.EASE_OUT)
	pull.tween_property(_rescue_victim, "position", safe_position, 1.6)
	pull.parallel().tween_property(_rescue_victim, "rotation:y", PI * 0.5, 0.5)
	await pull.finished
	_rescue_victim.set_water_pose(false)
	_rescue_victim.set_expression("happy")
	rope.queue_free()
	_player_position = bank_position
	_sync_avatar()
	return true

func animate_swim_rescue(scene_id: String = "") -> void:
	if not is_instance_valid(_avatar_rig):
		return
	# Each water beat has its own route and rhythm. These are controlled,
	# story-led visual sequences; dangerous-current rescue scenes never enter
	# the water and instead use the throw/reach animation.
	var entry_offset := Vector3.ZERO
	var mid_offset := Vector3(0.0, -0.12, -3.0)
	var exit_offset := Vector3.ZERO
	var arc_height := 1.15
	var stroke_time := 1.05
	var swim_strokes := 4
	match scene_id:
		"p3":
			entry_offset = Vector3(-0.5, 0.0, -0.8)
			mid_offset = Vector3(-2.2, -0.1, -2.4)
			exit_offset = Vector3(-5.5, 0.0, -2.8)
			arc_height = 1.45
			stroke_time = 1.05
			swim_strokes = 4
		"p4":
			entry_offset = Vector3(-0.45, 0.0, -0.4)
			mid_offset = Vector3(-8.1, -0.08, -2.8)
			exit_offset = Vector3(-16.2, 0.0, -3.4)
			arc_height = 0.9
			stroke_time = 1.15
			swim_strokes = 5
		"p8":
			entry_offset = Vector3(0.0, 0.0, -1.0)
			mid_offset = Vector3(0.0, -0.18, -6.0)
			exit_offset = Vector3(0.0, 0.0, -12.5)
			arc_height = 1.7
			stroke_time = 1.25
			swim_strokes = 6
		"s_water_crossing":
			entry_offset = Vector3(-0.5, 0.0, -0.8)
			mid_offset = Vector3(-2.2, -0.1, -2.4)
			exit_offset = Vector3(-5.5, 0.0, -2.8)
			arc_height = 1.45
			stroke_time = 1.05
			swim_strokes = 4
	var bank_position := _player_position
	var start_rotation := _avatar_rig.rotation
	_avatar_rig.set_water_pose(true)
	_spawn_water_ripple(bank_position + entry_offset)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(_avatar_rig, "position", bank_position + entry_offset + Vector3(0.0, arc_height, 0.0), 0.28)
	tween.parallel().tween_property(_avatar_rig, "rotation:x", -0.28, 0.28)
	tween.tween_property(_avatar_rig, "position", bank_position + mid_offset + Vector3(0.0, 0.25, 0.0), stroke_time)
	tween.parallel().tween_property(_avatar_rig, "rotation:x", 0.12, stroke_time)
	_spawn_water_ripple(bank_position + mid_offset)
	# Several strokes keep the player visibly swimming before reaching the bank.
	for stroke_index in range(swim_strokes):
		var progress := float(stroke_index + 1) / float(swim_strokes + 1)
		var swim_point: Vector3 = mid_offset.lerp(exit_offset, progress)
		# Add a wake at every stroke so the crossing reads as continuous swimming.
		_spawn_water_ripple(bank_position + swim_point)
		tween.tween_property(_avatar_rig, "position", bank_position + swim_point + Vector3(0.0, 0.34, 0.0), 0.62)
		tween.parallel().tween_property(_avatar_rig, "rotation:x", 0.18, 0.62)
		tween.tween_property(_avatar_rig, "position", bank_position + swim_point + Vector3(0.0, 0.12, 0.0), 0.62)
		tween.parallel().tween_property(_avatar_rig, "rotation:x", 0.08, 0.62)
		tween.tween_interval(0.18)
	tween.tween_property(_avatar_rig, "position", bank_position + exit_offset + Vector3(0.0, 0.75, 0.0), 0.32)
	tween.parallel().tween_property(_avatar_rig, "rotation:x", -0.12, 0.32)
	var far_bank_position := bank_position + exit_offset
	tween.tween_property(_avatar_rig, "position", far_bank_position, 0.28)
	tween.parallel().tween_property(_avatar_rig, "rotation", start_rotation, 0.28)
	await tween.finished
	_avatar_rig.set_water_pose(false)
	_player_position = far_bank_position
	_sync_avatar()


func _build_campfire() -> void:
	if _stage == null:
		return
	_campfire_root = Node3D.new()
	_campfire_root.name = "SafeCampfireRing"
	_campfire_root.position = Vector3(-10.5, 0.02, 5.5)
	_stage.add_child(_campfire_root)
	var stone := SphereMesh.new()
	stone.radius = 0.24
	stone.height = 0.18
	for index in range(9):
		var angle := TAU * float(index) / 9.0
		var rock := MeshInstance3D.new()
		rock.mesh = stone
		rock.position = Vector3(cos(angle) * 0.92, 0.08, sin(angle) * 0.92)
		var rock_material := StandardMaterial3D.new()
		rock_material.albedo_color = Color(0.32, 0.34, 0.33)
		rock.material_override = rock_material
		_campfire_root.add_child(rock)
	for index in range(3):
		var log_mesh := CylinderMesh.new()
		log_mesh.top_radius = 0.09
		log_mesh.bottom_radius = 0.09
		log_mesh.height = 1.25
		var log := MeshInstance3D.new()
		log.mesh = log_mesh
		log.position = Vector3(0.0, 0.16, 0.0)
		log.rotation.z = 1.12 + float(index) * 0.85
		var log_material := StandardMaterial3D.new()
		log_material.albedo_color = Color(0.28, 0.16, 0.08)
		log.material_override = log_material
		_campfire_root.add_child(log)
	for index in range(3):
		var flame_mesh := SphereMesh.new()
		flame_mesh.radius = 0.34
		flame_mesh.height = 0.95
		var flame := MeshInstance3D.new()
		flame.mesh = flame_mesh
		flame.position = Vector3((float(index) - 1.0) * 0.16, 0.66, 0.0)
		flame.scale = Vector3(0.72, 1.25, 0.72)
		var flame_material := StandardMaterial3D.new()
		flame_material.albedo_color = Color(1.0, 0.32 + float(index) * 0.12, 0.045, 0.94)
		flame_material.emission_enabled = true
		flame_material.emission = Color(1.0, 0.19, 0.025)
		flame_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		flame.material_override = flame_material
		_campfire_root.add_child(flame)
		_campfire_flames.append(flame)
	_campfire_light = OmniLight3D.new()
	_campfire_light.light_color = Color(1.0, 0.48, 0.18)
	_campfire_light.light_energy = 0.0
	_campfire_light.omni_range = 9.0
	_campfire_light.position = Vector3(0.0, 1.2, 0.0)
	_campfire_root.add_child(_campfire_light)
	_campfire_root.visible = false


func _populate_wildlife(scene_id: String) -> void:
	if _stage == null:
		return
	_daisy_threat_alerted = false
	_weapon_cooldown = 0.0
	for old_entry in _animal_roots:
		var old_animal: Node3D = old_entry["node"]
		if is_instance_valid(old_animal):
			old_animal.queue_free()
	_animal_roots.clear()
	_visible_animal_names.clear()
	# A broad Indian-forest species library. Every animal is a procedural model:
	# body proportions, markings, ears, horns, tails, wings and colours vary per spawn.
	var catalogue := {
		"Chital deer": [Color(0.62, 0.34, 0.16), 0.95, "deer", "woodland"],
		"Sambar deer": [Color(0.34, 0.22, 0.14), 1.18, "deer", "woodland"],
		"Barking deer": [Color(0.58, 0.32, 0.16), 0.62, "deer", "woodland"],
		"Blackbuck": [Color(0.24, 0.2, 0.16), 0.82, "antelope", "grassland"],
		"Nilgai": [Color(0.38, 0.39, 0.32), 1.12, "antelope", "grassland"],
		"Indian wild boar": [Color(0.25, 0.2, 0.16), 0.82, "wild_boar", "woodland"],
		"Marsh crocodile": [Color(0.25, 0.34, 0.22), 1.55, "crocodile", "wetland"],
		"Ancient Marsh Crocodile": [Color(0.18, 0.28, 0.2), 1.92, "crocodile", "wetland"],
		"Moonfire Fox": [Color(0.42, 0.28, 0.62), 0.82, "fox", "woodland"],
		"Crystal Antler Stag": [Color(0.34, 0.56, 0.58), 1.32, "deer", "crystal_lake"],
		"Mossback Giant Turtle": [Color(0.22, 0.38, 0.28), 1.35, "turtle", "wetland"],
		"Barasingha": [Color(0.58, 0.36, 0.2), 1.02, "deer", "wetland"],
		"Nilgiri Tahr": [Color(0.46, 0.38, 0.28), 0.92, "deer", "mountain"],
		"Indian Wolf": [Color(0.46, 0.38, 0.28), 0.86, "canid", "grassland"],
		"Dhole Pack Scout": [Color(0.62, 0.32, 0.18), 0.72, "canid", "woodland"],
		"Indian Pangolin": [Color(0.42, 0.32, 0.22), 0.58, "porcupine", "woodland"],
		"Malabar Giant Squirrel": [Color(0.55, 0.2, 0.12), 0.58, "squirrel", "woodland"],
		"Gharial": [Color(0.32, 0.42, 0.3), 1.7, "crocodile", "wetland"],
		"Smooth-coated Otter": [Color(0.38, 0.28, 0.18), 0.62, "canid", "wetland"],
		"Indian Rock Python": [Color(0.42, 0.34, 0.22), 1.35, "python", "woodland"],
		"Spectacled Cobra": [Color(0.34, 0.28, 0.18), 0.92, "snake", "woodland"],
		"Common Krait": [Color(0.08, 0.1, 0.12), 0.72, "snake", "woodland"],
		"Russells Viper": [Color(0.52, 0.38, 0.24), 0.76, "snake", "dry_forest"],
		"Checkered Keelback": [Color(0.28, 0.38, 0.24), 0.68, "snake", "wetland"],
		"Thar Desert Fox": [Color(0.68, 0.36, 0.18), 0.62, "fox", "grassland"],
		"Chinkara Gazelle": [Color(0.62, 0.44, 0.27), 0.78, "antelope", "grassland"],
		"Indian Sand Boa": [Color(0.58, 0.42, 0.25), 0.66, "snake", "dry_forest"],
		"Desert Monitor Lizard": [Color(0.68, 0.48, 0.25), 0.74, "lizard", "dry_forest"],
		"Desert Hedgehog": [Color(0.52, 0.38, 0.27), 0.34, "porcupine", "dry_forest"],
		"Desert Scorpion": [Color(0.52, 0.36, 0.16), 0.42, "scorpion", "dry_forest"],
		"Forest Scorpion": [Color(0.18, 0.16, 0.12), 0.48, "scorpion", "woodland"],
		"Indian Garden Snail": [Color(0.46, 0.34, 0.22), 0.2, "snail", "woodland"],
		"Monsoon Land Snail": [Color(0.36, 0.4, 0.24), 0.18, "snail", "wetland"],
		"Great Indian Bustard": [Color(0.58, 0.48, 0.34), 0.92, "bird", "grassland"],
		"Sarus Crane": [Color(0.56, 0.42, 0.36), 1.05, "bird", "wetland"],
		"Indian Star Tortoise": [Color(0.38, 0.46, 0.24), 0.42, "turtle", "grassland"],
		"Sunscale Monitor": [Color(0.74, 0.48, 0.18), 0.78, "lizard", "dry_forest"],
		"Aurora Snow Leopard": [Color(0.62, 0.68, 0.76), 1.08, "cat", "mountain"],
		"Thunderhorn Bison": [Color(0.22, 0.32, 0.3), 1.48, "bovid", "mountain"],
		"Dawnfeather Crane": [Color(0.78, 0.62, 0.34), 0.98, "bird", "wetland"],
		"Mistwing Owl": [Color(0.48, 0.56, 0.68), 0.62, "owl", "forest_night"],
		"Riverglass Otter": [Color(0.28, 0.62, 0.58), 0.72, "canid", "wetland"],
		"Embermane Stag": [Color(0.72, 0.34, 0.16), 1.24, "deer", "dry_forest"],
		"Asian elephant": [Color(0.43, 0.44, 0.42), 1.45, "elephant", "woodland"],
		"Gaur": [Color(0.22, 0.17, 0.13), 1.22, "bovid", "woodland"],
		"Indian bison calf": [Color(0.36, 0.28, 0.2), 0.72, "bovid", "woodland"],
		"Hanuman langur": [Color(0.48, 0.46, 0.39), 0.78, "monkey", "woodland"],
		"Rhesus macaque": [Color(0.54, 0.38, 0.25), 0.62, "monkey", "woodland"],
		"Indian giant squirrel": [Color(0.55, 0.2, 0.12), 0.52, "squirrel", "woodland"],
		"Three-striped palm squirrel": [Color(0.48, 0.34, 0.2), 0.3, "squirrel", "woodland"],
		"Indian hare": [Color(0.52, 0.38, 0.25), 0.4, "hare", "grassland"],
		"Indian porcupine": [Color(0.28, 0.22, 0.17), 0.62, "porcupine", "woodland"],
		"Small Indian civet": [Color(0.34, 0.3, 0.25), 0.56, "civet", "woodland"],
		"Indian grey mongoose": [Color(0.48, 0.42, 0.32), 0.48, "mongoose", "woodland"],
		"Indian fox": [Color(0.65, 0.29, 0.12), 0.6, "fox", "grassland"],
		"Golden jackal": [Color(0.56, 0.42, 0.25), 0.66, "canid", "grassland"],
		"Striped hyena": [Color(0.42, 0.36, 0.29), 0.78, "canid", "grassland"],
		"Sloth bear": [Color(0.16, 0.13, 0.12), 1.08, "bear", "woodland"],
		"Leopard": [Color(0.72, 0.55, 0.24), 0.88, "cat", "woodland"],
		"Bengal tiger": [Color(0.88, 0.38, 0.08), 1.16, "tiger", "woodland"],
		"Asiatic lion": [Color(0.68, 0.43, 0.2), 1.12, "lion", "dry_forest"],
		"Indian peafowl": [Color(0.08, 0.36, 0.52), 0.86, "peacock", "woodland"],
		"Red junglefowl": [Color(0.62, 0.24, 0.12), 0.48, "bird", "woodland"],
		"Grey junglefowl": [Color(0.46, 0.42, 0.34), 0.46, "bird", "woodland"],
		"Rose-ringed parakeet": [Color(0.12, 0.52, 0.2), 0.38, "bird", "woodland"],
		"Alexandrine parakeet": [Color(0.16, 0.48, 0.2), 0.46, "bird", "woodland"],
		"Indian roller": [Color(0.12, 0.48, 0.72), 0.42, "bird", "grassland"],
		"White-throated kingfisher": [Color(0.12, 0.38, 0.72), 0.38, "bird", "wetland"],
		"Common kingfisher": [Color(0.12, 0.48, 0.78), 0.28, "bird", "wetland"],
		"Great hornbill": [Color(0.12, 0.12, 0.1), 0.82, "hornbill", "woodland"],
		"Malabar pied hornbill": [Color(0.2, 0.22, 0.2), 0.68, "hornbill", "woodland"],
		"Indian paradise flycatcher": [Color(0.82, 0.78, 0.68), 0.34, "bird", "woodland"],
		"Asian koel": [Color(0.12, 0.14, 0.18), 0.4, "bird", "woodland"],
		"Common myna": [Color(0.34, 0.25, 0.16), 0.34, "bird", "woodland"],
		"Jungle babbler": [Color(0.5, 0.42, 0.3), 0.32, "bird", "woodland"],
		"Indian robin": [Color(0.22, 0.2, 0.18), 0.26, "bird", "grassland"],
		"Purple sunbird": [Color(0.28, 0.18, 0.48), 0.2, "bird", "woodland"],
		"Scaly-breasted munia": [Color(0.55, 0.38, 0.25), 0.2, "bird", "grassland"],
		"Green bee-eater": [Color(0.18, 0.56, 0.28), 0.28, "bird", "grassland"],
		"Black drongo": [Color(0.1, 0.1, 0.12), 0.3, "bird", "grassland"],
		"Indian pitta": [Color(0.18, 0.46, 0.32), 0.28, "bird", "woodland"],
		"Asian paradise flycatcher": [Color(0.76, 0.72, 0.62), 0.34, "bird", "woodland"],
		"Pond heron": [Color(0.72, 0.66, 0.52), 0.58, "bird", "wetland"],
		"Painted stork": [Color(0.86, 0.82, 0.72), 0.78, "bird", "wetland"],
		"Asian openbill": [Color(0.82, 0.8, 0.72), 0.72, "bird", "wetland"],
		"Grey heron": [Color(0.48, 0.52, 0.5), 0.76, "bird", "wetland"],
		"Indian cormorant": [Color(0.16, 0.18, 0.18), 0.58, "bird", "wetland"],
		"Barn owl": [Color(0.72, 0.62, 0.44), 0.48, "owl", "woodland"],
		"Spotted owlet": [Color(0.48, 0.36, 0.24), 0.34, "owl", "woodland"],
		"Indian eagle-owl": [Color(0.38, 0.28, 0.18), 0.68, "owl", "woodland"],
		"Black kite": [Color(0.3, 0.24, 0.18), 0.62, "raptor", "grassland"],
		"Crested serpent eagle": [Color(0.42, 0.32, 0.22), 0.7, "raptor", "woodland"],
		"Shikra": [Color(0.52, 0.48, 0.4), 0.42, "raptor", "woodland"],
		"Indian grey hornbill": [Color(0.42, 0.4, 0.34), 0.58, "hornbill", "woodland"],
		"Freshwater turtle": [Color(0.25, 0.42, 0.25), 0.46, "turtle", "wetland"],
		"Indian flapshell turtle": [Color(0.3, 0.42, 0.22), 0.38, "turtle", "wetland"],
		"Indian bullfrog": [Color(0.32, 0.5, 0.2), 0.28, "frog", "wetland"],
		"Tree frog": [Color(0.18, 0.58, 0.24), 0.24, "frog", "woodland"],
		"Garden lizard": [Color(0.42, 0.48, 0.24), 0.28, "lizard", "woodland"],
		"Indian monitor lizard": [Color(0.34, 0.38, 0.26), 0.72, "lizard", "woodland"],
		"Butterfly": [Color(0.88, 0.55, 0.12), 0.2, "butterfly", "meadow"],
		"Common jezebel butterfly": [Color(0.9, 0.68, 0.18), 0.18, "butterfly", "meadow"],
		"Blue tiger butterfly": [Color(0.18, 0.38, 0.62), 0.18, "butterfly", "meadow"],
		"Atlas moth": [Color(0.58, 0.32, 0.18), 0.28, "moth", "woodland"],
		"Dragonfly": [Color(0.18, 0.52, 0.58), 0.18, "dragonfly", "wetland"],
		"Firefly": [Color(0.68, 0.9, 0.28), 0.12, "firefly", "woodland"],
		"Himalayan tahr": [Color(0.48, 0.38, 0.28), 0.92, "deer", "mountain"],
		"Himalayan musk deer": [Color(0.38, 0.28, 0.2), 0.58, "deer", "mountain"],
		"Snow leopard": [Color(0.68, 0.66, 0.58), 0.94, "cat", "mountain"],
		"Himalayan black bear": [Color(0.18, 0.15, 0.13), 1.08, "bear", "mountain"],
		"Himalayan monal": [Color(0.12, 0.38, 0.52), 0.62, "peacock", "mountain"],
		"Red panda": [Color(0.68, 0.28, 0.12), 0.48, "cat", "mountain"],
		"Golden eagle": [Color(0.38, 0.28, 0.16), 0.78, "raptor", "mountain"],
		"Indian wolf": [Color(0.46, 0.38, 0.28), 0.86, "canid", "grassland"],
		"Dhole": [Color(0.62, 0.32, 0.18), 0.72, "canid", "woodland"],
		"Swamp deer": [Color(0.56, 0.34, 0.18), 0.92, "deer", "wetland"],
		"Rusty-spotted cat": [Color(0.62, 0.38, 0.22), 0.38, "cat", "woodland"],
		"Fishing cat": [Color(0.42, 0.34, 0.24), 0.68, "cat", "wetland"],
		"Black-necked crane": [Color(0.28, 0.3, 0.32), 0.88, "bird", "wetland"],
		"Himalayan griffon": [Color(0.48, 0.42, 0.34), 0.96, "raptor", "mountain"],
		"Indian skimmer": [Color(0.78, 0.66, 0.5), 0.48, "bird", "wetland"],
		"Indian pangolin": [Color(0.42, 0.32, 0.22), 0.58, "porcupine", "woodland"],
		"Smooth-coated otter": [Color(0.38, 0.28, 0.18), 0.62, "canid", "wetland"]
	}
	var level := scene_id.substr(0, 1)
	var habitat_by_level := {
		"a": ["woodland", "grassland", "meadow", "wetland"],
		"s": ["woodland", "grassland", "wetland", "mountain", "meadow", "dry_forest", "crystal_lake"],
		"b": ["woodland", "grassland", "wetland"],
		"c": ["woodland", "wetland"],
		"d": ["woodland", "dry_forest", "grassland", "wetland"],
		"e": ["woodland", "meadow", "wetland", "crystal_lake"],
		"f": ["woodland", "wetland", "grassland"],
		"m": ["mountain", "woodland"]
	}
	var habitats: Array = habitat_by_level.get(level, ["woodland", "grassland"])
	var candidates: Array[String] = []
	for species_name in catalogue.keys():
		var habitat := String(catalogue[species_name][3])
		if habitat in habitats:
			candidates.append(String(species_name))
	if scene_id.begins_with("s"):
	var rng := RandomNumberGenerator.new()
	rng.seed = ProceduralAssetSeeds.seed_for(current, scene_id, "wildlife")
	# A fresh natural community is selected per story scene. Density is capped
	# for mobile performance, while the species library itself is intentionally broad.
	var spawn_count := mini(rng.randi_range(20, 28), candidates.size())
	var survival_level := GameManager.get_survival_level()
	if _performance_profile == "cool":
		spawn_count = mini(spawn_count, 12)
	if scene_id.begins_with("s"):
		var survival_cap := 32 if _performance_profile != "cool" else 16
		spawn_count = mini(candidates.size(), mini(survival_cap, maxi(spawn_count, 22 + int(survival_level / 4))))
		if _performance_profile == "cool":
			spawn_count = mini(spawn_count, 16)
	candidates.shuffle()
	# Ensure the shared wildlife generator does not randomly omit every new
	# ground species from a scene when the catalogue grows beyond the spawn cap.
	var ground_hazard_species := ["Spectacled Cobra", "Indian Rock Python", "Desert Scorpion", "Forest Scorpion"]
	for hazard_species in ground_hazard_species:
		if candidates.has(hazard_species) and not candidates.slice(0, mini(8, candidates.size())).has(hazard_species):
			candidates.erase(hazard_species)
			candidates.push_front(hazard_species)
	# Survival difficulty rises with the saved Survival Level.
	if scene_id.begins_with("s"):
		var threat_species := ["Marsh crocodile", "Indian wild boar"]
		threat_species.shuffle()
		var required_threats := mini(5, 2 + int(survival_level / 2))
		var added_threats := 0
		for threat_name in threat_species:
			if candidates.has(threat_name) and added_threats < required_threats:
				candidates.erase(threat_name)
				candidates.push_front(threat_name)
				added_threats += 1
	for index in range(spawn_count):
		var species := candidates[index]
		var data: Array = catalogue[species]
		var coat: Color = data[0]
		var size: float = float(data[1]) * rng.randf_range(0.88, 1.12)
		var kind := String(data[2])
		var root := Node3D.new()
		root.name = "Wildlife_" + species.replace(" ", "_")
		var angle := rng.randf_range(0.0, TAU)
		var radius := rng.randf_range(5.5, 13.5)
		# Keep wildlife around the player's current trail area so the procedural
		# creatures are actually visible, not scattered beyond the camera view.
		root.position = _player_position + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		if bool(_cfg.get("river", false)) and absf(root.position.x) < 5.2:
			root.position.x = -6.2 if _player_position.x < 0.0 else 6.2
		_stage.add_child(root)
		var body_mesh := SphereMesh.new()
		body_mesh.radius = 0.34 * size
		body_mesh.height = 0.58 * size
		_animal_part(root, body_mesh, coat, Vector3(0.0, 0.46 * size, 0.0), Vector3(2.15 if kind == "crocodile" else (1.7 if kind == "wild_boar" else 1.55), 0.72 if kind == "crocodile" else (1.08 if kind == "wild_boar" else 0.9), 0.88 if kind == "crocodile" else (0.92 if kind == "wild_boar" else 1.0)))
		if kind == "deer" or species == "Indian giant squirrel":
			# Small coat markings make familiar woodland animals easier to recognise.
			for mark_index in range(8):
				var spot := SphereMesh.new()
				spot.radius = 0.045 * size
				spot.height = 0.025 * size
				var spot_angle := float(mark_index) * TAU / 8.0
				var spot_node := _animal_part(root, spot, Color(0.92, 0.84, 0.68), Vector3(cos(spot_angle) * 0.22 * size, 0.58 * size, sin(spot_angle) * 0.25 * size))
				spot_node.scale = Vector3(1.0, 0.5, 1.0)
		elif kind == "tiger":
			for stripe_index in range(5):
				var stripe := CapsuleMesh.new()
				stripe.radius = 0.025 * size
				stripe.height = 0.28 * size
				var stripe_node := _animal_part(root, stripe, Color(0.12, 0.075, 0.035), Vector3((-0.28 + float(stripe_index) * 0.14) * size, 0.53 * size, 0.28 * size))
				stripe_node.rotation_degrees.x = 72.0
		elif kind == "cat":
			for spot_index in range(7):
				var rosette := SphereMesh.new()
				rosette.radius = 0.035 * size
				rosette.height = 0.025 * size
				_animal_part(root, rosette, Color(0.22, 0.14, 0.07), Vector3(rng.randf_range(-0.3, 0.3) * size, rng.randf_range(0.38, 0.62) * size, 0.3 * size))
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.2 * size
		head_mesh.height = 0.3 * size
		_animal_part(root, head_mesh, coat.lightened(0.1), Vector3(0.48 * size, 0.82 * size, 0.02), Vector3.ONE)

		elif kind in ["snake", "python"]:
			for segment_index in range(5):
				var segment := SphereMesh.new()
				segment.radius = (0.17 if kind == "python" else 0.12) * size
				segment.height = segment.radius * 1.5
				var offset := float(segment_index) * 0.28 * size
				_animal_part(root, segment, coat.darkened(float(segment_index) * 0.025), Vector3(-0.55 * size + offset, 0.24 * size, sin(float(segment_index) * 0.8) * 0.13 * size), Vector3(1.55, 0.7, 1.0))
			if species == "Spectacled Cobra":
				var hood := SphereMesh.new()
				hood.radius = 0.28 * size
				hood.height = 0.42 * size
				_animal_part(root, hood, coat.lightened(0.12), Vector3(0.5 * size, 0.42 * size, 0.0), Vector3(0.5, 1.0, 1.3))
		elif kind == "scorpion":
			for claw_side in [-1.0, 1.0]:
				var claw := SphereMesh.new()
				claw.radius = 0.13 * size
				claw.height = 0.12 * size
				_animal_part(root, claw, coat.lightened(0.1), Vector3(0.48 * size, 0.34 * size, claw_side * 0.28 * size), Vector3(1.4, 0.8, 1.0))
				var arm := CapsuleMesh.new()
				arm.radius = 0.045 * size
				arm.height = 0.42 * size
				var arm_node := _animal_part(root, arm, coat.darkened(0.1), Vector3(0.34 * size, 0.31 * size, claw_side * 0.22 * size))
				arm_node.rotation_degrees.x = claw_side * 55.0
			for tail_index in range(4):
				var tail_segment := SphereMesh.new()
				tail_segment.radius = (0.09 - float(tail_index) * 0.012) * size
				tail_segment.height = tail_segment.radius * 1.5
				_animal_part(root, tail_segment, coat.darkened(0.18), Vector3((-0.35 - float(tail_index) * 0.16) * size, (0.34 + float(tail_index) * 0.12) * size, 0.0))
		elif kind == "snail":
			var shell := SphereMesh.new()
			shell.radius = 0.2 * size
			shell.height = 0.3 * size
			_animal_part(root, shell, Color(0.42, 0.24, 0.12), Vector3(-0.05 * size, 0.48 * size, 0.0), Vector3(1.0, 1.0, 0.85))
			for feeler_side in [-1.0, 1.0]:
				var feeler := CylinderMesh.new()
				feeler.top_radius = 0.012 * size
				feeler.bottom_radius = 0.018 * size
				feeler.height = 0.18 * size
				_animal_part(root, feeler, coat.darkened(0.15), Vector3(0.25 * size, 0.55 * size, feeler_side * 0.07 * size))
		elif kind == "crocodile":
			var snout := BoxMesh.new()
			snout.size = Vector3(0.62 * size, 0.18 * size, 0.34 * size)
			_animal_part(root, snout, coat.darkened(0.12), Vector3(0.78 * size, 0.62 * size, 0.0))
			var croc_tail := CapsuleMesh.new()
			croc_tail.radius = 0.14 * size
			croc_tail.height = 1.55 * size
			var croc_tail_node := _animal_part(root, croc_tail, coat.darkened(0.1), Vector3(-0.78 * size, 0.43 * size, 0.0))
			croc_tail_node.rotation_degrees.z = 90.0
			for side in [-1.0, 1.0]:
				var eye := SphereMesh.new()
				eye.radius = 0.07 * size
				eye.height = 0.07 * size
				_animal_part(root, eye, Color("d6c36c"), Vector3(0.55 * size, 0.85 * size, side * 0.18 * size))
				var leg := CapsuleMesh.new()
				leg.radius = 0.065 * size
				leg.height = 0.34 * size
				_animal_part(root, leg, coat.darkened(0.18), Vector3(-0.12 * size, 0.18 * size, side * 0.34 * size))
			for scale_index in range(6):
				var scale_plate := PrismMesh.new()
				scale_plate.size = Vector3(0.12 * size, 0.1 * size, 0.1 * size)
				_animal_part(root, scale_plate, coat.lightened(0.08), Vector3((-0.34 + float(scale_index) * 0.14) * size, 0.78 * size, 0.0))
		var wing_nodes: Array[MeshInstance3D] = []
		if kind in ["bird", "peacock", "hornbill", "owl", "raptor"]:
			var beak := PrismMesh.new()
			beak.size = Vector3(0.16 * size, 0.11 * size, 0.2 * size)
			_animal_part(root, beak, Color(0.92, 0.62, 0.16), Vector3(0.52 * size, 0.72 * size, 0.02))
			for side in [-1.0, 1.0]:
				var wing := SphereMesh.new()
				wing.radius = 0.22 * size
				wing.height = 0.09 * size
				var wing_node := _animal_part(root, wing, coat.darkened(0.16), Vector3(-0.02 * size, 0.55 * size, side * 0.23 * size), Vector3(1.0, 0.42, 1.25))
				wing_nodes.append(wing_node)
			if kind == "peacock":
				var train := SphereMesh.new()
				train.radius = 0.42 * size
				train.height = 0.08 * size
				_animal_part(root, train, Color(0.08, 0.42, 0.34), Vector3(-0.52 * size, 0.68 * size, 0.0), Vector3(1.8, 0.25, 1.0))
			if kind == "hornbill":
				var casque := SphereMesh.new()
				casque.radius = 0.13 * size
				casque.height = 0.1 * size
				_animal_part(root, casque, Color(0.92, 0.68, 0.18), Vector3(0.36 * size, 0.91 * size, 0.0))
		elif kind in ["turtle", "porcupine"]:
			var shell := SphereMesh.new()
			shell.radius = 0.31 * size
			shell.height = 0.23 * size
			_animal_part(root, shell, Color(0.18, 0.25, 0.14) if kind == "turtle" else Color(0.2, 0.16, 0.12), Vector3(-0.02 * size, 0.68 * size, 0.0), Vector3(1.25, 0.75, 1.0))
			if kind == "porcupine":
				for spine in range(7):
					var quill := CapsuleMesh.new()
					quill.radius = 0.025 * size
					quill.height = 0.3 * size
					var q := _animal_part(root, quill, Color(0.88, 0.78, 0.58), Vector3((-0.34 + float(spine) * 0.1) * size, 0.9 * size, 0.0))
					q.rotation_degrees.z = -38.0
		elif kind in ["butterfly", "moth", "dragonfly", "firefly"]:
			for side in [-1.0, 1.0]:
				var wing := SphereMesh.new()
				wing.radius = (0.23 if kind != "dragonfly" else 0.3) * size
				wing.height = 0.035 * size
				var wing_node := _animal_part(root, wing, coat.lightened(0.2), Vector3(0.0, 0.72 * size, side * 0.22 * size), Vector3(1.3, 0.4, 1.0))
				wing_nodes.append(wing_node)
		else:
			for side in [-1.0, 1.0]:
				var leg_mesh := CapsuleMesh.new()
				leg_mesh.radius = 0.05 * size
				leg_mesh.height = 0.34 * size
				_animal_part(root, leg_mesh, coat.darkened(0.15), Vector3(-0.08 * size, 0.18 * size, side * 0.2 * size))
			var tail_mesh := CapsuleMesh.new()
			tail_mesh.radius = 0.035 * size
			tail_mesh.height = 0.38 * size
			_animal_part(root, tail_mesh, coat.darkened(0.12), Vector3(-0.44 * size, 0.52 * size, 0.0))
			if kind in ["deer", "antelope", "bovid"]:
				for side in [-1.0, 1.0]:
					var horn := CapsuleMesh.new()
					horn.radius = 0.035 * size
					horn.height = 0.42 * size
					var horn_node := _animal_part(root, horn, Color(0.82, 0.72, 0.48), Vector3(0.32 * size, 1.02 * size, side * 0.12 * size))
					horn_node.rotation_degrees.z = -22.0
			if kind in ["cat", "tiger", "lion", "fox", "canid", "bear"]:
				for side in [-1.0, 1.0]:
					var ear := SphereMesh.new()
					ear.radius = 0.09 * size
					ear.height = 0.14 * size
					_animal_part(root, ear, coat.darkened(0.12), Vector3(0.28 * size, 0.94 * size, side * 0.14 * size))
			if kind == "lion":
				var mane := SphereMesh.new()
				mane.radius = 0.34 * size
				mane.height = 0.48 * size
				_animal_part(root, mane, Color(0.38, 0.2, 0.08), Vector3(0.22 * size, 0.7 * size, 0.0), Vector3(0.75, 1.0, 1.0))
		# Predator species are peaceful observation-only inhabitants. They do not
		# chase, approach, damage or attack the player or other animals.
		if kind in ["bird", "peacock", "hornbill", "owl", "raptor"]:
			# Birds perch above the ground, then make gentle short flights.
			root.position.y = rng.randf_range(1.8, 4.0)
			for side in [-1.0, 1.0]:
				var eye := SphereMesh.new()
				eye.radius = 0.035 * size
				eye.height = 0.035 * size
				_animal_part(root, eye, Color(0.025, 0.025, 0.02), Vector3(0.43 * size, 0.79 * size, side * 0.105 * size))
			var tail_feather := CapsuleMesh.new()
			tail_feather.radius = 0.035 * size
			tail_feather.height = 0.5 * size
			var tail_node := _animal_part(root, tail_feather, coat.darkened(0.12), Vector3(-0.46 * size, 0.54 * size, 0.0))
			tail_node.rotation_degrees.z = 72.0
		var wander := Vector3(rng.randf_range(-0.12, 0.12), 0.0, rng.randf_range(-0.12, 0.12))
		var creature_health := 1
		if scene_id.begins_with("s"):
			if kind == "crocodile":
				creature_health = mini(4, 2 + int((survival_level - 1) / 7))
			elif kind == "wild_boar":
				creature_health = 2
		_animal_roots.append({"node": root, "base": root.position, "phase": rng.randf() * TAU, "wander": wander, "kind": kind, "species": species, "home": root.position, "wings": wing_nodes, "health": creature_health})
		_visible_animal_names.append(species)
func _animal_part(parent: Node3D, mesh: Mesh, colour: Color, position_value: Vector3, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = position_value
	part.scale = scale_value
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.88
	part.material_override = material
	parent.add_child(part)
	return part


func _update_episode_environment(delta: float) -> void:
	_episode_elapsed += delta
	# One story follows three simulated days. The 24-hour cycle repeats each hour,
	# allowing dawn, afternoon, cold night and sunrise to appear without a fixed script.
	var day_fraction := fposmod(_episode_elapsed, 3600.0) / 3600.0
	_day_hour = day_fraction * 24.0
	_is_night = _day_hour < 5.5 or _day_hour >= 18.5
	_is_cold = _is_night or _weather_state == "cold_wind" or current == "mountain"
	var day_light := 1.0
	if _day_hour < 5.5 or _day_hour >= 20.0:
		day_light = 0.16
	elif _day_hour < 7.0 or _day_hour >= 18.5:
		day_light = 0.42
	elif _day_hour < 9.0 or _day_hour >= 16.5:
		day_light = 0.78
	var night_colour := Color(0.035, 0.065, 0.12)
	var sky_colour: Color = night_colour.lerp(_cfg.get("sky", Color(0.5, 0.7, 0.8)), day_light)
	_env.background_color = sky_colour
	_sun.light_energy = float(_cfg.get("light", 1.0)) * day_light
	_env.ambient_light_energy = maxf(0.12, _base_ambient * day_light)
	if _weather_timer <= 0.0:
		_weather_timer = randf_range(38.0, 115.0)
		
		var roll := randf()
		if roll < 0.22:
			_weather_state = "clear"
		elif roll < 0.38:
			_weather_state = "mist"
		elif roll < 0.58:
			_weather_state = "drizzle"
		elif roll < 0.78:
			_weather_state = "rain"
		elif roll < 0.91:
			_weather_state = "heavy_rain"
		else:
			_weather_state = "cold_wind"
		if current == "storm" and roll > 0.22:
			_weather_state = "heavy_rain"
	_weather_timer -= delta
	var raining := _weather_state in ["drizzle", "rain", "heavy_rain"]
	if is_instance_valid(_rain_particles):
		_rain_particles.emitting = raining
		_rain_particles.amount = 120 if _weather_state == "drizzle" else (250 if _weather_state == "rain" else 420)
		_rain_particles.initial_velocity_min = 7.0 if _weather_state == "drizzle" else 13.0
		_rain_particles.initial_velocity_max = 9.0 if _weather_state == "drizzle" else (16.0 if _weather_state == "rain" else 20.0)
	for material in _water_materials:
		if is_instance_valid(material):
			var fast_flow := _weather_state == "heavy_rain" or _weather_state == "cold_wind"
			material.set_shader_parameter("flow_speed", 3.2 if fast_flow else (1.7 if raining else 1.0))
			material.set_shader_parameter("wave_strength", 0.22 if fast_flow else (0.13 if raining else 0.07))
	if is_instance_valid(_cold_breath):
		_cold_breath.emitting = _is_cold
		if is_instance_valid(_avatar_rig):
			_cold_breath.position = _avatar_rig.position + Vector3(0.0, 1.72, 0.34)
	var fire_allowed := _is_night and _is_cold and not raining and _weather_state != "cold_wind"
	if is_instance_valid(_campfire_root):
		_campfire_root.visible = fire_allowed
	if is_instance_valid(_campfire_light):
		_campfire_light.light_energy = 1.4 + absf(sin(_world_time * 7.0)) * 0.55 if fire_allowed else 0.0
	for i in range(_campfire_flames.size()):
		var flame := _campfire_flames[i]
		if is_instance_valid(flame):
			flame.scale.y = 1.1 + absf(sin(_world_time * (8.0 + float(i)) + float(i))) * 0.45
	for entry in _animal_roots:
		var animal: Node3D = entry["node"]
		if is_instance_valid(animal):
			var base: Vector3 = entry["base"]
			var phase: float = float(entry["phase"])
			var wander: Vector3 = entry["wander"]
			var kind: String = String(entry["kind"])
			animal.position.y = base.y + absf(sin(_world_time * (2.2 if kind in ["bird", "peacock", "butterfly", "moth", "dragonfly", "firefly"] else 1.1) + phase)) * (0.07 if kind in ["bird", "peacock", "butterfly", "moth", "dragonfly", "firefly"] else 0.035)
			if kind in ["crocodile", "wild_boar"] and String(_scene_info.get("scene_id", "")).begins_with("s"):
				var toward_player := _player_position - animal.position
				var threat_distance := toward_player.length()
				if threat_distance > 3.4:
					animal.position += toward_player.normalized() * delta * 0.42
				elif _wildlife_attack_cooldown <= 0.0:
					var incoming_damage := mini(36, 20 + int((GameManager.get_survival_level() - 1) * 1.5))
					_apply_guardian_damage(incoming_damage)
					_wildlife_attack_cooldown = maxf(1.5, 2.8 - float(GameManager.get_survival_level() - 1) * 0.04)
				animal.rotation.y = lerp_angle(animal.rotation.y, atan2(toward_player.x, toward_player.z), delta * 2.5)
				continue
			animal.position.x += wander.x * delta
			animal.position.z += wander.z * delta
			var home: Vector3 = entry["home"]
			var is_flying := kind in ["bird", "peacock", "hornbill", "owl", "raptor", "butterfly", "moth", "dragonfly"]
			if Vector2(animal.position.x - home.x, animal.position.z - home.z).length() > (3.8 if is_flying else 2.0):
				entry["wander"] = -wander
			animal.rotation.y += delta * (0.16 if is_flying else 0.06) * sin(_world_time * 0.42 + phase)
			var wings: Array = entry.get("wings", [])
			for wing_index in range(wings.size()):
				var wing_node: MeshInstance3D = wings[wing_index]
				if is_instance_valid(wing_node):
					var flap := sin(_world_time * (10.0 if kind in ["bird", "peacock", "hornbill", "owl", "raptor"] else 13.0) + phase)
					wing_node.rotation.x = flap * (0.48 if kind in ["bird", "peacock", "hornbill", "owl", "raptor"] else 0.7) * (-1.0 if wing_index == 0 else 1.0)


func _update_wildlife_threat(delta: float) -> void:
	# The fixed landing hub is a protected no-combat area. Wildlife and hostile
	# encounters begin only after the player leaves its visible perimeter.
	if is_in_safe_lobby():
		if _wildlife_threat_state != "clear":
			_wildlife_threat_state = "clear"
			wildlife_threat_state_changed.emit("clear", "", 999.0)
		return
	# Threats use behaviour and distance, not an artificial countdown.
	var closest_distance := 999.0
	var closest_species := ""
	var closest_node: Node3D = null
	var is_human_threat := false
	for entry in _animal_roots:
		if not _is_dangerous_wildlife(entry):
			continue
		var animal := entry.get("node") as Node3D
		if not is_instance_valid(animal):
			continue
		var distance := _player_position.distance_to(animal.position)
		if distance < closest_distance:
			closest_distance = distance
			closest_species = String(entry.get("species", "dangerous wildlife"))
			closest_node = animal
	for entry in _bandit_nodes:
		var hostile_actor := entry.get("node") as Node3D
		if not is_instance_valid(hostile_actor):
			continue
		var hostile_distance := _player_position.distance_to(hostile_actor.position)
		if hostile_distance < closest_distance:
			closest_distance = hostile_distance
			closest_species = "Hostile person: " + String(entry.get("name", "intruder"))
			closest_node = hostile_actor
			is_human_threat = true
	var next_state := "clear"
	if closest_distance <= 2.6:
		next_state = "attack"
	elif closest_distance <= 6.5:
		next_state = "charging"
	elif closest_distance <= 12.0:
		next_state = "stalking"
	elif closest_distance <= 20.0:
		next_state = "alert"
	if closest_node != null and next_state in ["stalking", "charging"] and _has_cover_from(closest_node.position):
		next_state = "alert"
	if next_state != _wildlife_threat_state:
		_wildlife_threat_state = next_state
		if next_state == "clear":
			wildlife_threat_state_changed.emit("clear", "", closest_distance)
			if is_instance_valid(_niharika_rig):
				_niharika_rig.apply_scene_action("listen")
		else:
			wildlife_threat_state_changed.emit(next_state, closest_species, closest_distance)
			if closest_species.to_lower().contains("snake") or closest_species.to_lower().contains("python"):
				impact_sound_requested.emit("snake_hiss")
			if is_instance_valid(_niharika_rig):
				_niharika_rig.apply_scene_action("warning")
	if next_state == "clear" or closest_node == null:
		return
	if not is_human_threat and next_state in ["stalking", "charging"] and closest_distance > 2.6:
		var to_player := _player_position - closest_node.position
		var approach_speed := 0.42 if next_state == "stalking" else 1.15
		closest_node.position += to_player.normalized() * delta * approach_speed
		closest_node.rotation.y = atan2(to_player.x, to_player.z)
	if next_state == "attack" and not is_human_threat and _wildlife_attack_cooldown <= 0.0:
		_wildlife_attack_cooldown = 2.1
		var urgent_context := String(_scene_info.get("text", "")).to_lower()
		urgent_context += " " + String(_scene_info.get("header", "")).to_lower()
		var urgent_delivery := urgent_context.contains("hospital") or urgent_context.contains("patient") or urgent_context.contains("medicine") or urgent_context.contains("deliver") or urgent_context.contains("delivery") or urgent_context.contains("rescue")
		if ProceduralSurvivalWorld.nagini_rescue_eligible(_survival_health, urgent_delivery, _survival_health <= 12, _nagini_rescue_cooldown <= 0.0):
			_nagini_rescue_cooldown = 300.0
			ProceduralSurvivalWorld.spawn_nagini(_stage, _player_position + Vector3(2.2, 0.0, 1.8))
			_guardian_shield_timer = maxf(_guardian_shield_timer, 5.0)
			combat_event.emit("Nagini has appeared because this is a critical emergency. She can protect you briefly, but the hospital or delivery objective still has to be completed.", "nagini_arrive")
			return
		# Niharika stays beside the player in solo and team missions and helps reduce close-attack damage.
		var damage := 8 if is_instance_valid(_niharika_rig) else 14
		if closest_species.to_lower().contains("snake") or closest_species.to_lower().contains("python"):
			impact_sound_requested.emit("snake_bite")
		elif closest_species.to_lower().contains("scorpion"):
			impact_sound_requested.emit("scorpion_sting")
		else:
			impact_sound_requested.emit("wildlife_attack")
		_apply_guardian_damage(damage)


func _build_cityscape(rng: RandomNumberGenerator) -> void:
	# Shared building kits keep every generated city consistent and varied.
	var road := BoxMesh.new()
	road.size = Vector3(18.0, 0.08, 100000.0 if _endless_roaming else 84.0)
	_mi(road, Color(0.075, 0.085, 0.1), Vector3.ZERO)
	for lane_x in [-1.4, 1.4]:
		var lane := BoxMesh.new()
		lane.size = Vector3(0.12, 0.1, 100000.0 if _endless_roaming else 84.0)
		_mi(lane, Color(0.92, 0.76, 0.34), Vector3(lane_x, 0.07, 0.0))
	# The streamed district below is the city building catalogue.
	# A second row of buildings here used to overlap it and added no new mission value.
	_build_ranger_station()
	_build_vehicle_workshop()
	for lamp_z in range(-32, 40, 16):
		var pole := CylinderMesh.new()
		pole.top_radius = 0.07
		pole.bottom_radius = 0.1
		pole.height = 5.0
		_mi(pole, Color(0.16, 0.18, 0.2), Vector3(-7.5, 2.5, float(lamp_z)))
		var lamp := SphereMesh.new()
		lamp.radius = 0.28
		lamp.height = 0.28
		_mi(lamp, Color(1.0, 0.82, 0.48), Vector3(-7.5, 5.0, float(lamp_z)))

	# Only the nearby 3 x 3 city blocks are rendered. The district shifts as
	# the player travels, while every building keeps a coordinate-stable mission.
	# Keep city building identities stable across missions and app restarts so
	# each physical shop keeps the same saved shelves when its district streams.
	_city_district_seed = ProceduralAssetSeeds.seed_for("city", "nightrift_city_district", "persistent_buildings")
	_city_district_center = Vector2i(999999, 999999)
	var city_life := ProceduralCityLife.new()
	city_life.name = "CityLife"
	_stage.add_child(city_life)


func _ensure_city_district(force: bool = false) -> void:
	if current != "city" or _stage == null or _inside_building:
		return
	var center_block := Vector2i(
		floori(_player_position.x / ProceduralCityDistrict.BLOCK_SPACING),
		floori(_player_position.z / ProceduralCityDistrict.BLOCK_SPACING)
	)
	if not force and center_block == _city_district_center:
		return
	if is_instance_valid(_city_district_root):
		_city_district_root.queue_free()
	_city_district_root = Node3D.new()
	_city_district_root.name = "ActiveCityDistrict"
	_stage.add_child(_city_district_root)
	for index in range(_building_collision_obstacles.size() - 1, -1, -1):
		if bool(_building_collision_obstacles[index].get("district", false)):
			_building_collision_obstacles.remove_at(index)
	var district_entries := ProceduralCityDistrict.build(_city_district_root, _city_district_seed, 2, center_block.x, center_block.y)
	for entry in district_entries:
		var building: Dictionary = entry
		var building_id := String(building.get("building_id", ""))
		if not _city_completed_buildings.has(building_id):
			var saved_mission := GameManager.get_city_building_mission(building_id)
			if not saved_mission.is_empty():
				_city_completed_buildings[building_id] = saved_mission
		if _city_completed_buildings.has(building_id):
			building["mission"] = _city_completed_buildings[building_id].duplicate(true)
		_building_collision_obstacles.append(building)
	_city_district_center = center_block


func get_nearby_shop_directory() -> Array[Dictionary]:
	var shops: Array[Dictionary] = []
	if current != "city":
		return shops
	for building in _building_collision_obstacles:
		var kind := String(building.get("building_type", ""))
		if not NightriftEconomy.SHOP_STOCK_POOLS.has(kind) or not building.has("entrance"):
			continue
		var entrance: Vector3 = building["entrance"]
		var distance := Vector2(_player_position.x - entrance.x, _player_position.z - entrance.z).length()
		if distance > 220.0:
			continue
		shops.append({
			"building_id":String(building.get("building_id", "")),
			"name":String(building.get("name", kind.replace("_", " ").capitalize())),
			"building_type":kind,
			"distance":int(round(distance)),
			"direction":_relative_direction_to(entrance)
		})
	shops.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("distance", 99999.0)) < float(b.get("distance", 99999.0))
	)
	if shops.size() > 8:
		shops.resize(8)
	return shops


# Stock belongs to a physical building and survives district streaming.
func get_active_shop_stock() -> Array[Dictionary]:
	var stock: Array[Dictionary] = []
	if not _inside_building or _active_building_data.is_empty():
		return stock
	var kind := String(_active_building_data.get("building_type", ""))
	if not NightriftEconomy.SHOP_STOCK_POOLS.has(kind):
		return stock
	var building_id := String(_active_building_data.get("building_id", ""))
	if building_id.is_empty():
		building_id = "%s|%d" % [kind, int(_active_building_data.get("generation_seed", 1))]
	if not _city_shop_stock_by_id.has(building_id):
		var persisted_stock := GameManager.get_city_shop_stock(building_id)
		if not persisted_stock.is_empty():
			_city_shop_stock_by_id[building_id] = persisted_stock
		else:
			var seed_value := int(_active_building_data.get("generation_seed", _active_building_data.get("seed", 1)))
			var generated := NightriftEconomy.generated_shop_stock(kind, seed_value, 0, 12)
			var saved_items: Dictionary = {}
			for entry in generated:
				var item_id := String(entry.get("id", ""))
				if item_id.is_empty():
					continue
				if saved_items.has(item_id):
					var combined: Dictionary = saved_items[item_id]
					combined["quantity"] = int(combined.get("quantity", 0)) + int(entry.get("quantity", 0))
					saved_items[item_id] = combined
				else:
					saved_items[item_id] = entry.duplicate(true)
			_city_shop_stock_by_id[building_id] = saved_items
			GameManager.save_city_shop_stock(building_id, saved_items)
	var shelf_data: Dictionary = _city_shop_stock_by_id.get(building_id, {}).duplicate(true)
	var normalized_unique_stock := false
	for stock_id in shelf_data:
		var stock_item: Dictionary = shelf_data[stock_id]
		var stock_definition := NightriftEconomy.shop_item(String(stock_id))
		if bool(stock_definition.get("unique", false)) and int(stock_item.get("quantity", 0)) > 1:
			stock_item["quantity"] = 1
			shelf_data[stock_id] = stock_item
			normalized_unique_stock = true
	if normalized_unique_stock and GameManager.save_city_shop_stock(building_id, shelf_data):
		_city_shop_stock_by_id[building_id] = shelf_data
	var guaranteed_tools: Array[String] = []
	match kind:
		"ranger_lodge":
			guaranteed_tools = ["ranger_sidearm", "ranger_carbine", "ranger_shotgun", "guardian_pulse_launcher", "ranger_bow", "rescue_net_launcher"]
		"police":
			guaranteed_tools = ["ranger_sidearm", "ranger_carbine", "ranger_shotgun", "guardian_pulse_launcher"]
		"fire":
			guaranteed_tools = ["ranger_shotgun", "guardian_pulse_launcher", "rescue_net_launcher"]
		"workshop", "warehouse":
			guaranteed_tools = ["ranger_carbine", "rescue_net_launcher"]
	var existing_shelves: Dictionary = _city_shop_stock_by_id.get(building_id, {}).duplicate(true)
	var added_guaranteed_tool := false
	for tool_id in guaranteed_tools:
		if not existing_shelves.has(tool_id):
			var tool_item := NightriftEconomy.shop_item(tool_id)
			if not tool_item.is_empty():
				tool_item["quantity"] = 1
				tool_item["guaranteed_stock"] = true
				existing_shelves[tool_id] = tool_item
				added_guaranteed_tool = true
	if added_guaranteed_tool and GameManager.save_city_shop_stock(building_id, existing_shelves):
		_city_shop_stock_by_id[building_id] = existing_shelves
	var mission_run_id := String(_scene_info.get("mission_run_id", ""))
	if not mission_run_id.is_empty() and GameManager.get_mission_supply_shop_id(mission_run_id).is_empty():
		var mission_stock: Dictionary = _city_shop_stock_by_id.get(building_id, {}).duplicate(true)
		for required_id in NightriftEconomy.mission_supply_requirements(_scene_info):
			var existing_item: Dictionary = mission_stock.get(required_id, {})
			if int(existing_item.get("quantity", 0)) <= 0:
				var required_item := NightriftEconomy.shop_item(required_id)
				if not required_item.is_empty():
					required_item["quantity"] = 2
					required_item["mission_required"] = true
					mission_stock[required_id] = required_item
		if GameManager.save_city_shop_stock(building_id, mission_stock):
			_city_shop_stock_by_id[building_id] = mission_stock
			GameManager.set_mission_supply_shop_id(mission_run_id, building_id)
	var saved: Dictionary = _city_shop_stock_by_id[building_id]
	for item_id in saved:
		var entry: Dictionary = saved[item_id].duplicate(true)
		if int(entry.get("quantity", 0)) > 0:
			stock.append(entry)
	return stock

func has_active_shop_stock(item_id: String, quantity: int = 1) -> bool:
	if quantity <= 0 or not _inside_building:
		return false
	for entry in get_active_shop_stock():
		if String(entry.get("id", "")) == item_id:
			return int(entry.get("quantity", 0)) >= quantity
	return false


func consume_active_shop_stock(item_id: String, quantity: int = 1) -> bool:
	if not has_active_shop_stock(item_id, quantity):
		return false
	var building_id := String(_active_building_data.get("building_id", ""))
	if building_id.is_empty():
		building_id = "%s|%d" % [String(_active_building_data.get("building_type", "")), int(_active_building_data.get("generation_seed", 1))]
	var saved: Dictionary = _city_shop_stock_by_id.get(building_id, {})
	if not saved.has(item_id):
		return false
	var item: Dictionary = saved[item_id]
	var previous_quantity := int(item.get("quantity", 0))
	item["quantity"] = maxi(0, previous_quantity - quantity)
	saved[item_id] = item
	if not GameManager.save_city_shop_stock(building_id, saved):
		item["quantity"] = previous_quantity
		saved[item_id] = item
		return false
	_city_shop_stock_by_id[building_id] = saved
	return true


func restore_active_shop_stock(item_id: String, quantity: int = 1) -> bool:
	if quantity <= 0 or not _inside_building:
		return false
	var building_id := String(_active_building_data.get("building_id", ""))
	if building_id.is_empty():
		building_id = "%s|%d" % [String(_active_building_data.get("building_type", "")), int(_active_building_data.get("generation_seed", 1))]
	var saved: Dictionary = _city_shop_stock_by_id.get(building_id, {})
	if not saved.has(item_id):
		return false
	var item: Dictionary = saved[item_id]
	item["quantity"] = int(item.get("quantity", 0)) + quantity
	saved[item_id] = item
	if not GameManager.save_city_shop_stock(building_id, saved):
		return false
	_city_shop_stock_by_id[building_id] = saved
	return true


func _build_vehicle_workshop() -> void:
	# An open service bay beside the city vehicle yard.
	var pad := BoxMesh.new()
	pad.size = Vector3(13.0, 0.22, 10.0)
	_mi(pad, Color(0.28, 0.3, 0.29), VEHICLE_WORKSHOP_POSITION + Vector3(0.0, 0.11, 0.0))
	var canopy := BoxMesh.new()
	canopy.size = Vector3(12.0, 0.35, 8.5)
	_mi(canopy, Color(0.16, 0.25, 0.3), VEHICLE_WORKSHOP_POSITION + Vector3(0.0, 4.1, 0.0))
	for x_side in [-1.0, 1.0]:
		for z_side in [-1.0, 1.0]:
			var post := BoxMesh.new()
			post.size = Vector3(0.32, 4.0, 0.32)
			_mi(post, Color(0.2, 0.23, 0.24), VEHICLE_WORKSHOP_POSITION + Vector3(x_side * 5.5, 2.0, z_side * 3.8))
	var sign := BoxMesh.new()
	sign.size = Vector3(5.0, 0.9, 0.18)
	_mi(sign, Color(0.12, 0.32, 0.24), VEHICLE_WORKSHOP_POSITION + Vector3(0.0, 3.2, -4.25))
	var tool_cabinet := BoxMesh.new()
	tool_cabinet.size = Vector3(1.6, 1.7, 0.75)
	_mi(tool_cabinet, Color(0.42, 0.24, 0.12), VEHICLE_WORKSHOP_POSITION + Vector3(-4.2, 0.85, 2.5))


func _build_ranger_station() -> void:
	# A low public ranger station with a genuinely open doorway and a safe interior.
	var centre := Vector3(16.0, 0.0, 0.0)
	var wall_colour := Color(0.34, 0.39, 0.36)
	var trim_colour := Color(0.16, 0.22, 0.2)
	var floor := BoxMesh.new()
	floor.size = Vector3(12.0, 0.3, 12.0)
	_mi(floor, Color(0.28, 0.3, 0.28), centre + Vector3(0.0, 0.15, 0.0))
	var back_wall := BoxMesh.new()
	back_wall.size = Vector3(12.0, 6.0, 0.5)
	_mi(back_wall, wall_colour, centre + Vector3(0.0, 3.0, 5.75))
	for side in [-1.0, 1.0]:
		var side_wall := BoxMesh.new()
		side_wall.size = Vector3(0.5, 6.0, 12.0)
		_mi(side_wall, wall_colour, centre + Vector3(side * 5.75, 3.0, 0.0))
	for side in [-1.0, 1.0]:
		var front_wall := BoxMesh.new()
		front_wall.size = Vector3(4.4, 6.0, 0.5)
		_mi(front_wall, wall_colour, centre + Vector3(side * 3.8, 3.0, -5.75))
	var lintel := BoxMesh.new()
	lintel.size = Vector3(3.2, 1.2, 0.5)
	_mi(lintel, wall_colour, centre + Vector3(0.0, 5.4, -5.75))
	var roof := BoxMesh.new()
	roof.size = Vector3(12.5, 0.4, 12.5)
	_mi(roof, trim_colour, centre + Vector3(0.0, 6.2, 0.0))
	for side in [-1.0, 1.0]:
		var pillar := BoxMesh.new()
		pillar.size = Vector3(0.32, 5.0, 0.42)
		_mi(pillar, trim_colour, centre + Vector3(side * 1.72, 2.5, -5.9))
	var sign_panel := BoxMesh.new()
	sign_panel.size = Vector3(3.0, 0.72, 0.12)
	_mi(sign_panel, Color(0.12, 0.24, 0.19), centre + Vector3(0.0, 4.55, -6.08))
	_building_collision_obstacles.append({"position":centre + Vector3(0.0, 3.0, 0.0),"radius":6.7,"entrance":centre + Vector3(0.0, 0.0, -6.0),"name":"Ranger Station"})


func _build_ranger_station_interior() -> void:
	if is_instance_valid(_interior_root):
		return
	_interior_root = Node3D.new()
	_interior_root.name = "RangerStationInterior"
	_interior_root.position = Vector3(0.0, 0.0, -600.0)
	_stage.add_child(_interior_root)
	var floor := BoxMesh.new()
	floor.size = Vector3(16.0, 0.25, 13.0)
	_add_endless_mesh(_interior_root, floor, Color(0.36, 0.31, 0.24), Vector3(0.0, -0.13, 0.0))
	var ceiling := BoxMesh.new()
	ceiling.size = Vector3(16.0, 0.25, 13.0)
	_add_endless_mesh(_interior_root, ceiling, Color(0.28, 0.31, 0.29), Vector3(0.0, 4.15, 0.0))
	for side in [-1.0, 1.0]:
		var side_wall := BoxMesh.new()
		side_wall.size = Vector3(0.25, 4.2, 13.0)
		_add_endless_mesh(_interior_root, side_wall, Color(0.52, 0.5, 0.42), Vector3(side * 7.9, 2.0, 0.0))
	var back_wall := BoxMesh.new()
	back_wall.size = Vector3(16.0, 4.2, 0.25)
	_add_endless_mesh(_interior_root, back_wall, Color(0.52, 0.5, 0.42), Vector3(0.0, 2.0, -6.35))
	for side in [-1.0, 1.0]:
		var front_wall := BoxMesh.new()
		front_wall.size = Vector3(5.9, 4.2, 0.25)
		_add_endless_mesh(_interior_root, front_wall, Color(0.52, 0.5, 0.42), Vector3(side * 5.0, 2.0, 6.35))
	var doorway_header := BoxMesh.new()
	doorway_header.size = Vector3(4.2, 0.45, 0.25)
	_add_endless_mesh(_interior_root, doorway_header, Color(0.28, 0.32, 0.29), Vector3(0.0, 3.85, 6.35))
	var desk := BoxMesh.new()
	desk.size = Vector3(3.2, 0.18, 1.3)
	_add_endless_mesh(_interior_root, desk, Color(0.24, 0.15, 0.09), Vector3(3.9, 1.0, -3.6))
	var desk_leg := BoxMesh.new()
	desk_leg.size = Vector3(0.18, 1.0, 0.18)
	for x_side in [-1.0, 1.0]:
		for z_side in [-1.0, 1.0]:
			_add_endless_mesh(_interior_root, desk_leg, Color(0.16, 0.11, 0.07), Vector3(3.9 + x_side * 1.35, 0.5, -3.6 + z_side * 0.5))
	var bed := BoxMesh.new()
	bed.size = Vector3(3.2, 0.55, 1.5)
	_add_endless_mesh(_interior_root, bed, Color(0.28, 0.38, 0.46), Vector3(-4.0, 0.38, -3.5))
	var shelf := BoxMesh.new()
	shelf.size = Vector3(2.4, 2.2, 0.5)
	_add_endless_mesh(_interior_root, shelf, Color(0.22, 0.16, 0.1), Vector3(-6.3, 1.1, 1.0))
	var cabinet := BoxMesh.new()
	cabinet.size = Vector3(1.5, 1.4, 0.7)
	_add_endless_mesh(_interior_root, cabinet, Color(0.3, 0.34, 0.3), Vector3(5.7, 0.7, 1.4))
	var first_aid := BoxMesh.new()
	first_aid.size = Vector3(0.55, 0.42, 0.3)
	_add_endless_mesh(_interior_root, first_aid, Color(0.78, 0.82, 0.76), Vector3(5.7, 1.62, 1.4))
	var supply_case := BoxMesh.new()
	supply_case.size = Vector3(0.9, 0.55, 0.7)
	_add_endless_mesh(_interior_root, supply_case, Color(0.18, 0.32, 0.22), Vector3(-5.7, 0.45, 1.0))
	var workbench := BoxMesh.new()
	workbench.size = Vector3(2.6, 0.85, 1.35)
	_add_endless_mesh(_interior_root, workbench, Color(0.25, 0.19, 0.12), Vector3(0.0, 0.43, -1.0))
	var workbench_top := BoxMesh.new()
	workbench_top.size = Vector3(2.8, 0.14, 1.5)
	_add_endless_mesh(_interior_root, workbench_top, Color(0.48, 0.36, 0.22), Vector3(0.0, 0.92, -1.0))
	var tool_case := BoxMesh.new()
	tool_case.size = Vector3(0.7, 0.28, 0.42)
	_add_endless_mesh(_interior_root, tool_case, Color(0.16, 0.24, 0.28), Vector3(-0.45, 1.13, -1.0))
	var light := OmniLight3D.new()
	light.position = Vector3(0.0, 3.6, 0.0)
	light.light_color = Color(1.0, 0.84, 0.58)
	light.light_energy = 1.2
	light.omni_range = 12.0
	_interior_root.add_child(light)
	_interior_exit_position = _interior_root.position + Vector3(0.0, 0.0, 5.1)


func use_building_door() -> Dictionary:
	if _inside_building:
		if not is_instance_valid(_interior_root):
			_inside_building = false
			_player_position = _building_return_position
			_active_building_data.clear()
			_active_building_obstacle_index = -1
			_active_building_cover_obstacles.clear()
			_sync_avatar()
			return {"success":false,"message":"The building interior was unavailable. You have been returned outside."}
		var was_generic_building := not _active_building_data.is_empty()
		_inside_building = false
		_player_position = _building_return_position
		if was_generic_building:
			_interior_root.queue_free()
			_interior_root = null
			_active_building_data.clear()
		_active_building_obstacle_index = -1
		_active_building_service_position = Vector3.ZERO
		_active_building_cover_obstacles.clear()
		_sync_avatar()
		_impact_cooldown = 1.0
		return {"success":true,"inside":false,"message":"You are back outside the building."}
	var nearest_index := -1
	var nearest_distance := 999.0
	for index in range(_building_collision_obstacles.size()):
		var obstacle: Dictionary = _building_collision_obstacles[index]
		if not obstacle.has("entrance"):
			continue
		var entrance: Vector3 = obstacle["entrance"]
		var distance := Vector2(_player_position.x - entrance.x, _player_position.z - entrance.z).length()
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_index = index
	if nearest_index < 0 or nearest_distance > 8.0:
		return {"success":false,"message":"Move closer to the entrance of a marked city building."}
	var selected: Dictionary = _building_collision_obstacles[nearest_index]
	_building_return_position = _player_position
	_active_building_obstacle_index = nearest_index
	if String(selected.get("name", "")) == "Ranger Station":
		_active_building_data.clear()
		_active_building_obstacle_index = -1
		_active_building_service_position = Vector3.ZERO
		_active_building_cover_obstacles.clear()
		_build_ranger_station_interior()
		_player_position = _interior_root.position + Vector3(0.0, 0.0, 3.8)
		_inside_building = true
		_sync_avatar()
		_was_in_water = false
		_water_exposure_time = 0.0
		_water_damage_timer = 0.0
		return {"success":true,"inside":true,"message":"You entered the Ranger Station. The room has a mission desk, resting bed, supply locker, first-aid cabinet and an ammunition workbench. Approach a facility to use it."}
	_active_building_data = selected.duplicate(true)
	_build_generic_building_interior(_active_building_data)
	_inside_building = true
	_player_position = _interior_root.position + Vector3(0.0, 0.0, -float(_active_building_data.get("depth", 10.0)) * 0.5 + 2.0)
	_sync_avatar()
	_was_in_water = false
	_water_exposure_time = 0.0
	_water_damage_timer = 0.0
	var mission_data: Dictionary = _active_building_data.get("mission", {})
	var building_name := String(_active_building_data.get("name", "Building"))
	var objective := String(mission_data.get("objective", "Complete the marked building task."))
	var mission_status := "Building side mission: " + String(mission_data.get("title", "Building task")) + ". " + objective + " Move toward the marked object or person and use the announced building action."
	if bool(mission_data.get("completed", false)):
		mission_status = "This building's side mission has already been completed. The interior remains available, but the reward cannot be claimed again."
	elif String(mission_data.get("kind", "")) == "rescue" and int(mission_data.get("rescue_stage", 0)) == 1:
		mission_status = "The rescue has started. Guide the person to the front entrance and confirm the safe hand-off."
	return {"success":true,"inside":true,"message":"You entered " + building_name + ". " + mission_status + " Interior furniture and mission props are created only while this building is active."}


func _build_generic_building_interior(building_data: Dictionary) -> void:
	if is_instance_valid(_interior_root):
		_interior_root.queue_free()
	_interior_root = Node3D.new()
	_interior_root.name = "ActiveBuildingInterior"
	_interior_root.position = Vector3(0.0, 0.0, -1000.0)
	_stage.add_child(_interior_root)
	var width := clampf(float(building_data.get("width", 10.0)), 8.0, 14.0)
	var depth := clampf(float(building_data.get("depth", 10.0)), 8.0, 14.0)
	var wall := Color(0.48, 0.46, 0.4)
	var floor := BoxMesh.new()
	floor.size = Vector3(width, 0.24, depth)
	_add_endless_mesh(_interior_root, floor, Color(0.31, 0.29, 0.25), Vector3(0.0, -0.12, 0.0))
	var rear_wall := BoxMesh.new()
	rear_wall.size = Vector3(width, 3.4, 0.22)
	_add_endless_mesh(_interior_root, rear_wall, wall, Vector3(0.0, 1.7, depth * 0.5))
	for side in [-1.0, 1.0]:
		var side_wall := BoxMesh.new()
		side_wall.size = Vector3(0.22, 3.4, depth)
		_add_endless_mesh(_interior_root, side_wall, wall, Vector3(side * width * 0.5, 1.7, 0.0))
		var front_segment := BoxMesh.new()
		front_segment.size = Vector3(width * 0.32, 3.4, 0.22)
		_add_endless_mesh(_interior_root, front_segment, wall, Vector3(side * width * 0.34, 1.7, -depth * 0.5))
	var ceiling := BoxMesh.new()
	ceiling.size = Vector3(width, 0.2, depth)
	_add_endless_mesh(_interior_root, ceiling, Color(0.28, 0.3, 0.29), Vector3(0.0, 3.45, 0.0))
	_active_building_cover_obstacles.clear()
	# A split interior wall creates a front service room and a rear mission room,
	# with a wide central doorway so the route remains easy to navigate.
	for side in [-1.0, 1.0]:
		var room_partition := BoxMesh.new()
		room_partition.size = Vector3(width * 0.28, 2.65, 0.18)
		_add_endless_mesh(_interior_root, room_partition, wall.darkened(0.08), Vector3(side * width * 0.36, 1.32, 0.0))
		_active_building_cover_obstacles.append({"position":_interior_root.position + Vector3(side * width * 0.36, 0.0, 0.0),"radius":width * 0.14})
	var room_header := BoxMesh.new()
	room_header.size = Vector3(width * 0.28, 0.18, 0.22)
	_add_endless_mesh(_interior_root, room_header, wall.darkened(0.12), Vector3(0.0, 2.72, 0.0))
	var building_type := String(building_data.get("building_type", "home"))
	var building_seed := int(building_data.get("generation_seed", building_data.get("seed", 1)))
	var inventory: Dictionary = building_data.get("inventory", {})
	if NightriftEconomy.SHOP_STOCK_POOLS.has(building_type):
		var generated_stock := NightriftEconomy.generated_shop_stock(building_type, building_seed, 0, 9)
		var display_items: Array[Dictionary] = []
		var display_units := 0
		for stock_entry in generated_stock:
			display_items.append({"item":String(stock_entry.get("name", stock_entry.get("id", "supply"))),"visual_id":String(stock_entry.get("id", "supply")),"quantity":int(stock_entry.get("quantity", 1))})
			display_units += int(stock_entry.get("quantity", 1))
		inventory = {"category":building_type,"items":display_items,"total_units":display_units,"stock_template_id":NightriftEconomy.SHOP_STOCK_TEMPLATE_ID}
	var stock_props := ProceduralInventoryProps.build_display(_interior_root, inventory, Vector3(-width * 0.28, 0.0, 0.35), 4)
	for stock_prop in stock_props:
		_active_building_cover_obstacles.append({"position":_interior_root.position + stock_prop.position,"radius":0.42})
	var furniture_set: Array = ProceduralBuildingFurnisher.generate_layout(building_type, width, depth, building_seed)
	for furniture in furniture_set:
		if String(furniture.get("item", "")) == "checkout_counter":
			_active_building_data["shop_counter_position"] = _interior_root.position + furniture.get("position", Vector3.ZERO)
			_active_building_data["shop_template_id"] = "nightrift_city_shop_v2"
			_active_building_data["shop_layout_variant"] = int(furniture.get("shop_layout_variant", 0))
			break
	for furniture in furniture_set:
		var furniture_prop := ProceduralInventoryProps.create_item_prop(String(furniture.get("item", "supply")), furniture.get("position", Vector3.ZERO))
		_interior_root.add_child(furniture_prop)
		var furniture_radius := 0.72
		if String(furniture.get("item", "")) in ["sofa", "bed", "stretcher", "kitchen counter", "kitchen_counter"]:
			furniture_radius = 0.95
		_active_building_cover_obstacles.append({"position":_interior_root.position + furniture_prop.position,"radius":furniture_radius})
	var mission_data: Dictionary = building_data.get("mission", {})
	var mission_kind := String(mission_data.get("kind", "collect"))
	var rescue_stage := int(mission_data.get("rescue_stage", 0))
	var objective_local := Vector3(0.0, 0.0, depth * 0.25)
	var handoff_stage := int(mission_data.get("stage", 0)) == 1 or (mission_kind == "rescue" and rescue_stage == 1)
	if handoff_stage:
		objective_local = Vector3(0.0, 0.0, -depth * 0.5 + 1.6)
	_active_building_service_position = _interior_root.position + objective_local
	if not bool(mission_data.get("completed", false)):
		if mission_kind == "rescue":
			_build_building_survivor(_interior_root, objective_local)
			var survivor_node := _interior_root.get_node_or_null("WaitingForRescue")
			if rescue_stage == 1 and survivor_node != null:
				survivor_node.name = "PersonReadyForSafeHandoff"
		else:
			var mission_item := String(mission_data.get("item", "supply crate"))
			var mission_prop := ProceduralInventoryProps.create_item_prop(mission_item, objective_local, 1.15)
			mission_prop.name = "BuildingMissionObjective"
			_interior_root.add_child(mission_prop)
	var marker := SphereMesh.new()
	marker.radius = 0.16
	marker.height = 0.32
	var marker_node := _add_endless_mesh(_interior_root, marker, Color(1.0, 0.72, 0.12), objective_local + Vector3(0.0, 1.8, 0.0))
	marker_node.name = "BuildingMissionMarker"
	var light := OmniLight3D.new()
	light.position = Vector3(0.0, 3.0, 0.0)
	light.light_color = Color(1.0, 0.86, 0.66)
	light.light_energy = 0.8
	light.omni_range = 10.0
	_interior_root.add_child(light)


func _build_building_survivor(parent: Node3D, at: Vector3) -> void:
	var survivor := Node3D.new()
	survivor.name = "WaitingForRescue"
	survivor.position = at
	parent.add_child(survivor)
	var body := CapsuleMesh.new()
	body.radius = 0.28
	body.height = 1.25
	_add_endless_mesh(survivor, body, Color(0.24, 0.38, 0.62), Vector3(0.0, 0.78, 0.0))
	var head := SphereMesh.new()
	head.radius = 0.24
	head.height = 0.42
	_add_endless_mesh(survivor, head, Color(0.68, 0.49, 0.34), Vector3(0.0, 1.55, 0.0))


func is_inside_building() -> bool:
	return _inside_building


func _nearest_station_service() -> String:
	if not _inside_building or not is_instance_valid(_interior_root):
		return ""
	if not _active_building_data.is_empty():
		if _active_building_data.has("shop_counter_position"):
			var counter_position: Vector3 = _active_building_data["shop_counter_position"]
			var counter_distance := Vector2(_player_position.x - counter_position.x, _player_position.z - counter_position.z).length()
			if counter_distance <= 3.8:
				return "shop_counter"
		var mission_data: Dictionary = _active_building_data.get("mission", {})
		if bool(mission_data.get("completed", false)):
			return ""
		var objective_distance := Vector2(_player_position.x - _active_building_service_position.x, _player_position.z - _active_building_service_position.z).length()
		if objective_distance > 4.2:
			return ""
		if String(mission_data.get("kind", "")) == "rescue":
			return "building_handoff" if int(mission_data.get("rescue_stage", 0)) == 1 else "building_rescue"
		return "building_delivery" if int(mission_data.get("stage", 0)) == 1 else "building_task"
	var services := [
		{"id":"mission_board","position":Vector3(3.9, 0.0, -3.6)},
		{"id":"rest","position":Vector3(-4.0, 0.0, -3.5)},
		{"id":"first_aid","position":Vector3(5.7, 0.0, 1.4)},
		{"id":"supplies","position":Vector3(-5.7, 0.0, 1.0)},
		{"id":"workbench","position":Vector3(0.0, 0.0, -1.0)}
	]
	var nearest_id := ""
	var nearest_distance := 3.4
	for service in services:
		var point: Vector3 = _interior_root.position + service["position"]
		var distance := Vector2(_player_position.x - point.x, _player_position.z - point.z).length()
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest_id = String(service["id"])
	return nearest_id


func perform_station_service(service_id: String) -> Dictionary:
	if not _inside_building:
		return {"success":false,"message":"Enter the building before using its services."}
	if not _active_building_data.is_empty() and service_id in ["building_task", "building_rescue", "building_handoff", "building_delivery"]:
		return _complete_active_building_mission(service_id)
	if _nearest_station_service() != service_id:
		return {"success":false,"message":"Move closer to the matching shop counter or building service point."}
	match service_id:
		"shop_counter":
			return {"success":true,"open_shop":true,"message":"You reached the checkout counter. Review the supplies and confirm your purchase here."}
		"first_aid":
			if _station_medkit_used:
				return {"success":false,"message":"The station first-aid kit has already been used during this field operation."}
			if _survival_health >= SURVIVAL_MAX_HEALTH:
				return {"success":false,"message":"Your health is already full. Save the first-aid kit for an injury."}
			_station_medkit_used = true
			_survival_health = mini(SURVIVAL_MAX_HEALTH, _survival_health + 35)
			survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
			return {"success":true,"message":"You used the station first-aid kit. Up to 35 health points restored. The kit is now empty for this field operation."}
		"rest":
			return rest_at_safe_camp()
		"supplies":
			if _station_supplies_claimed:
				return {"success":false,"message":"The station supply locker has already been collected during this field operation."}
			_station_supplies_claimed = true
			_food_count += 1
			_water_count += 1
			return {"success":true,"message":"You collected one food portion and one sealed clean-water flask from the station locker. These supplies can be used later for recovery."}
		"mission_board":
			var mission_name := String(_scene_info.get("header", "Current field operation")).strip_edges()
			var objective := String(_scene_info.get("objective", "Follow the marked route and complete the field operation.")).strip_edges()
			var available_building_missions := 0
			for building_entry in _building_collision_obstacles:
				var building_mission: Dictionary = building_entry.get("mission", {})
				if not building_mission.is_empty() and not bool(building_mission.get("completed", false)):
					available_building_missions += 1
			return {"success":true,"message":"Ranger Station mission board. " + mission_name + ". Main objective: " + objective + " There are " + str(available_building_missions) + " available building side missions in the currently loaded city area. Enter a nearby building to start its rescue, pickup or recovery task. The board is a briefing only and does not automatically complete missions."}
		"workbench":
			if _owned_weapons.is_empty() or _selected_weapon.is_empty():
				return {"success":false,"message":"Collect and equip a ranger weapon before using the ammunition workbench."}
			if _recovered_supply_count <= 0:
				return {"success":false,"message":"Ammunition crafting requires one recovered supply crate. Find and collect a supply crate during a field operation first."}
			_recovered_supply_count -= 1
			_weapon_ammo += 12
			_save_rescue_tool_loadout()
			return {"success":true,"message":"You used one recovered supply crate at the workbench to prepare 12 charges for " + _selected_weapon + ". Charges now available: " + str(_weapon_ammo) + ". Recovered supply crates remaining: " + str(_recovered_supply_count) + "."}
	return {"success":false,"message":"That station service is not available."}


func _complete_active_building_mission(service_id: String) -> Dictionary:
	if _active_building_data.is_empty():
		return {"success":false,"message":"There is no active building mission here."}
	var mission_data: Dictionary = _active_building_data.get("mission", {})
	if bool(mission_data.get("completed", false)):
		return {"success":false,"message":"This building mission has already been completed."}
	if _nearest_station_service() != service_id:
		return {"success":false,"message":"Move closer to the marked person or mission object inside the building."}
	var mission_kind := String(mission_data.get("kind", "collect"))
	if mission_kind == "rescue" and int(mission_data.get("rescue_stage", 0)) == 0:
		mission_data["rescue_stage"] = 1
		mission_data["objective"] = "Guide the rescued person to the front entrance and confirm the safe hand-off."
		_active_building_data["mission"] = mission_data
		var exit_local := Vector3(0.0, 0.0, -float(_active_building_data.get("depth", 10.0)) * 0.5 + 1.6)
		_active_building_service_position = _interior_root.position + exit_local
		var rescued_person := _interior_root.get_node_or_null("WaitingForRescue") as Node3D
		if is_instance_valid(rescued_person):
			rescued_person.name = "PersonReadyForSafeHandoff"
			var escort_tween := create_tween()
			escort_tween.tween_property(rescued_person, "position", exit_local, 1.0)
		if _active_building_obstacle_index >= 0 and _active_building_obstacle_index < _building_collision_obstacles.size():
			var rescue_building: Dictionary = _building_collision_obstacles[_active_building_obstacle_index]
			rescue_building["mission"] = mission_data.duplicate(true)
			_building_collision_obstacles[_active_building_obstacle_index] = rescue_building
		var rescue_building_id := String(_active_building_data.get("building_id", ""))
		if not rescue_building_id.is_empty():
			_city_completed_buildings[rescue_building_id] = mission_data.duplicate(true)
			GameManager.save_city_building_mission(rescue_building_id, mission_data)
		return {"success":true,"message":"You reached the person and completed the rescue contact. The person is now ready to leave with you. Guide them to the front entrance and use Confirm Safe Handoff to finish this building mission."}
	if mission_kind == "rescue" and int(mission_data.get("rescue_stage", 0)) == 1 and service_id != "building_handoff":
		return {"success":false,"message":"Take the rescued person to the front entrance and confirm the safe hand-off."}
	if mission_kind != "rescue" and int(mission_data.get("stage", 0)) == 0:
		mission_data["stage"] = 1
		match mission_kind:
			"repair":
				mission_data["objective"] = "The repair task is complete. Return to the front entrance and confirm the equipment hand-off."
			"evidence":
				mission_data["objective"] = "The protected record is secured. Return to the front entrance and confirm the evidence hand-off."
			"medical":
				mission_data["objective"] = "The medical supplies are secured. Return to the front entrance and confirm the medic hand-off."
			_:
				mission_data["objective"] = "The requested supplies are collected. Return to the front entrance and confirm the safe hand-off."
		_active_building_data["mission"] = mission_data
		var delivery_local := Vector3(0.0, 0.0, -float(_active_building_data.get("depth", 10.0)) * 0.5 + 1.6)
		_active_building_service_position = _interior_root.position + delivery_local
		var recovered_prop := _interior_root.get_node_or_null("BuildingMissionObjective") as Node3D
		if is_instance_valid(recovered_prop):
			recovered_prop.position = delivery_local
		var delivery_marker := _interior_root.get_node_or_null("BuildingMissionMarker") as Node3D
		if is_instance_valid(delivery_marker):
			delivery_marker.position = delivery_local + Vector3(0.0, 1.8, 0.0)
		if _active_building_obstacle_index >= 0 and _active_building_obstacle_index < _building_collision_obstacles.size():
			var delivery_building: Dictionary = _building_collision_obstacles[_active_building_obstacle_index]
			delivery_building["mission"] = mission_data.duplicate(true)
			_building_collision_obstacles[_active_building_obstacle_index] = delivery_building
		var delivery_building_id := String(_active_building_data.get("building_id", ""))
		if not delivery_building_id.is_empty():
			_city_completed_buildings[delivery_building_id] = mission_data.duplicate(true)
			GameManager.save_city_building_mission(delivery_building_id, mission_data)
		var task_message := "You collected the marked supplies."
		match mission_kind:
			"repair":
				task_message = "You completed the marked repair task."
			"evidence":
				task_message = "You secured the marked record."
			"medical":
				task_message = "You secured the marked medical supplies."
		return {"success":true,"message":task_message + " Return to the front entrance and use Confirm Item Handoff to finish the building mission."}
	if mission_kind != "rescue" and int(mission_data.get("stage", 0)) == 1 and service_id != "building_delivery":
		return {"success":false,"message":"Return to the front entrance and confirm the hand-off to finish this building mission."}
	var mission_title := String(mission_data.get("title", "Building side mission"))
	var building_name := String(_active_building_data.get("name", "Building"))
	var reward_message := "One recovered supply crate was added to your supplies."
	var cash_reward := 150
	match mission_kind:
		"rescue":
			_recovered_supply_count += 1
			cash_reward = 220
			GameManager.add_karma(12, "Completed a city building rescue")
		"medical":
			_survival_health = mini(SURVIVAL_MAX_HEALTH, _survival_health + 30)
			survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
			reward_message = "Up to 30 health points were restored."
			cash_reward = 190
			GameManager.add_karma(12, "Recovered emergency medical supplies")
		"collect":
			_food_count += 1
			_water_count += 1
			_recovered_supply_count += 1
			reward_message = "One food portion, one clean-water flask and one recovered supply crate were added."
			cash_reward = NightriftEconomy.SUPPLY_COLLECTION_REWARD
			GameManager.add_karma(12, "Recovered city emergency supplies")
		"evidence", "recover", "repair":
			_recovered_supply_count += 1
			cash_reward = NightriftEconomy.RECOVERY_TASK_REWARD
			GameManager.add_karma(12, "Completed a city recovery task")
		_:
			_recovered_supply_count += 1
			cash_reward = NightriftEconomy.BUILDING_TASK_REWARD
			GameManager.add_karma(8, "Completed a city building task")
	# City building operations are the city-side credit source. The building mission
	# is marked complete below, so this payout cannot be claimed twice from this building.
	var wallet_before_reward := GameManager.wallet_cash
	var credits_earned := GameManager.add_wallet_cash(cash_reward)
	if credits_earned > 0 and not GameManager.save_game():
		GameManager.wallet_cash = wallet_before_reward
		credits_earned = 0
	mission_data["completed"] = true
	_active_building_data["mission"] = mission_data
	if _active_building_obstacle_index >= 0 and _active_building_obstacle_index < _building_collision_obstacles.size():
		var updated_building: Dictionary = _building_collision_obstacles[_active_building_obstacle_index]
		updated_building["mission"] = mission_data.duplicate(true)
		_building_collision_obstacles[_active_building_obstacle_index] = updated_building
	var completed_building_id := String(_active_building_data.get("building_id", ""))
	if not completed_building_id.is_empty():
		_city_completed_buildings[completed_building_id] = mission_data.duplicate(true)
		GameManager.save_city_building_mission(completed_building_id, mission_data)
	var credit_message := " Earned " + str(credits_earned) + " NIGHTRIFT Credits." if credits_earned > 0 else " No credits were added because the wallet limit was reached or the save could not be completed."
	return {"success":true,"message":mission_title + " completed in " + building_name + ". The objective is recorded. " + reward_message + credit_message + " Return outside when ready."}


func _build_vehicle_fleet() -> void:
	if _stage == null:
		return
	_boarded_vehicle = null
	_boarded_vehicle_kind = ""
	if is_instance_valid(_avatar_rig):
		_avatar_rig.visible = true
	_vehicle_roots.clear()
	_aircraft_pass_active = false
	_vehicle_audio_cooldown = 0.0
	_last_vehicle_nearby_name = ""
	var fleet := [
		{"name":"Ranger 4x4 Jeep","kind":"jeep","colour":Color(0.18,0.34,0.22),"position":Vector3(-16.0,0.0,8.0)},
		{"name":"Forest Patrol SUV","kind":"suv","colour":Color(0.18,0.24,0.32),"position":Vector3(28.0,0.0,8.0)},
		{"name":"Wildlife Rescue Ambulance","kind":"van","colour":Color(0.82,0.84,0.78),"position":Vector3(-18.0,0.0,-8.0)},
		{"name":"Supply Pickup Truck","kind":"pickup","colour":Color(0.56,0.34,0.16),"position":Vector3(28.0,0.0,-8.0)},
		{"name":"Fire Response Truck","kind":"truck","colour":Color(0.68,0.12,0.08),"position":Vector3(-21.0,0.0,15.0)},
		{"name":"Mobile Command Van","kind":"van","colour":Color(0.16,0.3,0.46),"position":Vector3(21.0,0.0,15.0)},
		{"name":"All-terrain Quad Bike","kind":"atv","colour":Color(0.76,0.48,0.12),"position":Vector3(-22.0,0.0,-16.0)},
		{"name":"Forest Dirt Bike","kind":"bike","colour":Color(0.72,0.18,0.1),"position":Vector3(22.0,0.0,-16.0)},
		{"name":"Ranger Tractor","kind":"tractor","colour":Color(0.28,0.48,0.16),"position":Vector3(-12.0,0.0,21.0)},
		{"name":"Field Shuttle Bus","kind":"bus","colour":Color(0.72,0.62,0.24),"position":Vector3(12.0,0.0,21.0)},
		{"name":"River Rescue Boat","kind":"boat","colour":Color(0.12,0.38,0.62),"position":Vector3(-4.0,0.0,-17.0)},
		{"name":"Amphibious Ranger Carrier","kind":"amphibious","colour":Color(0.22,0.42,0.32),"position":Vector3(4.0,0.0,-17.0)},
		{"name":"Electric Forest Buggy","kind":"buggy","colour":Color(0.18,0.58,0.46),"position":Vector3(-6.0,0.0,24.0)},
		{"name":"Mountain Rescue Snowmobile","kind":"snowmobile","colour":Color(0.82,0.34,0.12),"position":Vector3(6.0,0.0,24.0)},
		{"name":"Tracked Rescue Crawler","kind":"crawler","colour":Color(0.32,0.34,0.28),"position":Vector3(0.0,0.0,26.0)}
	]
	# Use the seeded expansion catalogue for the first nine everyday fleet slots.
	# Existing rescue, utility and heavy-response vehicles remain available after them.
	var vehicle_seed := ProceduralAssetSeeds.seed_for(current, String(_scene_info.get("scene_id", "world")), "vehicle_fleet")
	var vehicle_labels := {
		"veltrix_sedan":"Veltrix Sedan",
		"aureon_grand_tourer":"Aureon Grand Tourer",
		"terraforge_4x4":"Terraforge 4x4",
		"northstar_electric_suv":"Northstar Electric SUV",
		"raptorline_sport":"Raptorline Sport",
		"trailhawk_motorcycle":"Trailhawk Adventure Motorcycle",
		"voltwing_streetbike":"Voltwing Electric Streetbike",
		"riverfox_boat":"Riverfox Rescue Boat",
		"canopy_utility_rover":"Canopy Utility Rover"
	}
	var class_to_handling := {
		"premium_sedan":"jeep",
		"luxury_sedan":"jeep",
		"offroad_suv":"suv",
		"electric_suv":"suv",
		"sports_car":"jeep",
		"adventure_motorcycle":"bike",
		"electric_motorcycle":"bike",
		"rescue_boat":"boat",
		"utility_vehicle":"buggy"
	}
	for variant_index in range(mini(9, fleet.size())):
		var variant: Dictionary = WorldExpansionLibrary.vehicle_for(vehicle_seed, variant_index)
		var vehicle_item: Dictionary = fleet[variant_index]
		var template_id := String(variant.get("id", ""))
		var vehicle_class := String(variant.get("class", ""))
		vehicle_item["name"] = String(vehicle_labels.get(template_id, "Ranger Vehicle"))
		vehicle_item["kind"] = String(class_to_handling.get(vehicle_class, vehicle_item.get("kind", "jeep")))
		vehicle_item["template_id"] = template_id
		vehicle_item["vehicle_class"] = vehicle_class
		vehicle_item["paint_variant"] = int(variant.get("paint_variant", 0))
		vehicle_item["colour"] = Color.from_hsv(float(vehicle_item["paint_variant"]) / 12.0, 0.58, 0.82)
		fleet[variant_index] = vehicle_item
	for item in fleet:
		var root := Node3D.new()
		root.name = String(item.name).replace(" ", "_")
		root.position = item.position
		_stage.add_child(root)
		_make_vehicle_model(root, String(item.kind), item.colour)
		_vehicle_roots.append({"node":root,"name":String(item.name),"kind":String(item.kind),"template_id":String(item.get("template_id", "")),"vehicle_class":String(item.get("vehicle_class", "")),"paint_variant":int(item.get("paint_variant", -1)),"condition":VEHICLE_MAX_CONDITION,"home_position":item.position})
	# An aircraft makes periodic passes above the canopy; it is not a static prop.
	_aircraft_root = Node3D.new()
	_aircraft_root.name = "Ranger_Rescue_Aircraft"
	_stage.add_child(_aircraft_root)
	_make_aircraft_model(_aircraft_root)
	_aircraft_root.position = Vector3(-72.0, 27.0, -24.0)
	_aircraft_pass_timer = 12.0


func _make_vehicle_model(root: Node3D, kind: String, colour: Color) -> void:
	var body_size := Vector3(2.7,0.72,4.2)
	if kind in ["van","truck","bus","amphibious","crawler"]:
		body_size = Vector3(2.8,1.45,5.2 if kind != "bus" else 7.0)
	elif kind == "atv":
		body_size = Vector3(1.8,0.52,2.4)
	elif kind == "bike":
		body_size = Vector3(0.7,0.55,2.5)
	var body := BoxMesh.new()
	body.size = body_size
	var body_node := MeshInstance3D.new()
	body_node.mesh = body
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = colour
	body_mat.metallic = 0.28
	body_node.material_override = body_mat
	body_node.position.y = 0.78 if kind not in ["atv","bike"] else 0.56
	root.add_child(body_node)
	if kind not in ["van","truck","bus"]:
		var cabin := BoxMesh.new()
		cabin.size = Vector3(body_size.x * 0.82,0.9,body_size.z * 0.42)
		var cabin_node := MeshInstance3D.new()
		cabin_node.mesh = cabin
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color(0.12,0.22,0.28)
		glass.metallic = 0.35
		cabin_node.material_override = glass
		cabin_node.position = Vector3(0.0,1.52,-0.25)
		root.add_child(cabin_node)
	var wheel_positions := []
	if kind == "boat":
		wheel_positions = []
	elif kind == "bike":
		wheel_positions = [Vector3(0.0,0.38,-0.92),Vector3(0.0,0.38,0.92)]
	else:
		var half_x := 1.05 if kind != "atv" else 0.72
		var half_z := body_size.z * 0.34
		wheel_positions = [Vector3(-half_x,0.42,-half_z),Vector3(half_x,0.42,-half_z),Vector3(-half_x,0.42,half_z),Vector3(half_x,0.42,half_z)]
	for wheel_pos in wheel_positions:
		var wheel := CylinderMesh.new()
		wheel.top_radius = 0.42 if kind != "bike" else 0.34
		wheel.bottom_radius = wheel.top_radius
		wheel.height = 0.22
		var wheel_node := MeshInstance3D.new()
		wheel_node.mesh = wheel
		wheel_node.position = wheel_pos
		wheel_node.rotation.z = PI * 0.5
		var rubber := StandardMaterial3D.new()
		rubber.albedo_color = Color(0.035,0.04,0.04)
		wheel_node.material_override = rubber
		root.add_child(wheel_node)
	if kind in ["snowmobile","crawler"]:
		for side in [-1.0, 1.0]:
			var track_mesh := BoxMesh.new()
			track_mesh.size = Vector3(0.28, 0.42, body_size.z * 0.82)
			var track_node := MeshInstance3D.new()
			track_node.mesh = track_mesh
			track_node.position = Vector3(side * 1.0, 0.34, 0.0)
			var track_material := StandardMaterial3D.new()
			track_material.albedo_color = Color(0.045, 0.05, 0.05)
			track_node.material_override = track_material
			root.add_child(track_node)
	if kind == "boat":
		var bow := SphereMesh.new()
		bow.radius = 0.8
		bow.height = 1.0
		var bow_node := MeshInstance3D.new()
		bow_node.mesh = bow
		bow_node.scale = Vector3(1.35, 0.42, 1.75)
		bow_node.position = Vector3(0.0, 0.52, -1.8)
		bow_node.material_override = body_mat
		root.add_child(bow_node)
	if kind in ["jeep","suv","van","truck","amphibious","crawler"]:
		var beacon := BoxMesh.new()
		beacon.size = Vector3(0.62,0.12,0.22)
		var beacon_node := MeshInstance3D.new()
		beacon_node.mesh = beacon
		beacon_node.position = Vector3(0.0,2.1,0.0)
		var beacon_mat := StandardMaterial3D.new()
		beacon_mat.albedo_color = Color(0.92,0.16,0.08) if kind in ["truck","van"] else Color(0.94,0.78,0.2)
		beacon_mat.emission_enabled = true
		beacon_mat.emission = beacon_mat.albedo_color * 0.35
		beacon_node.material_override = beacon_mat
		root.add_child(beacon_node)


func _make_aircraft_model(root: Node3D, track_for_overhead: bool = true) -> void:
	var propeller_target: Array[Node3D] = _aircraft_propellers if track_for_overhead else _free_vehicle_propellers
	propeller_target.clear()
	root.rotation.y = PI * 0.5
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.78,0.82,0.84)
	metal.metallic = 0.52
	var fuselage := CylinderMesh.new()
	fuselage.top_radius = 0.34
	fuselage.bottom_radius = 0.48
	fuselage.height = 5.2
	var fuselage_node := MeshInstance3D.new()
	fuselage_node.mesh = fuselage
	fuselage_node.rotation.x = PI * 0.5
	fuselage_node.material_override = metal
	root.add_child(fuselage_node)
	var wing := BoxMesh.new()
	wing.size = Vector3(10.5,0.12,0.18)
	var wing_node := MeshInstance3D.new()
	wing_node.mesh = wing
	wing_node.position.y = 0.05
	wing_node.material_override = metal
	root.add_child(wing_node)
	var tail_plane := BoxMesh.new()
	tail_plane.size = Vector3(2.2,0.12,0.16)
	var tail_plane_node := MeshInstance3D.new()
	tail_plane_node.mesh = tail_plane
	tail_plane_node.position = Vector3(0.0,0.18,-2.18)
	tail_plane_node.material_override = metal
	root.add_child(tail_plane_node)
	var tail_fin := BoxMesh.new()
	tail_fin.size = Vector3(0.14,0.9,0.18)
	var tail_fin_node := MeshInstance3D.new()
	tail_fin_node.mesh = tail_fin
	tail_fin_node.position = Vector3(0.0,0.52,-2.18)
	tail_fin_node.material_override = metal
	root.add_child(tail_fin_node)
	var engine := CylinderMesh.new()
	engine.top_radius = 0.22
	engine.bottom_radius = 0.22
	engine.height = 0.8
	for side in [-1.0,1.0]:
		var engine_node := MeshInstance3D.new()
		engine_node.mesh = engine
		engine_node.position = Vector3(side * 2.6,-0.12,0.0)
		engine_node.rotation.x = PI * 0.5
		engine_node.material_override = metal
		root.add_child(engine_node)
		var propeller := Node3D.new()
		propeller.position = Vector3(side * 3.05,-0.12,0.0)
		root.add_child(propeller)
		for blade_rotation in [0.0, PI * 0.5]:
			var blade := BoxMesh.new()
			blade.size = Vector3(0.08,1.35,0.12)
			var blade_node := MeshInstance3D.new()
			blade_node.mesh = blade
			blade_node.rotation.x = blade_rotation
			blade_node.material_override = metal
			propeller.add_child(blade_node)
		propeller_target.append(propeller)


func _update_vehicle_activity(delta: float) -> void:
	_vehicle_audio_cooldown = maxf(0.0, _vehicle_audio_cooldown - delta)
	if is_instance_valid(_aircraft_root):
		_aircraft_pass_timer -= delta
		if _aircraft_pass_timer <= 0.0:
			for propeller in _aircraft_propellers:
				if is_instance_valid(propeller):
					propeller.rotate_object_local(Vector3.RIGHT, delta * 22.0)
			if not _aircraft_pass_active:
				_aircraft_pass_active = true
				vehicle_sound_requested.emit("vehicle_aircraft")
				vehicle_nearby_changed.emit("Rescue aircraft flying overhead", 0.0)
			_aircraft_root.position.x += delta * 9.0
			if _aircraft_root.position.x > 76.0:
				_aircraft_root.position = Vector3(-76.0, randf_range(23.0,31.0), randf_range(-32.0,32.0))
				_aircraft_pass_timer = 42.0
				_aircraft_pass_active = false
			else:
				_aircraft_root.position.z += delta * 0.8
		else:
			_aircraft_root.position.x = -76.0
	var nearest_vehicle := 999.0
	var nearest_name := ""
	var nearest_kind := "jeep"
	for entry in _vehicle_roots:
		var vehicle := entry.get("node") as Node3D
		if is_instance_valid(vehicle):
			var distance := _player_position.distance_to(vehicle.position)
			if distance < nearest_vehicle:
				nearest_vehicle = distance
				nearest_name = String(entry.get("name", "Ranger vehicle"))
				nearest_kind = String(entry.get("kind", "jeep"))
	if nearest_vehicle <= 8.0 and not nearest_name.is_empty() and nearest_name != _last_vehicle_nearby_name:
		_last_vehicle_nearby_name = nearest_name
		vehicle_nearby_changed.emit(nearest_name, nearest_vehicle)
	elif nearest_vehicle > 10.0:
		_last_vehicle_nearby_name = ""
	if nearest_vehicle < 7.0 and _vehicle_audio_cooldown <= 0.0:
		_vehicle_audio_cooldown = 8.0
		var sound_kind := "vehicle_engine"
		if nearest_kind in ["van", "truck", "bus", "tractor"]:
			sound_kind = "vehicle_engine_diesel"
		elif nearest_kind in ["atv", "bike", "buggy"]:
			sound_kind = "vehicle_engine_bike"
		elif nearest_kind == "boat":
			sound_kind = "vehicle_engine_boat"
		elif nearest_kind in ["snowmobile", "crawler"]:
			sound_kind = "vehicle_engine_heavy"
		vehicle_sound_requested.emit(sound_kind)


func _has_cover_from(threat_position: Vector3) -> bool:
	# Dense trees and the ranger hut can interrupt a direct approach.
	if current == "hut" and Vector2(_player_position.x - 5.0, _player_position.z + 2.0).length() <= 4.2:
		return true
	var player_xz := Vector2(_player_position.x, _player_position.z)
	var threat_xz := Vector2(threat_position.x, threat_position.z)
	var line := threat_xz - player_xz
	var distance := line.length()
	if distance <= 2.5:
		return false
	var direction := line / distance
	for tree_position in _tree_positions:
		var tree_xz := Vector2(tree_position.x, tree_position.z)
		var along := (tree_xz - player_xz).dot(direction)
		if along <= 1.0 or along >= distance - 1.0:
			continue
		var nearest_line_point := player_xz + direction * along
		if tree_xz.distance_to(nearest_line_point) <= 1.25:
			return true
	return false


func _update_daisy_alerts() -> void:
	var has_daisy := is_instance_valid(_daisy_root)
	var companion_id := String(GameManager.settings.get("animal_companion", ""))
	var companion_owner := String(GameManager.settings.get("animal_owner", "")).to_lower()
	var has_arrow := is_instance_valid(_aira_root) and companion_id == "aira" and (companion_owner == "kavya" or String(GameManager.settings.get("avatar", "")).to_lower() == "kavya")
	var has_other_companion := is_instance_valid(_aira_root) and not has_arrow
	if not has_daisy and not is_instance_valid(_aira_root):
		return
	var closest := 999.0
	var threat_name := "dangerous wildlife"
	var threat_position := Vector3.ZERO
	for entry in _animal_roots:
		if not _is_dangerous_wildlife(entry):
			continue
		var animal := entry.get("node") as Node3D
		if is_instance_valid(animal):
			var distance := _player_position.distance_to(animal.position)
			if distance < closest:
				closest = distance
				threat_name = String(entry.get("species", "dangerous wildlife"))
				threat_position = animal.position
	for entry in _bandit_nodes:
		var bandit := entry.get("node") as Node3D
		if is_instance_valid(bandit):
			var distance := _player_position.distance_to(bandit.position)
			if distance < closest:
				closest = distance
				threat_name = "a hostile person"
				threat_position = bandit.position
	if closest <= 16.0 and not _daisy_threat_alerted:
		_daisy_threat_alerted = true
		var relative := threat_position - _player_position
		var direction := "ahead"
		if absf(relative.x) > absf(relative.z):
			direction = "to your right" if relative.x > 0.0 else "to your left"
		elif relative.z > 0.0:
			direction = "behind you"
		var distance_text := str(snappedf(closest, 0.5)) + " metres"
		var alert_message := ""
		if has_daisy:
			alert_message = "Daisy, Kavyanshu's German Shepherd, uses her guardian scent-sense to detect " + threat_name + " " + direction + ", about " + distance_text + " away."
		if has_arrow:
			var safe_direction := "to your left" if direction == "to your right" else ("to your right" if direction == "to your left" else ("forward along the trail" if direction == "behind you" else "back along the trail"))
			if not alert_message.is_empty():
				alert_message += " "
			alert_message += "Arrow, Kavya's cat and Moonbeam Scout, adds a fairy-light route hint: the clearer direction is " + safe_direction + "."
		elif has_other_companion:
			if not alert_message.is_empty():
				alert_message += " "
			alert_message += "Your selected animal companion also senses the nearby danger and stays close to you."
		alert_message += " Keep a safe distance and follow the marked route."
		daisy_alert_requested.emit(alert_message)
	elif closest > 20.0:
		_daisy_threat_alerted = false


func _update_wildlife_calls(delta: float) -> void:
	_wildlife_call_timer -= delta
	if _wildlife_call_timer > 0.0:
		return
	_wildlife_call_timer = randf_range(18.0, 30.0)
	var nearest: Dictionary = {}
	var nearest_distance := 999.0
	for entry in _animal_roots:
		var animal: Node3D = entry["node"]
		if not is_instance_valid(animal):
			continue
		var distance := animal.position.distance_to(_player_position)
		if distance <= 13.0 and distance < nearest_distance:
			nearest_distance = distance
			nearest = entry
	if nearest.is_empty() or randf() < 0.55:
		return
	wildlife_call_requested.emit(String(nearest.get("species", "forest bird")), String(nearest.get("kind", "bird")), nearest_distance)


func _spawn_water_ripple(world_position: Vector3) -> void:
	if _stage == null:
		return
	var ring := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = 0.28
	mesh.outer_radius = 0.38
	ring.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.62, 0.9, 1.0, 0.72)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = material
	ring.position = Vector3(world_position.x, 0.12, world_position.z)
	ring.rotation_degrees.x = 90.0
	_stage.add_child(ring)
	var ripple_tween := create_tween()
	ripple_tween.set_parallel(true)
	ripple_tween.tween_property(ring, "scale", Vector3(4.2, 4.2, 4.2), 1.15)
	ripple_tween.tween_property(material, "albedo_color:a", 0.0, 1.15)
	ripple_tween.chain().tween_callback(ring.queue_free)



func _build_free_vehicle_route() -> void:
	_free_vehicle_checkpoints.clear()
	for old_gate in _free_vehicle_checkpoint_nodes:
		if is_instance_valid(old_gate):
			old_gate.queue_free()
	_free_vehicle_checkpoint_nodes.clear()
	_free_vehicle_checkpoint_index = 0
	var lane_offsets := [0.0, 7.0, -7.0, 5.0, 0.0]
	for index in range(FREE_RACE_CHECKPOINT_COUNT):
		var gate_position := _player_position + Vector3(lane_offsets[index], 0.0, -170.0 * float(index + 1))
		_free_vehicle_checkpoints.append(gate_position)
		var gate := Node3D.new()
		gate.name = "RouteGate_%d" % (index + 1)
		gate.position = gate_position
		var gate_material := StandardMaterial3D.new()
		gate_material.albedo_color = Color(1.0, 0.72, 0.12) if index == 0 else Color(0.28, 0.56, 0.68)
		gate_material.emission_enabled = true
		gate_material.emission = gate_material.albedo_color * 0.32
		for side in [-1.0, 1.0]:
			var post_mesh := BoxMesh.new()
			post_mesh.size = Vector3(0.55, 6.0, 0.55)
			var post := MeshInstance3D.new()
			post.mesh = post_mesh
			post.position = Vector3(side * 6.0, 3.0, 0.0)
			post.material_override = gate_material
			gate.add_child(post)
		var top_mesh := BoxMesh.new()
		top_mesh.size = Vector3(12.5, 0.55, 0.55)
		var top := MeshInstance3D.new()
		top.mesh = top_mesh
		top.position = Vector3(0.0, 6.0, 0.0)
		top.material_override = gate_material
		gate.add_child(top)
		_stage.add_child(gate)
		_free_vehicle_checkpoint_nodes.append(gate)


func _update_free_vehicle_route(previous_position: Vector3) -> void:
	if _free_vehicle_race_finished or _free_vehicle_checkpoint_index >= _free_vehicle_checkpoints.size():
		return
	var target: Vector3 = _free_vehicle_checkpoints[_free_vehicle_checkpoint_index]
	if absf(target.y - _player_position.y) > 8.0:
		return
	var segment_start := Vector2(previous_position.x, previous_position.z)
	var segment_end := Vector2(_player_position.x, _player_position.z)
	var segment := segment_end - segment_start
	var segment_length_sq := maxf(segment.length_squared(), 0.001)
	var along := clampf((Vector2(target.x, target.z) - segment_start).dot(segment) / segment_length_sq, 0.0, 1.0)
	var closest_point := segment_start + segment * along
	if closest_point.distance_to(Vector2(target.x, target.z)) > 13.0:
		return
	_free_vehicle_checkpoint_nodes[_free_vehicle_checkpoint_index].visible = false
	_free_vehicle_checkpoint_index += 1
	if _free_vehicle_checkpoint_index < _free_vehicle_checkpoint_nodes.size():
		var next_gate := _free_vehicle_checkpoint_nodes[_free_vehicle_checkpoint_index]
		for child in next_gate.get_children():
			if child is MeshInstance3D and child.material_override is StandardMaterial3D:
				var bright_material := (child.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
				bright_material.albedo_color = Color(1.0, 0.72, 0.12)
				bright_material.emission = bright_material.albedo_color * 0.32
				child.material_override = bright_material
	else:
		_free_vehicle_race_finished = true


func begin_free_vehicle_mode(kind: String) -> Dictionary:
	var selected := kind.to_lower()
	if selected not in ["car", "bike", "aircraft"]:
		return {"success":false,"message":"That vehicle activity is not available."}
	if _stage == null:
		return {"success":false,"message":"The world is still being prepared."}
	end_free_vehicle_mode()
	_free_vehicle_mode = selected
	_free_vehicle_distance = 0.0
	_free_vehicle_elapsed = 0.0
	_free_vehicle_race_finished = false
	_free_vehicle_audio_cooldown = 0.0
	_player_position.y = 19.0 if selected == "aircraft" else 0.0
	_free_vehicle_propellers.clear()
	_free_vehicle_root = Node3D.new()
	_free_vehicle_root.name = "Player_" + selected.capitalize()
	_stage.add_child(_free_vehicle_root)
	if selected == "aircraft":
		_make_aircraft_model(_free_vehicle_root, false)
	else:
		_make_vehicle_model(_free_vehicle_root, "car" if selected == "car" else "bike", Color(0.88,0.42,0.12) if selected == "car" else Color(0.18,0.48,0.82))
	_free_vehicle_root.position = _player_position
	_build_free_vehicle_route()
	if is_instance_valid(_avatar_rig):
		_avatar_rig.visible = false
	return {"success":true,"message":("Airplane route challenge is ready. Fly through five marked sky gates to complete the route." if selected == "aircraft" else ("Car race is ready. Drive through five marked gates, steering between lanes, to reach the finish." if selected == "car" else "Bike race is ready. Ride through five marked gates to reach the finish."))}

func end_free_vehicle_mode() -> void:
	_free_vehicle_mode = ""
	if is_instance_valid(_free_vehicle_root):
		_free_vehicle_root.queue_free()
	_free_vehicle_root = null
	for gate in _free_vehicle_checkpoint_nodes:
		if is_instance_valid(gate):
			gate.queue_free()
	_free_vehicle_checkpoint_nodes.clear()
	_free_vehicle_checkpoints.clear()
	_free_vehicle_propellers.clear()
	_player_position.y = 0.0
	if is_instance_valid(_avatar_rig):
		_avatar_rig.visible = true
		_sync_avatar()

func is_free_vehicle_mode_active() -> bool:
	return not _free_vehicle_mode.is_empty()

func get_free_vehicle_audio_cue() -> String:
	match _free_vehicle_mode:
		"bike": return "vehicle_engine_bike"
		"aircraft": return "vehicle_aircraft"
		_: return "vehicle_engine"

func get_free_vehicle_status() -> Dictionary:
	var label := "Car race" if _free_vehicle_mode == "car" else ("Bike ride" if _free_vehicle_mode == "bike" else "Airplane route")
	return {"active":is_free_vehicle_mode_active(),"kind":_free_vehicle_mode,"label":label,"distance":_free_vehicle_distance,"elapsed":_free_vehicle_elapsed,"finished":_free_vehicle_race_finished,"target":FREE_RACE_DISTANCE,"progress":float(_free_vehicle_checkpoint_index) / float(FREE_RACE_CHECKPOINT_COUNT),"checkpoints":_free_vehicle_checkpoint_index,"checkpoint_total":FREE_RACE_CHECKPOINT_COUNT}

const SAFE_LOBBY_CENTER := Vector3(128.0, 0.0, 128.0)
const SAFE_LOBBY_RADIUS := 30.0


func begin_endless_exploration() -> Dictionary:
	# Every new session begins at the same calm landing hub. The player can
	# leave in any direction; no destination selection or mission setup is needed.
	_endless_roaming = true
	_travel_history.clear()
	_boarded_vehicle = null
	_boarded_vehicle_kind = ""
	if is_instance_valid(_avatar_rig):
		_avatar_rig.visible = true
	_player_position = SAFE_LOBBY_CENTER
	_record_travel_position()
	if is_instance_valid(_avatar_rig):
		_avatar_rig.position = SAFE_LOBBY_CENTER
	_build_safe_lobby()
	_ensure_endless_chunks(true)
	return _endless_region.duplicate(true)


func ensure_safe_lobby() -> void:
	if _safe_lobby_built or _stage == null or not _endless_roaming:
		return
	_build_safe_lobby()


func _build_safe_lobby() -> void:
	if _stage == null:
		return
	_safe_lobby_built = true
	var pad := PlaneMesh.new()
	pad.size = Vector2(26.0, 26.0)
	_mi(pad, Color(0.22, 0.29, 0.27), SAFE_LOBBY_CENTER + Vector3(0.0, -0.06, 0.0))
	var ring := TorusMesh.new()
	ring.inner_radius = 11.0
	ring.outer_radius = 11.45
	var ring_node := _mi(ring, Color(0.82, 0.72, 0.36), SAFE_LOBBY_CENTER + Vector3(0.0, 0.16, 0.0))
	ring_node.rotation_degrees.x = 90.0
	var beacon := CylinderMesh.new()
	beacon.top_radius = 0.28
	beacon.bottom_radius = 0.48
	beacon.height = 2.4
	_mi(beacon, Color(0.28, 0.68, 0.52), SAFE_LOBBY_CENTER + Vector3(0.0, 1.2, -8.5))
	# Physical world-map terminal: players walk up to it instead of opening a map button.
	var terminal_base := BoxMesh.new()
	terminal_base.size = Vector3(2.0, 1.25, 0.8)
	_mi(terminal_base, Color(0.16, 0.22, 0.24), SAFE_LOBBY_CENTER + Vector3(7.0, 0.65, -3.0))
	var terminal_screen := BoxMesh.new()
	terminal_screen.size = Vector3(1.65, 1.05, 0.12)
	var terminal_screen_node := _mi(terminal_screen, Color(0.12, 0.52, 0.58), SAFE_LOBBY_CENTER + Vector3(7.0, 1.8, -3.0))
	terminal_screen_node.rotation.y = -0.35
	var terminal_label := Label3D.new()
	terminal_label.text = "WORLD MAP"
	terminal_label.font_size = 44
	terminal_label.pixel_size = 0.006
	terminal_label.modulate = Color(0.82, 1.0, 0.92)
	terminal_label.position = SAFE_LOBBY_CENTER + Vector3(7.0, 2.65, -3.0)
	terminal_label.rotation.y = -0.35
	_stage.add_child(terminal_label)
	for side in [-1.0, 1.0]:
		for forward in [-1.0, 1.0]:
			var post := CylinderMesh.new()
			post.top_radius = 0.12
			post.bottom_radius = 0.18
			post.height = 1.5
			_mi(post, Color(0.72, 0.76, 0.68), SAFE_LOBBY_CENTER + Vector3(side * 12.5, 0.75, forward * 12.5))


func is_in_safe_lobby() -> bool:
	if not _endless_roaming:
		return false
	var offset := Vector2(_player_position.x - SAFE_LOBBY_CENTER.x, _player_position.z - SAFE_LOBBY_CENTER.z)
	return offset.length() <= SAFE_LOBBY_RADIUS


func is_near_map_terminal() -> bool:
	if not _endless_roaming or not _safe_lobby_built:
		return false
	var terminal_position := SAFE_LOBBY_CENTER + Vector3(7.0, 0.0, -3.0)
	return Vector2(_player_position.x - terminal_position.x, _player_position.z - terminal_position.z).length() <= 5.0


func get_map_terminal_summary() -> String:
	var region_name := String(_endless_region.get("region_name", "Starting Region"))
	var biome_name := String(_endless_region.get("biome_name", current.replace("_", " ").capitalize()))
	var landmark := String(_endless_region.get("landmark", "Safe landing lobby"))
	var weather := String(_endless_region.get("weather", "Changing conditions"))
	var forest_name := String(_endless_region.get("forest_name", ""))
	var forest_detail := (" Forest: " + forest_name + ".") if not forest_name.is_empty() else ""
	var current_chunk := Vector2i(floori(_player_position.x / EndlessWorldDirector.REGION_SIZE), floori(_player_position.z / EndlessWorldDirector.REGION_SIZE))
	var north_region := EndlessWorldDirector.region_for(_endless_seed, current_chunk.x, current_chunk.y - 1)
	var south_region := EndlessWorldDirector.region_for(_endless_seed, current_chunk.x, current_chunk.y + 1)
	var east_region := EndlessWorldDirector.region_for(_endless_seed, current_chunk.x + 1, current_chunk.y)
	var west_region := EndlessWorldDirector.region_for(_endless_seed, current_chunk.x - 1, current_chunk.y)
	var regional_grid := "Nearby region grid. North: %s. East: %s. South: %s. West: %s. Current centre: %s." % [String(north_region.get("region_name", "Unknown")), String(east_region.get("region_name", "Unknown")), String(south_region.get("region_name", "Unknown")), String(west_region.get("region_name", "Unknown")), region_name]
	return "Regional world map. Current region: %s. Environment: %s.%s Nearby landmark: %s. Weather: %s. %s Select a direction to plan a physical route. You must walk, run or drive across the region boundary; no instant travel. You may also plan a physical return to Base Camp." % [region_name, biome_name, forest_detail, landmark, weather, regional_grid]


func travel_to_adjacent_region(direction: Vector2i) -> String:
	if not _endless_roaming:
		return "Regional route planning is available in Endless Adventure."
	if is_free_vehicle_mode_active() or is_instance_valid(_boarded_vehicle):
		return "Leave the current vehicle activity before planning a regional route."
	if direction == Vector2i(99, 99):
		_region_route_active = true
		_region_route_is_return = true
		_region_route_target = SAFE_LOBBY_CENTER
		_region_route_target_chunk = Vector2i(floori(SAFE_LOBBY_CENTER.x / EndlessWorldDirector.REGION_SIZE), floori(SAFE_LOBBY_CENTER.z / EndlessWorldDirector.REGION_SIZE))
		return "Base Camp route selected. Walk back along the open trail; NIGHTRIFT will not move you automatically. " + get_region_route_guidance()
	if absi(direction.x) + absi(direction.y) != 1:
		return "Choose one neighbouring direction on the world map."
	var current_chunk := Vector2i(floori(_player_position.x / EndlessWorldDirector.REGION_SIZE), floori(_player_position.z / EndlessWorldDirector.REGION_SIZE))
	_region_route_target_chunk = current_chunk + direction
	var edge_x := (float(_region_route_target_chunk.x) + 0.5) * EndlessWorldDirector.REGION_SIZE
	var edge_z := (float(_region_route_target_chunk.y) + 0.5) * EndlessWorldDirector.REGION_SIZE
	if direction.x != 0:
		edge_x = float(_region_route_target_chunk.x) * EndlessWorldDirector.REGION_SIZE + (8.0 if direction.x > 0 else EndlessWorldDirector.REGION_SIZE - 8.0)
		edge_z = _player_position.z
	else:
		edge_z = float(_region_route_target_chunk.y) * EndlessWorldDirector.REGION_SIZE + (8.0 if direction.y > 0 else EndlessWorldDirector.REGION_SIZE - 8.0)
		edge_x = _player_position.x
	_region_route_target = Vector3(edge_x, _player_position.y, edge_z)
	_region_route_active = true
	_region_route_is_return = false
	return "A physical route is selected. Walk or drive toward the neighbouring region boundary. You must cross it yourself; selecting a direction does not teleport you. " + get_region_route_guidance()


func get_region_route_guidance() -> String:
	if not _region_route_active:
		return "No regional route is selected. You can freely explore, and the world generates neighbouring regions as you physically travel."
	var offset := _region_route_target - _player_position
	var distance := int(round(Vector2(offset.x, offset.z).length()))
	var direction := _relative_direction_to(_region_route_target)
	if distance <= 10.0 and not _region_route_is_return:
		return "The regional boundary is close, about %d metres %s. Keep moving forward to enter the next region." % [distance, direction]
	if _region_route_is_return:
		return "Base Camp is about %d metres %s. Follow the route on foot or by vehicle; the return is not automatic." % [distance, direction]
	return "The neighbouring region boundary is about %d metres %s. Keep travelling to cross into it." % [distance, direction]


func is_region_route_active() -> bool:
	return _region_route_active


func get_current_endless_region() -> Dictionary:
	return _endless_region.duplicate(true)


func consume_endless_region_change() -> bool:
	var changed := _endless_region_changed
	_endless_region_changed = false
	return changed


func get_endless_region_description() -> String:
	if _endless_region.is_empty():
		return "The next region is being prepared."
	var species: Array = _endless_region.get("species", [])
	var wildlife := ", ".join(PackedStringArray(species.slice(0, 3)))
	var forest_label := String(_endless_region.get("forest_name", ""))
	var forest_detail := (" Forest zone: " + forest_label + ".") if not forest_label.is_empty() else ""
	return "You are exploring The Wildlands. Current global region: %s, %s.%s Approximate coordinates: latitude %.3f degrees, longitude %.3f degrees. Local biome: %s. Nearby water: %s. Landmark: %s. Weather: %s. Wildlife signs include %s. Your guardian companion is checking the map, Kavyanshu is coordinating the radio and Daisy is listening for movement." % [String(_endless_region.get("continent", "Open Ocean")), String(_endless_region.get("region_name", "new region")), forest_detail, float(_endless_region.get("latitude", 0.0)), float(_endless_region.get("longitude", 0.0)), String(_endless_region.get("biome_name", "wild area")), String(_endless_region.get("water_name", "a water source")), String(_endless_region.get("landmark", "a ranger landmark")), String(_endless_region.get("weather", "changing weather")), wildlife]


func _ensure_endless_chunks(force: bool = false) -> void:
	if not _endless_roaming or _stage == null or _inside_building:
		return
	var center := Vector2i(floori(_player_position.x / EndlessWorldDirector.REGION_SIZE), floori(_player_position.z / EndlessWorldDirector.REGION_SIZE))
	if not force and center == _endless_center_chunk:
		return
	var requested_region := EndlessWorldDirector.region_for(_endless_seed, center.x, center.y)
	var requested_setting := String(requested_region.get("setting", "jungle"))
	var was_in_city := String(_endless_region.get("setting", "")) == "city"
	if requested_setting == "city" and not was_in_city:
		# City districts are always open; no wallet check or entry fee is used.
		daisy_alert_requested.emit("City district reached. Explore freely.")
	elif requested_setting != "city":
		_last_non_city_position = _player_position
	_endless_center_chunk = center
	for x in range(center.x - EndlessWorldDirector.ACTIVE_RADIUS, center.x + EndlessWorldDirector.ACTIVE_RADIUS + 1):
		for z in range(center.y - EndlessWorldDirector.ACTIVE_RADIUS, center.y + EndlessWorldDirector.ACTIVE_RADIUS + 1):
			var key := "%d:%d" % [x, z]
			if not _endless_chunks.has(key) and not _endless_chunk_is_pending(key):
				var region := EndlessWorldDirector.region_for(_endless_seed, x, z)
				_endless_pending_chunks.append({"key":key, "region":region})
	var stale_keys: Array = []
	for key in _endless_chunks.keys():
		var parts := String(key).split(":")
		var cx := int(parts[0])
		var cz := int(parts[1])
		if abs(cx - center.x) > EndlessWorldDirector.ACTIVE_RADIUS or abs(cz - center.y) > EndlessWorldDirector.ACTIVE_RADIUS:
			stale_keys.append(key)
	for key in stale_keys:
		var old_chunk: Node = _endless_chunks[key]
		if is_instance_valid(old_chunk):
			for obstacle_index in range(_building_collision_obstacles.size() - 1, -1, -1):
				if String(_building_collision_obstacles[obstacle_index].get("endless_region_key", "")) == old_chunk.name:
					_building_collision_obstacles.remove_at(obstacle_index)
			old_chunk.queue_free()
		_endless_chunks.erase(key)
	var previous_region_seed := int(_endless_region.get("seed", -1))
	_endless_region = EndlessWorldDirector.region_for(_endless_seed, center.x, center.y)
	if _region_route_active and not _region_route_is_return and center == _region_route_target_chunk:
		_region_route_active = false
	var region_setting := String(_endless_region.get("setting", "jungle"))
	if SETTINGS.has(region_setting):
		current = region_setting
		_cfg = SETTINGS[region_setting]
		_env.background_color = _cfg["sky"]
		_env.fog_light_color = _cfg["sky"].lightened(0.08)
		_sun.light_color = _cfg["sun"]
		_sun.light_energy = float(_cfg["light"])
		_base_ambient = 0.3 + 0.4 * float(_cfg["light"])
		_env.ambient_light_energy = _base_ambient
	if not force and int(_endless_region.get("seed", -1)) != previous_region_seed:
		_populate_wildlife(String(_scene_info.get("scene_id", "s1")))
	if int(_endless_region.get("seed", -1)) != previous_region_seed:
		_endless_region_changed = true
		endless_region_discovered.emit(_endless_region.duplicate(true))


func _endless_chunk_is_pending(chunk_key: String) -> bool:
	for request in _endless_pending_chunks:
		if String(request.get("key", "")) == chunk_key:
			return true
	return false


func _process_endless_chunk_queue() -> void:
	# Build at most one world region per frame. This spreads procedural mesh
	# creation across frames instead of causing a large pause at a region edge.
	if _endless_pending_chunks.is_empty() or not _endless_roaming or _stage == null or _inside_building:
		return
	var request: Dictionary = _endless_pending_chunks.pop_front()
	var chunk_key := String(request.get("key", ""))
	var region: Dictionary = request.get("region", {})
	if chunk_key.is_empty() or region.is_empty() or _endless_chunks.has(chunk_key):
		return
	var chunk_x := int(region.get("chunk_x", 0))
	var chunk_z := int(region.get("chunk_z", 0))
	if abs(chunk_x - _endless_center_chunk.x) > EndlessWorldDirector.ACTIVE_RADIUS or abs(chunk_z - _endless_center_chunk.y) > EndlessWorldDirector.ACTIVE_RADIUS:
		return
	_endless_chunks[chunk_key] = _build_endless_chunk(region)


func _build_endless_chunk(region: Dictionary) -> Node3D:
	var chunk := Node3D.new()
	chunk.name = "EndlessRegion_" + str(region.get("chunk_x", 0)) + "_" + str(region.get("chunk_z", 0))
	chunk.set_meta("region_data", region.duplicate(true))
	var chunk_size := EndlessWorldDirector.REGION_SIZE
	var center := Vector3((float(region.get("chunk_x", 0)) + 0.5) * chunk_size, -0.12, (float(region.get("chunk_z", 0)) + 0.5) * chunk_size)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(region.get("seed", 1))
	var region_setting := String(region.get("setting", "jungle"))
	var ground := PlaneMesh.new()
	ground.size = Vector2(150.0, 150.0) if region_setting == "island" else Vector2(chunk_size, chunk_size)
	var ground_colour := Color(0.72, 0.62, 0.38) if region_setting == "island" else (Color(0.19, 0.22, 0.25) if region_setting == "city" else Color(0.12, 0.31, 0.16))
	_add_endless_mesh(chunk, ground, ground_colour, center)
	if region_setting == "island":
		var surrounding_water := PlaneMesh.new()
		surrounding_water.size = Vector2(chunk_size, chunk_size)
		var sea := _add_endless_mesh(chunk, surrounding_water, Color(0.035, 0.28, 0.48), center + Vector3(0.0, -0.24, 0.0))
		sea.name = "IslandSurroundingSea"
		var ocean_shader := Shader.new()
		ocean_shader.code = "shader_type spatial; render_mode unshaded, cull_disabled; uniform vec3 ocean_tint = vec3(0.025, 0.28, 0.48); void fragment() { float wave = sin(UV.x * 34.0 + TIME * 0.65) * 0.025 + cos(UV.y * 27.0 - TIME * 0.48) * 0.018; ALBEDO = ocean_tint + vec3(wave, wave * 1.25, wave * 1.5); ROUGHNESS = 0.22; }"
		var ocean_material := ShaderMaterial.new()
		ocean_material.shader = ocean_shader
		sea.material_override = ocean_material
		sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif region_setting in ["river","deep_river","lakeside","crystal_lake","waterfall","swamp"]:
		var water_mesh: Mesh
		var water_colour := Color(0.08,0.42,0.62)
		var water_position := center + Vector3(0.0, -0.015, 0.0)
		if region_setting in ["river","deep_river"]:
			var channel := PlaneMesh.new()
			channel.size = Vector2(42.0 if region_setting == "deep_river" else 25.0, 190.0)
			water_mesh = channel
			water_position.x += rng.randf_range(-12.0,12.0)
			water_colour = Color(0.025,0.16,0.28) if region_setting == "deep_river" else Color(0.08,0.42,0.62)
		else:
			var lake := CylinderMesh.new()
			lake.top_radius = 42.0 if region_setting == "crystal_lake" else (34.0 if region_setting == "lakeside" else 23.0)
			lake.bottom_radius = lake.top_radius
			lake.height = 0.12
			lake.radial_segments = 48
			water_mesh = lake
			water_colour = Color(0.16,0.62,0.78) if region_setting == "crystal_lake" else Color(0.08,0.38,0.55)
		var water_surface := _add_endless_mesh(chunk, water_mesh, water_colour, water_position)
		water_surface.name = "LivingWaterSurface"
		var water_shader := Shader.new()
		water_shader.code = "shader_type spatial; render_mode unshaded, cull_disabled; uniform vec3 water_tint = vec3(0.08, 0.42, 0.62); void fragment() { float ripple = sin(UV.x * 42.0 + TIME * 1.1) * 0.018 + cos(UV.y * 31.0 - TIME * 0.8) * 0.014; ALBEDO = water_tint + vec3(ripple, ripple * 1.2, ripple * 1.5); ROUGHNESS = 0.18; }"
		var water_material := ShaderMaterial.new()
		water_shader.code = water_shader.code.replace("vec3(0.08, 0.42, 0.62)", "vec3(%s, %s, %s)" % [str(water_colour.r), str(water_colour.g), str(water_colour.b)])
		water_material.shader = water_shader
		water_surface.material_override = water_material
		water_surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# One deterministic generator replaces dozens of individual scene nodes.
	# Repeated trees, rocks and ground details are drawn in a small number of batches.
	var object_summary := ProceduralWorldObjectGenerator.build_region(chunk, region, center, rng)
	chunk.set_meta("procedural_object_summary", object_summary)
	# Every streamed region receives a small, living human population. The
	# region catalogue contains 120 ambient life scenes, selected deterministically.
	var population := ProceduralPopulationSystem.new()
	population.name = "LivingPopulation"
	population.configure(region, center)
	chunk.add_child(population)
	if region_setting == "city":
		# City regions draw from the same reusable building catalogue.
		for building_index in range(16):
			var width := rng.randf_range(8.0, 13.0)
			var depth := rng.randf_range(8.0, 13.0)
			var height := rng.randf_range(8.0, 28.0)
			var bx := rng.randf_range(-104.0, 104.0)
			var bz := rng.randf_range(-104.0, 104.0)
			var building_position := center + Vector3(bx, 0.0, bz)
			var building_type := ProceduralBuildingSystem.type_for_index(building_index, int(region.get("seed", 1)))
			var building_data: Dictionary = ProceduralBuildingSystem.build(chunk, rng, building_position, building_type, width, depth, height)
			var building_id := "endless|%d|%d|%d" % [int(region.get("chunk_x", 0)), int(region.get("chunk_z", 0)), building_index]
			building_data["building_id"] = building_id
			building_data["endless_region_key"] = chunk.name
			if not _city_completed_buildings.has(building_id):
				var saved_endless_mission := GameManager.get_city_building_mission(building_id)
				if not saved_endless_mission.is_empty():
					_city_completed_buildings[building_id] = saved_endless_mission
			if _city_completed_buildings.has(building_id):
				building_data["mission"] = _city_completed_buildings[building_id].duplicate(true)
			_building_collision_obstacles.append(building_data)
	elif region_setting == "island":
		for palm_index in range(9):
			var palm := CylinderMesh.new()
			palm.top_radius = 0.12
			palm.bottom_radius = 0.22
			palm.height = rng.randf_range(4.0, 7.0)
			var palm_position := center + Vector3(rng.randf_range(-58.0, 58.0), palm.height * 0.5, rng.randf_range(-58.0, 58.0))
			_add_endless_mesh(chunk, palm, Color(0.35, 0.23, 0.12), palm_position)
			var fronds := SphereMesh.new()
			fronds.radius = rng.randf_range(1.8, 2.6)
			fronds.height = 1.1
			_add_endless_mesh(chunk, fronds, Color(0.12, 0.38, 0.18), palm_position + Vector3(0.0, palm.height * 0.58, 0.0))
	elif region_setting == "mountain":
		for peak_index in range(7):
			var peak := CylinderMesh.new()
			peak.top_radius = 0.0
			peak.bottom_radius = rng.randf_range(5.0, 12.0)
			peak.height = rng.randf_range(12.0, 32.0)
			_add_endless_mesh(chunk, peak, Color(0.28, 0.34, 0.34), center + Vector3(rng.randf_range(-72.0, 72.0), peak.height * 0.5 - 0.2, rng.randf_range(-72.0, 72.0)))
	elif region_setting == "bamboo_grove":
		for bamboo_index in range(14):
			var bamboo := CylinderMesh.new()
			bamboo.top_radius = 0.07
			bamboo.bottom_radius = 0.12
			bamboo.height = rng.randf_range(5.0, 9.0)
			_add_endless_mesh(chunk, bamboo, Color(0.18, 0.42, 0.2), center + Vector3(rng.randf_range(-25.0, 25.0), bamboo.height * 0.5, rng.randf_range(-25.0, 25.0)))
	elif region_setting == "meadow":
		for flower_index in range(22):
			var flower := SphereMesh.new()
			flower.radius = 0.12
			flower.height = 0.08
			var flower_colour := [Color(0.92, 0.72, 0.24), Color(0.78, 0.48, 0.72), Color(0.82, 0.88, 0.92)][rng.randi_range(0, 2)]
			_add_endless_mesh(chunk, flower, flower_colour, center + Vector3(rng.randf_range(-27.0, 27.0), 0.18, rng.randf_range(-27.0, 27.0)))
	elif region_setting in ["lakeside", "swamp"]:
		for reed_index in range(12):
			var reed := CylinderMesh.new()
			reed.top_radius = 0.025
			reed.bottom_radius = 0.06
			reed.height = rng.randf_range(0.7, 1.5)
			_add_endless_mesh(chunk, reed, Color(0.2, 0.42, 0.18), center + Vector3(rng.randf_range(-23.0, 23.0), reed.height * 0.5, rng.randf_range(-23.0, 23.0)))
	elif region_setting == "ancient_ruins":
		for pillar_index in range(4):
			var pillar := CylinderMesh.new()
			pillar.top_radius = 0.38
			pillar.bottom_radius = 0.62
			pillar.height = 5.0
			var side := -1.0 if pillar_index % 2 == 0 else 1.0
			var depth := -1.0 if pillar_index < 2 else 1.0
			_add_endless_mesh(chunk, pillar, Color(0.43, 0.42, 0.36), center + Vector3(side * 8.0, 2.5, depth * 9.0))
		var lintel := BoxMesh.new()
		lintel.size = Vector3(17.0, 0.9, 1.8)
		_add_endless_mesh(chunk, lintel, Color(0.48, 0.45, 0.37), center + Vector3(0.0, 5.1, -9.0))
	elif region_setting == "crystal_canyon":
		for crystal_index in range(8):
			var crystal := CylinderMesh.new()
			crystal.top_radius = 0.08
			crystal.bottom_radius = rng.randf_range(0.65, 1.35)
			crystal.height = rng.randf_range(4.0, 10.0)
			var crystal_colour: Color = [Color(0.18, 0.62, 0.72), Color(0.42, 0.38, 0.78), Color(0.32, 0.72, 0.58)][rng.randi_range(0, 2)]
			_add_endless_mesh(chunk, crystal, crystal_colour, center + Vector3(rng.randf_range(-24.0, 24.0), crystal.height * 0.5, rng.randf_range(-24.0, 24.0)))
	elif region_setting == "canopy_highlands":
		for canopy_index in range(12):
			var canopy_trunk := CylinderMesh.new()
			canopy_trunk.top_radius = 0.12
			canopy_trunk.bottom_radius = 0.25
			canopy_trunk.height = rng.randf_range(5.0, 8.0)
			var canopy_pos := center + Vector3(rng.randf_range(-26.0, 26.0), canopy_trunk.height * 0.5, rng.randf_range(-26.0, 26.0))
			_add_endless_mesh(chunk, canopy_trunk, Color(0.25, 0.18, 0.1), canopy_pos)
			var canopy_top := SphereMesh.new()
			canopy_top.radius = rng.randf_range(1.5, 2.4)
			canopy_top.height = canopy_top.radius * 1.4
			_add_endless_mesh(chunk, canopy_top, Color(0.08, 0.31, 0.14), canopy_pos + Vector3(0.0, canopy_trunk.height * 0.62, 0.0))
	elif region_setting == "hidden_caves":
		var cave_opening := BoxMesh.new()
		cave_opening.size = Vector3(8.0, 5.2, 0.55)
		_add_endless_mesh(chunk, cave_opening, Color(0.035, 0.045, 0.055), center + Vector3(0.0, 2.6, -19.0))
		for cave_side in [-1.0, 1.0]:
			var cave_pillar := CylinderMesh.new()
			cave_pillar.top_radius = 1.1
			cave_pillar.bottom_radius = 1.8
			cave_pillar.height = 6.0
			_add_endless_mesh(chunk, cave_pillar, Color(0.31, 0.33, 0.32), center + Vector3(cave_side * 5.0, 3.0, -19.0))
		var cave_roof := BoxMesh.new()
		cave_roof.size = Vector3(12.0, 1.8, 3.0)
		_add_endless_mesh(chunk, cave_roof, Color(0.34, 0.35, 0.33), center + Vector3(0.0, 6.0, -19.0))
	if int(region.get("seed", 0)) % 3 != 0:
		var pond := CylinderMesh.new()
		pond.top_radius = rng.randf_range(4.5, 8.0)
		pond.bottom_radius = pond.top_radius
		pond.height = 0.12
		var pond_position := center + Vector3(rng.randf_range(-96.0, 96.0), 0.22, rng.randf_range(-96.0, 96.0))
		var water := _add_endless_mesh(chunk, pond, Color(0.08, 0.42, 0.62, 0.86), pond_position)
		var water_material := water.material_override as StandardMaterial3D
		water_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		water_material.roughness = 0.18
		_spawn_fish_school(chunk, pond_position, rng, int(region.get("water_depth", 1)), region.get("fish_species", []))
	if region_setting != "city":
		_spawn_forest_food(chunk, center, rng)
	var beacon := CylinderMesh.new()
	beacon.top_radius = 0.07
	beacon.bottom_radius = 0.11
	beacon.height = 2.2
	var beacon_node := _add_endless_mesh(chunk, beacon, Color(0.88, 0.7, 0.2), center + Vector3(rng.randf_range(-112.0, 112.0), 1.0, rng.randf_range(-112.0, 112.0)))
	beacon_node.name = String(region.get("landmark", "Ranger Landmark")).replace(" ", "")
	_stage.add_child(chunk)
	return chunk



func _spawn_fish_school(parent: Node3D, water_position: Vector3, rng: RandomNumberGenerator, depth_level: int, species: Array) -> void:
	var fish_count := rng.randi_range(2, 3) + clampi(depth_level, 1, 3)
	var giant_fish_spawned := false
	for index in range(fish_count):
		var fish := Node3D.new()
		var fish_species_name := String(species[index % species.size()]) if not species.is_empty() else "Freshwater fish"
		var is_giant_fish := fish_species_name.to_lower().contains("giant") or fish_species_name.to_lower().contains("titan") or fish_species_name.to_lower().contains("arowana")
		if is_giant_fish and giant_fish_spawned:
			fish_species_name = "Freshwater fish"
			is_giant_fish = false
		if is_giant_fish:
			giant_fish_spawned = true
		fish.name = ("Giant_" if is_giant_fish else "Peaceful_") + fish_species_name.replace(" ", "_")
		fish.set_meta("species_name", fish_species_name)
		fish.position = water_position + Vector3(rng.randf_range(-4.5, 4.5), -0.11 - float(depth_level) * 0.08, rng.randf_range(-4.5, 4.5))
		var body := SphereMesh.new()
		body.radius = (0.62 if is_giant_fish else 0.18) + float(depth_level) * (0.11 if is_giant_fish else 0.045)
		body.height = body.radius * (0.62 if is_giant_fish else 0.72)
		var colour := [Color(0.94, 0.65, 0.22), Color(0.78, 0.82, 0.86), Color(0.24, 0.62, 0.72)][rng.randi_range(0, 2)]
		_add_endless_mesh(fish, body, colour, Vector3.ZERO)
		var tail := PrismMesh.new()
		tail.size = Vector3(0.18 if not is_giant_fish else 0.42, 0.22 if not is_giant_fish else 0.48, 0.06)
		_add_endless_mesh(fish, tail, colour.darkened(0.12), Vector3(0.0, 0.0, 0.22 + float(depth_level) * (0.02 if not is_giant_fish else 0.045)))
		if is_giant_fish:
			var dorsal_fin := PrismMesh.new()
			dorsal_fin.size = Vector3(0.24, 0.42, 0.08)
			_add_endless_mesh(fish, dorsal_fin, colour.darkened(0.18), Vector3(0.0, body.radius * 0.82, -0.04))
		parent.add_child(fish)
		_fish_nodes.append({"node":fish,"origin":fish.position,"phase":rng.randf_range(0.0, TAU),"speed":rng.randf_range(0.22, 0.48),"depth":depth_level})


func _update_fish_school(delta: float) -> void:
	for index in range(_fish_nodes.size() - 1, -1, -1):
		var entry: Dictionary = _fish_nodes[index]
		var fish := entry.get("node") as Node3D
		if not is_instance_valid(fish):
			_fish_nodes.remove_at(index)
			continue
		var phase := _fish_animation_time * float(entry.get("speed", 0.3)) + float(entry.get("phase", 0.0))
		var origin: Vector3 = entry.get("origin", fish.position)
		fish.position = origin + Vector3(sin(phase) * 0.65, sin(phase * 1.7) * 0.035, cos(phase) * 0.42)
		fish.rotation.y = atan2(cos(phase), sin(phase))


func _spawn_forest_food(parent: Node3D, center: Vector3, rng: RandomNumberGenerator) -> void:
	var logical_forest: Array[Dictionary] = GameManager.get_forest_food_resources(int(parent.get_meta("region_seed", rng.seed)), 1200)
	parent.set_meta("forage_resources", logical_forest)
	for index in range(rng.randi_range(12, 18)):
		var tree_data: Dictionary = logical_forest[rng.randi_range(0, logical_forest.size() - 1)]
		var tree_id := String(tree_data.get("id", "apple_tree"))
		var tree_name := String(tree_data.get("name", "Apple tree"))
		var fruit_name := String(tree_data.get("fruit", "Apple"))
		var fruit_colour := Color(0.82,0.16,0.12)
		match tree_id:
			"banana_tree": fruit_colour = Color(0.96,0.78,0.16)
			"orange_tree": fruit_colour = Color(0.96,0.42,0.08)
			"mango_tree": fruit_colour = Color(0.96,0.58,0.12)
			"guava_tree": fruit_colour = Color(0.48,0.68,0.24)
			"papaya_tree": fruit_colour = Color(0.96,0.48,0.12)
			"jamun_tree": fruit_colour = Color(0.32,0.18,0.48)
			"wood_apple_tree": fruit_colour = Color(0.52,0.34,0.18)
			"coconut_tree": fruit_colour = Color(0.35,0.52,0.22)
			"lemon_tree": fruit_colour = Color(0.92,0.84,0.18)
		var tree_position := center + Vector3(rng.randf_range(-104.0, 104.0), 0.0, rng.randf_range(-104.0, 104.0))
		var tree_root := Node3D.new()
		tree_root.name = tree_id.capitalize() + "_" + str(index)
		tree_root.position = tree_position
		var trunk := CylinderMesh.new()
		trunk.top_radius = 0.18
		trunk.bottom_radius = 0.28
		trunk.height = 2.4
		trunk.radial_segments = 7
		_add_endless_mesh(tree_root, trunk, Color(0.30,0.19,0.10), Vector3(0.0,1.2,0.0))
		var canopy := SphereMesh.new()
		canopy.radius = 1.45
		canopy.height = 2.1
		canopy.radial_segments = 8
		canopy.rings = 5
		_add_endless_mesh(tree_root, canopy, Color(0.12,0.36,0.16), Vector3(0.0,2.65,0.0))
		for fruit_index in range(4):
			var fruit_mesh := SphereMesh.new()
			fruit_mesh.radius = 0.16
			fruit_mesh.height = 0.22
			var angle := TAU * float(fruit_index) / 4.0
			var fruit_position := Vector3(cos(angle) * 0.92, 2.35 + float(fruit_index % 2) * 0.45, sin(angle) * 0.92)
			_add_endless_mesh(tree_root, fruit_mesh, fruit_colour, fruit_position)
		parent.add_child(tree_root)
		# Keep the tree as scenery and place a separate, reachable harvest bundle
		# beside its trunk. Players collect the visible fruit, not the whole tree.
		var harvest_root := Node3D.new()
		harvest_root.name = "Forage_" + tree_id + "_" + str(index)
		harvest_root.position = tree_position + Vector3(rng.randf_range(-1.6, 1.6), 0.0, rng.randf_range(-1.6, 1.6))
		var harvest_mesh := SphereMesh.new()
		harvest_mesh.radius = 0.22
		harvest_mesh.height = 0.30
		for fruit_index in range(3):
			var fruit_angle := TAU * float(fruit_index) / 3.0
			var fruit_position := Vector3(cos(fruit_angle) * 0.24, 0.24, sin(fruit_angle) * 0.24)
			_add_endless_mesh(harvest_root, harvest_mesh, fruit_colour, fruit_position)
		parent.add_child(harvest_root)
		_pickup_nodes.append({"node":harvest_root,"type":"food","name":fruit_name + " harvest from " + tree_name, "resource_id":String(tree_data.get("resource_id", tree_id + "_" + str(index))), "nutrition":int(tree_data.get("nutrition", 18))})
	var water_node := Node3D.new()
	water_node.name = "CleanWaterFlask"
	water_node.position = center + Vector3(rng.randf_range(-20.0, 20.0), 0.25, rng.randf_range(-20.0, 20.0))
	var flask := BoxMesh.new()
	flask.size = Vector3(0.24, 0.42, 0.2)
	_add_endless_mesh(water_node, flask, Color(0.22, 0.72, 0.9), Vector3(0.0, 0.25, 0.0))
	parent.add_child(water_node)
	_pickup_nodes.append({"node":water_node,"type":"water","name":"sealed clean water flask"})
	if rng.randi_range(0, 11) == 0:
		var cache := Node3D.new()
		cache.name = "HiddenRangerWeaponCache"
		cache.position = center + Vector3(rng.randf_range(-18.0, 18.0), 0.0, rng.randf_range(-18.0, 18.0))
		var case_mesh := BoxMesh.new()
		case_mesh.size = Vector3(0.72, 0.38, 0.5)
		_add_endless_mesh(cache, case_mesh, Color(0.12, 0.3, 0.22), Vector3(0.0, 0.25, 0.0))
		parent.add_child(cache)
		_pickup_nodes.append({"node":cache,"type":"weapon","name":"hidden ranger equipment case"})
	if rng.randi_range(0, 8) == 0:
		var ammo_cache := Node3D.new()
		ammo_cache.name = "RangerAmmunitionSupply"
		ammo_cache.position = center + Vector3(rng.randf_range(-18.0, 18.0), 0.0, rng.randf_range(-18.0, 18.0))
		var ammo_mesh := BoxMesh.new()
		ammo_mesh.size = Vector3(0.42, 0.24, 0.32)
		_add_endless_mesh(ammo_cache, ammo_mesh, Color(0.78, 0.62, 0.22), Vector3(0.0, 0.18, 0.0))
		parent.add_child(ammo_cache)
		_pickup_nodes.append({"node":ammo_cache,"type":"ammo","name":"ranger ammunition box"})


func _refresh_bandit_encounter() -> void:
	_clear_bandits()
	var scene_id := String(_scene_info.get("scene_id", ""))
	var verdant_encounter := scene_id in ["vg3", "vg4", "vg7"]
	if not _endless_roaming and not verdant_encounter:
		return
	var story_text := (String(_scene_info.get("text", "")) + " " + String(_scene_info.get("objective", ""))).to_lower()
	var hostile_words := ["bandit","gang","raider","poacher","smuggler","robber","hostage","ambush","blockade","interception","convoy","outpost","hostile","iron veil","armed intruder","raider camp","smuggler convoy","illegal weapons","hostile patrol"]
	var is_hostile_mission := false
	for word in hostile_words:
		if story_text.contains(word):
			is_hostile_mission = true
			break
	if not is_hostile_mission:
		return
	var names := ["Gang lookout","Outpost guard","Outpost captain","Flank scout","Supply route blocker","Veteran enforcer","Perimeter watcher","Armoured patrol","Field commander","Second lookout","Heavy guard","Operations leader","Trail interceptor","Rear-guard scout","Tactical enforcer","Squad coordinator"]
	var roles := ["Lookout","Armoured guard","Elite leader","Flanker","Scout"]
	var restraint_points := [1, 2, 3, 2, 1]
	# Larger encounters use a mixed squad rather than a few repeated opponents.
	# The cap keeps mobile performance predictable while progression adds pressure.
	var hostile_count := clampi(8 + int(floor(float(GameManager.get_survival_level()) / 2.0)), 8, 16)
	if _performance_profile == "cool":
		hostile_count = mini(hostile_count, 8)
	for index in range(hostile_count):
		var angle := (TAU / float(hostile_count)) * float(index)
		var spawn_radius := 13.5 + float(index % 4) * 1.4
		var spawn_position := _player_position + Vector3(cos(angle) * spawn_radius, 0.0, sin(angle) * spawn_radius - 5.0)
		var actor := _create_bandit_actor(spawn_position, index)
		var role_index := index % roles.size()
		_bandit_nodes.append({"node":actor,"restraint_points":restraint_points[role_index],"name":names[index],"phase":float(index) * 1.7,"role":roles[role_index]})
	var cache := Node3D.new()
	cache.name = "RangerWeaponCache"
	cache.position = _player_position + Vector3(3.2, 0.0, 2.5)
	var case_mesh := BoxMesh.new()
	case_mesh.size = Vector3(0.8, 0.42, 0.52)
	_add_endless_mesh(cache, case_mesh, Color(0.12, 0.3, 0.22), Vector3(0.0, 0.28, 0.0))
	_stage.add_child(cache)
	_pickup_nodes.append({"node":cache,"type":"weapon","name":"ranger equipment case"})
	combat_event.emit(
		"Hostile group detected. %d attackers are active. Collect the ranger equipment case, use cover and secure every attacker. Keep civilians and wildlife clear." % hostile_count,
		"warning_soft"
	)


func _create_bandit_actor(spawn_position: Vector3, index: int) -> Node3D:
	var actor := Node3D.new()
	actor.name = "HostileBandit_" + str(index + 1)
	actor.position = spawn_position
	var coat := Color(0.24, 0.12, 0.12) if index % 2 == 0 else Color(0.16, 0.18, 0.2)
	var body := CapsuleMesh.new()
	body.radius = 0.34
	body.height = 1.2
	_add_endless_mesh(actor, body, coat, Vector3(0.0, 0.95, 0.0))
	var head := SphereMesh.new()
	head.radius = 0.25
	head.height = 0.42
	_add_endless_mesh(actor, head, Color(0.56, 0.36, 0.25), Vector3(0.0, 1.72, 0.0))
	var arm := BoxMesh.new()
	arm.size = Vector3(0.18, 0.62, 0.2)
	_add_endless_mesh(actor, arm, coat.darkened(0.15), Vector3(-0.43, 1.05, 0.0))
	_add_endless_mesh(actor, arm, coat.darkened(0.15), Vector3(0.43, 1.05, 0.0))
	var leg := BoxMesh.new()
	leg.size = Vector3(0.22, 0.65, 0.25)
	_add_endless_mesh(actor, leg, Color(0.12, 0.12, 0.13), Vector3(-0.17, 0.32, 0.0))
	_add_endless_mesh(actor, leg, Color(0.12, 0.12, 0.13), Vector3(0.17, 0.32, 0.0))
	var weapon_grip := BoxMesh.new()
	weapon_grip.size = Vector3(0.12, 0.16, 0.38)
	_add_endless_mesh(actor, weapon_grip, Color(0.08, 0.09, 0.1), Vector3(0.48, 1.12, -0.12))
	var weapon_barrel := CylinderMesh.new()
	weapon_barrel.top_radius = 0.035
	weapon_barrel.bottom_radius = 0.035
	weapon_barrel.height = 0.32
	var barrel_node := _add_endless_mesh(actor, weapon_barrel, Color(0.12, 0.13, 0.14), Vector3(0.48, 1.15, -0.36))
	barrel_node.rotation.x = PI * 0.5
	var marker := SphereMesh.new()
	marker.radius = 0.08
	marker.height = 0.12
	var alert := _add_endless_mesh(actor, marker, Color(0.95, 0.22, 0.12), Vector3(0.0, 2.08, 0.0))
	var alert_material := alert.material_override as StandardMaterial3D
	alert_material.emission_enabled = true
	alert_material.emission = Color(0.72, 0.08, 0.04)
	_stage.add_child(actor)
	return actor


func _clear_bandits() -> void:
	for entry in _bandit_nodes:
		var actor := entry.get("node") as Node3D
		if is_instance_valid(actor):
			actor.queue_free()
	_bandit_nodes.clear()


func _is_dangerous_wildlife(entry: Dictionary) -> bool:
	var kind := String(entry.get("kind", "")).to_lower()
	if kind in ["crocodile", "wild_boar", "bear", "tiger", "lion", "canid", "snake", "python", "scorpion"]:
		return true
	# Small cats and red pandas are not treated as hostile threats. The
	# large leopard species retain their wildlife-warning behaviour.
	if kind == "cat":
		return String(entry.get("species", "")).to_lower().contains("leopard")
	return false


func _update_bandits(delta: float) -> void:
	if not active:
		return
	if is_in_safe_lobby():
		for entry in _bandit_nodes:
			var safe_actor := entry.get("node") as Node3D
			if is_instance_valid(safe_actor):
				safe_actor.visible = false
		return
	for index in range(_bandit_nodes.size() - 1, -1, -1):
		var entry: Dictionary = _bandit_nodes[index]
		var actor := entry.get("node") as Node3D
		if not is_instance_valid(actor):
			_bandit_nodes.remove_at(index)
			continue
		var web_trapped_timer := float(entry.get("web_trapped_timer", 0.0))
		if web_trapped_timer > 0.0:
			entry["web_trapped_timer"] = maxf(0.0, web_trapped_timer - delta)
			_bandit_nodes[index] = entry
			continue
		actor.visible = true
		var offset := _player_position - actor.position
		offset.y = 0.0
		var distance := offset.length()
		if distance > 3.8 and distance < 20.0:
			# Each hostile role uses a different approach pattern. The lookout
			# circles to pressure the player's route, the armoured guard advances
			# steadily, and the leader uses faster flanking movement.
			var role := String(entry.get("role", "Lookout"))
			var approach_speed := 0.55
			var flank_strength := 0.0
			if role == "Lookout":
				approach_speed = 0.48
				flank_strength = 0.62
			elif role == "Armoured guard":
				approach_speed = 0.40
				flank_strength = 0.12
			elif role == "Elite leader":
				approach_speed = 0.68
				flank_strength = 0.52
			elif role == "Flanker":
				approach_speed = 0.76
				flank_strength = 0.92
			elif role == "Scout":
				approach_speed = 0.62
				flank_strength = 0.78
			var separation := Vector3.ZERO
			for other_index in range(_bandit_nodes.size()):
				if other_index == index:
					continue
				var other_actor := _bandit_nodes[other_index].get("node") as Node3D
				if not is_instance_valid(other_actor):
					continue
				var away := actor.position - other_actor.position
				away.y = 0.0
				var spacing := away.length()
				if spacing > 0.01 and spacing < 1.8:
					separation += away.normalized() * ((1.8 - spacing) / 1.8)
			var approach_direction := offset.normalized()
			var flank_direction := Vector3(-approach_direction.z, 0.0, approach_direction.x)
			if int(round(float(entry.get("phase", 0.0)) * 10.0)) % 2 == 0:
				flank_direction = -flank_direction
			var move_direction := (approach_direction + flank_direction * flank_strength + separation * 1.25).normalized()
			actor.position += move_direction * delta * approach_speed
			actor.rotation.y = atan2(offset.x, offset.z)
		elif distance <= 3.8 and _bandit_attack_cooldown <= 0.0:
			_bandit_attack_cooldown = 2.4
			# Solid environmental cover must matter during close encounters too.
			# A blocked strike still spends the enemy's attack window, giving the
			# player a fair chance to reposition instead of taking unavoidable damage.
			if not _has_cover_from(actor.position):
				var bandit_damage := 4 if is_instance_valid(_niharika_rig) else 8
				_apply_guardian_damage(bandit_damage)



func get_contextual_actions() -> Dictionary:
	var boarded_vehicle := is_instance_valid(_boarded_vehicle)
	var actions := {"pickup":false,"equip":false,"attack":false,"fire":false,"firecraft":false,"flight":false,"teleport":false,"teleport_return":false,"power":false,"weapons":false,"eat":_food_count > 0,"drink":_water_count > 0,"rest":false,"vehicle":_aircraft_pass_active or is_free_vehicle_mode_active() or boarded_vehicle,"aircraft":_aircraft_pass_active,"vehicle_exit":is_free_vehicle_mode_active() or boarded_vehicle,"vehicle_workshop":false,"building_enter":false,"building_exit":false,"building_name":""}
	if _inside_building:
		actions["building_exit"] = true
		actions["building_name"] = String(_active_building_data.get("name", "Ranger Station")) if not _active_building_data.is_empty() else "Ranger Station"
		var service_id := _nearest_station_service()
		if not service_id.is_empty():
			actions["station_service"] = service_id
		return actions
	var nearest_building_distance := 8.0
	for obstacle in _building_collision_obstacles:
		if not obstacle.has("entrance"):
			continue
		var entrance: Vector3 = obstacle["entrance"]
		var entrance_distance := Vector2(_player_position.x - entrance.x, _player_position.z - entrance.z).length()
		if entrance_distance <= nearest_building_distance:
			nearest_building_distance = entrance_distance
			actions["building_enter"] = true
			actions["building_name"] = String(obstacle.get("name", "Building"))
	var avatar_id := String(GameManager.settings.get("avatar", "kuldeep")).to_lower()
	var special_profile := avatar_id in ["kuldeep", "kavyanshu"]
	var special_account := String(GameManager.settings.get("account_mode", "guest")).to_lower() == "online"
	var mission_text := (String(_scene_info.get("header", "")) + " " + String(_scene_info.get("objective", "")) + " " + String(_scene_info.get("text", ""))).to_lower()
	var flight_context := false
	for keyword in ["roof rescue", "rooftop rescue", "high-rise rescue", "tower rescue", "airlift", "aircraft medical supply", "cliff rescue", "ravine rescue", "ridge rescue", "high canopy flight rescue", "broken bridge", "collapsed bridge", "elevated platform", "upper platform"]:
		if mission_text.contains(keyword):
			flight_context = true
			break
	var fire_context := false
	for keyword in ["signal fire", "light a fire", "campfire", "cold camp", "fire beacon", "sheltered camp", "rescue signal"]:
		if mission_text.contains(keyword):
			fire_context = true
			break
	# In the single Endless Adventure, the player's assigned flight and
	# teleport powers are travel controls, not mission-menu rewards.
	actions["flight"] = special_profile and special_account and flight_context and not _team_mission_active
	actions["teleport"] = special_profile and special_account and _teleport_block_reason().is_empty() and not _teleport_return_available
	actions["teleport_return"] = special_profile and special_account and _teleport_return_available and not _team_mission_active
	actions["firecraft"] = avatar_id in ["kuldeep", "kavyanshu"] and special_account and fire_context and current not in ["deep_river", "river", "swamp", "storm", "waterfall"] and not _signal_fire_active
	if current == "city" and not boarded_vehicle and not is_free_vehicle_mode_active():
		actions["vehicle_workshop"] = Vector2(_player_position.x - VEHICLE_WORKSHOP_POSITION.x, _player_position.z - VEHICLE_WORKSHOP_POSITION.z).length() <= 6.5
	if not boarded_vehicle:
		for vehicle_entry in _vehicle_roots:
			var nearby_vehicle := vehicle_entry.get("node") as Node3D
			if is_instance_valid(nearby_vehicle) and _player_position.distance_to(nearby_vehicle.position) <= 8.0:
				actions["vehicle"] = true
				break
	if bool(actions.get("vehicle_workshop", false)):
		actions["vehicle"] = false
	var nearest_pickup := 999.0
	for index in range(_pickup_nodes.size() - 1, -1, -1):
		var entry: Dictionary = _pickup_nodes[index]
		var node := entry.get("node") as Node3D
		if not is_instance_valid(node):
			_pickup_nodes.remove_at(index)
			continue
		var distance := _player_position.distance_to(node.position)
		if distance < nearest_pickup:
			nearest_pickup = distance
			if String(entry.get("type", "")) == "weapon":
				actions["equip"] = distance <= 4.2
			else:
				actions["pickup"] = distance <= 3.8
	var nearest_bandit := 999.0
	for entry in _bandit_nodes:
		var actor := entry.get("node") as Node3D
		if is_instance_valid(actor):
			nearest_bandit = minf(nearest_bandit, _player_position.distance_to(actor.position))
	
	var nearest_dangerous_wildlife := 999.0
	for entry in _animal_roots:
		if not _is_dangerous_wildlife(entry):
			continue
		var animal := entry.get("node") as Node3D
		if is_instance_valid(animal):
			nearest_dangerous_wildlife = minf(nearest_dangerous_wildlife, _player_position.distance_to(animal.position))
	actions["attack"] = nearest_bandit <= 4.2 and not is_in_safe_lobby()
	# Rest is available only in a quiet, safe area, with supplies
	# and no hostile person or dangerous wildlife close enough to interrupt.
	var nearest_hostile := nearest_bandit
	for entry in _animal_roots:
		if not _is_dangerous_wildlife(entry):
			continue
		var threat_node := entry.get("node") as Node3D
		if is_instance_valid(threat_node):
			nearest_hostile = minf(nearest_hostile, _player_position.distance_to(threat_node.position))
	actions["rest"] = nearest_hostile > 12.0 and _wildlife_threat_state == "clear" and current not in ["deep_river", "storm"] and _food_count > 0 and _water_count > 0
	var wildlife_threat_active := _wildlife_threat_state in ["stalking", "charging", "attack"] and nearest_dangerous_wildlife <= 24.0
	var hostile_target_in_range := nearest_bandit <= 24.0 or wildlife_threat_active
	actions["fire"] = hostile_target_in_range and not is_in_safe_lobby() and not _selected_weapon.is_empty() and _weapon_ammo > 0
	actions["weapons"] = not is_in_safe_lobby() and not _owned_weapons.is_empty() and hostile_target_in_range
	return actions


func service_nearby_vehicle() -> Dictionary:
	if current != "city" or Vector2(_player_position.x - VEHICLE_WORKSHOP_POSITION.x, _player_position.z - VEHICLE_WORKSHOP_POSITION.z).length() > 6.5:
		return {"success":false,"message":"Move to the marked Vehicle Workshop in the city to service a vehicle."}
	if is_instance_valid(_boarded_vehicle):
		return {"success":false,"message":"Step out of the vehicle before requesting workshop repairs."}
	var nearest_index := -1
	var nearest_distance := 12.0
	for index in range(_vehicle_roots.size()):
		var entry: Dictionary = _vehicle_roots[index]
		var vehicle := entry.get("node") as Node3D
		if not is_instance_valid(vehicle):
			continue
		var distance := Vector2(_player_position.x - vehicle.position.x, _player_position.z - vehicle.position.z).length()
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_index = index
	if nearest_index < 0:
		return {"success":false,"message":"Bring a ranger vehicle into the workshop bay before requesting repairs."}
	var selected: Dictionary = _vehicle_roots[nearest_index]
	var current_condition := int(selected.get("condition", VEHICLE_MAX_CONDITION))
	var vehicle_name := String(selected.get("name", "Ranger vehicle"))
	if current_condition >= VEHICLE_MAX_CONDITION:
		return {"success":true,"action_performed":false,"message":vehicle_name + " is already in good condition. No repair parts were used."}
	var repair_source := ""
	var repair_amount := 100
	if _recovered_supply_count > 0:
		_recovered_supply_count -= 1
		repair_source = "one recovered parts crate"
		repair_amount = 60
	else:
		var inventory := GameManager.get_shop_inventory()
		var repair_item_id := ""
		var repair_item: Dictionary = {}
		for stored_id in inventory:
			if int(inventory.get(stored_id, 0)) <= 0:
				continue
			var candidate := NightriftEconomy.shop_item(String(stored_id))
			if String(candidate.get("use", "")) == "vehicle_repair":
				repair_item_id = String(stored_id)
				repair_item = candidate
				break
		if repair_item_id.is_empty():
			return {"success":false,"message":"Vehicle repairs need a recovered parts crate or a purchased repair supply. No item was consumed."}
		var kit_result: Dictionary = GameManager.use_shop_item(repair_item_id)
		if not bool(kit_result.get("success", false)):
			return kit_result
		repair_source = "one " + String(repair_item.get("name", "repair supply"))
		repair_amount = maxi(1, int(repair_item.get("amount", 40)))
	var repaired_condition := mini(VEHICLE_MAX_CONDITION, current_condition + repair_amount)
	selected["condition"] = repaired_condition
	_vehicle_roots[nearest_index] = selected
	return {"success":true,"action_performed":true,"message":vehicle_name + " repaired to " + str(repaired_condition) + " percent condition. Used " + repair_source + "."}


func use_nearby_vehicle() -> Dictionary:
	if is_free_vehicle_mode_active():
		var ended_kind := _free_vehicle_mode
		var final_status := get_free_vehicle_status()
		end_free_vehicle_mode()
		var end_label := "Car race" if ended_kind == "car" else ("Bike race" if ended_kind == "bike" else "Airplane flight")
		return {"success":true,"message":end_label + " ended. Distance travelled: %d metres. Time: %d seconds." % [int(final_status.get("distance",0.0)), int(final_status.get("elapsed",0.0))]}
	if is_instance_valid(_boarded_vehicle):
		_boarded_vehicle.position = _player_position
		_boarded_vehicle = null
		_boarded_vehicle_kind = ""
		_player_position += Vector3(0.0, 0.0, 2.8)
		if _endless_roaming:
			_ensure_endless_chunks()
		_record_travel_position()
		if is_instance_valid(_avatar_rig):
			_avatar_rig.visible = true
			_sync_avatar()
		return {"success":true,"message":"You stepped out of the vehicle. It is parked beside you and ready to use again."}
	var best_index := -1
	var best_distance := 8.0
	for index in range(_vehicle_roots.size()):
		var entry: Dictionary = _vehicle_roots[index]
		var vehicle := entry.get("node") as Node3D
		if not is_instance_valid(vehicle):
			continue
		var distance := _player_position.distance_to(vehicle.position)
		if distance < best_distance:
			best_distance = distance
			best_index = index
	if best_index < 0 and _aircraft_pass_active:
		_mission_airlift_completed = true
		_player_position += Vector3(0.0, 0.0, -72.0)
		_sync_avatar()
		_record_travel_position()
		_ensure_endless_chunks()
		vehicle_sound_requested.emit("vehicle_aircraft")
		return {"success":true,"message":"The rescue aircraft carries you to its next marked landing zone. You can continue travelling from there."}
	if best_index < 0:
		return {"success":false,"message":"Move closer to a marked ranger vehicle, or wait for the rescue aircraft, to travel."}
	var selected: Dictionary = _vehicle_roots[best_index]
	_boarded_vehicle = selected.get("node") as Node3D
	_boarded_vehicle_kind = String(selected.get("kind", "jeep"))
	_boarded_vehicle.position = _player_position
	_boarded_vehicle.rotation.y = _angle
	if is_instance_valid(_avatar_rig):
		_avatar_rig.visible = false
	_last_vehicle_nearby_name = ""
	vehicle_sound_requested.emit("vehicle_engine")
	return {"success":true,"message":"You boarded the " + String(selected.get("name", "ranger vehicle")) + ". Use the normal movement controls to drive it along the route. Choose Exit Vehicle when you want to get out."}


func collect_nearby_item() -> Dictionary:
	var best_index := -1
	var best_distance := 3.8
	for index in range(_pickup_nodes.size()):
		var entry: Dictionary = _pickup_nodes[index]
		var node := entry.get("node") as Node3D
		if not is_instance_valid(node) or String(entry.get("type", "")) == "weapon":
			continue
		var distance := _player_position.distance_to(node.position)
		if distance < best_distance:
			best_distance = distance
			best_index = index
	if best_index < 0:
		return {"success":false,"message":"No food or water is close enough to collect."}
	var entry: Dictionary = _pickup_nodes[best_index]
	var node := entry.get("node") as Node3D
	var item_name := String(entry.get("name", "forest food"))
	var item_type := String(entry.get("type", "food"))
	if item_type == "water":
		_water_count += 1
	elif item_type == "ammo":
		_weapon_ammo += 8
		_save_rescue_tool_loadout()
	elif item_type == "supplies":
		_recovered_supply_count += 1
		_mission_delivery_crates_collected += 1
	else:
		_food_count += 1
	if is_instance_valid(node):
		node.queue_free()
	_pickup_nodes.remove_at(best_index)
	return {"success":true,"message":"Collected " + item_name + ". Food portions: " + str(_food_count) + ". Clean water flasks: " + str(_water_count) + ". Ammunition: " + str(_weapon_ammo) + ". Recovered supply crates: " + str(_recovered_supply_count) + ". Only verified in-game edible plants are gathered; no animal is hunted."}


func has_recovered_delivery_supply() -> bool:
	return _mission_delivery_crates_collected > 0

func consume_delivery_supply_for_handoff() -> bool:
	if _mission_delivery_crates_collected <= 0:
		return false
	_mission_delivery_crates_collected -= 1
	return true

func pickup_nearby_weapon() -> Dictionary:
	for index in range(_pickup_nodes.size()):
		var entry: Dictionary = _pickup_nodes[index]
		if String(entry.get("type", "")) != "weapon":
			continue
		var node := entry.get("node") as Node3D
		if not is_instance_valid(node):
			continue
		if _player_position.distance_to(node.position) > 4.2:
			continue
		var choices := ["Ranger Sidearm","Ranger Carbine","Ranger Shotgun","Guardian Pulse Launcher","Ranger Bow","Rescue Net Launcher"]
		var weapon_name := String(choices[randi_range(0, choices.size() - 1)])
		if not _owned_weapons.has(weapon_name):
			_owned_weapons.append(weapon_name)
		_selected_weapon = weapon_name
		_weapon_ammo += 12
		_save_rescue_tool_loadout()
		node.queue_free()
		_pickup_nodes.remove_at(index)
		return {"success":true,"message":"Equipped " + _selected_weapon + ". Rescue-tool charges: " + str(_weapon_ammo) + ". Your loadout is saved."}
	return {"success":false,"message":"No ranger equipment case is close enough."}


func cycle_weapon() -> Dictionary:
	if _owned_weapons.is_empty():
		return {"success":false,"message":"No ranger weapon has been collected yet."}
	var index := _owned_weapons.find(_selected_weapon)
	_selected_weapon = _owned_weapons[posmod(index + 1, _owned_weapons.size())]
	_save_rescue_tool_loadout()
	return {"success":true,"message":"Selected " + _selected_weapon + ". Rescue-tool charges: " + str(_weapon_ammo) + "."}


func _spawn_combat_flash(world_position: Vector3, flash_colour: Color) -> void:
	if _stage == null:
		return
	var flash := MeshInstance3D.new()
	var flash_mesh := SphereMesh.new()
	flash_mesh.radius = 0.28
	flash_mesh.height = 0.28
	flash.mesh = flash_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = flash_colour
	material.emission_enabled = true
	material.emission = flash_colour
	flash.material_override = material
	flash.position = world_position
	_stage.add_child(flash)
	var tween := create_tween()
	tween.tween_property(flash, "scale", Vector3.ONE * 1.8, 0.16)
	tween.tween_callback(flash.queue_free)


func _spawn_stolen_supplies(drop_position: Vector3) -> void:
	var crate := Node3D.new()
	crate.name = "RecoveredStolenSupplies"
	crate.position = drop_position + Vector3(1.2, 0.0, 0.6)
	var box := BoxMesh.new()
	box.size = Vector3(0.9, 0.55, 0.65)
	_add_endless_mesh(crate, box, Color(0.62, 0.46, 0.22), Vector3(0.0, 0.32, 0.0))
	_stage.add_child(crate)
	_pickup_nodes.append({"node":crate,"type":"supplies","name":"recovered village food and medical supplies"})



func _hostile_action_is_authorized() -> bool:
	var mission_text := (String(_scene_info.get("header", "")) + " " + String(_scene_info.get("objective", "")) + " " + String(_scene_info.get("text", ""))).to_lower()
	for keyword in ["hostile", "raider", "gang", "attacker", "outpost", "interception", "stolen supplies", "hostile camp", "threatening", "under hostile fire", "perimeter defence"]:
		if mission_text.contains(keyword):
			return true
	return false

func attack_nearby_bandit() -> Dictionary:
	if not _hostile_action_is_authorized():
		return {"success":false,"message":"This mission does not call for a restraint action. Follow the Mission Guide and use actions only when the objective requires them."}
	if _combat_cooldown > 0.0:
		return {"success":false,"message":"Wait for the action to finish."}
	var best_index := -1
	var best_distance := 4.2
	for index in range(_bandit_nodes.size()):
		var actor := _bandit_nodes[index].get("node") as Node3D
		if is_instance_valid(actor):
			var distance := _player_position.distance_to(actor.position)
			if distance < best_distance:
				best_distance = distance
				best_index = index
	if best_index < 0:
		return {"success":false,"message":"No hostile attacker is close enough to restrain."}
	_combat_cooldown = 0.7
	return _apply_hostile_restraint(best_index, 1, 12.0, "Close-range restraint")


func _apply_hostile_restraint(target_index: int, restraint_strength: int, hold_seconds: float, method_name: String) -> Dictionary:
	if target_index < 0 or target_index >= _bandit_nodes.size():
		return {"success":false,"message":"The hostile target is no longer in range."}
	if is_instance_valid(_avatar_rig):
		_avatar_rig.apply_scene_action("fire" if method_name == "Rescue net" else "attack")
	if is_instance_valid(_niharika_rig):
		_niharika_rig.apply_scene_action("warning")
	var entry: Dictionary = _bandit_nodes[target_index]
	var actor := entry.get("node") as Node3D
	var enemy_name := String(entry.get("name", "Hostile attacker"))
	var remaining_points := maxi(0, int(entry.get("restraint_points", 1)) - restraint_strength)
	if is_instance_valid(actor):
		_spawn_combat_flash(actor.position + Vector3(0.0, 1.0, 0.0), Color(0.25, 0.82, 0.95))
	if remaining_points <= 0:
		if is_instance_valid(actor):
			actor.visible = false
			actor.queue_free()
		_bandit_nodes.remove_at(target_index)
		var remaining_enemies := _bandit_nodes.size()
		var complete := remaining_enemies == 0
		var result_message := enemy_name + " is safely restrained and ready for ranger handover. No one is injured. "
		if complete:
			result_message += "All hostile attackers are secured. The combat objective is complete; move to the gold mission marker."
		else:
			result_message += str(remaining_enemies) + " hostile attacker(s) remain. Keep civilians behind cover."
		return {"success":true,"restrained":true,"hostile_person":true,"encounter_complete":complete,"remaining_enemies":remaining_enemies,"enemy_name":enemy_name,"message":result_message}
	entry["restraint_points"] = remaining_points
	entry["web_trapped_timer"] = maxf(float(entry.get("web_trapped_timer", 0.0)), hold_seconds)
	_bandit_nodes[target_index] = entry
	return {"success":true,"restrained":true,"hostile_person":true,"encounter_complete":false,"remaining_enemies":_bandit_nodes.size(),"enemy_name":enemy_name,"message":method_name + " catches " + enemy_name + ". Keep the pressure on while the target is held; " + str(remaining_points) + " more restraint point(s) are needed to secure this attacker. No one is injured."}


func fire_at_bandit() -> Dictionary:
	if _selected_weapon.is_empty():
		return {"success":false,"message":"Choose a rescue tool from a supply case first."}
	if _weapon_ammo <= 0:
		return {"success":false,"message":"Your rescue-tool charges are empty. Find another supply case."}
	# Peaceful and threatened wildlife are never targeted. A harmless sound-and-light
	# deterrent creates distance and lets the animal leave without injury.
	if _wildlife_threat_state in ["stalking", "charging", "attack"]:
		var deterrent_result := activate_wildlife_deterrent()
		return {"success":bool(deterrent_result.get("success", false)),"sound":"warning_soft","message":"A safe sound-and-light deterrent guides the animal away. Wildlife is not injured. " + String(deterrent_result.get("message", ""))}
	if not _hostile_action_is_authorized():
		return {"success":false,"sound":"warning_soft","message":"This mission does not call for a rescue restraint. Follow the Mission Guide and use tools only when the objective requires them."}
	if _weapon_cooldown > 0.0:
		return {"success":false,"message":"The selected rescue tool is recharging. Wait a moment before using it again."}
	var tool_id := _weapon_id_for_name(_selected_weapon)
	var tool_rules: Dictionary = RESCUE_TOOL_RULES.get(tool_id, {})
	var effective_range := float(tool_rules.get("range", 12.0))
	var best_index := -1
	var best_distance := effective_range
	for index in range(_bandit_nodes.size()):
		var actor := _bandit_nodes[index].get("node") as Node3D
		if is_instance_valid(actor):
			var distance := _player_position.distance_to(actor.position)
			if distance < best_distance:
				best_distance = distance
				best_index = index
	if best_index < 0:
		return {"success":false,"message":"No authorised hostile target is within this tool's safe operating range. Never target civilians or wildlife."}
	_weapon_cooldown = 0.55
	_weapon_ammo -= 1
	_save_rescue_tool_loadout()
	var strength := int(tool_rules.get("strength", 1))
	var method_name := String(tool_rules.get("method", "Rescue Restraint"))
	var result := _apply_hostile_restraint(best_index, strength, 18.0, method_name)
	result["sound"] = "web_shot"
	result["message"] = String(result.get("message", "")) + " " + _selected_weapon + " charges remaining: " + str(_weapon_ammo) + "."
	return result

func rest_at_safe_camp() -> Dictionary:
	if current in ["deep_river", "storm"]:
		return {"success":false,"message":"This is not a safe place to rest. Move away from the dangerous water or storm first."}
	if _food_count <= 0 or _water_count <= 0:
		return {"success":false,"message":"Rest requires one food portion and one clean-water flask."}
	for entry in _bandit_nodes:
		var hostile := entry.get("node") as Node3D
		if is_instance_valid(hostile) and _player_position.distance_to(hostile.position) <= 12.0:
			return {"success":false,"message":"A hostile threat is nearby. Move to safety before resting."}
	for entry in _animal_roots:
		if not _is_dangerous_wildlife(entry):
			continue
		var animal := entry.get("node") as Node3D
		if is_instance_valid(animal) and _player_position.distance_to(animal.position) <= 12.0:
			return {"success":false,"message":"Dangerous wildlife is nearby. Create distance before resting."}
	_food_count -= 1
	_water_count -= 1
	_hunger_level = mini(100, _hunger_level + 28)
	_thirst_level = mini(100, _thirst_level + 36)
	_survival_health = mini(SURVIVAL_MAX_HEALTH, _survival_health + 30)
	survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
	return {"success":true,"message":"You rested at the ranger point, ate one food portion and drank clean water. Health restored by up to 30 points. Hunger: " + str(_hunger_level) + " percent. Thirst: " + str(_thirst_level) + " percent. Remaining food: " + str(_food_count) + ". Remaining water: " + str(_water_count) + "."}


func _process_survival_needs(delta: float) -> void:
	# Needs drain only in Endless Survival, never during story scenes.
	if not _endless_roaming or not active:
		return
	_needs_tick += delta
	while _needs_tick >= 60.0:
		_needs_tick -= 60.0
		_hunger_level = maxi(0, _hunger_level - 1)
		_thirst_level = maxi(0, _thirst_level - 1)
	if _hunger_level <= 0 or _thirst_level <= 0:
		_deprivation_tick += delta
		if _deprivation_tick >= 12.0:
			_deprivation_tick = 0.0
			_survival_health = maxi(0, _survival_health - 2)
			survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
	else:
		_deprivation_tick = 0.0


func get_survival_needs_status() -> Dictionary:
	return {"hunger":_hunger_level,"thirst":_thirst_level,"food":_food_count,"water":_water_count}

func use_food() -> Dictionary:
	if _food_count <= 0:
		return {"success":false,"message":"No gathered food is available."}
	_food_count -= 1
	_hunger_level = mini(100, _hunger_level + 38)
	_survival_health = mini(SURVIVAL_MAX_HEALTH, _survival_health + 12)
	survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
	return {"success":true,"message":"You ate a portion of verified in-game forest food. Health restored. Hunger: " + str(_hunger_level) + " percent. Food portions remaining: " + str(_food_count) + "."}


func drink_clean_water() -> Dictionary:
	if _water_count <= 0:
		return {"success":false,"message":"No clean water flask is available."}
	_water_count -= 1
	_thirst_level = mini(100, _thirst_level + 48)
	_survival_health = mini(SURVIVAL_MAX_HEALTH, _survival_health + 5)
	survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
	return {"success":true,"message":"You drank clean stored water. Thirst: " + str(_thirst_level) + " percent. Water flasks remaining: " + str(_water_count) + "."}


func can_use_purchased_supply(item_id: String) -> bool:
	var item := NightriftEconomy.shop_item(item_id)
	if item.is_empty():
		return false
	match String(item.get("use", "")):
		"heal":
			return _survival_health < SURVIVAL_MAX_HEALTH
		"hydrate":
			return _thirst_level < 100
		"feed":
			return _hunger_level < 100
	return false


func apply_purchased_supply(item_id: String) -> Dictionary:
	var item := NightriftEconomy.shop_item(item_id)
	if item.is_empty():
		return {"success":false,"message":"This supply is not available in your field catalogue."}
	var amount := maxi(0, int(item.get("amount", 0)))
	var item_name := String(item.get("name", "Field supply"))
	match String(item.get("use", "")):
		"heal":
			_survival_health = mini(SURVIVAL_MAX_HEALTH, _survival_health + amount)
			_survival_health = maxi(0, _survival_health)
			survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
			return {"success":true,"message":item_name + " used. Health restored to " + str(_survival_health) + " of " + str(SURVIVAL_MAX_HEALTH) + "."}
		"hydrate":
			_thirst_level = mini(100, _thirst_level + amount)
			return {"success":true,"message":item_name + " used. Thirst restored to " + str(_thirst_level) + " percent."}
		"feed":
			_hunger_level = mini(100, _hunger_level + amount)
			_survival_health = mini(SURVIVAL_MAX_HEALTH, _survival_health + 5)
			survival_health_changed.emit(_survival_health, SURVIVAL_MAX_HEALTH)
			return {"success":true,"message":item_name + " used. Hunger restored to " + str(_hunger_level) + " percent."}
	return {"success":false,"message":"This supply has no active use in the current field system."}

func _add_endless_mesh(parent: Node3D, mesh: Mesh, colour: Color, position: Vector3) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.82
	instance.material_override = material
	instance.position = position
	parent.add_child(instance)
	return instance
