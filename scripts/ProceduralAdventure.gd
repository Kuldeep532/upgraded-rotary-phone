class_name ProceduralAdventure
extends RefCounted
## Builds a fresh endless mission from randomized wildlife-survival and wildlife-rescue story patterns.
## Procedural adventures remain a separate mode from the unified authored main campaign.

static func create(seed_value: int = 0, region_data: Dictionary = {}, solo_mode: bool = true) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	if seed_value == 0:
		rng.randomize()
	else:
		rng.seed = seed_value
	# Every new operation is based on the actual region the player is exploring.
	# A fresh region is generated only when the player starts without an active region.
	var region: Dictionary = region_data.duplicate(true)
	if region.is_empty():
		var region_seed := rng.randi()
		var region_x := rng.randi_range(-1000000, 1000000)
		var region_z := rng.randi_range(-1000000, 1000000)
		region = EndlessWorldDirector.region_for(region_seed, region_x, region_z)
	var mission_sequence := GameManager.server_campaign_mission_index if GameManager.server_campaign_mission_index > 0 else GameManager.survival_runs + 1
	var generated: Dictionary = EndlessWorldDirector.create_mission(region, mission_sequence, GameManager.get_player_name())
	var mission_data: Dictionary = _make_solo_variant(generated) if solo_mode else generated
	# Rotate required travel styles across generated operations. Every method is
	# completed in the world before the mission decision can be accepted.
	var travel_modes := ["walk", "vehicle", "aircraft"]
	if String(GameManager.settings.get("account_mode", "guest")).to_lower() == "online":
		travel_modes = ["walk", "vehicle", "teleport", "aircraft"]
	var travel_mode := String(travel_modes[posmod(mission_sequence - 1, travel_modes.size())])
	mission_data["travel_mode"] = travel_mode
	var mission_scenes: Array = mission_data.get("scenes", [])
	if not mission_scenes.is_empty():
		mission_scenes[0]["travel_mode"] = travel_mode
		var travel_guidance := {
			"walk": "Walk to the gold mission marker.",
			"vehicle": "Board a ranger vehicle and drive to the gold mission marker.",
			"teleport": "Use your authorised Guardian teleport to reach the gold landing marker.",
			"aircraft": "Take the rescue aircraft to the gold landing marker."
		}
		mission_scenes[0]["objective"] = String(mission_scenes[0].get("objective", "Reach the field marker.")) + " " + String(travel_guidance.get(travel_mode, "Walk to the gold mission marker."))
		mission_data["scenes"] = mission_scenes
	return mission_data


static func append_to_story(story: Dictionary) -> Dictionary:
	# Keep the authored campaign intact. Procedural operations remain available
	# through the separate endless-adventure entry point, not mixed into the main plot.
	return story.duplicate(true)
