class_name SnowWorldEnvironment
extends RefCounted
## Shared low-cost snow dressing for real-world cold-region settings.
## Uses one MultiMesh for ground snow and one lightweight particle emitter.

static func is_snow_region(setting_name: String, scene_info: Dictionary) -> bool:
	var explicit := setting_name.to_lower()
	if explicit in ["snow", "snow_city", "snow_forest", "alpine", "glacier", "tundra", "winter"]:
		return true
	var place := " ".join(PackedStringArray([
		String(scene_info.get("city", "")),
		String(scene_info.get("region_name", "")),
		String(scene_info.get("forest_name", "")),
		String(scene_info.get("destination", "")),
		String(scene_info.get("country", ""))
	])).to_lower()
	var real_snow_places := [
		"gulmarg", "sonamarg", "pahalgam", "leh", "manali", "rohtang", "auli", "sissu",
		"tromso", "tromsø", "sapporo", "zermatt", "innsbruck", "banff", "lake louise",
		"anchorage", "fairbanks", "queenstown", "niseko", "chamonix", "reykjavik",
		"yukon", "lapland", "dolomites", "alps", "rocky mountains", "himalaya"
	]
	for place_name in real_snow_places:
		if place.contains(place_name):
			return true
	return false


static func build(parent: Node3D, rng: RandomNumberGenerator, place_name: String = "Alpine region") -> void:
	if not is_instance_valid(parent):
		return
	var snow_mesh := SphereMesh.new()
	snow_mesh.radius = 0.42
	snow_mesh.height = 0.12
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.86, 0.92, 0.98)
	material.roughness = 0.96
	material.metallic = 0.0
	snow_mesh.material = material
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = snow_mesh
	batch.instance_count = 150
	for index in batch.instance_count:
		var x := rng.randf_range(-43.0, 43.0)
		var z := rng.randf_range(-43.0, 43.0)
		var scale_value := rng.randf_range(0.65, 2.1)
		var transform := Transform3D(Basis.from_scale(Vector3(scale_value, 0.32, scale_value)), Vector3(x, 0.035, z))
		batch.set_instance_transform(index, transform)
	var snow_cover := MultiMeshInstance3D.new()
	snow_cover.name = "Procedural_Snow_Cover"
	snow_cover.multimesh = batch
	parent.add_child(snow_cover)
	_add_snow_drift(parent, rng)
	var sign := Label3D.new()
	sign.name = "Snow_Region_Landmark"
	sign.text = place_name + " — Alpine Snow Region"
	sign.font_size = 28
	sign.pixel_size = 0.012
	sign.position = Vector3(0.0, 2.2, -13.0)
	sign.modulate = Color(0.9, 0.96, 1.0)
	parent.add_child(sign)


static func _add_snow_drift(parent: Node3D, rng: RandomNumberGenerator) -> void:
	var particles := GPUParticles3D.new()
	particles.name = "Light_Snowfall"
	particles.amount = 72
	particles.lifetime = 5.5
	particles.emitting = true
	particles.visibility_aabb = AABB(Vector3(-24.0, -1.0, -24.0), Vector3(48.0, 22.0, 48.0))
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0.15, -1.0, 0.08)
	process.spread = 18.0
	process.initial_velocity_min = 0.25
	process.initial_velocity_max = 0.75
	process.gravity = Vector3(0.0, -0.08, 0.0)
	process.scale_min = 0.025
	process.scale_max = 0.055
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(18.0, 7.0, 18.0)
	particles.process_material = process
	var draw := SphereMesh.new()
	draw.radius = 0.045
	draw.height = 0.09
	var draw_material := StandardMaterial3D.new()
	draw_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	draw_material.albedo_color = Color(0.96, 0.98, 1.0)
	draw.material = draw_material
	particles.draw_pass_1 = draw
	particles.position = Vector3(0.0, 7.0, 0.0)
	parent.add_child(particles)
