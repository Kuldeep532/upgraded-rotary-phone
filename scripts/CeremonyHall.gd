class_name CeremonyHall
extends Node3D

signal close_requested
signal refresh_requested(message: String)

var celebration_kind := "birthday"
var _time := 0.0
var _cake_servings := 0
var _food_servings := 0
var _drink_servings := 0
var _camera: Camera3D
var _stage_root: Node3D

func _ready() -> void:
	_build_hall()

func begin(kind: String) -> void:
	celebration_kind = kind.to_lower()
	if is_inside_tree():
		_build_hall()

func _material(colour: Color, roughness: float = 0.72) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = roughness
	return material

func _mesh(parent: Node3D, mesh: Mesh, colour: Color, position: Vector3, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = _material(colour)
	item.position = position
	item.rotation_degrees = rotation
	parent.add_child(item)
	return item

func _box(parent: Node3D, size: Vector3, colour: Color, position: Vector3) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _mesh(parent, mesh, colour, position)

func _build_hall() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_stage_root = Node3D.new()
	_stage_root.name = "CelebrationHallInterior"
	add_child(_stage_root)
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.12, 0.16, 0.22)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.82, 0.84, 1.0)
	environment.ambient_light_energy = 0.85
	environment_node.environment = environment
	add_child(environment_node)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 7, 0)
	light.light_color = Color(1.0, 0.82, 0.58)
	light.light_energy = 2.4
	light.omni_range = 28.0
	add_child(light)
	_box(_stage_root, Vector3(26, 0.5, 24), Color(0.36, 0.25, 0.19), Vector3(0, -0.25, 0))
	_box(_stage_root, Vector3(26, 0.35, 24), Color(0.48, 0.34, 0.24), Vector3(0, 0.08, 0))
	for side in [-1.0, 1.0]:
		_box(_stage_root, Vector3(0.45, 8, 24), Color(0.76, 0.68, 0.55), Vector3(side * 12.8, 4, 0))
	_box(_stage_root, Vector3(26, 0.5, 24), Color(0.62, 0.48, 0.34), Vector3(0, 8, 0))
	for z in [-7.0, -3.5, 0.0, 3.5, 7.0]:
		for x in [-8.0, 8.0]:
			var pillar := CylinderMesh.new()
			pillar.top_radius = 0.24
			pillar.bottom_radius = 0.34
			pillar.height = 7.2
			_mesh(_stage_root, pillar, Color(0.83, 0.72, 0.56), Vector3(x, 3.7, z))
	var table := BoxMesh.new()
	table.size = Vector3(5.2, 0.35, 2.4)
	_mesh(_stage_root, table, Color(0.38, 0.18, 0.12), Vector3(0, 1.0, -5.0))
	var leg := BoxMesh.new()
	leg.size = Vector3(0.25, 1.0, 0.25)
	for x in [-2.2, 2.2]:
		for z in [-5.8, -4.2]:
			_mesh(_stage_root, leg, Color(0.25, 0.14, 0.1), Vector3(x, 0.5, z))
	if celebration_kind in ["wedding", "marriage"]:
		_build_wedding_stage()
	else:
		_build_cake(Vector3(0, 1.35, -5.0))
		_build_decorations()
	_build_food_counter()
	_build_seating()
	_camera = Camera3D.new()
	_camera.position = Vector3(0, 5.2, 15.5)
	_camera.look_at(Vector3(0, 2.2, -2.0), Vector3.UP)
	_camera.fov = 58.0
	_camera.current = true
	add_child(_camera)

func _build_cake(origin: Vector3) -> void:
	var base := CylinderMesh.new()
	base.top_radius = 1.25
	base.bottom_radius = 1.35
	base.height = 0.55
	_mesh(_stage_root, base, Color(0.94, 0.78, 0.66), origin)
	var icing := CylinderMesh.new()
	icing.top_radius = 1.27
	icing.bottom_radius = 1.27
	icing.height = 0.18
	_mesh(_stage_root, icing, Color(0.96, 0.88, 0.76), origin + Vector3(0, 0.34, 0))
	var top := CylinderMesh.new()
	top.top_radius = 0.82
	top.bottom_radius = 0.9
	top.height = 0.38
	_mesh(_stage_root, top, Color(0.55, 0.19, 0.28), origin + Vector3(0, 0.72, 0))
	for i in range(5):
		var candle := CylinderMesh.new()
		candle.top_radius = 0.045
		candle.bottom_radius = 0.045
		candle.height = 0.45
		var angle := TAU * float(i) / 5.0
		_mesh(_stage_root, candle, Color(0.96, 0.83, 0.4), origin + Vector3(cos(angle) * 0.48, 1.13, sin(angle) * 0.48))

