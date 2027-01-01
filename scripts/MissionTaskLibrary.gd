extends RefCounted
## Shared gameplay task templates used by every generated operation.

const TASK_TEMPLATES := {
	"combat": {
		"family": "combat",
		"steps": ["Reach the operation perimeter and identify the threat.", "Use cover and the approved defensive tools to stop the hostile group.", "Secure the objective and guide everyone to safety."],
		"required_action": "combat",
		"travel_mode": "walk"
	},
	"sprint": {
		"family": "sprint",
		"steps": ["Reach the marked start line.", "Run continuously along the marked route and pass the checkpoint.", "Reach the finish marker without leaving the route."],
		"required_action": "sprint",
		"travel_mode": "walk"
	},
	"rescue": {
		"family": "rescue",
		"steps": ["Locate the person or animal and assess the safest approach.", "Use the available rescue equipment and coordinate trained responders.", "Confirm the rescued party reaches the safe hand-off point."],
		"required_action": "rescue",
		"travel_mode": "walk"
	},
	"search": {
		"family": "search",
		"steps": ["Check the last known location and collect the available clues.", "Follow the verified search route and coordinate the team.", "Confirm the result and report the location or findings."],
		"required_action": "search",
		"travel_mode": "walk"
	},
	"vehicle": {
		"family": "vehicle",
		"steps": ["Choose a suitable vehicle and board it.", "Drive the marked route and respond to road conditions.", "Reach the destination and secure the vehicle and cargo."],
		"required_action": "vehicle",
		"travel_mode": "vehicle"
	},
	"airlift": {
		"family": "airlift",
		"steps": ["Board the authorised rescue aircraft.", "Follow the marked flight route to the assigned landing area.", "Land safely and complete the hand-over."],
		"required_action": "flight",
		"travel_mode": "aircraft"
	},
	"water": {
		"family": "water",
		"steps": ["Check the water route, current and safe exit.", "Use the supervised crossing or the available dry route.", "Confirm the team reaches the far-side marker safely."],
		"required_action": "inspect",
		"travel_mode": "walk"
	},
	"swimming": {
		"family": "swimming",
		"steps": ["Reach the safe entry point and check the current and exit.", "Swim through the marked water route using the live swimming sequence.", "Reach the far bank and continue to the mission marker."],
		"required_action": "swim",
		"travel_mode": "walk"
	},
	"snow": {
		"family": "snow",
		"steps": ["Check the cold, wind, visibility and safe route. Prepare suitable clothing and supplies before leaving shelter.", "Cross the marked snowfield or icy slope carefully. Use the movement controls and avoid thin ice and exposed edges.", "Reach the warm shelter or rescue station and confirm every team member is safe."],
		"required_action": "survival",
		"travel_mode": "walk"
	},
	"survival": {
		"family": "survival",
		"steps": ["Check health, food, clean water and weather conditions.", "Collect or prepare the supplies needed for the current hazard.", "Reach a safe shelter and confirm the team is ready to continue."],
		"required_action": "survival",
		"travel_mode": "walk"
	},
	"repair": {
		"family": "repair",
		"steps": ["Reach the equipment and inspect the fault.", "Use the approved tools or coordinate the specialist repair.", "Test the equipment and confirm service is restored."],
		"required_action": "repair",
		"travel_mode": "walk"
	},
	"evacuation": {
		"family": "evacuation",
		"steps": ["Check the hazard and confirm the safe exit route.", "Guide residents and visitors to the marked assembly point.", "Account for everyone and report the area clear."],
		"required_action": "evacuation",
		"travel_mode": "walk"
	},
	"delivery": {
		"family": "delivery",
		"steps": ["Check the cargo and confirm the destination.", "Transport the supplies along the approved route.", "Hand over the cargo and confirm receipt."],
		"required_action": "delivery",
		"travel_mode": "vehicle"
	},
	"construction": {
		"family": "construction",
		"steps": ["Inspect the work area and identify hazards.", "Move materials to the approved location and complete the build or repair.", "Check stability and clear the work area."],
		"required_action": "construction",
		"travel_mode": "walk"
	},
	"observation": {
		"family": "observation",
		"steps": ["Reach the marked observation point.", "Observe, record and verify the requested details without disturbing the area.", "Submit the report and leave the location undisturbed."],
		"required_action": "observation",
		"travel_mode": "walk"
	},
	"exploration": {
		"family": "exploration",
		"steps": ["Study the map and identify the safe route.", "Explore the marked area and collect the required clues.", "Confirm the discovery and return by the safe route."],
		"required_action": "",
		"travel_mode": "walk"
	},
	"wildlife": {
		"family": "wildlife",
		"steps": ["Observe the animal or habitat from the marked distance.", "Record the signs and coordinate with the wildlife team.", "Leave the habitat undisturbed and submit the report."],
		"required_action": "wildlife",
		"travel_mode": "walk"
	},
	"companion": {
		"family": "companion",
		"steps": ["Reach the companion's last safe location and read its signs.", "Approach calmly, complete the companion check and provide the requested care.", "Confirm the companion is safe and report to the ranger team."],
		"required_action": "inspect",
		"travel_mode": "walk"
	},
	"plant": {
		"family": "plant",
		"steps": ["Reach the marked plant or nursery plot.", "Inspect the species, protect the habitat and complete the requested field-care task.", "Record the result and leave the growing area undisturbed."],
		"required_action": "inspect",
		"travel_mode": "walk"
	},
	"cave": {
		"family": "cave",
		"steps": ["Reach the cave entrance and check the access conditions.", "Explore the marked safe passage and inspect the requested feature.", "Return to the confirmed exit and report the discovery."],
		"required_action": "inspect",
		"travel_mode": "walk"
	},
	"storm": {
		"family": "storm",
		"steps": ["Check the weather warning and reach the safe route.", "Inspect the shelter, supplies and team headcount.", "Confirm everyone is in a safe location and report the all-clear."],
		"required_action": "inspect",
		"travel_mode": "walk"
	},
	"community": {
		"family": "community",
		"steps": ["Reach the community meeting point and check in with the local guide.", "Complete the requested assistance or coordination activity.", "Confirm the group has what it needs and close the field visit."],
		"required_action": "inspect",
		"travel_mode": "walk"
	},
	"engineering": {
		"family": "engineering",
		"steps": ["Reach the marked structure and inspect the work area.", "Complete the field engineering check and confirm the repair or installation.", "Verify the site is safe and report the work result."],
		"required_action": "inspect",
		"travel_mode": "walk"
	},
	"flight": {
		"family": "flight",
		"steps": ["Reach the marked launch point.", "Use Skybreak Flight to reach the elevated rescue platform.", "Land safely and assist the team."],
		"required_action": "flight",
		"travel_mode": "walk"
	},
	"teleport": {
		"family": "teleport",
		"steps": ["Reach the marked broken crossing.", "Use Guardian Teleport to reach the authorised landing point.", "Continue the rescue from the far side."],
		"required_action": "teleport",
		"travel_mode": "walk"
	},
	"extraction": {
		"family": "extraction",
		"steps": ["Reach the marked extraction point.", "Account for the team, rescued people and mission supplies.", "Complete the safe hand-off and confirm the operation is closed."],
		"required_action": "",
		"travel_mode": "walk"
	},
	"interact": {
		"family": "interact",
		"steps": ["Reach the marked point and identify the person or service needing help.", "Complete the contextual interaction at the site.", "Confirm the hand-off and continue along the marked route."],
		"required_action": "interact",
		"travel_mode": "walk"
	},
	"motorcycle": {
		"family": "motorcycle",
		"steps": ["Choose an available motorcycle and check its condition.", "Ride the marked route, steer around hazards and pass the live checkpoints.", "Park inside the destination zone and complete the hand-over."],
		"required_action": "vehicle",
		"travel_mode": "vehicle"
	},
	"boat": {
		"family": "boat",
		"steps": ["Board the marked boat and check the channel markers.", "Pilot through the river route, pass the buoy checkpoints and avoid shallow hazards.", "Dock at the correct landing and secure the passengers or cargo."],
		"required_action": "vehicle",
		"travel_mode": "vehicle"
	},
	"chase": {
		"family": "chase",
		"steps": ["Identify the moving target and choose a safe pursuit route.", "Keep pace through the live route checkpoints without striking bystanders or traffic.", "Reach the intercept zone and complete the objective on foot or in the selected vehicle."],
		"required_action": "",
		"travel_mode": "walk"
	},
	"parkour": {
		"family": "parkour",
		"steps": ["Reach the marked course entrance and inspect the landing zones.", "Cross the live obstacle route using jumps, climbs and safe landings.", "Touch the finish beacon and confirm the course result."],
		"required_action": "",
		"travel_mode": "walk"
	},
	"stealth": {
		"family": "stealth",
		"steps": ["Study patrol movement and identify cover points.", "Move through the live route without triggering the detection zone.", "Reach the objective, complete the interaction and leave by the exit route."],
		"required_action": "",
		"travel_mode": "walk"
	},
	"puzzle": {
		"family": "puzzle",
		"steps": ["Inspect the physical clues and locate the interactive mechanism.", "Solve the sequence by activating the correct objects in the environment.", "Verify the mechanism response and collect the unlocked objective."],
		"required_action": "",
		"travel_mode": "walk"
	},
	"race": {
		"family": "race",
		"steps": ["Select the allowed vehicle and reach the starting grid.", "Race through every checkpoint while keeping control of the vehicle.", "Cross the finish line and stop inside the result area."],
		"required_action": "vehicle",
		"travel_mode": "vehicle"
	},
	"island_survival": {
		"family": "island_survival",
		"steps": ["Reach the island landing area on foot and secure a safe starting position.", "Search the island for supplies, equipment and route information; complete live movement and encounter objectives.", "Survive the operation and reach an extraction point only if the world has generated and opened a usable exit route."],
		"required_action": "combat",
		"travel_mode": "walk"
	},
	"island_extraction": {
		"family": "island_extraction",
		"steps": ["Find and physically reach the marked boat dock or aircraft landing zone.", "Board the available transport and operate it along the marked exit route, passing its checkpoints.", "Reach the mainland landing zone, disembark and confirm the extraction."],
		"required_action": "vehicle",
		"travel_mode": "vehicle"
	},
	"general": {
		"family": "general",
		"steps": ["Reach the assigned location and check the situation.", "Complete the task described in the mission briefing.", "Confirm the result and report back to the team."],
		"required_action": "",
		"travel_mode": "walk"
	}
}


