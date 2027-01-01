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
	"first_aid_kit": {"name":"First Aid Kit","price":240,"category":"Medical","description":"Restores health after an injury.","use":"heal","amount":45},
	"water_bottle": {"name":"Water Bottle","price":45,"category":"Water","description":"Restores hydration.","use":"hydrate","amount":35},
	"food_pack": {"name":"Food Pack","price":65,"category":"Food","description":"Restores hunger.","use":"feed","amount":35},
	"repair_kit": {"name":"Repair Kit","price":180,"category":"Equipment","description":"Repairs damaged field equipment.","use":"repair","amount":40},
	"radio_battery": {"name":"Radio Battery","price":90,"category":"Equipment","description":"Powers emergency radio equipment.","use":"recharge","amount":1},
	"water_canteen": {"name":"Water Canteen","price":110,"category":"Water","description":"A reusable water container.","use":"hydrate","amount":55},
	"water_filter": {"name":"Portable Water Filter","price":260,"category":"Water","description":"Makes a found water supply safer in the field.","use":"purify","amount":1},
	"purification_tablets": {"name":"Purification Tablets","price":85,"category":"Water","description":"Treats one batch of collected water.","use":"purify","amount":1},
	"rain_poncho": {"name":"Rain Poncho","price":130,"category":"Clothing","description":"Helps protect against rain and cold.","use":"warm","amount":15},
	"dry_clothes": {"name":"Dry Clothing Set","price":160,"category":"Clothing","description":"Helps restore warmth after getting wet.","use":"warm","amount":25},
	"energy_bar": {"name":"Energy Bar","price":35,"category":"Food","description":"A quick, compact food supply.","use":"feed","amount":18},
	"fruit_pack": {"name":"Fresh Fruit Pack","price":55,"category":"Food","description":"A small pack of fresh fruit.","use":"feed","amount":24},
	"coconut": {"name":"Coconut","price":30,"category":"Food","description":"Provides food and a little hydration.","use":"coconut","amount":18},
	"cooking_pot": {"name":"Cooking Pot","price":150,"category":"Camp","description":"Lets you prepare gathered food at camp.","use":"cook","amount":1},
	"metal_cup": {"name":"Metal Cup","price":45,"category":"Camp","description":"A reusable cup for camp supplies.","use":"camp_tool","amount":1},
	"fire_starter": {"name":"Waterproof Fire Starter","price":95,"category":"Camp","description":"Helps light a campfire in suitable conditions.","use":"fire","amount":1},
	"firewood_bundle": {"name":"Firewood Bundle","price":40,"category":"Camp","description":"Fuel for a safe campfire.","use":"fire_fuel","amount":1},
	"tarp": {"name":"Weatherproof Tarp","price":190,"category":"Shelter","description":"A basic shelter cover.","use":"shelter","amount":20},
	"tent_kit": {"name":"Tent Kit","price":420,"category":"Shelter","description":"Provides a more reliable resting shelter.","use":"shelter","amount":45},
	"sleeping_mat": {"name":"Sleeping Mat","price":120,"category":"Shelter","description":"Makes resting at camp more comfortable.","use":"rest","amount":20},
	"blanket": {"name":"Thermal Blanket","price":100,"category":"Shelter","description":"Helps restore warmth during rest.","use":"warm","amount":20},
	"rope": {"name":"Climbing Rope","price":175,"category":"Traversal","description":"Useful for marked climbing and rescue routes.","use":"traversal","amount":1},
	"carabiner": {"name":"Carabiner Set","price":80,"category":"Traversal","description":"Connects compatible climbing equipment.","use":"traversal","amount":1},
	"walking_stick": {"name":"Walking Stick","price":35,"category":"Traversal","description":"Supports careful travel over rough ground.","use":"traversal","amount":1},
	"trekking_poles": {"name":"Trekking Poles","price":125,"category":"Traversal","description":"Helps with long walks and steep trails.","use":"traversal","amount":1},
	"waterproof_bag": {"name":"Waterproof Bag","price":115,"category":"Storage","description":"Protects carried supplies from water.","use":"storage","amount":1},
	"dry_bag": {"name":"Dry Bag","price":95,"category":"Storage","description":"Keeps a small set of supplies dry.","use":"storage","amount":1},
	"flashlight": {"name":"Flashlight","price":140,"category":"Navigation","description":"Provides light in dark areas.","use":"light","amount":1},
	"flashlight_battery": {"name":"Flashlight Battery","price":55,"category":"Navigation","description":"Replacement power for a flashlight.","use":"recharge_light","amount":1},
	"compass": {"name":"Compass","price":210,"category":"Navigation","description":"Helps keep direction on unfamiliar trails.","use":"navigation","amount":1},
	"paper_map": {"name":"Field Map","price":75,"category":"Navigation","description":"Shows the discovered local route.","use":"navigation","amount":1},
	"whistle": {"name":"Rescue Whistle","price":40,"category":"Rescue","description":"Signals nearby teammates and rescuers.","use":"signal","amount":1},
	"signal_mirror": {"name":"Signal Mirror","price":65,"category":"Rescue","description":"A daylight visual rescue signal.","use":"signal","amount":1},
	"emergency_flare": {"name":"Emergency Flare","price":150,"category":"Rescue","description":"A one-use emergency location signal.","use":"signal","amount":1},
	"rescue_rope": {"name":"Rescue Rope","price":220,"category":"Rescue","description":"Supports designated rescue interactions.","use":"rescue","amount":1},
	"emergency_blanket": {"name":"Emergency Blanket","price":85,"category":"Medical","description":"Helps protect an injured survivor from cold.","use":"warm","amount":25},
	"bandage": {"name":"Clean Bandage","price":55,"category":"Medical","description":"Provides a small amount of injury recovery.","use":"heal","amount":12},
	"antiseptic": {"name":"Antiseptic Supply","price":70,"category":"Medical","description":"Cleans a minor wound in the game.","use":"heal","amount":10},
	"splint": {"name":"First Aid Splint","price":95,"category":"Medical","description":"Supports a leg injury during recovery.","use":"heal","amount":18},
	"medical_pouch": {"name":"Emergency Medical Pouch","price":310,"category":"Medical","description":"A larger field medical supply.","use":"heal","amount":60},
	"multi_tool": {"name":"Multi-tool","price":230,"category":"Tools","description":"A compact tool for compatible repairs.","use":"tool","amount":1},
	"work_gloves": {"name":"Work Gloves","price":60,"category":"Tools","description":"Protects hands during gathering tasks.","use":"tool","amount":1},
	"sewing_kit": {"name":"Sewing Kit","price":90,"category":"Tools","description":"Repairs compatible cloth equipment.","use":"repair","amount":15},
	"adhesive_patch": {"name":"Repair Patch","price":35,"category":"Tools","description":"A small repair material.","use":"repair","amount":8},
	"small_shovel": {"name":"Small Field Shovel","price":115,"category":"Tools","description":"Helps with suitable camp preparation tasks.","use":"tool","amount":1},
	"binoculars": {"name":"Binoculars","price":250,"category":"Observation","description":"Helps inspect distant landmarks and wildlife.","use":"observe","amount":1},
	"field_notebook": {"name":"Field Notebook","price":30,"category":"Observation","description":"Records discoveries and field notes.","use":"record","amount":1},
	"plant_guide": {"name":"Plant Identification Guide","price":105,"category":"Observation","description":"Helps identify safe forage in the game.","use":"identify","amount":1},
	"animal_track_guide": {"name":"Animal Track Guide","price":95,"category":"Observation","description":"Helps interpret animal tracks without disturbing wildlife.","use":"identify","amount":1},
	"power_bank": {"name":"Power Bank","price":180,"category":"Equipment","description":"Provides backup power for compatible devices.","use":"recharge","amount":1},
	"radio": {"name":"Emergency Radio","price":320,"category":"Rescue","description":"Enables designated emergency communication interactions.","use":"radio","amount":1}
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
