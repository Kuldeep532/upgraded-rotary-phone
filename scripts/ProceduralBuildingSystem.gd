class_name ProceduralBuildingSystem
extends RefCounted
## Deterministic reusable city buildings. Distant structures keep compact data;
## interiors and their mission props are created only while a player enters.

const BUILDING_TYPES := [
	{"id":"home","name":"Home","wall":Color(0.68,0.57,0.43),"trim":Color(0.28,0.22,0.17),"sign":Color(0.25,0.38,0.28),"floors":1,"furniture":"home"},
	{"id":"apartment","name":"Apartment","wall":Color(0.48,0.53,0.57),"trim":Color(0.22,0.27,0.31),"sign":Color(0.18,0.34,0.48),"floors":3,"furniture":"home"},
	{"id":"shop","name":"Shop","wall":Color(0.65,0.52,0.35),"trim":Color(0.25,0.28,0.29),"sign":Color(0.12,0.38,0.32),"floors":1,"furniture":"shop"},
	{"id":"hospital","name":"Hospital","wall":Color(0.76,0.78,0.75),"trim":Color(0.25,0.38,0.43),"sign":Color(0.12,0.42,0.34),"floors":2,"furniture":"medical"},
	{"id":"police","name":"Police Station","wall":Color(0.42,0.5,0.59),"trim":Color(0.18,0.25,0.34),"sign":Color(0.12,0.28,0.46),"floors":2,"furniture":"office"},
	{"id":"fire","name":"Fire Station","wall":Color(0.62,0.37,0.31),"trim":Color(0.25,0.2,0.19),"sign":Color(0.58,0.18,0.12),"floors":1,"furniture":"garage"},
	{"id":"school","name":"School","wall":Color(0.7,0.61,0.43),"trim":Color(0.28,0.3,0.29),"sign":Color(0.18,0.36,0.3),"floors":2,"furniture":"school"},
	{"id":"workshop","name":"Workshop","wall":Color(0.48,0.48,0.43),"trim":Color(0.2,0.23,0.24),"sign":Color(0.4,0.29,0.14),"floors":1,"furniture":"garage"},
	{"id":"transport","name":"Transport Hub","wall":Color(0.48,0.56,0.61),"trim":Color(0.19,0.27,0.32),"sign":Color(0.12,0.32,0.48),"floors":2,"furniture":"office"},
	{"id":"market","name":"Market Hall","wall":Color(0.62,0.51,0.38),"trim":Color(0.29,0.24,0.18),"sign":Color(0.42,0.28,0.12),"floors":1,"furniture":"shop"},
	{"id":"community","name":"Community Centre","wall":Color(0.58,0.62,0.55),"trim":Color(0.24,0.3,0.26),"sign":Color(0.16,0.36,0.28),"floors":1,"furniture":"office"},
	{"id":"hotel","name":"Hotel","wall":Color(0.58,0.52,0.48),"trim":Color(0.28,0.24,0.22),"sign":Color(0.4,0.29,0.2),"floors":3,"furniture":"home"},
	{"id":"temple","name":"Temple","wall":Color(0.72,0.57,0.38),"trim":Color(0.42,0.27,0.14),"sign":Color(0.78,0.58,0.2),"floors":1,"furniture":"temple"},
	{"id":"heritage_temple","name":"Heritage Temple","wall":Color(0.66,0.52,0.39),"trim":Color(0.34,0.23,0.16),"sign":Color(0.82,0.62,0.25),"floors":2,"furniture":"temple"},
	{"id":"meditation_hall","name":"Meditation Hall","wall":Color(0.65,0.68,0.61),"trim":Color(0.3,0.34,0.29),"sign":Color(0.68,0.58,0.35),"floors":1,"furniture":"temple"},
	{"id":"library","name":"Library","wall":Color(0.57,0.49,0.39),"trim":Color(0.28,0.2,0.14),"sign":Color(0.2,0.34,0.3),"floors":2,"furniture":"office"},
	{"id":"museum","name":"Museum","wall":Color(0.62,0.61,0.55),"trim":Color(0.29,0.28,0.24),"sign":Color(0.35,0.34,0.25),"floors":2,"furniture":"office"},
	{"id":"power_station","name":"Power Station","wall":Color(0.43,0.49,0.52),"trim":Color(0.18,0.23,0.26),"sign":Color(0.72,0.56,0.2),"floors":1,"furniture":"garage"},
	{"id":"rescue_centre","name":"Rescue Centre","wall":Color(0.55,0.63,0.58),"trim":Color(0.2,0.31,0.27),"sign":Color(0.16,0.43,0.34),"floors":2,"furniture":"medical"},
	{"id":"rail_station","name":"Rail Station","wall":Color(0.49,0.56,0.61),"trim":Color(0.2,0.28,0.32),"sign":Color(0.14,0.36,0.5),"floors":2,"furniture":"office"},

	{"id":"bank","name":"Bank","wall":Color(0.58,0.62,0.61),"trim":Color(0.22,0.27,0.29),"sign":Color(0.62,0.52,0.22),"floors":3,"furniture":"office"},
	{"id":"courthouse","name":"Courthouse","wall":Color(0.72,0.7,0.62),"trim":Color(0.32,0.3,0.26),"sign":Color(0.35,0.34,0.28),"floors":3,"furniture":"office"},
	{"id":"university","name":"University","wall":Color(0.65,0.62,0.52),"trim":Color(0.25,0.29,0.3),"sign":Color(0.18,0.34,0.42),"floors":4,"furniture":"school"},
	{"id":"post_office","name":"Post Office","wall":Color(0.68,0.54,0.38),"trim":Color(0.27,0.23,0.18),"sign":Color(0.68,0.32,0.16),"floors":2,"furniture":"office"},
	{"id":"restaurant","name":"Restaurant","wall":Color(0.62,0.42,0.3),"trim":Color(0.25,0.18,0.15),"sign":Color(0.72,0.38,0.12),"floors":2,"furniture":"shop"},
	{"id":"bakery","name":"Bakery","wall":Color(0.72,0.58,0.4),"trim":Color(0.32,0.22,0.16),"sign":Color(0.78,0.48,0.18),"floors":1,"furniture":"shop"},
	{"id":"pharmacy","name":"Pharmacy","wall":Color(0.72,0.76,0.7),"trim":Color(0.2,0.34,0.28),"sign":Color(0.12,0.52,0.34),"floors":2,"furniture":"medical"},
	{"id":"clinic","name":"Clinic","wall":Color(0.76,0.78,0.72),"trim":Color(0.25,0.37,0.38),"sign":Color(0.14,0.48,0.4),"floors":2,"furniture":"medical"},
	{"id":"warehouse","name":"Warehouse","wall":Color(0.42,0.46,0.48),"trim":Color(0.2,0.24,0.26),"sign":Color(0.62,0.42,0.16),"floors":1,"furniture":"garage"},
	{"id":"factory","name":"Factory","wall":Color(0.45,0.48,0.49),"trim":Color(0.2,0.23,0.25),"sign":Color(0.68,0.34,0.16),"floors":2,"furniture":"garage"},
	{"id":"data_centre","name":"Data Centre","wall":Color(0.35,0.43,0.52),"trim":Color(0.16,0.22,0.3),"sign":Color(0.12,0.58,0.72),"floors":3,"furniture":"office"},
	{"id":"stadium","name":"Stadium","wall":Color(0.42,0.5,0.42),"trim":Color(0.2,0.27,0.22),"sign":Color(0.76,0.62,0.22),"floors":3,"furniture":"office"},
	{"id":"cinema","name":"Cinema","wall":Color(0.34,0.36,0.43),"trim":Color(0.18,0.18,0.24),"sign":Color(0.68,0.2,0.24),"floors":3,"furniture":"office"},
	{"id":"theatre","name":"Theatre","wall":Color(0.52,0.38,0.35),"trim":Color(0.24,0.18,0.18),"sign":Color(0.72,0.52,0.2),"floors":2,"furniture":"office"},
	{"id":"gallery","name":"Art Gallery","wall":Color(0.72,0.7,0.65),"trim":Color(0.3,0.29,0.26),"sign":Color(0.34,0.48,0.58),"floors":2,"furniture":"office"},
	{"id":"aquarium","name":"Aquarium","wall":Color(0.34,0.54,0.62),"trim":Color(0.16,0.28,0.34),"sign":Color(0.12,0.58,0.72),"floors":2,"furniture":"office"},
	{"id":"bus_depot","name":"Bus Depot","wall":Color(0.48,0.54,0.58),"trim":Color(0.2,0.26,0.3),"sign":Color(0.16,0.38,0.62),"floors":1,"furniture":"garage"},
	{"id":"metro_station","name":"Metro Station","wall":Color(0.46,0.52,0.58),"trim":Color(0.18,0.24,0.3),"sign":Color(0.14,0.44,0.62),"floors":2,"furniture":"office"},
	{"id":"parking_garage","name":"Parking Garage","wall":Color(0.46,0.48,0.5),"trim":Color(0.2,0.22,0.24),"sign":Color(0.72,0.58,0.2),"floors":4,"furniture":"garage"},
	{"id":"fuel_station","name":"Fuel Station","wall":Color(0.58,0.56,0.45),"trim":Color(0.24,0.24,0.2),"sign":Color(0.72,0.34,0.12),"floors":1,"furniture":"garage"},
	{"id":"marina","name":"Marina","wall":Color(0.48,0.58,0.62),"trim":Color(0.2,0.3,0.34),"sign":Color(0.12,0.44,0.62),"floors":2,"furniture":"garage"},
	{"id":"lighthouse","name":"Lighthouse","wall":Color(0.78,0.76,0.66),"trim":Color(0.28,0.26,0.22),"sign":Color(0.72,0.24,0.16),"floors":4,"furniture":"office"},
	{"id":"research_lab","name":"Research Laboratory","wall":Color(0.62,0.7,0.72),"trim":Color(0.22,0.3,0.34),"sign":Color(0.16,0.48,0.58),"floors":3,"furniture":"office"},
	{"id":"weather_station","name":"Weather Station","wall":Color(0.48,0.56,0.58),"trim":Color(0.2,0.26,0.28),"sign":Color(0.72,0.58,0.2),"floors":2,"furniture":"office"},
	{"id":"ranger_lodge","name":"Ranger Lodge","wall":Color(0.42,0.38,0.28),"trim":Color(0.22,0.18,0.12),"sign":Color(0.18,0.4,0.24),"floors":2,"furniture":"home"},
	{"id":"farmhouse","name":"Farmhouse","wall":Color(0.66,0.54,0.38),"trim":Color(0.3,0.22,0.14),"sign":Color(0.3,0.42,0.2),"floors":1,"furniture":"home"},
	{"id":"greenhouse","name":"Greenhouse","wall":Color(0.48,0.62,0.52),"trim":Color(0.2,0.32,0.24),"sign":Color(0.26,0.5,0.28),"floors":1,"furniture":"school"},
	{"id":"water_treatment","name":"Water Treatment Plant","wall":Color(0.5,0.62,0.65),"trim":Color(0.2,0.3,0.34),"sign":Color(0.14,0.5,0.66),"floors":2,"furniture":"garage"},
	{"id":"recycling_centre","name":"Recycling Centre","wall":Color(0.48,0.56,0.46),"trim":Color(0.2,0.28,0.2),"sign":Color(0.24,0.58,0.28),"floors":1,"furniture":"garage"},
	{"id":"emergency_shelter","name":"Emergency Shelter","wall":Color(0.58,0.62,0.56),"trim":Color(0.24,0.3,0.24),"sign":Color(0.18,0.46,0.34),"floors":2,"furniture":"medical"},
	{"id":"residential_15","name":"Fifteen Floor Residence","wall":Color(0.42,0.52,0.59),"trim":Color(0.18,0.28,0.34),"sign":Color(0.18,0.48,0.58),"floors":4,"furniture":"home"},
	{"id":"civic_28","name":"Twenty Eight Floor Civic Tower","wall":Color(0.48,0.55,0.62),"trim":Color(0.2,0.28,0.34),"sign":Color(0.18,0.42,0.58),"floors":6,"furniture":"office"},
	{"id":"skyline_8","name":"Eight Floor Skyline Tower","wall":Color(0.34,0.48,0.58),"trim":Color(0.16,0.26,0.34),"sign":Color(0.16,0.56,0.68),"floors":8,"furniture":"office"},
	{"id":"hasdeo_royal_estate","name":"Hasdeo Royal Estate","wall":Color(0.28,0.4,0.52),"trim":Color(0.12,0.2,0.3),"sign":Color(0.18,0.62,0.78),"floors":48,"furniture":"office"}
]

