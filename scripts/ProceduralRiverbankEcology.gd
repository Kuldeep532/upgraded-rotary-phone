class_name ProceduralRiverbankEcology
extends RefCounted
## Batched, low-poly wetland scenery. One MultiMesh per plant/wood type keeps
## draw calls low; no per-frame animation or particle simulation is required.

static func build(parent: Node3D, rng: RandomNumberGenerator, setting_name: String, half_width: float, half_length: float, center_z: float) -> void:
	if parent == null:
		return
	var wetland := setting_name in ["river", "deep_river", "swamp", "waterfall", "lakeside", "dawn", "mountain", "crystal_lake"]
	if not wetland:
		return
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.12
	trunk_mesh.bottom_radius = 0.22
	trunk_mesh.height = 1.0
	trunk_mesh.radial_segments = 6
	trunk_mesh.material = _material(Color(0.28, 0.2, 0.12))
	var canopy_mesh := SphereMesh.new()
	canopy_mesh.radius = 0.7
	canopy_mesh.height = 1.1
	canopy_mesh.radial_segments = 7
	canopy_mesh.rings = 4
	canopy_mesh.material = _material(Color(0.2, 0.36, 0.19))
	var root_mesh := CylinderMesh.new()
	root_mesh.top_radius = 0.035
	root_mesh.bottom_radius = 0.11
	root_mesh.height = 1.0
	root_mesh.radial_segments = 5
	root_mesh.material = _material(Color(0.32, 0.23, 0.14))
	var pad_mesh := CylinderMesh.new()
	pad_mesh.top_radius = 0.48
	pad_mesh.bottom_radius = 0.48
	pad_mesh.height = 0.07
	pad_mesh.radial_segments = 9
	pad_mesh.material = _material(Color(0.2, 0.42, 0.2))
	var leaf_mesh := SphereMesh.new()
	leaf_mesh.radius = 0.28
	leaf_mesh.height = 0.7
	leaf_mesh.radial_segments = 6
	leaf_mesh.rings = 3
	leaf_mesh.material = _material(Color(0.28, 0.48, 0.2))
	var trunks: Array[Transform3D] = []
	var canopies: Array[Transform3D] = []
	var roots: Array[Transform3D] = []
	var pads: Array[Transform3D] = []
	var leaves: Array[Transform3D] = []
	var fallen_logs: Array[Transform3D] = []
	var reed_stems: Array[Transform3D] = []
	var reed_heads: Array[Transform3D] = []
	var tree_count := 4 if setting_name == "swamp" else (2 if setting_name == "lakeside" else 3)
	for side in [-1.0, 1.0]:
		for tree_index in range(tree_count):
			var z := center_z + rng.randf_range(-half_length * 0.72, half_length * 0.72)
			var shore_x := side * (half_width + rng.randf_range(0.45, 1.25))
			var base := Vector3(shore_x, 0.0, z)
			var tree_height := rng.randf_range(2.8, 4.2)
			trunks.append(Transform3D(Basis.from_scale(Vector3(1.0, tree_height, 1.0)), base + Vector3(0.0, tree_height * 0.5, 0.0)))
			canopies.append(Transform3D(Basis.from_scale(Vector3(rng.randf_range(1.5, 2.1), 1.25, rng.randf_range(1.5, 2.1))), base + Vector3(0.0, tree_height + 0.5, 0.0)))
			if setting_name == "swamp" and tree_index % 2 == 0:
				var log_mesh_length := rng.randf_range(1.8, 3.2)
				var log_angle := rng.randf_range(-0.9, 0.9)
				var log_basis := Basis(Vector3.UP, log_angle) * Basis(Vector3.FORWARD, PI * 0.5)
				log_basis = log_basis.scaled(Vector3(0.48, log_mesh_length, 0.48))
				fallen_logs.append(Transform3D(log_basis, base + Vector3(side * rng.randf_range(-0.5, 0.5), 0.16, rng.randf_range(-1.0, 1.0))))
			for root_index in range(3):
				var angle := float(root_index) * TAU / 3.0 + rng.randf_range(-0.3, 0.3)
				var reach := rng.randf_range(1.0, 1.8)
				var end_point := base + Vector3(cos(angle) * reach, 0.12, sin(angle) * reach)
				var direction := end_point - (base + Vector3(0.0, 0.48, 0.0))
				var axis := Vector3.UP.cross(direction).normalized()
				if axis.length_squared() < 0.001:
					axis = Vector3.RIGHT
				var basis := Basis(axis, Vector3.UP.angle_to(direction))
				basis = basis.scaled(Vector3(0.75, direction.length(), 0.75))
				roots.append(Transform3D(basis, base + Vector3(0.0, 0.48, 0.0) + direction * 0.5))
		for reed_index in range(7):
			var reed_z := center_z + rng.randf_range(-half_length * 0.82, half_length * 0.82)
			var reed_x := side * (half_width + rng.randf_range(0.35, 1.35))
			var reed_height := rng.randf_range(0.65, 1.35)
			var reed_base := Vector3(reed_x, 0.0, reed_z)
			var reed_angle := rng.randf_range(-0.22, 0.22)
			var reed_basis := Basis(Vector3.UP, reed_angle).scaled(Vector3(0.72, reed_height, 0.72))
			reed_stems.append(Transform3D(reed_basis, reed_base + Vector3(0.0, reed_height * 0.5, 0.0)))
			var head_basis := Basis.from_scale(Vector3(0.8, 1.0, 0.8))
			reed_heads.append(Transform3D(head_basis, reed_base + Vector3(0.0, reed_height + 0.12, 0.0)))
		for plant_index in range(4):
			var water_x := side * rng.randf_range(half_width * 0.48, half_width * 0.88)
			var water_z := center_z + rng.randf_range(-half_length * 0.8, half_length * 0.8)
			var plant_base := Vector3(water_x, 0.13, water_z)
			pads.append(Transform3D(Basis.from_scale(Vector3(rng.randf_range(0.7, 1.1), 1.0, rng.randf_range(0.7, 1.1))), plant_base))
			for leaf_index in range(2):
				var leaf_angle := rng.randf_range(0.0, TAU)
				var leaf_basis := Basis(Vector3.UP, leaf_angle).scaled(Vector3(0.55, 1.0, 0.28))
				leaves.append(Transform3D(leaf_basis, plant_base + Vector3(cos(leaf_angle) * 0.32, 0.22, sin(leaf_angle) * 0.32)))
	_add_batch(parent, "Mangrove_Trunks", trunk_mesh, trunks)
	_add_batch(parent, "Mangrove_Canopies", canopy_mesh, canopies)
	_add_batch(parent, "Exposed_Mangrove_Roots", root_mesh, roots)
	_add_batch(parent, "Floating_Wetland_Pads", pad_mesh, pads)
	_add_batch(parent, "Aquatic_Leaves", leaf_mesh, leaves)
	var reed_mesh := CylinderMesh.new()
	reed_mesh.top_radius = 0.018
	reed_mesh.bottom_radius = 0.035
	reed_mesh.height = 1.0
	reed_mesh.radial_segments = 5
	reed_mesh.material = _material(Color(0.34, 0.42, 0.18))
	var reed_head_mesh := SphereMesh.new()
	reed_head_mesh.radius = 0.075
	reed_head_mesh.height = 0.22
	reed_head_mesh.radial_segments = 6
	reed_head_mesh.rings = 3
	reed_head_mesh.material = _material(Color(0.48, 0.31, 0.16))
	_add_batch(parent, "Riverbank_Cattail_Reeds", reed_mesh, reed_stems)
	_add_batch(parent, "Riverbank_Reed_Heads", reed_head_mesh, reed_heads)
	if not fallen_logs.is_empty():
		var log_mesh := CylinderMesh.new()
		log_mesh.top_radius = 0.13
		log_mesh.bottom_radius = 0.17
		log_mesh.height = 1.0
		log_mesh.radial_segments = 6
		log_mesh.material = _material(Color(0.19, 0.14, 0.09))
		_add_batch(parent, "Waterlogged_Fallen_Mangrove_Logs", log_mesh, fallen_logs)

static func _add_batch(parent: Node3D, node_name: String, mesh: Mesh, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for index in range(transforms.size()):
		multi.set_instance_transform(index, transforms[index])
	var instance := MultiMeshInstance3D.new()
	instance.name = node_name
	instance.multimesh = multi
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)

static func _material(colour: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.92
	return material
