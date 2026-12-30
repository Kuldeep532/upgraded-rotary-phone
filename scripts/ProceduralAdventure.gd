class_name ProceduralAdventure
extends RefCounted
## Builds a fresh endless mission from randomized wildlife-survival and wildlife-rescue story patterns.
## The eight authored campaign stories remain intact and available as a separate mode.

static func create(seed_value: int = 0, region_data: Dictionary = {}, solo_mode: bool = true) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	if seed_value == 0:
		rng.randomize()
	else:
		rng.seed = seed_value
	# Every new operation is based on the actual region the player is exploring.
	# A fresh region is generated only when the player starts without an active region.
	var region: Dictionary = region_data.duplicate(true)
	if region.is_empty():
		var region_seed := rng.randi()
		var region_x := rng.randi_range(-1000000, 1000000)
		var region_z := rng.randi_range(-1000000, 1000000)
		region = EndlessWorldDirector.region_for(region_seed, region_x, region_z)
	var generated: Dictionary
	var mission_sequence := GameManager.server_campaign_mission_index if GameManager.server_campaign_mission_index > 0 else GameManager.survival_runs + 1
	if rng.randi_range(0, 1) == 0:
		generated = EndlessWorldDirector.create_mission(region, mission_sequence, GameManager.get_player_name())
	else:
		generated = EndlessWorldDirector.decorate_mission(_create_endless_survival(rng, region), region, mission_sequence, rng)
	return _make_solo_variant(generated) if solo_mode else generated
	var animal_sets := [
		{"name":"a small dog","sound":"a frightened whimper","detail":"Its paws are searching for the bank."},
		{"name":"a tiny kitten","sound":"a faint mew","detail":"Its wet fur clings to a floating piece of driftwood."},
		{"name":"a young deer","sound":"a soft cry","detail":"It is tired and struggling to find a calm edge."},
		{"name":"a little duckling","sound":"a high peep","detail":"It has drifted away from its family."}
	]
	var animal: Dictionary = animal_sets[rng.randi_range(0, animal_sets.size() - 1)]
	var bird_sets := [
		{"name":"a young hornbill","detail":"One wing seems tired and it cannot fly from a low branch."},
		{"name":"a small forest owl","detail":"It is sitting unusually low and does not try to fly."},
		{"name":"a fledgling bulbul","detail":"It is on the ground beneath a tall tree."}
	]
	var bird: Dictionary = bird_sets[rng.randi_range(0, bird_sets.size() - 1)]
	var route_names := ["Fern Whisper Trail","Moonlit Bamboo Walk","Silver Moss Path","Old Banyan Loop","Rain Song Track"]
	var route: String = route_names[rng.randi_range(0, route_names.size() - 1)]
	var guide_names := ["Kavya"]
	var ranger_names := ["Dev", "Aman", "Rohan", "Kabir", "Arjun", "Neel"]
	var child_names := ["Riya", "Aadi", "Vihaan", "Diya", "Ira"]
	var guide: String = guide_names[rng.randi_range(0, guide_names.size() - 1)]
	var ranger: String = ranger_names[rng.randi_range(0, ranger_names.size() - 1)]
	var child: String = child_names[rng.randi_range(0, child_names.size() - 1)]
	var scene_details := ["soft golden light filters through sal trees", "mist rests above the stream", "fresh rain beads on broad leaves", "butterflies cross a sunlit clearing", "a cool breeze moves through bamboo"]
	var scene_detail: String = scene_details[rng.randi_range(0, scene_details.size() - 1)]
	var canopy_moments := ["a flock of rose-ringed parakeets sweeps across a shaft of sunlight", "a great hornbill glides between two ancient trees", "blue Indian rollers flash above the meadow", "a peafowl opens its fan in a distant clearing", "tiny sunbirds hover among bright forest flowers"]
	var canopy_moment: String = canopy_moments[rng.randi_range(0, canopy_moments.size() - 1)]
	var dusk_discoveries := ["fireflies begin blinking above the fern beds", "an owl calls softly from a far branch", "moonlight paints silver lines across the stream", "a family of tiny frogs begins its evening chorus"]
	var dusk_discovery: String = dusk_discoveries[rng.randi_range(0, dusk_discoveries.size() - 1)]
	var rescue_places := ["the marked woodland-stream training section", "the quiet rescue pool beside the forest station", "the calm lake inlet watched by the rescue crew"]
	var rescue_place: String = rescue_places[rng.randi_range(0, rescue_places.size() - 1)]
	var forest_clues := ["a trail marker turned around by last night's wind", "a cluster of unusual leaves beside an old tree", "fresh paw prints leading toward a dry shelter", "a bright feather resting on a mossy stone"]
	var forest_clue: String = forest_clues[rng.randi_range(0, forest_clues.size() - 1)]
	var scenes: Array = [
		{"id":"p1","text":("A fresh day begins at the forest station. {PLAYER}, " + guide + " has left a new field journal for you. Today's route is %s. " + scene_detail + ", and the air smells of rain. You can hear a stream somewhere beyond the trees. What will you do before setting out?") % route,
			"set":"jungle","c":[["Check the weather, route map, water and first-aid kit","p2",3],["Ask a local guide about recent trail changes","p2",3],["Rush onto the trail without checking","p2",0]],"tip":"A little preparation makes exploration safer and more enjoyable."},
		{"id":"p2","text":("The forest path called %s narrows beneath tall trees. You hear birds calling from different directions. You notice %s. " + guide + " asks you to investigate without disturbing the forest.") % [route, forest_clue],
			"set":"jungle","female_line":"" + guide + " says, Let us observe carefully and leave the forest as we found it.","c":[["Record the clue from the marked path and check the field guide","p2b",3],["Ask " + guide + " to help identify it without touching anything","p2b",3],["Leave the marked path and investigate alone","p3",0]],"tip":"Observe wildlife from a respectful distance and stay on known routes."},
		{"id":"p2b","text":"The canopy suddenly comes alive: " + canopy_moment + ". Sunlight catches moving wings, leaves shimmer, and the calls seem to travel from tree to tree. " + guide + " invites you to pause and discover which birds share this habitat.",
			"set":"jungle","child_line":child + " whispers, That looked like a flying rainbow!",
			"c":[["Watch quietly and identify the birds from the field guide","p3",3],["Record their calls and share the discovery with the group","p3",3],["Chase after the flock to get a closer look","p3",0]],
			"tip":"Birds are easiest to observe when people stay still, quiet and at a respectful distance."},
		{"id":"p3","text":"The trail opens beside a checked swimming cove. The depth, current and exit points have been checked, and a qualified guide is waiting at the marked launch platform. Kavya smiles and says she will demonstrate the safe entry first. You can take the exciting short water route or the longer woodland route around the pool. Both reach the same trail on the far bank.",
			"set":"river","female_line":guide + " says: I will take the marked jump with the life jacket and show you the safe landing zone.","c":[["Take the short route: wear a life jacket, jump from the marked platform and swim across with the guide","p4",3],["Take the longer route: follow the forest footbridge and lakeside trail around the pool","p4",3],["Jump into an unverified part of the water","p4",0]],"tip":"The marked jump is optional and supervised. Never jump into unknown water; the longer footbridge route is always available."},
		{"id":"p4","text":"A sudden splash comes from %s. %s has slipped into the marked rescue pool. You hear %s. The animal is frightened, and the trained water-rescue guide is beside you. The rescue zone has been checked and the guide has confirmed the tethered buoy route. What is your first response?" % [rescue_place, animal["name"].capitalize(), animal["sound"]],
			"set":"deep_river","female_line":guide + " says: I am ready at the marked entry. Follow my signal and keep the rescue tether secured.","male_line": ranger + ", the rescue ranger, says: Keep the rescue rope secure and wait for the guide’s signal.","c":[["Take the fast water route: with the guide’s signal, jump into the checked pool wearing a life jacket and using the rescue tether","p5",3],["Take the bank route: stay dry, call the rescue team and extend the rescue pole from the secure platform","p5",3],["Leap into unknown moving water without telling anyone","p5",0]],"tip":"The supervised jump is a game route, not a real-life rescue instruction. In real emergencies, stay on safe ground and use trained responders and reach-or-throw equipment."},
		{"id":"p5","text":("The rescue guide directs the safe approach. %s You and the team bring %s to a warm, quiet place and check that it is breathing comfortably. The animal's frightened sounds slowly fade. " + child + " from the ranger station looks up at you. You kneel beside the child and explain that every living creature deserves care.") % [animal["detail"],animal["name"]],
			"set":"dawn","child_line": child + " says, I thought nobody would come.","c":[["Keep the animal warm and quiet, then contact the local veterinary or wildlife rescue team","p6",3],["Ask the trained responder to assess it before anyone handles it more","p6",3],["Offer food or medicine without knowing what it needs","p6",0]],"tip":"After rescue, warmth, calm and professional veterinary or wildlife care matter."},
		{"id":"p6","text":("A little further along the trail, you hear %s from above. You discover %s. It cannot fly properly, and the branch is high above the ground. " + guide + " reminds you that caring does not mean taking a dangerous risk or handling wildlife without training.") % [bird.get("detail","a faint bird call"),bird["name"]],
			"set":"jungle","c":[["Keep people and pets back, note the exact tree location and call a trained wildlife rescuer","p7",3],["Stay nearby at a respectful distance and watch for the parent bird","p7",2],["Climb the tree and try to catch the bird yourself","p7",0]],"tip":"High tree rescues need trained wildlife responders and proper equipment. Do not climb or handle the bird."},
		{"id":"p7","text":"The wildlife responder arrives with suitable equipment and checks the bird without frightening it. The team explains that some young birds spend time on the ground while learning to fly, so observation and expert assessment are important. The responder safely helps this bird. Nearby, its parent calls from the canopy. The forest feels alive again, and " + guide + " records the responder’s advice.",
			"set":"jungle","c":[["Record the location and follow the responder's care instructions","p8",3],["Share the lesson with visitors: observe, protect and call experts","p8",3],["Take the bird home as a pet","p8",0]],"tip":"Wild animals belong in the wild. Let trained responders decide what help is needed."},
		{"id":"p8","text":"The return trail reaches a clear, shallow swimming lane beside the forest pool. The water is calm, the marked entry and exit are open, and the guide has checked the lane again. You may enjoy a relaxed three-to-four-minute swim before returning to the woodland path. " + guide + " asks which route you would like to take.",
			"set":"lakeside","female_line":guide + " says: I will join the supervised swim. We can enjoy the water, then meet everyone at the far-bank rest point.","c":[["Take the water route: jump from the marked low platform and enjoy the guided swim","p8b",3],["Take the dry route: walk the longer shaded path around the lake","p8b",3]],"tip":"Choose the marked swimming lane only when it is open and supervised. The longer dry route remains available."},
		{"id":"p8b","text":"As the group reaches the final rest point, dusk settles over the forest. " + dusk_discovery + ". The team pauses for a gentle night-sky and sound discovery before heading back together.",
			"set":"forest_night","female_line":guide + " says: Let us enjoy the evening from the marked path and keep our lights pointed toward the ground.",
			"c":[["Listen quietly, spot the fireflies and record the evening sounds","p9",3],["Share one new thing each person learned today","p9",3]],
			"tip":"Night wildlife needs darkness and quiet. Never shine bright lights at animals or leave the marked path."},
		{"id":"p9","text":("At sunset, you add today's discoveries to the field journal: a new forest route, a safe swimming practice, an animal rescue and a wildlife-care lesson. " + guide + " smiles. 'The forest is full of stories. We do not need to force them. We need to notice, learn and care.' " + child + " leaves a small drawing of the rescued animal beside your name, %s. You have made the forest feel a little safer for everyone.") % "{PLAYER}",
			"set":"dawn","c":[["Save the field notes and prepare for the next trail","END",3],["Thank the rescue team and enjoy the quiet forest evening","END",3]],"tip":"Record what you learned so the next visitor can benefit too."}
	]
	return {
		"id":"free_adventure",
		"title":"A New Forest and River Adventure",
		"summary":"A fresh combination of forest exploration, optional swimming routes, animal care and discovery. Every replay creates a different encounter.",
		"target_seconds":900.0,
		"setting":"jungle",
		"start":"p1",
		"fact":"Care for animals by observing calmly, alerting trained rescuers and using safe, appropriate help.",
		"scenes":scenes
	}

