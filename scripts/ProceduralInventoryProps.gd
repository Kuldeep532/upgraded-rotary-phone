class_name ProceduralInventoryProps
extends RefCounted
## Lightweight, code-built item props for a building that is currently being visited.
## Do not call build_display for every distant building. Create props only for the
## active interior and free that interior when the player leaves.

const MAX_DISPLAY_ITEMS := 6

static func build_display(parent: Node3D, inventory: Dictionary, origin: Vector3 = Vector3.ZERO, max_items: int = MAX_DISPLAY_ITEMS) -> Array[Node3D]:
	var created: Array[Node3D] = []
	var entries: Array = inventory.get("items", [])
	var limit := mini(maxi(0, max_items), MAX_DISPLAY_ITEMS)
	for index in range(mini(entries.size(), limit)):
		var entry: Dictionary = entries[index]
		var item_name := String(entry.get("item", "supply"))
		var prop := create_item_prop(item_name, origin + Vector3(float(index % 3) * 1.15 - 1.15, 0.0, float(index / 3) * 1.15 - 0.55))
		parent.add_child(prop)
		created.append(prop)
	return created


static func create_item_prop(item_name: String, position: Vector3 = Vector3.ZERO, size: float = 1.0) -> Node3D:
	var root := Node3D.new()
	root.name = "Stock_" + item_name.to_snake_case()
	root.position = position
	var key := item_name.to_snake_case()
	var wood := Color(0.38, 0.23, 0.12)
	var cloth := Color(0.48, 0.38, 0.28)
	var metal := Color(0.42, 0.48, 0.5)
	var green := Color(0.18, 0.42, 0.22)
	match key:
		"water_bottle", "clean_water":
			_add_cylinder(root, 0.16, 0.16, 0.62, Color(0.18, 0.55, 0.72), Vector3(0.0, 0.31, 0.0), size)
			_add_box(root, Vector3(0.18, 0.08, 0.18), Color(0.12, 0.28, 0.38), Vector3(0.0, 0.66, 0.0), size)
		"brass_bell":
			_add_cylinder(root, 0.12, 0.25, 0.42, Color(0.78, 0.58, 0.2), Vector3(0.0, 0.22, 0.0), size)
			_add_sphere(root, 0.07, Color(0.42, 0.28, 0.12), Vector3(0.0, 0.48, 0.0), size)
		"oil_lamp":
			_add_cylinder(root, 0.2, 0.24, 0.16, Color(0.72, 0.48, 0.16), Vector3(0.0, 0.08, 0.0), size)
			_add_sphere(root, 0.12, Color(0.98, 0.62, 0.18), Vector3(0.0, 0.26, 0.0), size)
		"flower_offering":
			_add_sphere(root, 0.2, Color(0.9, 0.58, 0.18), Vector3(-0.12, 0.12, 0.0), size)
			_add_sphere(root, 0.2, Color(0.82, 0.22, 0.34), Vector3(0.12, 0.12, 0.0), size)
		"water_pot":
			_add_sphere(root, 0.28, Color(0.56, 0.42, 0.28), Vector3(0.0, 0.28, 0.0), size)
		"prayer_mat", "cleaning_cloth":
			_add_box(root, Vector3(0.82, 0.08, 0.58), Color(0.48, 0.22, 0.18), Vector3(0.0, 0.04, 0.0), size)
		"food_crate", "fruit_basket", "food_packet", "cooking_oil", "grain_sack":
			_add_box(root, Vector3(0.72, 0.48, 0.62), wood if key == "food_crate" else green, Vector3(0.0, 0.24, 0.0), size)
			_add_box(root, Vector3(0.76, 0.07, 0.66), cloth, Vector3(0.0, 0.49, 0.0), size)
		"medicine_box", "first_aid_kit", "medical_kit", "bandage_pack", "medical_gloves", "sanitiser", "repair_kit", "fire_response_kit", "emergency_blanket":
			_add_box(root, Vector3(0.62, 0.34, 0.42), Color(0.78, 0.8, 0.76), Vector3(0.0, 0.17, 0.0), size)
			_add_box(root, Vector3(0.12, 0.36, 0.05), Color(0.72, 0.12, 0.12), Vector3(0.0, 0.18, -0.22), size)
		"sofa":
			_add_box(root, Vector3(1.8, 0.34, 0.72), cloth, Vector3(0.0, 0.42, 0.0), size)
			_add_box(root, Vector3(1.8, 0.62, 0.18), cloth.darkened(0.12), Vector3(0.0, 0.78, 0.27), size)
			for side in [-1.0, 1.0]:
				_add_box(root, Vector3(0.18, 0.52, 0.72), wood, Vector3(side * 0.82, 0.62, 0.0), size)
		"refrigerator", "locker", "shelf":
			_add_box(root, Vector3(0.72, 1.65, 0.62), metal if key != "shelf" else wood, Vector3(0.0, 0.82, 0.0), size)
			_add_box(root, Vector3(0.08, 0.12, 0.08), Color(0.8, 0.78, 0.64), Vector3(0.25, 0.82, -0.34), size)
		"kitchen_counter", "checkout_counter":
			_add_box(root, Vector3(1.85, 0.92, 0.72), wood, Vector3(0.0, 0.46, 0.0), size)
			_add_box(root, Vector3(1.92, 0.14, 0.78), metal, Vector3(0.0, 0.99, 0.0), size)
			if key == "checkout_counter":
				_add_box(root, Vector3(0.52, 0.28, 0.32), Color(0.12, 0.28, 0.32), Vector3(0.48, 1.2, 0.0), size)
		"display_table", "medical_display_table", "parts_table", "produce_table":
			_add_box(root, Vector3(1.35, 0.12, 0.88), wood, Vector3(0.0, 0.78, 0.0), size)
			for x in [-0.52, 0.52]:
				for z in [-0.3, 0.3]:
					_add_box(root, Vector3(0.09, 0.74, 0.09), wood, Vector3(x, 0.37, z), size)
			if key == "medical_display_table":
				_add_box(root, Vector3(0.48, 0.3, 0.34), Color(0.78, 0.8, 0.76), Vector3(0.0, 0.98, 0.0), size)
			elif key == "parts_table":
				_add_box(root, Vector3(0.46, 0.28, 0.34), metal, Vector3(0.0, 0.98, 0.0), size)
			else:
				_add_box(root, Vector3(0.42, 0.22, 0.34), green, Vector3(0.0, 0.95, 0.0), size)
		"fire_extinguisher":
			_add_cylinder(root, 0.16, 0.18, 0.72, Color(0.76, 0.12, 0.08), Vector3(0.0, 0.36, 0.0), size)
		"chair":
			_add_box(root, Vector3(0.62, 0.12, 0.58), wood, Vector3(0.0, 0.55, 0.0), size)
			_add_box(root, Vector3(0.62, 0.62, 0.12), wood, Vector3(0.0, 0.88, 0.23), size)
			for x in [-0.23, 0.23]:
				for z in [-0.2, 0.2]:
					_add_box(root, Vector3(0.09, 0.55, 0.09), wood, Vector3(x, 0.27, z), size)
		"table", "desk":
			_add_box(root, Vector3(1.1, 0.12, 0.72), wood, Vector3(0.0, 0.82, 0.0), size)
			for x in [-0.43, 0.43]:
				for z in [-0.24, 0.24]:
					_add_box(root, Vector3(0.09, 0.78, 0.09), wood, Vector3(x, 0.39, z), size)
		"bed", "stretcher":
			_add_box(root, Vector3(1.45, 0.18, 0.72), metal, Vector3(0.0, 0.55, 0.0), size)
			_add_box(root, Vector3(1.38, 0.16, 0.68), Color(0.72, 0.7, 0.62), Vector3(0.0, 0.69, 0.0), size)
		"cupboard", "filing_cabinet", "books", "book_bundle", "notebook", "paper_bundle", "school_bag":
			_add_box(root, Vector3(0.62, 0.82, 0.42), wood if key == "cupboard" else Color(0.28, 0.36, 0.48), Vector3(0.0, 0.41, 0.0), size)
			_add_box(root, Vector3(0.66, 0.06, 0.46), cloth, Vector3(0.0, 0.82, 0.0), size)
		"radio", "emergency_radio", "dispatch_log", "computer":
			_add_box(root, Vector3(0.68, 0.36, 0.42), metal, Vector3(0.0, 0.18, 0.0), size)
			_add_box(root, Vector3(0.08, 0.48, 0.08), metal, Vector3(0.22, 0.58, -0.08), size)
			_add_box(root, Vector3(0.18, 0.08, 0.05), Color(0.16, 0.62, 0.3), Vector3(-0.12, 0.25, -0.22), size)
		"spare_tyre":
			_add_torus(root, 0.34, 0.11, Color(0.08, 0.09, 0.1), Vector3(0.0, 0.36, 0.0), size)
		"battery", "battery_pack", "radio_battery", "vehicle_battery":
			_add_box(root, Vector3(0.52, 0.34, 0.36), Color(0.18, 0.2, 0.22), Vector3(0.0, 0.17, 0.0), size)
			_add_box(root, Vector3(0.12, 0.08, 0.1), Color(0.78, 0.68, 0.22), Vector3(-0.13, 0.38, 0.0), size)
		"lamp", "torch":
			_add_cylinder(root, 0.12, 0.16, 0.48, metal, Vector3(0.0, 0.24, 0.0), size)
			_add_sphere(root, 0.16, Color(0.92, 0.78, 0.4), Vector3(0.0, 0.51, 0.0), size)
		"rope", "clothes", "blanket", "cloth_roll":
			_add_box(root, Vector3(0.68, 0.2, 0.46), cloth, Vector3(0.0, 0.12, 0.0), size)
		"repair_toolkit", "toolkit", "tool_pack", "toolbox", "engine_part", "metal_sheet", "safety_helmet", "science_kit", "sports_kit", "chalk_box", "cooking_pot", "water_crate", "water_supplies", "supply_crate", "medical_kit", "rope", "radio_battery":
			_add_box(root, Vector3(0.68, 0.38, 0.46), metal, Vector3(0.0, 0.19, 0.0), size)
			_add_box(root, Vector3(0.72, 0.08, 0.5), Color(0.72, 0.42, 0.12), Vector3(0.0, 0.42, 0.0), size)
		_:
			_add_box(root, Vector3(0.56, 0.42, 0.48), green, Vector3(0.0, 0.21, 0.0), size)
	return root


