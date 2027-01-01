class_name ProceduralThornLibrary
extends RefCounted
## Sparse, reusable thorn templates placed only in biomes where thorn scrub fits.

const TEMPLATES := {
	"jungle": {"name":"Jungle_Briar", "count":11, "body":Color(0.07,0.2,0.09), "tip":Color(0.42,0.34,0.22), "scale":1.0},
	"bamboo_grove": {"name":"Bamboo_Edge_Briar", "count":5, "body":Color(0.09,0.24,0.12), "tip":Color(0.46,0.38,0.25), "scale":0.78},
	"river": {"name":"Riverbank_Hawthorn", "count":6, "body":Color(0.12,0.23,0.11), "tip":Color(0.43,0.35,0.24), "scale":0.82},
	"deep_river": {"name":"Deep_Bank_Briar", "count":5, "body":Color(0.06,0.15,0.1), "tip":Color(0.35,0.31,0.25), "scale":0.9},
	"swamp": {"name":"Wetland_Briar", "count":5, "body":Color(0.08,0.18,0.1), "tip":Color(0.38,0.34,0.25), "scale":0.76},
	"waterfall": {"name":"Cliffside_Briar", "count":5, "body":Color(0.1,0.23,0.12), "tip":Color(0.43,0.37,0.28), "scale":0.82},
	"lakeside": {"name":"Shoreline_Briar", "count":4, "body":Color(0.12,0.25,0.13), "tip":Color(0.45,0.38,0.27), "scale":0.7},
	"autumn_forest": {"name":"Autumn_Hawthorn", "count":8, "body":Color(0.2,0.19,0.09), "tip":Color(0.48,0.36,0.22), "scale":0.92},
}

static func build(parent: Node3D, rng: RandomNumberGenerator, biome: String, river_present: bool, pond_check: Callable = Callable()) -> void:
	if parent == null or not TEMPLATES.has(biome):
		return
	var template: Dictionary = TEMPLATES[biome]
	var body_mesh := SphereMesh.new()
	body_mesh.radius = 0.42
	body_mesh.height = 0.78
	body_mesh.radial_segments = 7
	body_mesh.rings = 4
	body_mesh.material = _material(template["body"])
	var thorn_mesh := ConeMesh.new()
	thorn_mesh.bottom_radius = 0.065
	thorn_mesh.height = 0.4
	thorn_mesh.radial_segments = 5
	thorn_mesh.material = _material(template["tip"])
	var bodies: Array[Transform3D] = []
	var tips: Array[Transform3D] = []
	for index in range(int(template["count"])):
		var position := Vector3(rng.randf_range(-26.0, 26.0), 0.0, rng.randf_range(-25.0, 27.0))
		if river_present and absf(position.x) < 6.0:
			continue
		if pond_check.is_valid() and bool(pond_check.call(position, biome)):
			continue
		if Vector2(position.x + 10.5, position.z - 5.5).length() < 5.0:
			continue
		if Vector2(position.x - 5.0, position.z + 2.0).length() < 4.2:
			continue
		var scale := rng.randf_range(0.78, 1.18) * float(template["scale"])
		bodies.append(Transform3D(Basis.from_scale(Vector3(scale * 1.25, scale, scale * 1.1)), position + Vector3(0.0, 0.36 * scale, 0.0)))
		var tip_count := 5 if biome == "jungle" or biome == "autumn_forest" else 4
		for tip_index in range(tip_count):
			var angle := TAU * float(tip_index) / float(tip_count) + rng.randf_range(-0.22, 0.22)
			var direction := Vector3(cos(angle), rng.randf_range(0.15, 0.68), sin(angle)).normalized()
			var axis := Vector3.UP.cross(direction).normalized()
			if axis.length_squared() < 0.001:
				axis = Vector3.RIGHT
			var basis := Basis(axis, Vector3.UP.angle_to(direction)).scaled(Vector3.ONE * scale)
			tips.append(Transform3D(basis, position + Vector3(cos(angle) * 0.28, 0.48 * scale, sin(angle) * 0.28)))
	_add(parent, String(template["name"]), body_mesh, bodies)
	_add(parent, String(template["name"]) + "_Thorns", thorn_mesh, tips)

static func _add(parent: Node3D, node_name: String, mesh: Mesh, transforms: Array[Transform3D]) -> void:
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
	material.roughness = 0.96
	return material
