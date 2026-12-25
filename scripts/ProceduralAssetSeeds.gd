class_name ProceduralAssetSeeds
extends RefCounted
## Lightweight deterministic seed bank for procedural world assets.
## The 256 seed slots are calculated on demand; no texture, mesh or data pack is added.

const SEED_COUNT := 256
const SEED_NAMESPACE := "JungleGuardian.ProceduralAssets.v1"

static func seed_at(index: int) -> int:
	var slot := posmod(index, SEED_COUNT)
	var value := hash(SEED_NAMESPACE + ".slot." + str(slot))
	return value if value != 0 else 1

static func seed_for(setting_name: String, scene_id: String, channel: String = "world") -> int:
	var context := "%s|%s|%s" % [setting_name, scene_id, channel]
	var slot := posmod(hash(context), SEED_COUNT)
	return seed_for_slot(setting_name, scene_id, slot, channel)

static func seed_for_slot(setting_name: String, scene_id: String, slot: int, channel: String = "world") -> int:
	var selected_slot := posmod(slot, SEED_COUNT)
	var context := "%s|%s|%s|%03d" % [setting_name, scene_id, channel, selected_slot]
	var value := hash(SEED_NAMESPACE + "." + context)
	return value if value != 0 else 1

static func get_seed_count() -> int:
	return SEED_COUNT
