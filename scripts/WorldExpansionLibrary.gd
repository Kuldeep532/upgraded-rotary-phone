class_name WorldExpansionLibrary
extends RefCounted
## Compact procedural city, skyline, building and vehicle catalogue.
## Entries are descriptors for world generation; scenes are instantiated only when needed.

const CITY_ARCHETYPES := [
	{"id":"river_crown","name":"Rivercrown","districts":["Twinbank Promenade","Canal Market","Temple Island","Skyline Quay"],"river_layout":"twin_rivers_with_island_homes","temples":7,"bridge_styles":["glass arc bridge","stone heritage bridge","suspended transit bridge"]},
	{"id":"lotus_delta","name":"Lotus Delta","districts":["Lotus Island","Old Ghat","Solar Gardens","Harbour Ring"],"river_layout":"braided_delta_channels","temples":9,"bridge_styles":["lotus-span bridge","covered pedestrian bridge","orbital road bridge"]},
	{"id":"skyharbour","name":"Skyharbour","districts":["Aero Quarter","Cloudwalk","River Exchange","Temple Heights"],"river_layout":"river_through_central_district","temples":5,"bridge_styles":["maglev bridge","multi-level road bridge","walkway bridge"]},
	{"id":"banyan_metropolis","name":"Banyan Metropolis","districts":["Banyan Old Town","Greenwall","Twin Ghat","Civic Rise"],"river_layout":"two_rivers_with_green_islands","temples":8,"bridge_styles":["banyan garden bridge","stone arch bridge","rapid transit bridge"]},
	{"id":"monsoon_gate","name":"Monsoon Gate","districts":["Rainfront","Reservoir Ward","Temple Square","Highwater Homes"],"river_layout":"flood-managed_parallel_rivers","temples":6,"bridge_styles":["raised flood bridge","covered market bridge","service bridge"]},
	{"id":"crystal_reach","name":"Crystal Reach","districts":["Crystal Marina","Central Spire","River Temple Walk","Innovation Park"],"river_layout":"canal_network_and_river_islands","temples":4,"bridge_styles":["illuminated glass bridge","cycle bridge","freight bridge"]}
]

const BUILDING_TEMPLATES := [
	{"id":"korba_richest_landmark","floors":48,"role":"single final ultra-luxury private river-island world estate","spawn_rule":"one_unique_korba_landmark_only","purchase_price_credits":1000000000000000,"wealth_tier":"richest_property_in_game","features":["private river island","royal entrance bridge","premium sky lounge","landscaped gardens","private marina access","executive residence","panoramic observation deck"],"lod":"one_active_floor_band","unique_floor_zones":["grand_lobby","executive_residence","indoor_garden","private_gallery","sky_lounge","observation_deck","world_command_centre","research_atrium","wellness_garden","sky_marina"]},
	{"id":"skyline_tower_8","floors":8,"role":"hospital, offices or vertical residence","spawn_rule":"rare skyline anchor","features":["express lifts","service core","rooftop landing deck"]},
	{"id":"civic_tower_6","floors":6,"role":"city services, hotel or apartments","spawn_rule":"district landmark"},
	{"id":"residential_block_4","floors":4,"role":"apartments, clinic or education centre","spawn_rule":"normal dense district"},
	{"id":"street_building_2","floors":2,"role":"shops, homes, workshops and small temples","spawn_rule":"common street frontage"}
]

const VEHICLE_TEMPLATES := [
	{"id":"veltrix_sedan","class":"premium_sedan","inspiration":"executive performance sedan","drive":"road"},
	{"id":"aureon_grand_tourer","class":"luxury_sedan","inspiration":"quiet luxury touring car","drive":"road"},
	{"id":"terraforge_4x4","class":"offroad_suv","inspiration":"rugged all-terrain utility vehicle","drive":"road"},
	{"id":"northstar_electric_suv","class":"electric_suv","inspiration":"premium electric family SUV","drive":"road"},
	{"id":"raptorline_sport","class":"sports_car","inspiration":"low-slung performance coupe","drive":"road"},
	{"id":"trailhawk_motorcycle","class":"adventure_motorcycle","inspiration":"long-range dual-sport motorcycle","drive":"road"},
	{"id":"voltwing_streetbike","class":"electric_motorcycle","inspiration":"fast electric street motorcycle","drive":"road"},
	{"id":"riverfox_boat","class":"rescue_boat","inspiration":"fast enclosed rescue craft","drive":"water"},
	{"id":"canopy_utility_rover","class":"utility_vehicle","inspiration":"compact forest service rover","drive":"offroad"}
]