static func build(parent: Node3D, rng: RandomNumberGenerator, origin: Vector3, requested_type: String = "", width: float = 10.0, depth: float = 9.0, height: float = 14.0) -> Dictionary:
	var data: Dictionary = _choose_type(rng, requested_type)
	var floors := clampi(int(data.get("floors", 1)), 1, 48)
	var actual_height := maxf(height, float(floors) * 3.4 + 1.5)
	var facade_step := maxi(1, ceili(float(floors) / 48.0))
	var wall_colour: Color = data.get("wall", Color(0.45, 0.48, 0.5))
	var trim_colour: Color = data.get("trim", Color(0.2, 0.24, 0.27))
	var sign_colour: Color = data.get("sign", Color(0.15, 0.32, 0.3))
	var half_w := width * 0.5
	var half_d := depth * 0.5
	var wall_thickness := 0.32
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(width, 0.24, depth)
	_add(parent, floor_mesh, Color(0.3, 0.31, 0.3), origin + Vector3(0.0, 0.12, 0.0))
	_add_box(parent, Vector3(width, actual_height, wall_thickness), wall_colour, origin + Vector3(0.0, actual_height * 0.5, half_d))
	_add_box(parent, Vector3(wall_thickness, actual_height, depth), wall_colour, origin + Vector3(-half_w, actual_height * 0.5, 0.0))
	_add_box(parent, Vector3(wall_thickness, actual_height, depth), wall_colour, origin + Vector3(half_w, actual_height * 0.5, 0.0))
	_add_box(parent, Vector3(width * 0.28, actual_height, wall_thickness), wall_colour, origin + Vector3(-width * 0.36, actual_height * 0.5, -half_d))
	_add_box(parent, Vector3(width * 0.28, actual_height, wall_thickness), wall_colour, origin + Vector3(width * 0.36, actual_height * 0.5, -half_d))
	_add_box(parent, Vector3(width * 0.48, 0.65, wall_thickness), wall_colour, origin + Vector3(0.0, actual_height - 0.32, -half_d))
	_add_box(parent, Vector3(width + 0.45, 0.32, depth + 0.45), trim_colour, origin + Vector3(0.0, actual_height + 0.16, 0.0))
	_add_box(parent, Vector3(width + 0.2, 0.3, 0.28), trim_colour, origin + Vector3(0.0, actual_height + 0.32, -half_d))
	for floor_index in range(0, floors, facade_step):
		var y := 1.75 + float(floor_index) * 3.35
		for side in [-1.0, 1.0]:
			_add_box(parent, Vector3(width * 0.22, 1.25, 0.1), Color(0.13, 0.25, 0.32), origin + Vector3(side * width * 0.31, y, -half_d - 0.07))
			_add_box(parent, Vector3(width * 0.24, 0.12, 0.16), trim_colour, origin + Vector3(side * width * 0.31, y - 0.69, -half_d - 0.1))
		_add_box(parent, Vector3(width + 0.08, 0.12, 0.24), trim_colour, origin + Vector3(0.0, 0.25 + float(floor_index) * 3.35, -half_d - 0.12))
	_add_box(parent, Vector3(width * 0.34, 0.18, 1.55), trim_colour, origin + Vector3(0.0, 2.65, -half_d - 0.78))
	_add_box(parent, Vector3(0.22, 2.65, 0.24), trim_colour, origin + Vector3(-width * 0.19, 1.33, -half_d - 0.12))
	_add_box(parent, Vector3(0.22, 2.65, 0.24), trim_colour, origin + Vector3(width * 0.19, 1.33, -half_d - 0.12))
	_add_box(parent, Vector3(width * 0.4, 0.22, 1.4), Color(0.42, 0.43, 0.42), origin + Vector3(0.0, 0.12, -half_d - 1.0))
	_add_box(parent, Vector3(width * 0.56, 0.72, 0.16), sign_colour, origin + Vector3(0.0, actual_height - 1.35, -half_d - 0.18))
	if String(data.get("furniture", "")) == "temple":
		_build_temple_exterior(parent, origin, width, depth, actual_height, trim_colour, sign_colour)
	_build_type_signature(parent, origin, width, depth, actual_height, String(data.get("id", "")), trim_colour, sign_colour)
	var furniture_kind := String(data.get("furniture", "office"))
	var generated_inventory := generate_inventory(rng, furniture_kind, floors)
	var building_mission := mission_for_type(String(data.get("id", "home")), generated_inventory, rng)
	for side in [-1.0, 1.0]:
		_add_box(parent, Vector3(0.16, 0.55, 0.16), trim_colour, origin + Vector3(side * (half_w + 0.28), 2.8, -half_d - 0.2))
		_add_box(parent, Vector3(0.48, 0.42, 0.48), Color(0.27, 0.25, 0.2), origin + Vector3(side * (half_w + 0.9), 0.21, -half_d + 0.4))
		_add_box(parent, Vector3(0.36, 0.42, 0.36), Color(0.15, 0.34, 0.18), origin + Vector3(side * (half_w + 0.9), 0.62, -half_d + 0.4))
	_add_box(parent, Vector3(1.8, 0.18, 0.48), trim_colour, origin + Vector3(0.0, 0.62, -half_d - 2.1))
	_add_box(parent, Vector3(1.8, 0.18, 0.12), trim_colour, origin + Vector3(0.0, 0.95, -half_d - 2.3))
	return {"position":origin + Vector3(0.0, actual_height * 0.5, 0.0),"entrance":origin + Vector3(0.0, 0.0, -half_d - 1.0),"radius":maxf(width, depth) * 0.5 + 1.0,"width":width,"depth":depth,"height":actual_height,"name":String(data.get("name", "Building")),"building_type":String(data.get("id", "home")),"floors":floors,"facade_floor_step":facade_step,"streamed_floor_bands":ceili(float(floors) / float(facade_step)),"inventory":generated_inventory,"inventory_units":int(generated_inventory.get("total_units", 0)),"mission":building_mission}

