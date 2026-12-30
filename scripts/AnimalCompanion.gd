extends Node3D
## Stylised 3D companion cat Arrow. Built from lightweight meshes for mobile play.

var _tail: Node3D
var _body: Node3D
var _time := 0.0
var _wings: Array[Node3D] = []


func build_aira() -> void:
	name = "Arrow"
	set_meta("companion_role", "Moonbeam Scout and Early-Warning Companion")
	_body = Node3D.new()
	_body.name = "AiraBody"
	add_child(_body)
	var cream := Color("f3e5cf")
	var warm_cream := Color("d9c4a8")
	var emerald := Color("087f72")
	var deep_emerald := Color("07594f")
	var gold := Color("e7bd62")
	var pink := Color("d98f9b")
	var dark := Color("263044")
	var teal_eye := Color("35c8bc")

	_sphere("Body", Vector3(0, 0.62, 0), Vector3(0.48, 0.56, 0.68), cream)
	_sphere("Chest", Vector3(0, 0.72, -0.48), Vector3(0.29, 0.39, 0.17), Color("fff4e4"))
	_sphere("Designer jacket", Vector3(0, 0.67, 0.05), Vector3(0.49, 0.37, 0.52), emerald)
	_sphere("Jacket front", Vector3(0, 0.72, -0.43), Vector3(0.25, 0.29, 0.12), deep_emerald)
	_sphere("Gold collar", Vector3(0, 0.98, -0.39), Vector3(0.34, 0.075, 0.12), gold)
	_sphere("Pendant", Vector3(0, 0.87, -0.53), Vector3(0.09, 0.12, 0.045), gold)

	_sphere("Head", Vector3(0, 1.43, -0.35), Vector3(0.52, 0.47, 0.43), cream)
	_cone("Left ear", Vector3(-0.34, 1.83, -0.32), Vector3(0.18, 0.38, 0.14), cream, -0.24)
	_cone("Right ear", Vector3(0.34, 1.83, -0.32), Vector3(0.18, 0.38, 0.14), cream, 0.24)
	_sphere("Left ear detail", Vector3(-0.34, 1.83, -0.445), Vector3(0.095, 0.22, 0.035), pink)
	_sphere("Right ear detail", Vector3(0.34, 1.83, -0.445), Vector3(0.095, 0.22, 0.035), pink)
	for side in [-1.0, 1.0]:
		_sphere("Eye", Vector3(side * 0.2, 1.5, -0.735), Vector3(0.09, 0.12, 0.055), teal_eye)
		_sphere("Eye shine", Vector3(side * 0.2 - 0.018, 1.54, -0.783), Vector3(0.026, 0.038, 0.018), Color.WHITE)
		_sphere("Pupil", Vector3(side * 0.2, 1.49, -0.785), Vector3(0.028, 0.07, 0.018), dark)
		_sphere("Whisker pad", Vector3(side * 0.16, 1.31, -0.72), Vector3(0.16, 0.1, 0.07), Color("fff4e4"))
		_cylinder("Whisker", Vector3(side * 0.36, 1.32, -0.72), Vector3(0.22, 0.012, 0.012), Color("9b8b7a"), 0.08 * side)
	_sphere("Nose", Vector3(0, 1.34, -0.805), Vector3(0.055, 0.04, 0.035), pink)
	_sphere("Muzzle", Vector3(0, 1.26, -0.76), Vector3(0.12, 0.07, 0.05), Color("fff4e4"))

	for side in [-1.0, 1.0]:
		_sphere("Front paw", Vector3(side * 0.28, 0.16, -0.25), Vector3(0.16, 0.18, 0.22), cream)
		_sphere("Rear paw", Vector3(side * 0.3, 0.16, 0.38), Vector3(0.18, 0.18, 0.24), warm_cream)
		_sphere("Gold cuff", Vector3(side * 0.29, 0.27, -0.25), Vector3(0.15, 0.055, 0.16), gold)

	_sphere("Bandana knot", Vector3(0.36, 1.0, -0.3), Vector3(0.11, 0.1, 0.1), gold)
	_tail = Node3D.new()
	_tail.name = "AnimatedTail"
	_tail.position = Vector3(0.34, 0.75, 0.42)
	_body.add_child(_tail)
	for i in range(5):
		var segment := CapsuleMesh.new()
		segment.radius = 0.105 - float(i) * 0.009
		segment.height = 0.3
		var segment_node := _mesh(segment, cream if i < 3 else Color("d4ad83"))
		segment_node.position = Vector3(0.12 + float(i) * 0.09, 0.08 + sin(float(i) * 0.55) * 0.12, float(i) * 0.035)
		segment_node.rotation_degrees.z = -55.0 + float(i) * 14.0
		_tail.add_child(segment_node)
	_sphere("Tail tip", Vector3(0.56, 0.18, 0.14), Vector3(0.12, 0.13, 0.13), gold, _tail)


