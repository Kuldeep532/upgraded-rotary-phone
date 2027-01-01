class_name ProceduralSurfaceHazards
extends RefCounted
## Shared, deterministic slippery-ground profiles for rivers, wetlands and rock.
## Visual patches and gameplay sampling use the same generated zone records.

static func build(parent: Node3D, rng: RandomNumberGenerator, setting_name: String, half_width: float = 4.5, half_length: float = 20.0, center_z: float = 0.0) -> Array[Dictionary]:
	var zones: Array[Dictionary] = []
	var bank_surface := setting_name in ["river", "deep_river", "swamp", "waterfall", "lakeside", "dawn", "crystal_lake", "snow"]
	var rock_surface := setting_name in ["mountain", "sunset_ridge", "waterfall", "snow"]
	if not bank_surface and not rock_surface:
		return zones
	var zone_count := 5 if setting_name == "swamp" else (4 if setting_name == "snow" else (3 if bank_surface else 4))
	for side in [-1.0, 1.0]:
		for index in range(zone_count):
			var centre := Vector3.ZERO
			var radius_x := 1.0
			var radius_z := 1.4
			var slide_direction := Vector3.ZERO
			var kind := "slick_rock"
			var strength := 1.0
			if bank_surface:
				var bank_offset := rng.randf_range(0.35, 1.35) if setting_name == "swamp" else rng.randf_range(0.45, 1.7)
				centre = Vector3(side * (half_width + bank_offset), 0.045, center_z + rng.randf_range(-half_length * 0.78, half_length * 0.78))
				radius_x = rng.randf_range(0.85, 1.35) if setting_name == "swamp" else rng.randf_range(0.65, 1.05)
				radius_z = rng.randf_range(1.0, 2.0)
				slide_direction = Vector3(-side, 0.0, rng.randf_range(-0.16, 0.16)).normalized()
				kind = "deep_mud" if setting_name == "swamp" else ("black_ice" if setting_name == "snow" else "wet_stone")
				strength = 1.35 if setting_name == "swamp" else (1.25 if setting_name == "snow" else 1.0)
			else:
				centre = Vector3(side * rng.randf_range(4.0, 11.0), 0.045, rng.randf_range(-15.0, 15.0))
				radius_x = rng.randf_range(0.8, 1.5)
				radius_z = rng.randf_range(1.0, 2.2)
				slide_direction = Vector3(rng.randf_range(-0.3, 0.3), 0.0, 1.0).normalized()
				strength = 1.15
			var zone := {"center":centre,"radius_x":radius_x,"radius_z":radius_z,"direction":slide_direction,"kind":kind,"strength":strength}
			zones.append(zone)
			if parent != null:
				var patch_mesh := SphereMesh.new()
				patch_mesh.radius = 0.5
				patch_mesh.height = 0.12
				patch_mesh.radial_segments = 10
				patch_mesh.rings = 4
				var patch := MeshInstance3D.new()
				patch.name = "WetMudSlipPatch" if kind == "deep_mud" else ("BlackIceSlipPatch" if kind == "black_ice" else "WetRockSlipPatch")
				patch.mesh = patch_mesh
				patch.position = centre
				patch.scale = Vector3(radius_x * 2.0, 0.18, radius_z * 2.0)
				var material := StandardMaterial3D.new()
				material.albedo_color = Color(0.12, 0.17, 0.12, 0.82) if kind == "deep_mud" else (Color(0.68, 0.82, 0.94, 0.86) if kind == "black_ice" else Color(0.22, 0.27, 0.28, 0.72))
				material.roughness = 0.16
				material.metallic = 0.08
				material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				patch.material_override = material
				patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				parent.add_child(patch)
	return zones


static func sample(zones: Array[Dictionary], position: Vector3) -> Dictionary:
	for zone in zones:
		var centre: Vector3 = zone.get("center", Vector3.ZERO)
		var rx := maxf(0.1, float(zone.get("radius_x", 1.0)))
		var rz := maxf(0.1, float(zone.get("radius_z", 1.0)))
		var dx := (position.x - centre.x) / rx
		var dz := (position.z - centre.z) / rz
		if dx * dx + dz * dz <= 1.0:
			return zone
	return {}
