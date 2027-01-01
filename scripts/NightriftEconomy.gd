class_name NightriftEconomy
extends RefCounted
## Lightweight, offline-first economy rules for NIGHTRIFT.
## World resources are generated as data; only nearby trees need visible 3D props.

const CURRENCY_NAME := "NIGHTRIFT Credits"
const CARD_NAME := "NIGHTRIFT Debit Card"
const TOTAL_CASH_SUPPLY: int = 8_320_000_000_000_000_000 # Shared in-game currency ceiling; no real-money value.
const MAX_PROFILE_LIQUID_WEALTH: int = 1_000_000_000_000_000 # One profile cannot hold the entire world supply.
const STARTING_WALLET_CASH: int = 1500
const STARTING_BANK_BALANCE: int = 0
const SMALL_MISSION_REWARD: int = 120
const LARGE_MISSION_REWARD: int = 650
const CITY_ENTRY_FEE: int = 80
const MAIN_PROFILE_STARTER_CREDITS: int = 1_000_000_000
const MAIN_PROFILE_BUILDING_TEMPLATES := {
	"kuldeep": {"id":"kuldeep_global_residence","name":"Guardian World Residence","kind":"private_residence","floors":12,"prestige":90,"owner_display":"Kuldeep","district":"Guardian Quarter"},
	"kavyanshu": {"id":"kavyanshu_sky_guardian_tower","name":"Sky Guardian Tower","kind":"private_residence","floors":10,"prestige":85,"owner_display":"Kavyanshu","district":"Skyline Heights"},
	"kavya": {"id":"kavya_greenhaven_residence","name":"Greenhaven Residence","kind":"private_residence","floors":8,"prestige":80,"owner_display":"Kavya","district":"Greenhaven Gardens"},
	"sahadiya": {"id":"sahadiya_riverstone_house","name":"Riverstone Adventure House","kind":"private_residence","floors":6,"prestige":75,"owner_display":"Sahadiya","district":"Riverstone Trail"}
}
const MAIN_PROFILE_RESOURCE_PACK := ["1,000 units of clean water","1,000 units of food supplies","500 medical and first-aid kits","500 repair and engineering kits","500 batteries and power cells","250 ropes and rescue tools","250 fuel and vehicle service packs","100 advanced navigation and communication kits"]


const PROPERTY_CATALOG := [
	{"id":"small_home","name":"Starter Home","kind":"building","base_value":18000,"floor_rate":4200,"furnishing_rate":1800,"prestige":1},
	{"id":"shop_unit","name":"Street Shop","kind":"commercial","base_value":42000,"floor_rate":6500,"furnishing_rate":3200,"prestige":2},
	{"id":"apartment_block","name":"Apartment Building","kind":"building","base_value":95000,"floor_rate":11000,"furnishing_rate":5200,"prestige":3},
	{"id":"workshop","name":"Vehicle Workshop","kind":"commercial","base_value":135000,"floor_rate":12500,"furnishing_rate":7000,"prestige":4},
	{"id":"bank","name":"Bank","kind":"business","base_value":850000,"floor_rate":28000,"furnishing_rate":22000,"prestige":8},
	{"id":"estate","name":"Premium Estate","kind":"land","base_value":420000,"floor_rate":0,"furnishing_rate":0,"prestige":6},
	{"id":"hasdeo_riverside_tower","name":"Hasdeo Riverside Tower","kind":"landmark","base_value":12000000,"floor_rate":850000,"furnishing_rate":1600000,"prestige":100}
]

static func property_price(property: Dictionary) -> int:
	var base := maxi(0, int(property.get("base_value", 0)))
	var floors := clampi(int(property.get("floors", 1)), 1, 100)
	var furnishing := clampi(int(property.get("furnishing_level", 1)), 0, 10)
	var location_multiplier := clampf(float(property.get("location_multiplier", 1.0)), 0.65, 3.5)
	var price := float(base)
	price += float(maxi(0, floors - 1) * int(property.get("floor_rate", 0)))
	price += float(furnishing * int(property.get("furnishing_rate", 0)))
	price *= location_multiplier
	return maxi(1, int(round(price / 100.0)) * 100)

static func generated_property(property_id: String, city: String, seed_value: int = 0) -> Dictionary:
	var template: Dictionary = {}
	for item in PROPERTY_CATALOG:
		if String(item.get("id", "")) == property_id:
			template = item.duplicate(true)
			break
	if template.is_empty():
		return {}
	var property := template.duplicate(true)
	property["city"] = city
	property["floors"] = 1 + posmod(abs(hash("%s:%s" % [city, seed_value])), 8)
	property["furnishing_level"] = 1 + posmod(abs(hash("furnish:%s:%s" % [city, seed_value])), 5)
	property["location_multiplier"] = 0.9 + float(posmod(abs(hash("location:%s" % city)), 19)) / 10.0
	property["price"] = property_price(property)
	return property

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
