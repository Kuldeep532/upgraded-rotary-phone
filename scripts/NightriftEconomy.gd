class_name NightriftEconomy
extends RefCounted
## Lightweight, offline-first economy rules for NIGHTRIFT.
## World resources are generated as data; only nearby trees need visible 3D props.

const CURRENCY_NAME := "NIGHTRIFT Credits"
const CARD_NAME := "NIGHTRIFT Debit Card"
const TOTAL_CASH_SUPPLY: int = 8_320_000_000_000_000_000
const MAX_PROFILE_LIQUID_WEALTH: int = 1_000_000_000_000_000
const STARTING_WALLET_CASH: int = 1500
const STARTING_BANK_BALANCE: int = 0
const SMALL_MISSION_REWARD: int = 120
const LARGE_MISSION_REWARD: int = 650
const CITY_ENTRY_FEE: int = 80
const BUILDING_TASK_REWARD: int = 120
const RECOVERY_TASK_REWARD: int = 180
const SUPPLY_COLLECTION_REWARD: int = 140

# One compact, shared catalogue for practical field supplies only.
const SHOP_CATALOG := {
	"first_aid_kit": {"name":"First Aid Kit","price":240,"category":"Medical","description":"Restores up to 45 health points when you are injured.","use":"heal","amount":45},
	"bandage_roll": {"name":"Bandage Roll","price":90,"category":"Medical","description":"A compact medical roll that restores 18 health points.","use":"heal","amount":18},
	"medical_case": {"name":"Field Medical Case","price":420,"category":"Medical","description":"A larger medical case that restores up to 70 health points.","use":"heal","amount":70},
	"water_bottle": {"name":"Water Bottle","price":45,"category":"Water","description":"Restores 35 points of thirst.","use":"hydrate","amount":35},
	"water_flask": {"name":"Insulated Water Flask","price":95,"category":"Water","description":"Restores 65 points of thirst.","use":"hydrate","amount":65},
	"purification_tablets": {"name":"Water Purification Tablets","price":110,"category":"Water Treatment","description":"Prepare safer collected water and restore a little hydration.","use":"purify","amount":10},
	"food_pack": {"name":"Food Pack","price":65,"category":"Food","description":"Restores 35 points of hunger.","use":"feed","amount":35},
	"trail_ration": {"name":"Trail Ration","price":105,"category":"Food","description":"A compact meal that restores 55 points of hunger.","use":"feed","amount":55},
	"energy_snack": {"name":"Energy Snack","price":55,"category":"Food","description":"A quick snack that restores 22 points of hunger.","use":"feed","amount":22},
	"coconut": {"name":"Coconut","price":35,"category":"Food and Water","description":"Provides food and a small hydration boost.","use":"coconut","amount":20},
	"repair_kit": {"name":"Repair Kit","price":180,"category":"Vehicle Equipment","description":"Repairs one damaged vehicle at the city Vehicle Workshop.","use":"vehicle_repair","amount":40},
	"field_tool": {"name":"Multi-purpose Field Tool","price":160,"category":"Tools","description":"Prepares a reusable tool for compatible gathering and repair tasks.","use":"tool","amount":1},
	"campfire_starter": {"name":"Safe Campfire Starter","price":85,"category":"Camp Equipment","description":"Prepares a controlled campfire at a marked safe camp.","use":"fire","amount":1},
	"firewood_bundle": {"name":"Firewood Bundle","price":40,"category":"Camp Equipment","description":"Adds one bundle of firewood to camp supplies.","use":"fire_fuel","amount":1},
	"warm_blanket": {"name":"Thermal Blanket","price":125,"category":"Weather Protection","description":"Restores warmth during cold-weather operations.","use":"warm","amount":35},
	"rest_kit": {"name":"Rest and Recovery Kit","price":190,"category":"Camp Equipment","description":"Prepares a safe rest and restores health and warmth.","use":"rest","amount":25},
	"emergency_shelter": {"name":"Emergency Shelter Kit","price":260,"category":"Shelter","description":"Prepares a field shelter and restores warmth.","use":"shelter","amount":40},
	"signal_flare": {"name":"Rescue Signal Flare","price":145,"category":"Rescue Equipment","description":"Adds an emergency signal charge for rescue coordination.","use":"signal","amount":1},
	"emergency_radio": {"name":"Emergency Radio","price":310,"category":"Communication","description":"Prepares a radio for emergency communication.","use":"radio","amount":1},
	"radio_battery": {"name":"Radio Battery","price":75,"category":"Communication","description":"Recharges your field radio.","use":"recharge","amount":50},
	"rescue_rope": {"name":"Rescue Rope","price":210,"category":"Rescue Equipment","description":"Prepares a rope for a marked rescue interaction.","use":"rescue","amount":1},
	"headlamp": {"name":"Headlamp","price":175,"category":"Lighting","description":"Prepares a hands-free light for dark routes.","use":"light","amount":1},
	"light_battery": {"name":"Headlamp Battery","price":65,"category":"Lighting","description":"Recharges your field light.","use":"recharge_light","amount":50},
	"navigation_compass": {"name":"Navigation Compass","price":135,"category":"Navigation","description":"Prepares local route guidance for exploration.","use":"navigation","amount":1},
	"climbing_gear": {"name":"Climbing and Traversal Gear","price":285,"category":"Traversal","description":"Equips traversal gear for suitable marked routes.","use":"traversal","amount":1},
	"waterproof_bag": {"name":"Waterproof Storage Bag","price":155,"category":"Storage","description":"Protects carried supplies with waterproof storage.","use":"storage","amount":1},
	"binoculars": {"name":"Field Binoculars","price":195,"category":"Observation","description":"Prepares equipment for distant wildlife and route inspection.","use":"observe","amount":1},
	"field_notebook": {"name":"Field Notebook","price":45,"category":"Research","description":"Records discoveries and field observations.","use":"record","amount":1},
	"wildlife_guide": {"name":"Wildlife and Plant Guide","price":115,"category":"Research","description":"Helps identify plants and animal tracks.","use":"identify","amount":1},
	"camp_cookware": {"name":"Camp Cookware","price":120,"category":"Camp Equipment","description":"Prepares a cooking pot for food gathered at a suitable camp.","use":"cook","amount":1},
	"camp_utensils": {"name":"Camp Utensils","price":55,"category":"Camp Equipment","description":"Adds reusable utensils to your camp equipment.","use":"camp_tool","amount":1}
}
const SHOP_MAX_STACK_PER_ITEM := 99

