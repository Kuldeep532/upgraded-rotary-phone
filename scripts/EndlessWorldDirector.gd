class_name EndlessWorldDirector
extends RefCounted
## Deterministic, memory-light region and encounter catalogue for endless exploration.
## Regions are generated from coordinates; the game stores only the nearby active chunks.

const REGION_SIZE := 256.0 # Each procedural region covers 256 m × 256 m; only nearby regions are loaded.
const ACTIVE_RADIUS := 1

const BIOMES := [
	{"id":"sal_forest","name":"Sal Forest","setting":"jungle","water":"forest pond","ground":"soft forest soil"},
	{"id":"bamboo_vale","name":"Bamboo Vale","setting":"bamboo_grove","water":"bamboo pond","ground":"leaf-covered earth"},
	{"id":"misty_wetland","name":"Misty Wetland","setting":"lakeside","water":"marsh pool","ground":"damp grass"},
	{"id":"highland_ridge","name":"Highland Ridge","setting":"mountain","water":"mountain tarn","ground":"rocky trail"},
	{"id":"river_meadow","name":"River Meadow","setting":"meadow","water":"quiet river pool","ground":"meadow grass"},
	{"id":"autumn_glen","name":"Autumn Glen","setting":"autumn_forest","water":"woodland lake","ground":"fallen leaves"},
	{"id":"moonlit_marsh","name":"Moonlit Marsh","setting":"forest_night","water":"moonlit pond","ground":"marsh soil"},
	{"id":"redstone_pass","name":"Redstone Pass","setting":"sunset_ridge","water":"stone basin","ground":"gravel and rock"},
	{"id":"waterfall_valley","name":"Waterfall Valley","setting":"waterfall","water":"waterfall pool","ground":"wet stone"},
	{"id":"pine_shelterland","name":"Pine Shelterland","setting":"hut","water":"spring pool","ground":"pine needles"},
	{"id":"ancient_ruins","name":"Ancient Ruins","setting":"ancient_ruins","water":"stone spring","ground":"weathered stone"},
	{"id":"crystal_canyon","name":"Crystal Canyon","setting":"crystal_canyon","water":"crystal basin","ground":"rough canyon rock"},
	{"id":"canopy_highlands","name":"Canopy Highlands","setting":"canopy_highlands","water":"highland stream","ground":"root-covered earth"},
	{"id":"hidden_caves","name":"Hidden Caves","setting":"hidden_caves","water":"underground spring","ground":"cool cave stone"},
	{"id":"city_edge","name":"Forest City Edge","setting":"city","water":"city reservoir","ground":"urban pavement"},
	{"id":"monsoon_sal","name":"Monsoon Sal Expanse","setting":"jungle","water":"rain-fed forest pool","ground":"wet sal leaves"},
	{"id":"bamboo_mist","name":"Bamboo Mist Corridor","setting":"bamboo_grove","water":"bamboo spring","ground":"soft bamboo litter"},
	{"id":"lotus_wetlands","name":"Lotus Wetlands","setting":"lakeside","water":"lotus marsh","ground":"reed-lined mud"},
	{"id":"cloud_pine","name":"Cloud Pine Highlands","setting":"mountain","water":"cold pine stream","ground":"pine needles and stone"},
	{"id":"golden_grassland","name":"Golden Grassland","setting":"meadow","water":"seasonal grassland pool","ground":"tall golden grass"},
	{"id":"ember_autumn","name":"Emberleaf Woodland","setting":"autumn_forest","water":"amber woodland pond","ground":"red and amber leaves"},
	{"id":"starlit_marsh","name":"Starlit Marsh","setting":"forest_night","water":"starlit marsh pool","ground":"cool marsh earth"},
	{"id":"red_dune_ridge","name":"Red Dune Ridge","setting":"sunset_ridge","water":"hidden stone spring","ground":"sun-warmed red rock"},
	{"id":"mistfall_gorge","name":"Mistfall Gorge","setting":"waterfall","water":"mistfall basin","ground":"mossy wet stone"},
	{"id":"ruined_citadel","name":"Forgotten Citadel","setting":"ancient_ruins","water":"old courtyard spring","ground":"ancient flagstones"},
	{"id":"crystal_shelves","name":"Crystal Shelf Canyon","setting":"crystal_canyon","water":"crystal shelf pool","ground":"layered canyon stone"},
	{"id":"canopy_rainforest","name":"Emerald Canopy Rainforest","setting":"canopy_highlands","water":"canopy stream","ground":"deep root network"},
	{"id":"echo_caverns","name":"Echo Cavern Network","setting":"hidden_caves","water":"underground crystal pool","ground":"smooth cave limestone"},
	{"id":"riverfront_district","name":"Riverfront Discovery District","setting":"city","water":"riverfront channel","ground":"riverfront paving"},
	{"id":"tropical_island","name":"Tropical Island Chain","setting":"island","water":"clear ocean lagoon","ground":"warm island sand"},
	{"id":"reef_island","name":"Coral Reef Island","setting":"island","water":"turquoise reef lagoon","ground":"pale coral sand"},
	{"id":"upper_river","name":"Upper River Rapids","setting":"river","water":"fast mountain river","ground":"river gravel and stone"},
	{"id":"deep_blue_channel","name":"Deep Blue Channel","setting":"deep_river","water":"deep river channel","ground":"dark riverbank stone"},
	{"id":"monsoon_delta","name":"Monsoon River Delta","setting":"river","water":"braided floodplain river","ground":"wet alluvial soil"},
	{"id":"glacier_lake","name":"Glacier Lake","setting":"crystal_lake","water":"glacial meltwater lake","ground":"cold polished stone"},
	{"id":"high_waterfall","name":"High Waterfall Escarpment","setting":"waterfall","water":"high waterfall basin","ground":"wet mountain rock"},
	{"id":"snow_ridge","name":"Snowline Ridge","setting":"mountain","water":"snowmelt stream","ground":"snow and exposed granite"},
	{"id":"granite_peak","name":"Granite Peak Range","setting":"mountain","water":"high altitude tarn","ground":"granite scree"},
	{"id":"flooded_marsh","name":"Flooded Marsh Basin","setting":"lakeside","water":"seasonal flood pool","ground":"marsh reed and silt"}
]

const PLACE_PREFIXES := ["Silver","Whispering","Emerald","Moon","Golden","Hidden","Cedar","Cloud","River","Moss","Thunder","Crystal","Dawn","Shadow","Fern","Star","Blue","Amber","Quiet","Wild","Rainfall","Sunrise","Wildflower","Echoing","Starlight","Banyan","Lotus","Monsoon","Ivory","Verdant"]
const PLACE_SUFFIXES := ["Hollow","Basin","Crossing","Sanctuary","Lookout","Valley","Glen","Pass","Meadow","Reserve","Ravine","Springs","Reach","Trail","Marsh","Lake","Canopy","Terrace","Delta","Estuary","Cove","Plateau","Garden","Frontier","Labyrinth"]
const FOREST_NAMES := ["Emerald Heartwood","Whispering Salwood","Moonfern Forest","Silver Canopy","Banyan Crown Forest","Monsoon Greenbelt","Cloudveil Rainforest","Tigershade Reserve","Riverbend Woodland","Golden Mahua Forest","Mosslight Grove","Dawnmist Forest","Thunderleaf Jungle","Bluebell Canopy","Hidden Teakwood","Rainshadow Forest","Wildflower Woodland","Ivory Bark Forest","Sunbird Sanctuary","Starfall Timberland","Lotusroot Jungle","Cedarwind Forest","Fernhollow Reserve","Kingfisher Grove","Mistveil Canopy","Amberleaf Forest","Verdant Crown Jungle","Quietwater Woodland","Shadewood Reserve","Firefly Forest","Jade Canopy","Pinewhisper Forest","Bamboo Lantern Grove","Silverroot Jungle","Dewdrop Woodland","Cloudsong Forest","Raintree Sanctuary","Sundappled Canopy","Nightjar Forest","Mossbank Jungle","Green Horizon Forest","Moonshadow Woodland","Wild Orchid Forest","Riverstone Grove","Monsoon Crown Jungle","Golden Fern Reserve","Whitetail Woodland","Deep Canopy Forest","Blue Mist Jungle","Briarwood Sanctuary","Sunrise Sal Forest","Echofern Forest","Rainbell Grove","Copperleaf Woodland","Hidden Spring Forest","Emerald River Canopy","Bamboo Whisper Forest","Frostfern Woodland","Duskleaf Jungle","Silver Banyan Reserve","Treetop Haven","Misty Teak Forest","Lotus Canopy Woodland","Rainfall Ridge Forest","Jungle Lantern Reserve","Crescent Moon Forest","Kingfisher Canopy","Amberwood Jungle","Greenveil Woodland","Wild Mango Forest","Sapphire Fern Grove","Dawn Chorus Forest","Monsoon Heart Jungle","Forest of Seven Streams","Whispering Bamboo Reserve","Cloudroot Woodland","Sunbeam Sal Forest","Mossy Crown Jungle","Riverlight Forest","Hummingbird Grove","Shadow Fern Reserve","Golden Canopy Jungle","Silver Creek Woodland","Rainforest of Echoes","Banyan Shade Forest","Mistwood Sanctuary","Emerald Monsoon Grove","Nightfall Canopy","Wild Tamarind Forest","Fernlight Jungle","Quiet Ridge Woodland","Crystal Dew Forest","Tiger Lily Grove","Moonlit Sal Reserve","Blue Heron Forest","Green Ember Jungle","Sunset Mahua Woodland","Deep River Forest","Canopy of a Thousand Leaves","Whispering Rainforest","Starflower Grove","Old Banyan Wilds","Emerald Trail Forest","Rainbird Sanctuary","Silver Mist Jungle","Golden Stream Woodland","Hidden Valley Forest","Forest of the Long Dawn","Mosslight Rainforest","Bamboo Crown Wilds","Jade River Forest","Moonfern Sanctuary","Wildwood Frontier"]
const WATER_NAMES := ["Mirror Pond","Lotus Pool","Silver Tarn","Fern Lake","Bluebell Basin","Quiet Waters","Deerfall Pond","Cloudspring Lake","Hidden Reservoir","Willowmere","Moonwater Pool","Crystal Lagoon","Mossbank Pond","Rainfall Tarn","Kingfisher Lake","Pebblewater","Emerald Mere","Whisper Pool","Golden Reed Lake","Frostglass Tarn","Singing Reed Lagoon","Banyan Root Pool","Monsoon Mirror","Otter Bend","Starfall Reservoir","Hidden Springwell","Dawnlight Lake","Riverglass Basin"]
const TACTICAL_MISSION_TYPES := [
	"night ranger outpost infiltration",
	"armoured rescue convoy defence",
	"hostile bridge blockade",
	"city emergency depot raid",
	"smuggler warehouse recovery",
	"ranger convoy ambush response",
	"urban rescue convoy interception",
	"mountain radio outpost defence",
	"city hostile checkpoint clearance",
	"hostile rail-yard hostage rescue",
	"hostile night market armed robbery response",
	"mountain pass raider blockade",
	"river ferry smuggler interception",
	"high-rise rescue under hostile fire",
	"island ranger outpost defence",
	"city hospital supply convoy ambush",
	"research station hostage rescue",
	"forest bandit ambush response",
	"jungle raider outpost clearance",
	"forest smuggler interception",
	"jungle hostile camp defence",
	"wildlife poacher patrol confrontation",
	"ranger camp hostage rescue",
	"jungle convoy ambush response",
	"forest bridge blockade"
]

const LANDMARKS := ["City Rescue Station","Metro Overpass","Riverside Emergency Shelter","Urban Fire Station","City Hospital Helipad","Community Safety Centre","Ranger Rest Stop","Old Watchtower","Wildlife Observation Deck","Rescue Hut","Footbridge","Hilltop Beacon","Research Shelter","Forest Archive","Waterfall Lookout","Mountain Camp","Birdwatching Platform","Medic Station","Ancient Stone Gate","Crystal Overlook","Canopy Rope Bridge","Hidden Cave Entrance","Lost Explorer Camp","Zipline Lookout Tower","Abandoned Ranger Outpost","Monsoon Weather Station","River Ecology Lab","Canopy Research Platform","Community Seed Library","Mountain Radio Relay","Wetland Bird Hide","Forest Learning Centre","Old River Ferry Landing","Crystal Cave Observatory","Ranger Supply Depot"]
const SPECIES := ["Chital deer","Sambar deer","Barking deer","Indian bison","Gaur","Sloth bear","Leopard","Bengal tiger","Asian elephant","Indian fox","Golden jackal","Indian peafowl","Great hornbill","Rose-ringed parakeet","Pond heron","Kingfisher","Freshwater turtle","Indian bullfrog","Dragonfly","Himalayan tahr","Himalayan musk deer","Snow leopard","Himalayan black bear","Himalayan monal","Red panda","Golden eagle","Wild boar","Nilgai","Blackbuck","Otter","Fishing cat","Painted stork","Grey heron","Porcupine","Mongoose","Indian hare","Tree frog","Butterfly","Firefly","Marsh crocodile","Hanuman langur","Rhesus macaque","Indian giant squirrel","Three-striped palm squirrel","Small Indian civet","Striped hyena","Asiatic lion","Barasingha","Nilgiri Tahr","Indian Wolf","Dhole Pack Scout","Indian Pangolin","Malabar Giant Squirrel","Gharial","Smooth-coated Otter","Great Indian Bustard","Sarus Crane","Indian Star Tortoise"]
const WEATHER := ["clear morning","soft forest mist","light monsoon rain","cool mountain wind","warm golden sunset","quiet moonlit night","passing cloud shadows","fresh post-rain air","distant thunder","gentle riverside breeze","silver dawn haze","steady canopy drizzle","dry-season warmth","cool river fog","highland cloud drift","late afternoon sunbeams","starlit clear sky","brief woodland shower","soft valley snowfall","warm autumn breeze"]
const MISSION_TYPES := ["wildlife rescue","lost hiker search","forest fire watch","bridge inspection","water source survey","supply delivery","ranger radio repair","bird habitat protection","storm shelter support","mountain trail check","riverbank cleanup","missing equipment search","animal track study","night beacon investigation","visitor safety patrol","forest nursery care","bandit supply ambush","stolen medicine recovery","village defence patrol","illegal poacher interception","ranger convoy defence","forest smuggler interception","hostage hiker rescue","illegal logging camp shutdown","hidden waterfall discovery","forest treasure map puzzle","camp cooking challenge","mountain bridge repair","lost puppy rescue","river crossing challenge","night sky navigation","forest nursery seed collection","birdwatching expedition","community festival supply delivery","cave echo puzzle","rain shelter building","clean spring discovery","flood evacuation","rescue drone recovery","ancient ruin exploration","crystal canyon survey","canopy bridge rescue","hidden cave search","zipline rescue operation","lost climber rescue","night cave beacon search","abandoned outpost investigation","ravine rescue drone recovery","city evacuation support","skyscraper rooftop rescue","urban fire perimeter support","missing child safe-return search","city bridge inspection","metro station emergency assistance","hospital supply airlift","storm-damaged neighbourhood response","rescue helicopter coordination","power-grid protection patrol","riverfront flood evacuation","city wildlife corridor rescue","city market supply delivery","market vegetable stock check","city traffic signal repair","shop emergency kit restock","city bus evacuation support","urban delivery route rescue","city wildlife corridor inspection","community market safety patrol","marsh crocodile habitat survey","giant river fish observation","rare wildlife observation","wetland predator warning patrol","riverbank safe-crossing operation","ancient wildlife sanctuary discovery","monsoon floodplain mapping","night pollinator observation","canopy biodiversity census","river turtle nesting protection","forest soundscape recording","wildlife corridor camera survey","mountain weather station repair","cave ecosystem mapping","rare plant seed bank recovery","forest school learning expedition","community clean-water project","lost research notebook recovery","storm-damaged footpath restoration","migratory bird count","wetland water-quality sampling","wildlife crossing bridge design","quiet night-sky navigation","remote ranger clinic supply run","forest firebreak inspection","riverbank erosion survey","safe animal observation hide construction","city rooftop garden rescue","heritage trail restoration","eco-camp waste recovery","emergency shelter supply convoy","floodgate safety inspection","community first-aid station setup","wildlife corridor protection patrol","missing ranger beacon recovery","rescue drone guidance exercise","safe evacuation route marking","anti-poaching evidence documentation","blackout evacuation coordination","avalanche warning patrol","wildlife veterinary supply escort","forest canopy ropeway repair","emergency radio tower restoration","remote research team extraction","lost ranger search","night convoy navigation","landslide route assessment","wildfire smoke monitoring","cave rescue equipment recovery","river rescue station setup","community water purification","school evacuation drill","wildlife camera maintenance","remote clinic cold-chain delivery","landslide shelter construction","cave air-quality survey","forest radio relay repair","lost trail team reunion","armed raider outpost clearance","smuggler convoy interception","hostile camp perimeter defence","rescue team extraction under hostile fire","broken bridge teleport rescue","high canopy flight rescue","signal fire rescue coordination","forest ranger supply shop restock","city general store delivery","market crowd guidance","festival stage safety check","marriage hall guest assistance","celebration hall safety inspection","community kitchen supply delivery","public park lost child reunion","bus depot route inspection","railway platform accessibility check","airport runway beacon check","aircraft medical supply loading","river ferry boarding assistance","camel caravan water stop support","animal companion shelter setup","dog companion scent trail search","cat companion observation patrol","city repair shop tool recovery","city hospital patient transport coordination","urban apartment block evacuation support","city metro lost commuter reunion","city school shelter supply distribution","city storm drain inspection","urban pedestrian bridge safety patrol","city night market crowd assistance","city bus terminal accessibility review","city railway lost property recovery","city airport terminal emergency supply check","bank cash courier escort","ATM power restoration","lost NIGHTRIFT debit card recovery","bank branch emergency evacuation","bank security evidence recovery","emergency cash delivery to ranger settlement","bank server-room backup restoration","city bank customer rescue","urban rooftop water tank safety inspection","city fire station equipment restock","city community kitchen meal delivery","urban wildlife rescue from traffic island","city power outage neighbourhood welfare check","city library emergency exit inspection","urban construction site public safety report","city public garden irrigation repair","city ambulance route clearance","city riverfront night safety patrol","city animal shelter supply delivery","city bicycle lane hazard survey","urban school safe pickup coordination","city emergency radio relay restoration","city sports ground crowd guidance","city underground tunnel blackout evacuation","city metro train emergency platform response","city elevated highway rescue convoy","city airport storm diversion coordination","city railway signal failure response","city high-rise smoke evacuation","city stadium crowd surge prevention","city flooded underpass evacuation","city port container yard emergency perimeter","city earthquake bridge inspection","city hospital backup power coordination","city hazardous spill exclusion response","city tram power outage passenger assistance","city flooded parking structure evacuation","city night bus breakdown escort","city rooftop helicopter rescue coordination","forest wildfire smoke evacuation","canyon rockfall ranger rescue","monsoon river surge warning mission","cave flood beacon recovery","mountain cable car passenger rescue","lightning storm shelter evacuation","jungle night predator route diversion","wildlife stampede visitor evacuation","broken suspension bridge team evacuation","mountain cable car station inspection","island lighthouse beacon repair","island rescue boat supply run","tropical island wildlife survey","coral lagoon ranger patrol","island storm shelter evacuation","remote island research team rescue","island airstrip medical supply delivery","coastal village flood response","reef island missing hiker search", "forest canopy rope ladder repair", "forest ranger lookout lens calibration", "jungle medicinal plant habitat survey", "jungle night trail lantern recovery", "forest stream footbridge handrail repair", "wildlife waterhole camera recovery", "forest ranger shelter roof repair", "forest seedling nursery irrigation setup", "forest beehive habitat protection", "jungle elephant corridor warning beacon repair", "mountain snow shelter supply transfer", "mountain avalanche sensor battery replacement", "mountain ridge rescue rope inspection", "mountain glacial stream water sampling", "canyon climbing anchor safety inspection", "cave rescue stretcher supply delivery", "cave underground radio repeater check", "wetland boardwalk repair", "wetland migratory bird rest area protection", "island coastal beacon battery replacement", "island rescue boat engine supply delivery", "island reef buoy inspection", "coastal storm shelter accessibility check", "city public drinking water station repair", "city pedestrian crossing audio beacon repair", "city hospital wheelchair route clearance", "city fire engine access lane inspection", "city school library book supply delivery", "city rooftop solar backup inspection", "city apartment lift emergency guidance", "city railway station drinking water restock", "city airport baggage area lost property recovery", "city bus passenger ramp maintenance", "city public park accessible path repair", "city riverfront rescue ring inspection", "city market first-aid booth restock", "city community centre generator test", "city emergency shelter blanket delivery", "city animal clinic supply delivery", "jungle canopy supply recovery", "forest ranger tower beacon repair", "monsoon jungle shelter evacuation", "wildlife corridor restoration", "river cave rescue team extraction", "ancient forest temple restoration", "jungle research camp equipment recovery", "mountain ridge rescue convoy", "waterfall trail bridge restoration", "night forest missing ranger search", "jungle village emergency supply escort", "poacher evidence trail investigation"]

