extends Node3D
## A stylised German Shepherd companion for Kavyanshu.

var _body: Node3D
var _tail: Node3D
var _clock := 0.0


func build_companion() -> void:
	name = "KavyanshuGermanShepherd"
	_body = Node3D.new()
	add_child(_body)
	var tan := Color("b9793f")
	var cream := Color("e4c49a")
	var black := Color("252a2a")
	var dark_brown := Color("49301f")
	var harness := Color("176d62")
	var gold := Color("d8b45d")
	_sphere("Torso", Vector3(0, 0.78, 0.05), Vector3(0.58, 0.42, 0.82), tan)
	_sphere("Black saddle", Vector3(0, 1.02, 0.12), Vector3(0.48, 0.23, 0.58), black)
	_sphere("Chest", Vector3(0, 0.7, -0.58), Vector3(0.34, 0.4, 0.28), cream)
	_sphere("Neck", Vector3(0, 1.02, -0.58), Vector3(0.34, 0.42, 0.34), tan)
	_sphere("Head", Vector3(0, 1.48, -0.73), Vector3(0.4, 0.42, 0.4), tan)
	_sphere("Muzzle", Vector3(0, 1.32, -1.08), Vector3(0.24, 0.18, 0.27), dark_brown)
	_sphere("Nose", Vector3(0, 1.4, -1.31), Vector3(0.11, 0.08, 0.07), black)
	for side in [-1.0, 1.0]:
		_cone("Upright ear", Vector3(side * 0.25, 1.91, -0.68), Vector3(0.17, 0.48, 0.15), black, side * -0.16)
		_sphere("Ear inner", Vector3(side * 0.25, 1.88, -0.81), Vector3(0.075, 0.25, 0.04), dark_brown)
		_sphere("Eye", Vector3(side * 0.19, 1.57, -1.075), Vector3(0.055, 0.07, 0.035), Color("1b1713"))
		_sphere("Eye glint", Vector3(side * 0.19 - 0.012, 1.59, -1.105), Vector3(0.018, 0.022, 0.012), Color.WHITE)
		_sphere("Front leg", Vector3(side * 0.34, 0.28, -0.45), Vector3(0.14, 0.34, 0.16), tan)
		_sphere("Rear leg", Vector3(side * 0.36, 0.28, 0.48), Vector3(0.17, 0.34, 0.2), tan)
	_sphere("Paw", Vector3(side * 0.34, 0.08, -0.45), Vector3(0.17, 0.09, 0.2), dark_brown)
	_sphere("Paw", Vector3(side * 0.36, 0.08, 0.48), Vector3(0.18, 0.09, 0.21), dark_brown)
	_sphere("Harness strap", Vector3(side * 0.48, 0.84, 0.02), Vector3(0.07, 0.28, 0.68), harness)
	_sphere("Gold harness badge", Vector3(0, 0.94, -0.73), Vector3(0.1, 0.11, 0.055), gold)
	_tail = Node3D.new()
	_tail.position = Vector3(0, 0.88, 0.72)
	_body.add_child(_tail)
	var tail_mesh := CapsuleMesh.new()
	tail_mesh.radius = 0.13
	tail_mesh.height = 0.9
	var tail_part := _mesh(tail_mesh, black)
	tail_part.position = Vector3(0, 0.08, 0.42)
	tail_part.rotation.x = 1.12
	_tail.add_child(tail_part)


func _material(colour: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.68
	return material


func _mesh(mesh: Mesh, colour: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _material(colour)
	return node


func _sphere(label: String, pos: Vector3, size: Vector3, colour: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	var node := _mesh(mesh, colour)
	node.name = label
	node.position = pos
	node.scale = size * 2.0
	_body.add_child(node)


func _cone(label: String, pos: Vector3, size: Vector3, colour: Color, tilt: float) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = 0.5
	mesh.height = 1.0
	var node := _mesh(mesh, colour)
	node.name = label
	node.position = pos
	node.scale = size
	node.rotation.z = tilt
	_body.add_child(node)


func animate(delta: float, moving: bool = true, gentle: bool = true) -> void:
	_clock += delta
	if not gentle:
		return
	if is_instance_valid(_body):
		_body.position.y = absf(sin(_clock * (8.0 if moving else 2.0))) * (0.075 if moving else 0.018)
	if is_instance_valid(_tail):
		_tail.rotation.x = 0.22 + sin(_clock * 3.0) * 0.28
