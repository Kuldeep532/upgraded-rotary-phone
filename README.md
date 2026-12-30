# NIGHTRIFT — Endless Survival Adventure

NIGHTRIFT is one continuous, mission-based open-world survival action game. It is not a story campaign and it is not a Battle Royale. Players begin in a protected landing lobby, then walk, run, fly, teleport or board an available aircraft to explore forests, cities, islands and other generated regions.

The world streams nearby regions around the player. Missions are generated as part of the same adventure, with rescue, survival, exploration, wildlife, supply, city response and hostile-encounter objectives. Players can leave the safe lobby in any direction; there is no destination picker or separate world-map menu.

The main menu has exactly three choices: **Start Game**, **Play with Team**, and **Profile & Settings**. Start Game enters the adventure immediately. There is no mode-selection screen, campaign picker, racing menu or world-map step between the player and gameplay.

Solo play works offline. Team play is a separate online option. Progress and discoveries are saved locally on the device. The game uses original locations, characters, environments, sounds and interface design; it takes broad inspiration from modern action-game ease of use without copying another game's interface or assets.


## Professional adventure systems

NIGHTRIFT borrows broad, player-friendly ideas from major action games without copying their maps, characters, names, weapons or story. The design direction is objective-led solo and family co-op play: adaptable equipment choices, meaningful cooldowns, clear mission roles, earned progression, readable action controls and accessible settings. Hostile operations now include lookouts, armoured outpost guards and a tougher outpost captain. Combat controls appear only when a hostile encounter is active; successful defeats reward survival points and achievement progress. Combat remains stylised and non-graphic, and peaceful wildlife is not treated as an enemy. No separate Training Zone or training mode is added; control guidance appears naturally during gameplay.

- **Guardian Teleport:** available for marked crossings. It moves the player to the safe mission landing point and saves the exact origin; a separate **Teleport Back** control returns to that origin without losing progress. The Safe Route Return action also returns a lost player to the mission beacon without taking supplies or health.
- **Guardian Flight:** appears for an authorised profile as a travel action during Endless Adventure and can carry the player forward to safe ground. It also supports elevated rescue routes; flight is not an instant win.
- **Guardian Firecraft:** the authorised Kuldeep and Kavyanshu profiles can kindle a short-lived signal fire on dry, sheltered ground. the protector can assist Kuldeep as his protector. It supports camp and rescue signalling and cannot damage people or wildlife.
- **Difficulty:** powers have cooldowns and mission restrictions. Dangerous wildlife can outmatch the player, so observation, preparation, cover, route choice and restraint remain essential.
- **Character roles:** the protector remains Kuldeep's exclusive protector. Kavya has the complete advanced movement and defensive hero framework, including controlled flight and marked-route teleportation; Kavyanshu keeps his specialist hero role; Sahadiya remains a no-superpower survival specialist.
- **Player-facing language:** menus and gameplay feedback should explain what happened and what the player can do next. Internal implementation notes, debug labels and developer instructions do not belong in the player experience.

See [PROFESSIONAL_GAMEPLAY_STANDARD.md](PROFESSIONAL_GAMEPLAY_STANDARD.md) for the full feature and quality standard. See [MISSION_GENERATION_AND_FAIR_PLAY_SECURITY.md](MISSION_GENERATION_AND_FAIR_PLAY_SECURITY.md) for procedural mission counts, current online completion protections and the remaining anti-cheat limits.

## One continuous survival adventure

The old chapter-based campaign is not the player-facing game mode. Start Game opens the same Endless Survival Adventure every time. The generated mission system supplies the next objective while the player remains free to explore and choose how to travel. There is no separate story campaign, no Solo-versus-Endless choice and no extra map screen.

The protected starting lobby is fixed and repeatable. It gives players a calm place to orient themselves before leaving for the open world. Hostile encounters are suppressed inside the lobby perimeter. Once outside, the player can explore freely and use available contextual actions.