static func _build_temple_exterior(parent: Node3D, origin: Vector3, width: float, depth: float, height: float, trim_colour: Color, sign_colour: Color) -> void:
	# Compact, original temple silhouette: stepped tower, small dome, bell and lamps.
	var tower_base := Vector3(0.0, height + 1.0, depth * 0.12)
	_add_box(parent, Vector3(width * 0.52, 1.8, depth * 0.48), trim_colour, origin + tower_base)
	var shikhara := CylinderMesh.new()
	shikhara.top_radius = 0.12
	shikhara.bottom_radius = width * 0.27
	shikhara.height = maxf(3.2, height * 0.42)
	shikhara.radial_segments = 8
	var spire := _add(parent, shikhara, sign_colour, origin + tower_base + Vector3(0.0, shikhara.height * 0.5 + 0.9, 0.0))
	spire.rotation_degrees.y = 22.0
	var finial := SphereMesh.new()
	finial.radius = 0.32
	finial.height = 0.52
	_add(parent, finial, Color(0.88, 0.7, 0.28), spire.position + Vector3(0.0, shikhara.height * 0.5 + 0.22, 0.0))
	var bell := CylinderMesh.new()
	bell.top_radius = 0.14
	bell.bottom_radius = 0.26
	bell.height = 0.42
	_add(parent, bell, Color(0.78, 0.58, 0.2), origin + Vector3(0.0, height + 1.1, -depth * 0.5 - 1.05))
	for side in [-1.0, 1.0]:
		var lamp := SphereMesh.new()
		lamp.radius = 0.2
		lamp.height = 0.3
		var lamp_node := _add(parent, lamp, Color(0.96, 0.68, 0.24), origin + Vector3(side * width * 0.34, 1.1, -depth * 0.5 - 1.2))
		var material := lamp_node.material_override as StandardMaterial3D
		material.emission_enabled = true
		material.emission = Color(0.92, 0.48, 0.12)
	_add_box(parent, Vector3(width * 0.48, 0.22, 1.8), trim_colour, origin + Vector3(0.0, 0.12, -depth * 0.5 - 1.8))


