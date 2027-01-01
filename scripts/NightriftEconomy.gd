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

# One shared catalogue built from reusable, tested supply and equipment effects.
const SHOP_ITEM_TEMPLATES := {
	"medical":{"category":"Medical","use":"heal"},
	"hydration":{"category":"Water and Hydration","use":"hydrate"},
	"food":{"category":"Food and Rations","use":"feed"},
	"vehicle_repair":{"category":"Vehicle Support","use":"vehicle_repair"},
	"ammunition":{"category":"Rescue Tool Charges","use":"ammo"},
	"rescue_tool":{"category":"Non-lethal Rescue Tools","use":"weapon_unlock","unique":true}
}

# Item variants reuse six tested effect templates. Each entry is a real item,
# with its own name, price and effect strength; no display-only stock is sold.
const SHOP_CATALOG := {
	# Medical supplies — 12 usable variants.
	"bandage_roll":{"template":"medical","name":"Bandage Roll","price":90,"amount":18},
	"compact_med_pouch":{"template":"medical","name":"Compact Medical Pouch","price":130,"amount":30},
	"first_aid_kit":{"template":"medical","name":"First Aid Kit","price":240,"amount":45},
	"medical_case":{"template":"medical","name":"Field Medical Case","price":420,"amount":70},
	"trauma_pack":{"template":"medical","name":"Trauma Response Pack","price":680,"amount":90},
	"field_medical_bundle":{"template":"medical","name":"Field Medical Bundle","price":520,"amount":80},
	"ranger_med_pouch":{"template":"medical","name":"Ranger Medical Pouch","price":160,"amount":35},
	"emergency_stabiliser":{"template":"medical","name":"Emergency Stabiliser","price":350,"amount":60},
	"medic_resupply_case":{"template":"medical","name":"Medic Resupply Case","price":780,"amount":100},
	"advanced_first_aid_pack":{"template":"medical","name":"Advanced First Aid Pack","price":560,"amount":85},
	"trauma_response_case":{"template":"medical","name":"Trauma Response Case","price":620,"amount":90},
	"rapid_recovery_pouch":{"template":"medical","name":"Rapid Recovery Pouch","price":290,"amount":50},
	# Hydration — 10 usable variants.
	"water_bottle":{"template":"hydration","name":"Water Bottle","price":45,"amount":35},
	"water_flask":{"template":"hydration","name":"Insulated Water Flask","price":95,"amount":65},
	"hydration_pack":{"template":"hydration","name":"Hydration Pack","price":130,"amount":75},
	"purified_water_crate":{"template":"hydration","name":"Purified Water Crate","price":210,"amount":100},
	"electrolyte_drink":{"template":"hydration","name":"Electrolyte Drink","price":75,"amount":45},
	"emergency_water_pouch":{"template":"hydration","name":"Emergency Water Pouch","price":60,"amount":40},
	"ranger_canteen":{"template":"hydration","name":"Ranger Canteen","price":110,"amount":60},
	"water_reserve_case":{"template":"hydration","name":"Water Reserve Case","price":250,"amount":100},
	"clean_water_bundle":{"template":"hydration","name":"Clean Water Bundle","price":120,"amount":60},
	"expedition_hydration_tank":{"template":"hydration","name":"Expedition Hydration Tank","price":340,"amount":100},
	# Food — 10 usable variants.
	"food_pack":{"template":"food","name":"Food Pack","price":65,"amount":35},
	"trail_ration":{"template":"food","name":"Trail Ration","price":105,"amount":55},
	"energy_snack":{"template":"food","name":"Energy Snack","price":55,"amount":22},
	"ration_crate":{"template":"food","name":"Ration Crate","price":190,"amount":100},
	"protein_bar":{"template":"food","name":"Protein Bar","price":85,"amount":40},
	"dried_fruit_pack":{"template":"food","name":"Dried Fruit Pack","price":70,"amount":30},
	"emergency_meal":{"template":"food","name":"Emergency Meal","price":120,"amount":65},
	"field_meal_pack":{"template":"food","name":"Field Meal Pack","price":150,"amount":75},
	"high_energy_ration":{"template":"food","name":"High-Energy Ration","price":180,"amount":85},
	"camp_food_bundle":{"template":"food","name":"Camp Food Bundle","price":220,"amount":100},
	# Vehicle repair — 10 variants, consumed only at the Vehicle Workshop.
	"repair_kit":{"template":"vehicle_repair","name":"Repair Kit","price":180,"amount":100},
	"field_repair_pack":{"template":"vehicle_repair","name":"Field Repair Pack","price":140,"amount":45},
	"vehicle_toolkit":{"template":"vehicle_repair","name":"Vehicle Toolkit","price":240,"amount":65},
	"engine_repair_crate":{"template":"vehicle_repair","name":"Engine Repair Crate","price":380,"amount":100},
	"tyre_repair_kit":{"template":"vehicle_repair","name":"Tyre Repair Kit","price":90,"amount":35},
	"battery_repair_pack":{"template":"vehicle_repair","name":"Battery Repair Pack","price":110,"amount":45},
	"emergency_repair_case":{"template":"vehicle_repair","name":"Emergency Repair Case","price":460,"amount":100},
	"workshop_repair_bundle":{"template":"vehicle_repair","name":"Workshop Repair Bundle","price":320,"amount":90},
	"ranger_maintenance_case":{"template":"vehicle_repair","name":"Ranger Maintenance Case","price":290,"amount":80},
	"heavy_vehicle_repair_crate":{"template":"vehicle_repair","name":"Heavy Vehicle Repair Crate","price":520,"amount":100},
	# Charge packs — 8 variants, used to refill an owned rescue tool.
	"rescue_charge_pack":{"template":"ammunition","name":"Rescue Charge Pack","price":100,"amount":12},
	"precision_charge_pack":{"template":"ammunition","name":"Precision Charge Pack","price":140,"amount":15},
	"pulse_cell_pack":{"template":"ammunition","name":"Pulse Cell Pack","price":180,"amount":18},
	"net_cartridge_pack":{"template":"ammunition","name":"Net Cartridge Pack","price":160,"amount":16},
	"field_ammo_case":{"template":"ammunition","name":"Field Charge Case","price":260,"amount":30},
	"ranger_charge_bundle":{"template":"ammunition","name":"Ranger Charge Bundle","price":320,"amount":40},
	"emergency_charge_pack":{"template":"ammunition","name":"Emergency Charge Pack","price":210,"amount":24},
	"advanced_rescue_cells":{"template":"ammunition","name":"Advanced Rescue Cells","price":420,"amount":50},
	# Six original non-lethal rescue tools.
	"ranger_sidearm":{"template":"rescue_tool","name":"Ranger Sidearm","price":360,"description":"A compact non-lethal restraint marker for close, authorised hostile encounters."},
	"ranger_carbine":{"template":"rescue_tool","name":"Ranger Carbine","price":620,"description":"A stable mid-range restraint tool for authorised hostile encounters."},
	"ranger_shotgun":{"template":"rescue_tool","name":"Ranger Shotgun","price":700,"description":"A short-range wide restraint launcher for authorised hostile encounters."},
	"guardian_pulse_launcher":{"template":"rescue_tool","name":"Guardian Pulse Launcher","price":880,"description":"A controlled pulse tool that briefly restrains hostile targets without injury."},
	"ranger_bow":{"template":"rescue_tool","name":"Ranger Bow","price":480,"description":"A quiet tether tool for controlled, non-lethal restraint at range."},
	"rescue_net_launcher":{"template":"rescue_tool","name":"Rescue Net Launcher","price":560,"description":"Launches a capture net for safe handover of authorised hostile targets."}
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
		var item := shop_item(String(item_id))
		if not item.is_empty():
			items.append(item)
	return items


static func shop_item(item_id: String) -> Dictionary:
	var variant_value: Variant = SHOP_CATALOG.get(item_id, {})
	if typeof(variant_value) != TYPE_DICTIONARY or variant_value.is_empty():
		return {}
	var variant: Dictionary = variant_value.duplicate(true)
	var template_id := String(variant.get("template", ""))
	var template_value: Variant = SHOP_ITEM_TEMPLATES.get(template_id, {})
	if typeof(template_value) != TYPE_DICTIONARY or template_value.is_empty():
		return {}
	var item: Dictionary = template_value.duplicate(true)
	item.merge(variant, true)
	item.erase("template")
	item["id"] = item_id
	var amount := maxi(0, int(item.get("amount", 0)))
	if not item.has("description"):
		match String(item.get("use", "")):
			"heal":
				item["description"] = "Restores up to " + str(amount) + " health points when used."
			"hydrate":
				item["description"] = "Restores up to " + str(amount) + " points of thirst."
			"feed":
				item["description"] = "Restores up to " + str(amount) + " points of hunger."
			"vehicle_repair":
				item["description"] = "Restores up to " + str(amount) + " vehicle condition points at the city Vehicle Workshop."
			"ammo":
				item["description"] = "Adds " + str(amount) + " charges to an owned rescue tool."
			_:
				item["description"] = "Non-lethal rescue tool for authorised hostile encounters."
	return item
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
	"hospital":["bandage_roll","compact_med_pouch","first_aid_kit","medical_case","trauma_pack","field_medical_bundle","ranger_med_pouch","emergency_stabiliser","medic_resupply_case","advanced_first_aid_pack","trauma_response_case","rapid_recovery_pouch","water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink","emergency_water_pouch","food_pack","trail_ration","energy_snack","ration_crate","protein_bar"],
	"clinic":["bandage_roll","compact_med_pouch","first_aid_kit","medical_case","trauma_pack","field_medical_bundle","ranger_med_pouch","emergency_stabiliser","medic_resupply_case","advanced_first_aid_pack","trauma_response_case","rapid_recovery_pouch","water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink","emergency_water_pouch","ranger_canteen","water_reserve_case","clean_water_bundle","expedition_hydration_tank","food_pack","trail_ration","energy_snack","ration_crate"],
	"pharmacy":["bandage_roll","compact_med_pouch","first_aid_kit","medical_case","trauma_pack","field_medical_bundle","ranger_med_pouch","emergency_stabiliser","medic_resupply_case","advanced_first_aid_pack","trauma_response_case","rapid_recovery_pouch","water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink","emergency_water_pouch","ranger_canteen","water_reserve_case","clean_water_bundle","expedition_hydration_tank","rescue_charge_pack","precision_charge_pack"],
	"shop":["food_pack","trail_ration","energy_snack","ration_crate","protein_bar","dried_fruit_pack","emergency_meal","field_meal_pack","high_energy_ration","camp_food_bundle","water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink","emergency_water_pouch","ranger_canteen","water_reserve_case","clean_water_bundle","expedition_hydration_tank","bandage_roll","compact_med_pouch","first_aid_kit","medical_case"],
	"market":["food_pack","trail_ration","energy_snack","ration_crate","protein_bar","dried_fruit_pack","emergency_meal","field_meal_pack","high_energy_ration","camp_food_bundle","water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink","emergency_water_pouch","ranger_canteen","water_reserve_case","clean_water_bundle","expedition_hydration_tank","bandage_roll","compact_med_pouch","first_aid_kit","medical_case"],
	"restaurant":["food_pack","trail_ration","energy_snack","ration_crate","protein_bar","dried_fruit_pack","emergency_meal","field_meal_pack","high_energy_ration","camp_food_bundle","water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink","emergency_water_pouch","ranger_canteen","water_reserve_case","clean_water_bundle","expedition_hydration_tank"],
	"bakery":["food_pack","trail_ration","energy_snack","ration_crate","protein_bar","dried_fruit_pack","emergency_meal","field_meal_pack","high_energy_ration","camp_food_bundle","water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink"],
	"workshop":["repair_kit","field_repair_pack","vehicle_toolkit","engine_repair_crate","tyre_repair_kit","battery_repair_pack","emergency_repair_case","workshop_repair_bundle","ranger_maintenance_case","heavy_vehicle_repair_crate","rescue_charge_pack","precision_charge_pack","pulse_cell_pack","net_cartridge_pack","field_ammo_case","ranger_charge_bundle","emergency_charge_pack","advanced_rescue_cells","ranger_carbine","ranger_shotgun","guardian_pulse_launcher","ranger_bow","rescue_net_launcher"],
	"warehouse":["repair_kit","field_repair_pack","vehicle_toolkit","engine_repair_crate","tyre_repair_kit","battery_repair_pack","emergency_repair_case","workshop_repair_bundle","ranger_maintenance_case","heavy_vehicle_repair_crate","rescue_charge_pack","precision_charge_pack","pulse_cell_pack","net_cartridge_pack","field_ammo_case","ranger_charge_bundle","emergency_charge_pack","advanced_rescue_cells","ranger_carbine","ranger_shotgun","guardian_pulse_launcher","ranger_bow","rescue_net_launcher"],
	"fire":["bandage_roll","compact_med_pouch","first_aid_kit","medical_case","trauma_pack","field_medical_bundle","ranger_med_pouch","emergency_stabiliser","water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink","emergency_water_pouch","rescue_charge_pack","precision_charge_pack","pulse_cell_pack","net_cartridge_pack","field_ammo_case","ranger_charge_bundle","emergency_charge_pack","advanced_rescue_cells","ranger_shotgun","guardian_pulse_launcher","ranger_bow","rescue_net_launcher"],
	"police":["bandage_roll","compact_med_pouch","first_aid_kit","medical_case","trauma_pack","field_medical_bundle","ranger_med_pouch","emergency_stabiliser","water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink","emergency_water_pouch","rescue_charge_pack","precision_charge_pack","pulse_cell_pack","net_cartridge_pack","field_ammo_case","ranger_charge_bundle","emergency_charge_pack","advanced_rescue_cells","ranger_sidearm","ranger_carbine","ranger_shotgun","guardian_pulse_launcher","rescue_net_launcher"],
	"ranger_lodge":["bandage_roll","compact_med_pouch","first_aid_kit","medical_case","trauma_pack","field_medical_bundle","ranger_med_pouch","emergency_stabiliser","medic_resupply_case","advanced_first_aid_pack","trauma_response_case","rapid_recovery_pouch","water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink","emergency_water_pouch","ranger_canteen","water_reserve_case","clean_water_bundle","expedition_hydration_tank","food_pack","trail_ration","energy_snack","ration_crate","protein_bar","dried_fruit_pack","emergency_meal","field_meal_pack","high_energy_ration","camp_food_bundle","repair_kit","field_repair_pack","vehicle_toolkit","engine_repair_crate","tyre_repair_kit","battery_repair_pack","emergency_repair_case","workshop_repair_bundle","ranger_maintenance_case","heavy_vehicle_repair_crate","rescue_charge_pack","precision_charge_pack","pulse_cell_pack","net_cartridge_pack","field_ammo_case","ranger_charge_bundle","emergency_charge_pack","advanced_rescue_cells","ranger_sidearm","ranger_carbine","ranger_shotgun","guardian_pulse_launcher","ranger_bow","rescue_net_launcher"],
	"transport":["water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink","emergency_water_pouch","ranger_canteen","water_reserve_case","clean_water_bundle","expedition_hydration_tank","food_pack","trail_ration","energy_snack","ration_crate","protein_bar","dried_fruit_pack","emergency_meal","field_meal_pack","high_energy_ration","camp_food_bundle","repair_kit","field_repair_pack","vehicle_toolkit","engine_repair_crate","tyre_repair_kit","battery_repair_pack"],
	"fuel_station":["repair_kit","field_repair_pack","vehicle_toolkit","engine_repair_crate","tyre_repair_kit","battery_repair_pack","emergency_repair_case","workshop_repair_bundle","ranger_maintenance_case","heavy_vehicle_repair_crate","water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink","emergency_water_pouch","ranger_canteen","water_reserve_case","clean_water_bundle","expedition_hydration_tank","food_pack","trail_ration","energy_snack","ration_crate","protein_bar"],
	"water_treatment":["water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink","emergency_water_pouch","ranger_canteen","water_reserve_case","clean_water_bundle","expedition_hydration_tank","bandage_roll","compact_med_pouch","first_aid_kit","medical_case"],
	"emergency_shelter":["bandage_roll","compact_med_pouch","first_aid_kit","medical_case","trauma_pack","field_medical_bundle","ranger_med_pouch","emergency_stabiliser","medic_resupply_case","advanced_first_aid_pack","trauma_response_case","rapid_recovery_pouch","water_bottle","water_flask","hydration_pack","purified_water_crate","electrolyte_drink","emergency_water_pouch","ranger_canteen","water_reserve_case","clean_water_bundle","expedition_hydration_tank","food_pack","trail_ration","energy_snack","ration_crate","protein_bar","dried_fruit_pack","emergency_meal","field_meal_pack","high_energy_ration","camp_food_bundle"]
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
