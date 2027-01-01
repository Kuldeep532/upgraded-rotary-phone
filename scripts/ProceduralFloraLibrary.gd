class_name ProceduralFloraLibrary
extends RefCounted
## Reusable biome-aware flowers. Geometry is batched by species to keep mobile
## draw calls low; deterministic placement comes from the caller's seeded RNG.

const BIOME_FLOWERS := {
	"jungle": ["orchid", "hibiscus", "wildflower"],
	"bamboo_grove": ["camellia", "bluebell", "wildflower"],
	"meadow": ["sunflower", "daisy", "poppy"],
	"river": ["iris", "lotus", "reed_bloom"],
	"deep_river": ["iris", "reed_bloom"],
	"swamp": ["marsh_marigold", "iris", "reed_bloom"],
	"waterfall": ["orchid", "fern_bloom", "iris"],
	"lakeside": ["lotus", "water_lily", "iris"],
	"crystal_lake": ["water_lily", "bluebell"],
	"dawn": ["sunflower", "daisy", "wildflower"],
	"forest_night": ["moonflower", "night_orchid"],
	"autumn_forest": ["chrysanthemum", "aster", "wildflower"],
	"mountain": ["edelweiss", "alpine_aster"],
	"snow": ["edelweiss"],
	"island": ["hibiscus", "plumeria"],
	"sunset_ridge": ["poppy", "marigold"],
	"hut": ["rose", "marigold"],
	"storm": ["wildflower"],
	"city": ["rose", "marigold"],
	"desert": ["desert_marigold", "cactus_bloom"],
	"ancient_ruins": ["jasmine", "marigold", "wildflower"],
	"crystal_canyon": ["crystal_bloom", "alpine_aster"],
	"canopy_highlands": ["orchid", "bromeliad", "fern_bloom"],
	"hidden_caves": ["cave_violet", "moonflower"],
}

const FLOWER_COLOURS := {
	"sunflower": Color(1.0, 0.72, 0.08),
	"daisy": Color(0.98, 0.94, 0.82),
	"poppy": Color(0.86, 0.12, 0.1),
	"rose": Color(0.82, 0.08, 0.22),
	"orchid": Color(0.72, 0.38, 0.82),
	"hibiscus": Color(0.92, 0.16, 0.3),
	"wildflower": Color(0.78, 0.52, 0.9),
	"camellia": Color(0.92, 0.48, 0.62),
	"bluebell": Color(0.28, 0.48, 0.92),
	"iris": Color(0.42, 0.34, 0.82),
	"lotus": Color(0.96, 0.58, 0.72),
	"reed_bloom": Color(0.68, 0.42, 0.22),
	"marsh_marigold": Color(0.98, 0.72, 0.12),
	"fern_bloom": Color(0.58, 0.72, 0.34),
	"water_lily": Color(0.92, 0.72, 0.88),
	"moonflower": Color(0.78, 0.86, 0.96),
	"night_orchid": Color(0.56, 0.48, 0.82),
	"chrysanthemum": Color(0.92, 0.52, 0.18),
	"aster": Color(0.72, 0.42, 0.82),
	"edelweiss": Color(0.92, 0.94, 0.88),
	"alpine_aster": Color(0.58, 0.52, 0.88),
	"plumeria": Color(0.98, 0.88, 0.56),
	"marigold": Color(1.0, 0.48, 0.06),
	"desert_marigold": Color(0.98, 0.62, 0.12),
	"cactus_bloom": Color(0.96, 0.34, 0.58),
	"jasmine": Color(0.96, 0.94, 0.82),
	"crystal_bloom": Color(0.36, 0.82, 0.96),
	"bromeliad": Color(0.88, 0.24, 0.16),
	"cave_violet": Color(0.46, 0.34, 0.76),
}

static func build(parent: Node3D, rng: RandomNumberGenerator, biome: String, river_present: bool, pond_check: Callable = Callable()) -> void:
	if parent == null:
		return
	var species: Array = BIOME_FLOWERS.get(biome, ["wildflower"])
	var count := 48
	if biome in ["meadow", "jungle", "bamboo_grove", "autumn_forest"]:
		count = 76
	elif biome in ["snow", "deep_river", "storm", "hidden_caves"]:
		count = 22
	elif biome == "desert":
		count = 18
	var stems: Array[Transform3D] = []
	var blooms_by_species: Dictionary = {}
	var centers_by_species: Dictionary = {}
	var petal_mesh := SphereMesh.new()
	petal_mesh.radius = 0.16
	petal_mesh.height = 0.18
	petal_mesh.radial_segments = 7
	petal_mesh.rings = 4
	var stem_mesh := CylinderMesh.new()
	stem_mesh.top_radius = 0.018
	stem_mesh.bottom_radius = 0.028
	stem_mesh.height = 0.42
	stem_mesh.radial_segments = 5
	stem_mesh.material = _mat(Color(0.12, 0.34, 0.12))
	var centre_mesh := SphereMesh.new()
	centre_mesh.radius = 0.075
	centre_mesh.height = 0.09
	centre_mesh.radial_segments = 6
	for species_name in species:
		blooms_by_species[String(species_name)] = []
		centers_by_species[String(species_name)] = []
	for index in range(count):
		var position := Vector3(rng.randf_range(-26.0, 26.0), 0.0, rng.randf_range(-25.0, 27.0))
		if river_present and absf(position.x) < 5.4:
			continue
		if pond_check.is_valid() and bool(pond_check.call(position, biome)):
			continue
		if Vector2(position.x + 10.5, position.z - 5.5).length() < 4.6:
			continue
		var chosen := String(species[rng.randi_range(0, species.size() - 1)])
		var scale := rng.randf_range(0.72, 1.28)
		stems.append(Transform3D(Basis.from_scale(Vector3(1.0, scale, 1.0)), position + Vector3(0.0, 0.21 * scale, 0.0)))
		var bloom_list: Array = blooms_by_species[chosen]
		var petal_count := 12 if chosen == "sunflower" else (7 if chosen == "rose" else 5)
		for petal_index in range(petal_count):
			var angle := TAU * float(petal_index) / float(petal_count)
			var petal_position := position + Vector3(cos(angle) * 0.105 * scale, 0.45 * scale, sin(angle) * 0.105 * scale)
			var petal_basis := Basis(Vector3.UP, -angle).scaled(Vector3(0.78 * scale, 0.55 * scale, 1.25 * scale))
			bloom_list.append(Transform3D(petal_basis, petal_position))
		blooms_by_species[chosen] = bloom_list
		var centre_list: Array = centers_by_species[chosen]
		centre_list.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), position + Vector3(0.0, 0.47 * scale, 0.0)))
		centers_by_species[chosen] = centre_list
	_add(parent, "Biome_Flower_Stems", stem_mesh, stems)
	for species_name in blooms_by_species:
		var colour: Color = FLOWER_COLOURS.get(species_name, Color(0.8, 0.5, 0.8))
		var bloom_material := _mat(colour)
		var bloom_mesh := petal_mesh.duplicate() as SphereMesh
		bloom_mesh.material = bloom_material
		_add(parent, "Flower_" + String(species_name), bloom_mesh, blooms_by_species[species_name])
		if not centers_by_species[species_name].is_empty():
			var centre := centre_mesh.duplicate() as SphereMesh
			centre.material = _mat(Color(0.24, 0.13, 0.05) if species_name == "sunflower" else Color(0.92, 0.68, 0.18))
			_add(parent, "Flower_Centres_" + String(species_name), centre, centers_by_species[species_name])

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

static func _mat(colour: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.9
	return material
