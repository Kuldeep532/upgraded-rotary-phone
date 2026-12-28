## Endless Open World

- Endless exploration uses deterministic coordinate-based regions. The game generates only the nearby region chunks and removes distant chunks to keep mobile memory use bounded.
- Region combinations include forests, bamboo valleys, wetlands, mountain ridges, meadows, lakes, ponds, springs, landmarks, weather and wildlife. The coordinate and seed system supports a very large number of repeatable combinations without storing millions of maps.
- The procedural mission library now has 98 operation categories and 12 reusable mission variants, giving 1,176 category-and-variant combinations before region, weather, wildlife and objective variation. New categories include emergency shelter supply convoys, floodgate safety inspections, community first-aid station setup, wildlife corridor protection, ranger beacon recovery, rescue-drone guidance, safe evacuation route marking and anti-poaching evidence documentation. These reuse existing world-generation systems and do not require new asset packs.
- Roaming adventures combine a growing mission library: rescue, ranger support, wildlife observation, trail safety, supply recovery, bandit and poacher interception, village defence, puzzles, hidden waterfalls, camping, lost-pet rescue, stargazing and more. A mission beacon appears ahead after each objective; the player may explore freely and return to it when ready.
- Endless survival has no fixed 30-minute time limit. New survival missions remain available through the existing Next Survival Mission flow.
- Accessibility announcements describe each newly discovered region, its habitat, waterbody, landmark and weather. Mission Guide provides the beacon direction and approximate distance. Screen-reader focus is not moved automatically.
- The three central human characters are Kuldeep (player hero), Niharika (trusted friend and field partner) and Kavyanshu (radio and rescue-team coordinator). Daisy is Kavyanshu's German Shepherd and remains with the team. Their field outfits, equipment and companion roles have been enhanced.

## Professional adventure systems

Jungle Survivor borrows broad, player-friendly ideas from major action games without copying their maps, characters, names, weapons or story. The design direction is objective-led solo and family co-op play: adaptable equipment choices, meaningful cooldowns, clear mission roles, earned progression, readable action controls and accessible settings. Combat rewards protecting people, completing objectives and recovering supplies—not violence for its own sake.

- **Guardian Teleport:** available only when the current mission explicitly calls for a marked rescue crossing or blocked route. It cannot skip ordinary challenges or team objectives.
- **Guardian Flight:** remains a controlled traversal ability. Height, stamina, landing space and mission hazards still matter; flight is not an instant win.
- **Guardian Firecraft:** Kuldeep and Niharika can kindle a short-lived signal fire on dry, sheltered ground. It supports camp and rescue signalling and cannot damage people or wildlife.
- **Difficulty:** powers have cooldowns and mission restrictions. Dangerous wildlife can outmatch the player, so observation, preparation, cover, route choice and restraint remain essential.
- **Character roles:** Niharika remains Kuldeep's exclusive protector. Kavya remains a non-Spider support adventurer; Kavyanshu keeps his own specialist hero role; Sahadiya remains a no-superpower survival specialist.
- **Player-facing language:** menus and gameplay feedback should explain what happened and what the player can do next. Internal implementation notes, debug labels and developer instructions do not belong in the player experience.

See [PROFESSIONAL_GAMEPLAY_STANDARD.md](PROFESSIONAL_GAMEPLAY_STANDARD.md) for the full feature and quality standard.

# Jungle Survival

A story-led 3D forest superhero adventure with a full-screen third-person jungle world, original guardian powers, accessible story choices, built-in spoken guidance, local progress and audio.

## Original Canopy Guardian campaign