static func _add_box(root: Node3D, dimensions: Vector3, colour: Color, at: Vector3, scale_value: float) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions * scale_value
	_add_mesh(root, mesh, colour, at * scale_value)


static func _add_cylinder(root: Node3D, top: float, bottom: float, height: float, colour: Color, at: Vector3, scale_value: float) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top * scale_value
	mesh.bottom_radius = bottom * scale_value
	mesh.height = height * scale_value
	mesh.radial_segments = 8
	_add_mesh(root, mesh, colour, at * scale_value)


static func _add_sphere(root: Node3D, radius: float, colour: Color, at: Vector3, scale_value: float) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius * scale_value
	mesh.height = radius * 2.0 * scale_value
	mesh.radial_segments = 8
	mesh.rings = 4
	_add_mesh(root, mesh, colour, at * scale_value)


static func _add_torus(root: Node3D, outer: float, inner: float, colour: Color, at: Vector3, scale_value: float) -> void:
	var mesh := TorusMesh.new()
	mesh.outer_radius = outer * scale_value
	mesh.inner_radius = inner * scale_value
	mesh.rings = 8
	mesh.ring_segments = 6
	_add_mesh(root, mesh, colour, at * scale_value)


static func _add_mesh(root: Node3D, mesh: Mesh, colour: Color, at: Vector3) -> void:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.88
	part.material_override = material
	part.position = at
	root.add_child(part)
