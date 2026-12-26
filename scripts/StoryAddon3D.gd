extends Node
## Optional 3D story cutscenes. Uses the game's own selected character models and story cast.

const SCENE_SECONDS := 7.5
const SCENE_COLORS := {
	"jungle": Color("7fb8d8"),
	"waterfall": Color("8cc7d6"),
	"river": Color("8fb4c4"),
	"storm": Color("354252"),
	"dawn": Color("f2a878"),
	"autumn_forest": Color("d9a36a"),
	"bamboo_grove": Color("a9d4b0"),
	"crystal_lake": Color("8fd0f0"),
	"forest_night": Color("182747"),
	"hut": Color("7d8fa8"),
	"mountain": Color("9ec9ee"),
	"sunset_ridge": Color("ee7f55")
}

var mission: Node
var hud: MobileHUD
var overlay: CanvasLayer
var stage: Node3D
var camera: Camera3D
var skip_button: Button
var last_scene: Dictionary = {}
var cast: Array[ProceduralRanger] = []
var animal_cast: Array[Node3D] = []
var elapsed := 0.0
var reduce_motion := true
var scene_color := Color("7fb8d8")

func _ready() -> void:
	var controls := CanvasLayer.new()
	controls.layer = 50
	add_child(controls)
	var row := HBoxContainer.new()
	row.position = Vector2(20, 20)
	controls.add_child(row)
	skip_button = Button.new()
	skip_button.custom_minimum_size = Vector2(220, 64)
	skip_button.text = "Replay 3D scene"
	skip_button.pressed.connect(_on_cutscene_button)
	row.add_child(skip_button)
	controls.visible = false
	_connect_story()

func _connect_story() -> void:
	while not is_instance_valid(mission) or not is_instance_valid(hud):
		await get_tree().process_frame
		mission = get_tree().root.find_child("MissionController", true, false)
		hud = get_tree().root.find_child("MobileHUD", true, false)
	if not mission.is_connected("scene_shown", _show_scene):
		mission.connect("scene_shown", _show_scene)
	if not mission.is_connected("story_finished", _end_story):
		mission.connect("story_finished", _end_story)
	if not mission.is_connected("story_failed", _end_story):
		mission.connect("story_failed", _end_story)

func _on_cutscene_button() -> void:
	if is_instance_valid(overlay):
		_close_scene()
	else:
		_show_scene(last_scene)

func _end_story(_result = null) -> void:
	_close_scene()
	skip_button.get_parent().get_parent().visible = false

func _close_scene() -> void:
	if is_instance_valid(overlay):
		overlay.queue_free()
	overlay = null
	cast.clear()
	animal_cast.clear()
	skip_button.text = "Replay 3D scene"

func _show_scene(info: Dictionary) -> void:
	_close_scene()
	if not bool(GameManager.settings.get("view_3d", false)):
		skip_button.get_parent().get_parent().visible = false
		return
	last_scene = info.duplicate(true)
	var setting := String(info.get("setting", "jungle")).to_lower()
	scene_color = SCENE_COLORS.get(setting, SCENE_COLORS["jungle"])
	reduce_motion = bool(GameManager.settings.get("reduce_motion", true))
	elapsed = 0.0

	overlay = CanvasLayer.new()
	hud.view_vp.add_child(overlay)
	var container := SubViewportContainer.new()
	container.set_anchors_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	overlay.add_child(container)
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_2X
	container.add_child(viewport)
	stage = Node3D.new()
	viewport.add_child(stage)

	_build_environment()
	_build_ground()
	_build_forest()
	_build_setting_props(setting)
	_build_story_cast(info)

	camera = Camera3D.new()
	camera.fov = 58.0
	camera.position = Vector3(0, 4.0, 10.0)
	camera.look_at(Vector3(0, 1.1, -4.0))
	stage.add_child(camera)
	skip_button.text = "Skip 3D scene"
	skip_button.get_parent().get_parent().visible = true