- The new campaign, **Jungle Survival: The Verdant Signal**, follows Kuldeep and Niharika as a strange living energy awakens beneath the Sal forest. The original Iron Veil group is draining the forest's energy through a machine hidden in an ancient research tower. The story uses an original forest-powered hero concept; it does not copy any existing superhero character or plot.
- The campaign has eight connected missions and a complete ending: discover the Verdant Core, stabilise the root bridge, disable a mapping drone, stop a destructive forest machine, map an underground tunnel, cross a canopy ravine, shut down the pulse engine and restore the forest network.
- The Guardian ability cycle contains 26 movement, awareness, defence and rescue abilities. The profile-assigned exclusive catalogue also includes mission-gated Guardian Teleport and Guardian Firecraft, bringing that catalogue to ten. The original nature-based abilities remain, and the Spider-inspired set includes Web Swing, Web Shot, Spider Sense, Web Shield, Reflex Burst, Super Jump, Wall Climb, Rescue Line, Web Trap, Hero Landing, Guardian Flight, Web Zipline, Spider Guard Dome, Spider Reflex and Web Rescue Net. Powers use the existing procedural effects and movement systems to avoid adding large art or audio assets. The powers are reserved for the authorised Kuldeep and Kavyanshu profiles; Niharika's private companion abilities remain exclusive to Kuldeep.
- Niharika is Kuldeep's private protector and assistant in solo and online team missions. She stays assigned to Kuldeep and is never reassigned to another team member. Her model carries a PROTECTOR insignia and her signature Guardian Aegis creates a powerful protective field for the team. This is her own defining ability; she is not a Spider-Man character.
- Kuldeep's authenticated private profile carries the **Niharika's Guardian** insignia. Niharika's permanent companion support and private Guardian Aegis link remain reserved for this profile.
- Only Kuldeep and Kavyanshu receive the Spider-inspired hero set. Both can use web movement, web shots, Spider Sense, shields, wall climbing and Super Jump; both also gain Guardian Flight. Kuldeep's signature Verdant Nexus restores health and creates a long team-protection shield. Kavyanshu retains his Rescue Teleport for urgent team rescue. Kuldeep also has Guardian Teleport, but it works only at marked rescue crossings or blocked routes and cannot skip ordinary challenges or team objectives. Both powers remain deliberately restricted. Kuldeep also retains the unique private Guardian identity and Niharika's Guardian Aegis connection. Kavya receives no Spider-Man powers, webs, flight or teleportation. Her modest Field Recovery, Team Cover, Rescue Focus and Quick Escape abilities help her survive in a team without overpowering the heroes. Kavya's personal relationships remain separate from gameplay powers. Sahadiya has a dedicated no-superpower Solo Survivor style and completes missions using equipment, weapons, vehicles, aircraft support, cover, strategy and rescue skills.

## Family-friendly protection adventures

- Action missions focus on stopping armed bandits, poachers, smugglers and raiders who threaten villages, rescue teams and essential supplies. Players can fight, use cover, or coordinate an arrest with the ranger unit.
- Combat is stylised and non-graphic. Defeated enemies disappear without blood or injury detail. The player never targets civilians or peaceful wildlife. Dangerous wildlife may be targeted only as a last-resort response while it is actively stalking, charging or attacking; encounters remain non-graphic.
- Context controls appear only when useful: Pick Up near a gatherable item, Equip near a ranger weapon case, Attack near an enemy, Fire when a weapon and target are both available, and Weapons during an active encounter.
- Hidden ranger caches and ammunition boxes can appear in the forest. Sidearm, carbine and shotgun firing use short recorded CC0 sound effects; the sounds play only when the player fires.
- Forest food is limited to clearly marked in-game edible plants and fruit. Clean water is collected in sealed flasks. Eating and drinking restore survival health. No animal is hunted for food.
- Freshwater ponds contain peaceful fish. Shallow, medium and deep water regions generate different fish sizes and species. Fish are decorative wildlife and cannot be attacked.
- Ordinary gameplay does not narrate every scene or choice. Full scene dialogue is reserved for the built-in Game Screen Reader or Android TalkBack. Routine choice chimes have been removed; important danger and action sounds remain.

## First launch

