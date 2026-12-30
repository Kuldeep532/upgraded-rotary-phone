# Jungle Survivor — Open-World Action Adventure

Jungle Survivor is a **jungle-first, open-world survival action-adventure** built around one connected expedition. The wildlands—jungle, rivers, waterfalls, mountains, caves, wetlands and islands—are the main campaign. Towns and city districts are support locations within that same world, not a separate game or competing campaign.

The world contains meaningful settlement buildings such as hospitals, rescue centres, police and fire stations, schools, workshops, markets, transport hubs, temples, libraries and power stations. These locations support the wildlands expedition with rescue, supplies, repairs, communications, evacuation and recovery missions.

The mission catalogue contains **262 operation themes** and **144 field variations**, giving 37,728 theoretical theme-and-variation pairings before encounter and scene variations. These are generated combinations, not 37,728 separately authored levels. The scheduler uses a clear **four wildlands operations to one settlement-support operation** rhythm. Players remain free to explore available regions and enter buildings outside the scheduled mission route.

The main menu has exactly three choices: **Start Game**, **Play with Team**, and **Profile & Settings**. Start Game enters the available solo journey. There is no jungle-versus-city mode-selection screen or extra campaign picker.

Solo play works offline. Team play is a separate online option. Progress and discoveries are saved locally on the device. The game uses original locations, characters, environments, sounds and interface design; it takes broad inspiration from modern action-game ease of use without copying another game's interface or assets.


## Professional adventure systems

Jungle Survivor borrows broad, player-friendly ideas from major action games without copying their maps, characters, names, weapons or story. The design direction is objective-led solo and family co-op play: adaptable equipment choices, meaningful cooldowns, clear mission roles, earned progression, readable action controls and accessible settings. Hostile operations now rotate through 17 tactical scenarios and include lookouts, armoured outpost guards and a tougher outpost captain. Combat controls appear only when a hostile encounter is active; successful defeats reward survival points and achievement progress. Combat remains stylised and non-graphic, and peaceful wildlife is not treated as an enemy. No separate Training Zone or training mode is added; control guidance appears naturally during gameplay.

- **Guardian Teleport:** available for marked crossings. It moves the player to the safe mission landing point and saves the exact origin; a separate **Teleport Back** control returns to that origin without losing progress. The Safe Route Return action also returns a lost player to the mission beacon without taking supplies or health.
- **Guardian Flight:** appears for an authorised profile as a travel action during Endless Adventure and can carry the player forward to safe ground. It also supports elevated rescue routes; flight is not an instant win.
- **Guardian Firecraft:** the authorised Kuldeep and Kavyanshu profiles can kindle a short-lived signal fire on dry, sheltered ground. the protector can assist Kuldeep as his protector. It supports camp and rescue signalling and cannot damage people or wildlife.
- **Difficulty:** powers have cooldowns and mission restrictions. Dangerous wildlife can outmatch the player, so observation, preparation, cover, route choice and restraint remain essential.
- **Character roles:** the protector remains Kuldeep's exclusive protector. Kavya has the complete advanced movement and defensive hero framework, including controlled flight and marked-route teleportation; Kavyanshu keeps his specialist hero role; Sahadiya remains a no-superpower survival specialist.
- **Player-facing language:** menus and gameplay feedback should explain what happened and what the player can do next. Internal implementation notes, debug labels and developer instructions do not belong in the player experience.

See [JUNGLE_SURVIVOR_GAME_DIRECTION.md](JUNGLE_SURVIVOR_GAME_DIRECTION.md) for the definitive jungle-first campaign direction. See [PROFESSIONAL_GAMEPLAY_STANDARD.md](PROFESSIONAL_GAMEPLAY_STANDARD.md) for the full feature and quality standard. See [MISSION_GENERATION_AND_FAIR_PLAY_SECURITY.md](MISSION_GENERATION_AND_FAIR_PLAY_SECURITY.md) for procedural mission counts, current online completion protections and the remaining anti-cheat limits.

## One connected Jungle Survivor experience

The player-facing identity is always Jungle Survivor: a jungle-first expedition with settlement-support operations. Start Game enters the available solo journey; Play with Team opens the shared online operation flow. Existing authored story chapters, Endless Adventure and invited-account progression remain available as existing progression paths within the same world identity. There is no separate city campaign or jungle-versus-city mode picker.

The protected starting lobby is fixed and repeatable. It gives players a calm place to orient themselves before leaving for the open world. The procedural world currently has 39 environment templates across 18 visual setting families. City identities are generated from a 1,000-name city catalogue, and each city scene expands into a seven-by-seven walkable block district. Nearby blocks stream in as you travel; the whole world is not loaded at once. Region names and nearby chunks are generated as the player explores. Hostile encounters are suppressed inside the lobby perimeter. Once outside, the player can explore freely and use available contextual actions.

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