# Reusable variation pools. Their Cartesian combinations produce thousands of
# distinct task profiles without adding thousands of hand-written mission files.
const TASK_VARIATION_POOLS := {
	"movement": ["steady controlled movement", "careful movement through the area", "short controlled movement bursts", "team-paced travel", "quiet and deliberate movement", "maintain a consistent travel pace", "adjust movement to the terrain", "keep movement within the safe route"],
	"terrain": ["forest trail", "rocky ridge", "riverbank path", "wetland boardwalk", "open grassland", "mountain pass", "woodland clearing", "coastal track"],
	"weather": ["clear conditions", "light rain", "morning mist", "strong crosswind", "warm afternoon", "cool evening", "overcast skies", "post-storm ground"],
	"route": ["follow the marked safe route", "use the outer trail markers", "check each visible waypoint", "stay on firm ground", "keep to the signed access path", "follow the river-side markers", "use the open passage", "return by the confirmed route"],
	"pace": ["normal pace", "measured pace", "time-aware pace", "team-safe pace"],
	"awareness": ["watch for changing ground", "check surroundings at each turn", "keep the route marker in view", "maintain awareness of nearby people and wildlife", "confirm the next waypoint before moving"],
	"support": ["keep the team informed", "preserve essential supplies", "keep the rescue route clear", "maintain a safe distance from wildlife", "use only available field equipment"],
	"verification": ["confirm the objective at the destination", "check the result before leaving", "report the completed hand-off", "verify the route is clear", "confirm the team is accounted for"]
}