static func append_to_story(base_story: Dictionary) -> Dictionary:
	var combined: Dictionary = base_story.duplicate(true)
	var generated: Dictionary = create()
	var original_scenes: Array = combined["scenes"]
	for scene_index in range(original_scenes.size()):
		var scene: Dictionary = original_scenes[scene_index]
		var choices: Array = scene["c"]
		for choice_index in range(choices.size()):
			var choice: Array = choices[choice_index]
			if String(choice[1]) == "END":
				choice[1] = "p2"
				choices[choice_index] = choice
		scene["c"] = choices
		original_scenes[scene_index] = scene
	combined["scenes"] = original_scenes
	for i in range(1, generated["scenes"].size()):
		combined["scenes"].append(generated["scenes"][i].duplicate(true))
	combined["summary"] = String(combined["summary"]) + " Every play also adds a newly generated forest, optional water-jump routes and animal-care adventure."
	return combined




static func _make_solo_variant(source: Dictionary) -> Dictionary:
	var mission := source.duplicate(true)
	mission["mode"] = "solo"
	mission["title"] = "Solo Mission: " + String(mission.get("title", "Forest Adventure"))
	var solo_character := String(GameManager.settings.get("avatar", "kuldeep")).strip_edges().to_lower()
	var is_sahadiya := solo_character == "sahadiya"
	var scenes: Array = mission.get("scenes", [])
	for scene_index in range(scenes.size()):
		var scene: Dictionary = scenes[scene_index].duplicate(true)
		for field in ["text", "objective", "tip", "female_line", "male_line"]:
			var line := String(scene.get(field, ""))
			if is_sahadiya:
				line = line.replace("Niharika and Kavyanshu point out", "You identify")
				line = line.replace("Niharika checks", "You check")
				line = line.replace("Niharika points out", "You identify")
				line = line.replace("Niharika says:", "You say:")
				line = line.replace("Niharika smiles", "You smile")
				line = line.replace("Niharika reminds you", "You remind yourself")
				line = line.replace("Niharika stays beside you", "You continue independently")
				line = line.replace("Niharika stands beside you", "You stand at the safe checkpoint")
				line = line.replace("Niharika guides", "Your field guide helps you plan")
				line = line.replace("Niharika's", "your")
				line = line.replace("Niharika", "you")
				line = line.replace("Kavyanshu coordinates the radio", "Your radio log records the signal")
				line = line.replace("Kavyanshu tests the radio", "You test the radio")
				line = line.replace("Kavyanshu confirms", "You confirm")
				line = line.replace("Kavya coordinates the response", "Your field notes record the response")
				line = line.replace("Kavya opens", "You open")
				line = line.replace("Daisy listens", "Your field receiver listens")
				line = line.replace("Daisy gives", "Your field receiver gives")
				line = line.replace("Daisy stays", "Your field receiver stays")
				line = line.replace("Daisy searches", "Your field receiver scans")
				line = line.replace("Daisy relaxes", "You rest")
				line = line.replace("Daisy is listening", "Your field receiver is listening")
				line = line.replace("Daisy will alert us", "Your receiver will alert you")
				line = line.replace("The team", "You")
				line = line.replace("the team", "you")
				line = line.replace("team needs", "you need")
				line = line.replace("team must", "you must")
				line = line.replace("team can", "you can")
				line = line.replace("team has", "you have")
				line = line.replace("keep you together", "keep to your marked route")
				line = line.replace("keep the team together", "stay on your marked route")
				line = line.replace("with the team", "independently")
				line = line.replace("with Niharika", "with your field kit")
				line = line.replace("Niharika's", "your")
				line = line.replace("the ranger team", "the ranger radio service")
				line = line.replace("the ranger unit", "the ranger radio service")
				line = line.replace("the wildlife team", "the wildlife rescue service")
				line = line.replace("the trained ranger team", "your field equipment")
				line = line.replace("the team", "you")
			else:
				line = line.replace("The team", "You and Niharika")
				line = line.replace("the team", "you and Niharika")
				line = line.replace("team needs", "you need")
				line = line.replace("team must", "you must")
				line = line.replace("team can", "you can")
				line = line.replace("team has", "you have")
				line = line.replace("keep the team together", "stay on your marked route")
				line = line.replace("with the team", "with Niharika")
				line = line.replace("the ranger team", "ranger radio support")
				line = line.replace("the ranger unit", "ranger radio support")
				line = line.replace("Niharika's", "your companion's").replace("Niharika", "your companion")
			scene[field] = line
		var choices: Array = scene.get("c", [])
		for choice_index in range(choices.size()):
			var choice: Array = choices[choice_index]
			var label := String(choice[0])
			if is_sahadiya:
				label = label.replace("Ask the trained ranger team to take the specialist task", "Use your field kit to complete the specialist task")
				label = label.replace("Ask the wildlife team to verify the signs", "Check the tracks from a safe distance using your field guide")
				label = label.replace("Ask the ranger unit to check the area before moving the cargo", "Check the route from cover and request radio backup")
				label = label.replace("Coordinate with the ranger unit to surround and arrest the gang", "Use cover and activate the ranger emergency beacon for backup")
				label = label.replace("Niharika", "your field guide")
				label = label.replace("Kavyanshu", "your radio")
				label = label.replace("Daisy", "your field receiver")
				label = label.replace("the team", "you")
			else:
				label = label.replace("Ask the trained ranger team to take the specialist task", "Use your field kit while Niharika guides the route")
				label = label.replace("Ask the wildlife team to verify the signs", "Check the tracks from a safe distance using your field guide")
				label = label.replace("Ask the ranger unit to check the area before moving the cargo", "Check the route from cover and send a radio request for backup")
				label = label.replace("Coordinate with the ranger unit to surround and arrest the gang", "Use cover and activate the ranger emergency beacon for backup")
				label = label.replace("the trained ranger team", "your companion")
				label = label.replace("Niharika's", "your companion's").replace("Niharika", "your companion")
			choices[choice_index] = [label, choice[1], choice[2]]
		scene["c"] = choices
		scenes[scene_index] = scene
	mission["scenes"] = scenes
	if is_sahadiya:
		mission["character_id"] = "sahadiya"
		mission["summary"] = String(mission.get("summary", "")) + " Solo survivor mode: Sahadiya has no superpowers, teleportation, flight or companion abilities. Every objective is completed with field equipment, vehicles, first aid, cover, route planning and radio support when available."
	else:
		mission["summary"] = String(mission.get("summary", "")) + " Solo mode: you make every decision yourself. Your unnamed guardian companion remains beside Kuldeep; radio support can be requested when the story allows it."
	return mission