1. **Start Game** — enters the available solo journey and restores the saved progress where available. No jungle-versus-city choice is required.
2. **Play with Team** — opens the online squad room for players who want to invite others and start a shared mission.
3. **Profile & Settings** — contains player details, accessibility, audio, privacy, terms and game information.

The player begins in Guest Mode. Solo play is available offline and does not require login. Team play and online-assigned powers require an invited online account. First-time accessibility setup is shown once; it does not repeat before every session.

The safe lobby is a fixed starting location with a protected perimeter. Players can leave in any direction using the normal movement controls. There is no World Map button or named-city destination-selection flow. Walk up to the physical World Map terminal in the safe lobby to open nearby-region information automatically; walk away to close it. Contextual actions appear only when a relevant vehicle, aircraft, object or mission interaction is nearby.


## Healthy play-time limit

The safety break is enabled by default. After 15 minutes of active gameplay, the game gives a spoken and on-screen reminder. At 25 minutes, gameplay pauses and a one-hour break begins. A player may complete at most two 25-minute sessions in a rolling 24-hour period. Menus and time away from active gameplay do not count.

The current survival expedition and player progress are saved locally so the player can return after the break. The break deadline and session count are also stored locally. Android Clear Data or uninstalling the app can erase local storage, so this offline build cannot guarantee that the block survives those actions.


## Mission-based gameplay

Jungle Survivor is a continuous survival adventure, not a chapter-driven story game. Each generated mission has a practical objective, a location, hazards and a result. Completing it advances survival progress and leads into the next operation while the player remains free to explore.

The player can walk, run, jump, climb, swim, use defensive equipment, drive, fly, teleport and board available aircraft. Movement is not gated behind an Interact button or a world-map selection. Teleport and Flight are available to authorised profiles during Endless Adventure; team missions may restrict powers when keeping the squad together is essential.

There are no mass player drops, shrinking battle circles or last-player-standing matches. The game focuses on missions, survival, exploration, rescue and action.


## Living world: day, night, weather, cold and wildlife

The open world automatically generates woodland ponds, streams, wetland edges, reeds, lily pads, mushrooms, ferns, fallen logs, rocks, seasonal ground cover, city districts and islands. These details are decorative and do not change the safe walking surface. Bird and insect models include animated wings and gentle flight movement; animal coats include species-specific markings.

Daylight, night, mist, drizzle, rain, heavy rain and cold winds can change while the player explores. The player does not need to choose a clock, weather preset or destination. The local region and its conditions influence the atmosphere.

The procedural wildlife library includes 91 species and selects a varied group for each generated region. It includes Indian forest, grassland, wetland, mountain and island wildlife. Peaceful animals are for observation and habitat missions. Dangerous encounters use distance-based behaviour and clear warnings; players can move away, use cover or choose a defensive response. The game keeps encounters non-graphic and protects peaceful wildlife.

Wildlife calls and the sonic-deterrent effects are generated by the game's audio system. Daisy also has a synthesized warning bark when a dangerous animal approaches. Calls become quieter with distance and remain intermittent rather than continuous.


## Audio

The game mixes up to three natural recordings at once. Forest, river, deep river, waterfall, storm, ranger hut and dawn scenes each select their own looping sound layers. Layers continue until the story moves to another scene and fade toward the new scene profile. Story text can add gentle water or crowd atmosphere. Procedural birds, distant water, wind-like textures and clapping remain alongside natural recordings. The third-person camera follows the ranger through the 3D environment, while scene and story context continue to guide the sound mix.

## Game screen reader

The optional built-in Game Screen Reader is off by default and can be enabled in Profile & Settings. Android TalkBack remains available and is never switched off or changed by the game. When TalkBack is detected, movement speed is reduced to make navigation easier.

During gameplay, the 3D world remains clear. In Screen Reader Mode, one-finger swipes move the ranger: left and right move sideways, up moves forward, and down moves back. In normal mode, hold the joystick to move. Action controls stay separate from the movement area. Mission choices open only when the player reaches the relevant objective; swipe to focus an option and double tap to activate it.

Nearby rivers, hazards, wildlife and available actions are announced with practical direction guidance. Announcements do not move screen-reader focus automatically. The player can adjust speech, text size and reduced-motion options in Profile & Settings.


## Voice and spoken guidance

Recorded character and environmental audio is preserved where it belongs. The built-in Game Screen Reader and Android TalkBack provide spoken control names, mission guidance and important world feedback. Routine scenery is not repeatedly narrated.


## Accessibility

Large text, high contrast, spoken scene reading, game screen reader navigation and reduced motion are available through the accessibility settings. The built-in Game Screen Reader offers game-specific spoken guidance; TalkBack remains available as the phone-level screen reader. Story text and choices remain visible on screen.

