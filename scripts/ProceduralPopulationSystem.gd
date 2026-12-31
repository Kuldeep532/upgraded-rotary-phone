class_name ProceduralPopulationSystem
extends Node3D
## Deterministic ambient human life for streamed regions. Only a small nearby
## group is instantiated; scene profiles can vary without loading extra assets.

const LIFE_SCENES := [
	"morning_market_opening","vegetable_stall_trade","fruit_market_shopping","family_grocery_trip","street_vendor_setup","delivery_parcel_handoff","bus_stop_waiting","taxi_pickup","school_arrival","school_breaktime","teacher_corridor_duty","library_reading_hour","college_campus_walk","campus_group_study","hospital_visiting_hour","clinic_queue","pharmacy_pickup","nurse_supply_round","fire_station_shift_change","police_dispatch_briefing",
	"ranger_station_checkin","rescue_team_equipment_check","community_meeting","community_water_distribution","shelter_meal_service","shelter_registration","hotel_guest_arrival","hotel_lobby_conversation","restaurant_lunch_service","bakery_morning_delivery","post_office_counter","bank_customer_queue","courthouse_public_helpdesk","museum_guided_visit","gallery_art_viewing","cinema_ticket_queue","theatre_rehearsal","stadium_training","sports_ground_practice","park_family_walk",
	"children_playground_visit","parent_child_walk","grandparent_child_walk","school_bus_dropoff","school_bus_pickup","student_safe_return","lost_child_reunited","family_photo_stop","friends_conversation","neighbour_greeting","elderly_walk_support","wheelchair_assistance","first_aid_volunteer_help","community_clean_up","tree_planting_group","garden_care","greenhouse_seedling_work","farm_market_loading","farm_family_break","rural_well_water_collection",
	"riverbank_fishing_watch","river_clean_up_team","lake_observation_group","birdwatching_walk","wildlife_research_notes","forest_guide_briefing","forest_trail_hikers","lost_hiker_search_party","camp_setup","campfire_cooking","camp_water_refill","ranger_patrol_change","mountain_weather_check","mountain_rescue_preparation","cave_research_team","waterfall_photo_visit","bridge_inspection_team","trail_repair_workers","bamboo_harvest_workers","forest_nursery_volunteers",
	"monsoon_shelter_preparation","flood_warning_gathering","flood_evacuation_queue","rescue_boat_boarding","marina_dock_workers","boat_crew_preparation","lighthouse_maintenance","coastal_weather_observation","island_fishing_village","island_supply_delivery","beach_cleanup_volunteers","reef_research_team","aquarium_staff_round","water_treatment_shift","recycling_sorting_team","power_station_maintenance",
	"factory_shift_change","warehouse_inventory_team","construction_site_break","road_repair_crew","traffic_control_team","metro_platform_waiting","rail_platform_assistance","bus_depot_dispatch","airport_checkin_queue","airport_ground_crew","hangar_maintenance","parking_garage_attendant","fuel_station_service","market_evening_close","street_food_evening","night_security_patrol","night_ranger_check","night_shelter_check","night_shift_hospital","night_train_waiting",
	"festival_decoration_group","temple_visitor_walk","temple_volunteer_service","meditation_hall_arrival","heritage_site_tour","public_fountain_visit","town_square_gathering","community_music_practice","school_science_fair","university_lab_team","research_sample_transfer","weather_station_report","emergency_radio_repair","rescue_convoy_staging","medical_convoy_loading","supply_convoy_unloading","neighbourhood_safe_return","storm_damage_inspection","power_outage_support","morning_commuter_flow"
]

const CITY_ROLES := ["male_volunteer","female_volunteer","visitor_woman","teacher","elder_man","elder_woman","school_boy","school_girl","tara","veer","sanya","rao","dev_elder"]
const WILDERNESS_ROLES := ["male_volunteer","female_volunteer","forest_guide","teacher","elder_man","elder_woman","visitor_woman"]
var _walkers: Array[Dictionary] = []
var _scene_name := ""
var _elapsed := 0.0

func configure(region: Dictionary, center: Vector3 = Vector3.ZERO) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(region.get("seed", 1)) ^ 0x5A17C3
	var setting := String(region.get("setting", "jungle"))
	var city := setting == "city"
	var baseline_count := rng.randi_range(4, 6) if city else rng.randi_range(2, 4)
	var logical_population := baseline_count * 100
	var count := rng.randi_range(12, 16) if city else rng.randi_range(6, 9)
	var crowd_count := mini(logical_population, 96 if city else 56)
	set_meta("human_population_multiplier", 100)
	set_meta("human_population_virtual_count", logical_population)
	set_meta("human_population_visible_detail_count", count)
	set_meta("human_population_low_detail_count", crowd_count)
	_scene_name = String(LIFE_SCENES[rng.randi_range(0, LIFE_SCENES.size() - 1)])
	set_meta("life_scene_name", _scene_name)
	set_meta("life_scene_catalogue_size", LIFE_SCENES.size())
	set_meta("human_population_seed", int(region.get("seed", 1)))
	var roles: Array = _roles_for_scene(_scene_name, city)
	set_meta("life_scene_category", _scene_category(_scene_name))
	for index in range(count):
		var role := String(roles[rng.randi_range(0, roles.size() - 1)])
		var actor := ProceduralRanger.new()
		actor.name = "Civilian_" + str(index + 1) + "_" + role
		add_child(actor)
		actor.build(role)
		actor.set_expression(["calm","curious","focused","happy"][rng.randi_range(0, 3)])
		if role in ["male_volunteer","female_volunteer","forest_guide"]:
			actor.set_equipment([String(["water_bottle","radio","map"][rng.randi_range(0, 2)])])
		var start := center + Vector3(rng.randf_range(-88.0, 88.0), 0.0, rng.randf_range(-88.0, 88.0))
		actor.position = start
		actor.rotation.y = rng.randf_range(0.0, TAU)
		var target := start + Vector3(rng.randf_range(-14.0, 14.0), 0.0, rng.randf_range(-14.0, 14.0))
		_walkers.append({"actor":actor,"target":target,"speed":rng.randf_range(0.35,0.72),"rng_seed":rng.randi()})
	_build_background_crowd(rng, crowd_count)


