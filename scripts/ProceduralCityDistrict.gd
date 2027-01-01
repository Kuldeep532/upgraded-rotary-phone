class_name ProceduralCityDistrict
extends RefCounted
## Coordinate-seeded city generator. A cell can be regenerated independently.

const BLOCK_SPACING := 42.0
const ROAD_WIDTH := 8.0

static func building_record(seed_value: int, block_x: int, block_z: int, quadrant_x: int, quadrant_z: int) -> Dictionary:
	var key := "%d|%d|%d|%d|%d" % [seed_value, block_x, block_z, quadrant_x, quadrant_z]
	var rng := RandomNumberGenerator.new()
	rng.seed = abs(hash("JungleGuardian.CityBuilding.v2|" + key))
	if rng.seed == 0:
		rng.seed = 1
	var index := (block_x * 73856093) ^ (block_z * 19349663) ^ (quadrant_x * 83492791) ^ (quadrant_z * 297121507)
	var building_type := ProceduralBuildingSystem.type_for_index(index, seed_value)
	# Temple landmarks are intentionally distributed through city blocks, not
	# stamped into every street. Their placement is stable for the same seed.
	if posmod(abs(index + seed_value), 13) == 0:
		building_type = "temple"
	elif posmod(abs(index + seed_value), 29) == 0:
		building_type = "heritage_temple"
	return {
		"building_id": key,
		"position": Vector3(float(block_x) * BLOCK_SPACING + float(quadrant_x) * rng.randf_range(12.0, 16.0), 0.0, float(block_z) * BLOCK_SPACING + float(quadrant_z) * rng.randf_range(12.0, 16.0)),
		"width": rng.randf_range(9.0, 13.0),
		"depth": rng.randf_range(9.0, 13.0),
		"height": rng.randf_range(8.0, 30.0),
		"type": building_type,
		"seed": int(rng.seed)
	}

static func build(parent: Node3D, seed_value: int, radius: int = 1, center_block_x: int = 0, center_block_z: int = 0) -> Array[Dictionary]:
	var collision_entries: Array[Dictionary] = []
	var road_material := _material(Color(0.075, 0.085, 0.1))
	for block_x in range(center_block_x - radius, center_block_x + radius + 1):
		for block_z in range(center_block_z - radius, center_block_z + radius + 1):
			var center := Vector3(float(block_x) * BLOCK_SPACING, 0.0, float(block_z) * BLOCK_SPACING)
			var road_x := BoxMesh.new()
			road_x.size = Vector3(ROAD_WIDTH, 0.12, BLOCK_SPACING)
			_add(parent, road_x, road_material, center + Vector3(0, 0.02, 0))
			var road_z := BoxMesh.new()
			road_z.size = Vector3(BLOCK_SPACING, 0.12, ROAD_WIDTH)
			_add(parent, road_z, road_material, center + Vector3(0, 0.025, 0))
			for side_x in [-1, 1]:
				for side_z in [-1, 1]:
					var record := building_record(seed_value, block_x, block_z, side_x, side_z)
					var building_rng := RandomNumberGenerator.new()
					building_rng.seed = int(record["seed"])
					var data: Dictionary = ProceduralBuildingSystem.build(parent, building_rng, record["position"], String(record["type"]), float(record["width"]), float(record["depth"]), float(record["height"]))
					data["building_id"] = String(record["building_id"])
					data["district"] = true
					data["grid_x"] = block_x
					data["grid_z"] = block_z
					data["quadrant_x"] = side_x
					data["quadrant_z"] = side_z
					data["generation_seed"] = record["seed"]
					collision_entries.append(data)
	return collision_entries

static func _material(colour: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.78
	return material

static func _add(parent: Node3D, mesh: Mesh, material: Material, position: Vector3) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = material
	item.position = position
	parent.add_child(item)
	return item
