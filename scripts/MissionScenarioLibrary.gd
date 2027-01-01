class_name MissionScenarioLibrary
extends RefCounted
## Lazy, deterministic mission variation. The 80,000 combinations are calculated
## from compact templates; they are not stored as 80,000 large mission objects.

const TOTAL_VARIABLES := 80000
const WILDERNESS_VARIABLES := 60000
const CITY_VARIABLES := 20000
const VARIANTS_PER_TEMPLATE := 2500
const VARIANT_MODIFIERS := ["with radio confirmation","with team coordination","after a route check","using the alternate safe approach"]

const WILDERNESS_TEMPLATES := [
	{"id":"forest_rescue","family":"rescue","action":"rescue","travel":"walk","verbs":["locate","stabilise","escort","reunite","extract"],"targets":["lost ranger","injured hiker","stranded camper","missing guide","wildlife responder"],"routes":["fern trail","ridge path","riverbank route","canopy walkway","ranger track"],"conditions":["after monsoon rain","at dawn","during thick mist","near sunset","under a clear night sky"]},
	{"id":"forest_combat","family":"combat","action":"combat","travel":"walk","verbs":["intercept","secure","disarm","contain","protect"],"targets":["raider group","smuggler team","hostile outpost","stolen supply cache","blocked ranger post"],"routes":["watchtower approach","rock cover route","old forest road","bamboo perimeter","marked service trail"],"conditions":["during a storm warning","at night","in dry-season dust","after heavy rain","at first light"]},
	{"id":"forest_sprint","family":"sprint","action":"sprint","travel":"walk","verbs":["race","dash","carry","relay","reach"],"targets":["emergency beacon","first-aid cache","radio point","rescue flag","safe assembly marker"],"routes":["sal grove trail","open meadow track","forest switchback","bamboo corridor","ridge footpath"],"conditions":["before the rain arrives","during morning mist","at sunset","after a radio alert","under clear skies"]},
	{"id":"forest_vehicle","family":"vehicle","action":"vehicle","travel":"vehicle","verbs":["drive","escort","transport","patrol","deliver"],"targets":["medical supplies","rescue crew","water tanks","repair equipment","evacuation team"],"routes":["ranger service road","valley track","forest perimeter road","village access road","mountain pass"],"conditions":["after a landslide warning","during light rain","at night","at dawn","in clear weather"]},
	{"id":"forest_swim","family":"swimming","action":"swim","travel":"walk","verbs":["swim","cross","reach","retrieve","guide"],"targets":["far-bank rescue marker","floating supply case","river guide","stranded ranger","water safety beacon"],"routes":["supervised river lane","marked lake lane","shallow training channel","guided waterfall pool lane","safe island crossing"],"conditions":["with a guide and life jacket","after current inspection","during calm weather","at daylight","after the safety signal"]},
	{"id":"forest_water_rescue","family":"rescue","action":"rescue","travel":"walk","verbs":["throw","guide","recover","evacuate","handover"],"targets":["riverbank visitor","flood shelter group","boat crew","wetland ranger","lost child with guardian"],"routes":["high riverbank","marked boat landing","raised footbridge","dry evacuation path","ranger rescue platform"],"conditions":["during rising water","after a weather alert","at daylight","under ranger supervision","after the current is checked"]},
	{"id":"forest_wildlife","family":"wildlife","action":"wildlife","travel":"walk","verbs":["observe","document","protect","count","monitor"],"targets":["elephant corridor","tiger habitat","bird nesting site","turtle nesting ground","otter pool"],"routes":["observation hide","camera station path","quiet forest trail","wetland boardwalk","wildlife buffer route"],"conditions":["without approaching animals","during migration season","at dawn","after rainfall","during a quiet night"]},
	{"id":"forest_search","family":"search","action":"search","travel":"walk","verbs":["trace","inspect","recover","identify","verify"],"targets":["missing beacon","research notebook","lost equipment","fresh tracks","supply marker"],"routes":["fern trail","cave entrance path","river bend","old ranger road","canopy platform"],"conditions":["after a radio ping","during mist","at first light","after a storm","before nightfall"]},
	{"id":"forest_explore","family":"exploration","action":"exploration","travel":"walk","verbs":["map","discover","survey","document","navigate"],"targets":["hidden waterfall","ancient ruin","cave chamber","crystal canyon","forgotten lookout"],"routes":["marked discovery trail","cave-safe boundary","ridge route","streamside path","canopy walkway"],"conditions":["with the map and radio","after checking weather","at dawn","during golden hour","under moonlight"]},
	{"id":"forest_repair","family":"repair","action":"repair","travel":"walk","verbs":["repair","restore","calibrate","replace","reconnect"],"targets":["radio relay","warning beacon","rope bridge handrail","water pump","wildlife camera"],"routes":["service platform","ranger station path","bridge access deck","spring maintenance trail","lookout stairs"],"conditions":["after an equipment check","with a ranger partner","during daylight","after a storm","before the next patrol"]},
	{"id":"forest_delivery","family":"delivery","action":"delivery","travel":"vehicle","verbs":["deliver","transport","restock","escort","transfer"],"targets":["clinic supplies","clean water","seedling crates","rescue ropes","first-aid kits"],"routes":["forest service road","village trailhead","mountain access road","ranger depot route","river ferry landing"],"conditions":["before supplies run low","during light rain","at dawn","after a radio request","before nightfall"]},
	{"id":"forest_survival","family":"survival","action":"survival","travel":"walk","verbs":["prepare","ration","purify","shelter","recover"],"targets":["clean water station","storm shelter","emergency food cache","dry camp","first-aid point"],"routes":["safe camp perimeter","spring access path","shelter clearing","marked ridge trail","ranger rest stop"],"conditions":["during a weather alert","before nightfall","after a long trek","during cold rain","at sunrise"]},
	{"id":"forest_build","family":"construction","action":"construction","travel":"walk","verbs":["build","reinforce","restore","clear","install"],"targets":["rain shelter","footbridge rail","wildlife crossing","seedling nursery","trail warning sign"],"routes":["approved work zone","stable river terrace","ranger nursery","marked trail junction","shelter clearing"],"conditions":["after a safety inspection","with the ranger crew","during daylight","after rainfall","before the next storm"]},
	{"id":"forest_evacuation","family":"evacuation","action":"evacuation","travel":"walk","verbs":["guide","evacuate","account for","escort","assemble"],"targets":["camp visitors","research team","village families","trail hikers","shelter residents"],"routes":["high-ground path","ranger assembly point","marked footbridge","dry ridge trail","safe shelter road"],"conditions":["during a flood alert","after a storm warning","before nightfall","with the ranger team","after headcount"]},
	{"id":"forest_observation","family":"observation","action":"observation","travel":"walk","verbs":["inspect","record","measure","photograph","verify"],"targets":["water quality","weather station","riverbank erosion","forest canopy","trail condition"],"routes":["survey marker line","river observation deck","ridge station path","forest research loop","wetland boardwalk"],"conditions":["at scheduled survey time","after rainfall","at dawn","during clear weather","before the next patrol"]},
	{"id":"forest_flight","family":"flight","action":"flight","travel":"walk","verbs":["fly","reach","survey","retrieve","land at"],"targets":["canopy rescue platform","ridge beacon","remote medical drop","high lookout","stranded climber"],"routes":["marked launch pad","safe landing deck","ridge landing zone","canopy platform","ranger helipad"],"conditions":["after checking the landing beacon","with a clear flight corridor","during daylight","in calm wind","under ranger coordination"]},
	{"id":"forest_teleport","family":"teleport","action":"teleport","travel":"teleport","verbs":["teleport","cross","reach","extract","reconnect"],"targets":["stranded ranger","broken bridge platform","isolated rescue marker","far-side beacon","remote supply point"],"routes":["authorised teleport pad","verified landing platform","marked rescue room","far-bank landing zone","ranger return pad"],"conditions":["only after the landing check","when the rescue gate is active","with a clear return point","after the team confirms need","inside the authorised zone"]},
	{"id":"forest_companion","family":"search","action":"search","travel":"walk","verbs":["track","locate","alert","guide","reunite"],"targets":["lost companion","missing ranger pack","hidden trail clue","distress signal","scent marker"],"routes":["quiet forest path","camp perimeter","marked scent trail","ranger station loop","safe stream crossing"],"conditions":["with the companion on a lead","without disturbing wildlife","after checking the radio","during daylight","at a calm pace"]},
	{"id":"forest_plant","family":"wildlife","action":"wildlife","travel":"walk","verbs":["identify","protect","collect approved samples from","water","restore"],"targets":["rare orchid patch","sal seedling nursery","lotus pond edge","pollinator garden","native flower meadow"],"routes":["botanical survey loop","nursery path","wetland boardwalk","forest education trail","marked garden bed"],"conditions":["without uprooting plants","during flowering season","after rainfall","at dawn","with the botanist"]},
	{"id":"forest_cave","family":"exploration","action":"exploration","travel":"walk","verbs":["survey","map","recover","inspect","mark"],"targets":["cave beacon","safe chamber","air monitor","rescue rope cache","underground spring"],"routes":["approved cave route","lit entrance path","survey boundary","marked chamber loop","ranger access deck"],"conditions":["after air checks","with a trained guide","when the cave is open","during daylight","after the water-level check"]},
	{"id":"forest_boat","family":"delivery","action":"delivery","travel":"vehicle","verbs":["pilot","escort","deliver","recover","guide"],"targets":["river rescue kit","island supplies","water-quality team","floating beacon","medical carrier"],"routes":["marked boat channel","ranger dock","calm lagoon lane","river landing","island supply pier"],"conditions":["after a weather check","with life jackets secured","during safe daylight","after channel clearance","with the boat guide"]},
	{"id":"forest_storm","family":"evacuation","action":"evacuation","travel":"walk","verbs":["secure","shelter","evacuate","inspect","restore"],"targets":["camp shelter","ridge visitors","ranger outpost","riverbank group","research station"],"routes":["high-ground trail","storm shelter route","ranger station road","marked evacuation path","stable ridge track"],"conditions":["during a storm warning","after lightning alert","before heavy rain","with radio contact","after headcount"]},
	{"id":"forest_community","family":"interact","action":"interact","travel":"walk","verbs":["assist","coordinate","teach","reunite","organise"],"targets":["village volunteers","forest school group","ranger trainees","camp visitors","community nursery"],"routes":["community trail","forest learning centre","village square","ranger station","nursery walkway"],"conditions":["with the local guide","during a community event","at morning briefing","after confirming consent","before the group departs"]},
	{"id":"forest_engineering","family":"construction","action":"construction","travel":"walk","verbs":["reinforce","install","restore","test","clear"],"targets":["ropeway anchor","stream footbridge","warning siren","slope barrier","rescue platform"],"routes":["engineer access path","marked work zone","stable ridge deck","ranger service track","bridge inspection line"],"conditions":["after a structural check","with safety equipment","during daylight","after the weather clears","before reopening the route"]}
]