func _build_background_crowd(rng: RandomNumberGenerator, crowd_count: int) -> void:
	if crowd_count <= 0:
		return
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.19
	body_mesh.height = 0.78
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.15
	head_mesh.height = 0.3
	var body_multi := MultiMesh.new()
	body_multi.transform_format = MultiMesh.TRANSFORM_3D
	body_multi.use_colors = true
	body_multi.mesh = body_mesh
	body_multi.instance_count = crowd_count
	var head_multi := MultiMesh.new()
	head_multi.transform_format = MultiMesh.TRANSFORM_3D
	head_multi.use_colors = true
	head_multi.mesh = head_mesh
	head_multi.instance_count = crowd_count
	var clothing := [Color(0.16,0.28,0.42),Color(0.34,0.22,0.16),Color(0.18,0.38,0.26),Color(0.46,0.32,0.22),Color(0.36,0.24,0.42),Color(0.55,0.42,0.24)]
	for index in range(crowd_count):
		var point := Vector3(rng.randf_range(-100.0,100.0),0.0,rng.randf_range(-100.0,100.0))
		var scale_value := rng.randf_range(0.78,1.12)
		var body_basis := Basis(Vector3.UP,rng.randf_range(0.0,TAU)).scaled(Vector3(scale_value,scale_value,scale_value))
		body_multi.set_instance_transform(index,Transform3D(body_basis,point+Vector3(0.0,0.83*scale_value,0.0)))
		head_multi.set_instance_transform(index,Transform3D(Basis().scaled(Vector3.ONE*scale_value),point+Vector3(0.0,1.48*scale_value,0.0)))
		var shade: Color = clothing[rng.randi_range(0,clothing.size()-1)]
		body_multi.set_instance_color(index,shade)
		head_multi.set_instance_color(index,Color(0.48,0.32,0.23).lerp(Color(0.76,0.56,0.4),rng.randf()))
	var body_instance := MultiMeshInstance3D.new()
	body_instance.name = "DistantHumanCrowdBodies"
	body_instance.multimesh = body_multi
	var body_material := StandardMaterial3D.new()
	body_material.vertex_color_use_as_albedo = true
	body_material.roughness = 0.95
	body_instance.material_override = body_material
	add_child(body_instance)
	var head_instance := MultiMeshInstance3D.new()
	head_instance.name = "DistantHumanCrowdHeads"
	head_instance.multimesh = head_multi
	var head_material := StandardMaterial3D.new()
	head_material.vertex_color_use_as_albedo = true
	head_material.roughness = 0.95
	head_instance.material_override = head_material
	add_child(head_instance)


func _roles_for_scene(scene_name: String, city: bool) -> Array:
	var scene := scene_name.to_lower()
	if scene.contains("school") or scene.contains("student") or scene.contains("child") or scene.contains("playground") or scene.contains("parent_child") or scene.contains("grandparent"):
		return ["teacher","school_boy","school_girl","tara","veer","female_volunteer","male_volunteer"]
	if scene.contains("hospital") or scene.contains("clinic") or scene.contains("medical") or scene.contains("nurse") or scene.contains("first_aid") or scene.contains("patient"):
		return ["female_volunteer","male_volunteer","elder_man","elder_woman","visitor_woman"]
	if scene.contains("family") or scene.contains("neighbour") or scene.contains("shelter") or scene.contains("festival"):
		return ["male_volunteer","female_volunteer","school_boy","school_girl","elder_man","elder_woman"]
	if scene.contains("forest") or scene.contains("ranger") or scene.contains("hiker") or scene.contains("camp") or scene.contains("mountain") or scene.contains("cave") or scene.contains("wildlife") or scene.contains("birdwatch"):
		return WILDERNESS_ROLES
	if scene.contains("airport") or scene.contains("metro") or scene.contains("rail") or scene.contains("bus") or scene.contains("commuter") or scene.contains("taxi"):
		return ["male_volunteer","female_volunteer","visitor_woman","elder_man","elder_woman"]
	return CITY_ROLES if city else WILDERNESS_ROLES


func _scene_category(scene_name: String) -> String:
	var scene := scene_name.to_lower()
	for category in ["school","medical","family","shelter","forest","transport","market","rescue","coastal","community"]:
		if scene.contains(category):
			return category
	return "daily_life"

func _process(delta: float) -> void:
	_elapsed += delta
	for entry in _walkers:
		var actor := entry.get("actor") as Node3D
		if not is_instance_valid(actor):
			continue
		var target: Vector3 = entry.get("target", actor.position)
		var offset := target - actor.position
		if offset.length() < 0.8:
			var rng := RandomNumberGenerator.new()
			rng.seed = int(entry.get("rng_seed", 1)) + int(_elapsed * 3.0) + int(actor.get_instance_id() % 97)
			target = actor.position + Vector3(rng.randf_range(-12.0,12.0),0.0,rng.randf_range(-12.0,12.0))
			entry["target"] = target
			entry["rng_seed"] = rng.randi()
			actor.set_expression(["calm","curious","happy"][rng.randi_range(0,2)])
			continue
		actor.position += offset.normalized() * float(entry.get("speed",0.5)) * delta
		actor.rotation.y = atan2(-offset.x,-offset.z)