func build_companion(kind: String) -> void:
	_wings.clear()
	_body = Node3D.new()
	_body.name = "CompanionBody"
	add_child(_body)
	var fur := Color("c68a50")
	var light_fur := Color("f0d4a8")
	var dark_fur := Color("493329")
	var eye := Color("1c2528")
	match kind:
		"labrador":
			name = "Labrador Retriever"
			set_meta("companion_role", "Friendly Trail Companion")
			_sphere("Body", Vector3(0, 0.66, 0.12), Vector3(0.42, 0.52, 0.68), fur)
			_sphere("Chest", Vector3(0, 0.7, -0.48), Vector3(0.28, 0.38, 0.2), light_fur)
			_sphere("Head", Vector3(0, 1.38, -0.48), Vector3(0.42, 0.42, 0.4), fur)
			_sphere("Muzzle", Vector3(0, 1.22, -0.82), Vector3(0.22, 0.16, 0.18), light_fur)
			_sphere("Nose", Vector3(0, 1.3, -0.98), Vector3(0.08, 0.07, 0.06), dark_fur)
			for side in [-1.0, 1.0]:
				_sphere("Eye", Vector3(side * 0.19, 1.45, -0.82), Vector3(0.055, 0.07, 0.04), eye)
				_sphere("Ear", Vector3(side * 0.34, 1.48, -0.42), Vector3(0.13, 0.25, 0.12), dark_fur)
			for side in [-1.0, 1.0]:
				for z in [-0.28, 0.42]:
					_sphere("Paw", Vector3(side * 0.27, 0.16, z), Vector3(0.13, 0.18, 0.15), dark_fur)
		"golden_retriever":
			name = "Golden Retriever"
			set_meta("companion_role", "Gentle Rescue Companion")
			fur = Color("c88a36")
			light_fur = Color("f4d99b")
			_sphere("Body", Vector3(0, 0.66, 0.12), Vector3(0.43, 0.53, 0.7), fur)
			_sphere("Chest", Vector3(0, 0.74, -0.46), Vector3(0.3, 0.38, 0.2), light_fur)
			_sphere("Head", Vector3(0, 1.4, -0.48), Vector3(0.43, 0.42, 0.4), fur)
			_sphere("Muzzle", Vector3(0, 1.22, -0.82), Vector3(0.22, 0.15, 0.18), light_fur)
			_sphere("Nose", Vector3(0, 1.3, -0.98), Vector3(0.08, 0.07, 0.06), dark_fur)
			for side in [-1.0, 1.0]:
				_sphere("Eye", Vector3(side * 0.19, 1.45, -0.82), Vector3(0.055, 0.07, 0.04), eye)
				_sphere("Ear", Vector3(side * 0.34, 1.48, -0.42), Vector3(0.13, 0.25, 0.12), fur.darkened(0.12))
			for side in [-1.0, 1.0]:
				for z in [-0.28, 0.42]:
					_sphere("Paw", Vector3(side * 0.27, 0.16, z), Vector3(0.13, 0.18, 0.15), light_fur)
		"red_fox":
			name = "Red Fox Scout"
			set_meta("companion_role", "Quiet Path Scout")
			fur = Color("bd5424")
			light_fur = Color("f4e4c8")
			_sphere("Body", Vector3(0, 0.55, 0.12), Vector3(0.34, 0.38, 0.62), fur)
			_sphere("Chest", Vector3(0, 0.72, -0.34), Vector3(0.22, 0.31, 0.16), light_fur)
			_sphere("Head", Vector3(0, 1.22, -0.42), Vector3(0.34, 0.32, 0.32), fur)
			_cone("Left ear", Vector3(-0.22, 1.55, -0.4), Vector3(0.13, 0.34, 0.13), fur, -0.15)
			_cone("Right ear", Vector3(0.22, 1.55, -0.4), Vector3(0.13, 0.34, 0.13), fur, 0.15)
			_sphere("Muzzle", Vector3(0, 1.12, -0.7), Vector3(0.18, 0.12, 0.2), light_fur)
			_sphere("Nose", Vector3(0, 1.15, -0.88), Vector3(0.055, 0.05, 0.05), dark_fur)
			_tail = Node3D.new()
			_tail.position = Vector3(0, 0.64, 0.55)
			_body.add_child(_tail)
			_sphere("Bushy tail", Vector3(0, 0.04, 0.35), Vector3(0.24, 0.24, 0.55), fur, _tail)
			_sphere("Tail tip", Vector3(0, 0.04, 0.78), Vector3(0.17, 0.17, 0.2), light_fur, _tail)
		"owl":
			name = "Owl Scout"
			set_meta("companion_role", "Night Trail Scout")
			fur = Color("8b6548")
			light_fur = Color("ead8b4")
			_sphere("Body", Vector3(0, 0.72, 0.0), Vector3(0.42, 0.55, 0.36), fur)
			_sphere("Face", Vector3(0, 1.3, -0.2), Vector3(0.4, 0.38, 0.22), light_fur)
			for side in [-1.0, 1.0]:
				_sphere("Eye ring", Vector3(side * 0.17, 1.34, -0.39), Vector3(0.14, 0.15, 0.06), Color("f7edcf"))
				_sphere("Eye", Vector3(side * 0.17, 1.34, -0.45), Vector3(0.075, 0.085, 0.045), eye)
				var wing := Node3D.new()
				wing.position = Vector3(side * 0.35, 0.72, 0.0)
				_body.add_child(wing)
				_sphere("Wing", Vector3.ZERO, Vector3(0.16, 0.38, 0.22), dark_fur, wing)
				_wings.append(wing)
			_cone("Beak", Vector3(0, 1.12, -0.48), Vector3(0.1, 0.2, 0.1), Color("d49a36"), 0.0)
		"wolf":
			name = "Wolf Scout"
			set_meta("companion_role", "Early-warning Trail Scout")
			fur = Color("777f86")
			light_fur = Color("d8dce0")
			_sphere("Body", Vector3(0, 0.62, 0.12), Vector3(0.38, 0.46, 0.64), fur)
			_sphere("Chest", Vector3(0, 0.72, -0.38), Vector3(0.24, 0.32, 0.18), light_fur)
			_sphere("Head", Vector3(0, 1.28, -0.48), Vector3(0.34, 0.34, 0.34), fur)
			_cone("Left ear", Vector3(-0.22, 1.62, -0.4), Vector3(0.13, 0.34, 0.13), fur, -0.18)
			_cone("Right ear", Vector3(0.22, 1.62, -0.4), Vector3(0.13, 0.34, 0.13), fur, 0.18)
			_sphere("Muzzle", Vector3(0, 1.16, -0.76), Vector3(0.18, 0.13, 0.18), light_fur)
			_sphere("Nose", Vector3(0, 1.18, -0.9), Vector3(0.06, 0.05, 0.05), dark_fur)
		"red_panda":
			name = "Red Panda Scout"
			set_meta("companion_role", "Quiet Canopy Scout")
			fur = Color("b85a2c")
			light_fur = Color("f3e2c9")
			_sphere("Body", Vector3(0, 0.58, 0.12), Vector3(0.34, 0.4, 0.58), fur)
			_sphere("Face", Vector3(0, 1.2, -0.42), Vector3(0.34, 0.3, 0.3), light_fur)
			_sphere("Mask", Vector3(0, 1.18, -0.66), Vector3(0.28, 0.16, 0.08), fur.darkened(0.3))
			for side in [-1.0, 1.0]:
				_cone("Ear", Vector3(side * 0.23, 1.48, -0.36), Vector3(0.13, 0.24, 0.12), fur, side * 0.12)
				_sphere("Eye", Vector3(side * 0.14, 1.22, -0.72), Vector3(0.045, 0.05, 0.035), eye)
			_tail = Node3D.new()
			_tail.position = Vector3(0, 0.58, 0.52)
			_body.add_child(_tail)
			for ring_index in range(5):
				var ring := SphereMesh.new()
				ring.radius = 0.14
				ring.height = 0.14
				var ring_node := _mesh(ring, fur if ring_index % 2 == 0 else light_fur)
				ring_node.position = Vector3(0, 0.02, 0.2 + float(ring_index) * 0.13)
				_tail.add_child(ring_node)
		"deer":
			name = "Deer Companion"
			set_meta("companion_role", "Gentle Forest Guide")
			fur = Color("a96e3e")
			light_fur = Color("f0dfc5")
			_sphere("Body", Vector3(0, 0.72, 0.12), Vector3(0.32, 0.42, 0.62), fur)
			_sphere("Neck", Vector3(0, 1.0, -0.36), Vector3(0.18, 0.4, 0.18), fur)
			_sphere("Head", Vector3(0, 1.42, -0.52), Vector3(0.22, 0.28, 0.24), fur)
			_sphere("Muzzle", Vector3(0, 1.28, -0.72), Vector3(0.16, 0.11, 0.12), light_fur)
			for side in [-1.0, 1.0]:
				_cone("Antler", Vector3(side * 0.13, 1.78, -0.48), Vector3(0.06, 0.34, 0.06), Color("d9c69b"), side * 0.2)
		"falcon":
			name = "Falcon Scout"
			set_meta("companion_role", "Aerial Route Scout")
			fur = Color("71675b")
			light_fur = Color("e7ddcb")
			_sphere("Body", Vector3(0, 0.78, 0.0), Vector3(0.32, 0.48, 0.3), fur)
			_sphere("Face", Vector3(0, 1.28, -0.16), Vector3(0.3, 0.3, 0.2), light_fur)
			for side in [-1.0, 1.0]:
				var wing := Node3D.new()
				wing.position = Vector3(side * 0.28, 0.78, 0.0)
				_body.add_child(wing)
				_sphere("Wing", Vector3.ZERO, Vector3(0.14, 0.34, 0.42), fur.darkened(0.1), wing)
				_wings.append(wing)
			_cone("Beak", Vector3(0, 1.08, -0.36), Vector3(0.09, 0.18, 0.09), Color("d49a36"), 0.0)
		"pony":
			name = "Pony"
			set_meta("companion_role", "Trail Riding Companion")
			fur = Color("8b5737")
			light_fur = Color("f0dfc5")
			_sphere("Body", Vector3(0, 0.95, 0.08), Vector3(0.42, 0.48, 0.72), fur)
			_sphere("Neck", Vector3(0, 1.32, -0.42), Vector3(0.22, 0.48, 0.24), fur)
			_sphere("Head", Vector3(0, 1.72, -0.58), Vector3(0.25, 0.36, 0.28), fur)
			_sphere("Muzzle", Vector3(0, 1.55, -0.83), Vector3(0.18, 0.13, 0.14), light_fur)
			_cone("Left ear", Vector3(-0.16, 2.0, -0.55), Vector3(0.08, 0.22, 0.08), fur, -0.12)
			_cone("Right ear", Vector3(0.16, 2.0, -0.55), Vector3(0.08, 0.22, 0.08), fur, 0.12)
			for side in [-1.0, 1.0]:
				for z in [-0.38, 0.38]:
					_sphere("Leg", Vector3(side * 0.22, 0.32, z), Vector3(0.09, 0.35, 0.1), dark_fur)
			_sphere("Mane", Vector3(0, 1.56, -0.32), Vector3(0.15, 0.35, 0.13), dark_fur)
		"camel":
			name = "Camel"
			set_meta("companion_role", "Unassigned Desert Trail Companion")
			fur = Color("b9824d")
			light_fur = Color("e5c49a")
			_sphere("Body", Vector3(0, 1.02, 0.12), Vector3(0.52, 0.62, 0.86), fur)
			_sphere("Neck", Vector3(0, 1.48, -0.48), Vector3(0.24, 0.62, 0.28), fur)
			_sphere("Head", Vector3(0, 1.95, -0.65), Vector3(0.25, 0.3, 0.32), fur)
			_sphere("Muzzle", Vector3(0, 1.78, -0.94), Vector3(0.2, 0.14, 0.2), light_fur)
			_sphere("Nose", Vector3(0, 1.82, -1.1), Vector3(0.07, 0.06, 0.06), dark_fur)
			_sphere("Hump", Vector3(0, 1.58, 0.1), Vector3(0.34, 0.38, 0.38), fur.darkened(0.08))
			for side in [-1.0, 1.0]:
				_sphere("Eye", Vector3(side * 0.19, 2.02, -0.91), Vector3(0.045, 0.055, 0.035), eye)
				_cone("Ear", Vector3(side * 0.2, 2.2, -0.52), Vector3(0.08, 0.2, 0.08), fur, side * 0.18)
				for z in [-0.42, 0.42]:
					_sphere("Leg", Vector3(side * 0.32, 0.42, z), Vector3(0.12, 0.48, 0.13), fur)
			_tail = Node3D.new()
			_tail.position = Vector3(0.0, 1.0, 0.82)
			_body.add_child(_tail)
			_sphere("Tail", Vector3(0.0, 0.0, 0.22), Vector3(0.07, 0.08, 0.3), fur, _tail)

		_:
			build_aira()
			return
	if _tail == null:
		_tail = Node3D.new()
		_tail.position = Vector3(0, 0.95 if kind == "pony" else 0.68, 0.55)
		_body.add_child(_tail)
		var tail_shape := CapsuleMesh.new()
		tail_shape.radius = 0.075
		tail_shape.height = 0.48
		var tail_node := _mesh(tail_shape, light_fur if kind == "labrador" else fur)
		tail_node.position = Vector3(0, 0.0, 0.18)
		tail_node.rotation.x = PI * 0.5
		_tail.add_child(tail_node)


