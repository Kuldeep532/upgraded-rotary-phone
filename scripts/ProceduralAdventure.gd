class_name ProceduralAdventure
extends RefCounted
## Builds a fresh, repeatable NIGHTRIFT operation from the current world region.

const MissionScenarioLibrary = preload("res://scripts/MissionScenarioLibrary.gd")
const WorldExpansionLibrary = preload("res://scripts/WorldExpansionLibrary.gd")


static func _make_solo_variant(generated: Dictionary) -> Dictionary:
	# Preserve the full mission catalogue and all authored objectives. Solo mode
	# changes the party guidance only; it must never delete rescue or action content.
	var solo_mission := generated.duplicate(true)
	solo_mission["solo_mode"] = true
	solo_mission["party_mode"] = "solo"
	solo_mission["recommended_party_size"] = 1
	solo_mission["team_required"] = false
	return solo_mission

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
	var mission_sequence := GameManager.survival_runs + 1
	var generated: Dictionary = EndlessWorldDirector.create_mission(region, mission_sequence, GameManager.get_player_name())
	var mission_data: Dictionary = _make_solo_variant(generated) if solo_mode else generated.duplicate(true)
	mission_data = MissionScenarioLibrary.apply_to_mission(mission_data, region, mission_sequence)
	mission_data["solo_mode"] = solo_mode
	mission_data["party_mode"] = "solo" if solo_mode else "team"
	mission_data["recommended_party_size"] = 1 if solo_mode else 4
	mission_data["world_expansion"] = WorldExpansionLibrary.world_pack(int(region.get("seed", seed_value)), region, mission_sequence)
	return mission_data


