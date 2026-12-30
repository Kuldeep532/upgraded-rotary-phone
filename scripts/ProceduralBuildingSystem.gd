class_name ProceduralBuildingSystem
extends RefCounted
## Deterministic reusable city buildings with exterior details and furnished room layouts.

const BUILDING_TYPES := [
	{"id":"home","name":"Home","wall":Color(0.68,0.57,0.43),"trim":Color(0.28,0.22,0.17),"sign":Color(0.25,0.38,0.28),"floors":1,"furniture":"home"},
	{"id":"apartment","name":"Apartment","wall":Color(0.48,0.53,0.57),"trim":Color(0.22,0.27,0.31),"sign":Color(0.18,0.34,0.48),"floors":3,"furniture":"home"},
	{"id":"shop","name":"Shop","wall":Color(0.65,0.52,0.35),"trim":Color(0.25,0.28,0.29),"sign":Color(0.12,0.38,0.32),"floors":1,"furniture":"shop"},
	{"id":"hospital","name":"Hospital","wall":Color(0.76,0.78,0.75),"trim":Color(0.25,0.38,0.43),"sign":Color(0.12,0.42,0.34),"floors":2,"furniture":"medical"},
	{"id":"police","name":"Police Station","wall":Color(0.42,0.5,0.59),"trim":Color(0.18,0.25,0.34),"sign":Color(0.12,0.28,0.46),"floors":2,"furniture":"office"},
	{"id":"fire","name":"Fire Station","wall":Color(0.62,0.37,0.31),"trim":Color(0.25,0.2,0.19),"sign":Color(0.58,0.18,0.12),"floors":1,"furniture":"garage"},
	{"id":"school","name":"School","wall":Color(0.7,0.61,0.43),"trim":Color(0.28,0.3,0.29),"sign":Color(0.18,0.36,0.3),"floors":2,"furniture":"school"},
	{"id":"workshop","name":"Workshop","wall":Color(0.48,0.48,0.43),"trim":Color(0.2,0.23,0.24),"sign":Color(0.4,0.29,0.14),"floors":1,"furniture":"garage"},
	{"id":"transport","name":"Transport","wall":Color(0.48,0.56,0.61),"trim":Color(0.19,0.27,0.32),"sign":Color(0.12,0.32,0.48),"floors":2,"furniture":"office"},
	{"id":"market","name":"Market Hall","wall":Color(0.62,0.51,0.38),"trim":Color(0.29,0.24,0.18),"sign":Color(0.42,0.28,0.12),"floors":1,"furniture":"shop"},
	{"id":"community","name":"Community Centre","wall":Color(0.58,0.62,0.55),"trim":Color(0.24,0.3,0.26),"sign":Color(0.16,0.36,0.28),"floors":1,"furniture":"office"},
	{"id":"hotel","name":"Hotel","wall":Color(0.58,0.52,0.48),"trim":Color(0.28,0.24,0.22),"sign":Color(0.4,0.29,0.2),"floors":3,"furniture":"home"}
]

