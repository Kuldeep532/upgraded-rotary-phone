class_name ProceduralWorldObjectGenerator
extends RefCounted
## Builds lightweight, deterministic environment details in a few GPU batches.
## Thousands of logical placements can be generated across regions; only each
## region's compact batches are rendered, never one Node3D per repeated object.

const FOREST_SETTINGS := {
	"jungle": {"trees": 76, "bushes": 48, "rocks": 30, "logs": 12, "mushrooms": 18},
	"bamboo_grove": {"trees": 58, "bushes": 54, "rocks": 24, "logs": 10, "mushrooms": 16},
	"autumn_forest": {"trees": 70, "bushes": 42, "rocks": 26, "logs": 12, "mushrooms": 20},
	"forest_night": {"trees": 72, "bushes": 38, "rocks": 30, "logs": 10, "mushrooms": 16},
	"lakeside": {"trees": 48, "bushes": 36, "rocks": 26, "logs": 8, "mushrooms": 12},
	"river": {"trees": 54, "bushes": 34, "rocks": 30, "logs": 9, "mushrooms": 10},
	"deep_river": {"trees": 38, "bushes": 22, "rocks": 42, "logs": 6, "mushrooms": 6},
	"mountain": {"trees": 34, "bushes": 24, "rocks": 48, "logs": 5, "mushrooms": 6},
	"meadow": {"trees": 20, "bushes": 48, "rocks": 18, "logs": 4, "mushrooms": 16},
	"bamboo_grove": {"trees": 58, "bushes": 54, "rocks": 24, "logs": 10, "mushrooms": 16},
	"island": {"trees": 0, "bushes": 22, "rocks": 28, "logs": 6, "mushrooms": 8},
	"city": {"trees": 0, "bushes": 0, "rocks": 0, "logs": 0, "mushrooms": 0},
	"waterfall": {"trees": 58, "bushes": 42, "rocks": 34, "logs": 10, "mushrooms": 16},
	"hut": {"trees": 54, "bushes": 36, "rocks": 28, "logs": 12, "mushrooms": 14},
	"sunset_ridge": {"trees": 22, "bushes": 24, "rocks": 38, "logs": 5, "mushrooms": 4},
	"crystal_lake": {"trees": 42, "bushes": 34, "rocks": 28, "logs": 8, "mushrooms": 12},
	"ancient_ruins": {"trees": 26, "bushes": 28, "rocks": 42, "logs": 8, "mushrooms": 10},
	"crystal_canyon": {"trees": 10, "bushes": 18, "rocks": 54, "logs": 2, "mushrooms": 3},
	"canopy_highlands": {"trees": 68, "bushes": 42, "rocks": 22, "logs": 12, "mushrooms": 16},
	"hidden_caves": {"trees": 8, "bushes": 10, "rocks": 48, "logs": 2, "mushrooms": 8}
}