Guardian Flight and Guardian Teleport remain part of the game. In Endless Adventure, authorised profiles can use them as travel abilities rather than waiting for a special chapter or a separate mode. Teleport uses the active safe mission destination; flight carries the player forward to a safe landing. A nearby aircraft can be boarded through its contextual action when one is available.


## Family-friendly protection adventures

- Action missions focus on stopping armed bandits, poachers, smugglers and raiders who threaten villages, rescue teams and essential supplies. Players can fight, use cover, or coordinate an arrest with the ranger unit.
- Combat is stylised and non-graphic. Defeated enemies disappear without blood or injury detail. The player never targets civilians or peaceful wildlife. Dangerous wildlife may be targeted only as a last-resort response while it is actively stalking, charging or attacking; encounters remain non-graphic.
- Context controls appear only when useful: Pick Up near a gatherable item, Equip near a ranger weapon case, Attack near an enemy, Fire when a weapon and target are both available, and Weapons during an active encounter.
- Hidden ranger caches and ammunition boxes can appear in the forest. Sidearm, carbine and shotgun firing use short recorded CC0 sound effects; the sounds play only when the player fires.
- Forest food is limited to clearly marked in-game edible plants and fruit. Clean water is collected in sealed flasks. Eating and drinking restore survival health. No animal is hunted for food.
- Freshwater ponds contain peaceful fish. Shallow, medium and deep water regions generate different fish sizes and species. Fish are decorative wildlife and cannot be attacked.
- Ordinary gameplay does not narrate every scene or choice. Full scene dialogue is reserved for the built-in Game Screen Reader or Android TalkBack. Routine choice chimes have been removed; important danger and action sounds remain.

## First launch

The main menu has only three buttons:

1. **Start Game** — immediately enters the protected landing lobby in Endless Survival Adventure. No extra choice or setup screen is required.
2. **Play with Team** — opens the online squad room for players who want to invite others and start a shared mission.
3. **Profile & Settings** — contains player details, accessibility, audio, privacy, terms and game information.

The player begins in Guest Mode. Solo play is available offline and does not require login. Team play and online-assigned powers require an invited online account. First-time accessibility setup is shown once; it does not repeat before every session.

The safe lobby is a fixed starting location with a protected perimeter. Players can leave in any direction using the normal movement controls. There is no World Map button, no destination-selection flow and no separate vehicle-racing screen. Contextual actions appear only when a relevant vehicle, aircraft, object or mission interaction is nearby.


## Healthy play-time limit

The safety break is enabled by default and has no in-game off switch. After 15 minutes of active gameplay, the game gives a spoken and on-screen reminder. At 25 minutes, gameplay pauses and a one-hour break begins. A player may complete at most two 25-minute play sessions in a rolling 24-hour period. After the second session, the game remains unavailable until the 24-hour window ends. Menus and time away from active gameplay do not count toward a session. The saved journey remains available after a break. The game saves the current story, scene, choices already made, score, learning tips and elapsed story time, then offers a clear Resume saved journey action. The story resumes at the last saved scene instead of restarting from the beginning.

The break deadline, session count and journey checkpoint are stored in the game's local save file. Resetting story progress does not reset the break. However, Android's Clear Data or uninstalling the app can erase local storage, so this offline build cannot guarantee that the block survives those actions. A tamper-resistant block that survives Clear Data would need a trusted external account or service, which this project does not currently use.
## Mission-based gameplay

NIGHTRIFT is a continuous survival adventure, not a chapter-driven story game. Each generated mission has a practical objective, a location, hazards and a result. Completing it advances survival progress and leads into the next operation while the player remains free to explore.

The player can walk, run, jump, climb, swim, use defensive equipment, drive, fly, teleport and board available aircraft. Movement is not gated behind an Interact button or a world-map selection. Teleport and Flight are available to authorised profiles during Endless Adventure; team missions may restrict powers when keeping the squad together is essential.