func _build_food_counter() -> void:
	_box(_stage_root, Vector3(8.0, 1.1, 1.6), Color(0.32, 0.19, 0.12), Vector3(0, 0.75, 8.2))
	var food_colours := [Color(0.82, 0.42, 0.18), Color(0.72, 0.58, 0.28), Color(0.36, 0.58, 0.32), Color(0.86, 0.72, 0.42)]
	for i in range(4):
		var plate := CylinderMesh.new()
		plate.top_radius = 0.62
		plate.bottom_radius = 0.62
		plate.height = 0.08
		_mesh(_stage_root, plate, Color(0.92, 0.9, 0.82), Vector3(-3.0 + float(i) * 2.0, 1.34, 8.2))
		var dish := SphereMesh.new()
		dish.radius = 0.42
		dish.height = 0.3
		_mesh(_stage_root, dish, food_colours[i], Vector3(-3.0 + float(i) * 2.0, 1.52, 8.2))
	for i in range(4):
		var cup := CylinderMesh.new()
		cup.top_radius = 0.16
		cup.bottom_radius = 0.13
		cup.height = 0.34
		_mesh(_stage_root, cup, Color(0.7, 0.85, 0.92), Vector3(-3.0 + float(i) * 2.0, 1.42, 9.1))

func _build_seating() -> void:
	for side in [-1.0, 1.0]:
		for row in range(3):
			for seat in range(3):
				var x := side * (5.0 + float(seat) * 1.4)
				var z := -1.0 + float(row) * 3.0
				_box(_stage_root, Vector3(1.1, 0.22, 1.0), Color(0.36, 0.2, 0.16), Vector3(x, 0.65, z))
				_box(_stage_root, Vector3(1.1, 1.1, 0.18), Color(0.48, 0.26, 0.2), Vector3(x, 1.18, z - 0.42))

func _build_decorations() -> void:
	var colours := [Color(0.9, 0.25, 0.3), Color(0.98, 0.72, 0.22), Color(0.38, 0.68, 0.82), Color(0.65, 0.42, 0.78)]
	for i in range(24):
		var angle := TAU * float(i) / 24.0
		var balloon := SphereMesh.new()
		balloon.radius = 0.34
		balloon.height = 0.48
		_mesh(_stage_root, balloon, colours[i % colours.size()], Vector3(cos(angle) * 9.5, 4.8 + sin(angle * 2.0) * 0.8, sin(angle) * 8.5))
	var label_light := OmniLight3D.new()
	label_light.position = Vector3(0, 5.7, -6.0)
	label_light.light_color = Color(1.0, 0.55, 0.34) if celebration_kind == "birthday" else Color(0.92, 0.76, 0.48)
	label_light.light_energy = 1.4
	label_light.omni_range = 12.0
	add_child(label_light)


