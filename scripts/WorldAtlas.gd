class_name WorldAtlas
extends RefCounted
## Lightweight global coordinate atlas for The Wildlands.
## It maps procedural world chunks to a global latitude/longitude grid without storing map tiles.

const WORLD_NAME := "The Wildlands"
const MAP_SCOPES := [
	{"id":"local","label":"Nearby Area Map","description":"Only the current region and its nearby discovered locations."},
	{"id":"national","label":"National Map","description":"Discovered regions and destinations across India."},
	{"id":"international","label":"International Map","description":"Choose a discovered continent and explore its available regions."},
	{"id":"world","label":"World Map","description":"A global overview of discovered continents and regions."}
]
const CONTINENTS := ["Asia", "Europe", "Africa", "North America", "South America", "Oceania", "Antarctica"]
const EARTH_CHUNKS_WIDE := 156543
const EARTH_CHUNKS_HIGH := 78272
const DEGREES_PER_CHUNK := 360.0 / float(EARTH_CHUNKS_WIDE)
const ORIGIN_CHUNK_X := 114000 # Begin in the India region.
const ORIGIN_CHUNK_Z := -9784

static func location_for_chunk(chunk_x: int, chunk_z: int) -> Dictionary:
	var x := posmod(chunk_x + ORIGIN_CHUNK_X, EARTH_CHUNKS_WIDE)
	var z := clampi(chunk_z + ORIGIN_CHUNK_Z + int(EARTH_CHUNKS_HIGH / 2), 0, EARTH_CHUNKS_HIGH - 1)
	var longitude := (float(x) + 0.5) * DEGREES_PER_CHUNK - 180.0
	var latitude := 90.0 - (float(z) + 0.5) * 180.0 / float(EARTH_CHUNKS_HIGH)
	return {
		"world_name": WORLD_NAME,
		"latitude": snappedf(latitude, 0.001),
		"longitude": snappedf(longitude, 0.001),
		"continent": _continent_for(latitude, longitude),
		"map_x": x,
		"map_y": z
	}


static func _continent_for(latitude: float, longitude: float) -> String:
	if latitude <= -60.0:
		return "Antarctica"
	if latitude >= 7.0 and longitude >= -168.0 and longitude <= -50.0:
		return "North America"
	if latitude < 14.0 and latitude > -57.0 and longitude >= -83.0 and longitude <= -32.0:
		return "South America"
	if latitude >= -36.0 and latitude <= 38.0 and longitude >= -19.0 and longitude <= 53.0:
		return "Africa"
	if latitude >= 34.0 and latitude <= 72.0 and longitude >= -26.0 and longitude <= 61.0:
		return "Europe"
	if latitude >= -50.0 and latitude <= 0.0 and longitude >= 110.0 and longitude <= 180.0:
		return "Oceania"
	if latitude >= -48.0 and latitude <= 82.0 and longitude >= 25.0 and longitude <= 180.0:
		return "Asia"
	if latitude < -35.0:
		return "Southern Ocean"
	return "Open Ocean"


static func format_location(location: Dictionary) -> String:
	return "%s, %s — %s" % [
		String(location.get("continent", "Unknown region")),
		"%.3f°, %.3f°" % [float(location.get("latitude", 0.0)), float(location.get("longitude", 0.0))],
		WORLD_NAME
	]


static func map_scope_options(current_location: Dictionary) -> Array:
	var local_name := String(current_location.get("region_name", current_location.get("biome", "Current area")))
	var country_name := String(current_location.get("country", "India"))
	var options: Array = []
	for scope in MAP_SCOPES:
		var item: Dictionary = scope.duplicate(true)
		match String(item["id"]):
			"local":
				item["current_area"] = local_name
				item["description"] = "Nearby discovered locations around %s. Open another area's map after travelling there." % local_name
			"national":
				item["current_area"] = country_name
				item["description"] = "Discovered regions across %s. Unvisited areas remain hidden until discovered." % country_name
			"international":
				item["choices"] = CONTINENTS.duplicate()
				item["description"] = "Choose a continent to view its discovered regions. Locked or undiscovered destinations cannot be selected."
			"world":
				item["choices"] = CONTINENTS.duplicate()
				item["description"] = "Global overview of discovered regions. Selecting a continent opens its own map."
		options.append(item)
	return options


static func map_scope_title(scope_id: String, current_location: Dictionary) -> String:
	match scope_id:
		"local":
			return String(current_location.get("region_name", "Nearby Area")) + " Map"
		"national":
			return String(current_location.get("country", "India")) + " Map"
		"international":
			return "International Map"
		"world":
			return "World Map"
	return "World Map"
