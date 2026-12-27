class_name ProceduralRanger
extends Node3D
## Fully procedural cinematic ranger. Every mesh and material is created in code.

const SURFACE_SHADER := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 base_color : source_color = vec4(0.2, 0.35, 0.22, 1.0);
uniform float roughness_value = 0.72;
uniform float detail_amount = 0.035;
void fragment() {
	vec3 n = normalize(NORMAL);
	float grain = sin(UV.x * 180.0 + sin(UV.y * 95.0)) * sin(UV.y * 150.0);
	float light_detail = 1.0 + grain * detail_amount;
	ALBEDO = base_color.rgb * light_detail;
	ROUGHNESS = roughness_value;
	METALLIC = 0.0;
}
"""

static var _surface_shader: Shader
var _parts: Array[MeshInstance3D] = []
var _base_positions: Dictionary = {}
var _face_parts: Dictionary = {}
var _limbs: Dictionary = {}
var _time := 0.0
var _expression := "calm"
var _character_type := "male"
var _is_female := false
var _is_ranger := true
var _is_child := false
var _is_elder := false
var _equipment_nodes: Array[Node3D] = []
var _skin := Color(0.62, 0.37, 0.24)
var _swing := 0.0
var _leg_parts: Dictionary = {}
var _blink_clock := 1.7
var _blink_amount := 0.0
var _talking := false
var _talk_clock := 0.0
var _talk_time_left := 0.0
var _expression_eye_scale := Vector3.ONE
var _expression_mouth_scale := Vector3(0.8, 0.65, 1.0)


func build(character_type: String) -> void:
	var raw_type := character_type.to_lower()
	var normalized_type := GameManager.normalize_avatar_id(raw_type)
	_character_type = normalized_type if normalized_type != "" else raw_type
	_is_female = GameManager.is_female_avatar(raw_type)
	_is_ranger = _character_type in ["arjun", "kuldeep", "vedansh", "shreyansh", "custom", "aarohi", "kavya", "niharika", "kavyanshu"] or raw_type in ["male", "female", "female_ranger"]
	_is_child = raw_type.contains("child") or raw_type in ["tara", "veer", "girl", "boy", "school_girl", "school_boy"]
	_is_elder = raw_type.contains("elder") or raw_type in ["sita", "rao", "dev_elder"]
	_skin = Color(0.68, 0.43, 0.3) if _is_female else Color(0.58, 0.34, 0.23)
	match _character_type:
		"kuldeep": _skin = Color(0.52, 0.34, 0.25)
		"vedansh": _skin = Color(0.66, 0.42, 0.29)
		"shreyansh": _skin = Color(0.48, 0.29, 0.21)
		"kavyanshu": _skin = Color(0.6, 0.37, 0.25)
		"kavya", "niharika", "female_ranger": _skin = Color(0.64, 0.39, 0.27)
		"sita", "elder_woman": _skin = Color(0.56, 0.36, 0.26)
	_build_body()
	_build_face()
	_build_gear()
	_build_avatar_style()
	if _is_child:
		scale = Vector3(0.78, 0.78, 0.78)
	elif _is_elder:
		scale = Vector3(0.94, 0.94, 0.94)
	set_expression("calm")


func _material(col: Color, roughness: float = 0.72, detail: float = 0.025) -> ShaderMaterial:
	if _surface_shader == null:
		_surface_shader = Shader.new()
		_surface_shader.code = SURFACE_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = _surface_shader
	mat.set_shader_parameter("base_color", col)
	mat.set_shader_parameter("roughness_value", roughness)
	mat.set_shader_parameter("detail_amount", detail)
	return mat


func _add(mesh: Mesh, col: Color, pos: Vector3, scale_value: Vector3 = Vector3.ONE, parent: Node3D = null) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _material(col)
	node.position = pos
	node.scale = scale_value
	(parent if parent != null else self).add_child(node)
	_parts.append(node)
	_base_positions[node.get_instance_id()] = pos
	return node


func _sphere(radius: float, height: float, col: Color, pos: Vector3, scale_value: Vector3 = Vector3.ONE, parent: Node3D = null) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 32
	mesh.rings = 20
	mesh.radius = radius
	mesh.height = height
	return _add(mesh, col, pos, scale_value, parent)


func _capsule(radius: float, height: float, col: Color, pos: Vector3, parent: Node3D = null) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return _add(mesh, col, pos, Vector3.ONE, parent)


func _box(size: Vector3, col: Color, pos: Vector3, parent: Node3D = null) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add(mesh, col, pos, Vector3.ONE, parent)


func _build_body() -> void:
	var dark_green := Color(0.055, 0.19, 0.13)
	var jacket := Color(0.11, 0.29, 0.2) if _is_female else Color(0.12, 0.25, 0.19)
	var sand := Color(0.72, 0.58, 0.34)
	if not _is_ranger:
		jacket = Color(0.48, 0.22, 0.12) if _is_female else Color(0.24, 0.31, 0.46)
		sand = Color(0.32, 0.27, 0.2) if _is_elder else Color(0.46, 0.36, 0.22)
	# Give recurring people recognisable clothing palettes instead of making
	# every visitor look like a recoloured copy of the same model.
	match _character_type:
		"kavya", "female_ranger":
			jacket = Color(0.075, 0.27, 0.19)
			sand = Color(0.68, 0.57, 0.37)
		"niharika":
			jacket = Color(0.22, 0.30, 0.43)
			sand = Color(0.54, 0.42, 0.31)
		"kavyanshu":
			# Kavyanshu's distinct field jacket, radio harness and rescue-team insignia.
			_box(Vector3(0.56, 0.12, 0.38), Color(0.22, 0.38, 0.26), Vector3(0, 1.42, 0.02))
			_box(Vector3(0.16, 0.3, 0.07), Color(0.32, 0.52, 0.34), Vector3(0.28, 1.17, 0.1))
			_box(Vector3(0.075, 0.42, 0.045), Color(0.72, 0.76, 0.68), Vector3(-0.19, 1.13, 0.205))
			_box(Vector3(0.2, 0.24, 0.13), Color(0.12, 0.2, 0.16), Vector3(-0.24, 0.91, 0.18))
			_sphere(0.06, 0.08, Color(0.92, 0.72, 0.3), Vector3(0.22, 1.38, 0.18))
			_box(Vector3(0.12, 0.12, 0.07), Color(0.14, 0.68, 0.76), Vector3(-0.24, 0.9, 0.28))
		"tara", "school_girl":
			jacket = Color(0.42, 0.19, 0.42)
			sand = Color(0.72, 0.48, 0.28)
		"sanya", "visitor_woman":
			jacket = Color(0.55, 0.24, 0.16)
			sand = Color(0.46, 0.34, 0.23)
		"elder_woman", "sita":
			jacket = Color(0.35, 0.31, 0.48)
			sand = Color(0.36, 0.31, 0.25)
		"school_boy", "veer":
			jacket = Color(0.16, 0.34, 0.5)
			sand = Color(0.52, 0.39, 0.24)
		"elder_man", "rao", "dev_elder":
			jacket = Color(0.42, 0.34, 0.22)
			sand = Color(0.31, 0.28, 0.24)
		"female_volunteer":
			jacket = Color(0.16, 0.38, 0.34)
		"male_volunteer":
			jacket = Color(0.38, 0.29, 0.16)
		"arjun":
			jacket = Color(0.12, 0.25, 0.19)
			sand = Color(0.72, 0.58, 0.34)
		"custom":
			jacket = Color(0.24, 0.28, 0.34)
			sand = Color(0.52, 0.43, 0.32)
		"kuldeep":
			jacket = Color(0.12, 0.2, 0.38)
			sand = Color(0.38, 0.34, 0.3)
		"vedansh":
			jacket = Color(0.035, 0.34, 0.36)
			sand = Color(0.54, 0.43, 0.3)
		"shreyansh":
			jacket = Color(0.42, 0.25, 0.12)
			sand = Color(0.29, 0.31, 0.34)
		"aarohi":
			jacket = Color(0.075, 0.27, 0.19)
			sand = Color(0.68, 0.57, 0.37)
		"nira":
			jacket = Color(0.34, 0.2, 0.48)
			sand = Color(0.52, 0.4, 0.66)
		"anaya":
			jacket = Color(0.27, 0.32, 0.52)
			sand = Color(0.56, 0.58, 0.72)
	_capsule(0.29, 0.86, jacket, Vector3(0, 1.03, 0))
	if _is_ranger:
		_sphere(0.31, 0.34, dark_green, Vector3(0, 1.32, 0))
	else:
		_sphere(0.3, 0.3, jacket.lightened(0.08), Vector3(0, 1.31, 0))
	_capsule(0.105, 0.23, _skin, Vector3(0, 1.53, 0))
	# Waist, utility belt and fitted ranger trousers.
	_box(Vector3(0.48, 0.12, 0.3), Color(0.16, 0.16, 0.12), Vector3(0, 0.66, 0))
	if _is_elder:
		_box(Vector3(0.12, 0.32, 0.1), Color(0.35, 0.23, 0.14), Vector3(0, 0.39, 0.18))
	var left_leg := _capsule(0.14, 0.76, sand, Vector3(-0.14, 0.29, 0))
	var right_leg := _capsule(0.14, 0.76, sand, Vector3(0.14, 0.29, 0))
	_leg_parts[-1] = left_leg
	_leg_parts[1] = right_leg
	_box(Vector3(0.13, 0.1, 0.06), Color(0.78, 0.62, 0.24), Vector3(0, 0.67, 0.17))
	# Boots with raised soles.
	_box(Vector3(0.25, 0.18, 0.39), Color(0.12, 0.09, 0.065), Vector3(-0.14, 0.09, -0.045))
	_box(Vector3(0.25, 0.18, 0.39), Color(0.12, 0.09, 0.065), Vector3(0.14, 0.09, -0.045))
	# Shoulder pieces, sleeves, forearms and gloves.
	for side in [-1.0, 1.0]:
		var shoulder := _sphere(0.17, 0.28, jacket, Vector3(side * 0.31, 1.31, 0))
		var upper := _capsule(0.105, 0.48, jacket, Vector3(side * 0.37, 1.04, 0))
		var forearm := _capsule(0.085, 0.4, _skin.darkened(0.08), Vector3(side * 0.39, 0.68, -0.015))
		var hand := _sphere(0.09, 0.16, _skin, Vector3(side * 0.39, 0.43, -0.015))
		_limbs["arm_" + str(int(side))] = [shoulder, upper, forearm, hand]
		_limbs["leg_" + str(int(side))] = _parts.filter(func(part): return absf(part.position.x - side * 0.14) < 0.01 and part.position.y < 0.4)
	# Front utility vest panels and seams.
	_box(Vector3(0.2, 0.5, 0.045), Color(0.17, 0.34, 0.22), Vector3(-0.12, 1.08, 0.17))
	_box(Vector3(0.2, 0.5, 0.045), Color(0.17, 0.34, 0.22), Vector3(0.12, 1.08, -0.17))
	_box(Vector3(0.12, 0.13, 0.035), Color(0.82, 0.68, 0.3), Vector3(0, 1.36, 0.19))
	_box(Vector3(0.13, 0.16, 0.08), Color(0.09, 0.12, 0.09), Vector3(0, 0.98, 0.2))
	# Backpack silhouette and shoulder straps.
	_box(Vector3(0.43, 0.56, 0.2), Color(0.34, 0.25, 0.13), Vector3(0, 1.12, -0.22))
	for side in [-1.0, 1.0]:
		_box(Vector3(0.055, 0.55, 0.045), Color(0.64, 0.48, 0.23), Vector3(side * 0.19, 1.14, 0.19))


func _build_face() -> void:
	# A shaped head, ears, jaw, cheek planes and nose create a readable silhouette.
	_sphere(0.235, 0.47, _skin, Vector3(0, 1.73, 0))
	for side in [-1.0, 1.0]:
		_sphere(0.055, 0.11, _skin, Vector3(side * 0.225, 1.73, -0.005))
		_sphere(0.055, 0.09, _skin.lightened(0.07), Vector3(side * 0.105, 1.67, 0.19))
		_face_parts["eye_white_" + str(int(side))] = _sphere(0.061, 0.083, Color(0.93, 0.88, 0.76), Vector3(side * 0.09, 1.79, 0.205))
		_face_parts["iris_" + str(int(side))] = _sphere(0.031, 0.045, Color(0.22, 0.13, 0.075), Vector3(side * 0.09, 1.79, 0.253))
		_face_parts["pupil_" + str(int(side))] = _sphere(0.014, 0.022, Color(0.025, 0.02, 0.018), Vector3(side * 0.09, 1.79, 0.276))
		_face_parts["brow_" + str(int(side))] = _capsule(0.025, 0.16, Color(0.13, 0.075, 0.045), Vector3(side * 0.09, 1.89, 0.205))
	# Nose bridge and nostrils.
	_sphere(0.045, 0.12, _skin.darkened(0.04), Vector3(0, 1.72, 0.225))
	_sphere(0.052, 0.055, _skin, Vector3(0, 1.68, 0.255))
	_face_parts["mouth"] = _capsule(0.018, 0.11, Color(0.28, 0.075, 0.065), Vector3(0, 1.61, 0.224))
	_face_parts["lower_lip"] = _capsule(0.012, 0.075, Color(0.55, 0.2, 0.16), Vector3(0, 1.585, 0.226))
	# Hair cap and side locks; hairstyle is deliberately distinct by character.
	_sphere(0.244, 0.23, Color(0.48, 0.46, 0.4) if _is_elder else Color(0.075, 0.045, 0.028), Vector3(0, 1.94, 0.005))
	if _is_female:
		var hair_color := Color(0.48, 0.46, 0.4) if _is_elder else Color(0.075, 0.045, 0.028)
		for side in [-1.0, 1.0]:
			_capsule(0.065, 0.48, hair_color, Vector3(side * 0.2, 1.73, 0.025))
		_sphere(0.12, 0.1, hair_color, Vector3(0, 2.0, -0.06))
		# Each playable heroine has a recognisable hairstyle and head ornament.
		var braid := _capsule(0.045, 0.48, hair_color, Vector3(0.0, 1.72, -0.19))
		braid.rotation.x = -0.18
		if _character_type == "nira":
			for side in [-1.0, 1.0]:
				_sphere(0.095, 0.12, hair_color, Vector3(side * 0.19, 1.94, -0.015))
				_sphere(0.035, 0.05, Color(0.82, 0.68, 0.96), Vector3(side * 0.19, 2.03, 0.02))
			_box(Vector3(0.24, 0.045, 0.04), Color(0.8, 0.68, 0.96), Vector3(0, 1.94, 0.19))
		elif _character_type == "anaya":
			for side in [-1.0, 1.0]:
				var long_lock := _capsule(0.075, 0.66, hair_color, Vector3(side * 0.21, 1.62, -0.015))
				long_lock.rotation.z = side * -0.08
			_box(Vector3(0.3, 0.04, 0.035), Color(0.72, 0.78, 0.96), Vector3(0, 1.94, 0.18))
		elif _character_type == "niharika":
			var side_braid := _capsule(0.052, 0.62, hair_color, Vector3(0.22, 1.55, -0.12))
			side_braid.rotation.z = -0.12
			_box(Vector3(0.34, 0.045, 0.04), Color(0.22, 0.48, 0.72), Vector3(0, 1.94, 0.18))
			_sphere(0.045, 0.06, Color(0.78, 0.86, 0.94), Vector3(0.22, 1.88, 0.08))
		elif _character_type == "kavya":
			var ponytail := _capsule(0.075, 0.72, hair_color, Vector3(0.0, 1.55, -0.22))
			ponytail.rotation.x = -0.22
			_box(Vector3(0.28, 0.045, 0.04), Color(0.16, 0.52, 0.36), Vector3(0, 1.94, 0.18))
		elif _character_type in ["aarohi", "tara", "school_girl"]:
			for side in [-1.0, 1.0]:
				var short_braid := _capsule(0.04, 0.42, hair_color, Vector3(side * 0.2, 1.55, -0.16))
				short_braid.rotation.z = side * -0.1
				_sphere(0.045, 0.06, Color(0.42, 0.68, 0.42), Vector3(side * 0.2, 1.38, -0.16))
		else:
			_box(Vector3(0.36, 0.035, 0.035), Color(0.72, 0.55, 0.22), Vector3(0, 1.91, 0.18))
		if _is_ranger:
			_sphere(0.045, 0.07, Color(0.86, 0.65, 0.22), Vector3(0.24, 1.7, 0.02))
	else:
		_sphere(0.19, 0.11, Color(0.075, 0.045, 0.028), Vector3(0, 1.91, 0.15))
		# Small facial details distinguish the three male heroes.
		if _character_type not in ["ayaan", "veer"]:
			_capsule(0.018, 0.13, Color(0.11, 0.065, 0.04), Vector3(-0.045, 1.635, 0.247))
			_capsule(0.018, 0.13, Color(0.11, 0.065, 0.04), Vector3(0.045, 1.635, 0.247))
		if _character_type == "rudra":
			_sphere(0.13, 0.18, Color(0.12, 0.075, 0.05), Vector3(0, 1.54, 0.19))
			_sphere(0.12, 0.16, Color(0.075, 0.045, 0.028), Vector3(0, 2.02, -0.08))
		elif _character_type == "ayaan":
			_box(Vector3(0.34, 0.055, 0.045), Color(0.82, 0.48, 0.18), Vector3(0, 1.88, 0.19))
		if _is_elder:
			for side in [-1.0, 1.0]:
				_capsule(0.008, 0.1, Color(0.38, 0.25, 0.19), Vector3(side * 0.15, 1.68, 0.235))
				var lens := TorusMesh.new()
				lens.inner_radius = 0.045
				lens.outer_radius = 0.052
				var glass := _add(lens, Color(0.22, 0.25, 0.24), Vector3(side * 0.09, 1.79, 0.27))
				glass.rotation.x = 1.57
		if _is_child:
			for side in [-1.0, 1.0]:
				_sphere(0.012, 0.018, Color(0.38, 0.19, 0.13), Vector3(side * 0.15, 1.68, 0.235))


func _build_gear() -> void:
	if not _is_ranger:
		return
	var badge := CylinderMesh.new()
	badge.top_radius = 0.07
	badge.bottom_radius = 0.07
	badge.height = 0.025
	var insignia := _add(badge, Color(0.88, 0.69, 0.24), Vector3(-0.2, 1.34, 0.18))
	insignia.rotation_degrees.x = 90.0
	_box(Vector3(0.09, 0.16, 0.07), Color(0.12, 0.14, 0.12), Vector3(0.22, 1.12, 0.19))
	if _is_female:
		_box(Vector3(0.18, 0.16, 0.035), Color(0.12, 0.22, 0.16), Vector3(-0.12, 0.91, 0.19))
		_sphere(0.035, 0.06, Color(0.86, 0.72, 0.36), Vector3(0.18, 1.4, 0.2))
	else:
		_box(Vector3(0.2, 0.2, 0.05), Color(0.12, 0.16, 0.12), Vector3(-0.18, 0.92, 0.19))


func _build_avatar_style() -> void:
	match _character_type:
		"kuldeep":
			# Distinct deep-blue field uniform with a practical trail pack and ranger insignia.
			_box(Vector3(0.54, 0.1, 0.34), Color(0.12, 0.26, 0.5), Vector3(0, 1.42, 0.02))
			_box(Vector3(0.1, 0.3, 0.07), Color(0.22, 0.42, 0.68), Vector3(0.28, 1.18, 0.1))
			_box(Vector3(0.18, 0.28, 0.12), Color(0.08, 0.16, 0.3), Vector3(-0.25, 0.92, -0.18))
			_box(Vector3(0.075, 0.42, 0.045), Color(0.72, 0.76, 0.84), Vector3(0.19, 1.13, 0.205))
			_sphere(0.045, 0.06, Color(0.94, 0.76, 0.34), Vector3(-0.2, 1.35, 0.22))
			_box(Vector3(0.24, 0.22, 0.16), Color(0.07, 0.13, 0.25), Vector3(-0.28, 0.9, 0.2))
			_box(Vector3(0.12, 0.16, 0.08), Color(0.2, 0.72, 0.82), Vector3(-0.28, 0.94, 0.29))
			_box(Vector3(0.06, 0.32, 0.05), Color(0.82, 0.86, 0.92), Vector3(0.3, 1.12, 0.12))
			_sphere(0.045, 0.06, Color(0.18, 0.82, 0.92), Vector3(0.3, 1.34, 0.18))
			if GameManager.has_niharika_guardian_access():
				var guardian_tag := Label3D.new()
				guardian_tag.name = "NiharikaGuardianInsignia"
				guardian_tag.text = "NIHARIKA'S GUARDIAN"
				guardian_tag.font_size = 34
				guardian_tag.pixel_size = 0.0013
				guardian_tag.modulate = Color(0.78, 0.9, 1.0)
				guardian_tag.outline_size = 6
				guardian_tag.position = Vector3(0.0, 1.13, 0.31)
				guardian_tag.no_depth_test = true
				add_child(guardian_tag)
		"arjun":
			_box(Vector3(0.5, 0.1, 0.34), Color(0.28, 0.42, 0.25), Vector3(0, 1.42, 0.02))
			_sphere(0.06, 0.07, Color(0.86, 0.68, 0.28), Vector3(-0.24, 1.36, 0.2))
		"vedansh":
			_box(Vector3(0.48, 0.09, 0.34), Color(0.08, 0.56, 0.58), Vector3(0, 1.42, 0.02))
			_box(Vector3(0.12, 0.24, 0.06), Color(0.14, 0.72, 0.72), Vector3(0.28, 1.18, 0.12))
		"shreyansh":
			_box(Vector3(0.55, 0.12, 0.36), Color(0.68, 0.38, 0.14), Vector3(0, 1.42, 0.02))
			_sphere(0.07, 0.08, Color(0.92, 0.72, 0.3), Vector3(0.25, 1.4, 0.12))
		"kavya":
			_box(Vector3(0.52, 0.1, 0.36), Color(0.08, 0.42, 0.28), Vector3(0, 1.42, 0.02))
			_box(Vector3(0.12, 0.28, 0.06), Color(0.14, 0.54, 0.36), Vector3(-0.28, 1.18, 0.1))
		"aarohi":
			_box(Vector3(0.5, 0.09, 0.34), Color(0.12, 0.44, 0.3), Vector3(0, 1.42, 0.02))
			_sphere(0.055, 0.07, Color(0.82, 0.7, 0.3), Vector3(0.25, 1.39, 0.16))
		"niharika":
			# Niharika's blue field jacket, shoulder strap, trail pouch and silver-blue badge.
			_box(Vector3(0.54, 0.1, 0.36), Color(0.16, 0.3, 0.52), Vector3(0, 1.42, 0.02))
			_box(Vector3(0.14, 0.28, 0.06), Color(0.28, 0.46, 0.7), Vector3(-0.28, 1.16, 0.1))
			_box(Vector3(0.075, 0.42, 0.045), Color(0.72, 0.78, 0.86), Vector3(0.19, 1.13, 0.205))
			_box(Vector3(0.18, 0.2, 0.12), Color(0.12, 0.2, 0.32), Vector3(-0.23, 0.9, 0.18))
			_sphere(0.06, 0.08, Color(0.78, 0.86, 0.94), Vector3(0.24, 1.38, 0.15))
			_sphere(0.035, 0.05, Color(0.92, 0.78, 0.42), Vector3(-0.2, 1.34, 0.22))
			_box(Vector3(0.24, 0.2, 0.15), Color(0.08, 0.18, 0.3), Vector3(-0.27, 0.91, 0.2))
			_box(Vector3(0.13, 0.11, 0.07), Color(0.86, 0.72, 0.38), Vector3(-0.27, 0.9, 0.3))
			_sphere(0.045, 0.06, Color(0.22, 0.76, 0.88), Vector3(0.29, 1.35, 0.2))
			_box(Vector3(0.055, 0.3, 0.045), Color(0.82, 0.88, 0.94), Vector3(0.3, 1.12, 0.12))
			var protector_tag := Label3D.new()
			protector_tag.name = "ProtectorInsignia"
			protector_tag.text = "PROTECTOR"
			protector_tag.font_size = 34
			protector_tag.pixel_size = 0.0013
			protector_tag.modulate = Color(0.76, 0.9, 1.0)
			protector_tag.outline_size = 5
			protector_tag.position = Vector3(0.0, 1.12, 0.31)
			protector_tag.no_depth_test = true
			add_child(protector_tag)
		"tara", "school_girl":
			_box(Vector3(0.42, 0.07, 0.32), Color(0.58, 0.24, 0.54), Vector3(0, 1.42, 0.02))
			for side in [-1.0, 1.0]:
				_sphere(0.045, 0.06, Color(0.92, 0.72, 0.32), Vector3(side * 0.2, 1.98, -0.12))
		"sita", "elder_woman":
			_box(Vector3(0.58, 0.16, 0.38), Color(0.42, 0.32, 0.58), Vector3(0, 1.4, -0.02))
			_sphere(0.055, 0.07, Color(0.78, 0.7, 0.46), Vector3(0.24, 1.38, 0.14))
		"teacher":
			_box(Vector3(0.48, 0.14, 0.34), Color(0.22, 0.28, 0.34), Vector3(0, 1.42, 0.02))
			for side in [-1.0, 1.0]:
				var lens := TorusMesh.new()
				lens.inner_radius = 0.045
				lens.outer_radius = 0.052
				var glasses := _add(lens, Color(0.18, 0.2, 0.22), Vector3(side * 0.09, 1.79, 0.27))
				glasses.rotation.x = 1.57
		"elder_man", "rao", "dev_elder":
			_box(Vector3(0.56, 0.16, 0.38), Color(0.46, 0.36, 0.22), Vector3(0, 1.4, -0.02))
			_sphere(0.055, 0.07, Color(0.74, 0.64, 0.42), Vector3(-0.24, 1.38, 0.14))
		"female_volunteer", "visitor_woman", "sanya":
			_box(Vector3(0.52, 0.1, 0.34), Color(0.12, 0.46, 0.42), Vector3(0, 1.42, 0.02))
			_box(Vector3(0.1, 0.26, 0.05), Color(0.86, 0.7, 0.32), Vector3(0.28, 1.18, 0.1))
		"school_boy", "veer":
			_box(Vector3(0.46, 0.1, 0.34), Color(0.18, 0.38, 0.58), Vector3(0, 1.42, -0.02))
			_box(Vector3(0.36, 0.42, 0.16), Color(0.62, 0.32, 0.14), Vector3(0, 1.1, -0.25))
		"ayaan":
			# Amber trail scarf, light shoulder wrap and a distinct scout badge.
			_box(Vector3(0.5, 0.09, 0.34), Color(0.88, 0.48, 0.16), Vector3(0, 1.39, 0.02))
			_box(Vector3(0.13, 0.36, 0.08), Color(0.9, 0.58, 0.2), Vector3(0.29, 1.16, 0.1))
		"rudra":
			# Rugged mountain mantle and a cool-toned shoulder clasp.
			_box(Vector3(0.62, 0.18, 0.42), Color(0.12, 0.16, 0.25), Vector3(0, 1.42, -0.02))
			_sphere(0.065, 0.08, Color(0.78, 0.72, 0.48), Vector3(0, 1.42, 0.23))
		"nira", "anaya":
			var is_moonlight := _character_type == "anaya"
			var wing_primary := Color(0.62, 0.78, 0.98) if is_moonlight else Color(0.66, 0.48, 0.88)
			var wing_secondary := Color(0.82, 0.86, 1.0) if is_moonlight else Color(0.82, 0.7, 0.96)
			# Four decorative nature-fairy wings: ornamental, not a gameplay flight ability.
			for side in [-1.0, 1.0]:
				var upper_wing := _sphere(0.17, 0.52, wing_primary, Vector3(side * 0.25, 1.52, -0.29), Vector3(0.82, 1.0, 0.2))
				upper_wing.rotation.z = side * -0.42
				var lower_wing := _sphere(0.14, 0.4, wing_secondary, Vector3(side * 0.22, 1.2, -0.3), Vector3(0.82, 1.0, 0.18))
				lower_wing.rotation.z = side * 0.48
			var skirt_mesh := CylinderMesh.new()
			skirt_mesh.top_radius = 0.19
			skirt_mesh.bottom_radius = 0.34
			skirt_mesh.height = 0.42
			_add(skirt_mesh, Color(0.45, 0.29, 0.62) if not is_moonlight else Color(0.38, 0.43, 0.68), Vector3(0, 0.83, 0))
			_box(Vector3(0.48, 0.06, 0.35), Color(0.82, 0.7, 0.96) if not is_moonlight else Color(0.78, 0.82, 0.98), Vector3(0, 1.42, 0.02))
			for side in [-1.0, 1.0]:
				_sphere(0.045, 0.07, Color(0.9, 0.76, 0.36), Vector3(side * 0.28, 1.39, 0.05))
			_sphere(0.045, 0.06, Color(0.9, 0.76, 0.36), Vector3(0, 2.06, 0.04))


func set_expression(name: String) -> void:
	_expression = name
	if not _face_parts.has("mouth"):
		return
	var mouth: MeshInstance3D = _face_parts["mouth"]
	var left: MeshInstance3D = _face_parts["brow_-1"]
	var right: MeshInstance3D = _face_parts["brow_1"]
	var eye_scale := Vector3.ONE
	var brow_angle := 0.0
	var mouth_scale := Vector3.ONE
	var mouth_y := 1.61
	match name:
		"happy":
			mouth_scale = Vector3(1.25, 0.7, 1.0)
			mouth_y = 1.60
			brow_angle = -0.12
		"curious":
			mouth_scale = Vector3(0.8, 0.65, 1.0)
			brow_angle = 0.12
		"surprised":
			mouth_scale = Vector3(0.9, 1.9, 1.0)
			eye_scale = Vector3(1.2, 1.45, 1.0)
			brow_angle = 0.3
		"scared", "worried":
			mouth_scale = Vector3(0.85, 1.7, 1.0)
			eye_scale = Vector3(1.15, 1.35, 1.0)
			brow_angle = 0.22
		"angry":
			mouth_scale = Vector3(1.2, 0.55, 1.0)
			brow_angle = -0.48
		"desperate":
			mouth_scale = Vector3(1.0, 1.45, 1.0)
			brow_angle = 0.34
		"sad":
			mouth_scale = Vector3(0.85, 0.75, 1.0)
			brow_angle = 0.28
		"focused":
			mouth_scale = Vector3(0.65, 0.55, 1.0)
			brow_angle = -0.18
		_:
			mouth_scale = Vector3(0.8, 0.65, 1.0)
	_expression_eye_scale = eye_scale
	_expression_mouth_scale = mouth_scale
	for side in [-1, 1]:
		var eye: MeshInstance3D = _face_parts["eye_white_" + str(side)]
		eye.scale = eye_scale
		var brow: MeshInstance3D = _face_parts["brow_" + str(side)]
		brow.rotation.z = brow_angle * float(side)
	mouth.scale = mouth_scale
	mouth.position.y = mouth_y


func set_talking_for(seconds: float) -> void:
	_talking = true
	_talk_time_left = maxf(_talk_time_left, seconds)
	_talk_clock = 0.0


var _water_pose: bool = false
var _scene_gesture: String = "neutral"


func set_water_pose(enabled: bool) -> void:
	_water_pose = enabled
	if enabled:
		set_expression("focused")


func animate(delta: float, moving: bool = false, danger: bool = false) -> void:
	_time += delta
	if moving:
		_swing = lerpf(_swing, 1.0, minf(1.0, delta * 10.0))
	else:
		_swing = lerpf(_swing, 0.0, minf(1.0, delta * 7.0))
	var breath := sin(_time * 2.0) * 0.012
	for part in _parts:
		if not is_instance_valid(part):
			continue
		var base_position: Vector3 = _base_positions.get(part.get_instance_id(), part.position)
		if base_position.y > 0.85 and base_position.y < 1.5:
			var gait_phase := _time * 7.2
			part.position.y = base_position.y + breath + absf(sin(gait_phase)) * 0.012 * _swing
			part.position.x = base_position.x + sin(gait_phase) * 0.012 * _swing
			part.rotation.z = sin(gait_phase) * 0.018 * _swing
	for side in [-1, 1]:
		var arm: Array = _limbs.get("arm_" + str(side), [])
		if arm.size() >= 4:
			var gesture_x := 0.0
			var gesture_z := 0.0
			if _water_pose:
				gesture_z = 0.22 * float(side)
				arm[1].rotation.x = -0.95 if side < 0 else 0.95
			else:
				if side > 0:
					match _scene_gesture:
						"inspect", "measure", "record":
							gesture_x = -0.42
							gesture_z = -0.16
						"point", "warning", "shelter":
							gesture_x = -0.78
							gesture_z = -0.24
						"throw":
							gesture_x = -1.12
							gesture_z = -0.38
						"reassure", "care":
							gesture_x = -0.3
							gesture_z = -0.34
						"work", "plant", "clear":
							gesture_x = 0.38
							gesture_z = -0.18
						"celebrate":
							gesture_x = -1.25
							gesture_z = 0.22
				arm[1].rotation.x = gesture_x + sin(_time * 8.6 + float(side) * PI) * 0.12 * _swing
			arm[1].rotation.z = gesture_z
			arm[2].rotation.x = -arm[1].rotation.x * 0.35
		var leg: MeshInstance3D = _leg_parts.get(side)
		if is_instance_valid(leg):
			leg.rotation.x = sin(_time * (9.0 if _water_pose else 7.2) + float(side) * PI) * (0.52 if _water_pose else 0.34)
	_blink_clock -= delta
	if _blink_clock <= 0.0 and _blink_amount <= 0.0:
		_blink_amount = 1.0
		_blink_clock = randf_range(2.2, 5.0)
	if _blink_amount > 0.0:
		_blink_amount = maxf(0.0, _blink_amount - delta * 8.5)
	var blink_factor := 1.0 - (1.0 - _blink_amount) * (1.0 - _blink_amount)
	for side in [-1, 1]:
		var eye: MeshInstance3D = _face_parts.get("eye_white_" + str(side))
		if is_instance_valid(eye):
			eye.scale = Vector3(_expression_eye_scale.x, maxf(0.008, _expression_eye_scale.y * (1.0 - blink_factor * 0.96)), _expression_eye_scale.z)
		var iris: MeshInstance3D = _face_parts.get("iris_" + str(side))
		var pupil: MeshInstance3D = _face_parts.get("pupil_" + str(side))
		if is_instance_valid(iris):
			iris.visible = blink_factor < 0.82
		if is_instance_valid(pupil):
			pupil.visible = blink_factor < 0.82
	if _talk_time_left > 0.0:
		_talk_time_left = maxf(0.0, _talk_time_left - delta)
		_talking = _talk_time_left > 0.0
	var mouth: MeshInstance3D = _face_parts.get("mouth")
	if is_instance_valid(mouth):
		if _talking:
			_talk_clock += delta
			mouth.scale = Vector3(_expression_mouth_scale.x, _expression_mouth_scale.y * (0.72 + absf(sin(_talk_clock * 13.0)) * 0.75), _expression_mouth_scale.z)
		else:
			mouth.scale = _expression_mouth_scale
	if danger and _expression == "calm":
		set_expression("focused")
	elif not danger and _expression == "focused":
		set_expression("calm")

func set_equipment(items: Array) -> void:
	for old_item in _equipment_nodes:
		if is_instance_valid(old_item):
			old_item.queue_free()
	_equipment_nodes.clear()
	for item_value in items:
		var item := String(item_value).to_lower()
		var root := Node3D.new()
		root.name = "Equipment_" + item.replace(" ", "_")
		add_child(root)
		_equipment_nodes.append(root)
		match item:
			"map":
				_box(Vector3(0.24, 0.32, 0.035), Color(0.82, 0.72, 0.48), Vector3(0.42, 0.62, 0.2), root)
				_box(Vector3(0.18, 0.02, 0.01), Color(0.24, 0.42, 0.28), Vector3(0.42, 0.65, 0.224), root)
			"whistle":
				var cord := _capsule(0.012, 0.22, Color(0.72, 0.58, 0.24), Vector3(0.02, 1.45, 0.23), root)
				var whistle := _sphere(0.035, 0.08, Color(0.78, 0.78, 0.72), Vector3(0.02, 1.34, 0.25), Vector3(1.0, 1.0, 0.6), root)
			"radio":
				_box(Vector3(0.12, 0.2, 0.07), Color(0.12, 0.15, 0.13), Vector3(0.25, 0.95, 0.22), root)
				_capsule(0.012, 0.17, Color(0.12, 0.15, 0.13), Vector3(0.25, 1.13, 0.22), root)
			"compass":
				_sphere(0.075, 0.035, Color(0.78, 0.68, 0.38), Vector3(0.4, 0.68, 0.22), Vector3(1.0, 1.0, 0.55), root)
			"flashlight":
				var torch := _capsule(0.045, 0.28, Color(0.16, 0.17, 0.16), Vector3(0.42, 0.65, 0.2), root)
				torch.rotation.z = -0.6
				_sphere(0.05, 0.06, Color(0.88, 0.84, 0.64), Vector3(0.49, 0.77, 0.2), Vector3.ONE, root)
			"first_aid":
				_box(Vector3(0.22, 0.18, 0.12), Color(0.72, 0.12, 0.12), Vector3(-0.3, 0.72, 0.2), root)
				_box(Vector3(0.05, 0.14, 0.015), Color(0.96, 0.94, 0.86), Vector3(-0.3, 0.72, 0.27), root)
				_box(Vector3(0.14, 0.05, 0.015), Color(0.96, 0.94, 0.86), Vector3(-0.3, 0.72, 0.27), root)
			"water_bottle":
				_capsule(0.065, 0.28, Color(0.16, 0.4, 0.62), Vector3(0.4, 0.7, 0.2), root)
				_box(Vector3(0.08, 0.035, 0.08), Color(0.85, 0.82, 0.68), Vector3(0.4, 0.86, 0.2), root)
			"binoculars":
				for side in [-1.0, 1.0]:
					_capsule(0.035, 0.19, Color(0.16, 0.18, 0.14), Vector3(side * 0.065, 1.63, 0.22), root)
			"rope":
				var coil := TorusMesh.new()
				coil.inner_radius = 0.1
				coil.outer_radius = 0.16
				var coil_node := _add(coil, Color(0.68, 0.48, 0.22), Vector3(-0.35, 0.74, 0.2), Vector3.ONE, root)
				coil_node.rotation.x = 1.2
			"depth_stick", "walking_stick":
				var pole := _capsule(0.025, 1.15, Color(0.48, 0.32, 0.16), Vector3(0.42, 0.65, 0.2), root)
				pole.rotation.z = -0.1
				for mark in range(5):
					_box(Vector3(0.05, 0.018, 0.01), Color(0.94, 0.88, 0.66), Vector3(0.42, 0.32 + float(mark) * 0.15, 0.22), root)
			"rake":
				var handle := _capsule(0.025, 1.2, Color(0.45, 0.29, 0.15), Vector3(0.42, 0.68, 0.2), root)
				handle.rotation.z = -0.12
				_box(Vector3(0.38, 0.045, 0.05), Color(0.35, 0.37, 0.34), Vector3(0.42, 1.22, 0.2), root)
				for tine in range(5):
					_box(Vector3(0.025, 0.14, 0.025), Color(0.35, 0.37, 0.34), Vector3(0.25 + float(tine) * 0.085, 1.15, 0.2), root)
			"pruning_shears":
				_box(Vector3(0.04, 0.28, 0.035), Color(0.18, 0.2, 0.18), Vector3(0.42, 0.68, 0.2), root)
				_box(Vector3(0.2, 0.025, 0.025), Color(0.65, 0.68, 0.66), Vector3(0.42, 0.83, 0.2), root)
			"notebook":
				_box(Vector3(0.22, 0.3, 0.04), Color(0.35, 0.22, 0.12), Vector3(0.4, 0.65, 0.2), root)
			"camera":
				_box(Vector3(0.22, 0.15, 0.1), Color(0.12, 0.13, 0.14), Vector3(0.42, 0.7, 0.2), root)
				_sphere(0.045, 0.05, Color(0.18, 0.3, 0.42), Vector3(0.42, 0.7, 0.26), Vector3.ONE, root)
		root.position = Vector3.ZERO


func apply_scene_action(action_name: String) -> void:
	_scene_gesture = "neutral"
	match action_name:
		"inspect":
			_scene_gesture = "inspect"
			set_expression("focused")
		"warning", "danger":
			_scene_gesture = "point"
			set_expression("scared")
		"reassure":
			_scene_gesture = "reassure"
			set_expression("happy")
		"record":
			_scene_gesture = "record"
			set_expression("focused")
		"help":
			_scene_gesture = "reassure"
			set_expression("desperate")
		"celebrate":
			_scene_gesture = "celebrate"
			set_expression("happy")
		"listen", "wait", "count":
			set_expression("calm")
		"prepare", "measure", "investigate":
			_scene_gesture = "inspect" if action_name == "measure" else "point"
			set_expression("focused")
		"cross", "throw", "clear", "shelter", "attack", "fire":
			_scene_gesture = "throw" if action_name in ["throw", "attack", "fire"] else ("work" if action_name == "clear" else "point")
			set_expression("focused")
		"care":
			_scene_gesture = "reassure"
			set_expression("happy")
