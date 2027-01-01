class_name ProceduralSurvivalWorld
extends RefCounted
## Shared procedural world features. Geometry is generated from a deterministic scene seed.

static func build_desert(stage: Node3D, rng: RandomNumberGenerator) -> void:
	# Layered low-poly dunes and wind-carved ridges; no external model required.
	for dune_index in range(18):
		var dune := SphereMesh.new()
		dune.radius = rng.randf_range(4.0, 10.0)
		dune.height = rng.randf_range(2.0, 5.0)
		var dune_node := MeshInstance3D.new()
		dune_node.mesh = dune
		var material := StandardMaterial3D.new()
		material.albedo_color = [Color(0.72, 0.52, 0.29), Color(0.82, 0.64, 0.38), Color(0.62, 0.43, 0.24)][dune_index % 3]
		material.roughness = 1.0
		dune_node.material_override = material
		dune_node.position = Vector3(rng.randf_range(-42.0, 42.0), -0.55, rng.randf_range(-42.0, 42.0))
		dune_node.scale = Vector3(rng.randf_range(1.2, 2.4), 0.32, rng.randf_range(0.75, 1.4))
		stage.add_child(dune_node)
	for rock_index in range(22):
		var rock := SphereMesh.new()
		rock.radius = rng.randf_range(0.18, 0.62)
		rock.height = rock.radius * 1.2
		var rock_node := MeshInstance3D.new()
		rock_node.mesh = rock
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.42, 0.34, 0.25)
		material.roughness = 1.0
		rock_node.material_override = material
		rock_node.position = Vector3(rng.randf_range(-40.0, 40.0), 0.12, rng.randf_range(-40.0, 40.0))
		stage.add_child(rock_node)


static func build_wells(stage: Node3D, rng: RandomNumberGenerator, count: int = 3) -> Array[Vector3]:
	var positions: Array[Vector3] = []
	for index in range(maxi(1, count)):
		var angle := TAU * float(index) / float(maxi(1, count)) + rng.randf_range(-0.35, 0.35)
		var radius := rng.randf_range(13.0, 29.0)
		var point := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		positions.append(point)
		var rim := TorusMesh.new()
		rim.inner_radius = 0.72
		rim.outer_radius = 1.05
		var rim_node := MeshInstance3D.new()
		rim_node.mesh = rim
		rim_node.position = point + Vector3(0.0, 0.28, 0.0)
		rim_node.material_override = _material(Color(0.42, 0.29, 0.16))
		stage.add_child(rim_node)
		var shaft := CylinderMesh.new()
		shaft.top_radius = 0.72
		shaft.bottom_radius = 0.48
		shaft.height = 2.4
		var shaft_node := MeshInstance3D.new()
		shaft_node.mesh = shaft
		shaft_node.position = point + Vector3(0.0, -1.15, 0.0)
		shaft_node.material_override = _material(Color(0.24, 0.2, 0.15))
		stage.add_child(shaft_node)
		var water := CylinderMesh.new()
		water.top_radius = 0.48
		water.bottom_radius = 0.48
		water.height = 0.035
		var water_node := MeshInstance3D.new()
		water_node.mesh = water
		water_node.position = point + Vector3(0.0, -2.25, 0.0)
		water_node.material_override = _material(Color(0.08, 0.32, 0.42))
		stage.add_child(water_node)
		# A few wells are protected; the rest deliberately remain visibly open.
		if index % 3 == 0:
			for side in range(4):
				var post := CylinderMesh.new()
				post.top_radius = 0.07
				post.bottom_radius = 0.09
				post.height = 1.15
				var post_node := MeshInstance3D.new()
				post_node.mesh = post
				var a := float(side) * PI * 0.5
				post_node.position = point + Vector3(cos(a) * 0.94, 0.8, sin(a) * 0.94)
				post_node.material_override = _material(Color(0.28, 0.18, 0.1))
				stage.add_child(post_node)
	return positions

 
static func is_over_unprotected_well(player_position: Vector3, well_positions: Array[Vector3]) -> bool:
	for index in range(well_positions.size()):
		# Every third well is protected by a visible rail; the others are open.
		if index % 3 == 0:
			continue
		var well := well_positions[index]
		if Vector2(player_position.x - well.x, player_position.z - well.z).length() <= 0.62:
			return true
	return false


static func wind_direction(time_value: float, region_seed: int) -> Vector3:
	var base_angle := float(posmod(region_seed, 628)) / 100.0
	var angle := base_angle + sin(time_value * 0.11) * 0.22 + sin(time_value * 0.037) * 0.12
	return Vector3(cos(angle), 0.0, sin(angle)).normalized()


static func nagini_rescue_eligible(health: int, urgent_hospital_or_delivery: bool, incapacitated: bool, cooldown_ready: bool) -> bool:
	return health <= 12 and urgent_hospital_or_delivery and incapacitated and cooldown_ready

 
static func spawn_nagini(stage: Node3D, origin: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "EmergencyNagini"
	root.position = origin
	stage.add_child(root)
	var skin := _material(Color(0.12, 0.42, 0.28))
	skin.metallic = 0.12
	for segment_index in range(9):
		var segment := SphereMesh.new()
		segment.radius = 0.34 - float(segment_index) * 0.018
		segment.height = segment.radius * 1.35
		var piece := MeshInstance3D.new()
		piece.mesh = segment
		piece.material_override = skin
		piece.position = Vector3(0.0, 0.48 + sin(float(segment_index) * 0.55) * 0.13, float(segment_index) * 0.42)
		root.add_child(piece)
	var hood := SphereMesh.new()
	hood.radius = 0.42
	hood.height = 0.68
	var head := MeshInstance3D.new()
	head.mesh = hood
	head.scale = Vector3(1.0, 1.0, 0.55)
	head.material_override = _material(Color(0.18, 0.5, 0.32))
	head.position = Vector3(0.0, 0.76, -0.32)
	root.add_child(head)
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.055
	eye_mesh.height = 0.08
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		eye.mesh = eye_mesh
		eye.material_override = _material(Color(0.95, 0.72, 0.18))
		eye.position = Vector3(side * 0.23, 0.86, -0.56)
		root.add_child(eye)
	return root


static func _material(colour: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.94
	return material
