class_name KorbaRiverLandmark
extends RefCounted
## One persistent, owner-protected final 48-floor landmark on a fictional island
## in the Hasdeo-inspired river corridor of the Korba city world.

const KORBA_CITY_LATITUDE := 22.3595
const KORBA_CITY_LONGITUDE := 82.7501
const FLOOR_COUNT := 48
const PURCHASE_PRICE_CREDITS := 8_320_000_000_000_000_000
const MAX_ACTIVE_FLOOR_BANDS := 1
const VISUAL_HEIGHT := 144.0
const VISIBLE_FLOOR_BANDS := 48

static func can_access(owner_role: String) -> bool:
	return owner_role == "queen_owner"


static func floor_template_for(floor_index: int, seed_value: int = 1) -> Dictionary:
	var floor_number := clampi(floor_index, 1, FLOOR_COUNT)
	var zones := ["grand_lobby","executive_residence","indoor_garden","private_gallery","sky_lounge","observation_deck","world_command_centre","research_atrium","wellness_garden","sky_marina"]
	return {
		"floor": floor_number,
		"zone": String(zones[posmod(floor_number - 1, zones.size())]),
		"layout_template": "global_royal_floor_template_v2",
		"layout": ProceduralBuildingFurnisher.generate_tower_floor_layout(floor_number, 18.0, 18.0, seed_value + floor_number),
		"streaming_window": MAX_ACTIVE_FLOOR_BANDS
	}