static func build(parent: Node3D, rng: RandomNumberGenerator, origin: Vector3, requested_type: String = "", width: float = 10.0, depth: float = 9.0, height: float = 14.0) -> Dictionary:
	var data: Dictionary = _choose_type(rng, requested_type)
	var floors := clampi(int(data.get("floors", 1)), 1, 4)
	var actual_height := maxf(height, float(floors) * 3.4 + 1.5)
	var wall_colour: Color = data.get("wall", Color(0.45, 0.48, 0.5))
	var trim_colour: Color = data.get("trim", Color(0.2, 0.24, 0.27))
	var sign_colour: Color = data.get("sign", Color(0.15, 0.32, 0.3))
	var half_w := width * 0.5
	var half_d := depth * 0.5
	var wall_thickness := 0.32
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(width, 0.24, depth)
	_add(parent, floor_mesh, Color(0.3, 0.31, 0.3), origin + Vector3(0.0, 0.12, 0.0))
	# Three solid walls and a divided front keep the doorway visibly open.
	_add_box(parent, Vector3(width, actual_height, wall_thickness), wall_colour, origin + Vector3(0.0, actual_height * 0.5, half_d))
	_add_box(parent, Vector3(wall_thickness, actual_height, depth), wall_colour, origin + Vector3(-half_w, actual_height * 0.5, 0.0))
	_add_box(parent, Vector3(wall_thickness, actual_height, depth), wall_colour, origin + Vector3(half_w, actual_height * 0.5, 0.0))
	_add_box(parent, Vector3(width * 0.28, actual_height, wall_thickness), wall_colour, origin + Vector3(-width * 0.36, actual_height * 0.5, -half_d))
	_add_box(parent, Vector3(width * 0.28, actual_height, wall_thickness), wall_colour, origin + Vector3(width * 0.36, actual_height * 0.5, -half_d))
	_add_box(parent, Vector3(width * 0.48, 0.65, wall_thickness), wall_colour, origin + Vector3(0.0, actual_height - 0.32, -half_d))
	# Roof, fascia and a simple raised parapet.
	_add_box(parent, Vector3(width + 0.45, 0.32, depth + 0.45), trim_colour, origin + Vector3(0.0, actual_height + 0.16, 0.0))
	_add_box(parent, Vector3(width + 0.2, 0.3, 0.28), trim_colour, origin + Vector3(0.0, actual_height + 0.32, -half_d))
	# Windows and floor bands.
	for floor_index in range(floors):
		var y := 1.75 + float(floor_index) * 3.35
		for side in [-1.0, 1.0]:
			_add_box(parent, Vector3(width * 0.22, 1.25, 0.1), Color(0.13, 0.25, 0.32), origin + Vector3(side * width * 0.31, y, -half_d - 0.07))
			_add_box(parent, Vector3(width * 0.24, 0.12, 0.16), trim_colour, origin + Vector3(side * width * 0.31, y - 0.69, -half_d - 0.1))
		_add_box(parent, Vector3(width + 0.08, 0.12, 0.24), trim_colour, origin + Vector3(0.0, 0.25 + float(floor_index) * 3.35, -half_d - 0.12))
	# Open entrance, canopy, steps and sign.
	_add_box(parent, Vector3(width * 0.34, 0.18, 1.55), trim_colour, origin + Vector3(0.0, 2.65, -half_d - 0.78))
	_add_box(parent, Vector3(0.22, 2.65, 0.24), trim_colour, origin + Vector3(-width * 0.19, 1.33, -half_d - 0.12))
	_add_box(parent, Vector3(0.22, 2.65, 0.24), trim_colour, origin + Vector3(width * 0.19, 1.33, -half_d - 0.12))
	_add_box(parent, Vector3(width * 0.4, 0.22, 1.4), Color(0.42, 0.43, 0.42), origin + Vector3(0.0, 0.12, -half_d - 1.0))
	_add_box(parent, Vector3(width * 0.56, 0.72, 0.16), sign_colour, origin + Vector3(0.0, actual_height - 1.35, -half_d - 0.18))
	# Room dressing and stock are generated from the building purpose.
	var furniture_kind := String(data.get("furniture", "office"))
	# Detailed furniture is created only when the player enters this building.
	# Distant buildings keep compact inventory and mission data to protect mobile memory.
	var generated_inventory := generate_inventory(rng, furniture_kind, floors)
	var building_mission := mission_for_type(String(data.get("id", "home")), generated_inventory, rng)
	# Exterior details: wall lights, planters and a small public seating area.
	for side in [-1.0, 1.0]:
		_add_box(parent, Vector3(0.16, 0.55, 0.16), trim_colour, origin + Vector3(side * (half_w + 0.28), 2.8, -half_d - 0.2))
		_add_box(parent, Vector3(0.48, 0.42, 0.48), Color(0.27, 0.25, 0.2), origin + Vector3(side * (half_w + 0.9), 0.21, -half_d + 0.4))
		_add_box(parent, Vector3(0.36, 0.42, 0.36), Color(0.15, 0.34, 0.18), origin + Vector3(side * (half_w + 0.9), 0.62, -half_d + 0.4))
	_add_box(parent, Vector3(1.8, 0.18, 0.48), trim_colour, origin + Vector3(0.0, 0.62, -half_d - 2.1))
	_add_box(parent, Vector3(1.8, 0.18, 0.12), trim_colour, origin + Vector3(0.0, 0.95, -half_d - 2.3))
	return {"position":origin + Vector3(0.0, actual_height * 0.5, 0.0),"entrance":origin + Vector3(0.0, 0.0, -half_d - 1.0),"radius":maxf(width, depth) * 0.5 + 1.0,"width":width,"depth":depth,"height":actual_height,"name":String(data.get("name", "Building")),"building_type":String(data.get("id", "home")),"floors":floors,"inventory":generated_inventory,"inventory_units":int(generated_inventory.get("total_units", 0)),"mission":building_mission}