static func shop_catalog() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for item_id in SHOP_CATALOG:
		var item: Dictionary = SHOP_CATALOG[item_id].duplicate(true)
		item["id"] = String(item_id)
		items.append(item)
	return items

static func shop_item(item_id: String) -> Dictionary:
	var item: Variant = SHOP_CATALOG.get(item_id, {})
	return item.duplicate(true) if typeof(item) == TYPE_DICTIONARY else {}
const FOOD_TREES := [
	{"id":"apple_tree","name":"Apple tree","fruit":"Apple","nutrition":18,"water":2,"season":"all"},
	{"id":"banana_tree","name":"Banana tree","fruit":"Banana","nutrition":22,"water":3,"season":"all"},
	{"id":"orange_tree","name":"Orange tree","fruit":"Orange","nutrition":16,"water":5,"season":"all"},
	{"id":"mango_tree","name":"Mango tree","fruit":"Mango","nutrition":24,"water":2,"season":"warm"},
	{"id":"guava_tree","name":"Guava tree","fruit":"Guava","nutrition":20,"water":3,"season":"all"},
	{"id":"papaya_tree","name":"Papaya tree","fruit":"Papaya","nutrition":21,"water":4,"season":"warm"},
	{"id":"coconut_tree","name":"Coconut palm","fruit":"Coconut","nutrition":19,"water":14,"season":"all"},
	{"id":"jamun_tree","name":"Jamun tree","fruit":"Jamun","nutrition":17,"water":3,"season":"warm"},
	{"id":"wood_apple_tree","name":"Wood apple tree","fruit":"Wood apple","nutrition":15,"water":2,"season":"all"},
	{"id":"lemon_tree","name":"Lemon tree","fruit":"Lemon","nutrition":8,"water":7,"season":"all"}
]