const FIELD_SPECIALISTS := [
	{"id":"aanya","name":"Aanya","role":"Field Medic","specialty":"first aid, triage and safe evacuation","support":"keeps medical supplies ready and helps the team prioritise injured people"},
	{"id":"dev","name":"Dev","role":"Wildlife Ranger","specialty":"animal tracks and safe habitat routes","support":"reads tracks and helps the team avoid disturbing wildlife"},
	{"id":"rehan","name":"Rehan","role":"Rescue Pilot","specialty":"air support and difficult-area logistics","support":"coordinates safe landing areas and supply drops"},
	{"id":"mira","name":"Mira","role":"Wildlife Scientist","specialty":"species records and habitat research","support":"documents rare sightings without baiting or chasing animals"},
	{"id":"ishaan","name":"Ishaan","role":"Field Engineer","specialty":"bridges, beacons and rescue equipment","support":"checks structures and restores field communication equipment"},
	{"id":"tara","name":"Tara","role":"Trail Scout","specialty":"navigation and route finding","support":"marks safe paths and identifies weather-related route changes"}
]

const WORLD_EVENTS := [
	{"id":"migration_window","name":"Wildlife Migration Window","description":"A seasonal wildlife movement has been reported beyond the observation ridge.","activity":"Record the migration direction from the marked lookout and leave the animals undisturbed.","lesson":"Wildlife needs quiet corridors. Observe from a distance and never block a migration route."},
	{"id":"supply_cache","name":"Hidden Supply Cache","description":"A ranger supply marker has appeared near an old field shelter.","activity":"Check the cache inventory, take only approved essentials and report the remaining supplies.","lesson":"Shared supplies should be recorded and left ready for the next rescue team."},
	{"id":"weather_shift","name":"Sudden Weather Shift","description":"The local forecast has changed and a safer return route may be needed.","activity":"Compare the weather marker with the trail map and choose a sheltered route.","lesson":"A good explorer updates the plan when conditions change."},
	{"id":"lost_field_notes","name":"Lost Field Report","description":"A weatherproof field report has been reported near a public trail marker.","activity":"Recover the report and return it to the ranger station without changing its notes.","lesson":"Accurate records help the next team understand what happened."},
	{"id":"quiet_sanctuary","name":"Quiet Sanctuary Discovery","description":"A previously unmarked wildlife observation area has been found nearby.","activity":"Mark the public approach and report the sensitive habitat boundary.","lesson":"Discovery comes with responsibility: protect habitats and respect restricted areas."},
	{"id":"radio_echo","name":"Unknown Radio Echo","description":"A repeating signal is coming from an old relay point.","activity":"Check the signal from the safe access path and log its source for the radio team.","lesson":"Verify unusual information before acting on it."},
	{"id":"community_camp","name":"Community Camp Gathering","description":"A nearby camp is preparing a shared supply and safety point.","activity":"Help organise clean water, shelter supplies and a clear emergency route.","lesson":"A prepared community is safer when everyone shares responsibility."},
	{"id":"river_marker","name":"River Marker Change","description":"A river warning marker has moved after recent rainfall.","activity":"Measure the change from firm ground and report the new safe boundary.","lesson":"Never assume a river crossing is safe because it was safe yesterday."},
	{"id":"clinic_supply_check","name":"Remote Clinic Supply Check","description":"The community clinic has asked for help checking its emergency stock.","activity":"Count sealed first-aid supplies, note missing essentials and send the list to the clinic responder.","lesson":"Accurate stock checks help responders prepare before an emergency."},
	{"id":"trail_accessibility","name":"Accessible Trail Review","description":"A public trail needs a check for clear, predictable access.","activity":"Check the marked path, handrails, rest points and spoken/visual route signs, then report barriers.","lesson":"A good public route should be understandable and usable by people with different needs."},
	{"id":"forest_cleanup","name":"Forest Litter Recovery","description":"Light litter has been reported near a visitor rest point.","activity":"Use gloves and the marked collection point, leave unknown substances untouched and report the area.","lesson":"Protecting a habitat includes removing ordinary litter and reporting anything unsafe."},
	{"id":"radio_checkin","name":"Ranger Check-in Window","description":"A ranger team is due to check in from a distant route.","activity":"Confirm the agreed radio channel, log the check-in and notify the station if the team is overdue.","lesson":"Clear check-in plans make it easier to notice when someone needs help."}
]

