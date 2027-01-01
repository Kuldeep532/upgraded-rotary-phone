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
	"water_bottle": {"name":"Water Bottle","price":45,"category":"Water","description":"Restores 35 points of thirst.","use":"hydrate","amount":35},
	"food_pack": {"name":"Food Pack","price":65,"category":"Food","description":"Restores 35 points of hunger.","use":"feed","amount":35},
	"repair_kit": {"name":"Repair Kit","price":180,"category":"Vehicle Support","description":"Fully repairs one damaged vehicle at the city Vehicle Workshop.","use":"vehicle_repair","amount":100},
	"ranger_sidearm": {"name":"Ranger Sidearm","price":360,"category":"Rescue Tools","description":"A compact non-lethal restraint marker for close, authorised hostile encounters.","use":"weapon_unlock","unique":true},
	"ranger_carbine": {"name":"Ranger Carbine","price":620,"category":"Rescue Tools","description":"A stable mid-range restraint tool for authorised hostile encounters.","use":"weapon_unlock","unique":true},
	"ranger_shotgun": {"name":"Ranger Shotgun","price":700,"category":"Rescue Tools","description":"A short-range wide restraint launcher for authorised hostile encounters.","use":"weapon_unlock","unique":true},
	"guardian_pulse_launcher": {"name":"Guardian Pulse Launcher","price":880,"category":"Rescue Tools","description":"A controlled pulse tool that briefly restrains hostile targets without injury.","use":"weapon_unlock","unique":true},
	"ranger_bow": {"name":"Ranger Bow","price":480,"category":"Rescue Tools","description":"A quiet tether tool for controlled, non-lethal restraint at range.","use":"weapon_unlock","unique":true},
	"rescue_net_launcher": {"name":"Rescue Net Launcher","price":560,"category":"Rescue Tools","description":"Launches a capture net for safe handover of authorised hostile targets.","use":"weapon_unlock","unique":true}
}
const SHOP_MAX_STACK_PER_ITEM := 99
const LEGACY_SHOP_ITEM_REFUNDS := {
	"bandage_roll":90,
	"medical_case":420,
	"water_flask":95,
	"purification_tablets":110,
	"trail_ration":105,
	"energy_snack":55,
	"coconut":35,
	"field_tool":160,
	"campfire_starter":85,
	"firewood_bundle":40,
	"warm_blanket":125,
	"rest_kit":190,
	"emergency_shelter":260,
	"signal_flare":145,
	"emergency_radio":310,
	"radio_battery":75,
	"rescue_rope":210,
	"headlamp":175,
	"light_battery":65,
	"navigation_compass":135,
	"climbing_gear":285,
	"waterproof_bag":155,
	"binoculars":195,
	"field_notebook":45,
	"wildlife_guide":115,
	"camp_cookware":120,
	"camp_utensils":55
}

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
	"hospital":["first_aid_kit","water_bottle","food_pack"],
	"clinic":["first_aid_kit","water_bottle","food_pack"],
	"pharmacy":["first_aid_kit","water_bottle","food_pack"],
	"shop":["food_pack","water_bottle","first_aid_kit"],
	"market":["food_pack","water_bottle","first_aid_kit"],
	"restaurant":["food_pack","water_bottle"],
	"bakery":["food_pack","water_bottle"],
	"workshop":["repair_kit","water_bottle","ranger_carbine","rescue_net_launcher"],
	"warehouse":["repair_kit","first_aid_kit","ranger_carbine","rescue_net_launcher"],
	"fire":["first_aid_kit","water_bottle","ranger_shotgun","guardian_pulse_launcher","rescue_net_launcher"],
	"police":["first_aid_kit","water_bottle","ranger_sidearm","ranger_carbine","ranger_shotgun","guardian_pulse_launcher"],
	"ranger_lodge":["first_aid_kit","water_bottle","food_pack","ranger_sidearm","ranger_carbine","ranger_bow","guardian_pulse_launcher","rescue_net_launcher"],
	"transport":["water_bottle","food_pack","repair_kit"],
	"fuel_station":["repair_kit","water_bottle","food_pack"],
	"water_treatment":["water_bottle","first_aid_kit"],
	"emergency_shelter":["first_aid_kit","water_bottle","food_pack"]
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
	"combat": ["rescue_net_launcher", "first_aid_kit", "water_bottle"],
	"rescue": ["first_aid_kit", "water_bottle", "food_pack"],
	"search": ["water_bottle", "food_pack"],
	"vehicle": ["repair_kit", "water_bottle", "food_pack"],
	"motorcycle": ["repair_kit", "water_bottle", "food_pack"],
	"boat": ["repair_kit", "water_bottle", "first_aid_kit"],
	"airlift": ["first_aid_kit", "water_bottle"],
	"swimming": ["water_bottle", "first_aid_kit"],
	"water": ["water_bottle", "food_pack"],
	"snow": ["first_aid_kit", "water_bottle", "food_pack"],
	"survival": ["food_pack", "water_bottle", "first_aid_kit"],
	"repair": ["repair_kit", "water_bottle"],
	"construction": ["repair_kit", "food_pack"],
	"evacuation": ["first_aid_kit", "water_bottle", "food_pack"],
	"delivery": ["repair_kit", "water_bottle", "food_pack"],
	"observation": ["water_bottle", "food_pack"],
	"wildlife": ["water_bottle", "first_aid_kit"],
	"plant": ["water_bottle", "food_pack"],
	"cave": ["first_aid_kit", "water_bottle"],
	"storm": ["first_aid_kit", "water_bottle", "food_pack"],
	"engineering": ["repair_kit", "water_bottle"],
	"teleport": ["first_aid_kit", "water_bottle"],
	"extraction": ["first_aid_kit", "water_bottle", "food_pack"]
}