const CITY_TEMPLATES := [
	{"id":"city_rescue","family":"rescue","action":"rescue","travel":"walk","verbs":["locate","assist","escort","reunite","extract"],"targets":["lost commuter","stranded resident","clinic visitor","missing child with guardian","trapped worker"],"routes":["station concourse","public footpath","hospital access lane","marked stairwell","safe assembly route"],"conditions":["during rush hour","after a power alert","at dawn","during light rain","after staff confirmation"]},
	{"id":"city_combat","family":"combat","action":"combat","travel":"walk","verbs":["intercept","secure","disarm","contain","protect"],"targets":["armed robbery response","hostile depot group","blocked emergency store","smuggler crew","threatened supply convoy"],"routes":["police perimeter","service road","secure loading bay","marked cover route","restricted-zone boundary"],"conditions":["after civilian evacuation","with responders present","at night","during a city alert","after route clearance"]},
	{"id":"city_vehicle","family":"vehicle","action":"vehicle","travel":"vehicle","verbs":["drive","escort","transport","deliver","patrol"],"targets":["ambulance crew","medical supplies","evacuation bus","repair team","water tanker"],"routes":["main avenue","hospital access road","bus depot lane","riverfront road","industrial service street"],"conditions":["during traffic diversion","after signal clearance","at dawn","during rain","with dispatch approval"]},
	{"id":"city_delivery","family":"delivery","action":"delivery","travel":"vehicle","verbs":["deliver","restock","transfer","escort","transport"],"targets":["clinic cold-chain box","fire station equipment","community meals","emergency water","school supplies"],"routes":["hospital service entrance","market street","community centre road","station loading bay","school access lane"],"conditions":["before service opens","during a road closure","at midday","after dispatch confirmation","before nightfall"]},
	{"id":"city_repair","family":"repair","action":"repair","travel":"walk","verbs":["repair","restore","replace","inspect","reconnect"],"targets":["traffic signal","streetlight circuit","radio relay","water pump","station access lift"],"routes":["approved work zone","utility corridor","station platform","public park path","service rooftop"],"conditions":["after isolation check","with the utility crew","during daylight","after a storm","before reopening"]},
	{"id":"city_evacuation","family":"evacuation","action":"evacuation","travel":"walk","verbs":["guide","evacuate","account for","escort","assemble"],"targets":["apartment residents","station passengers","school group","market visitors","hospital ward team"],"routes":["signed exit route","accessible ramp","assembly plaza","fire stairwell","safe service road"],"conditions":["during a fire alert","after a flood warning","with staff coordination","before nightfall","after headcount"]},
	{"id":"city_observation","family":"observation","action":"observation","travel":"walk","verbs":["inspect","record","measure","photograph","verify"],"targets":["bridge supports","storm drain","public garden","crowd flow","riverfront water level"],"routes":["inspection walkway","public viewing deck","maintenance corridor","riverfront path","marked survey loop"],"conditions":["during a scheduled check","after rainfall","at dawn","during a public event","before reopening"]},
	{"id":"city_construction","family":"construction","action":"construction","travel":"walk","verbs":["reinforce","install","restore","clear","build"],"targets":["accessible ramp","shelter station","bridge handrail","public garden irrigation","emergency sign"],"routes":["approved work zone","station access route","public park path","bridge service deck","community centre"],"conditions":["after a safety check","with the city crew","during daylight","after the weather clears","before public access"]}
]