func _build_environment() -> void:
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = scene_color.darkened(0.35)
	sky_material.sky_horizon_color = scene_color.lightened(0.18)
	sky_material.ground_horizon_color = scene_color
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = scene_color
	environment.fog_density = 0.008
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	stage.add_child(world_environment)
	var sunlight := DirectionalLight3D.new()
	sunlight.rotation_degrees = Vector3(-42, 28, 0)
	sunlight.light_energy = 0.35 if scene_color == SCENE_COLORS["storm"] else 1.2
	sunlight.shadow_enabled = true
	stage.add_child(sunlight)

func _mesh(mesh: Mesh, color: Color, position: Vector3, scale_value := Vector3.ONE) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	instance.material_override = material
	instance.position = position
	instance.scale = scale_value
	stage.add_child(instance)
	return instance

func _build_ground() -> void:
	var ground := PlaneMesh.new()
	ground.size = Vector2(100, 100)
	_mesh(ground, Color("49643a"), Vector3(0, -0.1, -20))

func _build_forest() -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.18
	trunk.bottom_radius = 0.32
	trunk.height = 4.0
	var leaves := SphereMesh.new()
	leaves.radius = 1.65
	leaves.height = 3.4
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(72):
		var x := rng.randf_range(-24.0, 24.0)
		var z := rng.randf_range(-38.0, 12.0)
		if absf(x) < 4.5:
			continue
		_mesh(trunk, Color("553923"), Vector3(x, 1.8, z), Vector3.ONE * rng.randf_range(0.8, 1.35))
		_mesh(leaves, Color("27633a").lightened(rng.randf_range(0.0, 0.18)), Vector3(x, 4.1, z), Vector3.ONE * rng.randf_range(0.85, 1.3))

func _build_setting_props(setting: String) -> void:
	if setting in ["river", "waterfall", "crystal_lake"]:
		var water := PlaneMesh.new()
		water.size = Vector2(18, 70)
		_mesh(water, Color("176b83"), Vector3(0, 0.02, -22))
	if setting in ["jungle", "bamboo_grove", "autumn_forest"]:
		var post := BoxMesh.new()
		post.size = Vector3(0.18, 1.4, 0.18)
		_mesh(post, Color("563b25"), Vector3(-4.2, 0.65, -5.5))
		var sign := BoxMesh.new()
		sign.size = Vector3(1.25, 0.45, 0.12)
		_mesh(sign, Color("c49a54"), Vector3(-3.7, 1.1, -5.5))
	if setting == "river":
		var plank := BoxMesh.new()
		plank.size = Vector3(5.2, 0.16, 0.48)
		for i in range(9):
			_mesh(plank, Color("806044"), Vector3(0, 0.32, -13.0 - i * 0.58))
		var rail := CylinderMesh.new()
		rail.top_radius = 0.045
		rail.bottom_radius = 0.045
		rail.height = 5.2
		for side in [-1.0, 1.0]:
			var rope := _mesh(rail, Color("a8895c"), Vector3(side * 2.4, 1.0, -15.3))
			rope.rotation_degrees.x = 90.0
	if setting == "waterfall":
		var cliff := BoxMesh.new()
		cliff.size = Vector3(30, 18, 3)
		_mesh(cliff, Color("4b4a48"), Vector3(0, 7, -37))
		var falling_water := PlaneMesh.new()
		falling_water.size = Vector2(9, 18)
		var fall := _mesh(falling_water, Color("70c7d8"), Vector3(0, 7, -35.2))
		fall.rotation_degrees.x = 90.0
	if setting in ["storm", "hut"]:
		var shelter := BoxMesh.new()
		shelter.size = Vector3(4, 2.8, 3.5)
		_mesh(shelter, Color("795333"), Vector3(9, 1.3, -8))
	if setting == "storm" and not reduce_motion:
		var rain := CPUParticles3D.new()
		var drop := BoxMesh.new()
		drop.size = Vector3(0.02, 0.42, 0.02)
		rain.mesh = drop
		rain.amount = 350
		rain.lifetime = 1.0
		rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		rain.emission_box_extents = Vector3(18, 1, 18)
		rain.direction = Vector3(0.1, -1, 0)
		rain.initial_velocity_min = 16.0
		rain.initial_velocity_max = 22.0
		rain.position = Vector3(0, 14, 0)
		stage.add_child(rain)