# Lazy 1,000 x 1,000 stock template: 1,000 item slots per shop and
# 1,000 deterministic city variants. A slot is generated only when requested;
# no million-entry array is kept in memory.
const SHOP_STOCK_TEMPLATE_ID := "nightrift_city_stock_1000x1000_v1"
const SHOP_STOCK_SLOTS_PER_STORE := 1000
const SHOP_CITY_VARIANTS := 1000
const SHOP_STOCK_POOLS := {
	# Each building type displays a varied, purpose-matched selection from the usable catalogue.
	"hospital":["first_aid_kit","bandage_roll","medical_case","water_bottle","water_flask","rest_kit"],
	"clinic":["first_aid_kit","bandage_roll","medical_case","water_bottle","purification_tablets"],
	"pharmacy":["first_aid_kit","bandage_roll","medical_case","water_bottle","water_flask","purification_tablets"],
	"shop":["food_pack","trail_ration","energy_snack","water_bottle","water_flask","navigation_compass","field_notebook","camp_utensils","warm_blanket"],
	"market":["food_pack","trail_ration","energy_snack","coconut","water_bottle","water_flask","firewood_bundle","camp_cookware"],
	"restaurant":["food_pack","trail_ration","energy_snack","coconut","water_bottle","camp_cookware","camp_utensils"],
	"bakery":["food_pack","trail_ration","energy_snack","water_bottle","warm_blanket"],
	"workshop":["repair_kit","field_tool","water_bottle","radio_battery","light_battery","climbing_gear"],
	"warehouse":["repair_kit","field_tool","waterproof_bag","emergency_shelter","rescue_rope","firewood_bundle"],
	"fire":["first_aid_kit","signal_flare","emergency_radio","rescue_rope","headlamp","water_bottle","emergency_shelter"],
	"police":["first_aid_kit","signal_flare","emergency_radio","binoculars","navigation_compass","water_bottle"],
	"ranger_lodge":["first_aid_kit","water_bottle","trail_ration","navigation_compass","binoculars","wildlife_guide","field_notebook","rescue_rope","headlamp","campfire_starter"],
	"transport":["water_bottle","food_pack","repair_kit","navigation_compass","radio_battery","headlamp"],
	"fuel_station":["repair_kit","water_bottle","radio_battery","light_battery","trail_ration"],
	"water_treatment":["water_bottle","water_flask","purification_tablets","first_aid_kit"],
	"emergency_shelter":["first_aid_kit","water_bottle","food_pack","warm_blanket","emergency_shelter","campfire_starter","firewood_bundle","signal_flare"]
}

static func shop_stock_item(building_type: String, city_seed: int, slot_index: int) -> Dictionary:
	var kind := building_type.strip_edges().to_lower()
	var pool: Array = SHOP_STOCK_POOLS.get(kind, SHOP_STOCK_POOLS.get("shop", []))
	if pool.is_empty() or slot_index < 0 or slot_index >= SHOP_STOCK_SLOTS_PER_STORE:
		return {}
	var variant := posmod(city_seed, SHOP_CITY_VARIANTS)
	var slot_seed := absi(hash("%s|%d|%d|%s" % [SHOP_STOCK_TEMPLATE_ID, variant, slot_index, kind]))
	var item_id := String(pool[slot_seed % pool.size()])
	var base := shop_item(item_id)
	if base.is_empty():
		var readable_name := item_id.replace("_", " ").capitalize()
		base = {"id":item_id,"name":readable_name,"category":kind,"price":0,"description":"Purpose-matched building stock for existing city missions and services.","use":"display_only"}
	base["stock_slot"] = slot_index
	base["city_variant"] = variant
	base["quantity"] = 1 + int(slot_seed % 8)
	base["template_id"] = SHOP_STOCK_TEMPLATE_ID
	return base