func _material(colour: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.55
	return material


func _mesh(mesh: Mesh, colour: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = _material(colour)
	return instance


func _sphere(label: String, position_value: Vector3, scale_value: Vector3, colour: Color, parent: Node3D = null) -> void:
	var shape := SphereMesh.new()
	shape.radius = 0.5
	shape.height = 1.0
	var node := _mesh(shape, colour)
	node.name = label
	node.position = position_value
	node.scale = scale_value * 2.0
	(parent if parent != null else _body).add_child(node)


func _cone(label: String, position_value: Vector3, scale_value: Vector3, colour: Color, tilt: float) -> void:
	var shape := CylinderMesh.new()
	shape.top_radius = 0.0
	shape.bottom_radius = 0.5
	shape.height = 1.0
	var node := _mesh(shape, colour)
	node.name = label
	node.position = position_value
	node.scale = scale_value
	node.rotation.z = tilt
	_body.add_child(node)


func _cylinder(label: String, position_value: Vector3, scale_value: Vector3, colour: Color, tilt: float) -> void:
	var shape := CylinderMesh.new()
	shape.top_radius = 0.5
	shape.bottom_radius = 0.5
	shape.height = 1.0
	var node := _mesh(shape, colour)
	node.name = label
	node.position = position_value
	node.scale = scale_value
	node.rotation.z = tilt
	_body.add_child(node)


func animate(delta: float, gentle_motion: bool = true) -> void:
	_time += delta
	if not gentle_motion:
		return
	if is_instance_valid(_tail):
		_tail.rotation.z = sin(_time * 2.2) * 0.24
	if is_instance_valid(_body):
		_body.position.y = sin(_time * 1.8) * 0.035
	for wing_index in range(_wings.size()):
		if is_instance_valid(_wings[wing_index]):
			_wings[wing_index].rotation.z = sin(_time * 5.2 + float(wing_index) * PI) * 0.16