There are no mass player drops, shrinking battle circles or last-player-standing matches. The game focuses on missions, survival, exploration, rescue and action.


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

On menus, swipe one finger left or right, or up and down, to move focus through available controls. Tap a control once to focus it, then double tap the same control within the 1.8-second double-tap interval to activate it. During gameplay, the full-screen third-person 3D world remains clear. In Screen Reader Mode, one-finger swipes move the ranger immediately: left and right move sideways, up moves forward, and down moves back. No movement button or double tap is needed. Walk toward the glowing gold mission marker. Mission choices open automatically when you reach it; no Start or Interact button is needed. The mission pauses while the choices are open. Swipe to hear and focus the choices, then double tap the same focused option to confirm the selected mission decision. After the choice, free exploration resumes. Nearby rivers and route hazards are announced with practical direction guidance; do not move forward into a river, and use the spoken safe-route guidance. In normal mode, a compact joystick sits at the lower left, with contextual actions such as Jump, Rescue and the wildlife Deterrent control on the lower right; The Deterrent appears only during survival encounters. In the c20 river emergency, a contextual Rescue/Pull button appears with the other action controls; it throws a line from the bank and pulls the volunteer to safety without sending the player into moving water. River scenes use gravel banks, rocks, reeds and visible safe-route markers. The gameplay view shows only the 3D world and essential game controls. The objective panel, reader switch, extra menu button and non-gameplay text are hidden during active play. A four-finger swipe left turns off the built-in reader; a four-finger swipe down opens the exit confirmation.

When game speech is enabled for the first time, a phone-screen-reader notice and a separate controls tutorial appear. The player can read it or close it; it will not appear again automatically after it has been closed. Both tutorials can be reopened from Settings when accessibility is enabled. A gameplay gesture lesson appears once before the first level when spoken accessibility is enabled. It can be reopened from Settings at any time, without starting a new adventure. Completing a story ends normally without an extra tutorial. These tutorials appear only when game accessibility speech is enabled; normal mode stays unchanged.

## Voice and spoken guidance

Recorded character and environmental audio is preserved where it belongs. The built-in Game Screen Reader and Android TalkBack provide spoken control names, mission guidance and important world feedback. Routine scenery is not repeatedly narrated.


## Accessibility

Large text, high contrast, spoken scene reading, game screen reader navigation and reduced motion are available through the accessibility settings. The built-in Game Screen Reader offers game-specific spoken guidance; TalkBack remains available as the phone-level screen reader. Story text and choices remain visible on screen.

Progress and preferences are saved locally on the device.


## Gameplay continuity update

The healthy-play reminder appears after 15 minutes, the session limit is 25 minutes, and a one-hour rest is required before another session. A maximum of two sessions is allowed in a 24-hour window. The eight original campaign chapters, two additional story journeys and the existing pre-generated character-dialogue audio are preserved. Endless Survival now tracks a saved score, Survival Level and completed mission count. the protector remains beside the automatically selected field ranger and is not a selectable avatar. The non-contact wildlife deterrent, crocodile and wild-boar encounters, health system and Daisy's warning are limited to generated survival missions. The endless generator creates a fresh mission after each completed run; the original campaign checkpoint continues to save its current story scene. New regions announce their habitat, waterbody, landmark and weather. Mission Guide remains visible during gameplay and reads the next beacon's direction relative to the player's facing direction and approximate distance. Backward movement remains available; two blocked moves trigger spoken route guidance, and three consecutive blocked moves safely return the player to the mission beacon without a penalty.

### Audio quality and size

- Procedural game audio runs at 44.1 kHz. The four uploaded OGG effects are assigned to punch impact, armour impact, shield block and non-graphic enemy defeat.
- Flight launch reuses an existing in-project game jump recording. Soft landing, teleport arrival and signal-fire ignition use original procedural cues. No additional external sound pack was added in this update.
- Important combat sounds are paired with spoken or on-screen feedback so players using a screen reader can understand whether an attack connected, was blocked or defeated a hostile target.
- Optional CC0 OGG recordings may replace equivalent procedural cues later; they should replace existing assets rather than be added as a large new pack.