static func _build_type_signature(parent: Node3D, origin: Vector3, width: float, depth: float, height: float, building_type: String, trim_colour: Color, sign_colour: Color) -> void:
	# Small silhouettes make public services recognisable from a distance.
	if building_type in ["bank","courthouse","university","post_office","museum","gallery","library","theatre"]:
		for column_index in range(4):
			var column := CylinderMesh.new()
			column.top_radius = 0.22
			column.bottom_radius = 0.28
			column.height = minf(3.8, height * 0.55)
			_add(parent, column, trim_colour.lightened(0.12), origin + Vector3(-width * 0.34 + float(column_index) * width * 0.22, column.height * 0.5, -depth * 0.5 - 0.28))
	elif building_type in ["factory","warehouse","power_station","water_treatment","recycling_centre"]:
		for stack_index in range(2):
			var stack := CylinderMesh.new()
			stack.top_radius = 0.42
			stack.bottom_radius = 0.62
			stack.height = 3.0 + float(stack_index % 2)
			_add(parent, stack, trim_colour, origin + Vector3(-width * 0.28 + float(stack_index) * width * 0.56, height + stack.height * 0.5, depth * 0.18))
	elif building_type in ["lighthouse","weather_station","research_lab","data_centre"]:
		var tower := BoxMesh.new()
		tower.size = Vector3(width * 0.28, 4.2, depth * 0.28)
		_add(parent, tower, trim_colour, origin + Vector3(width * 0.3, height + 2.1, depth * 0.22))
		var beacon := SphereMesh.new()
		beacon.radius = 0.42
		beacon.height = 0.55
		_add(parent, beacon, sign_colour.lightened(0.22), origin + Vector3(width * 0.3, height + 4.5, depth * 0.22))
	elif building_type in ["restaurant","bakery","pharmacy","clinic","fuel_station","shop"]:
		var canopy := BoxMesh.new()
		canopy.size = Vector3(width * 0.86, 0.22, 1.8)
		_add(parent, canopy, sign_colour, origin + Vector3(0.0, 3.0, -depth * 0.5 - 0.95))
	elif building_type in ["stadium","cinema","aquarium","metro_station","bus_depot","marina"]:
		for marker_index in range(3):
			var roof_marker := BoxMesh.new()
			roof_marker.size = Vector3(0.42, 0.8, 0.42)
			_add(parent, roof_marker, sign_colour, origin + Vector3(-width * 0.3 + float(marker_index) * width * 0.3, height + 0.55, 0.0))
	elif building_type == "greenhouse":
		var glass_roof := BoxMesh.new()
		glass_roof.size = Vector3(width * 0.92, 0.18, depth * 0.92)
		_add(parent, glass_roof, Color(0.28, 0.62, 0.56, 0.7), origin + Vector3(0.0, height + 0.36, 0.0))
	elif building_type == "parking_garage":
		for level in range(1, mini(4, int(height / 3.0))):
			var deck_line := BoxMesh.new()
			deck_line.size = Vector3(width + 0.35, 0.18, depth + 0.35)
			_add(parent, deck_line, trim_colour, origin + Vector3(0.0, float(level) * 3.0, 0.0))

