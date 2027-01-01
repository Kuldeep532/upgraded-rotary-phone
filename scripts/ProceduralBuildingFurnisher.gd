class_name ProceduralBuildingFurnisher
extends RefCounted
## Shared, deterministic interior layout generator. It keeps a clear route from
## the entrance to the mission area and selects props by the building's purpose.

static func generate_layout(building_type: String, width: float, depth: float, seed_value: int = 1) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(seed_value) if seed_value != 0 else 1
	var left := -width * 0.34
	var right := width * 0.34
	var front := -depth * 0.34
	var rear := depth * 0.34
	var layout: Array[Dictionary] = []
	match building_type:
		"home", "apartment", "hotel", "ranger_lodge", "farmhouse", "emergency_shelter":
			layout = [_item("sofa", right, front), _item("bed", right, rear), _item("cupboard", left, rear), _item("kitchen_counter", left, front)]
		"hospital", "clinic", "pharmacy", "rescue_centre":
			layout = [_item("bed", left, rear), _item("stretcher", right, rear), _item("first_aid_kit", left, front), _item("medical_kit", right, front)]
		"shop", "market", "restaurant", "bakery", "pharmacy", "clinic", "hospital", "workshop", "warehouse", "fuel_station":
			layout = generate_shop_layout(building_type, width, depth, seed_value)
		"police", "bank", "courthouse", "post_office", "data_centre", "research_lab", "weather_station", "library", "museum", "university":
			layout = [_item("desk", left, rear), _item("chair", left, front), _item("filing_cabinet", right, rear), _item("computer", right, front)]
		"fire", "workshop", "power_station", "warehouse", "factory", "water_treatment", "recycling_centre", "fuel_station":
			layout = [_item("toolbox", left, rear), _item("fire_extinguisher", right, rear), _item("spare_tyre", left, front), _item("battery", right, front)]
		"community":
			layout = [_item("table", left, rear), _item("chair", right, rear), _item("water_crate", left, front), _item("radio", right, front)]
		"school", "greenhouse":
			layout = [_item("desk", left, rear), _item("chair", left, front), _item("books", right, rear), _item("water_bottle", right, front)]
		"transport", "rail_station", "bus_depot", "metro_station", "parking_garage", "marina":
			layout = [_item("locker", left, rear), _item("radio_battery", right, rear), _item("chair", left, front), _item("radio", right, front)]
		"temple", "heritage_temple", "meditation_hall":
			layout = [_item("prayer_mat", left, rear), _item("oil_lamp", right, rear), _item("brass_bell", 0.0, front), _item("flower_offering", left, front), _item("water_pot", right, front)]
		"stadium", "cinema", "theatre", "gallery", "aquarium":
			layout = [_item("chair", left, rear), _item("chair", right, rear), _item("desk", left, front), _item("fire_extinguisher", right, front)]
		"lighthouse":
			layout = [_item("radio", left, rear), _item("toolbox", right, rear), _item("battery", left, front), _item("chair", right, front)]
		"hasdeo_riverside_tower":
			layout = generate_tower_floor_layout(1, width, depth)
		_:
			layout = [_item("sofa", left, rear), _item("table", right, rear), _item("chair", left, front)]
	# Deterministic small variation avoids identical rooms without moving props
	# into the central walking lane or the mission marker area.
	for entry in layout:
		var position: Vector3 = entry["position"]
		position.x += rng.randf_range(-0.18, 0.18)
		position.z += rng.randf_range(-0.18, 0.18)
		entry["position"] = position
	return layout