static func _create_endless_survival(rng: RandomNumberGenerator, region_data: Dictionary = {}) -> Dictionary:
	var routes := ["Fernfall Valley", "Cobalt Canopy", "Redstone Ravine", "Misty Banyan Basin", "Thunderleaf Forest", "Emerald Gorge", "Whispering Bamboo Range", "Sunstone Plateau", "Silverroot Ravine", "Moonlit Marshlands"]
	var criminal_encounter := rng.randi_range(0, 2) == 0
	var threats := ["bandit lookout", "forest robber", "illegal poacher", "smuggler scout", "raider", "rockslide", "flooded bridge", "fallen tree", "storm-damaged tower", "unstable cliff path"]
	var settlements := ["Greenhaven Camp", "Northwatch Shelter", "Riverbend Outpost", "Canopy Refuge", "Pinewatch Village", "Eastwatch Station", "Meadowlight Haven", "Stonebridge Base"]
	var weather := ["heavy monsoon rain", "a sudden cold front", "thick morning fog", "a dry afternoon wind", "a moonlit storm", "a lightning squall", "dense river mist"]
	var gear := ["Ranger Sidearm", "Ranger Carbine", "Guardian Pulse Launcher", "Rescue Launcher"]
	var allies := ["Kavya", "Arjun", "Vedansh", "Shreyansh", "Kavyanshu", "Mira", "Dev"]
	var route: String = String(region_data.get("region_name", routes[rng.randi_range(0, routes.size() - 1)]))
	var region_setting := String(region_data.get("setting", "jungle"))
	var region_species: Array = region_data.get("species", [])
	var local_wildlife := String(region_species[rng.randi_range(0, region_species.size() - 1)]) if not region_species.is_empty() else "native forest wildlife"
	var threat_label: String = String(threats[rng.randi_range(0, 4)] if criminal_encounter else threats[rng.randi_range(5, threats.size() - 1)])
	var settlement: String = String(region_data.get("landmark", settlements[rng.randi_range(0, settlements.size() - 1)]))
	var weather_event: String = String(region_data.get("weather", weather[rng.randi_range(0, weather.size() - 1)]))
	var weapon: String = gear[rng.randi_range(0, gear.size() - 1)]
	var ally: String = allies[rng.randi_range(0, allies.size() - 1)]
	var rescue_people := ["Tara", "Veer", "Riya", "Aadi", "Vihaan", "Diya", "Ira", "Meera", "Dev"]
	var rescue_roles := ["a school student", "a young volunteer", "a stranded hiker", "a junior researcher", "a field medic", "a ranger trainee"]
	var rescue_person: String = rescue_people[rng.randi_range(0, rescue_people.size() - 1)]
	var rescue_role: String = rescue_roles[rng.randi_range(0, rescue_roles.size() - 1)]
	var rescue_detail := rescue_person + ", " + rescue_role + ", is waiting at the marked rescue point and needs the team to reach them safely."
	var scene_seed := rng.randi()
	var survival_level := GameManager.get_survival_level()
	var operation_titles := ["Settlement Shield", "Lost Ranger Search", "Supply Convoy Escort", "Research Station Evacuation", "Wildlife Rescue"]
	var opening_events := [
		"A warning beacon reports an emergency near the family shelter.",
		"A ranger patrol has missed two check-ins, and the portable scanner has found an unusual trail.",
		"A supply convoy has stopped at the old forest bridge after the route was blocked.",
		"The wildlife research station has sent an emergency signal from its outer shelter.",
		"A rehabilitation team reports a stranded deer near the flooded forest edge and needs a safe rescue route."
	]
	var threat_events := [
		"the portable scanner emits a sharp warning tone. Ahead, the " + threat_label + " is threatening the settlement.",
		"the portable scanner follows a trail of dropped radio tags. The " + threat_label + " is near the clearing where the missing rangers were last seen.",
		"The convoy radio crackles. The " + threat_label + " is blocking the track in front of the supply vehicles.",
		"An alarm flashes at the research station. The " + threat_label + " has put the outer fence and evacuation gate at risk.",
		"the portable scanner finds a stranded deer near the floodplain. The " + threat_label + " is close to the rescue trail."
	]
	var shelter_events := [
		"The first danger is contained and the ranger unit secures the perimeter. Branches have blocked the path to " + settlement + ". Niharika guides families toward the reinforced shelter, while the portable scanner finds a dry side path.",
		"The missing rangers answer the radio from a rocky ledge. Niharika coordinates their safe return while the portable scanner locates a sheltered route away from the danger.",
		"The convoy must reach " + settlement + " before the storm. Niharika counts every vehicle and the portable scanner finds a dry route around the blocked bridge.",
		"The research station team begins evacuation. Niharika checks the headcount and the portable scanner finds a clear passage behind the storage building.",
		"Niharika guides the trained wildlife team along a dry approach. The deer is kept calm while the portable scanner watches the safe perimeter."
	]
	var supply_events := [
		"The shelter's water purifier and food crates are running low. A supply cache lies across the forest stream, and fresh animal tracks lead away from the marked bridge.",
		"The returning rangers need medical supplies and a radio battery. The portable scanner detects a dry crossing near a ranger cache.",
		"The convoy has lost two supply crates. Niharika checks the route map while the portable scanner locates the crates beside a safe bank.",
		"The research station needs first-aid packs, water and a working radio. The nearest cache is beyond the old footbridge.",
		"The wildlife team needs a rescue blanket, clean water and a transport crate. Niharika checks every item before the team approaches."
	]
	var night_events := [
		"Night falls over " + route + ". The " + threat_label + " remains a concern near the shelter and supply cache.",
		"At night, the " + threat_label + " remains near the ranger outpost. The missing team is almost home, but the radio signal begins to fade.",
		"The convoy reaches the last checkpoint after dark. The " + threat_label + " is still blocking the road ahead.",
		"The research station's outer lights fail. The " + threat_label + " threatens the gate as the last group moves into the safe room.",
		"Rain reaches the rescue trail after dark. The team keeps the deer in a quiet sheltered area until the safe transport route is ready."
	]
	var closing_events := [
		"The immediate danger is contained, the supply cache is secure and every family is accounted for.",
		"The missing rangers return safely, the radio link is restored and the patrol route is secure again.",
		"The convoy reaches the outpost with its supplies intact and the road is ready for the next team.",
		"Every researcher and family member reaches the safe shelter, and the station's emergency signal is restored.",
		"The deer reaches a protected rehabilitation enclosure with the trained team. The rescue route is clear and the animal is safe."
	]
	var operation_index := rng.randi_range(0, operation_titles.size() - 1)
	var scene1_objectives := ["Reach the emergency beacon and check the settlement perimeter.", "Find the missing ranger patrol and verify its last radio signal.", "Reach the stranded convoy and secure the forest road.", "Reach the research station and begin the evacuation count.", "Reach the wildlife rescue marker and check the safe approach route."]
	var scene3_objectives := ["Locate the source of the danger near the marked clearing and protect the evacuation route.", "Locate the missing ranger team and keep the animal away from the search area.", "Clear the blocked convoy route and protect the supply vehicles.", "Secure the research station perimeter and guide the evacuation.", "Locate the stranded deer and keep a safe perimeter around the rescue site."]
	var scene4_objectives := ["Secure the shelter and guide everyone inside.", "Bring the missing rangers back along the marked safe path.", "Guide the convoy around the blocked bridge.", "Move the station team into the reinforced shelter.", "Guide trained rescuers along the dry route and keep the deer calm."]
	var scene5_objectives := ["Restore the supply route and collect essential survival resources.", "Collect medical supplies and restore the ranger radio.", "Recover the missing supply crates and secure the convoy.", "Collect first-aid supplies and restore the station radio.", "Collect the rescue blanket, clean water and safe transport supplies."]
	var scene6_objectives := ["Resolve the final threat and defend the shelter.", "Keep the ranger radio open and guide the returning patrol to safety.", "Protect the convoy checkpoint until the road is cleared.", "Defend the station gate while the last group reaches the safe room.", "Keep the rescue path clear while the trained team moves the deer to shelter."]
	var combat_option := "Use the collected ranger weapon to stop the armed bandit" if criminal_encounter else "Use ranger tools and warning markers to secure the hazard"
	var risky_option := "Approach the armed gang without checking cover or the safe exit" if criminal_encounter else "Ignore the warning markers and enter the unstable area"
	var final_option := "Fire a controlled shot from behind the reinforced barrier to stop the returning bandit attackers" if criminal_encounter else "Secure the final hazard from behind the reinforced barrier while the team protects the shelter"
	var final_risky_option := "Leave the shelter door open and approach the armed gang alone" if criminal_encounter else "Leave the shelter door open and enter the unstable area alone"
	var scenes: Array = [
		{"id":"s1","set":region_setting,"objective":scene1_objectives[operation_index],"text":"An emergency beacon flashes from " + settlement + " in " + route + ". " + weather_event.capitalize() + " has covered the region. " + opening_events[operation_index] + " The local wildlife register includes " + local_wildlife + ". You are the field Guardian. Niharika stays beside you, while the portable motion scanner listens for movement in the undergrowth. Kavya coordinates the response. Your mission is to protect people and keep the safe route open.","female_line":"Niharika says: We will keep the team together and protect the people first.","male_line":"Niharika says: I am right beside you. Our portable scanner has picked up a trail nearby.","c":[["Check the beacon, gather the team and confirm the safe evacuation route","s2",3],["Ask "+ally+" to verify the perimeter while you prepare supplies","s2",3],["Run into the forest without checking the route","s2",0]],"tip":"Protect people first, keep a clear route and coordinate with the team."},
		{"id":"s2","set":region_setting,"objective":"Collect safety gear and prepare the ranger equipment.","text":"At the ranger station, Kavya opens a locked field case. Inside is a secured ranger "+weapon+" for emergency protection and rescue operations, plus a shield pack, medical supplies and a radio. Niharika checks the equipment with you. The portable scanner signals beside a hidden first-aid pouch.","c":[["Check the ranger equipment, safety and radio before leaving","s3",3],["Take the medical kit and ask Kavya to confirm the equipment","s3",3],["Ignore the safety check and leave supplies behind","s3",0]],"tip":"A prepared team with checked equipment is safer and more effective."},
		{"id":"s3","set":region_setting,"objective":scene3_objectives[operation_index],"text":threat_events[operation_index] + " Niharika points out the safe escape lane. The " + weapon + " is ready, and Kavya coordinates the team.","female_line":"Niharika says: I will watch the left side. Keep the marked exit clear and watch the left side.","c":[[combat_option,"s4",3],["Cover Niharika while she leads the evacuation team along the marked safe route","s4",3],[risky_option,"s4",0]],"tip":"Keep civilians behind cover and coordinate before confronting a threat."},
		{"id":"s4","set":region_setting,"objective":scene4_objectives[operation_index],"text":shelter_events[operation_index] + " " + rescue_detail + " Rain and wind make the exposed trail unsafe.","c":[["Follow the portable scanner's detected side path and guide people in small groups","s_rescue_plan",3],["Ask Kavya to clear the route while Niharika accounts for every person","s_rescue_plan",3],["Send everyone through the flooded low ground","s_rescue_plan",0]],"tip":"Use verified routes, account for every person and avoid flooded ground."},
		{"id":"s_rescue_plan","set":region_setting,"objective":"Reach the marked rescue point and bring the waiting person or animal to trained help.","text":"The rescue beacon marks a waiting casualty at the safe-side pickup point. The trained ranger team is on the radio. Keep the approach clear, stay on firm ground and use the rescue line from the marked position.","female_line":"Niharika says: I will keep the route clear. Throw the line from firm ground and let the trained team take over.","c":[["Call the trained rescue team and use the rescue line from the marked safe point","s5",3],["Ask the ranger team to take over the specialist rescue","s5",3],["Enter dangerous water or unstable ground alone","s5",0]],"tip":"Use trained responders and approved reach-or-throw equipment. Do not enter dangerous water or unstable ground."},
		{"id":"s5","set":region_setting,"objective":scene5_objectives[operation_index],"text":supply_events[operation_index] + " Niharika checks the map and the portable scanner identifies a safe crossing.","c":[["Cross at the marked bridge and bring back water, food and medical supplies","s6",3],["Ask the ranger team to secure the crossing before carrying the supplies","s6",3],["Enter the fast current to save a few seconds","s6",0]],"tip":"A safe supply route matters more than speed. Never enter unknown fast-moving water."},
		{"id":"s6","set":region_setting,"objective":scene6_objectives[operation_index],"text":night_events[operation_index] + " Niharika stays beside you and keeps the radio open. The portable scanner alerts the team to movement behind the watchtower. The ranger equipment is ready for one more controlled defensive action.","female_line":"Niharika says: I am with you. Protect the shelter and keep the radio clear.","c":[[final_option,"s7",3],["Guide everyone to the second shelter and let the ranger team cover the retreat","s7",3],[final_risky_option,"s7",0]],"tip":"Use distance, controlled defensive action, teamwork and a planned fallback route to protect the shelter."},
		{"id":"s7","set":region_setting,"objective":"Complete the rescue count and prepare the next survival mission.","text":"At dawn, the forest becomes quiet. " + closing_events[operation_index] + " Kavya confirms that another beacon has appeared beyond " + route + ". Niharika stands beside you, and the ranger team recovers the missing radio pouch. This is one mission in a much larger effort to protect humanity.","c":[["Record the result, restore supplies and answer the next emergency beacon","END",3],["Thank the team, repair the shelter and prepare for another patrol","END",3]],"tip":"Every successful mission improves the settlement's readiness for the next emergency."}
	]
	return {
		"id":"survival_run_" + str(scene_seed),
		"title":"Survival Level %d: %s — %s" % [survival_level, operation_titles[operation_index], route],
		"summary":"A Level %d %s operation. Protect people, work with Niharika and the portable scanner, and earn score toward your next Survival Level." % [survival_level, operation_titles[operation_index].to_lower()],
		"target_seconds":0.0,
		"setting":region_setting,
		"start":"s1",
		"fact":"The Guardian team protects people through preparation, teamwork and responsible decisions. Strength is for protecting others, never for choosing a harmful path.",
		"scenes":scenes
	}