The game opens directly in **Guest Mode**, so players can start the adventure without signing in. Niharika's private companion support requires Kuldeep's authenticated account. Spider-inspired abilities are reserved for Kuldeep and Kavyanshu. Kuldeep's eight additional guardian powers are managed from his administrator profile; he may assign selected powers to invited accounts only after the server verifies a completed team mission. Kavyanshu also has Rescue Teleport; Kavya has only modest team-support abilities; Sahadiya can play as a no-power solo survivor. On first launch, an accessible welcome step explains the built-in spoken Game Screen Reader; **Keep Screen Reader ON** is the first focused choice, and normal touch mode remains available. Login is available only from the **Profile** page. A saved online session is checked quietly in the background; an expired or unavailable session does not block local play. Public registration is closed. Only the game administrator can create player accounts, and account details are shared privately with each invited player.

Online accounts use a username and password. A private recovery email can be added from the Profile page; age and date of birth are not requested. The reserved family profiles are Kuldeep, Kavya, Sriyanshu and Kavyanshu. Kavya's profile starts with Aira the cat, and Kavyanshu's profile starts with a German Shepherd. Kuldeep's story companion is Niharika and no animal is assigned to that profile.

Guest progress and settings stay on the phone. Signing in is needed only for online player features. Guest players can play the basic story campaign but cannot start Endless Adventure, advanced mission queues or online teams. Guest players are not listed in online player search or team rosters. A team can include up to four signed-in players. Any accepted team member can search for and invite another signed-in player; the team leader starts the mission after all members are ready. Campaign progress is not uploaded as a cloud save. No age or date-of-birth information is collected.

The Profile page includes Screen Reader Mode, optional one-time location lookup, account status, and a Login action for guests. Niharika's exclusive companion support and private Guardian Aegis link are unlocked only when the Kuldeep account is authenticated. Spider-inspired powers are reserved for signed-in Kuldeep and Kavyanshu profiles. Kuldeep also controls the eight-power exclusive catalogue and may assign an individual power to another invited account only after the verified team-mission check. Kuldeep's profile receives the full catalogue; Kavyanshu has Rescue Teleport; Kavya has limited team-support abilities; Sahadiya is a no-power solo survivor. Complete Profile is shown only to signed-in players. Profile email and full name are stored separately from the public player card and are not exposed to other players.

Location access is optional. When a player presses **Get my current location** in Profile, Android asks for location permission and the game requests one device location reading. Where Android's address lookup is available, the game also displays the nearby locality, city, district or state, and country. The coordinates and reported accuracy are shown on the phone only; they are not saved to the player profile or sent to online teams. Players can deny permission and continue playing normally.

Animal companions are optional. In Settings, players can choose no animal, Aira the cat, a German Shepherd, Labrador Retriever, Golden Retriever, Red Fox Scout, Owl Scout or Pony. The selected companion appears in the live world and story scenes. The choice can be changed later from Settings. Kuldeep's Niharika protector remains a separate, permanent personal companion and is not replaced by an animal choice.

## Healthy play-time limit

The safety break is enabled by default and has no in-game off switch. After 45 minutes of active gameplay, the game gives a spoken and on-screen reminder. At 60 minutes, gameplay pauses and a two-hour break screen appears. A player may complete at most three 60-minute play sessions in a rolling 24-hour period. After the third session, the game remains unavailable until the 24-hour window ends. Menus and time away from active gameplay do not count toward a session. The saved journey remains available after a break. The game saves the current story, scene, choices already made, score, learning tips and elapsed story time, then offers a clear Resume saved journey action. The story resumes at the last saved scene instead of restarting from the beginning.

The break deadline, session count and journey checkpoint are stored in the game's local save file. Resetting story progress does not reset the break. However, Android's Clear Data or uninstalling the app can erase local storage, so this offline build cannot guarantee that the block survives those actions. A tamper-resistant block that survives Clear Data would need a trusted external account or service, which this project does not currently use.
## Campaign and gameplay

The nine campaign stories remain available and are never replaced by endless mode. The main menu keeps the original story campaign available in Guest Mode. Endless Adventure and advanced mission runs require an invited player account; Guest Mode does not expose advanced mission queues or advanced hero powers; those require an invited player account. Endless Survival has no fixed time limit. Five completed missions unlock the next Survival Level; levels have no fixed upper limit. Every completed mission adds score based on performance and completed scenes, while successful non-contact wildlife-deterrent actions add bonus points.

Each level begins with an immediate story hook and a decision. Choosing an option moves the story forward without a forced waiting timer. The campaign uses four decision outcomes: 3 is the safest response; 2 is a balanced response that continues with a lesson; 1 ends the current run and returns the campaign to Level 1; 0 is a critical failure and ends the run immediately. The first-level fallen trail marker is a special dead end that blocks progress to Level 2 until Level 1 is restarted. Failure screens explain the consequence and show a practical real-life lesson.

The river campaign includes a supervised rescue scenario. Safe choices call trained responders and use a rescue line from firm ground. Ignoring the person or entering moving water without training ends the run and explains why a rescuer must not become another casualty.

Chapter Seven continues the Northwatch mystery from Chapter Six and explains why the bell was silenced. Chapter Eight, The Voice Beyond the Bell, follows the N-seven radio clue and reveals the source of the mysterious transmission. After all nine campaign stories, the campaign remains replayable while Endless Survival can continue indefinitely. Each endless mission is generated from a broad operation library covering wildlife rescue, lost-hiker searches, forest safety, bridge checks, water surveys, supply delivery, radio repair, habitat protection, shelter support, mountain patrols, cleanup, equipment searches and more. Missions use the current explored region, its waterbody, landmark, weather and wildlife. Coordinate-based world chunks support effectively unbounded travel; only nearby chunks are kept active, while distant chunks are released to protect mobile memory. The generated stories include protection of human settlements, evacuation, supply collection, shelter defense and new emergency beacons. Niharika stays beside Kuldeep as his private companion in solo and online team missions; other signed-in team members do not receive her. Kavyanshu remains with the team as a human field member, and Daisy stays beside Kavyanshu as his German Shepherd. Optional additional animal companions remain separate from Kuldeep's profile. The original story dialogue and TTS assets remain preserved.


## Living world: day, night, weather, cold and wildlife

The forest environment is selected automatically from each story scene’s `set` label. Forest scenes can include woodland ponds, small streams, wetland edges, reeds, lily pads, mushrooms, ferns, fallen logs, rocks and seasonal ground cover. These details are decorative and do not change the safe walking surface. Bird and insect models include animated wings and gentle flight movement; animal coats include species-specific markings.\n\nEach campaign level represents a three-hour story span and automatically moves through three simulated day-and-night cycles. The player does not choose the clock or weather. Conditions can change while a scene is active: clear skies, mist, drizzle, rain, heavy rain and cold winds can appear at changing intervals. Night becomes colder, and river and lake surfaces respond with stronger or calmer movement as weather changes. The story's location and local conditions influence the atmosphere.

Every level has a marked stone-ring campfire site. During a cold, dry and calm night, the campfire lights automatically at that designated site. It is not lit during rain, strong wind or unsafe storm conditions. This is a visual story feature; players should never light fires outside permitted, supervised fire areas in real life.

The procedural wildlife library includes 91 species and selects a varied group of 12–19 animals and birds for each story scene, matched to the local woodland, grassland, wetland, meadow or dry-forest habitat. The library includes familiar and less commonly seen Indian wildlife: chital, sambar and barking deer; blackbuck and nilgai; elephants, gaur, wild boar and marsh crocodiles; langurs, macaques, squirrels, hares, porcupines, civets and mongooses; foxes, jackals, striped hyenas, sloth bears, leopards, Bengal tigers and Asiatic lions; peafowl, junglefowl, parakeets, rollers, hornbills, flycatchers, owls, kites, eagles, herons, storks, kingfishers and many small woodland birds; turtles, frogs, lizards, butterflies, moths, dragonflies and fireflies. Mountain habitats also feature Himalayan tahr, Himalayan musk deer, snow leopard, Himalayan black bear, Himalayan monal, red panda and golden eagle. Animals are procedurally assembled from shapes with varied proportions, colours, wings, beaks, tails, horns and other visible features; their placement and gentle idle movement are generated for each scene. The original nature-observation scenes remain calm. In Jungle Survival, the first two active wildlife encounters are the Marsh Crocodile and Indian Wild Boar. They can approach the trail and reduce the player's health if the player ignores warnings. A sound-and-light deterrent can guide them away from the immediate trail. If a dangerous animal continues an active attack, the player may use a defensive weapon as a last resort; the animal disappears without graphic injury detail. Peaceful wildlife remains protected. Encounter pressure can rise as Survival Levels increase. The original wildlife-care story chapters remain focused on observation and rescue.

Wildlife sound calls and the new sonic-deterrent effects are generated by the game's procedural audio system. Daisy also has a synthesized warning bark when a dangerous animal approaches. These effects are created in code and are not real-world recordings. Wildlife calls remain intermittent rather than continuous. Parakeets have bright repeated squawks; Asiatic lions have a distant low roar; tigers have a soft growl and chuff; bears have short huffs or grunts. Other birds, frogs, owls, deer, elephants and monkeys have their own lighter call patterns. Calls become quieter with distance, and only one nearby animal calls at a time. These are synthesized game effects, not field recordings. Calm animal ambience is separate from the spoken and sound alerts used when a dangerous animal approaches.

Blind gameplay guidance announces nearby wildlife, night, cold, rain and the marked campfire along with movement guidance. Android TalkBack can be used independently of the built-in reader; gameplay and region announcements use the phone's speech engine when TalkBack is active. Announcements never move screen-reader focus automatically. In normal play, movement keeps its regular action-game pace.

## Audio

The game mixes up to three natural recordings at once. Forest, river, deep river, waterfall, storm, ranger hut and dawn scenes each select their own looping sound layers. Layers continue until the story moves to another scene and fade toward the new scene profile. Story text can add gentle water or crowd atmosphere. Procedural birds, distant water, wind-like textures and clapping remain alongside natural recordings. The third-person camera follows the ranger through the 3D environment, while scene and story context continue to guide the sound mix.

## Game screen reader

The optional built-in game screen reader is off by default and can be enabled in Settings. Android TalkBack remains available and is never switched off or changed by the game. When TalkBack is detected, movement speed is automatically reduced to make navigation easier. The game uses the phone's installed text-to-speech engine and available English voice; it does not bundle or download a separate speech model. To enable game speech, open **Settings** and turn on **Game screen reader**. Enable **Read each scene aloud** to hear scene text and choices automatically. Story text, choices, menus and controls are read by the game screen reader. Character dialogue uses only the pre-generated Kitten TTS Nano audio clips; there are no separate Listen or Play controls.

On menus, swipe one finger left or right, or up and down, to move focus through available controls. Tap a control once to focus it, then double tap the same control within the 300 ms Android-style double-tap interval to activate it. During gameplay, the full-screen third-person 3D world remains clear. In Screen Reader Mode, one-finger swipes move the ranger immediately: left and right move sideways, up moves forward, and down moves back. No movement button or double tap is needed. Walk toward the glowing gold mission marker. Mission choices open automatically when you reach it; no Start or Interact button is needed. The mission pauses while the choices are open. Swipe to hear and focus the choices, then double tap the same focused option to confirm the selected mission decision. After the choice, free exploration resumes. Nearby rivers and route hazards are announced with practical direction guidance; do not move forward into a river, and use the spoken safe-route guidance. In normal mode, a compact joystick sits at the lower left, with contextual actions such as Jump, Rescue and the wildlife Deterrent control on the lower right; The Deterrent appears only during survival encounters. In the c20 river emergency, a contextual Rescue/Pull button appears with the other action controls; it throws a line from the bank and pulls the volunteer to safety without sending the player into moving water. River scenes use gravel banks, rocks, reeds and visible safe-route markers. The gameplay view shows only the 3D world and essential game controls. The objective panel, reader switch, extra menu button and non-gameplay text are hidden during active play. A four-finger swipe left turns off the built-in reader; a four-finger swipe down opens the exit confirmation.

When game speech is enabled for the first time, a phone-screen-reader notice and a separate controls tutorial appear. The player can read it or close it; it will not appear again automatically after it has been closed. Both tutorials can be reopened from Settings when accessibility is enabled. A gameplay gesture lesson appears once before the first level when spoken accessibility is enabled. It can be reopened from Settings at any time, without starting a new adventure. Completing a story ends normally without an extra tutorial. These tutorials appear only when game accessibility speech is enabled; normal mode stays unchanged.

## Live story narration

The intended story narration engine is the bundled Kitten TTS 2 Nano English model, using its ten included voices. The game-side narration bridge selects a voice by narrator or character role and does not use Android/system TTS as a story-narration fallback. Android/system TTS is reserved for screen-reader guidance, menus, controls and tutorials. The manual audio-generation workflow reuses the existing Nano model files and must not download another model. Audio generation and Android playback still require a successful workflow run and device verification.

## Accessibility

Large text, high contrast, spoken scene reading, game screen reader navigation and reduced motion are available through the accessibility settings. The built-in Game Screen Reader offers game-specific spoken guidance; TalkBack remains available as the phone-level screen reader. Story text and choices remain visible on screen.

Progress and preferences are saved locally on the device.


## Gameplay continuity update

The healthy-play reminder now appears at 45 minutes and the mandatory two-hour break begins at 60 minutes. All nine authored story chapters and the existing pre-generated character-dialogue audio are preserved. Endless Survival now tracks a saved score, Survival Level and completed mission count. Niharika remains beside the automatically selected field ranger and is not a selectable avatar. The non-contact wildlife deterrent, crocodile and wild-boar encounters, health system and Daisy's warning are limited to generated survival missions. The endless generator creates a fresh mission after each completed run; the original campaign checkpoint continues to save its current story scene. New regions announce their habitat, waterbody, landmark and weather, while Mission Guide reads the next beacon's direction and approximate distance without moving screen-reader focus.

### Achievements
- Four persistent achievements recognise the first completed journey, a three-star result, three completed campaign stories and completion of all campaign stories.
- Newly earned achievements appear on the completion screen. Progress remains on the device; no account or network connection is required.

## Android debug build

A manual-only GitHub Actions workflow builds the Kitten TTS Android add-on and exports a debug APK with Godot 4.3. It does not run on pushes or commits.

1. Open the repository's Actions page.
2. Select **Build Debug Android APK (manual only)**.
3. Choose **Run workflow** on the `main` branch.
4. Wait for the build to finish, then download the **JungleGuardian-debug-APK** artifact from that run.

The APK artifact is kept for seven days. The workflow builds the debug APK only; it does not publish a release or upload anything to an app store.


## Third-party art credits

The forest uses the **Gravel Rally tree pack (27 trees, 3 seasons)** by **deni_spa (Deni S.)**, shared under the **Creative Commons Attribution 4.0 International (CC BY 4.0)** licence:
- Model: https://sketchfab.com/3d-models/gravel-rally-tree-pack-27-trees-3-seasons-65da19fc1a4449a988f8dbaf2513ae59
- Creator: https://sketchfab.com/deni_spa
- Licence: https://creativecommons.org/licenses/by/4.0/

Bark texture scans in the pack are credited to **Poly Haven (CC0)**: https://polyhaven.com/

The game extracts the bundled tree pack to its private app storage on first use, loads the spring, summer and autumn variants, and reuses those models across forest environments. The same attribution is available in **Settings → Game Credits**.


## Expanded solo and wildlife survival update

- Endless missions now have separate solo and online-team generation paths while reusing the same procedural mission patterns. Solo adventures keep Niharika as the player's field companion; online team missions retain the shared-team wording and flow.
- Wildlife encounters use distance-based behaviour rather than a fixed countdown: nearby animals can notice, stalk, charge or attack, and the player can create distance, use cover or take a defensive action. Niharika stays with Kuldeep in solo and online team missions and helps reduce the impact of close attacks.
- Five additional dinosaur species join the existing forest creatures: River Spinosaurus, Forest Stegosaurus, Armoured Ankylosaur, Crested Dilophosaur and Long-clawed Therizinosaur. Their eyes, facial details and distinctive body features are procedurally modelled, and encounters vary by Survival Level.
- The companion picker now includes Wolf Scout, Red Panda Scout, Deer Companion and Falcon Scout. Each has a lightweight procedural 3D model. Wildlife calls include additional dinosaur, crocodile and boar sound patterns generated by the game's audio system.
- Team voice chat remains a separate online feature requiring Android microphone permission and a secure authenticated real-time audio/signalling service. The current team service handles team and mission coordination only, so a microphone control must not be presented as transmitting until that service is available.


## Threat Response, Fantasy Wildlife and Karma

- Dangerous wildlife and hostile people now use a distance-based threat progression: alert, stalking, charging and close attack. There is no fixed 18-second countdown; the behaviour changes with proximity and the player can respond by moving away, using cover or defending.
- The player can use an equipped weapon during an active dangerous-wildlife encounter as a last-resort defensive action. The encounter is kept non-graphic, and self-defence does not reduce karma.
- New rare fantasy and prehistoric-style encounters include Frostfang Dire Wolf, Sabre-toothed Shadow Cat, Ancient Titan Serpent, Thundercrest Raptor and Crystal-horned Behemoth. These currently reuse the game's procedural creature body families.
- A persistent karma score records mission choices. Protective, helpful and honest choices increase it; reckless or harmful decisions reduce it. Reputation titles appear in the mission status and are saved locally between sessions.
- Niharika is reserved as Kuldeep's exclusive permanent companion and is no longer selected as a randomly generated mission ally.

- The world now includes a procedural field fleet: ranger 4x4, patrol SUV, wildlife rescue ambulance, supply pickup, fire response truck, mobile command van, quad bike, dirt bike, tractor, field shuttle bus, river rescue boat, amphibious ranger carrier, electric forest buggy, mountain rescue snowmobile and tracked rescue crawler. A rescue aircraft makes overhead passes, with distinct engine sounds for aircraft, road vehicles, bikes, boats and heavy tracked vehicles.


## December 2026 character, powers and private access

- Sahadiya remains a no-power solo survivor. Kavya has only modest recovery, short protection, rescue guidance and quick escape support. Kavyanshu retains the Spider-inspired web abilities, flight and rescue teleportation. Kuldeep has flight and his own exclusive guardian power set.
- Niharika remains Kuldeep's private memorial companion and permanent PROTECTOR. **Niharika Aegis Link** and **Nexus Surge** connect her protection directly to Kuldeep; she is not a separate login or a public selectable character.
- Kuldeep's private profile receives eight owner-controlled powers: Verdant Rift (teleportation), Guardian Pulse, Chrono Veil, Nature Bind, Niharika Aegis Link, Skybreak Flight, Rescue Beacon and Nexus Surge. These are tied to matching mission objectives such as rescue, evacuation, safe capture, high-rise rescue and companion protection.
- Only Kuldeep's authenticated administrator profile can grant or remove these powers. Kavya's account-manager permission allows her to create invited player accounts, but does not permit power assignment. A new account starts with no superpowers.
- Players may apply for a power, but the server checks for at least one team mission completed by the applicant and another signed-in team member. The server records each member's own completion; one player's result alone does not qualify the whole team. Failed runs do not qualify. Eligible applications still require Kuldeep's approval, and even a direct assignment is blocked until the team check passes. Guest Mode cannot apply for or use online-assigned powers. This check is based on authenticated team membership and a finished team mission, not on a locally saved name. The team system uses player search and invitations; it is not automatic random matchmaking.
- Endless exploration includes a procedural Forest City Edge biome, compact generated skyline, evacuation support, rooftop rescue, bridge inspection, hospital supply airlift and rescue-aircraft coordination. The original journey still begins in the jungle.
- The world contains a procedural fleet and periodic rescue-aircraft flyovers. A contextual, screen-reader-labelled Travel action moves the player with a nearby ranger vehicle; during an active aircraft pass it can request a fast airlift to the next landing zone. These are original game assets, not copied movie recordings.