static func _action_detail_options(task_kind: String) -> Array[String]:
	var options: Dictionary = {
		"vehicle": ["drive the full marked route", "control speed through every bend", "pass each road checkpoint", "avoid obstacles and keep the vehicle stable", "reach the destination before parking", "maintain safe distance from traffic", "carry the assigned passengers or cargo", "park inside the marked arrival zone"],
		"motorcycle": ["ride the full marked route", "steer around trail hazards", "pass each riding checkpoint", "keep the motorcycle balanced", "control speed on rough ground", "avoid collisions with people and wildlife", "reach the finish before parking", "park inside the marked arrival zone"],
		"boat": ["pilot through the marked channel", "pass each buoy checkpoint", "avoid shallow water and rocks", "keep the boat inside the safe channel", "approach the correct dock", "control speed near the landing", "secure passengers or cargo", "dock and disembark at the destination"],
		"race": ["pass every race checkpoint", "keep control through each turn", "avoid collisions and route cuts", "maintain a steady racing line", "reach the finish beacon", "cross the finish under control", "stop inside the result area", "complete the full circuit"],
		"sprint": ["run continuously between checkpoints", "maintain a fast controlled pace", "pass the checkpoint without leaving the route", "reach the finish marker on foot", "avoid stopping before the finish", "follow the full running route", "keep clear of other trail users", "finish with a controlled stop"],
		"swimming": ["enter at the safe water point", "swim through the marked channel", "keep steering toward the far bank", "avoid the unsafe current", "reach the far-side exit", "climb onto dry ground", "continue to the far-bank marker", "complete the crossing without teleporting"],
		"water": ["check the current before crossing", "use the marked safe crossing", "follow the bank-side route", "reach the far-side waypoint", "keep the team on firm ground", "use the available boat crossing", "avoid entering unsafe water", "confirm the safe exit point"],
		"flight": ["reach the marked launch point", "follow the elevated route", "stay clear of terrain obstacles", "reach the rescue platform", "land inside the marked zone", "complete a controlled landing", "continue on foot after landing", "confirm the landing at the objective"],
		"airlift": ["board the authorised aircraft", "follow the marked flight corridor", "maintain a safe approach", "reach the assigned landing zone", "land without leaving the zone", "disembark at the destination", "complete the passenger hand-off", "confirm the aircraft route is clear"],
		"teleport": ["use the authorised teleport point", "arrive at the checked landing zone", "continue on foot after arrival", "avoid repeated unnecessary jumps", "confirm the far-side route is reachable", "reach the objective after teleporting", "keep teleport use within the mission area", "verify the landing before proceeding"],
		"combat": ["identify the actual hostile threat", "use cover before engaging", "keep civilians clear of the encounter", "stop the hostile encounter", "confirm the threat is no longer active", "secure the objective after the encounter", "avoid harming wildlife or bystanders", "reach the marked safe point after engagement"],
		"rescue": ["reach the actual rescue point", "use the available rescue equipment", "complete the rescue action", "guide the person to the safe hand-off", "confirm the rescued party is safe", "keep the rescue route clear", "account for the rescue team", "report the completed hand-off"],
		"delivery": ["collect the marked supply crate", "carry the recovered cargo to the destination", "return to the hand-off marker", "hand over the cargo", "confirm the receiver accepts the supply", "keep the cargo with the team", "complete the destination hand-off", "verify the delivery before leaving"],
		"companion": ["follow the companion's last safe trail", "approach calmly and keep a safe distance", "check the companion's condition", "complete the care interaction", "guide the companion to the safe marker", "confirm the companion stays with the team", "avoid frightening nearby wildlife", "report the safe reunion"],
		"plant": ["inspect the marked species", "check soil and water conditions", "protect the seedling from foot traffic", "complete the nursery-care interaction", "record the plant condition", "identify the correct habitat zone", "leave roots and flowers undisturbed", "confirm the plot is safe"],
		"cave": ["check the entrance marker", "follow the lit safe passage", "inspect the marked cave feature", "avoid unstable edges", "keep the exit route in view", "reach the next cave waypoint", "return by the confirmed passage", "report the discovery"],
		"storm": ["check the latest weather warning", "follow the high-ground route", "inspect the shelter supplies", "confirm the team headcount", "secure the marked shelter area", "avoid exposed storm routes", "check the emergency beacon", "report the all-clear"],
		"community": ["check in with the local guide", "reach the community meeting point", "deliver the requested assistance", "coordinate the volunteer group", "confirm accessibility of the route", "check that supplies reached the group", "record the community request", "close the visit with the guide"],
		"engineering": ["inspect the marked structure", "check the work-zone safety boundary", "reach the correct repair point", "complete the approved field interaction", "verify the installation or repair", "check the access route remains clear", "confirm the structure is safe", "report the work result"]
	}
	var selected: Array = options.get(task_kind, [
		"reach the actual objective point", "complete the described field action", "verify the result before leaving", "follow the marked route", "keep the team accounted for", "use the available field equipment", "confirm the safe hand-off", "report the completed objective"
	])
	var result: Array[String] = []
	for item in selected:
		result.append(String(item))
	return result


static func generated_variation_capacity() -> int:
	var capacity := 8
	for values in TASK_VARIATION_POOLS.values():
		capacity *= values.size()
	return capacity