### Achievements
- The Profile screen shows the player's unlocked achievement count and opens a complete list of unlocked and locked achievements with progress.
- Achievements cover original story journeys, three-star results, Endless Adventure milestones, rescue operations, hostile attackers safely restrained, optional world activities and helpful decisions.
- Progress remains on the device; no account or network connection is required.

## Manual Android build

Android builds remain manual. No build starts automatically when files are changed or commits are made. Release packaging and device verification are separate manual steps.


## Third-party art credits

The forest uses the **Gravel Rally tree pack (27 trees, 3 seasons)** by **deni_spa (Deni S.)**, shared under the **Creative Commons Attribution 4.0 International (CC BY 4.0)** licence:
- Model: https://sketchfab.com/3d-models/gravel-rally-tree-pack-27-trees-3-seasons-65da19fc1a4449a988f8dbaf2513ae59
- Creator: https://sketchfab.com/deni_spa
- Licence: https://creativecommons.org/licenses/by/4.0/

Bark texture scans in the pack are credited to **Poly Haven (CC0)**: https://polyhaven.com/

The game extracts the bundled tree pack to its private app storage on first use, loads the spring, summer and autumn variants, and reuses those models across forest environments. The same attribution is available in **Settings → Game Credits**.


## Expanded solo and wildlife survival update

- Endless missions now have separate solo and online-team generation paths while reusing the same procedural mission patterns. Solo adventures keep the protector as the player's field companion; online team missions retain the shared-team wording and flow.
- Wildlife encounters use distance-based behaviour rather than a fixed countdown: nearby animals can notice, stalk, charge or attack, and the player can create distance, use cover or take a defensive action. the protector stays with Kuldeep in solo and online team missions and helps reduce the impact of close attacks.
- Wildlife encounters stay grounded in the game world: crocodiles and wild boars are the active high-risk encounters, while native forest, wetland, mountain and island species remain available for observation and habitat missions.
- The companion picker now includes Wolf Scout, Red Panda Scout, Deer Companion and Falcon Scout. Each has a lightweight procedural 3D model. Wildlife calls include crocodile and wild-boar warning patterns generated by the game's audio system.
- Online team push-to-talk is wired through a private Supabase Realtime broadcast room. Database policies allow only authenticated members whose team membership is accepted or ready to send and receive voice packets. Android microphone permission is requested only after the player chooses to transmit; releasing the control mutes the microphone. Voice packets are live-only and are not intentionally stored. The two-device Android connection, microphone permission prompt, reconnect handling and real spoken audio still require a manual phone test before this feature is declared release-verified.


## Threat Response and Karma

- Dangerous wildlife and hostile people now use a distance-based threat progression: alert, stalking, charging and close attack. There is no fixed 18-second countdown; the behaviour changes with proximity and the player can respond by moving away, using cover or defending.
- The player can use an equipped weapon during an active dangerous-wildlife encounter as a last-resort defensive action. The encounter is kept non-graphic, and self-defence does not reduce karma.
- Rare encounters use the existing wildlife catalogue and region-specific behaviour.
- A persistent karma score records mission choices. Protective, helpful and honest choices increase it; reckless or harmful decisions reduce it. Reputation titles appear in the mission status and are saved locally between sessions.
- the protector is reserved as Kuldeep's exclusive permanent companion and is no longer selected as a randomly generated mission ally.

- The world now includes a procedural field fleet: ranger 4x4, patrol SUV, wildlife rescue ambulance, supply pickup, fire response truck, mobile command van, quad bike, dirt bike, tractor, field shuttle bus, river rescue boat, amphibious ranger carrier, electric forest buggy, mountain rescue snowmobile and tracked rescue crawler. A rescue aircraft makes overhead passes, with distinct engine sounds for aircraft, road vehicles, bikes, boats and heavy tracked vehicles.