Progress and preferences are saved locally on the device.


## Gameplay continuity update

Jungle Survivor now presents one continuous Endless Survival Adventure. Start Game opens the fixed protected landing lobby and does not ask the player to choose a campaign or mode. The player can walk out in any direction and explore generated regions. The safe lobby perimeter suppresses hostile encounters.

The survival system tracks score, rank, mission completions and achievements. Completing a generated operation leads into the next operation while the player remains free to explore. New regions announce their habitat, waterbody, landmark and weather. Mission Guide provides the next objective's direction and approximate distance. Two blocked moves trigger route guidance; repeated blocked movement can return the player safely to a known route point.

The protector remains beside Kuldeep as his exclusive companion. The non-contact wildlife deterrent, crocodile and wild-boar encounters, health system and Daisy's warning are used during generated survival operations.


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

- Sahadiya remains a no-power solo survivor. Kavya receives advanced movement, flight, teleportation and defensive rescue abilities, with Arrow’s route guidance. Kavyanshu retains his assigned hero abilities. Authorised Kuldeep, Kavyanshu and Kavya profiles can use their assigned Flight and Teleport abilities as travel controls in Endless Adventure; other exclusive powers retain their profile and mission restrictions.
- the protector remains Kuldeep's private memorial companion and permanent PROTECTOR. **the protector Aegis Link** and **Nexus Surge** connect her protection directly to Kuldeep; she is not a separate login or a public selectable character.
- Kuldeep's private profile receives eight owner-controlled powers: Verdant Rift (teleportation), Guardian Pulse, Chrono Veil, Nature Bind, the protector Aegis Link, Skybreak Flight, Rescue Beacon and Nexus Surge. These are tied to matching mission objectives such as rescue, evacuation, safe capture, high-rise rescue and companion protection.
- Only Kuldeep's authenticated administrator profile can grant or remove these powers. Kavya's account-manager permission allows her to create invited player accounts, but does not permit power assignment. A new account starts with no superpowers.
- Players may apply for a power, but the server checks for at least one team mission completed by the applicant and another signed-in team member. The server records each member's own completion; one player's result alone does not qualify the whole team. Failed runs do not qualify. Eligible applications still require Kuldeep's approval, and even a direct assignment is blocked until the team check passes. Guest Mode cannot apply for or use online-assigned powers. This check is based on authenticated team membership and a finished team mission, not on a locally saved name. The team system uses player search and invitations; it is not automatic random matchmaking.
- Endless exploration includes a procedural Forest City Edge biome, compact generated skyline, evacuation support, rooftop rescue, bridge inspection, hospital supply airlift and rescue-aircraft coordination. The original journey still begins in the jungle.
- The world contains a procedural fleet and periodic rescue-aircraft flyovers. A contextual, screen-reader-labelled Travel action moves the player with a nearby ranger vehicle; during an active aircraft pass it can request a fast airlift to the next landing zone. These are original game assets, not copied movie recordings.


### Mission-based survival adventure

This is not a Battle Royale. There are no mass player drops, shrinking battle circles or last-player-standing matches. Players enter one continuous open world and complete generated missions while exploring at their own pace.

Action remains central: sprinting, jumping, climbing, swimming, evasive movement, safe landings, web traversal, controlled flight, teleportation, driving, aircraft travel, rescue craft, scanning, tactical equipment and coordinated team actions. The interface keeps the main menu to three choices and uses contextual gameplay actions rather than extra destination menus. Civilians, teammates and peaceful wildlife are never valid targets.


## World activities and optional celebrations

The Wildlands coordinate system supports the generated open world and automatic discovery records. It is not exposed as a separate World Map button or a named-city destination-selection menu. The safe-lobby terminal provides nearby-region information and closes automatically when the player walks away. Optional social and celebration features remain inside Profile & Settings and do not interrupt solo play.


## Player connections and accessible orientation

Players can use Profile → Add Connections to find a player by game name, choose a relationship and add them. Profile also shows Followers and Following, and each player can save a short introduction. Online team invitations and player-to-player wedding proposals require an existing connection. Basic solo play remains available without one. Menus use portrait; gameplay uses landscape by default and remains portrait when Accessibility is enabled. Open public text chat is not enabled; team push-to-talk voice remains available. See [Player Connections and Accessibility Guide](PLAYER_CONNECTIONS_AND_ACCESSIBILITY_GUIDE.md).


## Living world generation

See [WORLD_GENERATION_ARCHITECTURE.md](WORLD_GENERATION_ARCHITECTURE.md) for the reusable city and building catalogue, real-time building entry, temple missions, deterministic identities, streaming limits and mobile performance rules.