static func build_task_variation_profile(mission: Dictionary, scene_id: String, task_kind: String, task_index: int) -> Dictionary:
	# Stable per mission/scene selection means saved missions retain the same
	# variation after reload instead of silently changing their instructions.
	var seed_text := "%s|%s|%s|%s" % [
		String(mission.get("mission_run_id", mission.get("mission_variable_id", mission.get("mission_template_id", "operation")))),
		scene_id, task_kind, str(task_index)
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(seed_text.hash()) + 1
	var profile: Dictionary = {}
	var variation_key: Array[String] = []
	for pool_name in TASK_VARIATION_POOLS.keys():
		var values: Array = TASK_VARIATION_POOLS[pool_name]
		var selected := String(values[rng.randi_range(0, values.size() - 1)])
		profile[String(pool_name)] = selected
		variation_key.append(selected)
	var action_options := _action_detail_options(task_kind)
	profile["action_detail"] = action_options[rng.randi_range(0, action_options.size() - 1)]
	profile["action_detail_option_count"] = action_options.size()
	profile["variant_id"] = str(absi(seed_text.hash()))
	profile["task_kind"] = task_kind
	profile["generated_from_reusable_pools"] = true
	profile["combination_capacity"] = generated_variation_capacity()
	return profile


static func variation_guidance(profile: Dictionary) -> String:
	var parts: Array[String] = []
	for key in ["movement", "terrain", "weather", "route", "pace", "awareness", "support", "action_detail", "verification"]:
		var value := String(profile.get(key, "")).strip_edges()
		if not value.is_empty():
			parts.append(value)
	return "Field variation: " + "; ".join(PackedStringArray(parts)) + "."


# Only actions actually reported by Main.gd may hard-gate a mission stage.
# Walking, climbing, boarding and docking are travel/interaction requirements;
# they must not be treated as completed until the live scene confirms them.
const ACTION_BINDINGS := {
	"combat": ["attack", "fire"],
	"sprint": ["sprint"],
	"flight": ["flight"],
	"teleport": ["teleport"],
	"vehicle": ["vehicle"],
	"water": ["inspect"],
	"swim": ["swim"],
	"rescue": ["rescue"],
	"repair": ["service"],
	"delivery": ["delivery", "service"],
	"pickup": ["pickup"],
	"search": ["inspect"],
	"observation": ["inspect"],
	"wildlife": ["inspect"],
	"survival": ["eat", "drink", "rest"],
	"exploration": ["inspect"],
	"construction": ["service"],
	"evacuation": ["inspect"],
	"interact": ["inspect"],
	"companion": ["inspect"],
	"plant": ["inspect"],
	"cave": ["inspect"],
	"storm": ["inspect"],
	"community": ["inspect"],
	"engineering": ["service", "inspect"],
	"jump": ["jump"],
}


static func action_matches(required_action: String, performed_action: String) -> bool:
	var required := required_action.to_lower().strip_edges()
	var performed := performed_action.to_lower().strip_edges()
	if required.is_empty() or performed.is_empty():
		return false
	var aliases: Array = ACTION_BINDINGS.get(required, [required])
	return performed in aliases


static func completion_route_for(required_action: String) -> String:
	return "gameplay_action" if not required_action.is_empty() else "mission_decision_and_extraction"


static func _has_any(value: String, keywords: Array) -> bool:
	var normalized := value.to_lower()
	for keyword in keywords:
		if normalized.contains(String(keyword)):
			return true
	return false


static func template_id_for(mission_type: String) -> String:
	var value := mission_type.to_lower()
	if _has_any(value, ["battle royale", "island survival", "island battle", "island operation"]):
		return "island_survival"
	if _has_any(value, ["island extraction", "island evacuation", "island escape"]):
		return "island_extraction"
	if _has_any(value, ["hostage", "bandit", "poacher", "smuggler", "ambush", "raider", "blockade", "checkpoint", "hostile", "gang", "defence patrol", "defense patrol", "under hostile fire", "infiltration", "raid", "defence", "defense", "armed robbery", "interception", "intercept", "hostile clearance"]):
		return "combat"
	if _has_any(value, ["motorcycle", "streetbike", "bike race", "motorbike"]):
		return "motorcycle"
	if _has_any(value, ["boat race", "boat pilot", "river boat", "boat route", "ferry navigation"]):
		return "boat"
	if _has_any(value, ["chase", "pursuit", "intercept route", "time trial"]):
		return "chase"
	if _has_any(value, ["parkour", "obstacle course", "rooftop run", "climbing course"]):
		return "parkour"
	if _has_any(value, ["stealth", "sneak", "undetected", "infiltration route"]):
		return "stealth"
	if _has_any(value, ["puzzle", "code sequence", "mechanism", "ancient lock"]):
		return "puzzle"
	if _has_any(value, ["race", "racing", "circuit lap", "grand prix"]):
		return "race"
	if _has_any(value, ["sprint", "running", "foot race", "timed run"]):
		return "sprint"
	if _has_any(value, ["airlift", "airstrip", "helicopter", "aircraft", "aerial rescue"]):
		return "airlift"
	if _has_any(value, ["vehicle", "driving", "road convoy", "truck route", "car route", "motor transport"]):
		return "vehicle"
	if _has_any(value, ["teleport"]):
		return "teleport"
	if _has_any(value, ["flight", "canopy rescue", "rooftop rescue", "sky rescue"]):
		return "flight"
	if _has_any(value, ["swimming", "swim challenge", "swim across", "underwater crossing"]):
		return "swimming"
	if _has_any(value, ["river crossing", "flood", "ferry", "water rescue", "waterway", "riverbank", "lagoon", "coastal", "boat"]):
		return "water"
	if _has_any(value, ["snow", "snowfield", "snowstorm", "black ice", "glacier", "avalanche", "winter trek", "frozen pass"]):
		return "snow"
	if _has_any(value, ["companion", "puppy", "dog care", "cat care", "animal companion", "pet reunion"]):
		return "companion"
	if _has_any(value, ["plant", "flower", "seedling", "nursery", "sapling", "garden care", "seed bank"]):
		return "plant"
	if _has_any(value, ["cave", "cavern", "underground passage", "cave exploration"]):
		return "cave"
	if _has_any(value, ["storm", "thunderstorm", "shelter check", "weather emergency", "lightning alert"]):
		return "storm"
	if _has_any(value, ["community", "village assistance", "school visit", "community event", "volunteer coordination"]):
		return "community"
	if _has_any(value, ["engineering", "bridge inspection", "structural check", "ropeway anchor", "field installation"]):
		return "engineering"
	if _has_any(value, ["survival", "shelter", "food supplies", "clean water supply", "storm camp", "cooking", "clean-water", "water purification"]):
		return "survival"
	if _has_any(value, ["evacuation", "shelter support", "safe-return", "safe return", "crowd guidance", "emergency assistance", "fire perimeter", "route diversion", "crowd assistance", "crowd surge", "passenger assistance", "safe pickup", "hazardous spill", "welfare check", "perimeter support", "blackout", "storm-damaged", "platform response", "storm diversion", "lift emergency"]):
		return "evacuation"
	if _has_any(value, ["rescue", "lost hiker", "missing child", "stranded", "reunion", "patient transport", "breakdown escort"]):
		return "rescue"
	if _has_any(value, ["delivery", "convoy", "supply run", "caravan", "bus route", "ambulance route", "restock", "courier", "supply escort", "supply transfer", "emergency supply", "water restock", "meal delivery"]):
		return "delivery"
	if _has_any(value, ["repair", "maintenance", "restoration", "signal relay", "radio relay", "traffic signal", "power-grid", "equipment recovery", "calibration", "signal failure", "backup power", "generator test", "power outage", "battery replacement", "beacon repair", "lantern recovery", "tool recovery"]):
		return "repair"
	if _has_any(value, ["construction", "shelter building", "bridge building", "bridge repair", "nursery care", "irrigation", "route clearance", "station setup", "waste recovery", "wheelchair route", "path repair"]):
		return "construction"
	if _has_any(value, ["search", "missing", "lost property", "lost equipment", "beacon investigation", "scent trail", "recovery", "investigation", "evidence documentation", "lost card", "lost debit"]):
		return "search"
	if _has_any(value, ["camera", "birdwatch", "observation", "survey", "inspection", "patrol", "stock check", "safety check", "safety inspection", "habitat protection", "watch", "trail check", "assessment", "monitoring", "census", "recording", "sampling", "accessibility review", "accessibility check", "perimeter", "water-quality", "fire watch", "smoke monitoring", "runway beacon check", "platform accessibility", "logging camp", "river surge"]):
		return "observation"
	if _has_any(value, ["exploration", "discovery", "ruin", "cave", "treasure", "puzzle", "navigation", "canyon", "expedition", "outpost investigation"]):
		return "exploration"
	if _has_any(value, ["wildlife", "animal", "bird", "habitat", "poacher", "forest nursery", "species", "turtle nesting", "predator", "biodiversity", "seed bank", "canopy"]):
		return "wildlife"
	if _has_any(value, ["guest assistance"]):
		return "interact"
	return "general"


static func get_template(mission_type: String) -> Dictionary:
	var template_id := template_id_for(mission_type)
	var template: Dictionary = TASK_TEMPLATES.get(template_id, TASK_TEMPLATES["general"])
	var result: Dictionary = template.duplicate(true)
	result["id"] = template_id
	return result


static func build_catalog(mission_types: Array, tactical_types: Array = []) -> Dictionary:
	var catalog: Dictionary = {}
	for field_type in mission_types:
		var field_name := String(field_type)
		catalog[field_name] = get_template(field_name)
	for tactical_type in tactical_types:
		var tactical_name := String(tactical_type)
		catalog[tactical_name] = get_template(tactical_name)
	return catalog


static func build_interface_blueprint(mission_type: String) -> Dictionary:
	var template_id := template_id_for(mission_type)
	var display_names := {
		"combat": "TACTICAL OPERATION",
		"sprint": "RUNNING CHALLENGE",
		"extraction": "SAFE EXTRACTION",
		"rescue": "RESCUE OPERATION",
		"search": "SEARCH OPERATION",
		"vehicle": "VEHICLE OPERATION",
		"airlift": "AIR SUPPORT OPERATION",
		"water": "WATER ROUTE OPERATION",
		"swimming": "SWIMMING OPERATION",
		"snow": "ALPINE SURVIVAL OPERATION",
		"survival": "SURVIVAL OPERATION",
		"repair": "ENGINEERING OPERATION",
		"evacuation": "EVACUATION OPERATION",
		"delivery": "SUPPLY OPERATION",
		"construction": "FIELD ENGINEERING",
		"observation": "RECONNAISSANCE",
		"exploration": "EXPLORATION",
		"wildlife": "WILDLIFE OPERATION",
		"flight": "AERIAL RESCUE",
		"teleport": "GUARDIAN RESCUE",
		"motorcycle": "MOTORCYCLE OPERATION",
		"boat": "RIVER BOAT OPERATION",
		"chase": "PURSUIT OPERATION",
		"parkour": "OBSTACLE COURSE",
		"stealth": "STEALTH OPERATION",
		"puzzle": "MECHANISM CHALLENGE",
		"race": "RACE EVENT",
		"island_survival": "ISLAND SURVIVAL OPERATION",
		"island_extraction": "ISLAND EXTRACTION OPERATION",
		"interact": "FIELD ASSISTANCE",
		"extraction": "SAFE EXTRACTION",
		"general": "FIELD OPERATION"
	}
	return {
		"profile": template_id,
		"operation_label": String(display_names.get(template_id, "FIELD OPERATION")),
		"layout": "tactical_mission_card",
		"panels": ["operation_header", "stage_progress", "primary_objective", "route_and_map", "context_actions", "extraction_status"],
		"visual_hierarchy": ["primary_objective", "stage_progress", "route_and_map", "context_actions"],
		"accessibility_order": ["operation_header", "primary_objective", "stage_progress", "route_and_map", "context_actions", "extraction_status"],
		"show_world_view": true,
		"keep_controls_compact": true,
		"screen_reader_summary": true
	}


static func _normalize_travel_mode(scene: Dictionary) -> String:
	# Main.gd enforces required_travel_mode, while older mission data uses travel_mode.
	# Read both names and write one canonical value back to the live scene.
	var value := String(scene.get("required_travel_mode", scene.get("travel_mode", "walk"))).to_lower().strip_edges()
	if value in ["car", "truck", "boat", "ground_vehicle"]:
		return "vehicle"
	if value in ["helicopter", "plane", "airlift"]:
		return "aircraft"
	if value in ["on_foot", "foot"]:
		return "walk"
	return value if value in ["walk", "vehicle", "aircraft", "teleport"] else "walk"


static func _task_kind_for_scene(context: String, required_action: String, travel_mode: String, fallback_kind: String) -> String:
	if required_action in ["combat", "sprint", "flight", "teleport", "rescue", "swim", "repair", "delivery", "search", "observation", "wildlife", "survival", "exploration", "construction", "evacuation", "interact"]:
		return required_action
	if _has_any(context, ["companion", "puppy", "dog care", "cat care", "pet reunion"]):
		return "companion"
	if _has_any(context, ["plant", "flower", "seedling", "nursery", "sapling", "garden care"]):
		return "plant"
	if _has_any(context, ["cave", "cavern", "underground passage"]):
		return "cave"
	if _has_any(context, ["storm", "thunderstorm", "shelter check", "weather emergency"]):
		return "storm"
	if _has_any(context, ["community", "village assistance", "school visit", "volunteer coordination"]):
		return "community"
	if _has_any(context, ["engineering", "structural check", "ropeway anchor", "field installation"]):
		return "engineering"
	if _has_any(context, ["sprint", "run the marked route", "running route", "dash to the marker"]):
		return "sprint"
	if travel_mode == "aircraft" or _has_any(context, ["helicopter", "aircraft", "airlift", "landing zone"]):
		return "airlift"
	if travel_mode == "vehicle" or _has_any(context, ["drive", "vehicle", "convoy", "road route", "board the truck", "board the car"]):
		return "vehicle"
	# A river or flood mission is not automatically a swimming mission.
	# Only explicit, safe swimming objectives may require the swim action.
	if _has_any(context, ["swimming", "swim across", "swim through", "swim to the", "swim the marked", "swim challenge"]):
		if not _has_any(context, ["do not swim", "never swim", "do not enter the water", "without entering the water", "stay on the bank"]):
			return "swimming"
	if _has_any(context, ["river crossing", "cross the river", "boat", "water route", "flooded", "waterway"]):
		return "water"
	if _has_any(context, ["extract", "extraction", "hand-off", "handover", "safe hand-off"]):
		return "extraction"
	if _has_any(context, ["combat", "hostile", "bandit", "raider", "poacher", "smuggler", "ambush", "attackers"]):
		return "combat"
	if _has_any(context, ["rescue", "stranded", "missing person", "missing child", "safe hand-off"]):
		return "rescue"
	if _has_any(context, ["evacuat", "assembly point", "clear the area", "shelter support"]):
		return "evacuation"
	if _has_any(context, ["repair", "restore", "fix the", "maintenance", "service the equipment"]):
		return "repair"
	if _has_any(context, ["construct", "build the shelter", "move materials", "field engineering"]):
		return "construction"
	if _has_any(context, ["collect the marked supply", "collect a supply crate", "gather field supplies", "pick up the marked supplies", "recover the supply crate"]):
		return "pickup"
	if _has_any(context, ["deliver", "supplies", "cargo", "transport", "hand over the cargo"]):
		return "delivery"
	if _has_any(context, ["wildlife", "animal", "habitat", "nest", "species", "animal tracks"]):
		return "wildlife"
	if _has_any(context, ["explore", "discovery", "discover", "cave", "ruin", "navigation", "collect the required clues"]):
		return "exploration"
	if _has_any(context, ["deliver", "supplies", "cargo", "transport"]):
		return "delivery"
	if _has_any(context, ["search", "track", "clue", "locate"]):
		return "search"
	if _has_any(context, ["observe", "inspect", "survey", "photograph", "record the"]):
		return "observation"
	if _has_any(context, ["wildlife", "animal", "habitat", "nest", "species"]):
		return "wildlife"
	if _has_any(context, ["evacuat", "assembly point", "safe exit"]):
		return "evacuation"
	if _has_any(context, ["construct", "build", "materials", "field engineering"]):
		return "construction"
	if _has_any(context, ["explore", "discover", "cave", "ruin", "navigation"]):
		return "exploration"
	return fallback_kind


static func _normalize_mission_scene_flow(source: Dictionary) -> Dictionary:
	# Repair incomplete generated scene data before the task catalogue is built.
	# Every stage receives a unique ID, readable briefing and a reachable next step.
	var mission := source.duplicate(true)
	var raw_scenes: Variant = mission.get("scenes", [])
	if typeof(raw_scenes) != TYPE_ARRAY:
		raw_scenes = []
	var normalized: Array = []
	var used_ids: Dictionary = {}
	var duplicate_count := 0
	var repaired_choice_count := 0
	var repaired_text_count := 0
	for scene_index in range(raw_scenes.size()):
		var raw_value: Variant = raw_scenes[scene_index]
		var scene: Dictionary = raw_value.duplicate(true) if typeof(raw_value) == TYPE_DICTIONARY else {}
		var original_id := String(scene.get("id", scene.get("scene_id", ""))).strip_edges()
		var scene_id := original_id
		if scene_id.is_empty():
			scene_id = "generated_scene_" + str(scene_index + 1)
			repaired_text_count += 1
		if used_ids.has(scene_id):
			duplicate_count += 1
			var suffix := 2
			var unique_id := scene_id + "_" + str(suffix)
			while used_ids.has(unique_id):
				suffix += 1
				unique_id = scene_id + "_" + str(suffix)
			scene_id = unique_id
		scene["id"] = scene_id
		used_ids[scene_id] = true
		var objective := String(scene.get("objective", scene.get("task", ""))).strip_edges()
		var briefing := String(scene.get("text", "")).strip_edges()
		if briefing.is_empty():
			briefing = objective if not objective.is_empty() else "Reach the marked field location, inspect the area and complete the assigned operation objective."
			repaired_text_count += 1
		if objective.is_empty():
			objective = briefing
			var sentences := objective.split(".")
			if not sentences.is_empty() and String(sentences[0]).strip_edges() != "":
				objective = String(sentences[0]).strip_edges()
			repaired_text_count += 1
		scene["text"] = briefing
		scene["objective"] = objective
		normalized.append(scene)
	var valid_ids: Dictionary = {}
	for scene in normalized:
		valid_ids[String(scene.get("id", ""))] = true
	for scene_index in range(normalized.size()):
		var scene: Dictionary = normalized[scene_index]
		var raw_choices: Variant = scene.get("c", [])
		var valid_choices: Array = []
		if typeof(raw_choices) == TYPE_ARRAY:
			for choice_value in raw_choices:
				if typeof(choice_value) != TYPE_ARRAY or choice_value.size() < 3:
					continue
				var target := String(choice_value[1]).strip_edges()
				if target != "END" and not valid_ids.has(target):
					continue
				if typeof(choice_value[2]) not in [TYPE_INT, TYPE_FLOAT]:
					continue
				valid_choices.append(choice_value.duplicate(true))
		var next_id := "END"
		if scene_index + 1 < normalized.size():
			next_id = String(normalized[scene_index + 1].get("id", "END"))
		var has_forward_route := false
		for valid_choice in valid_choices:
			if String(valid_choice[1]).strip_edges() == next_id:
				has_forward_route = true
				break
		if valid_choices.is_empty() or (next_id != "END" and not has_forward_route):
			valid_choices.append(["Continue to the next operation stage after completing this objective", next_id, 3])
			repaired_choice_count += 1
		scene["c"] = valid_choices
		normalized[scene_index] = scene
	mission["scenes"] = normalized
	var start_id := String(mission.get("start", "")).strip_edges()
	if normalized.is_empty():
		mission["start"] = ""
	elif not valid_ids.has(start_id):
		mission["start"] = String(normalized[0].get("id", ""))
		if start_id.is_empty():
			repaired_text_count += 1
	var all_scenes_have_choices := true
	var sequential_route_count := 0
	for normalized_index in range(normalized.size()):
		var normalized_scene: Dictionary = normalized[normalized_index]
		var choices_value: Variant = normalized_scene.get("c", [])
		if typeof(choices_value) != TYPE_ARRAY or choices_value.is_empty():
			all_scenes_have_choices = false
			continue
		if normalized_index + 1 < normalized.size():
			var expected_next_id := String(normalized[normalized_index + 1].get("id", ""))
			for route_value in choices_value:
				if typeof(route_value) == TYPE_ARRAY and route_value.size() >= 2 and String(route_value[1]) == expected_next_id:
					sequential_route_count += 1
					break
	mission["mission_scene_repair_audit"] = {
		"source_scene_count": raw_scenes.size(),
		"normalized_scene_count": normalized.size(),
		"duplicate_scene_ids_repaired": duplicate_count,
		"missing_briefings_or_objectives_repaired": repaired_text_count,
		"missing_or_invalid_choice_routes_repaired": repaired_choice_count,
		"start_route_repaired": start_id != String(mission.get("start", "")),
		"all_scenes_have_unique_ids": normalized.size() == used_ids.size(),
		"all_scenes_have_choices": all_scenes_have_choices,
		"sequential_stage_routes": sequential_route_count,
		"all_nonfinal_scenes_reach_next_stage": sequential_route_count == maxi(0, normalized.size() - 1)
	}
	return mission


static func refresh_generated_tasks(source: Dictionary) -> Dictionary:
	var mission := _normalize_mission_scene_flow(source)
	var mission_type := String(mission.get("mission_type", ""))
	var template_id := template_id_for(mission_type)
	var scenario_task_value: Variant = mission.get("mission_task_template", {})
	if typeof(scenario_task_value) == TYPE_DICTIONARY:
		var scenario_family := String(scenario_task_value.get("family", "")).strip_edges()
		if scenario_family in TASK_TEMPLATES:
			template_id = scenario_family
	var scenes: Array = mission.get("scenes", [])
	var generated: Array[Dictionary] = []
	var seen_scene_ids: Dictionary = {}
	var scene_task_map: Dictionary = {}
	var eligible_scene_count := 0
	var action_bound_task_count := 0
	var mission_flow_task_count := 0
	var normalized_action_count := 0

	for scene_index in range(scenes.size()):
		var scene_value: Variant = scenes[scene_index]
		if typeof(scene_value) != TYPE_DICTIONARY:
			continue
		var scene: Dictionary = scene_value.duplicate(true)
		var scene_id := String(scene.get("id", scene.get("scene_id", ""))).strip_edges()
		if scene_id.is_empty() or seen_scene_ids.has(scene_id):
			continue
		seen_scene_ids[scene_id] = true
		eligible_scene_count += 1

		var objective := String(scene.get("objective", scene.get("task", ""))).replace("{PLAYER}", "the field ranger").strip_edges()
		if objective.is_empty():
			var scene_text := String(scene.get("text", "")).replace("{PLAYER}", "the field ranger").strip_edges()
			var sentences := scene_text.split(".")
			objective = String(sentences[0]).strip_edges() if not sentences.is_empty() else ""
		if objective.is_empty():
			objective = "Reach the marked location, complete the assigned field objective and confirm the result."

		var required_action := String(scene.get("required_action", "")).to_lower().strip_edges()
		# Normalize authored aliases to the exact action names consumed by Main.gd.
		# Otherwise a task can appear supported while its live gameplay tracker
		# watches for a different action name.
		var authored_action := required_action
		var action_aliases := {
			# General water-route missions can use a safe bank/boat route;
			# only explicit swimming missions require the swim gameplay action.
			"water": "inspect",
			"swimming": "swim",
			"attack": "combat",
			"fire": "combat",
			"service": "repair",
			"collect": "pickup",
			"gather": "pickup",
			"supplies_pickup": "pickup"
		}
		required_action = String(action_aliases.get(required_action, required_action))
		if authored_action != required_action:
			normalized_action_count += 1
		var travel_mode := _normalize_travel_mode(scene)
		var context := (objective + " " + String(scene.get("text", ""))).to_lower()
		var task_kind := _task_kind_for_scene(context, required_action, travel_mode, template_id)
		if task_kind == "delivery" and template_id == "delivery":
			travel_mode = "vehicle"
		# Resolve task-to-gameplay links centrally so generated tasks do not need
		# one-off wiring. Only mechanics already exposed by the game are hard-gated.
		if required_action.is_empty() and task_kind in ["sprint", "combat", "flight", "teleport"]:
			required_action = task_kind
		elif required_action.is_empty() and task_kind == "pickup":
			required_action = "pickup"
		elif required_action.is_empty() and task_kind == "vehicle":
			required_action = "vehicle"
			travel_mode = "vehicle"
		elif required_action.is_empty() and task_kind == "swimming":
			required_action = "swim"
		elif required_action.is_empty() and task_kind in ["motorcycle", "boat", "race"]:
			required_action = "vehicle"
			travel_mode = "vehicle"
		elif required_action.is_empty() and task_kind == "chase":
			required_action = "vehicle" if travel_mode == "vehicle" else "sprint"
			if travel_mode == "vehicle":
				travel_mode = "vehicle"
		elif required_action.is_empty() and task_kind == "parkour":
			required_action = "jump"
		elif required_action.is_empty() and task_kind == "puzzle":
			required_action = "interact"
		elif required_action.is_empty() and task_kind in ["repair", "delivery", "search", "observation", "wildlife", "survival", "exploration", "construction", "evacuation", "companion", "plant", "cave", "storm", "community", "engineering"]:
			required_action = task_kind
		if required_action == "rescue" and scene_id not in ["c20", "s_rescue_plan"]:
			required_action = ""
		if not ACTION_BINDINGS.has(required_action):
			required_action = ""
		if required_action.is_empty():
			mission_flow_task_count += 1
		else:
			action_bound_task_count += 1
		var task_id := "task_" + str(generated.size() + 1)
		var task_location := String(scene.get("set", mission.get("setting", "field")))

		# Keep the generated task and the scene consumed by MissionController/Main identical.
		# This is important because the HUD, movement gates and mission choices read scene data.
		scene["id"] = scene_id
		scene["objective"] = objective
		scene["travel_mode"] = travel_mode
		scene["required_travel_mode"] = travel_mode
		# MissionController reads required_action directly from the live scene.
		# Persist the normalized binding here so generated tasks are actually gated
		# by the action reported from gameplay, rather than only in the task catalogue.
		scene["required_action"] = required_action
		scene["task_id"] = task_id
		scene["task_kind"] = task_kind
		scene["task_objective"] = objective
		scene["task_completion_route"] = completion_route_for(required_action)
		scene["task_action_binding"] = required_action
		scenes[scene_index] = scene

		var variation_profile := build_task_variation_profile(mission, scene_id, task_kind, generated.size())
		var variation_text := variation_guidance(variation_profile)
		scene["task_variation_profile"] = variation_profile
		scene["task_variation_guidance"] = variation_text
		scenes[scene_index] = scene
		var task := {
			"id": task_id,
			"scene_id": scene_id,
			"kind": task_kind,
			"objective": objective,
			"location": task_location,
			"required_action": required_action,
			"authored_action": authored_action,
			"action_was_normalized": authored_action != required_action,
			"completion_route": completion_route_for(required_action),
			"action_binding": required_action,
			"mapping_status": "mapped_action" if not required_action.is_empty() else "mapped_mission_flow",
			"mapping_reason": "supported_gameplay_action" if not required_action.is_empty() else "scene_decision_and_extraction_flow",
			"auto_connected": true,
			"travel_mode": travel_mode,
			"required_travel_mode": travel_mode,
			"optional": scene_id in ["s2_bonus", "s_world_event"],
			"scenario_template_id": String(mission.get("mission_template_id", "")),
			"mission_variable_id": String(mission.get("mission_variable_id", "")),
			"variation_profile": variation_profile,
			"variation_guidance": variation_text,
			"requires_full_mission_completion": true,
			"final_result_requires_mission_flow": true
		}
		generated.append(task)
		scene_task_map[scene_id] = task_id

	var base_template: Dictionary = TASK_TEMPLATES.get(template_id, TASK_TEMPLATES["general"]).duplicate(true)
	base_template["id"] = template_id
	var generated_steps: Array = []
	for task in generated:
		generated_steps.append(String(task.get("objective", "")))
	if not generated_steps.is_empty():
		base_template["steps"] = generated_steps
	base_template["generated"] = true
	base_template["task_count"] = generated.size()
	mission["scenes"] = scenes
	mission["task_template_id"] = template_id
	mission["task_template"] = base_template
	mission["mission_interface"] = build_interface_blueprint(mission_type)
	mission["generated_tasks"] = generated
	mission["scene_task_map"] = scene_task_map
	mission["task_generation"] = {
		"mode": "mission_context_plus_reusable_variations",
		"source": "live_mission_scenes",
		"task_count": generated.size(),
		"scene_repair_audit": mission.get("mission_scene_repair_audit", {}),
		"scene_count": eligible_scene_count,
		"scenario_template_id": String(mission.get("mission_template_id", "")),
		"mission_variable_id": String(mission.get("mission_variable_id", "")),
		"variable_pool_size": int(mission.get("mission_variable_pool", 0)),
		"action_bound_task_count": action_bound_task_count,
		"normalized_action_count": normalized_action_count,
		"mission_flow_task_count": mission_flow_task_count,
		"uses_manual_task_entries": false,
		"auto_generates_tasks": true,
		"reusable_variation_pool_count": TASK_VARIATION_POOLS.size(),
		"variation_combination_capacity": generated_variation_capacity(),
		"action_specific_variation_options_per_kind": 8,
		"variation_is_deterministic_per_scene": true,
		"auto_connects_supported_actions": true,
		"vehicle_requires_drive_and_disembark_at_destination": true,
		"all_tasks_require_full_mission_flow": true,
		"unbound_tasks_use_mission_flow": true,
		"unmapped_scene_count": maxi(0, eligible_scene_count - scene_task_map.size()),
		"mission_flow_fallback_count": mission_flow_task_count,
		"mapping_audit_complete": generated.size() == eligible_scene_count and scene_task_map.size() == eligible_scene_count and eligible_scene_count > 0,
		"auto_connection_complete": generated.size() == action_bound_task_count + mission_flow_task_count and generated.size() == eligible_scene_count and eligible_scene_count > 0,
		"scene_mapping_complete": generated.size() == eligible_scene_count and eligible_scene_count > 0
	}
	return mission

static func task_for_scene(mission: Dictionary, scene_id: String) -> Dictionary:
	var tasks: Array = mission.get("generated_tasks", [])
	for task_value in tasks:
		if typeof(task_value) == TYPE_DICTIONARY and String(task_value.get("scene_id", "")) == scene_id:
			return task_value.duplicate(true)
	return {}


static func apply_to_mission(source: Dictionary) -> Dictionary:
	var mission := source.duplicate(true)
	var mission_type := String(mission.get("mission_type", ""))
	var template := get_template(mission_type)
	mission["task_template_id"] = String(template.get("id", "general"))
	mission["task_template"] = template.duplicate(true)
	mission["mission_interface"] = build_interface_blueprint(mission_type)
	var scenes: Array = mission.get("scenes", [])
	var travel_mode := String(template.get("travel_mode", "walk"))
	if not scenes.is_empty() and travel_mode in ["vehicle", "aircraft"]:
		var first_scene: Dictionary = scenes[0].duplicate(true)
		first_scene["travel_mode"] = travel_mode
		if travel_mode == "aircraft":
			first_scene["objective"] = "Board the rescue aircraft and reach the marked landing point."
			first_scene["text"] = String(first_scene.get("text", "")) + " The rescue aircraft is waiting nearby. Board it and follow the flight route to the designated landing area."
		else:
			first_scene["objective"] = "Board a suitable vehicle and travel along the marked route to the operation area."
			first_scene["text"] = String(first_scene.get("text", "")) + " A suitable vehicle is available nearby. Use it to reach the operation area along the marked route."
		scenes[0] = first_scene
	var required_action := String(template.get("required_action", ""))
	if required_action in ["flight", "teleport"]:
		for scene_index in range(scenes.size()):
			var movement_scene: Dictionary = scenes[scene_index].duplicate(true)
			if String(movement_scene.get("id", "")) != "s3":
				continue
			movement_scene["required_action"] = required_action
			if required_action == "teleport":
				movement_scene["objective"] = "Use Guardian Teleport to cross the marked broken route and reach the rescue side."
				movement_scene["text"] = String(movement_scene.get("text", "")) + " The broken crossing blocks the rescue route. Use Guardian Teleport to reach the far side and continue the rescue."
			else:
				movement_scene["objective"] = "Use Skybreak Flight to reach the marked high canopy rescue platform and land safely."
				movement_scene["text"] = String(movement_scene.get("text", "")) + " The rescue platform is beyond the damaged route. Use Skybreak Flight and land safely beside the team."
			scenes[scene_index] = movement_scene
	mission["scenes"] = scenes
	return mission