const MISSION_VARIANTS := [
	{"name":"Monsoon Shift","condition":"A short monsoon shower changes the safest route.","challenge":"Find the raised trail and keep the field report dry.","choice":"Take the raised route and protect the field report","lesson":"Rain changes trail grip and water levels. Recheck a route after rainfall."},
	{"name":"Quiet Wildlife Window","condition":"Wildlife is unusually active near the water at dawn.","challenge":"Observe without approaching nests, dens or the river edge.","choice":"Record wildlife from the marked observation point","lesson":"Quiet observation protects animals and helps researchers collect better information."},
	{"name":"Low Battery Signal","condition":"The nearest ranger beacon has a weak battery.","challenge":"Conserve radio power and restore the nearest signal marker.","choice":"Use the low-power radio procedure and repair the beacon","lesson":"A short, clear radio message can be more useful than repeated transmissions."},
	{"name":"Broken Footbridge","condition":"A section of the usual footbridge is closed for inspection.","challenge":"Locate the approved alternate crossing before moving supplies.","choice":"Check the alternate crossing and report the damaged bridge","lesson":"Never cross a damaged bridge. Report it and use an approved route."},
	{"name":"Community Request","condition":"A nearby settlement needs help with a practical problem.","challenge":"Choose a solution that helps residents after the mission ends.","choice":"Ask residents what support they need before acting","lesson":"Good rescue work listens to the people it is meant to help."},
	{"name":"Rare Species Sighting","condition":"A rare animal has been recorded in the region.","challenge":"Document tracks and habitat without following the animal.","choice":"Record tracks and leave the animal undisturbed","lesson":"Responsible wildlife records avoid baiting, chasing or disturbing animals."},
	{"name":"Storm Window","condition":"A distant storm may reach the region later.","challenge":"Finish the essential task and identify a sheltered return route.","choice":"Secure the essential task and mark a sheltered return route","lesson":"A safe return plan matters as much as reaching the objective."},
	{"name":"Supply Shortage","condition":"The field station has fewer supplies than expected.","challenge":"Prioritise first aid, drinking water and communication equipment.","choice":"Prioritise medical supplies, water and radio batteries","lesson":"In an emergency, prioritise essentials and share resources fairly."},
	{"name":"Night Navigation","condition":"Cloud cover makes familiar landmarks harder to see.","challenge":"Use fixed trail markers and keep the group together.","choice":"Navigate between fixed markers without leaving the path","lesson":"Night navigation depends on known markers, calm decisions and a buddy system."},
	{"name":"River Level Change","condition":"The river level has changed since the last patrol.","challenge":"Recheck the bank and use only the marked safe crossing.","choice":"Measure the water from the safe bank and update the route","lesson":"A familiar river can become dangerous when its level or current changes."},
	{"name":"Research Discovery","condition":"A field note suggests an unusual habitat pattern.","challenge":"Compare observations and record uncertainty honestly.","choice":"Compare the field notes and record what is still unknown","lesson":"Good science separates what was observed from what is only suspected."},
	{"name":"Rest Stop Check","condition":"The team reaches a sheltered rest point before the final task.","challenge":"Check hydration, equipment and everyone's readiness before continuing.","choice":"Take a short rest and check the team's supplies","lesson":"Rest, water and a readiness check help people make better decisions."},
	{"name":"Accessible Route Check","condition":"A public trail sign is difficult to understand from the approach path.","challenge":"Check whether the route is clearly marked and whether key instructions are available in text and speech.","choice":"Report unclear signs and confirm an accessible alternate route","lesson":"Good access information should not depend on sight, hearing or colour alone."},
	{"name":"Medical Stock Review","condition":"The ranger clinic has received a mixed supply crate.","challenge":"Separate sealed essentials, check labels and report missing items to the trained medic.","choice":"Record the supplies and ask the medic to verify the medical kit","lesson":"Never guess about medicines or medical equipment; let trained responders verify them."},
	{"name":"Wildlife Distance Check","condition":"Fresh tracks appear close to a busy visitor route.","challenge":"Create space for wildlife and guide visitors to the alternate marked path.","choice":"Mark a quiet buffer and guide visitors away from the habitat","lesson":"Giving wildlife space protects both animals and visitors."},
	{"name":"Radio Check-in","condition":"A remote ranger team has missed its expected radio check-in.","challenge":"Follow the agreed check-in plan and pass the last known marker to the station.","choice":"Log the last known marker and request a coordinated ranger check","lesson":"A clear communication plan is safer than searching alone."},
	{"name":"River Gauge Shift","condition":"The river gauge has changed since the last patrol.","challenge":"Compare two readings from firm ground and update the crossing notice.","choice":"Compare two readings from firm ground and update the crossing notice.","lesson":"River levels can change quickly; use current readings, not yesterday's route."},
	{"name":"Damaged Trail Marker","condition":"A trail marker has been turned by strong wind.","challenge":"Match the marker to the official map before guiding anyone.","choice":"Match the marker to the official map before guiding anyone.","lesson":"A map and a physical marker should agree before a route is trusted."},
	{"name":"First-Aid Kit Audit","condition":"The rescue station needs its first-aid kit checked.","challenge":"Check expiry labels and sealed supplies, then report missing items.","choice":"Check expiry labels and sealed supplies, then report missing items.","lesson":"First-aid supplies must be checked and replaced before an emergency."},
	{"name":"Heatwave Rest Plan","condition":"Hot weather is expected along the exposed ridge.","challenge":"Plan shaded rest points and carry enough sealed drinking water.","choice":"Plan shaded rest points and carry enough sealed drinking water.","lesson":"Heat illness prevention starts with shade, water and rest before symptoms appear."},
	{"name":"Storm Radio Protocol","condition":"A storm may interrupt the normal radio route.","challenge":"Send a short location update and confirm the backup contact point.","choice":"Send a short location update and confirm the backup contact point.","lesson":"Clear, brief messages and a backup contact plan improve emergency communication."},
	{"name":"Night Visibility Check","condition":"A night trail has several dim route markers.","challenge":"Test the approved lights and confirm reflective signs from the path.","choice":"Test the approved lights and confirm reflective signs from the path.","lesson":"Visibility aids help people notice routes without disturbing wildlife with bright lights."},
	{"name":"Footbridge Load Notice","condition":"A footbridge has a new weight restriction.","challenge":"Read the posted limit and arrange smaller approved supply loads.","choice":"Read the posted limit and arrange smaller approved supply loads.","lesson":"Never exceed a bridge's posted capacity; report damage instead of testing it."},
	{"name":"Wildlife Water Point","condition":"A dry-season water point needs observation.","challenge":"Record water level and animal signs from the distant hide.","choice":"Record water level and animal signs from the distant hide.","lesson":"Wildlife water points should be monitored without crowding or feeding animals."},
	{"name":"Seedling Recovery","condition":"Young native plants have been disturbed near a trail.","challenge":"Identify the approved planting area and protect the roots during relocation.","choice":"Identify the approved planting area and protect the roots during relocation.","lesson":"Native plants recover best when species and planting conditions are checked first."},
	{"name":"Food Storage Check","condition":"A camp has left food containers unsecured.","challenge":"Seal food and clean the area using the ranger's wildlife-safe procedure.","choice":"Seal food and clean the area using the ranger's wildlife-safe procedure.","lesson":"Secure food to avoid attracting wildlife toward people."},
	{"name":"Smoke Direction Report","condition":"A faint smoke plume has been reported beyond the ridge.","challenge":"Observe from the safe lookout and report direction and conditions.","choice":"Observe from the safe lookout and report direction and conditions.","lesson":"Do not approach a possible fire; report observations from a safe location."},
	{"name":"Landslide Warning Review","condition":"Fresh soil movement has been reported near a slope.","challenge":"Check official closure markers and guide visitors to the open route.","choice":"Check official closure markers and guide visitors to the open route.","lesson":"Small slope changes can signal danger; never cross a closed slide area."},
	{"name":"Lost Child Reunion Plan","condition":"A family reports a child separated in a public area.","challenge":"Notify the ranger desk, keep the safe meeting point staffed and follow the safeguarding plan.","choice":"Notify the ranger desk, keep the safe meeting point staffed and follow the safeguarding plan.","lesson":"A calm, coordinated search protects children and avoids unsafe independent searches."},
	{"name":"Elderly Visitor Assistance","condition":"An older visitor needs help on a steep public trail.","challenge":"Ask what support is wanted and arrange a steady, accessible return route.","choice":"Ask what support is wanted and arrange a steady, accessible return route.","lesson":"Respectful assistance starts by asking the person what they need."},
	{"name":"Accessible Route Detour","condition":"A usual path is blocked for maintenance.","challenge":"Check the signed alternative for surface, slope and rest points.","choice":"Check the signed alternative for surface, slope and rest points.","lesson":"A detour is only useful when it is clearly marked and genuinely accessible."},
	{"name":"Bridge Inspection Log","condition":"The ranger team needs a routine bridge condition report.","challenge":"Record visible defects from the safe approach and request an inspection.","choice":"Record visible defects from the safe approach and request an inspection.","lesson":"Do not test a damaged structure by walking onto it."},
	{"name":"Water Filter Replacement","condition":"A community filter has reached its service interval.","challenge":"Check the filter label and replace it using the approved instructions.","choice":"Check the filter label and replace it using the approved instructions.","lesson":"Filters need correct maintenance; clear water is not always safe water."},
	{"name":"Cold-Chain Temperature Log","condition":"A medical carrier needs a temperature check.","challenge":"Read the carrier indicator and hand it directly to the clinic responder.","choice":"Read the carrier indicator and hand it directly to the clinic responder.","lesson":"Temperature-sensitive supplies must stay within their required storage range."},
	{"name":"Power Backup Test","condition":"A remote shelter's backup power needs inspection.","challenge":"Check the status display and ask the qualified technician to handle repairs.","choice":"Check the status display and ask the qualified technician to handle repairs.","lesson":"Electrical repairs belong to trained people; report faults and keep others clear."},
	{"name":"Radio Battery Rotation","condition":"Several radios need fresh batteries before deployment.","challenge":"Label charged batteries and keep one reserve for emergencies.","choice":"Label charged batteries and keep one reserve for emergencies.","lesson":"Battery rotation prevents communication equipment from failing unexpectedly."},
	{"name":"Cave Boundary Survey","condition":"A cave passage is closed pending an air check.","challenge":"Record the boundary from outside and wait for the qualified cave team.","choice":"Record the boundary from outside and wait for the qualified cave team.","lesson":"Never enter a cave with unknown air quality or unstable conditions."},
	{"name":"Wildlife Nest Buffer","condition":"A nesting area is close to a public footpath.","challenge":"Place the approved temporary boundary and notify the wildlife ranger.","choice":"Place the approved temporary boundary and notify the wildlife ranger.","lesson":"Distance and quiet reduce stress around nesting wildlife."},
	{"name":"Pollinator Garden Check","condition":"A community garden is being prepared for pollinators.","challenge":"Record flowering plants and avoid pesticides near the habitat.","choice":"Record flowering plants and avoid pesticides near the habitat.","lesson":"Pollinators benefit from native flowers and low-chemical habitat care."},
	{"name":"Invasive Plant Report","condition":"An unfamiliar plant is spreading beside the trail.","challenge":"Photograph it from the path and send the record to the ecology team.","choice":"Photograph it from the path and send the record to the ecology team.","lesson":"Do not remove an unknown plant before experts identify it."},
	{"name":"Forest Sound Survey","condition":"Researchers need a quiet sound sample.","challenge":"Pause at the marked point and record a short sample without playback.","choice":"Pause at the marked point and record a short sample without playback.","lesson":"Unaltered observations are more useful than sounds changed to attract animals."},
	{"name":"Camera Trap Privacy Check","condition":"A wildlife camera may face a public rest area.","challenge":"Adjust its approved angle toward the habitat and report any privacy concern.","choice":"Adjust its approved angle toward the habitat and report any privacy concern.","lesson":"Wildlife monitoring must respect people's privacy as well as animal welfare."},
	{"name":"Supply Inventory Reconciliation","condition":"A supply cache count differs from the last report.","challenge":"Count sealed items twice and record any difference before moving supplies.","choice":"Count sealed items twice and record any difference before moving supplies.","lesson":"Accurate inventories help the next team prepare and prevent waste."},
	{"name":"Emergency Shelter Capacity","condition":"A shelter needs an updated occupancy estimate.","challenge":"Check the posted capacity and keep exits and accessible paths clear.","choice":"Check the posted capacity and keep exits and accessible paths clear.","lesson":"Shelters must never exceed safe capacity or block exits."},
	{"name":"Evacuation Roll Call","condition":"A practice evacuation needs a final attendance check.","challenge":"Use the roster at the assembly point and report anyone unaccounted for.","choice":"Use the roster at the assembly point and report anyone unaccounted for.","lesson":"A roll call confirms who is safe; never assume everyone arrived."},
	{"name":"Monsoon Drain Inspection","condition":"A public path has blocked surface drains.","challenge":"Mark the area and ask the maintenance crew to clear it safely.","choice":"Mark the area and ask the maintenance crew to clear it safely.","lesson":"Blocked drains can create flooding and slippery paths."},
	{"name":"Riverbank Erosion Record","condition":"The riverbank edge appears to have shifted.","challenge":"Measure from the fixed marker without approaching the unstable edge.","choice":"Measure from the fixed marker without approaching the unstable edge.","lesson":"Erosion changes safe boundaries; measurements should be taken from stable ground."},
	{"name":"Animal Track Comparison","condition":"Two sets of tracks cross near the observation route.","challenge":"Compare size and direction using the field guide without following them.","choice":"Compare size and direction using the field guide without following them.","lesson":"Track identification is safer and more reliable when animals are left undisturbed."},
	{"name":"Rescue Drone Battery Plan","condition":"A search drone has limited remaining battery.","challenge":"Set a return threshold and plan a safe landing before launch.","choice":"Set a return threshold and plan a safe landing before launch.","lesson":"A rescue drone needs a reserve to return safely; do not use its entire battery."},
	{"name":"Helipad Clearance Check","condition":"A rescue aircraft may need the marked landing area.","challenge":"Check the published clearance zone and remove only approved loose items.","choice":"Check the published clearance zone and remove only approved loose items.","lesson":"Landing areas must remain clear and only trained staff direct aircraft."},
	{"name":"Dawn Patrol Rotation","condition":"A new patrol begins at first light.","challenge":"Check the patrol roster, weather and radio before leaving.","choice":"Check the patrol roster, weather and radio before leaving.","lesson":"A clear handover prevents missed hazards between patrol teams."},
	{"name":"Coastal Tide Watch","condition":"The shoreline route is affected by a changing tide.","challenge":"Read the official tide marker from the safe lookout and update the route.","choice":"Read the official tide marker from the safe lookout and update the route.","lesson":"Tides change access quickly; use current local warnings."},
	{"name":"Mangrove Root Survey","condition":"A mangrove nursery needs a careful health survey.","challenge":"Record root condition from the approved boardwalk without trampling seedlings.","choice":"Record root condition from the approved boardwalk without trampling seedlings.","lesson":"Mangroves protect coastlines and young fish when their roots remain undisturbed."},
	{"name":"Coral Reef Observation","condition":"A reef observation point has a new monitoring request.","challenge":"Record visible changes from the approved viewing point and avoid touching coral.","choice":"Record visible changes from the approved viewing point and avoid touching coral.","lesson":"Coral is fragile; never stand on or touch a reef."},
	{"name":"Desert Water Cache","condition":"A desert field station needs its emergency water cache checked.","challenge":"Verify sealed containers, labels and reserve quantities in the shade.","choice":"Verify sealed containers, labels and reserve quantities in the shade.","lesson":"In hot regions, water reserves and shade must be planned before travel."},
	{"name":"Glacier Melt Marker","condition":"A glacier monitoring marker has shifted after meltwater flow.","challenge":"Record the marker from the safe boundary and report the change.","choice":"Record the marker from the safe boundary and report the change.","lesson":"Glacier edges and meltwater channels can be unstable."},
	{"name":"Volcano Exclusion Review","condition":"A volcanic area has a revised restricted boundary.","challenge":"Read the official alert and guide visitors to the open route.","choice":"Read the official alert and guide visitors to the open route.","lesson":"Never enter a volcanic exclusion zone; follow current official warnings."},
	{"name":"Earthquake Supply Check","condition":"A settlement is checking its emergency supplies after tremors.","challenge":"Inspect the inventory and keep exits and walkways clear.","choice":"Inspect the inventory and keep exits and walkways clear.","lesson":"After an earthquake, expect aftershocks and follow official safety guidance."},
	{"name":"Avalanche Beacon Practice","condition":"A mountain team is checking its beacon readiness.","challenge":"Test the practice units in the marked training area with the guide.","choice":"Test the practice units in the marked training area with the guide.","lesson":"Avalanche rescue equipment requires training and regular checks."},
	{"name":"Mangrove Bird Count","condition":"Researchers need a count of birds using a coastal habitat.","challenge":"Record sightings from the hide without approaching nests.","choice":"Record sightings from the hide without approaching nests.","lesson":"Quiet, distant observation protects breeding wildlife."},
	{"name":"Desert Night Navigation","condition":"A desert route is being checked after sunset.","challenge":"Use the approved map, compass and marked checkpoints with the team.","choice":"Use the approved map, compass and marked checkpoints with the team.","lesson":"Night travel needs a route plan, water and a reliable return signal."},
	{"name":"Island Supply Transfer","condition":"An island clinic needs sealed emergency supplies.","challenge":"Check the manifest and coordinate the approved boat handover.","choice":"Check the manifest and coordinate the approved boat handover.","lesson":"Keep medical supplies protected and confirm receipt at the destination."},
	{"name":"Mountain Weather Log","condition":"A high-altitude weather station needs a routine report.","challenge":"Read the instruments from the safe platform and send the recorded values.","choice":"Read the instruments from the safe platform and send the recorded values.","lesson":"Weather readings help teams avoid dangerous mountain conditions."},
	{"name":"Wetland Boardwalk Repair","condition":"A wetland boardwalk has a damaged section.","challenge":"Close the damaged section and request the authorised maintenance crew.","choice":"Close the damaged section and request the authorised maintenance crew.","lesson":"Do not test or repair public structures without proper training."},
	{"name":"Forest Fire Recovery Survey","condition":"A recently affected forest needs a recovery observation.","challenge":"Record regrowth from the marked path and avoid unstable burned trees.","choice":"Record regrowth from the marked path and avoid unstable burned trees.","lesson":"Burned trees and soil can remain hazardous after a fire."},
	{"name":"River Delta Water Sample","condition":"A river delta research team needs a labelled sample.","challenge":"Collect only at the approved sampling point using the field kit.","choice":"Collect only at the approved sampling point using the field kit.","lesson":"Reliable water samples need clean containers and clear labels."},
	{"name":"City Transit Accessibility","condition":"A station needs its emergency route reviewed.","challenge":"Check step-free access, signs and audible or visual alerts with the station team.","choice":"Check step-free access, signs and audible or visual alerts with the station team.","lesson":"Emergency routes should work for people with different access needs."},
	{"name":"Power Station Perimeter","condition":"A power facility has requested a public-route safety check.","challenge":"Stay outside the restricted boundary and report damaged public signs.","choice":"Stay outside the restricted boundary and report damaged public signs.","lesson":"Never enter restricted electrical facilities; report hazards to qualified staff."},
	{"name":"Wildlife Corridor Census","condition":"A wildlife corridor needs a seasonal activity record.","challenge":"Use remote observation points and log tracks without blocking movement.","choice":"Use remote observation points and log tracks without blocking movement.","lesson":"Wildlife corridors must remain open and free from disturbance."},
	{"name":"Pollution Source Report","condition":"A stream has an unusual colour near a public path.","challenge":"Record the location from a safe distance and notify environmental staff.","choice":"Record the location from a safe distance and notify environmental staff.","lesson":"Do not touch or taste unknown water; report suspected pollution."},
	{"name":"Lighthouse Signal Check","condition":"A coastal warning light needs a status report.","challenge":"Check the public status panel and contact the authorised maintenance team.","choice":"Check the public status panel and contact the authorised maintenance team.","lesson":"Navigation signals must be maintained by trained personnel."},
	{"name":"Shipwreck Boundary Survey","condition":"A historic wreck site needs a visitor boundary review.","challenge":"Confirm the marked boundary and report damage without entering the water.","choice":"Confirm the marked boundary and report damage without entering the water.","lesson":"Protect historic sites and avoid unsafe underwater exploration."},
	{"name":"Snow Shelter Inventory","condition":"A mountain shelter needs a winter readiness check.","challenge":"Check blankets, emergency food and communication supplies.","choice":"Check blankets, emergency food and communication supplies.","lesson":"Cold-weather shelters need supplies and a clear emergency contact plan."},
	{"name":"Wildfire Evacuation Practice","condition":"A community wants to rehearse its evacuation route.","challenge":"Guide the practice group to the assembly point and complete the roll call.","choice":"Guide the practice group to the assembly point and complete the roll call.","lesson":"A rehearsed route and accurate attendance check reduce confusion."},
	{"name":"School Water Safety Day","condition":"A school is preparing a water-safety awareness activity.","challenge":"Help the instructor set up the supervised learning area and clear safety signs.","choice":"Help the instructor set up the supervised learning area and clear safety signs.","lesson":"Water safety learning should be led by trained instructors."},
	{"name":"Ranger Equipment Calibration","condition":"A ranger team needs its field instruments checked.","challenge":"Compare readings with the approved reference and log any instrument needing service.","choice":"Compare readings with the approved reference and log any instrument needing service.","lesson":"Uncalibrated instruments can lead to unsafe decisions."},
	{"name":"Remote Weather Balloon Recovery","condition":"A research balloon has landed near a marked field route.","challenge":"Locate it from the safe approach and notify the research team before handling.","choice":"Locate it from the safe approach and notify the research team before handling.","lesson":"Follow the research team's recovery instructions; do not handle unknown equipment."},
	{"name":"Mountain Pass Traffic Control","condition":"A narrow pass needs temporary visitor-flow coordination.","challenge":"Use the approved waiting points and keep emergency access clear.","choice":"Use the approved waiting points and keep emergency access clear.","lesson":"Clear traffic control prevents crowding on narrow mountain routes."},
	{"name":"Community Food Garden","condition":"A settlement is preparing a shared food garden.","challenge":"Check the planting plan, water access and approved native varieties.","choice":"Check the planting plan, water access and approved native varieties.","lesson":"Healthy community gardens depend on suitable plants and careful water use."},
	{"name":"Emergency Contact Tree","condition":"A remote settlement is updating its contact chain.","challenge":"Verify each role and backup contact with the community coordinator.","choice":"Verify each role and backup contact with the community coordinator.","lesson":"A current contact chain helps emergency information reach everyone."},
	{"name":"River Surge","condition":"Monsoon runoff is raising the river and changing the current.","challenge":"Find the safe bank route, check the warning markers and help the stranded survey crew.","choice":"Mark the safe crossing and guide the crew to high ground.","lesson":"Never enter a flooded channel; current strength can be deceptive."},
	{"name":"Underwater Cache","condition":"A sealed research case is visible in a clear shallow pool.","challenge":"Check the depth marker, use the approved dive line and recover the waterproof case.","choice":"Secure the dive line and recover the case with the buddy team.","lesson":"Never dive alone or enter unknown underwater spaces."},
	{"name":"Crocodile Territory","condition":"Fresh crocodile tracks have appeared near the public river access.","challenge":"Create a safe perimeter, warn visitors and guide the wildlife team to a distant observation point.","choice":"Close the bank access and report the tracks to the wildlife team.","lesson":"Keep a safe distance from crocodiles and never approach or feed them."},
	{"name":"Dinosaur Footprints","condition":"Large prehistoric footprints have been found near a remote valley.","challenge":"Photograph the track line from the marked observation point and secure the research camp.","choice":"Set a quiet observation perimeter and log the footprint direction.","lesson":"Observe wildlife and discoveries without chasing or disturbing them."},
	{"name":"Mountain Whiteout","condition":"Fast cloud cover has hidden the ridge markers.","challenge":"Use the beacon chain, check the weather station and guide the hikers to shelter.","choice":"Restore the ridge beacon and direct the group to the marked shelter.","lesson":"In low visibility, stay on marked routes and keep the group together."},
	{"name":"Glacier Meltwater","condition":"A new meltwater stream has cut across the mountain trail.","challenge":"Measure the flow from stable ground and mark a safe alternate route.","choice":"Record the water level and guide the team to the ridge crossing.","lesson":"Do not cross fast, cold meltwater without an approved crossing."},
	{"name":"Waterfall Rescue","condition":"A climber's radio signal is coming from the waterfall overlook.","challenge":"Use the upper rescue path and lower the approved rescue line from the stable platform.","choice":"Guide the rescue crew to the overlook and prepare the landing area.","lesson":"Wet rock is slippery; use the marked rescue platform."},
	{"name":"Canyon Echo","condition":"A distress call is bouncing around a narrow canyon.","challenge":"Use radio replies to identify the direction and place a beacon at the safe access point.","choice":"Coordinate two listening points and mark the confirmed route.","lesson":"Do not enter an unstable canyon passage to follow an echo."},
	{"name":"River Boat Engine","condition":"A rescue boat has lost power downstream.","challenge":"Deliver the sealed repair kit to the boat crew and mark the safe mooring point.","choice":"Guide the boat crew to the protected bank and bring the repair kit.","lesson":"Keep clear of moving water and let trained crew handle the boat."},
	{"name":"Deep Pool Survey","condition":"The river research team needs a depth and water-quality report.","challenge":"Use the floating sensor from the bank and log the readings.","choice":"Place the sensor from the marked platform and confirm the radio report.","lesson":"Use instruments from a stable bank instead of entering deep water."},
	{"name":"Flooded Metro","condition":"A city metro entrance is closed after water enters the lower concourse.","challenge":"Help staff close the lower access and guide passengers to the elevated exit.","choice":"Coordinate passenger counts and keep the accessible upper route clear.","lesson":"Never enter a flooded underground area."},
	{"name":"City Rooftop Landing","condition":"A rescue drone has identified a safe rooftop landing zone.","challenge":"Reach the marked roof through the stairwell or an authorised flight route and secure the landing beacon.","choice":"Guide the ground crew to the building and confirm the rooftop is clear.","lesson":"Use only marked landing zones and keep away from roof edges."},
	{"name":"Skyline Power Relay","condition":"A high-rise district has lost its emergency relay.","challenge":"Restore the backup beacon with the authorised technician and confirm coverage across the district.","choice":"Carry the backup battery to the rooftop service platform.","lesson":"Do not climb exterior structures; use authorised access routes."},
	{"name":"Urban River Tunnel","condition":"A storm drain inspection team has missed its check-in.","challenge":"Close the public approach, check the radio log and request a trained inspection crew.","choice":"Guide residents away from the entrance and relay the last known marker.","lesson":"Never enter a storm drain or tunnel during a flood alert."},
	{"name":"Dinosaur Sanctuary","condition":"A protected prehistoric wildlife reserve has reported a broken perimeter sensor.","challenge":"Repair the sensor from the outer service path and record animal movement without approaching.","choice":"Set a remote observation marker and alert the reserve team.","lesson":"Keep a wide distance from large wildlife."},
	{"name":"Raptor Nest Watch","condition":"A group of small fast-moving dinosaurs has been seen near a research camp.","challenge":"Move visitors behind the marked barrier and observe the animals from the hide.","choice":"Guide the research team to the protected observation deck.","lesson":"Do not approach nests or separate young animals from adults."},
	{"name":"Ancient River Crossing","condition":"A stone crossing has shifted after a flood.","challenge":"Inspect the structure from both banks and activate the alternate ferry point.","choice":"Set warning markers and guide the supply team to the ferry landing.","lesson":"Do not use a damaged bridge or unstable crossing."},
	{"name":"Mountain Cable Rescue","condition":"A supply cable has stopped above a steep valley.","challenge":"Secure the lower landing zone and coordinate a recovery with the trained mountain team.","choice":"Deliver the repair kit to the marked cable station.","lesson":"Keep clear of suspended loads and cable equipment."},
	{"name":"Cave Flood Warning","condition":"Water is rising inside a cave network.","challenge":"Activate the cave beacon and guide the survey team to the upper exit.","choice":"Relay the water-level report and close the lower entrance.","lesson":"Leave caves immediately when water levels rise."},
	{"name":"Island Airstrip","condition":"A remote island airstrip needs its landing markers checked.","challenge":"Inspect the runway edge lights and confirm the wind direction with ground staff.","choice":"Deliver replacement beacon batteries to the control hut.","lesson":"Keep the runway clear and follow airfield staff instructions."},
	{"name":"Coastal Crocodile Watch","condition":"A crocodile has been sighted near a mangrove boardwalk.","challenge":"Close the boardwalk section and guide visitors to the raised alternate path.","choice":"Notify the wildlife team and observe from the marked lookout.","lesson":"Never attempt to move or capture a crocodile."},
	{"name":"Monsoon Bridge Rescue","condition":"A river bridge has been closed after a sudden surge.","challenge":"Use the high-ground route to reach the far bank rescue station.","choice":"Coordinate the boat team from the marked safe landing.","lesson":"Do not cross a closed bridge or enter floodwater."},
	{"name":"River Delta Navigation","condition":"The delta channels have changed after heavy rain.","challenge":"Match the channel markers with the latest ranger chart and guide the supply boat to the safe landing.","choice":"Place a beacon at the approved landing and update the route report.","lesson":"Use current markers, not old route assumptions."},
	{"name":"Snow Leopard Tracking","condition":"Fresh snow leopard tracks cross a mountain research path.","challenge":"Record the tracks from a distance and redirect hikers to the alternate route.","choice":"Set a quiet observation point and notify the wildlife team.","lesson":"Never follow or corner a wild predator."},
	{"name":"Triceratops Research","condition":"A large herbivore has moved close to a field station.","challenge":"Move the research team behind the reinforced barrier and observe from the remote camera.","choice":"Secure supplies and report the animal's direction to the reserve staff.","lesson":"Even herbivores can be dangerous; give them room."},
	{"name":"Spinosaurus River Watch","condition":"A large river predator has been seen near a boat landing.","challenge":"Close the landing and move the crew to the elevated platform.","choice":"Use the remote camera and report the sighting to the ranger station.","lesson":"Keep away from large animals and deep water."},
	{"name":"Tyrannosaur Perimeter","condition":"A large predator has approached the outer research fence.","challenge":"Activate the remote warning beacon and move all staff to the reinforced shelter.","choice":"Check the perimeter camera and guide the ranger team from the safe station.","lesson":"Do not approach predators; use barriers and trained responders."},
	{"name":"Brachiosaurus Corridor","condition":"A large animal herd is blocking a forest road.","challenge":"Close the road and guide vehicles to the signed alternate route while the herd passes.","choice":"Record the herd movement from the observation hide.","lesson":"Give wildlife the right of way and never drive into a herd."},
	{"name":"Pteranodon Cliff Watch","condition":"Flying prehistoric animals are nesting near a cliff path.","challenge":"Close the exposed path and guide visitors to the sheltered viewing deck.","choice":"Install a remote observation marker away from the nesting area.","lesson":"Keep distance from nesting wildlife and cliff edges."},
	{"name":"Ankylosaurus Trail Repair","condition":"A heavy animal has damaged a trail barrier.","challenge":"Repair the barrier from the service side and mark a wildlife crossing corridor.","choice":"Guide the repair team to the alternate path.","lesson":"Do not block a wildlife corridor or approach the animal."},
	{"name":"River Rescue Beacon","condition":"A rescue beacon has fallen near a fast-flowing river.","challenge":"Use the marked bank route and recover the beacon with the retrieval pole.","choice":"Guide the rescue crew to the upper landing and relay the signal.","lesson":"Stay on stable ground beside fast water."},
	{"name":"Waterfall Power Station","condition":"A small hydro station has lost its warning light.","challenge":"Deliver the replacement lamp and confirm the walkway is clear.","choice":"Guide the technician to the service platform.","lesson":"Keep away from electrical equipment and moving water."},
	{"name":"Mountain Cable Car","condition":"A mountain cable car has stopped at a station.","challenge":"Help staff account for passengers and keep the station access clear.","choice":"Bring the emergency supply pack to the staffed platform.","lesson":"Do not attempt to operate cable equipment."},
	{"name":"City Flood Shelter","condition":"A city shelter needs extra drinking water and blankets.","challenge":"Deliver the supplies to the staffed entrance and help update the arrival list.","choice":"Coordinate the accessible route with shelter staff.","lesson":"Keep emergency entrances and accessible paths clear."},
	{"name":"Urban Wildlife Bridge","condition":"A wildlife overpass is blocked by debris.","challenge":"Clear the public-side approach and call the trained maintenance team.","choice":"Set a temporary warning marker and guide pedestrians to the alternate footpath.","lesson":"Do not enter the wildlife crossing while animals are using it."},
	{"name":"Riverbank Medical Rescue","condition":"A survey worker is waiting at a marked riverbank point.","challenge":"Bring the sealed first-aid pack and guide the responder to the stable access route.","choice":"Send the location and condition report to the ranger clinic.","lesson":"Let trained responders provide medical care."},
	{"name":"Deep Canyon Waterfall","condition":"A waterfall trail has been cut off by rockfall.","challenge":"Mark the closure and guide hikers to the upper lookout route.","choice":"Use the beacon to coordinate a safe return.","lesson":"Never cross fresh rockfall or unstable slopes."},
	{"name":"City Airport Diversion","condition":"A storm has changed the airport arrival plan.","challenge":"Deliver the updated beacon report to the operations desk and keep the service lane clear.","choice":"Guide passengers to the staffed waiting area.","lesson":"Follow airport ground staff and stay outside restricted areas."},
	{"name":"Jungle River Night Patrol","condition":"A night patrol has lost its river marker.","challenge":"Use the low-power beacon and restore the reflective marker from the bank.","choice":"Keep the radio link open and guide the patrol to the lit shelter.","lesson":"Avoid unmarked riverbanks at night."},
	{"name":"Prehistoric Valley Survey","condition":"Unusual tracks have appeared in a remote valley.","challenge":"Record the track size, direction and distance from a safe observation point.","choice":"Place a remote camera and report the findings to the research team.","lesson":"Never approach unknown large animals."}
]