static func build_region(parent: Node3D, region: Dictionary, center: Vector3, rng: RandomNumberGenerator) -> Dictionary:
	var biome := String(region.get("setting", "jungle"))
	var profile: Dictionary = FOREST_SETTINGS.get(biome, FOREST_SETTINGS["jungle"])
	var radius := 116.0
	var trunk_transforms: Array[Transform3D] = []
	var crown_transforms: Array[Transform3D] = []
	var rock_transforms: Array[Transform3D] = []
	var bush_transforms: Array[Transform3D] = []
	var log_transforms: Array[Transform3D] = []
	var mushroom_transforms: Array[Transform3D] = []

	var tree_count := int(profile.get("trees", 20))
	if biome == "island":
		tree_count = 0
	elif biome == "city":
		tree_count = 0
	for index in range(tree_count):
		var height := rng.randf_range(2.8, 5.2)
		var crown_size := rng.randf_range(1.25, 2.15)
		var pos := center + Vector3(rng.randf_range(-radius, radius), 0.0, rng.randf_range(-radius, radius))
		trunk_transforms.append(_transform(pos + Vector3(0.0, height * 0.5, 0.0), Vector3(rng.randf_range(0.75, 1.15), height, rng.randf_range(0.75, 1.15)), rng.randf_range(-0.12, 0.12)))
		crown_transforms.append(_transform(pos + Vector3(0.0, height * 0.86, 0.0), Vector3(crown_size, crown_size * 0.82, crown_size), rng.randf_range(-0.3, 0.3)))

	var rock_count := int(profile.get("rocks", 14))
	for index in range(rock_count):
		var scale_value := rng.randf_range(0.45, 1.25)
		var pos := center + Vector3(rng.randf_range(-radius, radius), scale_value * 0.25, rng.randf_range(-radius, radius))
		rock_transforms.append(_transform(pos, Vector3(scale_value, scale_value * rng.randf_range(0.55, 0.9), scale_value), rng.randf_range(-0.4, 0.4)))

	var bush_count := int(profile.get("bushes", 12))
	for index in range(bush_count):
		var size_value := rng.randf_range(0.65, 1.25)
		var pos := center + Vector3(rng.randf_range(-radius, radius), size_value * 0.42, rng.randf_range(-radius, radius))
		bush_transforms.append(_transform(pos, Vector3(size_value, size_value * 0.72, size_value), rng.randf_range(-0.5, 0.5)))

	for index in range(int(profile.get("logs", 3))):
		var length := rng.randf_range(2.0, 4.8)
		var pos := center + Vector3(rng.randf_range(-radius, radius), 0.22, rng.randf_range(-radius, radius))
		log_transforms.append(_transform(pos, Vector3(length, 0.28, 0.32), rng.randf_range(-PI, PI)))

	for index in range(int(profile.get("mushrooms", 6))):
		var size_value := rng.randf_range(0.22, 0.42)
		var pos := center + Vector3(rng.randf_range(-radius, radius), size_value * 0.65, rng.randf_range(-radius, radius))
		mushroom_transforms.append(_transform(pos, Vector3(size_value, size_value, size_value), 0.0))

	var leaf_colour := Color(0.1, 0.34, 0.16)
	if biome == "autumn_forest":
		leaf_colour = Color(0.58, 0.29, 0.1)
	elif biome == "forest_night":
		leaf_colour = Color(0.045, 0.2, 0.09)
	elif biome == "bamboo_grove":
		leaf_colour = Color(0.16, 0.4, 0.18)

	_add_batch(parent, _cylinder(0.22, 0.32, 1.0), Color(0.28, 0.17, 0.09), trunk_transforms)
	_add_batch(parent, _sphere(1.0), leaf_colour, crown_transforms)
	_add_batch(parent, _sphere(1.0), Color(0.18, 0.32, 0.13), bush_transforms)
	_add_batch(parent, _sphere(1.0), Color(0.35, 0.37, 0.34), rock_transforms)
	_add_batch(parent, _box(Vector3.ONE), Color(0.31, 0.2, 0.12), log_transforms)
	_add_batch(parent, _sphere(1.0), Color(0.72, 0.38, 0.58), mushroom_transforms)

	return {
		"biome": biome,
		"tree_count": tree_count,
		"rock_count": rock_count,
		"bush_count": bush_count,
		"log_count": log_transforms.size(),
		"mushroom_count": mushroom_transforms.size(),
		"render_batches": 6
	}

static func _transform(position: Vector3, scale_value: Vector3, yaw: float) -> Transform3D:
	var basis := Basis(Vector3.UP, yaw).scaled(scale_value)
	return Transform3D(basis, position)

static func _add_batch(parent: Node3D, mesh: Mesh, colour: Color, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	multi.visible_instance_count = transforms.size()
	for index in range(transforms.size()):
		multi.set_instance_transform(index, transforms[index])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = multi
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.9
	instance.material_override = material
	parent.add_child(instance)

static func _cylinder(top_radius: float, bottom_radius: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 7
	mesh.rings = 1
	return mesh

static func _sphere(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 1.55
	mesh.radial_segments = 7
	mesh.rings = 4
	return mesh

static func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh
