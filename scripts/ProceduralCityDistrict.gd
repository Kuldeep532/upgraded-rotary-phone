class_name ProceduralCityDistrict
extends RefCounted

static func build(parent: Node3D, seed_value: int, radius: int = 3) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var created := 0
	var collision_entries: Array[Dictionary] = []
	var road_material := _material(Color(0.075, 0.085, 0.1))
	var lane_material := _material(Color(0.9, 0.72, 0.32))
	var building_palette := [Color(0.25, 0.32, 0.4), Color(0.42, 0.45, 0.48), Color(0.56, 0.43, 0.34), Color(0.3, 0.42, 0.38), Color(0.48, 0.4, 0.5)]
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
					var height := rng.randf_range(8.0, 54.0)
					var width := rng.randf_range(9.0, 14.0)
					var depth := rng.randf_range(9.0, 14.0)
					var pos := center + Vector3(side_x * rng.randf_range(12.0, 16.0), height * 0.5, side_z * rng.randf_range(12.0, 16.0))
					var building := BoxMesh.new()
					building.size = Vector3(width, height, depth)
					_add(parent, building, _material(building_palette[rng.randi_range(0, building_palette.size() - 1)]), pos)
					collision_entries.append({"position":pos,"radius":maxf(width, depth) * 0.5 + 0.9})
					# Visible ground-floor entrance, canopy and step for every generated block.
					var door := BoxMesh.new()
					door.size = Vector3(1.45, 2.35, 0.12)
					_add(parent, door, _material(Color(0.12, 0.16, 0.2)), pos + Vector3(0.0, -height * 0.5 + 1.18, depth * 0.5 + 0.07))
					var canopy := BoxMesh.new()
					canopy.size = Vector3(2.1, 0.18, 0.85)
					_add(parent, canopy, _material(Color(0.22, 0.28, 0.32)), pos + Vector3(0.0, -height * 0.5 + 2.45, depth * 0.5 + 0.38))
					var step := BoxMesh.new()
					step.size = Vector3(2.0, 0.18, 0.75)
					_add(parent, step, _material(Color(0.42, 0.42, 0.4)), pos + Vector3(0.0, -height * 0.5 + 0.09, depth * 0.5 + 0.4))
					for floor_index in range(maxi(2, int(height / 3.0))):
						for window_index in range(2):
							var window := BoxMesh.new()
							window.size = Vector3(width * 0.28, 0.55, 0.08)
							var window_colour := Color(0.95, 0.76, 0.42) if rng.randf() > 0.28 else Color(0.13, 0.22, 0.3)
							_add(parent, window, _material(window_colour), pos + Vector3((float(window_index) - 0.5) * width * 0.46, -height * 0.5 + 1.8 + float(floor_index) * 2.8, depth * 0.51))
							created += 1
					created += 1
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