const CITY_PRESSURE_EVENTS := [
	{"name":"Blackout at Central Junction","condition":"A sudden power failure disables several traffic signals while rain reduces visibility.","challenge":"Keep pedestrians away from the junction, guide responders through the marked service lane and restore the public crossing after clearance.","choice_fast":"Reach the signal control point with the authorised city technician and restore the backup crossing.","choice_team":"Coordinate temporary pedestrian routes with traffic staff and keep the emergency lane clear.","choice_rescue":"Help a stranded bus passenger reach the staffed shelter before the next weather alert."},
	{"name":"Metro Tunnel Emergency","condition":"A metro service stops inside the tunnel and the station switches to emergency lighting.","challenge":"Follow station staff instructions, keep passengers calm and support the platform evacuation plan.","choice_fast":"Guide passengers to the signed emergency exit with station staff.","choice_team":"Check the accessible route and coordinate a calm passenger count at the assembly point.","choice_rescue":"Help the station team locate a missing commuter using the passenger list."},
	{"name":"Airport Storm Diversion","condition":"A fast-moving storm forces an airport runway change and delays several arrivals.","challenge":"Keep the service area clear while ground staff coordinate aircraft and passenger movements.","choice_fast":"Deliver the updated runway beacon report to the authorised operations desk.","choice_team":"Help terminal staff guide passengers to the correct waiting area and accessible route.","choice_rescue":"Locate a separated family at the staffed information point and reunite them."},
	{"name":"Railway Platform Signal Failure","condition":"A platform signal fails during a busy arrival period and the station announces a service hold.","challenge":"Keep passengers behind the safety line and help staff maintain a clear platform.","choice_fast":"Deliver the fault report to the station controller using the public concourse route.","choice_team":"Guide passengers to the announced alternate platform with railway staff.","choice_rescue":"Assist a passenger who needs help reaching the staffed waiting area."},
	{"name":"High-Rise Smoke Alarm","condition":"A high-rise building activates its smoke alarm and the lifts are taken out of service.","challenge":"Support the building wardens, keep stairwells clear and account for residents at the assembly area.","choice_fast":"Guide residents along the signed stairwell route with the floor warden.","choice_team":"Check the accessible evacuation plan and report anyone needing trained assistance.","choice_rescue":"Help the wardens complete the floor-by-floor roll call from the safe assembly point."},
	{"name":"Night Market Power Cut","condition":"The night market loses power while a heavy crowd is moving between stalls.","challenge":"Keep exits visible, prevent blocked walkways and help vendors secure the public area.","choice_fast":"Open the marked pedestrian exit with event staff and guide visitors out calmly.","choice_team":"Coordinate lighting and accessible routes with the market safety team.","choice_rescue":"Help reunite a separated child with their guardian through the staffed help desk."},
	{"name":"Monsoon Underpass Flood","condition":"Heavy rain begins filling a city underpass and the warning barrier is raised.","challenge":"Close the route, redirect traffic and help people reach the elevated public walkway.","choice_fast":"Place the closure marker with city staff and guide pedestrians to the raised route.","choice_team":"Coordinate the detour with traffic staff and confirm the underpass remains empty.","choice_rescue":"Help a stranded delivery rider reach the staffed shelter from the dry side."},
	{"name":"Stadium Gate Pressure","condition":"A stadium entrance becomes crowded after a sudden schedule change.","challenge":"Keep the gates flowing, open the approved alternate entrance and protect accessible seating routes.","choice_fast":"Guide visitors toward the alternate gate with event marshals.","choice_team":"Coordinate clear announcements and a steady crowd flow with stadium staff.","choice_rescue":"Help a separated group reconnect at the staffed meeting point."},
	{"name":"Parking Structure Alarm","condition":"A fire alarm closes a section of a multi-level parking structure.","challenge":"Keep everyone outside the cordon and help staff confirm the public area is clear.","choice_fast":"Guide people to the open assembly area using the signed exit route.","choice_team":"Help wardens complete the vehicle-level roll call without re-entering the closed area.","choice_rescue":"Pass the last reported location of a missing visitor to the emergency coordinator."},
	{"name":"Hospital Backup Power Alert","condition":"A hospital switches to backup power during a city-wide outage.","challenge":"Keep emergency access clear and support staff moving essential supplies.","choice_fast":"Deliver the sealed supply cart to the designated hospital handover point.","choice_team":"Coordinate the accessible corridor and keep the ambulance entrance unobstructed.","choice_rescue":"Help the reception team locate a family member waiting for an update."},
	{"name":"Construction Crane Closure","condition":"Strong gusts cause a construction crane warning alarm near a public road.","challenge":"Keep the public outside the closure boundary and coordinate a safe pedestrian detour.","choice_fast":"Close the nearest marked approach with site safety staff.","choice_team":"Guide pedestrians to the signed alternate footpath and report damaged barriers.","choice_rescue":"Help a cyclist trapped behind the closure reach the open public route."},
	{"name":"Port Container Yard Alert","condition":"A container stack shifts during a storm and the port safety team closes the nearby lane.","challenge":"Keep workers and visitors outside the exclusion zone while the authorised crew assesses the area.","choice_fast":"Deliver the closure notice to the port control desk.","choice_team":"Guide staff to the designated assembly area and confirm the access lane is clear.","choice_rescue":"Pass the last check-in location of a missing worker to the port response coordinator."}
]