const TEMPLATE_INDEX := {
	"rescue":0,"combat":1,"sprint":2,"vehicle":3,"swimming":4,"water_rescue":5,
	"wildlife":6,"search":7,"exploration":8,"repair":9,"delivery":10,"survival":11,
	"construction":12,"evacuation":13,"observation":14,"flight":15,"teleport":16,
	"companion":17,"plant":18,"cave":19,"boat":20,"storm":21,"community":22,"engineering":23
}

static func _pick(values: Array, index: int) -> String:
	return String(values[posmod(index, values.size())]) if not values.is_empty() else ""

static func _template_for(mission_type: String, is_city: bool) -> Dictionary:
	var name := mission_type.to_lower()
	var index := 22 if not is_city else 0
	if name.contains("teleport"): index = 16
	elif name.contains("flight") or name.contains("helicopter") or name.contains("airlift"): index = 15
	elif name.contains("swim") or name.contains("river crossing") or name.contains("water rescue"): index = 4
	elif name.contains("sprint") or name.contains("running") or name.contains("foot race"): index = 2
	elif name.contains("survival") or name.contains("cooking") or name.contains("shelter building") or name.contains("purification"): index = 11
	elif name.contains("boat") or name.contains("ferry") or name.contains("island supply"): index = 20
	elif name.contains("rescue") or name.contains("lost hiker") or name.contains("missing child"): index = 0
	elif name.contains("combat") or name.contains("bandit") or name.contains("raider") or name.contains("hostile") or name.contains("poacher") or name.contains("smuggler") or name.contains("ambush") or name.contains("blockade") or name.contains("hostage"): index = 1
	elif name.contains("vehicle") or name.contains("convoy") or name.contains("bus") or name.contains("car route"): index = 3
	elif name.contains("delivery") or name.contains("supply") or name.contains("restock"): index = 10 if not is_city else 3
	elif name.contains("repair") or name.contains("maintenance") or name.contains("restoration") or name.contains("signal"): index = 9
	elif name.contains("evacuation") or name.contains("flood") or name.contains("storm"): index = 13 if is_city else 21
	elif name.contains("wildlife") or name.contains("animal") or name.contains("bird") or name.contains("habitat") or name.contains("plant"): index = 6 if not name.contains("plant") else 18
	elif name.contains("companion") or name.contains("puppy") or name.contains("dog") or name.contains("cat"): index = 17
	elif name.contains("cave"): index = 19
	elif name.contains("explor") or name.contains("discovery") or name.contains("ruin") or name.contains("puzzle") or name.contains("navigation"): index = 8
	elif name.contains("search") or name.contains("missing") or name.contains("lost"): index = 7
	elif name.contains("construction") or name.contains("build") or name.contains("bridge"): index = 12
	elif name.contains("survey") or name.contains("inspection") or name.contains("patrol") or name.contains("watch") or name.contains("water source"): index = 14
	elif name.contains("rescue"): index = 0
	elif name.contains("community") or name.contains("festival") or name.contains("school"): index = 22
	elif name.contains("observation") or name.contains("survey") or name.contains("inspection") or name.contains("patrol"): index = 14
	else: index = 0
	if is_city:
		if index == 1: index = 1
		elif index == 3 or index == 20: index = 2
		elif index == 10: index = 3
		elif index == 9: index = 4
		elif index == 13 or index == 21: index = 5
		elif index == 14 or index == 6: index = 6
		elif index == 12 or index == 23: index = 7
		else: index = 0
		return CITY_TEMPLATES[index]
	return WILDERNESS_TEMPLATES[clampi(index, 0, WILDERNESS_TEMPLATES.size() - 1)]

