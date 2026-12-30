class_name WorldAtlas
extends RefCounted
## Lightweight global coordinate atlas for Niharika Earth.
## It maps procedural world chunks to a global latitude/longitude grid without storing map tiles.

const WORLD_NAME := "Niharika Earth"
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