const FIELD_PRESSURE_EVENTS := [
	{"name":"Flash Flood at Fern Crossing","condition":"A sudden monsoon surge covers the lower trail and warning bells sound near the river.","challenge":"Move the team to high ground, account for visitors and reopen only the approved route.","choice_fast":"Reach the high-ground beacon using the marked ridge path.","choice_team":"Guide visitors to the staffed shelter and complete a roll call.","choice_rescue":"Use the ranger radio to locate a missing survey volunteer from the safe lookout."},
	{"name":"Wildfire Smoke on the Ridge","condition":"A wildfire smoke plume moves across the ridge and visibility begins to fall.","challenge":"Follow the ranger closure, move visitors upwind to the assembly point and report the smoke direction.","choice_fast":"Reach the ridge beacon by the signed evacuation route.","choice_team":"Coordinate the visitor roll call and guide the group to the staffed shelter.","choice_rescue":"Help the ranger team locate a missing radio operator from the safe perimeter."},
	{"name":"Canyon Rockfall","condition":"A rockfall blocks the familiar canyon trail and dust clouds reduce visibility.","challenge":"Keep everyone behind the barrier and find the approved alternate route to the rescue platform.","choice_fast":"Use the marked upper trail to reach the rescue beacon.","choice_team":"Account for the group and request the ranger engineer to inspect the blocked route.","choice_rescue":"Guide the stranded climber to the staffed platform using the radio team's directions."},
	{"name":"Night Radio Blackout","condition":"A storm interrupts the nearest radio relay and the night trail markers become difficult to see.","challenge":"Switch to the backup beacon plan and keep the group together at the last known checkpoint.","choice_fast":"Reach the backup beacon along the reflective marker route.","choice_team":"Keep the group at the staffed checkpoint and send the agreed emergency signal.","choice_rescue":"Locate the missing ranger's last confirmed marker with the search coordinator."},
	{"name":"Canopy Bridge Failure","condition":"A canopy bridge is closed after a support warning and a team member is waiting on the far platform.","challenge":"Use the approved rescue platform and keep everyone away from the closed bridge.","choice_fast":"Activate the marked flight or zipline rescue route if your character is authorised.","choice_team":"Coordinate the ground rescue crew and prepare the far-side landing area.","choice_rescue":"Guide the stranded ranger to the safe platform using the radio and rescue crew."},
	{"name":"Predator Near the Camp","condition":"A large wild animal is seen near the camp boundary after dark.","challenge":"Keep people and pets inside the protected area and allow wildlife a clear exit corridor.","choice_fast":"Activate the camp perimeter lights and move visitors to the staffed shelter.","choice_team":"Coordinate the wildlife ranger and keep the marked animal corridor empty.","choice_rescue":"Find the missing supply runner using the safe checkpoint radio network."},
	{"name":"Landslide Warning","condition":"Fresh soil movement triggers a slope warning and closes the lower trail.","challenge":"Move the team away from the slope and identify the open return route.","choice_fast":"Reach the upper beacon using the signed ridge detour.","choice_team":"Complete a roll call at the stable shelter and request an engineer inspection.","choice_rescue":"Guide the delayed ranger team to the safe checkpoint by radio."},
	{"name":"Lightning on the Open Ridge","condition":"Lightning warnings arrive while visitors are still near the exposed lookout.","challenge":"Move everyone to the designated shelter and keep the ridge closed until the all-clear.","choice_fast":"Guide the nearest visitors along the marked shelter route.","choice_team":"Check the visitor list and coordinate the shelter team.","choice_rescue":"Locate the separated guide through the ranger check-in system."},
	{"name":"Mountain Cable Car Stop","condition":"A cable car stops between stations during high winds and passengers request help.","challenge":"Coordinate the trained rescue crew and keep the landing area clear.","choice_fast":"Reach the lower station and deliver the passenger count to the rescue coordinator.","choice_team":"Prepare the marked landing area and coordinate radio updates with the crew.","choice_rescue":"Help the station team identify passengers needing additional assistance."},
	{"name":"Cave Beacon Emergency","condition":"A cave survey beacon reports a fault and the entrance is temporarily closed.","challenge":"Keep visitors outside the boundary and help the cave rescue team locate the last signal.","choice_fast":"Check the external relay panel from the marked service platform.","choice_team":"Coordinate the cave team's check-in schedule and keep the entrance clear.","choice_rescue":"Guide the rescue coordinator to the last recorded beacon location."},
	{"name":"Riverbank Night Evacuation","condition":"A river warning rises after dark and the lower camp must be cleared.","challenge":"Move visitors to the upper shelter, count the group and protect the rescue equipment.","choice_fast":"Carry the emergency beacon to the upper assembly point.","choice_team":"Guide the group along the reflective marker path and complete a roll call.","choice_rescue":"Help the ranger team find a missing camper from the last safe checkpoint."},
	{"name":"Wildlife Stampede Alert","condition":"A herd moves across the usual visitor trail and the ranger warning sounds.","challenge":"Close the crossing, keep visitors behind the barrier and let the herd pass undisturbed.","choice_fast":"Reach the far-side gate and close the visitor route with the ranger.","choice_team":"Guide visitors to the alternate trail and confirm everyone is accounted for.","choice_rescue":"Locate a separated ranger from the radio check-in point without entering the herd's path."}
] ["listen for the distress call","scan the trail for fresh tracks","check the weather and choose a safe route","mark the location for the ranger team","inspect the bridge from firm ground","collect the dropped radio and restore contact","guide the visitors to the marked shelter","photograph wildlife from a respectful distance","place a warning marker beside the hazard","follow the stream from the safe bank","check the water station supplies","use the whistle to signal the team","read the trail sign and verify the route","help the trained rescuer prepare the transport crate","record the bird calls without approaching the nest","repair the beacon and test its signal","share the supplies with the field team","clear loose branches from the marked path","rest at the ranger shelter and refill water","report the animal sighting to the wildlife team","follow the old map to a hidden waterfall","solve the trail-marker puzzle","prepare a safe meal from approved forest supplies","repair the mountain footbridge with the ranger team","reunite the lost puppy with its family","cross the river using the marked safe route","identify constellations to find the night trail","collect seeds from approved forest plants","record bird calls without disturbing nests","deliver festival supplies to the village","solve the cave echo puzzle from the safe entrance","build a rain shelter with the team","mark the clean spring for the water team","guide families away from rising floodwater","recover the ranger team's lost rescue drone","follow the marked lanterns into the hidden cave","decode the ancient stone markers beside the old gate","cross the checked canopy rope bridge with the ranger team","climb the secured crystal ridge route","use the inspected ranger zipline to reach the far lookout","rescue the stranded climber from the marked platform","search the ravine for the missing rescue drone","restore the beacon at the abandoned outpost","find the hidden passage behind the waterfall","guide the team through the canyon without leaving the marked trail","guide residents to the marked city shelter","secure the rooftop landing zone for the rescue aircraft","deliver emergency supplies to the city clinic","check the overpass and report structural damage","coordinate a safe evacuation with city responders","help the ranger team reopen the wildlife corridor","prepare a first-aid station with trained responders","restore the emergency beacon from the safe access path","document suspected poaching evidence without confronting anyone","inspect floodgate warning markers with the ranger crew"]

const ACTIONS := [
	"listen for the distress call",
	"scan the trail for fresh tracks",
	"check the weather and choose a safe route",
	"mark the location for the ranger team",
	"inspect the bridge from firm ground",
	"collect the dropped radio and restore contact",
	"guide the visitors to the marked shelter",
	"photograph wildlife from a respectful distance",
	"place a warning marker beside the hazard",
	"follow the stream from the safe bank",
	"check the water station supplies",
	"use the whistle to signal the team",
	"read the trail sign and verify the route",
	"help the trained rescuer prepare the transport crate",
	"record the bird calls without approaching the nest",
	"repair the beacon and test its signal",
	"share the supplies with the field team",
	"clear loose branches from the marked path",
	"rest at the ranger shelter and refill water",
	"report the animal sighting to the wildlife team",
	"follow the old map to a hidden waterfall",
	"solve the trail-marker puzzle",
	"prepare a safe meal from approved forest supplies",
	"repair the mountain footbridge with the ranger team",
	"reunite the lost puppy with its family",
	"cross the river using the marked safe route",
	"identify constellations to find the night trail",
	"collect seeds from approved forest plants",
	"record bird calls without disturbing nests",
	"deliver festival supplies to the village",
	"solve the cave echo puzzle from the safe entrance",
	"build a rain shelter with the team",
	"mark the clean spring for the water team",
	"guide families away from rising floodwater",
	"recover the ranger team's lost rescue drone",
	"follow the marked lanterns into the hidden cave",
	"decode the ancient stone markers beside the old gate",
	"cross the checked canopy rope bridge with the ranger team",
	"climb the secured crystal ridge route",
	"use the inspected ranger zipline to reach the far lookout",
	"rescue the stranded climber from the marked platform",
	"search the ravine for the missing rescue drone",
	"restore the beacon at the abandoned outpost",
	"find the hidden passage behind the waterfall",
	"guide the team through the canyon without leaving the marked trail",
	"guide residents to the marked city shelter",
	"secure the rooftop landing zone for the rescue aircraft",
	"deliver emergency supplies to the city clinic",
	"check the overpass and report structural damage",
	"coordinate a safe evacuation with city responders",
	"help the ranger team reopen the wildlife corridor",
	"prepare a first-aid station with trained responders",
	"restore the emergency beacon from the safe access path",
	"document suspected poaching evidence without confronting anyone",
	"inspect floodgate warning markers with the ranger crew"
]

const SPECIAL_MISSION_ACTIONS := {
	"city underground tunnel blackout evacuation": ["Reach the tunnel emergency panel from the public service corridor and report the active exit lights.", "Coordinate the passenger count with station staff and guide everyone to the staffed assembly point.", "Help the response team locate a commuter waiting at the last marked help point."],
	"city metro train emergency platform response": ["Follow the station controller's route and guide passengers behind the platform safety line.", "Check the step-free exit with station staff and keep the emergency walkway clear.", "Help the team reunite a separated passenger with their group at the help desk."],
	"city elevated highway rescue convoy": ["Deliver the road-closure update to the authorised traffic control point.", "Guide the rescue convoy along the cleared service route and confirm each vehicle checks in.", "Help a stranded driver reach the protected roadside assembly area."],
	"city airport storm diversion coordination": ["Deliver the updated runway beacon report to the airport operations desk.", "Coordinate passenger directions with terminal staff while the storm diversion is active.", "Reunite a separated family at the staffed airport information point."],
	"city railway signal failure response": ["Carry the signal fault report to the station controller using the public concourse.", "Guide passengers to the announced alternate platform with railway staff.", "Help a passenger who needs assistance reach the staffed waiting area."],
	"city high-rise smoke evacuation": ["Guide residents along the signed stairwell route with the building wardens.", "Check the accessible evacuation route and report anyone needing trained assistance.", "Complete the floor roll call at the safe assembly point with the wardens."],
	"city stadium crowd surge prevention": ["Open the approved alternate gate with event marshals and guide visitors calmly.", "Keep the accessible walkway clear and coordinate the crowd flow with stadium staff.", "Help a separated group reconnect at the staffed meeting point."],
	"city flooded underpass evacuation": ["Place the underpass closure marker with city staff and guide people to the raised route.", "Coordinate the detour with traffic staff and confirm the underpass is clear.", "Help a stranded rider reach the staffed shelter from the dry side."],
	"city port container yard emergency perimeter": ["Deliver the closure notice to port control without entering the restricted yard.", "Guide workers to the designated assembly area and confirm the access lane is clear.", "Pass the missing worker's last check-in location to the port response coordinator."],
	"city earthquake bridge inspection": ["Inspect visible bridge warning markers from the public approach and report the closure status.", "Guide traffic to the signed alternate crossing with the city response team.", "Recover the dropped emergency radio from the open public route."],
	"city hospital backup power coordination": ["Deliver the sealed emergency supply cart to the hospital handover point.", "Keep the ambulance entrance clear and guide staff along the accessible corridor.", "Help reception locate a family member waiting for an update."],
	"city hazardous spill exclusion response": ["Set the public warning boundary from the safe side and notify the specialist response team.", "Guide pedestrians to the signed detour and keep the emergency lane clear.", "Pass the location report to the trained hazardous-materials coordinator."],
	"city tram power outage passenger assistance": ["Coordinate the passenger exit with the tram operator at the approved stop.", "Guide passengers to the accessible replacement transport point.", "Help the operator reunite a separated passenger with their group."],
	"city flooded parking structure evacuation": ["Guide people from the open parking levels to the marked assembly area.", "Complete the level-by-level roll call with the building wardens.", "Pass a missing visitor's last reported location to the emergency coordinator."],
	"city night bus breakdown escort": ["Guide passengers to the staffed roadside waiting point away from moving traffic.", "Coordinate replacement transport and confirm every passenger is accounted for.", "Help a passenger recover a lost bag through the bus operator's lost-property desk."],
	"city rooftop helicopter rescue coordination": ["Check the marked rooftop landing zone with the authorised ground crew.", "Deliver the rescue team's passenger count and keep the landing area clear.", "Guide the ground team to the correct rooftop access point using the beacon."],
	"forest wildfire smoke evacuation": ["Reach the ridge beacon by the signed evacuation route and report the smoke direction.", "Guide visitors to the staffed shelter and complete the group roll call.", "Help the ranger team locate a missing radio operator from the safe perimeter."],
	"canyon rockfall ranger rescue": ["Use the marked upper trail to reach the rescue beacon without entering the rockfall zone.", "Coordinate the ranger engineer's inspection and keep the group behind the barrier.", "Guide the stranded climber to the staffed platform using the rescue team's radio directions."],
	"monsoon river surge warning mission": ["Update the river warning marker from firm ground and report the changed level.", "Guide visitors to the upper shelter and complete the roll call.", "Use the ranger radio to locate a missing survey volunteer from the safe lookout."],
	"cave flood beacon recovery": ["Check the external relay panel from the marked service platform.", "Coordinate the cave team's check-in and keep the closed entrance clear.", "Guide the rescue coordinator to the last recorded beacon location."],
	"mountain cable car passenger rescue": ["Deliver the passenger count to the cable-car rescue coordinator at the lower station.", "Prepare the marked landing area and coordinate radio updates with the trained crew.", "Help station staff identify passengers who need additional assistance."],
	"lightning storm shelter evacuation": ["Guide visitors from the exposed lookout to the designated shelter route.", "Check the visitor list and coordinate the shelter roll call.", "Locate the separated guide through the ranger check-in system."],
	"jungle night predator route diversion": ["Activate the camp perimeter alert and guide visitors to the staffed shelter.", "Coordinate with the wildlife ranger and keep the animal corridor empty.", "Find the missing supply runner using the safe checkpoint radio network."],
	"wildlife stampede visitor evacuation": ["Close the crossing with the ranger and keep visitors behind the marked barrier.", "Guide visitors to the alternate trail and confirm everyone is accounted for.", "Locate the separated ranger through the radio check-in point without entering the herd's path."],
	"broken suspension bridge team evacuation": ["Close the damaged bridge and activate the approved rescue platform.", "Coordinate the ground rescue crew and prepare the far-side landing area.", "Use an authorised character ability only at the marked rescue point to reach the stranded ranger."],
	"jungle canopy supply recovery": ["Follow the marked canopy route and recover the sealed supply case from the ranger platform.", "Secure the rope bridge and lower the supplies to the staffed forest checkpoint.", "Leave the marked route and climb an uninspected branch."],
	"forest ranger tower beacon repair": ["Reach the tower by its inspected access path and replace the beacon power unit.", "Test the signal from the marked platform and report the result to the ranger station.", "Climb the closed outer frame without checking its condition."],
	"monsoon jungle shelter evacuation": ["Guide visitors along the raised trail to the staffed high-ground shelter.", "Complete the roll call and deliver the sealed emergency supply pack.", "Take the group through the flooded low trail."],
	"wildlife corridor restoration": ["Clear the public-side approach and place the approved corridor warning markers.", "Coordinate with the wildlife ranger and keep the animal passage open.", "Enter the corridor while wildlife is moving through it."],
	"river cave rescue team extraction": ["Stay at the marked cave entrance and relay the rescue team's last confirmed signal.", "Guide the responders to the external handover platform and account for the team.", "Enter the closed cave passage without the rescue coordinator."],
	"ancient forest temple restoration": ["Meet the caretaker and inspect the marked restoration area.", "Recover the protected record and deliver the restoration kit to the caretaker.", "Move protected objects without permission or enter the closed heritage area."],
	"jungle research camp equipment recovery": ["Locate the marked research case and check its seal before moving it.", "Restore radio contact and escort the scientist to the staffed camp entrance.", "Open unknown research equipment without the field team's approval."],
	"mountain ridge rescue convoy": ["Check the ridge warning markers and guide the convoy along the approved route.", "Protect the supply vehicle and coordinate the rescue-team handover.", "Drive onto the closed unstable slope."],
	"waterfall trail bridge restoration": ["Close the damaged crossing and guide visitors to the signed alternate trail.", "Deliver the repair kit to the ranger engineer and reopen only after inspection.", "Cross the damaged bridge before it is cleared."],
	"night forest missing ranger search": ["Check the last confirmed beacon and keep the radio channel open.", "Follow the reflective markers and guide the missing ranger to the staffed shelter.", "Split from the search team and enter an unmarked trail alone."],
	"jungle village emergency supply escort": ["Load the sealed emergency supplies and confirm the village handover list.", "Escort the supply vehicle along the marked forest road and report its arrival.", "Leave the supplies unattended beside the road."]
}


const WORLD_CITY_REFERENCES := [
	"India|Mumbai|Delhi|Bengaluru",
	"United States|New York|Los Angeles|Chicago",
	"United Kingdom|London|Manchester|Edinburgh",
	"France|Paris|Marseille|Lyon",
	"Germany|Berlin|Munich|Hamburg",
	"Japan|Tokyo|Osaka|Kyoto",
	"China|Beijing|Shanghai|Shenzhen",
	"Canada|Toronto|Vancouver|Montreal",
	"Australia|Sydney|Melbourne|Brisbane",
	"Brazil|Sao Paulo|Rio de Janeiro|Brasilia",
	"South Africa|Johannesburg|Cape Town|Durban",
	"Italy|Rome|Milan|Florence",
	"Spain|Madrid|Barcelona|Valencia",
	"Mexico|Mexico City|Guadalajara|Monterrey",
	"Russia|Moscow|Saint Petersburg|Kazan",
	"South Korea|Seoul|Busan|Incheon",
	"Indonesia|Jakarta|Surabaya|Bandung",
	"Thailand|Bangkok|Chiang Mai|Phuket",
	"Malaysia|Kuala Lumpur|George Town|Johor Bahru",
	"United Arab Emirates|Dubai|Abu Dhabi|Sharjah",
	"Saudi Arabia|Riyadh|Jeddah|Mecca",
	"Turkey|Istanbul|Ankara|Izmir",
	"Egypt|Cairo|Alexandria|Giza",
	"Nigeria|Lagos|Abuja|Kano",
	"Kenya|Nairobi|Mombasa|Kisumu",
	"Argentina|Buenos Aires|Cordoba|Rosario",
	"Chile|Santiago|Valparaiso|Concepcion",
	"Colombia|Bogota|Medellin|Cali",
	"Peru|Lima|Cusco|Arequipa",
	"Netherlands|Amsterdam|Rotterdam|The Hague",
	"Switzerland|Zurich|Geneva|Basel",
	"Sweden|Stockholm|Gothenburg|Malmo",
	"Norway|Oslo|Bergen|Trondheim",
	"Denmark|Copenhagen|Aarhus|Odense",
	"Finland|Helsinki|Tampere|Turku",
	"Poland|Warsaw|Krakow|Gdansk",
	"Ukraine|Kyiv|Lviv|Odesa",
	"Greece|Athens|Thessaloniki|Patras",
	"Portugal|Lisbon|Porto|Braga",
	"Ireland|Dublin|Cork|Galway",
	"Belgium|Brussels|Antwerp|Ghent",
	"Austria|Vienna|Salzburg|Graz",
	"Czechia|Prague|Brno|Ostrava",
	"Hungary|Budapest|Debrecen|Szeged",
	"Romania|Bucharest|Cluj-Napoca|Timisoara",
	"New Zealand|Auckland|Wellington|Christchurch",
	"Philippines|Manila|Cebu City|Davao City",
	"Vietnam|Ho Chi Minh City|Hanoi|Da Nang",
	"Pakistan|Karachi|Lahore|Islamabad",
	"Bangladesh|Dhaka|Chattogram|Khulna",
	"Sri Lanka|Colombo|Kandy|Galle",
	"Nepal|Kathmandu|Pokhara|Lalitpur",
	"Israel|Jerusalem|Tel Aviv|Haifa",
	"Morocco|Casablanca|Marrakesh|Rabat",
	"Ghana|Accra|Kumasi|Tamale",
	"Ethiopia|Addis Ababa|Dire Dawa|Mekelle",
	"Tanzania|Dar es Salaam|Dodoma|Arusha",
	"Algeria|Algiers|Oran|Constantine",
	"Tunisia|Tunis|Sfax|Sousse",
	"Iraq|Baghdad|Basra|Erbil",
	"Qatar|Doha|Al Rayyan|Lusail",
	"Oman|Muscat|Salalah|Sohar",
	"Kazakhstan|Almaty|Astana|Shymkent",
	"Uzbekistan|Tashkent|Samarkand|Bukhara",
	"Mongolia|Ulaanbaatar|Erdenet|Darkhan",
	"Cambodia|Phnom Penh|Siem Reap|Battambang",
	"Myanmar|Yangon|Mandalay|Naypyidaw",
	"Ecuador|Quito|Guayaquil|Cuenca",
	"Venezuela|Caracas|Maracaibo|Valencia",
	"Uruguay|Montevideo|Salto|Paysandu",
	"Bolivia|La Paz|Santa Cruz|Cochabamba"
]
static func generated_city_name(chunk_x: int, chunk_z: int) -> String:
	var city_index := posmod(abs(("%d:%d" % [chunk_x, chunk_z]).hash()), 1000)
	var reference_index := posmod(city_index, WORLD_CITY_REFERENCES.size())
	var district_number := int(city_index / WORLD_CITY_REFERENCES.size()) + 1
	var fields := String(WORLD_CITY_REFERENCES[reference_index]).split("|")
	var city_name := String(fields[1 + posmod(district_number - 1, 3)])
	return city_name + " District " + str(district_number)

static func generated_city_country(chunk_x: int, chunk_z: int) -> String:
	var city_index := posmod(abs(("%d:%d" % [chunk_x, chunk_z]).hash()), 1000)
	var fields := String(WORLD_CITY_REFERENCES[posmod(city_index, WORLD_CITY_REFERENCES.size())]).split("|")
	return String(fields[0])


static func _is_city_mission_type(mission_type: String) -> bool:
	for keyword in ["city", "bank", "atm", "debit card", "cash courier", "market", "shop", "urban", "rail-yard", "high-rise", "skyscraper", "marriage hall", "celebration hall", "festival", "bus depot", "railway", "metro", "tram", "airport", "aircraft", "public park", "community kitchen", "repair shop", "hospital", "police station", "fire station", "school evacuation", "community clean-water", "community first-aid", "community water purification", "clinic", "apartment", "library", "museum", "power station", "power-grid", "rescue centre", "rail station", "hotel", "settlement", "stadium", "tunnel", "parking", "underpass", "rooftop", "port", "highway", "traffic signal", "terminal", "courthouse", "university", "cinema", "theatre", "gallery", "aquarium", "fuel station", "data centre", "factory", "warehouse", "greenhouse", "water treatment", "recycling centre", "construction site", "pedestrian bridge", "neighbourhood", "neighborhood"]:
		if mission_type.contains(keyword):
			return true
	return false


static func region_for(world_seed: int, chunk_x: int, chunk_z: int) -> Dictionary:
	var key := "%d:%d:%d" % [world_seed, chunk_x, chunk_z]
	var global_location := WorldAtlas.location_for_chunk(chunk_x, chunk_z)
	var rng := RandomNumberGenerator.new()
	rng.seed = abs(key.hash())
	var biome_pool: Array = []
	var choose_city := rng.randf() < 0.20
	# Keep the world composition aligned with the game's 80/20 identity:
	# 80% forest and jungle regions, 20% city regions. Rivers, waterfalls,
	# wetlands and mountain features remain available inside forest regions.
	var wilderness_settings := ["jungle", "bamboo_grove", "lakeside", "mountain", "meadow", "autumn_forest", "forest_night", "sunset_ridge", "waterfall", "hut", "ancient_ruins", "crystal_canyon", "canopy_highlands", "hidden_caves", "island", "river", "deep_river", "crystal_lake"]
	for biome_entry in BIOMES:
		var biome_setting := String(biome_entry.get("setting", ""))
		var is_city_biome := biome_setting == "city"
		var is_wilderness_biome := wilderness_settings.has(biome_setting)
		if (choose_city and is_city_biome) or (not choose_city and is_wilderness_biome):
			biome_pool.append(biome_entry)
	var biome: Dictionary = biome_pool[rng.randi_range(0, biome_pool.size() - 1)]
	var prefix: String = PLACE_PREFIXES[rng.randi_range(0, PLACE_PREFIXES.size() - 1)]
	var suffix: String = PLACE_SUFFIXES[rng.randi_range(0, PLACE_SUFFIXES.size() - 1)]
	var water_name: String = WATER_NAMES[rng.randi_range(0, WATER_NAMES.size() - 1)]
	var landmark: String = LANDMARKS[rng.randi_range(0, LANDMARKS.size() - 1)]
	var forest_name := ""
	var forest_sector := 0
	if not choose_city:
		var forest_hash := abs(("%d:%d:%d" % [world_seed, chunk_x, chunk_z]).hash())
		forest_name = String(FOREST_NAMES[posmod(forest_hash, FOREST_NAMES.size())])
		forest_sector = posmod(int(forest_hash / FOREST_NAMES.size()), 9999) + 1
	var species: Array[String] = []
	var species_pool: Array = SPECIES.duplicate()
	species_pool.shuffle()
	for i in range(5):
		species.append(String(species_pool[i]))
	var weather: String = WEATHER[rng.randi_range(0, WEATHER.size() - 1)]
	var event: Dictionary = WORLD_EVENTS[rng.randi_range(0, WORLD_EVENTS.size() - 1)].duplicate(true)
	var specialist_pool: Array = FIELD_SPECIALISTS.duplicate(true)
	var selected_specialists: Array = []
	for specialist_index in range(3):
		var chosen_index := rng.randi_range(0, specialist_pool.size() - 1)
		selected_specialists.append(specialist_pool.pop_at(chosen_index))
	var water_depth := rng.randi_range(1, 3)
	var fish_pool := ["Rohu","Catla","Mrigal","Golden Mahseer","Hill Trout","Freshwater Barb","Silver Carp","Giant Golden Mahseer","River Titan Catfish","Silver Arowana","Crystalfin Giant Carp","Moonfin Koi","Bluewater Mahseer","Crystalback Catfish","Amber River Carp","Mistwater Stingray"]
	var fish_species: Array[String] = []
	fish_pool.shuffle()
	for fish_index in range(water_depth + 1):
		fish_species.append(fish_pool[fish_index])
	return {
		"world_name": String(global_location.get("world_name", "The Wildlands")),
		"continent": String(global_location.get("continent", "Open Ocean")),
		"latitude": float(global_location.get("latitude", 0.0)),
		"longitude": float(global_location.get("longitude", 0.0)),
		"map_x": int(global_location.get("map_x", 0)),
		"map_y": int(global_location.get("map_y", 0)),
		"seed": abs(key.hash()),
		"chunk_x": chunk_x,
		"chunk_z": chunk_z,
		"region_name": generated_city_name(chunk_x, chunk_z) if choose_city else forest_name + " Sector " + str(forest_sector),
		"forest_name": forest_name,
		"forest_sector": forest_sector,
		"city_name": generated_city_name(chunk_x, chunk_z) if String(biome["setting"]) == "city" else "",
		"city_index": posmod(abs(("%d:%d" % [chunk_x, chunk_z]).hash()), 1000) if String(biome["setting"]) == "city" else -1,
		"city_country": generated_city_country(chunk_x, chunk_z) if String(biome["setting"]) == "city" else "",
		"world_region_share": "city_20_percent" if String(biome["setting"]) == "city" else "wilderness_80_percent",
		"biome_id": String(biome["id"]),
		"biome_name": String(biome["name"]),
		"setting": String(biome["setting"]),
		"water_type": String(biome["water"]),
		"water_name": water_name,
		"water_depth": water_depth,
		"fish_species": fish_species,
		"ground": String(biome["ground"]),
		"landmark": landmark,
		"species": species,
		"weather": weather,
		"world_event": event,
		"field_specialists": selected_specialists
	}

static func create_mission(region: Dictionary, sequence: int, player_name: String = "Ranger") -> Dictionary:
	var seed_text := "%s:%d:%s" % [String(region.get("seed", 0)), sequence, String(region.get("region_name", ""))]
	var rng := RandomNumberGenerator.new()
	rng.seed = abs(seed_text.hash())
	# Standalone operations rotate between wilderness and settlement locations.
	# Every operation has its own briefing, objectives, squad roles and extraction.
	var field_mission_types: Array[String] = []
	var city_mission_types: Array[String] = []
	for candidate in MISSION_TYPES:
		var candidate_name := String(candidate)
		if _is_city_mission_type(candidate_name):
			city_mission_types.append(candidate_name)
		else:
			field_mission_types.append(candidate_name)
	var operation_slot := posmod(sequence - 1, 5)
	# Mission category follows the generated world region, not an unrelated
	# sequence slot. This keeps city assignments inside city regions and field
	# operations inside wilderness regions while preserving the world mix.
	var region_is_city := String(region.get("setting", "jungle")) == "city"
	var mission_type := "wildlife rescue"
	if region_is_city and not city_mission_types.is_empty():
		mission_type = city_mission_types[posmod(sequence - 1, city_mission_types.size())]
	elif not field_mission_types.is_empty():
		mission_type = field_mission_types[posmod(sequence - 1, field_mission_types.size())]
	# Regularly mix tactical encounters into the same region category.
	# Rescue, survival and exploration assignments remain in the endless rotation.
	var tactical_slot := operation_slot in [1, 2, 3] or (operation_slot == 4 and posmod(int(sequence / 5), 2) == 0)
	if tactical_slot:
		var tactical_pool: Array[String] = []
		for tactical_candidate in TACTICAL_MISSION_TYPES:
			var tactical_name := String(tactical_candidate)
			if _is_city_mission_type(tactical_name) == region_is_city:
				tactical_pool.append(tactical_name)
		if not tactical_pool.is_empty():
			mission_type = tactical_pool[posmod(sequence - 1, tactical_pool.size())]
	# Every catalogue entry keeps its own category; special operations are
	# part of the 330 operation themes and 17 tactical encounter templates with 144 field variations rather than replacing other entries.
	if mission_type.contains("signal fire"):
		region["setting"] = "jungle"
	if mission_type.contains("island") or mission_type.contains("lagoon") or mission_type.contains("reef") or mission_type.contains("coastal village"):
		region["setting"] = "island"
	if _is_city_mission_type(mission_type):
		region["setting"] = "city"
	if mission_type.contains("bandit") or mission_type.contains("stolen") or mission_type.contains("village defence") or mission_type.contains("poacher") or mission_type.contains("convoy") or mission_type.contains("smuggler") or mission_type.contains("hostage") or mission_type.contains("logging camp") or mission_type.contains("raider") or mission_type.contains("hostile") or mission_type.contains("ambush") or mission_type.contains("blockade") or mission_type.contains("infiltration") or mission_type.contains("outpost defence") or mission_type.contains("depot raid") # Route hostile rescue operations into tactical encounters, but keep wildlife, companion and civilian rescue missions peaceful.
	or mission_type.contains("warehouse recovery") or mission_type.contains("hostage") or mission_type.contains("under hostile fire") or mission_type.contains("checkpoint"):
		var bandit_mission := _create_bandit_mission(region, sequence, player_name, mission_type, rng)
		return decorate_mission(bandit_mission, region, sequence, rng)
	var animal: String = String(region.get("species", ["forest animal"])[rng.randi_range(0, 4)])
	var place: String = String(region.get("region_name", "the next region"))
	var water: String = String(region.get("water_name", "the nearby pond"))
	var landmark: String = String(region.get("landmark", "the ranger shelter"))
	var weather: String = String(region.get("weather", "changing weather"))
	var event: Dictionary = region.get("world_event", WORLD_EVENTS[0]).duplicate(true)
	var specialists: Array = region.get("field_specialists", FIELD_SPECIALISTS.slice(0, 3))
	var specialist_names: Array[String] = []
	for specialist in specialists:
		specialist_names.append(String(specialist.get("name", "Ranger")) + " (" + String(specialist.get("role", "Field Specialist")) + ")")
	var specialist_line := ", ".join(PackedStringArray(specialist_names))
	# Rotate three distinct action prompts per mission. This avoids repeating
	# the same option set on adjacent missions and cycles through the full library.
	var action_offset := posmod((sequence - 1) * 3, ACTIONS.size())
	var action_a: String = ACTIONS[action_offset]
	var action_b: String = ACTIONS[posmod(action_offset + 1, ACTIONS.size())]
	var action_c: String = ACTIONS[posmod(action_offset + 2, ACTIONS.size())]
	# Purpose-built operations make every special movement ability genuinely useful.
	if mission_type.contains("teleport"):
		action_a = "Use Guardian Teleport to cross the broken bridge and reach the stranded ranger."
		action_b = "Check the landing marker, then use Teleport Back if you need to retrace the route."
		action_c = "Attempt the closed bridge on foot without checking the rescue crossing."
	elif mission_type.contains("flight"):
		action_a = "Use Skybreak Flight to reach the high canopy rescue platform, then land on the marked safe deck."
		action_b = "Check the landing beacon and guide the ranger team from the elevated platform."
		action_c = "Climb the unstable canopy edge without using the marked flight route."
	elif mission_type.contains("signal fire"):
		action_a = "Light the controlled signal fire at the dry rescue camp to guide the incoming team."
		action_b = "Keep the fire within the marked stone ring and report when rescuers see the signal."
		action_c = "Light a fire beside the river during heavy rain."
	elif mission_type == "community water purification":
		action_a = "Test the spring water with the field kit and follow the purifier instructions."
		action_b = "Set up the clean-water station, label safe containers and record the supply level."
		action_c = "Tell residents to drink untreated water without checking it."
	elif mission_type == "school evacuation drill":
		action_a = "Count the children, explain the calm exit route and guide them to the marked assembly point."
		action_b = "Ask the teacher to lead the class while you check the route and report attendance."
		action_c = "Rush the group through an unverified shortcut."
	elif mission_type == "wildlife camera maintenance":
		action_a = "Approach the camera from the marked service path and replace its battery without disturbing the habitat."
		action_b = "Record the camera location and ask the wildlife ranger to check the equipment."
		action_c = "Chase the animal away to reach the camera."
	elif mission_type == "remote clinic cold-chain delivery":
		action_a = "Check the insulated medical carrier and deliver it directly to the clinic responder."
		action_b = "Confirm the clinic's receipt and record the carrier condition with the radio team."
		action_c = "Leave the medical carrier in the sun beside the trail."
	elif mission_type == "landslide shelter construction":
		action_a = "Check the slope warning markers and build the temporary shelter on the approved stable ground."
		action_b = "Move the supplies to the ranger-approved site and help secure the shelter frame."
		action_c = "Build beside the unstable slope to save walking time."
	elif mission_type == "cave air-quality survey":
		action_a = "Check the cave-entry status and use the ranger air monitor from the approved survey boundary."
		action_b = "Record the readings and ask the cave team to confirm whether entry is permitted."
		action_c = "Enter an unverified cave passage alone."
	elif mission_type == "forest radio relay repair":
		action_a = "Inspect the relay from the marked access platform and replace the approved power unit."
		action_b = "Use the backup radio to coordinate the repair and confirm the signal from the ranger station."
		action_c = "Climb the damaged tower without a safety check."
	elif mission_type == "lost trail team reunion":
		action_a = "Keep the radio channel open, confirm the team's last known marker and guide them to the staffed checkpoint."
		action_b = "Ask the team to stay together while you send a ranger search update and safe route instructions."
		action_c = "Split up and search unknown trails without communication."
	if mission_type in ["city market supply delivery","market vegetable stock check","city traffic signal repair","shop emergency kit restock","city bus evacuation support","urban delivery route rescue","city wildlife corridor inspection","community market safety patrol","city general store delivery","market crowd guidance","festival stage safety check","marriage hall guest assistance","celebration hall safety inspection","community kitchen supply delivery","public park lost child reunion","bus depot route inspection","railway platform accessibility check","airport runway beacon check","aircraft medical supply loading","river ferry boarding assistance","camel caravan water stop support","animal companion shelter setup","dog companion scent trail search","cat companion observation patrol","city repair shop tool recovery","city hospital patient transport coordination","urban apartment block evacuation support","city metro lost commuter reunion","city school shelter supply distribution","city storm drain inspection","urban pedestrian bridge safety patrol","city night market crowd assistance","city bus terminal accessibility review","city railway lost property recovery","city airport terminal emergency supply check","urban rooftop water tank safety inspection","city fire station equipment restock","city community kitchen meal delivery","urban wildlife rescue from traffic island","city power outage neighbourhood welfare check","city library emergency exit inspection","urban construction site public safety report","city public garden irrigation repair","city ambulance route clearance","city riverfront night safety patrol","city animal shelter supply delivery","city bicycle lane hazard survey","urban school safe pickup coordination","city emergency radio relay restoration","city sports ground crowd guidance","mountain cable car station inspection"]:
		action_a = "Check the public area, confirm the request with the responsible staff and record the supplies or safety points."
		action_b = "Coordinate with the site manager, help visitors or residents and complete the task along the approved route."
		action_c = "Enter a restricted work area or move equipment without permission."
	if SPECIAL_MISSION_ACTIONS.has(mission_type):
		var mission_actions: Array = SPECIAL_MISSION_ACTIONS[mission_type]
		action_a = String(mission_actions[0])
		action_b = String(mission_actions[1])
		action_c = String(mission_actions[2])
	if mission_type == "marriage hall guest assistance":
		action_a = "Guide arriving guests to the correct seating area and keep the accessible walkway clear."
		action_b = "Coordinate with the hall host and help a guest who needs directions or assistance."
		action_c = "Block the entrance or move a guest's belongings without asking."
	elif mission_type == "celebration hall safety inspection":
		action_a = "Check exit signs, clear walkways and confirm the event staff know the assembly point."
		action_b = "Help the event team check seating, lighting and accessible routes before guests arrive."
		action_c = "Ignore a blocked exit because the hall looks ready."
	elif mission_type == "dog companion scent trail search":
		action_a = "Let the trained companion follow the marked scent trail while you stay on the safe route."
		action_b = "Record the trail clues and reward the companion after the search."
		action_c = "Send the companion into a closed or unsafe area."
	elif mission_type == "cat companion observation patrol":
		action_a = "Use the cat companion's quiet observation to notice clues from the public path."
		action_b = "Record the clue and keep the companion away from wildlife and traffic."
		action_c = "Chase wildlife or enter a restricted area with the companion."
	var is_settlement_support := _is_city_mission_type(mission_type)
	var task := ("Complete a settlement-support operation in %s: %s." if is_settlement_support else "Complete a wildlands field operation in %s: %s.") % [place, mission_type]
	var scenes: Array = [
		{"id":"s1","set":String(region.get("setting","jungle")),"objective":"Reach the new field marker and check the area.","text":"A fresh signal reaches the team from %s. The area is %s, and %s is the nearest landmark. your protector checks the route, Kavyanshu coordinates the radio and Daisy listens for movement. Field specialists on this operation: %s. %s, what should the team do first?" % [place, weather, landmark, specialist_line, player_name],"female_line":"your protector says: I will check the map and stay beside you. Daisy is listening ahead.","c":[[action_a,"s2",3],[action_b,"s2",3],["Rush ahead without checking the route","s2",0]],"tip":"Pause, listen, check the route and keep the team together."},
		{"id":"s2","set":String(region.get("setting","jungle")),"objective":"Investigate the first clue without disturbing wildlife.","text":"Daisy gives a short alert. Fresh signs of a %s have been found near %s. your protector and Kavyanshu point out a safe observation position. The team can investigate without chasing or touching the animal." % [animal, water],"female_line":"your protector says: We can learn a lot by observing quietly from a safe distance.","c":[["Record the tracks and observe from the marked path","s3",3],["Ask the wildlife team to verify the signs","s3",3],["Chase the animal for a closer look","s3",0]],"tip":"Observe wildlife calmly. Never feed, chase, touch or corner a wild animal."},
		{"id":"s3","set":String(region.get("setting","jungle")),"objective":"Complete the main field task at the landmark.","text":"The team reaches %s. The main operation is %s. your protector checks the supplies, Kavyanshu tests the radio and Daisy stays alert near the path. %s supports the operation. The area around %s must remain safe for visitors and wildlife." % [landmark, mission_type, specialist_line, water],"female_line":"your protector says: I have checked the first-aid kit and radio. We are ready to help safely.","c":[[action_a,"s4",3],[action_c,"s4",3],["Ignore the safety markers and enter the restricted area","s4",0]],"tip":"Use the marked access route and coordinate before taking action."},
		{"id":"s4","set":String(region.get("setting","jungle")),"objective":"Help the team and secure the return route.","text":"A second report arrives from %s. The weather is still %s. The team needs to finish the task and make sure everyone can return to the ranger station." % [water, weather],"female_line":"your protector says: I will count the team while you check the return path. Kavyanshu will keep the radio open, and Daisy will alert us if anything changes.","c":[[action_b,"s5",3],["Ask the trained ranger team to take the specialist task","s5",3],["Leave the team behind and take an unknown shortcut","s5",0]],"tip":"Keep the group together and use known paths, especially near water or steep ground."},
		{"id":"s5","set":String(region.get("setting","jungle")),"objective":"Record the result and share the safety lesson.","text":"The field operation is nearly complete. The %s is secure, the wildlife team has received the report, and your protector and Kavyanshu confirm that everyone is accounted for. Daisy gives a calm bark as the next beacon appears beyond %s." % [mission_type, place],"c":[["Save the field notes and prepare for the next beacon","END",3],["Thank the team and restock the ranger supplies","END",3]],"tip":"Every careful report helps the next ranger team protect people and wildlife."}
	]
	# Rescue operations and supervised water crossings are real branches in
	# the generated mission, not just words in a random objective.
	var water_mission_types := [
		"river crossing challenge",
		"flood evacuation",
		"riverbank safe-crossing operation",
		"riverfront flood evacuation",
		"monsoon floodplain mapping"
	]
	var rescue_mission := (
		mission_type.contains("rescue") or mission_type.contains("evacuation")
		or mission_type.contains("lost hiker") or mission_type.contains("missing child")
		or mission_type.contains("search") or mission_type.contains("stranded") or mission_type.contains("reunion")
	)
	var water_mission := mission_type in water_mission_types
	var rescue_scene_id := "s_rescue_plan" if rescue_mission else "s3"
	if water_mission:
		var preparation_choices: Array = scenes[1].get("c", [])
		for choice_index in range(preparation_choices.size()):
			preparation_choices[choice_index][1] = "s_water_crossing"
		scenes[1]["c"] = preparation_choices
		scenes.insert(2, {
			"id":"s_water_crossing",
			"set":"river",
			"objective":"Cross the checked water lane or take the dry route around it.",
			"text":"The mission route reaches a supervised swimming lane. The ranger guide has checked the depth, current, launch platform and far-bank exit. A life jacket is ready. You may take the short guided swim or remain on firm ground and use the marked footbridge. Swimming is optional; both routes reach the same mission area.",
			"female_line":"The guide says: I will stay beside the marked lane. Keep your life jacket fastened and follow my signal.",
			"c":[
				["Wear the life jacket and swim across the marked lane with the guide",rescue_scene_id,3],
				["Stay dry and follow the marked footbridge to the far bank",rescue_scene_id,3],
				["Enter the unmarked water without checking the route",rescue_scene_id,0]
			],
			"tip":"Only use the marked, supervised water lane in the game. In real life, never enter floodwater or an unchecked current."
		})
	if rescue_mission:
		if not water_mission:
			var approach_choices: Array = scenes[1].get("c", [])
			for choice_index in range(approach_choices.size()):
				approach_choices[choice_index][1] = "s_rescue_plan"
			scenes[1]["c"] = approach_choices
		scenes.insert(3 if water_mission else 2, {
			"id":"s_rescue_plan",
			"set":String(region.get("setting","jungle")),
			"objective":"Reach the rescue point and bring the person or animal to trained help.",
			"available_actions":["rescue","interact"],
			"text":"The distress signal leads to a marked rescue point. A person or animal needs help, but the approach must remain safe. The ranger team has a radio, first-aid kit and approved reach-or-throw rescue equipment. Keep the casualty calm and let trained responders handle dangerous access.",
			"female_line":"The guide says: Stay on firm ground, keep the radio open and follow the rescue team's instructions.",
			"c":[
				["Call the trained rescue team and use the marked safe approach", "s3", 3],
				["Use the approved rescue equipment from a secure position", "s3", 3],
				["Enter a dangerous area alone without checking it", "s3", 0]
			],
			"tip":"In a real emergency, call local emergency services and trained responders. Do not enter floodwater, unstable slopes or dangerous wildlife areas."
		})
	# Delivery and convoy assignments require the player to use an actual vehicle.
	# Airlift-style assignments use the existing rescue-aircraft route instead.
	if not scenes.is_empty():
		if mission_type.contains("airlift") or mission_type.contains("airstrip") or mission_type.contains("helicopter"):
			scenes[0]["travel_mode"] = "aircraft"
			scenes[0]["objective"] = "Use the authorised rescue aircraft route and reach the marked landing point."
			scenes[0]["text"] = String(scenes[0].get("text", "")) + " AIRLIFT TASK: Wait for the rescue aircraft, board it through the vehicle action and complete the marked landing route."
		elif mission_type.contains("delivery") or mission_type.contains("convoy") or mission_type.contains("bus") or mission_type.contains("ambulance") or mission_type.contains("caravan") or mission_type.contains("ferry") or mission_type.contains("boat") or mission_type.contains("supply run"):
			scenes[0]["travel_mode"] = "vehicle"
			scenes[0]["objective"] = "Board the appropriate vehicle and drive or travel along the marked route to the operation area."
			scenes[0]["text"] = String(scenes[0].get("text", "")) + " VEHICLE TASK: Board the nearby suitable vehicle and travel to the gold marker. The mission cannot advance on foot."
	# Every third remaining peaceful operation contains a measured sprint segment.
	if posmod(sequence, 3) == 0 and not scenes.is_empty() and not scenes[0].has("travel_mode"):
		scenes[0]["required_action"] = "sprint"
		scenes[0]["objective"] = "Sprint along the marked safe route to reach the field operation area."
		scenes[0]["text"] = String(scenes[0].get("text", "")) + " FIELD RUN: Keep moving with the joystick pushed toward its outer edge until the sprint segment is complete. Reaching the marker alone does not complete this task."
	# The two rare movement missions require the matching power to be used successfully.
	for scene_index in range(scenes.size()):
		var movement_scene: Dictionary = scenes[scene_index]
		if String(movement_scene.get("id", "")) != "s3":
			continue
		if mission_type.contains("teleport"):
			movement_scene["required_action"] = "teleport"
			movement_scene["objective"] = "Use Guardian Teleport to cross the marked broken route and reach the rescue side."
			movement_scene["text"] = String(movement_scene.get("text", "")) + " MOVEMENT CHECK: Activate Guardian Teleport only at this marked crossing. The operation cannot advance until the teleport succeeds."
		elif mission_type.contains("flight"):
			movement_scene["required_action"] = "flight"
			movement_scene["objective"] = "Use Skybreak Flight to reach the marked high canopy rescue platform and land safely."
			movement_scene["text"] = String(movement_scene.get("text", "")) + " MOVEMENT CHECK: Activate Skybreak Flight for this marked rescue route. The operation cannot advance until the flight and landing succeed."
		scenes[scene_index] = movement_scene
	var generated_mission := {
		"id":"roaming_%d_%d" % [int(region.get("seed",0)), sequence],
		"title":"NIGHTRIFT Operation %d: %s" % [sequence, place],
		"summary":task + " This is a standalone operation in the living NIGHTRIFT world. The briefing, squad roles, local conditions and extraction objective are generated for this assignment. Completing it unlocks another operation; there is no fixed campaign or final chapter. Region, wildlife and weather are generated from stable world coordinates.",
		"target_seconds":0.0,
		"setting":String(region.get("setting","jungle")),
		"start":"s1",
		"fact":"Protect people and wildlife through careful observation, safe routes and teamwork.",
		"scenes":scenes,
		"region":region.duplicate(true),
		"world_event":event,
		"field_specialists":specialists.duplicate(true),
		"sequence":sequence
	}
	return decorate_mission(generated_mission, region, sequence, rng)