const CITY_MISSION_HOOKS := ["river-island house rescue","temple courtyard evacuation","skybridge vehicle pursuit","under-bridge boat rescue","rooftop medical extraction","market street motorcycle delivery","flooded metro access rescue","river ferry emergency escort","tower lift power restoration","night temple festival crowd safety","canal-side missing person search","high-rise fire escape support","river-wall repair under rising water","island clinic supply run","bridge racing time trial","waterfront wildlife rescue"]

static func _pick(items: Array, index: int) -> Variant:
	return items[posmod(index, items.size())] if not items.is_empty() else {}

static func city_for(seed_value: int, city_index: int = 0) -> Dictionary:
	var index := posmod(abs(seed_value) + city_index, CITY_ARCHETYPES.size())
	var city: Dictionary = CITY_ARCHETYPES[index].duplicate(true)
	city["city_index"] = city_index
	city["seed"] = seed_value
	city["river_island_homes_enabled"] = true
	city["river_sides_both_sides"] = true
	city["temple_template_count"] = int(city.get("temples", 4))
	city["mission_hooks"] = CITY_MISSION_HOOKS.duplicate()
	return city

static func building_for(seed_value: int, landmark_slot: int, need: String = "mixed_use") -> Dictionary:
	var index := 0 if need == "unique_korba_river" else posmod(abs(seed_value) + landmark_slot, BUILDING_TEMPLATES.size())
	# Ordinary generated slots can never instantiate the 1,000-floor landmark.
	# Only the explicit unique_korba_river request can select that template.
	if index == 0 and need != "unique_korba_river":
		index = 1
	var building: Dictionary = BUILDING_TEMPLATES[index].duplicate(true)
	if index == 0:
		building["display_name"] = "Hasdeo Royal Estate"
		building["is_unique_world_landmark"] = true
		building["floor_streaming_required"] = true
		building["owner_roles"] = ["primary_owner", "guardian"]
		building["public_ownership_transfer"] = false
	else:
		building["display_name"] = String(building["id"]).replace("_", " ").capitalize()
	building["need"] = need
	building["landmark_slot"] = landmark_slot
	return building

static func vehicle_for(seed_value: int, vehicle_index: int) -> Dictionary:
	var vehicle: Dictionary = VEHICLE_TEMPLATES[posmod(abs(seed_value) + vehicle_index, VEHICLE_TEMPLATES.size())].duplicate(true)
	vehicle["variant_index"] = vehicle_index
	vehicle["paint_variant"] = posmod(abs(seed_value * 31 + vehicle_index * 17), 12)
	return vehicle

static func world_pack(seed_value: int, region: Dictionary, mission_sequence: int) -> Dictionary:
	var city_enabled := bool(region.get("is_city", false)) or String(region.get("region_class", "")).to_lower() == "city" or String(region.get("setting", "")).to_lower().contains("city")
	var city := city_for(seed_value, mission_sequence) if city_enabled else {}
	var buildings: Array = []
	# Landmark distribution is sparse: the 1,000-floor tower is not repeated as filler.
	for slot in range(5):
		var need := ["mixed_use","housing","services","temple_or_civic","street_frontage"][slot]
		buildings.append(building_for(seed_value + slot * 13, slot, need))
	var vehicles: Array = []
	for i in range(9):
		vehicles.append(vehicle_for(seed_value, i + mission_sequence))
	return {
		"world_expansion_version": 1,
		"city_archetype": city,
		"river_island_homes": city_enabled,
		"river_banks_both_sides": city_enabled,
		"temple_generation": {"enabled":city_enabled,"count":int(city.get("temples",0)),"uses_reusable_template":true},
		"building_templates": BUILDING_TEMPLATES.duplicate(true),
		"selected_building_instances": buildings,
		"mega_building_policy": "exactly_one_final_48_floor_richest_landmark_in_korba_hasdeo_river_scene",
		"korba_river_landmark": {
			"enabled": city_enabled,
			"count": 1 if city_enabled else 0,
			"river": "Hasdeo",
			"city_anchor_latitude": 22.3595,
			"city_anchor_longitude": 82.7501,
			"owner_roles": ["primary_owner", "guardian"],
			"public_ownership_transfer": false,
			"floor_streaming_required": true,
			"floor_count": 48,
			"purchase_price_credits": 1000000000000000,
			"wealth_tier": "richest_property_in_game",
			"purchase_required": true,
			"max_active_floor_bands": 1
		},
		"vehicle_templates": VEHICLE_TEMPLATES.duplicate(true),
		"available_vehicle_variants": vehicles,
		"motorcycles_enabled": true,
		"generation_mode": "seeded_on_demand"
	}