static func build(parent: Node3D, world_position: Vector3 = Vector3(75.0, 0.0, 0.0), seed_value: int = 1) -> Dictionary:
	var existing := parent.get_node_or_null("KorbaRiverLandmark")
	if existing != null:
		return {
			"position": existing.position + Vector3(0.0, VISUAL_HEIGHT * 0.5, 0.0),
			"entrance": existing.position + Vector3(28.0, 0.0, 0.0),
			"radius": 27.0,
			"name": "Niharika Royal Crown Estate",
			"building_type": "hasdeo_royal_estate",
			"floors": FLOOR_COUNT,
			"purchase_price_credits": PURCHASE_PRICE_CREDITS,
			"purchase_currency_label": "game credits",
			"wealth_tier": "richest_property_in_game",
			"purchase_required": false,
			"max_active_floor_bands": MAX_ACTIVE_FLOOR_BANDS,
			"owner_roles": ["queen_owner"],
			"owner_display": "Niharika · Main Queen (Kuldeep profile companion)",
			"owner_profile_link": "kuldeep",
			"owner_character_id": "niharika",
			"owner_character_display": "Niharika",
			"ownership_type": "exclusive_queen_property",
			"purchase_available": false,
			"queen_only_access": true,
			"unique_landmark": true,
			"floor_streaming_required": true,
			"interior_template": "luxury_floor_shared_v1",
			"floor_template_preview": floor_template_for(1, 1),
			"floor_zone_cycle": ["grand_lobby","executive_residence","indoor_garden","private_gallery","sky_lounge","observation_deck","world_command_centre","research_atrium","wellness_garden","sky_marina"],
			"final_building_state": true
		}

	var root := Node3D.new()
	root.name = "KorbaRiverLandmark"
	root.position = world_position
	parent.add_child(root)

	# North-south water corridor inspired by the Hasdeo River through Korba.
	_add_box(root, Vector3(86.0, 0.45, 250.0), Color(0.035, 0.28, 0.39), Vector3.ZERO)
	_add_box(root, Vector3(82.0, 0.18, 246.0), Color(0.04, 0.39, 0.51, 0.78), Vector3(0.0, 0.32, 0.0))

	# A single landscaped island, raised above the water, holds the landmark.
	var island_mesh := CylinderMesh.new()
	island_mesh.top_radius = 24.0
	island_mesh.bottom_radius = 27.0
	island_mesh.height = 2.0
	island_mesh.radial_segments = 48
	_add(root, island_mesh, Color(0.22, 0.38, 0.22), Vector3(0.0, 1.0, 0.0))
	var island_walk := CylinderMesh.new()
	island_walk.top_radius = 19.0
	island_walk.bottom_radius = 19.0
	island_walk.height = 0.35
	island_walk.radial_segments = 48
	_add(root, island_walk, Color(0.43, 0.39, 0.29), Vector3(0.0, 2.08, 0.0))

	# One bridge connects the east bank to the island entrance.
	_add_box(root, Vector3(34.0, 0.7, 5.5), Color(0.32, 0.36, 0.37), Vector3(29.0, 1.05, 0.0))
	for side in [-1.0, 1.0]:
		_add_box(root, Vector3(34.0, 0.22, 0.22), Color(0.72, 0.66, 0.48), Vector3(29.0, 1.62, side * 2.55))
		for post_index in range(5):
			_add_box(root, Vector3(0.28, 1.0, 0.28), Color(0.45, 0.49, 0.48), Vector3(14.0 + float(post_index) * 7.5, 1.95, side * 2.55))

	# Five visible floors keep the landmark readable and practical for mobile play.
	var tower_base := Vector3(0.0, 2.25, 0.0)
	_add_box(root, Vector3(21.0, VISUAL_HEIGHT, 21.0), Color(0.19, 0.29, 0.39), tower_base + Vector3(0.0, VISUAL_HEIGHT * 0.5, 0.0))
	for band_index in range(VISIBLE_FLOOR_BANDS):
		var y := 5.0 + float(band_index) * (VISUAL_HEIGHT / float(VISIBLE_FLOOR_BANDS))
		_add_box(root, Vector3(22.4, 0.85, 22.4), Color(0.34, 0.52, 0.61), Vector3(0.0, y, 0.0))
		_add_box(root, Vector3(23.2, 0.22, 23.2), Color(0.68, 0.62, 0.43), Vector3(0.0, y + 0.48, 0.0))
	for side in [-1.0, 1.0]:
		_add_box(root, Vector3(0.75, VISUAL_HEIGHT, 0.75), Color(0.68, 0.62, 0.43), Vector3(side * 9.2, VISUAL_HEIGHT * 0.5 + 2.25, side * 9.2))
	_add_box(root, Vector3(26.0, 2.0, 26.0), Color(0.12, 0.21, 0.29), Vector3(0.0, VISUAL_HEIGHT + 3.2, 0.0))
	_add_box(root, Vector3(15.0, 8.0, 15.0), Color(0.35, 0.58, 0.68), Vector3(0.0, VISUAL_HEIGHT + 8.0, 0.0))

	var crown := SphereMesh.new()
	crown.radius = 5.5
	crown.height = 8.0
	_add(root, crown, Color(0.8, 0.69, 0.42), Vector3(0.0, VISUAL_HEIGHT + 15.0, 0.0))

	var title := Label3D.new()
	title.text = "NIHARIKA ROYAL CROWN ESTATE  |  48 FLOORS"
	title.font_size = 40
	title.outline_size = 8
	title.position = Vector3(0.0, VISUAL_HEIGHT + 23.0, 0.0)
	root.add_child(title)
	var owner_sign := Label3D.new()
	owner_sign.text = "NIHARIKA  |  THE MAIN QUEEN"
	owner_sign.font_size = 24
	owner_sign.outline_size = 6
	owner_sign.position = Vector3(0.0, 5.0, -15.0)
	root.add_child(owner_sign)

	# Sparse trees and lamps make the island readable without heavy model assets.
	for index in range(8):
		var angle := TAU * float(index) / 8.0
		var tree_position := Vector3(cos(angle) * 16.0, 2.4, sin(angle) * 16.0)
		var trunk := CylinderMesh.new()
		trunk.top_radius = 0.18
		trunk.bottom_radius = 0.28
		trunk.height = 2.6
		_add(root, trunk, Color(0.28, 0.18, 0.11), tree_position + Vector3(0.0, 1.3, 0.0))
		var leaves := SphereMesh.new()
		leaves.radius = 1.5
		leaves.height = 2.0
		_add(root, leaves, Color(0.18, 0.39, 0.2), tree_position + Vector3(0.0, 3.0, 0.0))

	return {
		"position": world_position + Vector3(0.0, VISUAL_HEIGHT * 0.5, 0.0),
		"entrance": world_position + Vector3(47.0, 0.0, 0.0),
		"radius": 27.0,
		"width": 46.0,
		"depth": 46.0,
		"height": VISUAL_HEIGHT,
		"name": "Niharika Royal Crown Estate",
		"building_type": "hasdeo_royal_estate",
		"floors": FLOOR_COUNT,
		"purchase_price_credits": PURCHASE_PRICE_CREDITS,
		"purchase_currency_label": "game credits",
		"wealth_tier": "richest_property_in_game",
		"purchase_required": true,
		"max_active_floor_bands": MAX_ACTIVE_FLOOR_BANDS,
		"luxury_features": ["queen-exclusive royal residence","private river island","royal entrance bridge","premium sky lounge","landscaped gardens","private marina access","executive residence","panoramic observation deck"],
		"unique_landmark": true,
		"owner_display": "Niharika · Main Queen (Kuldeep profile companion)",
		"owner_roles": ["queen_owner"],
		"public_ownership_transfer": false,
		"owner_profile_link": "kuldeep",
		"owner_character_id": "niharika",
		"owner_character_display": "Niharika",
		"ownership_type": "exclusive_queen_property",
		"purchase_available": false,
		"queen_only_access": true,
		"public_entry": false,
		"latitude": KORBA_CITY_LATITUDE,
		"longitude": KORBA_CITY_LONGITUDE,
		"river": "Hasdeo",
		"floor_streaming_required": true,
		"interior_template": "global_royal_floor_template_v2",
		"floor_template_preview": floor_template_for(1, seed_value),
		"floor_profile_preview": ProceduralBuildingFurnisher.tower_floor_profile(1),
		"stream_window_size": 1,
		"playable_floor_count": FLOOR_COUNT,
		"floor_zone_cycle": ["grand_lobby","executive_residence","indoor_garden","private_gallery","sky_lounge","observation_deck","world_command_centre","research_atrium","wellness_garden","sky_marina"],
		"floor_layout_template": "shared_royal_floor_layout",
		"final_building_state": true,
		"seed": seed_value
	}

static func _add_box(parent: Node3D, size: Vector3, colour: Color, position: Vector3) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add(parent, mesh, colour, position)

static func _add(parent: Node3D, mesh: Mesh, colour: Color, position: Vector3) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.68
	material.metallic = 0.12
	item.material_override = material
	item.position = position
	parent.add_child(item)
	return item