static func decorate_mission(mission: Dictionary, region: Dictionary, sequence: int, rng: RandomNumberGenerator) -> Dictionary:
	var variant_index := posmod(int((sequence - 1) / MISSION_TYPES.size()), MISSION_VARIANTS.size())
	var variant: Dictionary = MISSION_VARIANTS[variant_index]
	var scenes: Array = mission.get("scenes", [])
	var mission_setting := String(mission.get("setting", region.get("setting", "jungle")))
	var is_city_mission := mission_setting in ["city", "urban", "forest_city", "city_edge"]
	# Make the actual mission stages describe the generated environment. The
	# operation graph and choices remain intact; only mismatched generic field
	# narration is replaced with a location-appropriate objective.
	for scene_index in range(scenes.size()):
		var contextual_scene: Dictionary = scenes[scene_index].duplicate(true)
		var contextual_id := String(contextual_scene.get("id", ""))
		var local_species: Array = region.get("species", ["forest animal"])
		var species_name := String(local_species[0]) if not local_species.is_empty() else "forest animal"
		# Preserve authored scene locations (for example the dedicated river-crossing stage).
		# Only the two generic context stages inherit the operation location.
		if contextual_id in ["s2", "s4"]:
			contextual_scene["set"] = mission_setting
		if contextual_id == "s2":
			if is_city_mission:
				contextual_scene["objective"] = "Inspect the assigned public site, confirm the request and keep the visitor route clear."
				contextual_scene["text"] = "The team reaches the public site near %s. Check the service entrance, speak with the responsible staff and identify the safest accessible route. Your protector keeps the visitor area clear, Kavyanshu checks the radio and Daisy watches the team." % String(region.get("landmark", "the community centre"))
			elif mission_setting in ["river", "deep_river", "lakeside", "waterfall", "crystal_lake"]:
				contextual_scene["objective"] = "Survey the water-side route from firm ground and identify the safe access and exit points."
				contextual_scene["text"] = "The team reaches %s beside %s. Check the bank, current warnings and the marked exit before approaching the water. Keep the rescue equipment ready and observe wildlife from a safe distance." % [String(region.get("landmark", "the river marker")), String(region.get("water_name", "the nearby waterway"))]
			elif mission_setting in ["mountain", "sunset_ridge", "canopy_highlands", "hidden_caves", "crystal_canyon"]:
				contextual_scene["objective"] = "Check the marked highland route, slope conditions and the safe return point."
				contextual_scene["text"] = "The team reaches %s. Check the trail markers, loose ground and weather before moving supplies or approaching the landmark. Keep the radio link open and use the approved route." % String(region.get("landmark", "the ridge shelter"))
			else:
				contextual_scene["objective"] = "Investigate the field clue from the marked trail without disturbing wildlife."
				contextual_scene["text"] = "Daisy gives a short alert near %s. Fresh signs of a %s have been found. Observe from the marked path, record the clue and leave the animal undisturbed." % [String(region.get("water_name", "the nearby pond")), species_name]
		elif contextual_id == "s4":
			if is_city_mission:
				contextual_scene["objective"] = "Confirm the public site is safe, account for the people and hand over the completed task."
				contextual_scene["text"] = "The site team confirms the work near %s. Check that visitors can use the clear route, confirm supplies and report the result to the responsible staff." % String(region.get("landmark", "the public site"))
			elif mission_setting in ["river", "deep_river", "lakeside", "waterfall", "crystal_lake"]:
				contextual_scene["objective"] = "Confirm the water-side task is complete and guide the team back by the marked dry route."
				contextual_scene["text"] = "The water-side task near %s is complete. Account for every team member, secure the equipment and return by the marked bank route. Do not enter unchecked water." % String(region.get("water_name", "the nearby waterway"))
			elif mission_setting in ["mountain", "sunset_ridge", "canopy_highlands", "hidden_caves", "crystal_canyon"]:
				contextual_scene["objective"] = "Secure the equipment and confirm everyone can return along the checked highland trail."
				contextual_scene["text"] = "The highland task is complete near %s. Check the weather, count the team and use the marked return trail rather than an unknown shortcut." % String(region.get("landmark", "the ridge shelter"))
		scenes[scene_index] = contextual_scene
	mission["scenes"] = scenes
	var pressure_pool: Array = CITY_PRESSURE_EVENTS if is_city_mission else FIELD_PRESSURE_EVENTS
	var pressure_event: Dictionary = pressure_pool[posmod(sequence - 1, pressure_pool.size())].duplicate(true)
	var pressure_next_scene := "s3"
	var pressure_insert_index := 2
	var challenge_added := false
	for scene_index in range(scenes.size()):
		var scene: Dictionary = scenes[scene_index].duplicate(true)
		if String(scene.get("id", "")) == "s2":
			pressure_insert_index = scene_index + 1
			var choices: Array = scene.get("c", [])
			if not choices.is_empty():
				pressure_next_scene = String(choices[0][1])
				for choice_index in range(choices.size()):
					if String(choices[choice_index][0]) != "Try an optional field challenge":
						choices[choice_index][1] = "s_pressure"
			if not challenge_added:
				choices.append(["Try an optional field challenge", "s2_bonus", 3])
				challenge_added = true
			scene["c"] = choices
		if String(scene.get("id", "")) == "s3":
			scene["text"] = String(scene.get("text", "")) + " Field condition: " + String(variant.get("condition", ""))
		if String(scene.get("id", "")) == "s5" or String(scene.get("id", "")) == "s7":
			scene["tip"] = String(scene.get("tip", "")) + " Field lesson: " + String(variant.get("lesson", ""))
		scenes[scene_index] = scene
	var pressure_scene := {
		"id": "s_pressure",
		"set": mission_setting,
		"objective": "Critical incident: " + String(pressure_event.get("challenge", "Resolve the emergency and protect the route.")),
		"available_actions": ["interact", "rescue"],
		"text": "EMERGENCY ALERT — " + String(pressure_event.get("name", "Critical Incident")) + ". " + String(pressure_event.get("condition", "")) + " " + String(pressure_event.get("challenge", "")) + " The situation is changing. Your decisions affect the route, the people who need help and the mission score.",
		"c": [
			[String(pressure_event.get("choice_fast", "Use the marked emergency route and reach the next checkpoint.")), pressure_next_scene, 3],
			[String(pressure_event.get("choice_team", "Coordinate with the response team and secure the route.")), pressure_next_scene, 3],
			[String(pressure_event.get("choice_rescue", "Help the person waiting at the staffed rescue point.")), pressure_next_scene, 3]
		],
		"tip": "Keep civilians and wildlife clear of danger zones. Follow marked routes and coordinate with trained responders."
	}
	scenes.insert(clampi(pressure_insert_index, 0, scenes.size()), pressure_scene)
	var event_data: Dictionary = mission.get("world_event", region.get("world_event", WORLD_EVENTS[0])).duplicate(true)
	var optional_scene := {
		"id": "s2_bonus",
		"set": String(region.get("setting", "jungle")),
		"objective": "Optional field challenge: " + String(variant.get("challenge", "")),
		"text": "You have chosen an optional field challenge. " + String(variant.get("condition", "")) + " " + String(variant.get("challenge", "")) + " You can complete this small learning activity or skip it. Your main mission progress is safe either way.",
		"c": [["Complete the field check and record your findings", "s_pressure", 3], ["Explore a separate world activity", "s_world_event", 3], ["Skip the optional challenge and continue", "s_pressure", 3]],
		"tip": String(variant.get("lesson", "Every careful observation can help the next ranger."))
	}
	scenes.append(optional_scene)
	var world_event_scene := {
		"id": "s_world_event",
		"set": String(region.get("setting", "jungle")),
		"objective": "Optional world activity: " + String(event_data.get("name", "Field Discovery")),
		"text": String(event_data.get("description", "A separate field activity is available nearby.")) + " " + String(event_data.get("activity", "Record the finding and return to the marked route.")) + " This activity is separate from the main mission and can be skipped without losing progress.",
		"c": [["Complete the world activity and update achievement progress", "s_pressure", 3], ["Leave the activity for another visit", "s_pressure", 3]],
		"tip": String(event_data.get("lesson", "Observe carefully, record what you know and leave the area safe for others."))
	}
	scenes.append(world_event_scene)
	mission["world_event"] = event_data.duplicate(true)
	mission["field_specialists"] = region.get("field_specialists", FIELD_SPECIALISTS.slice(0, 3)).duplicate(true)
	mission["scenes"] = scenes
	mission["title"] = String(mission.get("title", "Field Mission")) + " — " + String(pressure_event.get("name", "Critical Incident"))
	mission["summary"] = String(mission.get("summary", "")) + " Critical incident: " + String(pressure_event.get("condition", "")) + " " + String(variant.get("condition", "")) + " Optional challenge: " + String(variant.get("challenge", ""))
	mission["pressure_event"] = pressure_event.duplicate(true)
	mission["mission_style"] = "high_pressure_city" if is_city_mission else "high_pressure_wilderness"
	mission["field_challenge"] = String(variant.get("challenge", ""))
	mission["learning_card"] = String(variant.get("lesson", ""))
	mission["variant_id"] = String(variant.get("name", "field_variation")).to_snake_case()
	mission["catalog_index"] = posmod(sequence - 1, MISSION_TYPES.size() * MISSION_VARIANTS.size()) + 1
	mission["world_name"] = "The Wildlands"
	mission["mission_seed"] = abs(("%d:%d:%s" % [int(region.get("seed", 0)), sequence, String(variant.get("name", ""))]).hash())
	mission["estimated_minutes"] = 12
	mission["completion_prompt"] = "You have completed this expedition. You can stop here; the next expedition will be ready whenever you return."
	return mission


static func _create_bandit_mission(region: Dictionary, sequence: int, player_name: String, mission_type: String, rng: RandomNumberGenerator) -> Dictionary:
	var place := String(region.get("region_name", "the forest route"))
	var landmark := String(region.get("landmark", "the ranger shelter"))
	var water := String(region.get("water_name", "the nearby pond"))
	var weather := String(region.get("weather", "clear weather"))
	var stolen_goods := ["food baskets and clean water", "first-aid supplies", "rescue radios and batteries", "school supplies", "wildlife rescue equipment", "winter blankets"]
	var cargo := String(stolen_goods[rng.randi_range(0, stolen_goods.size() - 1)])
	var gang_names := ["Blackthorn Gang", "Red Ridge Raiders", "Shadow Creek Bandits", "Ironwood Robbers", "Dust Trail Crew"]
	var gang := String(gang_names[rng.randi_range(0, gang_names.size() - 1)])
	# Tactical operations use a fixed, readable objective with more than one
	# valid approach. Each operation keeps its own original NIGHTRIFT narrative.
	var is_hostage_operation := mission_type.contains("hostage")
	var is_convoy_operation := mission_type.contains("convoy") or mission_type.contains("interception")
	var is_rescue_operation := mission_type.contains("rescue") and not is_hostage_operation and not is_convoy_operation
	var is_checkpoint_operation := mission_type.contains("checkpoint")
	var is_outpost_operation := mission_type.contains("outpost") or mission_type.contains("infiltration") or mission_type.contains("radio")
	var is_blockade_operation := mission_type.contains("blockade") or mission_type.contains("bridge")
	var operation_target := "the stolen " + cargo
	var operation_goal := "Recover the stolen supplies and reopen the ranger route."
	var operation_success := "The stolen supplies are recovered and the ranger route is open again."
	var operation_threat := "The hostile group is guarding the stolen cargo"
	var operation_brief := "A nearby community has lost essential supplies."
	if is_hostage_operation:
		operation_target = "the detained rescue volunteers"
		operation_goal = "Reach the holding area, free the rescue volunteers and escort them to the safe hand-off point."
		operation_success = "The rescue volunteers are safe and have been handed over to the response team."
		operation_threat = "The hostile group is holding rescue volunteers"
		operation_brief = "A rescue team has gone silent after reporting that volunteers were detained."
	elif is_convoy_operation:
		operation_target = "the intercepted emergency convoy"
		operation_goal = "Stop the hostile convoy, secure its emergency cargo and reopen the supply route."
		operation_success = "The emergency convoy is secure and its route is open for the next delivery."
		operation_threat = "The hostile group is blocking the emergency convoy"
		operation_brief = "An emergency supply convoy has been intercepted on the forest route."
	elif is_rescue_operation:
		operation_target = "the stranded residents and rescue team"
		operation_goal = "Reach the blocked rescue access, protect the residents and escort the response team to safe extraction."
		operation_success = "The residents and rescue team have reached the safe hand-off point."
		operation_threat = "The hostile group is blocking the rescue access"
		operation_brief = "A rescue team is trapped behind a hostile roadblock and residents need a safe route out."
	elif is_checkpoint_operation:
		operation_target = "the hostile checkpoint and its blocked route"
		operation_goal = "Secure the checkpoint, confirm the route is safe and reopen passage for the ranger team."
		operation_success = "The checkpoint is secure and the ranger route is open again."
		operation_threat = "The hostile group is controlling the checkpoint"
		operation_brief = "A hostile checkpoint is preventing emergency teams from reaching the forest route."
	elif is_outpost_operation:
		operation_target = "the stolen ranger records and radio equipment"
		operation_goal = "Reach the outpost, stop the hostile patrol and recover the ranger records and radio equipment."
		operation_success = "The outpost is secure and the ranger communications equipment has been recovered."
		operation_threat = "The hostile patrol is guarding the ranger outpost"
		operation_brief = "The ranger outpost has stopped transmitting and its records may be at risk."
	elif is_blockade_operation:
		operation_target = "the blocked rescue route"
		operation_goal = "Clear the hostile blockade and escort the rescue team through the reopened route."
		operation_success = "The blockade is cleared and the rescue route is safe for the response team."
		operation_threat = "The hostile group is holding the bridge approach"
		operation_brief = "A blocked crossing is preventing the rescue team from reaching the affected area."
	var scenes: Array = [
		{"id":"s1","set":String(region.get("setting","jungle")),"objective":"Reach the operation area and complete the assigned protection objective.","text":"OPERATION BRIEFING — %s. Report from %s: %s near %s. %s. Primary objective: %s. your protector checks the civilian safety route, Kavyanshu coordinates the ranger radio, and Daisy searches for warning signs. %s, choose an approach and protect everyone outside the hostile group." % [operation_brief, place, operation_threat, landmark, weather.capitalize(), operation_goal, player_name],"female_line":"your protector says: We will protect the families first. I have marked a safe route away from the gang.","c":[["Move the families to the protected shelter and call the ranger team","s2",3],["Take the marked quiet route, observe the patrol and report its position before moving the supplies","s2",3],["Rush toward the gang before the area is checked","s2",0]],"tip":"Protect civilians and secure a safe route before confronting a threat."},
	# Every third tactical operation includes a real sprint segment. The player
	# must hold the joystick toward the edge and physically cover the route;
	# arriving at the marker or selecting a choice alone cannot satisfy it.
	if posmod(sequence, 3) == 0:
		scenes[0]["required_action"] = "sprint"
		scenes[0]["objective"] = "Sprint along the marked safe route to reach the operation area, then complete the assigned protection objective."
		scenes[0]["text"] += " FIELD RUN: Hold the movement joystick toward its outer edge and keep moving along the marked route. The sprint segment must be completed before the operation briefing can advance."
		{"id":"s2","set":String(region.get("setting","jungle")),"objective":"Prepare the team, check the equipment and choose an approach.","text":"STAGING AREA — Kavyanshu locates a ranger cache near %s. It contains first-aid supplies, protective gear and an authorised ranger equipment case. The hostile patrol is active near %s. You can approach using the marked quiet route or coordinate a direct ranger-unit response. Keep civilians away from the operation area." % [water, landmark],"female_line":"your protector says: I will stay with the families and keep the radio open. Choose your equipment carefully.","c":[["Collect the ranger equipment and check the safety status","s3",3],["Ask the trained ranger unit to bring the secured equipment","s3",3],["Leave the medical supplies behind","s3",0]],"tip":"Use only authorised ranger equipment. Keep medical supplies and an escape route ready."},
		{"id":"s3","set":String(region.get("setting","jungle")),"objective":"Use cover, secure every hostile attacker and open the operation area.","required_action":"combat","text":"CONTACT — Daisy alerts the team. %s members are guarding %s near %s. They are armed and blocking the objective. Reach the marked perimeter, use nearby cover and restrain every hostile attacker with the approved ranger tool. The objective remains locked until the entire field encounter is resolved. Civilians and wildlife are never targets." % [gang, operation_target, landmark],"female_line":"your protector says: I am covering the safe exit. Use the approved rescue restraint, then guide everyone away from danger.","c":[["Use the ranger rescue tool from behind cover and secure the cargo","s4",3],["Coordinate with the ranger unit to surround and arrest the gang","s4",3],["Move villagers through the active confrontation area","s4",0]],"tip":"Use cover, restrain only hostile attackers and never target civilians or animals."},
		{"id":"s4","set":String(region.get("setting","jungle")),"objective":"Complete the primary objective and confirm the area is secure.","text":"OBJECTIVE SECURED — The hostile group has been stopped. Any defeated attackers are shown without graphic injury. The team has reached %s near %s. your protector checks the rescued people, Kavyanshu confirms the ranger handover, and Daisy stays with the team. Do not leave evidence, equipment or rescued people behind." % [operation_target, water],"c":[["Complete the hand-over and confirm every person and item is accounted for","s5",3],["Ask the ranger unit to sweep the area before closing the operation","s5",3],["Leave the objective unsecured and abandon the team","s5",0]],"tip":"Recover stolen property, help the victims and let the proper authorities handle suspects."},
		{"id":"s5","set":String(region.get("setting","jungle")),"objective":"Reach the safe extraction point and hand over the operation.","text":"EXTRACTION READY — %s your protector confirms the team is accounted for. Kavyanshu sends the completion report, and Daisy stays beside the group. Command has another independent operation available when you are ready; this assignment is complete." % [operation_success],"female_line":"your protector says: This is what our strength is for: protecting people and making the world safer.","c":[["Record the mission and continue to the next adventure","END",3],["Restock the ranger supplies and help the village rebuild","END",3]],"tip":"Strength is for protecting life, helping others and stopping harm."}
	]
	return {
		"id":"bandit_operation_%d_%d" % [int(region.get("seed",0)), sequence],
		"title":"NIGHTRIFT Operation %d: %s" % [sequence, mission_type.capitalize()],
		"summary":"%s Primary objective: %s Your squad briefing outlines the threat, rescue priorities and extraction route. Choose a coordinated or direct defensive approach, complete the operation and account for everyone at extraction. Combat is non-graphic; civilians and wildlife are never targets. The next operation is a separate assignment, not another campaign chapter." % [operation_brief, operation_goal],
		"target_seconds":0.0,
		"setting":String(region.get("setting","jungle")),
		"start":"s1",
		"fact":"The Guardian team uses courage and restraint to protect people, nature and community resources.",
		"scenes":scenes,
		"region":region.duplicate(true),
		"sequence":sequence
	}