func _build_story_cast(info: Dictionary) -> void:
	var selected := String(GameManager.settings.get("avatar", "arjun")).to_lower()
	if selected.is_empty():
		selected = "arjun"
	var ids: Array[String] = [selected]
	# Keep the special companion beside Kuldeep in every cutscene, not only
	# when the scene happens to mention her by name.
	if selected == "kuldeep":
		ids.append("niharika")
	var scene_text := String(info.get("text", "")).to_lower()
	scene_text += " " + String(info.get("female_line", "")).to_lower()
	scene_text += " " + String(info.get("male_line", "")).to_lower()
	var story_people := [
		["kavya", "kavya"], ["tara", "tara"], ["mr. dev", "dev_elder"],
		["mr dev", "dev_elder"], ["veer", "veer"], ["mr. rao", "rao"],
		["mr rao", "rao"], ["sita", "sita"], ["sanya", "sanya"], ["leela", "leela"]
	]
	for person in story_people:
		var person_name := String(person[0])
		var avatar_id := String(person[1])
		if scene_text.contains(person_name) and not ids.has(avatar_id) and ids.size() < 4:
			ids.append(avatar_id)

	for i in range(ids.size()):
		var ranger := ProceduralRanger.new()
		stage.add_child(ranger)
		ranger.build(ids[i])
		if i == 0:
			ranger.position = Vector3(-1.8, 0, -3.8)
			var name_label := Label3D.new()
			name_label.text = GameManager.get_player_name()
			name_label.font_size = 40
			name_label.pixel_size = 0.006
			name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			name_label.position = Vector3(0, 2.35, 0)
			ranger.add_child(name_label)
		else:
			ranger.position = Vector3(1.5 + float(i - 1) * 1.7, 0, -5.2 - float(i % 2) * 1.0)
		if scene_text.contains("storm") or scene_text.contains("danger") or scene_text.contains("worried"):
			ranger.set_expression("worried")
		elif scene_text.contains("rainbow") or scene_text.contains("cheer"):
			ranger.set_expression("happy")
		else:
			ranger.set_expression("focused" if i == 0 else "curious")
		cast.append(ranger)

	# Aira is Kavya's assigned companion. She appears beside Kavya in every
	# enabled story cutscene, while other members remain free to choose no animal.
	var animal_id := String(GameManager.settings.get("animal_companion", ""))
	if animal_id == "aira":
		var aira := load("res://scripts/AnimalCompanion.gd").new() as Node3D
		aira.call("build_aira")
		aira.position = Vector3(-0.25, 0.0, -2.65)
		aira.scale = Vector3(0.82, 0.82, 0.82)
		stage.add_child(aira)
		animal_cast.append(aira)

	if animal_id == "kavyanshu_german_shepherd":
		var dog := load("res://scripts/GermanShepherdCompanion.gd").new() as Node3D
		dog.call("build_companion")
		dog.position = Vector3(-0.65, 0.0, -2.8)
		dog.scale = Vector3(0.82, 0.82, 0.82)
		stage.add_child(dog)
		animal_cast.append(dog)
	elif animal_id not in ["", "aira"]:
		var companion := load("res://scripts/AnimalCompanion.gd").new() as Node3D
		companion.call("build_companion", animal_id)
		companion.position = Vector3(-0.55, 0.0, -2.8)
		companion.scale = Vector3(0.62, 0.62, 0.62)
		stage.add_child(companion)
		animal_cast.append(companion)

func _process(delta: float) -> void:
	if not is_instance_valid(overlay):
		return
	elapsed += delta
	for ranger in cast:
		if is_instance_valid(ranger):
			ranger.call("animate", delta, not reduce_motion, false)
			if not reduce_motion:
				ranger.position.z += delta * 0.18
	for companion in animal_cast:
		if is_instance_valid(companion):
			companion.call("animate", delta, not reduce_motion)
	if not reduce_motion:
		camera.position.x = sin(elapsed * 0.22) * 0.35
		camera.look_at(Vector3(0, 1.1, -4.0))
	if elapsed >= SCENE_SECONDS:
		_close_scene()
