class_name ProceduralCityDistrict
extends RefCounted

static func build(parent: Node3D, seed_value: int, radius: int = 3) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var collision_entries: Array[Dictionary] = []
	var building_index := 0
	var road_material := _material(Color(0.075, 0.085, 0.1))
	for block_x in range(-radius, radius + 1):
		for block_z in range(-radius, radius + 1):
			var center := Vector3(float(block_x) * 42.0, 0.0, float(block_z) * 42.0)
			var road_x := BoxMesh.new()
			road_x.size = Vector3(8.0, 0.12, 42.0)
			_add(parent, road_x, road_material, center + Vector3(0, 0.02, 0))
			var road_z := BoxMesh.new()
			road_z.size = Vector3(42.0, 0.12, 8.0)
			_add(parent, road_z, road_material, center + Vector3(0, 0.025, 0))
			for side_x in [-1.0, 1.0]:
				for side_z in [-1.0, 1.0]:
					var width := rng.randf_range(9.0, 13.0)
					var depth := rng.randf_range(9.0, 13.0)
					var height := rng.randf_range(8.0, 30.0)
					var pos := center + Vector3(side_x * rng.randf_range(12.0, 16.0), 0.0, side_z * rng.randf_range(12.0, 16.0))
					var building_type := ProceduralBuildingSystem.type_for_index(building_index, seed_value)
					collision_entries.append(ProceduralBuildingSystem.build(parent, rng, pos, building_type, width, depth, height))
					building_index += 1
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