## December 2026 character, powers and private access

- Sahadiya remains a no-power solo survivor. Kavya receives advanced movement, flight, teleportation and defensive rescue abilities, with Arrow’s route guidance. Kavyanshu retains the Spider-inspired web abilities and also has mission-gated Flight, Teleport and Firecraft. Kuldeep has flight and his own exclusive guardian power set.
- the protector remains Kuldeep's private memorial companion and permanent PROTECTOR. **the protector Aegis Link** and **Nexus Surge** connect her protection directly to Kuldeep; she is not a separate login or a public selectable character.
- Kuldeep's private profile receives eight owner-controlled powers: Verdant Rift (teleportation), Guardian Pulse, Chrono Veil, Nature Bind, the protector Aegis Link, Skybreak Flight, Rescue Beacon and Nexus Surge. These are tied to matching mission objectives such as rescue, evacuation, safe capture, high-rise rescue and companion protection.
- Only Kuldeep's authenticated administrator profile can grant or remove these powers. Kavya's account-manager permission allows her to create invited player accounts, but does not permit power assignment. A new account starts with no superpowers.
- Players may apply for a power, but the server checks for at least one team mission completed by the applicant and another signed-in team member. The server records each member's own completion; one player's result alone does not qualify the whole team. Failed runs do not qualify. Eligible applications still require Kuldeep's approval, and even a direct assignment is blocked until the team check passes. Guest Mode cannot apply for or use online-assigned powers. This check is based on authenticated team membership and a finished team mission, not on a locally saved name. The team system uses player search and invitations; it is not automatic random matchmaking.
- Endless exploration includes a procedural Forest City Edge biome, compact generated skyline, evacuation support, rooftop rescue, bridge inspection, hospital supply airlift and rescue-aircraft coordination. The original journey still begins in the jungle.
- The world contains a procedural fleet and periodic rescue-aircraft flyovers. A contextual, screen-reader-labelled Travel action moves the player with a nearby ranger vehicle; during an active aircraft pass it can request a fast airlift to the next landing zone. These are original game assets, not copied movie recordings.


### Mission-based survival adventure

This is not a battle-royale game. There are no mass player drops, shrinking battle circles or last-player-standing matches. Players enter the world through the ten-part story (eight original chapters plus two extended journeys), Solo Operations, Team Operations or saved Endless Adventure exploration. Each mission has its own briefing, location, objectives, equipment, hazards and return route.

Action remains a major part of the experience: sprinting, jumping, climbing, swimming, evasive movement, safe landings, web traversal, controlled flight, marked-route teleportation, driving, racing, rescue craft, scanning, tactical equipment, non-lethal restraints and coordinated team actions. These actions are used to follow mission instructions, protect people, solve obstacles and complete objectives. Civilians, teammates and peaceful wildlife are never valid targets. Hostile encounters are handled through non-lethal restraint, deterrence, protective abilities and rescue-first outcomes. Aircraft activities remain optional travel or racing features, not a battle-royale insertion system.

## World activities and optional celebrations

The Wildlands coordinate system supports the generated open world and automatic discovery records. It is not exposed as a separate World Map button or a destination-selection menu. Optional social and celebration features remain inside Profile & Settings and do not interrupt solo play.


## Player connections and accessible orientation

Players can use Profile → Add Connections to find a player by game name, choose a relationship and add them. Profile also shows Followers and Following, and each player can save a short introduction. Online team invitations and player-to-player wedding proposals require an existing connection. Basic solo play remains available without one. Menus use portrait; gameplay uses landscape by default and remains portrait when Accessibility is enabled. Open public text chat is not enabled; team push-to-talk voice remains available. See [Player Connections and Accessibility Guide](PLAYER_CONNECTIONS_AND_ACCESSIBILITY_GUIDE.md).