static func type_for_index(index: int, seed_value: int = 0) -> String:
	return String(BUILDING_TYPES[posmod(index + seed_value, BUILDING_TYPES.size())].get("id", "home"))

static func _choose_type(rng: RandomNumberGenerator, requested_type: String) -> Dictionary:
	if requested_type != "":
		for item in BUILDING_TYPES:
			if String(item.get("id", "")) == requested_type:
				return item
	return BUILDING_TYPES[rng.randi_range(0, BUILDING_TYPES.size() - 1)]

static func _build_interior(parent: Node3D, rng: RandomNumberGenerator, origin: Vector3, width: float, depth: float, height: float, furniture_kind: String) -> void:
	var inner_w := width * 0.68
	var inner_d := depth * 0.58
	var back_z := depth * 0.18
	var desk_colour := Color(0.36, 0.23, 0.14)
	# Every kit receives ceiling lights and an internal service path.
	for light_x in [-width * 0.22, width * 0.22]:
		_add_box(parent, Vector3(0.65, 0.12, 0.65), Color(0.95, 0.82, 0.55), origin + Vector3(light_x, minf(height - 0.6, 3.0), 0.0))
	if furniture_kind == "medical":
		for index in range(2):
			var x := -width * 0.2 + float(index) * width * 0.4
			_add_box(parent, Vector3(2.0, 0.28, 0.85), Color(0.82, 0.84, 0.82), origin + Vector3(x, 0.55, back_z))
			_add_box(parent, Vector3(0.22, 0.42, 0.22), Color(0.35, 0.48, 0.52), origin + Vector3(x - 0.72, 0.9, back_z))
		_add_box(parent, Vector3(1.8, 1.2, 0.45), Color(0.78, 0.8, 0.76), origin + Vector3(0.0, 1.0, depth * 0.34))
	elif furniture_kind == "shop":
		for shelf_index in range(3):
			var x := -width * 0.25 + float(shelf_index) * width * 0.25
			_add_box(parent, Vector3(0.48, 1.65, inner_d), Color(0.39, 0.28, 0.18), origin + Vector3(x, 0.95, 0.0))
			for level in range(3):
				_add_box(parent, Vector3(0.55, 0.16, inner_d * 0.88), Color(0.68, 0.51, 0.28), origin + Vector3(x, 0.5 + float(level) * 0.5, 0.0))
		_add_box(parent, Vector3(width * 0.48, 0.95, 0.65), desk_colour, origin + Vector3(0.0, 0.65, -depth * 0.12))
	elif furniture_kind == "garage":
		_add_box(parent, Vector3(width * 0.52, 0.35, 1.0), Color(0.36, 0.38, 0.38), origin + Vector3(0.0, 0.22, depth * 0.2))
		for side in [-1.0, 1.0]:
			_add_box(parent, Vector3(0.55, 1.6, 0.5), Color(0.34, 0.38, 0.4), origin + Vector3(side * width * 0.28, 0.9, depth * 0.22))
			_add_box(parent, Vector3(0.8, 0.18, 0.6), Color(0.52, 0.36, 0.18), origin + Vector3(side * width * 0.28, 1.8, depth * 0.22))
	elif furniture_kind == "school":
		for row in range(2):
			for column in range(2):
				var x := (float(column) - 0.5) * width * 0.32
				var z := (float(row) - 0.5) * depth * 0.25
				_add_box(parent, Vector3(1.0, 0.12, 0.65), desk_colour, origin + Vector3(x, 0.75, z))
				_add_box(parent, Vector3(0.85, 0.72, 0.12), Color(0.34, 0.26, 0.18), origin + Vector3(x, 0.4, z + 0.55))
		_add_box(parent, Vector3(width * 0.45, 1.1, 0.12), Color(0.12, 0.28, 0.2), origin + Vector3(0.0, 1.7, depth * 0.34))
	else:
		_add_box(parent, Vector3(width * 0.42, 0.85, 0.65), desk_colour, origin + Vector3(0.0, 0.6, depth * 0.22))
		_add_box(parent, Vector3(width * 0.22, 0.45, 0.55), Color(0.42, 0.3, 0.2), origin + Vector3(-width * 0.24, 0.42, -depth * 0.12))
		_add_box(parent, Vector3(width * 0.22, 0.45, 0.55), Color(0.42, 0.3, 0.2), origin + Vector3(width * 0.24, 0.42, -depth * 0.12))
		if furniture_kind == "home":
			# Living room seating, bedroom furniture and kitchen storage.
			_add_box(parent, Vector3(width * 0.38, 0.38, 0.78), Color(0.42, 0.28, 0.2), origin + Vector3(0.0, 0.42, -depth * 0.28))
			_add_box(parent, Vector3(width * 0.38, 0.62, 0.16), Color(0.36, 0.23, 0.17), origin + Vector3(0.0, 0.78, -depth * 0.56))
			_add_box(parent, Vector3(width * 0.42, 0.24, 1.25), Color(0.34, 0.38, 0.44), origin + Vector3(width * 0.22, 0.48, depth * 0.02))
			_add_box(parent, Vector3(width * 0.4, 0.16, 1.2), Color(0.78, 0.74, 0.66), origin + Vector3(width * 0.22, 0.68, depth * 0.02))
			_add_box(parent, Vector3(0.75, 1.45, 0.55), Color(0.3, 0.22, 0.15), origin + Vector3(-width * 0.28, 0.72, depth * 0.22))
			_add_box(parent, Vector3(width * 0.32, 0.9, 0.62), Color(0.34, 0.28, 0.2), origin + Vector3(-width * 0.25, 0.48, -depth * 0.34))
	# Low partitions make the floor plan read as rooms without blocking the central walkway.
	if height > 8.0:
		_add_box(parent, Vector3(0.16, 2.5, inner_d * 0.55), Color(0.48, 0.5, 0.48), origin + Vector3(-inner_w * 0.28, 1.25, depth * 0.12))