static func build_profile(region: Dictionary, mission_type: String, sequence: int) -> Dictionary:
	var is_city := String(region.get("setting", "jungle")) == "city"
	var templates: Array = CITY_TEMPLATES if is_city else WILDERNESS_TEMPLATES
	var template: Dictionary = _template_for(mission_type, is_city)
	var seed_text := "%s|%s|%d|%s" % [str(region.get("seed", 0)), mission_type, sequence, String(template.get("id", ""))]
	var seed_value := abs(seed_text.hash())
	var variant_index := posmod(seed_value, VARIANTS_PER_TEMPLATE)
	var verbs: Array = template.get("verbs", [])
	var targets: Array = template.get("targets", [])
	var routes: Array = template.get("routes", [])
	var conditions: Array = template.get("conditions", [])
	# Mixed-radix selection makes all 2,500 combinations distinct per template:
	# 5 verbs × 5 targets × 5 routes × 5 conditions × 4 modifiers.
	var remainder := variant_index
	var verb_index := posmod(remainder, verbs.size())
	remainder = int(remainder / verbs.size())
	var target_index := posmod(remainder, targets.size())
	remainder = int(remainder / targets.size())
	var route_index := posmod(remainder, routes.size())
	remainder = int(remainder / routes.size())
	var condition_index := posmod(remainder, conditions.size())
	remainder = int(remainder / conditions.size())
	var modifier_index := posmod(remainder, VARIANT_MODIFIERS.size())
	var variant := {
		"verb": _pick(verbs, verb_index),
		"target": _pick(targets, target_index),
		"route": _pick(routes, route_index),
		"condition": _pick(conditions, condition_index),
		"modifier": _pick(VARIANT_MODIFIERS, modifier_index),
		"variation": variant_index
	}
	var pool_size := CITY_VARIABLES if is_city else WILDERNESS_VARIABLES
	var template_count := CITY_TEMPLATES.size() if is_city else WILDERNESS_TEMPLATES.size()
	var template_index := templates.find(template)
	if template_index < 0:
		template_index = 0
	var local_index := template_index * VARIANTS_PER_TEMPLATE + variant_index
	return {
		"version":1,
		"region_class":"city" if is_city else "wilderness",
		"template_id":String(template.get("id","")),
		"task_family":String(template.get("family","general")),
		"required_action":String(template.get("action","interact")),
		"travel_mode":String(template.get("travel","walk")),
		"variable_id":("CITY-" if is_city else "WILD-") + str(local_index + 1),
		"variable_index":local_index,
		"variable_pool_size":pool_size,
		"total_variable_pool":TOTAL_VARIABLES,
		"wilderness_variable_pool":WILDERNESS_VARIABLES,
		"city_variable_pool":CITY_VARIABLES,
		"templates_in_region":template_count,
		"variants_per_template":VARIANTS_PER_TEMPLATE,
		"variant":variant,
		"objective_seed":seed_value,
		"generated_lazily":true,
		"stored_variable_records":0
	}

