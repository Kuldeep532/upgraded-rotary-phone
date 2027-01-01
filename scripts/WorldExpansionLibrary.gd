class_name WorldExpansionLibrary
extends RefCounted
## Small catalogue of supported vehicles used by the active city gameplay.

const VEHICLE_TEMPLATES := [
	{"id":"veltrix_sedan","class":"premium_sedan","inspiration":"executive performance sedan","drive":"road"},
	{"id":"aureon_grand_tourer","class":"luxury_sedan","inspiration":"quiet luxury touring car","drive":"road"},
	{"id":"terraforge_4x4","class":"offroad_suv","inspiration":"rugged all-terrain utility vehicle","drive":"road"},
	{"id":"northstar_electric_suv","class":"electric_suv","inspiration":"premium electric family SUV","drive":"road"},
	{"id":"raptorline_sport","class":"sports_car","inspiration":"low-slung performance coupe","drive":"road"},
	{"id":"trailhawk_motorcycle","class":"adventure_motorcycle","inspiration":"long-range dual-sport motorcycle","drive":"road"},
	{"id":"voltwing_streetbike","class":"electric_motorcycle","inspiration":"fast electric street motorcycle","drive":"road"},
	{"id":"riverfox_boat","class":"rescue_boat","inspiration":"fast enclosed rescue craft","drive":"water"},
	{"id":"canopy_utility_rover","class":"utility_vehicle","inspiration":"compact forest service rover","drive":"offroad"}
]

static func vehicle_for(seed_value: int, vehicle_index: int) -> Dictionary:
	var vehicle: Dictionary = VEHICLE_TEMPLATES[posmod(abs(seed_value) + vehicle_index, VEHICLE_TEMPLATES.size())].duplicate(true)
	vehicle["variant_index"] = vehicle_index
	vehicle["paint_variant"] = posmod(abs(seed_value * 31 + vehicle_index * 17), 12)
	return vehicle