static func _add_box(parent: Node3D, size: Vector3, colour: Color, position: Vector3) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add(parent, mesh, colour, position)

static func _add(parent: Node3D, mesh: Mesh, colour: Color, position: Vector3) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.82
	instance.material_override = material
	instance.position = position
	parent.add_child(instance)
	return instance


static func generate_inventory(rng: RandomNumberGenerator, furniture_kind: String, floors: int = 1) -> Dictionary:
	# Compact stock records: thousands of buildings can have unique contents
	# without creating a MeshInstance3D for every item.
	var pools := {
		"home": ["chair", "table", "bed", "sofa", "cupboard", "lamp", "books", "clothes", "cooking pot", "food packet", "water bottle", "blanket", "refrigerator", "kitchen counter"],
		"shop": ["food crate", "water bottle", "grain sack", "fruit basket", "medicine box", "cleaning supply", "cloth roll", "tool pack", "battery pack", "cooking oil"],
		"medical": ["first-aid kit", "bandage pack", "clean water", "medical gloves", "medicine box", "stretcher", "sanitiser", "emergency blanket", "torch", "radio battery"],
		"office": ["desk", "chair", "sofa", "filing cabinet", "radio", "paper bundle", "computer", "battery pack", "first-aid kit", "torch", "water bottle", "locker", "shelf"],
		"garage": ["repair toolkit", "spare tyre", "engine part", "fuel canister", "battery", "rope", "metal sheet", "safety helmet", "repair kit", "water bottle"],
		"school": ["desk", "chair", "book bundle", "notebook", "chalk box", "water bottle", "first-aid kit", "sports kit", "school bag", "science kit"]
	}
	var selected_pool: Array = pools.get(furniture_kind, pools["office"])
	var stock: Array[Dictionary] = []
	var total_units := 0
	var item_count := rng.randi_range(5, 9) + mini(3, maxi(0, floors - 1))
	for index in range(item_count):
		var item_name := String(selected_pool[rng.randi_range(0, selected_pool.size() - 1)])
		var quantity := rng.randi_range(1, 8) * maxi(1, floors)
		stock.append({"item": item_name, "visual_id": item_name.to_snake_case(), "quantity": quantity})
		total_units += quantity
	return {"category": furniture_kind, "items": stock, "total_units": total_units}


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
		"community": [{"kind":"collect","item":"water supplies","title":"Community water distribution","objective":"Collect the sealed water supplies for the community shelter."}]
	}
	var options: Array = mission_pool.get(building_type, mission_pool["home"])
	var chosen: Dictionary = options[rng.randi_range(0, options.size() - 1)].duplicate(true)
	chosen["building_type"] = building_type
	chosen["reward"] = "supply"
	chosen["completed"] = false
	return chosen