## Reusable shop interior kit. Each city/building seed selects one of eight
## layouts. Every layout has a checkout counter, display shelves and tables,
## with a clear central route to the mission area.
static func generate_shop_layout(building_type: String, width: float, depth: float, city_seed: int = 1) -> Array[Dictionary]:
	var kind := building_type.to_lower()
	var variant := posmod(absi(hash("%s|%d|nightrift-shop-layout-v2" % [kind, city_seed])), 8)
	var left := -width * 0.30
	var right := width * 0.30
	var front := -depth * 0.27
	var middle := -depth * 0.02
	var rear := depth * 0.25
	var layout: Array[Dictionary] = []
	match variant:
		0:
			layout = [_item("checkout_counter", right, front), _item("shelf", left, rear), _item("shelf", right, rear), _item("display_table", left, middle), _item("table", right, middle)]
		1:
			layout = [_item("checkout_counter", left, front), _item("shelf", left, rear), _item("shelf", right, rear), _item("display_table", right, middle), _item("table", left, middle)]
		2:
			layout = [_item("checkout_counter", 0.0, front), _item("shelf", left, rear), _item("shelf", right, rear), _item("display_table", left, middle), _item("display_table", right, middle)]
		3:
			layout = [_item("checkout_counter", right, middle), _item("shelf", left, rear), _item("shelf", right, rear), _item("table", left, front), _item("display_table", left, middle)]
		4:
			layout = [_item("checkout_counter", left, middle), _item("shelf", left, rear), _item("shelf", right, rear), _item("table", right, front), _item("display_table", right, middle)]
		5:
			layout = [_item("checkout_counter", 0.0, rear), _item("shelf", left, front), _item("shelf", right, front), _item("display_table", left, middle), _item("table", right, middle)]
		6:
			layout = [_item("checkout_counter", right, front), _item("shelf", left, rear), _item("display_table", right, rear), _item("table", left, front), _item("table", right, middle)]
		_:
			layout = [_item("checkout_counter", left, front), _item("shelf", right, rear), _item("display_table", left, rear), _item("table", right, front), _item("display_table", right, middle)]
	if kind in ["pharmacy", "clinic", "hospital"]:
		layout.append(_item("medical_display_table", left, middle))
	elif kind in ["workshop", "warehouse"]:
		layout.append(_item("parts_table", left, middle))
	else:
		layout.append(_item("produce_table", left, rear * 0.55))
	for entry in layout:
		entry["shop_template_id"] = "nightrift_city_shop_v2"
		entry["shop_layout_variant"] = variant
		entry["building_type"] = kind
	return layout

static func _item(item_name: String, x: float, z: float) -> Dictionary:
	return {"item":item_name,"position":Vector3(x, 0.0, z)}


## Shared 1,000-floor tower interior template. Only the requested floor is
## generated, so the tower never creates 1,000 full interiors at once.
static func generate_tower_floor_layout(floor_number: int, width: float = 18.0, depth: float = 18.0, seed_value: int = 1) -> Array[Dictionary]:
	var floor_index := clampi(floor_number, 1, 1000)
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(seed_value * 7919 + floor_index * 104729)
	var left := -width * 0.32
	var right := width * 0.32
	var front := -depth * 0.32
	var rear := depth * 0.32
	var layout: Array[Dictionary] = []
	var floor_band := posmod(floor_index - 1, 5)
	match floor_band:
		0:
			layout = [_item("reception_desk", 0.0, rear), _item("security_console", left, front), _item("visitor_seating", right, front), _item("elevator_panel", 0.0, -rear)]
		1:
			layout = [_item("sofa", left, front), _item("bed", right, rear), _item("kitchen_counter", left, rear), _item("storage_cabinet", right, front)]
		2:
			layout = [_item("operations_console", left, rear), _item("computer", right, rear), _item("radio", left, front), _item("filing_cabinet", right, front)]
		3:
			layout = [_item("table", left, rear), _item("chair", right, rear), _item("water_station", left, front), _item("first_aid_kit", right, front)]
		4:
			layout = [_item("toolbox", left, rear), _item("battery", right, rear), _item("fire_extinguisher", left, front), _item("maintenance_panel", right, front)]
	for entry in layout:
		var position: Vector3 = entry["position"]
		position.x += rng.randf_range(-0.12, 0.12)
		position.z += rng.randf_range(-0.12, 0.12)
		entry["position"] = position
		entry["floor"] = floor_index
	return layout

static func tower_floor_profile(floor_number: int) -> Dictionary:
	var floor_index := clampi(floor_number, 1, 1000)
	var labels := ["Lobby and access", "Residential and rest", "Operations and security", "Community and recovery", "Maintenance and utilities"]
	var actions := [["interact", "inspect", "security"], ["search", "collect", "rescue"], ["inspect", "repair", "recover"], ["rescue", "medical", "deliver"], ["repair", "collect", "restore"]]
	var band := posmod(floor_index - 1, 5)
	return {"floor":floor_index,"floor_band":band,"floor_type":labels[band],"available_actions":actions[band].duplicate(),"template_id":"tower_floor_shared_v1"}