static func type_for_index(index: int, seed_value: int = 0) -> String:
	# Landmark towers are deliberately rare. Ordinary blocks stay small; the
	# mega-tower is selected only at a sparse deterministic landmark interval.
	var key := abs(index + seed_value * 31)
	# The 1,000-floor landmark is never selected by ordinary district generation.
	# It is created exactly once by KorbaRiverLandmark in the Hasdeo river scene.
	if posmod(key, 173) == 0:
		return "skyline_100"
	if posmod(key, 79) == 0:
		return "civic_28"
	if posmod(key, 37) == 0:
		return "residential_15"
	return String(BUILDING_TYPES[posmod(key, BUILDING_TYPES.size() - 4)].get("id", "home"))

static func _choose_type(rng: RandomNumberGenerator, requested_type: String) -> Dictionary:
	if requested_type != "":
		for item in BUILDING_TYPES:
			if String(item.get("id", "")) == requested_type:
				return item
	# Keep unique and skyline landmark tiers out of random street-level spawning.
	return BUILDING_TYPES[rng.randi_range(0, BUILDING_TYPES.size() - 5)]

static func generate_inventory(rng: RandomNumberGenerator, furniture_kind: String, floors: int = 1) -> Dictionary:
	var pools := {
		"home": ["chair","table","bed","sofa","cupboard","lamp","books","clothes","cooking pot","food packet","water bottle","blanket","refrigerator","kitchen counter"],
		"shop": ["food crate","water bottle","grain sack","fruit basket","medicine box","cleaning supply","cloth roll","tool pack","battery pack","cooking oil","first-aid kit","rope","torch"],
		"medical": ["first-aid kit","bandage pack","clean water","medical gloves","medicine box","stretcher","sanitiser","emergency blanket","torch","radio battery","medical kit","water bottle","food pack"],
		"office": ["desk","chair","sofa","filing cabinet","radio","paper bundle","computer","battery pack","first-aid kit","torch","water bottle","locker","shelf"],
		"garage": ["repair toolkit","spare tyre","engine part","fuel canister","battery","rope","metal sheet","safety helmet","repair kit","water bottle","toolkit","torch"],
		"school": ["desk","chair","book bundle","notebook","chalk box","water bottle","first-aid kit","sports kit","school bag","science kit"],
		"temple": ["flower offering","brass bell","oil lamp","cleaning cloth","water pot","prayer mat","first-aid kit","sealed water flask","emergency radio"]
	}
	var selected_pool: Array = pools.get(furniture_kind, pools["office"])
	var stock: Array[Dictionary] = []
	var total_units := 0
	var item_count := rng.randi_range(5, 9) + mini(3, maxi(0, floors - 1))
	for index in range(item_count):
		var item_name := String(selected_pool[rng.randi_range(0, selected_pool.size() - 1)])
		var quantity := rng.randi_range(1, 8) * clampi(floors, 1, 12)
		stock.append({"item":item_name,"visual_id":item_name.to_snake_case(),"quantity":quantity})
		total_units += quantity
	return {"category":furniture_kind,"items":stock,"total_units":total_units,"stock_template_id":NightriftEconomy.SHOP_STOCK_TEMPLATE_ID,"stock_template_slots":NightriftEconomy.SHOP_STOCK_SLOTS_PER_STORE,"city_variants":NightriftEconomy.SHOP_CITY_VARIANTS,"stock_generation":"lazy_deterministic"}

