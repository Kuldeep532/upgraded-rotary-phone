class_name CinematicBeatDirector
extends Node3D
## Lightweight 3D consequence beats. Uses generated primitives, no external assets.

var _active_beat: Node3D

func play(event: Dictionary, world_position: Vector3) -> void:
	if event.is_empty():
		return
	if is_instance_valid(_active_beat):
		_active_beat.queue_free()
	var event_id := String(event.get("id", "cinematic_objective_success"))
	var title := "OBJECTIVE COMPLETE"
	var accent := Color(0.3, 0.82, 0.62)
	match event_id:
		"wildlife_consequence":
			title = "WILDLIFE CONSEQUENCE"
			accent = Color(0.82, 0.68, 0.38)
		"river_food_choice":
			title = "RIVER LIFE • YOUR CHOICE"
			accent = Color(0.25, 0.72, 0.92)
		"city_reckless_consequence":
			title = "THE CITY RESPONDS"
			accent = Color(0.92, 0.38, 0.28)
		"temple_respect_moment":
			title = "RESPECT THE SANCTUARY"
			accent = Color(0.94, 0.72, 0.32)
	var beat := Node3D.new()
	beat.name = "CinematicBeat"
	beat.position = world_position + Vector3(0.0, 0.0, -4.0)
	add_child(beat)
	_active_beat = beat
	var platform := CylinderMesh.new()
	platform.top_radius = 1.45
	platform.bottom_radius = 1.65
	platform.height = 0.12
	_add_prop(beat, platform, accent.darkened(0.35), Vector3(0.0, 0.12, 0.0))
	var focus := SphereMesh.new()
	focus.radius = 0.48
	focus.height = 0.9
	_add_prop(beat, focus, accent, Vector3(0.0, 1.05, 0.0))
	if event_id == "river_food_choice":
		var fish_body := SphereMesh.new()
		fish_body.radius = 0.52
		fish_body.height = 0.38
		var fish := _add_prop(beat, fish_body, Color(0.48, 0.72, 0.82), Vector3(0.0, 0.78, 0.0))
		fish.scale = Vector3(1.55, 0.72, 0.72)
		var tail := BoxMesh.new()
		tail.size = Vector3(0.42, 0.08, 0.3)
		_add_prop(beat, tail, Color(0.32, 0.56, 0.68), Vector3(-0.76, 0.78, 0.0))
	elif event_id == "wildlife_consequence":
		var leaf_ring := TorusMesh.new()
		leaf_ring.inner_radius = 0.72
		leaf_ring.outer_radius = 0.9
		_add_prop(beat, leaf_ring, Color(0.32, 0.62, 0.3), Vector3(0.0, 0.28, 0.0))
	elif event_id == "city_reckless_consequence":
		var warning_beacon := BoxMesh.new()
		warning_beacon.size = Vector3(1.4, 0.22, 0.22)
		_add_prop(beat, warning_beacon, accent, Vector3(0.0, 1.75, 0.0))
	var caption := Label3D.new()
	caption.name = "CinematicCaption"
	caption.text = title
	caption.font_size = 34
	caption.outline_size = 9
	caption.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	caption.no_depth_test = true
	caption.position = Vector3(0.0, 2.35, 0.0)
	beat.add_child(caption)
	beat.scale = Vector3(0.18, 0.18, 0.18)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(beat, "scale", Vector3.ONE, 0.42)
	tween.tween_interval(clampf(float(event.get("duration", 3.5)), 2.0, 6.0))
	tween.tween_property(beat, "scale", Vector3(0.08, 0.08, 0.08), 0.35)
	tween.tween_callback(Callable(beat, "queue_free"))

func _add_prop(parent: Node3D, mesh: Mesh, colour: Color, at: Vector3) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.emission_enabled = true
	material.emission = colour * 0.28
	material.roughness = 0.42
	item.material_override = material
	item.position = at
	parent.add_child(item)
	return item