static func generated_shop_stock(building_type: String, city_seed: int, start_slot: int = 0, count: int = 12) -> Array[Dictionary]:
	var stock: Array[Dictionary] = []
	var safe_start := clampi(start_slot, 0, SHOP_STOCK_SLOTS_PER_STORE)
	var safe_count := clampi(count, 0, SHOP_STOCK_SLOTS_PER_STORE - safe_start)
	for slot in range(safe_start, safe_start + safe_count):
		var entry := shop_stock_item(building_type, city_seed, slot)
		if not entry.is_empty():
			stock.append(entry)
	return stock


static func mission_reward(mission: Dictionary) -> int:
	var size := String(mission.get("size", mission.get("difficulty", "small"))).to_lower()
	var base := LARGE_MISSION_REWARD if size in ["large", "major", "hard", "elite", "high"] else SMALL_MISSION_REWARD
	var score := maxi(0, int(mission.get("score", 0)))
	var quality_bonus := mini(250, maxi(0, int(score * 2)))
	return base + quality_bonus

static func generated_forest_food(region_seed: int, tree_count: int = 1200) -> Array[Dictionary]:
	var resources: Array[Dictionary] = []
	var count := clampi(tree_count, 100, 10000)
	for index in range(count):
		var tree: Dictionary = FOOD_TREES[abs(hash("%d:%d" % [region_seed, index])) % FOOD_TREES.size()].duplicate(true)
		tree["resource_id"] = "%d:%d" % [region_seed, index]
		tree["harvest_units"] = 2 + abs(hash("harvest:%d:%d" % [region_seed, index])) % 7
		resources.append(tree)
	return resources

static func card_details(account_suffix: String) -> Dictionary:
	var digits := account_suffix.right(4).pad_zeros(4)
	return {"name": CARD_NAME, "network_label":"NIGHTRIFT", "last_four":digits, "type":"Debit", "currency":CURRENCY_NAME}


# Mission-aware supply planning. The map stores only a compact seed and nearby
# shop records; stock is generated on demand instead of allocating huge catalogues.
const MISSION_SUPPLY_RULES := {
	"rescue": ["first_aid_kit", "rescue_rope", "water_bottle", "signal_flare"],
	"search": ["navigation_compass", "headlamp", "water_bottle", "field_notebook"],
	"vehicle": ["repair_kit", "water_bottle", "trail_ration"],
	"motorcycle": ["repair_kit", "water_bottle", "trail_ration"],
	"boat": ["waterproof_bag", "water_bottle", "signal_flare", "repair_kit"],
	"airlift": ["first_aid_kit", "emergency_radio", "signal_flare"],
	"swimming": ["waterproof_bag", "water_flask", "first_aid_kit"],
	"water": ["water_flask", "purification_tablets", "waterproof_bag"],
	"snow": ["warm_blanket", "emergency_shelter", "trail_ration", "water_flask"],
	"survival": ["food_pack", "water_flask", "first_aid_kit", "warm_blanket"],
	"repair": ["field_tool", "repair_kit", "radio_battery"],
	"construction": ["field_tool", "emergency_shelter", "firewood_bundle"],
	"evacuation": ["emergency_radio", "signal_flare", "first_aid_kit", "water_bottle"],
	"delivery": ["water_bottle", "trail_ration", "repair_kit"],
	"observation": ["binoculars", "field_notebook", "navigation_compass"],
	"wildlife": ["binoculars", "wildlife_guide", "field_notebook"],
	"plant": ["wildlife_guide", "field_notebook", "water_bottle"],
	"cave": ["headlamp", "light_battery", "navigation_compass", "rescue_rope"],
	"storm": ["emergency_radio", "headlamp", "emergency_shelter", "first_aid_kit"],
	"engineering": ["field_tool", "repair_kit", "radio_battery"],
	"teleport": ["first_aid_kit", "water_bottle", "rescue_rope"],
	"extraction": ["emergency_radio", "signal_flare", "water_bottle"]
}

const MISSION_SUPPLY_SHOP_TYPES := [
	"shop", "market", "pharmacy", "workshop", "warehouse",
	"ranger_lodge", "fuel_station", "fire", "police", "water_treatment"
]


