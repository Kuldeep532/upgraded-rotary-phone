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
		"shop", "market", "restaurant", "bakery":
			layout = [_item("shelf", left, rear), _item("shelf", right, rear), _item("food_crate", left, front), _item("table", right, front)]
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

static func _item(item_name: String, x: float, z: float) -> Dictionary:
	return {"item":item_name,"position":Vector3(x, 0.0, z)}