static func apply_to_mission(source: Dictionary, region: Dictionary, sequence: int) -> Dictionary:
	var mission := source.duplicate(true)
	var profile := build_profile(region, String(mission.get("mission_type","")), sequence)
	mission["scenario_profile"] = profile
	mission["mission_variable_id"] = String(profile.get("variable_id",""))
	# Attach the reusable task to a real mission stage so the player must perform
	# the matching action; the stage marker alone can never complete the task.
	var scenes: Array = mission.get("scenes", [])
	var action := String(profile.get("required_action", "interact"))
	var action_scene_id := "s_rescue_plan" if action == "rescue" else "s3"
	for scene_index in range(scenes.size()):
		if typeof(scenes[scene_index]) != TYPE_DICTIONARY:
			continue
		var scene: Dictionary = scenes[scene_index].duplicate(true)
		if String(scene.get("id", "")) != action_scene_id:
			continue
		if String(scene.get("required_action", "")).is_empty():
			var target := String(profile.variant.get("target", "field objective"))
			var route := String(profile.variant.get("route", "marked route"))
			var verb := String(profile.variant.get("verb", "complete"))
			if action == "swim":
				scene["objective"] = "Wear the life jacket and complete the supervised swim along the " + route + " to reach the " + target + "."
				scene["text"] = String(scene.get("text", "")) + " The water task is a marked, supervised in-game lane with a checked exit and guide."
			elif action == "vehicle":
				scene["objective"] = "Drive the assigned vehicle along the " + route + " and " + verb + " the " + target + "."
			elif action == "flight":
				scene["objective"] = "Use the flight route to reach the " + target + " and land on the marked safe platform."
			elif action == "teleport":
				scene["objective"] = "Use the authorised teleport point to reach the " + target + " via the " + route + "."
			else:
				scene["objective"] = verb.capitalize() + " the " + target + " via the " + route + "."
			scene["required_action"] = action
			scene["travel_mode"] = String(profile.get("travel_mode", "walk"))
			scene["required_travel_mode"] = String(profile.get("travel_mode", "walk"))
			scene["scenario_template_id"] = String(profile.get("template_id", ""))
		scenes[scene_index] = scene
		break
	mission["scenes"] = scenes
	mission["mission_variable_pool"] = TOTAL_VARIABLES
	mission["mission_template_id"] = String(profile.get("template_id",""))
	mission["mission_task_template"] = {
		"id":String(profile.get("template_id","")),
		"family":String(profile.get("task_family","general")),
		"required_action":String(profile.get("required_action","interact")),
		"travel_mode":String(profile.get("travel_mode","walk")),
		"steps":[
			"Reach the " + String(profile.variant.get("route","marked route")) + " and check the briefing.",
			String(profile.variant.get("verb","complete")).capitalize() + " the " + String(profile.variant.get("target","field objective")) + " " + String(profile.variant.get("condition","safely")) + " " + String(profile.variant.get("modifier","with team coordination")) + ".",
			"Confirm the result, report to the team and complete safe extraction."
		],
		"auto_generated":true
	}
	mission["mission_generation"] = {
		"templates_total":32,
		"wilderness_templates":24,
		"city_templates":8,
		"variables_total":TOTAL_VARIABLES,
		"wilderness_variables":WILDERNESS_VARIABLES,
		"city_variables":CITY_VARIABLES,
		"generation":"deterministic_lazy_combinations",
		"duplicate_policy":"avoid_same_template_variant_and_route_in_adjacent_operations",
		"offline_ready":true
	}
	return mission