const MISSION_SUPPLY_SHOP_TYPES := [
	"shop", "market", "pharmacy", "workshop", "warehouse",
	"ranger_lodge", "fuel_station", "fire", "police", "water_treatment"
]


static func mission_supply_requirements(mission: Dictionary) -> Array[String]:
	var task_value: Variant = mission.get("mission_task_template", {})
	var task_template: Dictionary = task_value if typeof(task_value) == TYPE_DICTIONARY else {}
	var profile_value: Variant = mission.get("scenario_profile", {})
	var profile: Dictionary = profile_value if typeof(profile_value) == TYPE_DICTIONARY else {}
	var family := String(mission.get("family", "")).to_lower()
	if family.is_empty():
		family = String(mission.get("task_family", "")).to_lower()
	if family.is_empty():
		family = String(mission.get("type", "")).to_lower()
	if family.is_empty():
		family = String(mission.get("category", "")).to_lower()
	if family.is_empty():
		family = String(task_template.get("family", profile.get("task_family", mission.get("mission_type", "general")))).to_lower()
	var action := String(mission.get("required_action", "")).to_lower()
	if action.is_empty():
		action = String(mission.get("action", "")).to_lower()
	if action.is_empty():
		action = String(task_template.get("required_action", profile.get("required_action", ""))).to_lower()
	var searchable := "%s %s %s %s %s %s %s %s" % [
		family,
		action,
		String(mission.get("title", "")),
		String(mission.get("description", mission.get("briefing", ""))),
		String(mission.get("header", "")),
		String(mission.get("objective", "")),
		String(mission.get("text", "")),
		String(mission.get("mission_type", ""))
	]
	var required: Array[String] = []
	for key in MISSION_SUPPLY_RULES:
		if family == key or searchable.contains(key):
			for item_id in MISSION_SUPPLY_RULES[key]:
				if not required.has(item_id):
					required.append(item_id)
	if required.is_empty():
		if action in ["rescue", "medical"]:
			required = ["first_aid_kit", "water_bottle"]
		elif action in ["repair", "construction", "vehicle", "delivery"]:
			required = ["repair_kit", "water_bottle"]
		elif action == "combat":
			required = ["rescue_net_launcher", "first_aid_kit", "water_bottle"]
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
