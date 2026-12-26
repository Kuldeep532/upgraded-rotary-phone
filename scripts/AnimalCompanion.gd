extends Node3D
## Stylised 3D companion cat Aira. Built from lightweight meshes for mobile play.

var _tail: Node3D
var _body: Node3D
var _time := 0.0


func build_aira() -> void:
	name = "Aira"
	set_meta("companion_role", "Trail Scout and Early-Warning Companion")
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