static func mission_for_type(building_type: String, inventory: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var mission_pool := {
		"home": [{"kind":"rescue","item":"resident","title":"Resident evacuation","objective":"Locate the resident, check the safe exit and guide them to the marked hand-off point."},{"kind":"recover","item":"emergency radio","title":"Emergency radio recovery","objective":"Recover the emergency radio from the living area and return it to the ranger team."}],
		"apartment": [{"kind":"rescue","item":"resident","title":"Apartment evacuation","objective":"Check the apartment rooms and guide the waiting resident to the safe exit."},{"kind":"recover","item":"radio battery","title":"Radio battery recovery","objective":"Find the spare radio battery and take it back to the operations desk."}],
		"hotel": [{"kind":"rescue","item":"guest","title":"Guest evacuation","objective":"Find the guest in the bedroom area and guide them to the marked safe exit."},{"kind":"recover","item":"first-aid kit","title":"Guest first-aid supply","objective":"Collect the emergency first-aid kit from the hotel store room."}],
		"shop": [{"kind":"collect","item":"food crate","title":"Emergency food pickup","objective":"Collect the marked food crate from the shop shelves for the nearby shelter."},{"kind":"collect","item":"water crate","title":"Clean-water pickup","objective":"Collect the sealed water crate and return it to the rescue team."}],
		"market": [{"kind":"collect","item":"supply crate","title":"Market supply recovery","objective":"Recover the marked supply crate from the market storage area."}],
		"hospital": [{"kind":"medical","item":"medical kit","title":"Medical supply recovery","objective":"Collect the marked medical kit and take it to the field medic."},{"kind":"rescue","item":"patient","title":"Patient transfer","objective":"Reach the patient bed and confirm the safe transfer to the medical team."}],
		"police": [{"kind":"evidence","item":"dispatch log","title":"Dispatch log recovery","objective":"Recover the marked dispatch log without disturbing other records."},{"kind":"collect","item":"radio","title":"Emergency radio recovery","objective":"Collect the working radio from the communications desk."}],
		"fire": [{"kind":"collect","item":"fire response kit","title":"Fire response equipment","objective":"Collect the fire response kit from the equipment bay."}],
		"school": [{"kind":"rescue","item":"student","title":"School shelter assistance","objective":"Find the waiting student in the classroom and guide them to the safe exit."},{"kind":"collect","item":"first-aid kit","title":"School first-aid pickup","objective":"Collect the first-aid kit from the school office for the evacuation team."}],
		"workshop": [{"kind":"repair","item":"toolkit","title":"Workshop repair task","objective":"Collect the repair toolkit from the workbench and restore the marked radio unit."}],
		"transport": [{"kind":"recover","item":"vehicle battery","title":"Transport battery recovery","objective":"Recover the vehicle battery from the maintenance room for the rescue convoy."}],
		"community": [{"kind":"collect","item":"water supplies","title":"Community water distribution","objective":"Collect the sealed water supplies for the community shelter."}],
		"temple": [{"kind":"repair","item":"temple care kit","title":"Temple care and restoration","objective":"Enter the temple, collect the care kit, clean the prayer hall and return the kit to the entrance for the community volunteers."},{"kind":"rescue","item":"temple caretaker","title":"Temple caretaker assistance","objective":"Find the waiting caretaker, help them reach the safe entrance and hand over the rescue supplies."}],
		"heritage_temple": [{"kind":"evidence","item":"heritage record","title":"Heritage archive recovery","objective":"Enter the heritage temple, recover its protected history record and hand it to the preservation team."},{"kind":"repair","item":"restoration kit","title":"Heritage restoration support","objective":"Find the restoration kit inside and deliver it to the conservation volunteers."}],
		"meditation_hall": [{"kind":"collect","item":"first-aid kit","title":"Community wellness support","objective":"Collect the first-aid kit from the meditation hall and deliver it to the nearby community shelter."},{"kind":"repair","item":"hall care kit","title":"Meditation hall upkeep","objective":"Collect the hall care kit, tidy the shared hall and return it to the entrance."}],
		"library": [{"kind":"recover","item":"emergency register","title":"Library record recovery","objective":"Recover the marked emergency register and deliver it to the response desk."}],
		"museum": [{"kind":"evidence","item":"collection record","title":"Museum archive protection","objective":"Find the marked collection record and deliver it to the preservation team."}],
		"power_station": [{"kind":"repair","item":"repair toolkit","title":"Power station repair","objective":"Collect the repair toolkit and restore the marked emergency backup unit."}],
		"rescue_centre": [{"kind":"medical","item":"medical kit","title":"Rescue centre medical supplies","objective":"Recover the marked medical kit and deliver it to the field medic."}],
		"rail_station": [{"kind":"rescue","item":"traveller","title":"Rail station assistance","objective":"Find the waiting traveller and guide them to the safe help point."}]
		,"bank": [{"kind":"recover","item":"emergency cash box","title":"Bank emergency recovery","objective":"Recover the protected emergency supply box and deliver it to the response team."}]
		,"courthouse": [{"kind":"evidence","item":"public records","title":"Courthouse record protection","objective":"Secure the marked public records and hand them to the preservation officer."}]
		,"university": [{"kind":"rescue","item":"student group","title":"Campus safe-return support","objective":"Guide the waiting students to the marked safe assembly point."}]
		,"post_office": [{"kind":"recover","item":"dispatch parcel","title":"Postal dispatch recovery","objective":"Recover the emergency dispatch parcel and deliver it to the ranger station."}]
		,"restaurant": [{"kind":"collect","item":"food supplies","title":"Community meal supply run","objective":"Collect the sealed food supplies and take them to the nearby shelter."}]
		,"bakery": [{"kind":"collect","item":"bread crates","title":"Bakery shelter delivery","objective":"Collect the marked bread crates and deliver them to the evacuation shelter."}]
		,"pharmacy": [{"kind":"medical","item":"medicine box","title":"Pharmacy medicine recovery","objective":"Collect the sealed medicine box and deliver it to the field medic."}]
		,"clinic": [{"kind":"rescue","item":"patient","title":"Clinic patient assistance","objective":"Help the waiting patient reach the safe medical transfer point."}]
		,"warehouse": [{"kind":"recover","item":"supply pallet","title":"Warehouse supply recovery","objective":"Locate the marked supply pallet and return it to the response convoy."}]
		,"factory": [{"kind":"repair","item":"control unit","title":"Factory safety repair","objective":"Collect the repair kit and restore the marked safety control unit."}]
		,"data_centre": [{"kind":"repair","item":"backup unit","title":"Data centre backup recovery","objective":"Restore the emergency backup unit and confirm the building is safe."}]
		,"stadium": [{"kind":"rescue","item":"spectators","title":"Stadium evacuation","objective":"Guide the waiting spectators through the marked safe exit."}]
		,"cinema": [{"kind":"rescue","item":"visitors","title":"Cinema visitor evacuation","objective":"Check the public hall and guide visitors to the safe assembly point."}]
		,"theatre": [{"kind":"rescue","item":"performers","title":"Theatre evacuation support","objective":"Guide the performers and staff to the marked safe exit."}]
		,"gallery": [{"kind":"evidence","item":"artwork register","title":"Gallery collection protection","objective":"Recover the collection register and deliver it to the preservation team."}]
		,"aquarium": [{"kind":"rescue","item":"aquarium staff","title":"Aquarium staff assistance","objective":"Help the aquarium staff secure the visitor route and reach the safe exit."}]
		,"bus_depot": [{"kind":"repair","item":"bus repair kit","title":"Bus depot vehicle recovery","objective":"Collect the repair kit and prepare the marked rescue bus."}]
		,"metro_station": [{"kind":"rescue","item":"commuters","title":"Metro station assistance","objective":"Guide waiting commuters to the marked safe surface exit."}]
		,"parking_garage": [{"kind":"rescue","item":"motorists","title":"Parking garage evacuation","objective":"Guide the waiting motorists to the marked safe ground-level exit."}]
		,"fuel_station": [{"kind":"repair","item":"safety kit","title":"Fuel station safety check","objective":"Collect the safety kit and secure the marked service area."}]
		,"marina": [{"kind":"rescue","item":"boat crew","title":"Marina crew assistance","objective":"Help the waiting boat crew reach the safe dock and hand-off point."}]
		,"lighthouse": [{"kind":"repair","item":"beacon unit","title":"Lighthouse beacon repair","objective":"Collect the repair kit and restore the coastal navigation beacon."}]
		,"research_lab": [{"kind":"recover","item":"research case","title":"Research sample recovery","objective":"Recover the protected research case and deliver it to the field team."}]
		,"weather_station": [{"kind":"repair","item":"weather radio","title":"Weather station repair","objective":"Restore the weather radio and send the safety report."}]
		,"ranger_lodge": [{"kind":"rescue","item":"ranger","title":"Ranger lodge assistance","objective":"Find the waiting ranger and guide them to the marked safe point."}]
		,"farmhouse": [{"kind":"rescue","item":"farm family","title":"Farmhouse safe return","objective":"Guide the waiting family to the marked shelter route."}]
		,"greenhouse": [{"kind":"collect","item":"seed trays","title":"Greenhouse seed recovery","objective":"Collect the protected seed trays for the community nursery."}]
		,"water_treatment": [{"kind":"repair","item":"water filter unit","title":"Water treatment repair","objective":"Restore the marked clean-water filter unit."}]
		,"recycling_centre": [{"kind":"collect","item":"recovery supplies","title":"Recycling centre supply task","objective":"Collect the marked reusable supplies for the community response team."}]
		,"emergency_shelter": [{"kind":"rescue","item":"shelter residents","title":"Shelter resident assistance","objective":"Check the shelter and guide residents to the marked safe assembly area."}]

	}
	var options: Array = mission_pool.get(building_type, mission_pool["home"])
	var chosen: Dictionary = options[rng.randi_range(0, options.size() - 1)].duplicate(true)
	chosen["building_type"] = building_type
	chosen["reward"] = "supply"
	chosen["completed"] = false
	return chosen