static func mission_supply_requirements(mission: Dictionary) -> Array[String]:
	var family := String(mission.get("family", mission.get("type", mission.get("category", "general")))).to_lower()
	var action := String(mission.get("required_action", "")).to_lower()
	var searchable := "%s %s %s %s" % [
		family,
		action,
		String(mission.get("title", "")),
		String(mission.get("description", mission.get("briefing", "")))
	]
	var required: Array[String] = []
	for key in MISSION_SUPPLY_RULES:
		if family == key or searchable.contains(key):
			for item_id in MISSION_SUPPLY_RULES[key]:
				if not required.has(item_id):
					required.append(item_id)
	if required.is_empty():
		if action in ["rescue", "medical"]:
			required = ["first_aid_kit", "water_bottle", "rescue_rope"]
		elif action in ["repair", "construction"]:
			required = ["field_tool", "repair_kit"]
		elif action in ["vehicle", "delivery"]:
			required = ["repair_kit", "water_bottle", "trail_ration"]
		elif action in ["swim", "water"]:
			required = ["water_flask", "waterproof_bag"]
		else:
			required = ["water_bottle", "food_pack", "first_aid_kit"]
	return required


static func mission_supply_network(mission: Dictionary, mission_seed: int, mission_position: Vector2 = Vector2.ZERO, shop_count: int = 4) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(hash("nightrift-mission-supply-v1|%d" % mission_seed))
	var required := mission_supply_requirements(mission)
	var count := clampi(shop_count, 2, 8)
	var shops: Array[Dictionary] = []
	var assigned: Dictionary = {}
	for index in range(count):
		var shop_type := MISSION_SUPPLY_SHOP_TYPES[rng.randi_range(0, MISSION_SUPPLY_SHOP_TYPES.size() - 1)]
		var angle := TAU * float(index) / float(count) + rng.randf_range(-0.22, 0.22)
		var distance := 90.0 + float(index) * 115.0 + rng.randf_range(0.0, 35.0)
		var shop_position := mission_position + Vector2(cos(angle), sin(angle)) * distance
		var stock: Array[Dictionary] = []
		var shop_id := "mission_%d_shop_%d" % [mission_seed, index]
		shops.append({
			"id": shop_id,
			"building_type": shop_type,
			"position": shop_position,
			"distance_to_mission": snappedf(distance, 0.1),
			"stock": stock
		})
		assigned[shop_id] = stock

	# The closest generated shop is the guaranteed mission-preparation point.
	# Every required item is stocked there; surrounding shops provide alternatives.
	for item_id in required:
		var item := shop_item(item_id)
		if item.is_empty():
			continue
		item["quantity"] = rng.randi_range(2, 5)
		item["mission_required"] = true
		item["shop_id"] = String(shops[0]["id"])
		assigned[String(shops[0]["id"])].append(item)

	for index in range(shops.size()):
		var shop_id := String(shops[index]["id"])
		var stock: Array[Dictionary] = assigned[shop_id]
		var kind := String(shops[index]["building_type"])
		var pool: Array = SHOP_STOCK_POOLS.get(kind, SHOP_STOCK_POOLS["shop"])
		var target_count := maxi(8, required.size() + 4)
		var slot := 0
		while stock.size() < target_count and slot < 40:
			var item_id := String(pool[rng.randi_range(0, pool.size() - 1)])
			var item := shop_item(item_id)
			if not item.is_empty():
				var duplicate_found := false
				for existing in stock:
					if String(existing.get("id", "")) == item_id:
						duplicate_found = true
						break
				if not duplicate_found:
					item["quantity"] = rng.randi_range(1, 8)
					item["mission_required"] = false
					item["shop_id"] = shop_id
					stock.append(item)
			slot += 1
		shops[index]["stock"] = stock
		shops[index]["stock_count"] = stock.size()

	return {
		"template_id": "nightrift_mission_supply_network_v1",
		"mission_seed": mission_seed,
		"mission_position": mission_position,
		"required_items": required,
		"guaranteed_shop_id": String(shops[0]["id"]),
		"shops": shops
	}
