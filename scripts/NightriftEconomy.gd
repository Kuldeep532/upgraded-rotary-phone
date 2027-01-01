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
	"repair_kit": {"name":"Repair Kit","price":180,"category":"Vehicle Equipment","description":"Repairs one damaged vehicle at the city Vehicle Workshop.","use":"vehicle_repair","amount":40}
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