func _build_wedding_stage() -> void:
	# Wedding is a ceremony inside the shared Celebration Hall, not a separate venue.
	# Keep the birthday cake and balloon decorations out of this layout.
	var aisle := BoxMesh.new()
	aisle.size = Vector3(4.4, 0.08, 15.0)
	_mesh(_stage_root, aisle, Color(0.62, 0.12, 0.2), Vector3(0, 0.3, 1.0))
	# A warm raised mandap with a clear, open approach for the two players.
	var platform := BoxMesh.new()
	platform.size = Vector3(9.0, 0.55, 7.0)
	_mesh(_stage_root, platform, Color(0.55, 0.34, 0.18), Vector3(0, 0.48, -5.0))
	var platform_top := BoxMesh.new()
	platform_top.size = Vector3(8.6, 0.12, 6.6)
	_mesh(_stage_root, platform_top, Color(0.86, 0.72, 0.48), Vector3(0, 0.82, -5.0))
	var pillar_colour := Color(0.76, 0.54, 0.29)
	var pillar_positions: Array[Vector3] = []
	for x in [-3.5, 3.5]:
		for z in [-7.4, -2.6]:
			var at := Vector3(x, 2.75, z)
			pillar_positions.append(at)
			var pillar := CylinderMesh.new()
			pillar.top_radius = 0.18
			pillar.bottom_radius = 0.25
			pillar.height = 3.8
			_mesh(_stage_root, pillar, pillar_colour, at)
			for y in [1.15, 4.35]:
				var ring := CylinderMesh.new()
				ring.top_radius = 0.36
				ring.bottom_radius = 0.36
				ring.height = 0.16
				_mesh(_stage_root, ring, Color(0.78, 0.18, 0.28), Vector3(x, y, z))
			# Flower clusters at the foot and crown of every mandap pillar.
			for flower_index in range(8):
				var angle := TAU * float(flower_index) / 8.0
				var flower := SphereMesh.new()
				flower.radius = 0.13
				flower.height = 0.18
				_mesh(_stage_root, flower, Color(0.96, 0.68, 0.2), Vector3(x + cos(angle) * 0.34, 1.0, z + sin(angle) * 0.34))
				var crown := SphereMesh.new()
				crown.radius = 0.13
				crown.height = 0.18
				_mesh(_stage_root, crown, Color(0.96, 0.68, 0.2), Vector3(x + cos(angle) * 0.34, 4.45, z + sin(angle) * 0.34))
	var canopy := BoxMesh.new()
	canopy.size = Vector3(8.0, 0.22, 5.4)
	_mesh(_stage_root, canopy, Color(0.72, 0.16, 0.25), Vector3(0, 4.75, -5.0))
	# Flower strings connect the four pillars and frame the canopy.
	for side in [-1.0, 1.0]:
		for strand in range(5):
			var garland := CylinderMesh.new()
			garland.top_radius = 0.055
			garland.bottom_radius = 0.055
			garland.height = 4.8
			var garland_node := _mesh(_stage_root, garland, Color(0.96, 0.72, 0.22), Vector3(side * 3.5, 4.0, -7.4 + float(strand) * 1.2))
			garland_node.rotation_degrees.z = 90.0
	for i in range(17):
		var flower := SphereMesh.new()
		flower.radius = 0.18
		flower.height = 0.22
		var x_pos := -4.2 + float(i) * 0.525
		_mesh(_stage_root, flower, Color(0.96, 0.72, 0.22), Vector3(x_pos, 4.58, -7.72))
		_mesh(_stage_root, flower, Color(0.96, 0.72, 0.22), Vector3(x_pos, 4.58, -2.28))
	# A decorative entrance arch sits at the end of the aisle.
	for x in [-2.7, 2.7]:
		var arch_post := BoxMesh.new()
		arch_post.size = Vector3(0.22, 3.2, 0.22)
		_mesh(_stage_root, arch_post, Color(0.72, 0.48, 0.22), Vector3(x, 1.9, 7.0))
	var arch_top := BoxMesh.new()
	arch_top.size = Vector3(5.6, 0.24, 0.24)
	_mesh(_stage_root, arch_top, Color(0.72, 0.48, 0.22), Vector3(0, 3.5, 7.0))
	for i in range(13):
		var arch_flower := SphereMesh.new()
		arch_flower.radius = 0.16
		arch_flower.height = 0.2
		_mesh(_stage_root, arch_flower, Color(0.94, 0.42, 0.18) if i % 2 == 0 else Color(0.96, 0.78, 0.28), Vector3(-2.4 + float(i) * 0.4, 3.55, 6.82))
	# Sacred fire is represented by a contained ceremonial bowl, not a damaging effect.
	var fire_bowl := CylinderMesh.new()
	fire_bowl.top_radius = 0.85
	fire_bowl.bottom_radius = 0.62
	fire_bowl.height = 0.5
	_mesh(_stage_root, fire_bowl, Color(0.48, 0.27, 0.16), Vector3(0, 1.15, -5.0))
	var flame := SphereMesh.new()
	flame.radius = 0.28
	flame.height = 0.72
	_mesh(_stage_root, flame, Color(1.0, 0.48, 0.12), Vector3(0, 1.55, -5.0))
	# Small diya lamps line both sides of the approach and remain decorative.
	for side in [-1.0, 1.0]:
		for i in range(6):
			var lamp := CylinderMesh.new()
			lamp.top_radius = 0.12
			lamp.bottom_radius = 0.18
			lamp.height = 0.24
			_mesh(_stage_root, lamp, Color(0.92, 0.68, 0.28), Vector3(side * 2.8, 0.5, -1.0 + float(i) * 1.8))
	var warm_light := OmniLight3D.new()
	warm_light.position = Vector3(0, 3.2, -5.0)
	warm_light.light_color = Color(1.0, 0.58, 0.28)
	warm_light.light_energy = 1.1
	warm_light.omni_range = 10.0
	add_child(warm_light)
	# The existing Celebration Hall seating and food counter remain available to guests.
	var welcome := Label3D.new()
	welcome.text = "WEDDING CELEBRATION"
	welcome.font_size = 38
	welcome.pixel_size = 0.012
	welcome.position = Vector3(0, 6.2, -8.0)
	welcome.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_stage_root.add_child(welcome)

func enjoy_food() -> String:
	_food_servings += 1
	return "You enjoyed a freshly prepared celebration meal. Meals enjoyed: %d." % _food_servings

func enjoy_cake() -> String:
	_cake_servings += 1
	return "You enjoyed a slice of celebration cake. Cake servings: %d." % _cake_servings

func enjoy_drink() -> String:
	_drink_servings += 1
	return "You enjoyed a refreshing drink. Drinks enjoyed: %d." % _drink_servings

func finish_ceremony() -> void:
	close_requested.emit()

func _process(delta: float) -> void:
	_time += delta
