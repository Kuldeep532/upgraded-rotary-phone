# NIGHTRIFT — Game Development Completion Status

**Current stage:** Core gameplay systems are implemented at source level. Unfinished optional systems are removed from the active experience or explicitly disabled; final compile, device and gameplay validation remains pending.

## Completed in this development pass

- Added a reusable biome-aware flower library with distinct species palettes and flower shapes.
- Added sunflower, rose, daisy, poppy, orchid, hibiscus, lotus, water lily, bluebell, iris, marigold, plumeria, alpine flowers and additional biome-specific varieties.
- Connected flower generation to the procedural world builder. Flower choices vary by biome and avoid river channels, pond clearings and the marked campfire area.
- Added reusable thorn templates for jungle, bamboo edges, riverbanks, deep riverbanks, wetlands, waterfalls, lakesides and autumn forest.
- Kept thorn density intentionally sparse and excluded key clearings and pond areas.
- Preserved the existing grass, trees, bushes, riverbank plants, wildlife, world events and mission flow rather than duplicating those systems.
- Kept river reeds and existing river ecology in the shared procedural environment.
- Mission task catalogue contains 270 standard and 25 tactical mission types. Source-level audit maps all 295 entries to a task template; no entry falls through to the general template.
- Tactical interception mission names are mapped to combat tasks.
- The Android signing keystore preparation workflow is manual-only and requires the repository secret ANDROID_KEYSTORE_PASSWORD. It creates a password-protected PKCS12 signing keystore for one-time artifact download. After downloading, its Base64 content can be stored as ANDROID_KEYSTORE_BASE64.
- All repository workflows currently use manual workflow_dispatch triggers; no automatic build trigger was added.

## Testing and release gates

The game is **not yet runtime-tested or compile-verified**. This status deliberately does not claim that every mission, environment, movement action, UI flow or Android export has passed testing.

The next stage is the user-led testing pass:
1. Compile/export the Android build.
2. Check that the new flower and thorn templates load in each matching biome.
3. Play representative mission families, including combat, delivery, swimming, rescue, vehicle, flight and teleport.
4. Check mobile performance, collisions, fall hazards, HUD layout and screen-reader mode.
5. Fix any issues found and repeat the affected checks.

**Release signing:** The keystore workflow is prepared, but no keystore has been generated until the password secret is added and the workflow is run. The current Android export preset still needs the final release keystore details before a signed AAB can be declared ready.

**Completion definition:** Feature-development work is marked complete for the current scope. Final release completion remains dependent on successful compilation, runtime testing and signing verification.

## Reusable mission expansion — 1 January 2027

- Added `MissionScenarioLibrary.gd` and connected it to every operation created by `ProceduralAdventure`.
- Added 32 reusable scenario templates: 24 wilderness templates and 8 city templates. Wilderness templates cover rescue, combat, sprinting, vehicles, supervised swimming, water rescue, wildlife observation, search, exploration, repair, delivery, survival, construction, evacuation, surveys, flight, authorised teleport, companions, native plants, caves, boats, storms, community work and field engineering. City templates cover rescue, tactical response, vehicles, deliveries, repairs, evacuation, inspection and construction.
- Defined a lazy deterministic pool of 80,000 mission-variable slots: 60,000 wilderness and 20,000 city. Each of the 32 templates has 2,500 combination slots. The game calculates the selected variation from the region seed and mission sequence rather than storing 80,000 full mission records, keeping offline storage and memory use low.
- Added a generated mission task template to each operation and attached the selected supported action to a real mission stage where that stage exists. Task refresh now carries the scenario template and variable identifiers into the generated task records.
- Existing authored mission themes and tactical operations remain in the catalogue; the reusable layer adds variations rather than replacing the authored mission story.
- This is a deterministic content-generation capacity, not a guarantee of 80,000 individually hand-authored storylines or 80,000 simultaneously stored missions. Adjacent mission variety is seeded by region and sequence; a full global no-repeat guarantee is not claimed.
- The new code has not been compiled or played in-engine in this pass. No claim is made that all 80,000 variations, every movement action, or the Android build has passed runtime verification. A user-led compile and representative play pass is still required.
- A two-year update-free service guarantee cannot be promised. Offline mission generation does not depend on a server, but engine/device compatibility, save integrity, and defects still require testing. Any online team services will need security and compatibility maintenance.
- Added a gentle wildlife-care learning response for mission choices that explicitly involve chasing, hurting, hunting, poaching, or eating fish/chicken. It applies a small karma adjustment and gives a clear alternative (plant-based supplies) without ending the mission or taking away the player's ability to continue. This rule currently covers mission-choice text; it is not yet a verified free-roam animal/food interaction system.


## Reusable world and action expansion — 1 January 2027

- Added `WorldExpansionLibrary.gd` with six futuristic city archetypes, distinct districts, river layouts, island-home support, temple counts and reusable bridge styles. City descriptors include both riverbanks and homes on river islands; the generator keeps these as seeded data so the world can instantiate districts as needed.
- Added five reusable building classes: one unique 1,000-floor vertical-city landmark, 100-floor skyline towers, 28-floor civic towers, 15-floor residential/service blocks and two-floor street buildings. The 1,000-floor landmark is explicitly rare and need-driven, not repeated as filler. Its descriptor calls for streamed floor bands rather than loading 1,000 complete interiors at once.
- Added nine fictional vehicle classes inspired by premium sedans, luxury touring cars, off-road SUVs, sports cars, adventure motorcycles, electric street motorcycles, rescue boats and forest utility rovers. No real-world manufacturer badges or exact model names are used.
- Connected the world expansion pack to procedural mission creation. Mission data now carries seeded city, building and vehicle template descriptors for downstream world systems.
- Added `CinematicEventLibrary.gd` with reusable camera, visual, sound and HUD beat descriptors for wildlife harm, fish/food choices, reckless city actions, temple respect and mission success. Mission scene presentation now carries the selected cinematic event descriptor. This is a renderer hand-off, not proof that a finished 3D cutscene is already playing: the 3D scene/HUD renderer still has to consume these descriptors. The existing accessible text fallback remains specified.
- Expanded the mission task library with motorcycle, boat, chase, parkour, stealth, puzzle and race templates. Their task steps describe physical movement, checkpoints, vehicle handling, object interactions and completion zones rather than passive checklist-only missions.
- The current fish/wildlife cinematic cue is attached to mission choices only. Free-roam animal harvesting/eating is not yet connected to this event system. Likewise, city/building/vehicle descriptors are now available to procedural mission data, but actual district mesh placement, interiors, vehicle models and drive physics still require integration in the world renderer and gameplay controllers.
- No compile, runtime, visual, physics or performance tests were run. These commits add reusable data and controller hand-offs; they do not claim that the new 3D scenes or generated city geometry are already visible in-game.


## 3D city and cinematic integration pass — 1 January 2027

- Connected mission cinematic descriptors to `WorldCity` through a new `CinematicBeatDirector.gd`. The renderer creates short-lived 3D event props and billboard captions for wildlife consequence, river-food choice, reckless city action, temple respect and objective success. It uses built-in meshes and materials, so this pass adds no external asset downloads.
- Cinematic beats now play once on the scene transition that receives the selected choice event. The mission controller clears the pending event after presenting it, preventing the same beat from repeating on every later stage.
- Corrected the cinematic event library wiring in `MissionController.gd` so the library is explicitly preloaded and the event assignment is valid multi-line script source.
- Extended the existing procedural building system with 15-, 28-, 100- and 1,000-floor building types. Facade details are emitted in capped floor bands rather than creating separate window meshes for every single floor. The 1,000-floor landmark is selected only at a sparse deterministic interval; ordinary buildings remain the common case. Inventory quantities are capped so a tower's floor count does not multiply stock without limit.
- Added deterministic temple distribution to streamed city blocks so generated districts include more temple landmarks while keeping placement stable for a given world seed.
- The existing streamed district renderer already builds nearby city blocks and refreshes them as the player moves; the new building tiers and temple distribution now feed into that existing renderer.
- These are actual procedural 3D primitive and label additions, but no gameplay run, visual inspection, compile or performance test was performed. Vehicle descriptors still need to be mapped to the existing vehicle model/handling catalogue for every new fictional class, and city river-island house placement remains a further world-layout integration task.


## Korba Hasdeo landmark and uniqueness pass — 1 January 2027

- Removed the 1,000-floor building from all random procedural street/district selection. Ordinary city generation can no longer produce duplicate mega-towers.
- Added one dedicated KorbaRiverLandmark scene template. The city scene checks for the existing landmark node before creating it, so there is exactly one instance per active Korba-inspired city world.
- Placed the landmark on a single landscaped island in a north-south river corridor inspired by the Hasdeo River, with a connecting bridge, compact 3D tower silhouette, 20 visual floor bands representing 1,000 floors, island paths, trees and owner signage.
- Registered the landmark as a single building interaction/collision entry. Ownership metadata is restricted to the primary owner and Guardian roles; public ownership transfer and public entry are disabled in the descriptor. Account-level enforcement and a complete streamed 1,000-floor interior remain future work.
- Korba reference: city centre approximately 22.3595° N, 82.7501° E; the district administration confirms Korba city lies at the Hasdeo–Ahiran confluence and the Hasdeo flows through the district. The in-game island is fictional and is not a claim about a real private island or an exact real-world parcel.
- No compile, runtime, visual or performance tests were run in this pass. The landmark is procedural geometry and metadata only; 1,000 fully navigable interiors are not yet implemented.


## Simplified professional game scope — 1 January 2027

- Retired player-facing building/property purchases, property market screens, bank/debit-card screens, cash rewards and city entry fees. There is no longer a building purchase action or a currency spending loop to explain to players.
- City districts are free to explore. Building interiors remain usable only where they support a mission or shelter interaction; they are not purchasable assets.
- Mission progression is based on completion, experience, survival points, levels and achievements. Legacy wallet/bank save fields remain only for compatibility and are no longer presented as active gameplay rewards or spending features.
- Team access remains hidden from guests. A profile that has successfully signed in at least once can start Offline Squad when the saved profile is restored locally; this uses the existing local companion characters and does not connect real players. Live player teams still require an active authenticated session and an internet connection.
- Added a persistent prior-authentication marker to the local profile, so a guest-only profile cannot unlock Offline Squad by simply entering a display name.
- Reusable mission action aliases now accept the actual station-service completion event for delivery and engineering hand-offs, avoiding generated tasks that wait for an action name the gameplay controller never sends.
- Design reference: Call of Duty: Mobile's official store description centres its progression around multiplayer/battle-royale modes, ranked progression, missions/challenges, weapon loadouts and seasonal rewards. NIGHTRIFT adopts the clarity of focused modes and progression only; it does not copy its maps, characters, weapons, branding or monetisation model.
- No compile or in-engine runtime test was run. Offline Squad currently reuses the game's existing companion-follow characters; it is a local companion-supported mission, not live network co-op with human players.

## Overall progress estimate — 1 January 2027

- Estimated overall game completion: approximately 75%. This is a project assessment, not an automated measurement.
- Estimated release readiness: approximately 55%. The lower figure reflects the missing compile/runtime/performance verification, unfinished ownership enforcement, incomplete 1,000-floor interior streaming, remaining vehicle-to-model/handling integration, and unfinished world/assistant systems.
- Core mission/task generation, procedural wilderness/city systems, wildlife/plant templates, cinematic event hand-offs and the unique Korba river landmark are implemented at source level.
- Remaining release work is validation. Optional systems not ready for release are not presented as complete: streamed 1,000-floor interiors, advanced river-island neighbourhoods, full vehicle model/handling coverage, autonomous assistant activity and a standalone Battle Royale mode.
- These estimates must be revised after the first user-led build and gameplay pass. No build or runtime test has been claimed.

## Gameplay action binding completion — 1 January 2027

- Connected the remaining mission task families to explicit required gameplay actions in `MissionTaskLibrary.gd`: rescue, search, repair, delivery, construction, observation and wildlife.
- The existing mission controller now exposes each required action in the active mission's available actions and blocks stage completion until the matching action is registered.
- Confirmed the existing gameplay routes in `Main.gd`: rescue uses the rescue interaction; repair/construction use successful station service; search/observation/wildlife require inspection at the physical mission site; delivery requires arrival at the destination and hand-off confirmation. These are source-level connections, not runtime-tested claims.
- Existing reward handling already awards mission stars, experience and cash, saves completion records, prevents duplicate endless-run rewards by run ID, and reports newly unlocked achievements in the victory summary.
- No compilation, Android export or in-engine play test was run. The remaining gate is to build and play representative missions to verify that the on-screen action controls, world interactions, rewards and victory/failure screens behave correctly on device.

## Seeded vehicle catalogue integration — 1 January 2027

- Connected the nine fictional vehicle descriptors from `WorldExpansionLibrary.vehicle_for()` to the first nine live vehicle fleet slots in `WorldCity.gd`.
- Each seeded descriptor now resolves to an existing supported handling family (road car/SUV, motorcycle, rescue boat or utility buggy), with deterministic paint variation and descriptor identity retained in the live vehicle record.
- Existing emergency and heavy-response fleet entries remain in the fleet after the nine catalogue-driven variants; the total fleet is not increased.
- Vehicle, motorcycle, boat and race task templates now explicitly require the vehicle gameplay action. Existing movement logic still requires boarding, sustained driving and reaching the marked mission site before a vehicle objective is accepted.
- This is source integration only. No Godot compile, Android export or in-engine vehicle test was run; handling, water navigation, collision and checkpoint behavior still require device validation.


## Hasdeo Royal Estate — mobile-safe richest-property revision — 1 January 2027

- Replaced the planned 1,000-floor Korba landmark with one compact five-floor landmark. The game no longer needs to create or stream hundreds of floors for this property.
- Renamed the unique river-island property to Hasdeo Royal Estate and marked it as the richest property in the game.
- Set the displayed purchase target to 100,000,000,000,000 game credits (100 trillion credits). The descriptor marks purchase as required and records primary-owner/Guardian roles; this pass does not claim that wallet deduction or account-level ownership enforcement is complete.
- Kept the single Hasdeo-inspired river-island location, bridge and landscaped setting. The property descriptor adds luxury amenities such as a sky lounge, private marina access, executive residence and observation deck.
- Limited the landmark to five playable floor bands and a one-band active streaming window. This is a source-level performance design, not a measured performance guarantee.
- No Godot compile, Android export, gameplay or device performance test was run.


## Mission and building completion pass — 1 January 2027

- Increased Hasdeo Royal Estate from five to twelve floors while keeping the 100-trillion-credit price and single-landmark identity.
- The estate is now the tallest generated building in the current procedural building catalogue: ordinary skyline towers are capped at eight floors, civic towers at six, and residential blocks at four. The shared procedural building generator clamps generated structures to twelve floors.
- Added a one-floor-at-a-time active streaming policy for the landmark and retained compact reusable floor generation. The exterior uses twelve visible floor bands; only one interior floor should be active at once when the existing floor-streaming caller honours the descriptor.
- Added distinctive interior zone labels to the world landmark catalogue: grand lobby, executive residence, indoor garden, private gallery, sky lounge and observation deck. Full playable floor-by-floor interior implementation still needs wiring and in-engine validation.
- Tightened mission task templates so airlift, water crossing, survival and evacuation have explicit required actions instead of silently falling through to decision-only mission flow. Water crossing and swimming use the swim action; airlift uses flight; survival and evacuation use their matching actions.
- Existing mission controller checks registered actions before advancing a required-action stage. This pass improves template coverage but does not establish that every action control is available and functional in every live mission; representative gameplay checks remain necessary.
- No Godot compile, Android export, automated workflow, or device test was run.


## Final global landmark and main-profile starter package — 1 January 2027

- Set Hasdeo Royal Estate to its final planned scale of 48 floors. It remains one unique landmark on the Hasdeo-inspired river island; ordinary city generation cannot create copies.
- Increased its in-game purchase target from 100 trillion to 1 quadrillion NIGHTRIFT Credits.
- Expanded the shared royal-floor zone cycle with ten reusable interior themes: grand lobby, executive residence, indoor garden, private gallery, sky lounge, observation deck, world command centre, research atrium, wellness garden and sky marina. The design retains one active interior floor band at a time to limit memory use.
- Increased the procedural building template ceiling to 48 floors for this unique estate. The normal skyline, civic and residential building tiers remain smaller.
- Increased the creator wealth scale to 1 quadrillion fictional credits.
- Added one-time starter packages for the four named main character profiles currently defined in the game: Kuldeep, Kavyanshu, Kavya and Sahadiya. Each profile has a distinct private building template and a reusable pack of water, food, medical, repair, power, rescue, fuel and navigation supplies. The nominal 1-billion-credit grant is subject to the profile wealth ceiling; Kuldeep's existing 1-quadrillion creator balance already reaches that ceiling, so no extra 1 billion is added to his wallet.
- These starter packages are local saved-game data. This does not grant online accounts that have not been created or authenticated, and it does not synchronise grants between devices.
- No compilation, Android export, gameplay or performance test was run. The 48-floor exterior bands and descriptor-level interior templates are source changes; fully walkable rooms, lift navigation and real resource consumption still need in-engine integration and validation.


## Global economy protection pass — 1 January 2027

- Added a per-profile liquid-wealth ceiling of 1 quadrillion NIGHTRIFT Credits, keeping any one profile far below the 8.32-quintillion in-device world supply ceiling.
- Cash rewards now respect both the active profile's remaining wallet-plus-bank allowance and the remaining shared supply across locally saved profiles.
- The four main-profile starter grants are now bounded by the same limits; creator purchase revenue is also capped so it cannot push the creator account above the profile ceiling.
- Wallet deposits and withdrawals remain transfers between the same profile's wallet and bank, not new currency issuance.
- The economy remains offline-first and balances are not synchronized between devices. Therefore the shared ceiling is currently enforced within one device's local save, not as a server-authoritative worldwide ledger across all players.
- The four private profile buildings still have distinct saved property records and templates, but their current location label is the shared `Global World` value. Separate physical district placement, entrances and walkable interiors remain unfinished; no specific real-world locations are assigned.
- No Godot compile, Android export, automated workflow, or gameplay test was run.


## Fair player economy and four-profile property assignment — 1 January 2027

- Assigned a distinct private residence template to each of the four main profiles: Kuldeep — Guardian World Residence (12 floors); Kavyanshu — Sky Guardian Tower (10 floors); Kavya — Greenhaven Residence (8 floors); Sahadiya — Riverstone Adventure House (6 floors). Each profile property has its own owner profile ID, owner display name and district label, with a reusable starter resource package.
- Removed the developer-only 1-quadrillion starting wealth and the creator-only bank, land and vehicle-fleet grants. The Kuldeep profile now follows the same normal starting wallet and bank rules as other profiles. A one-time local-save migration removes legacy creator-labelled assets and resets the old creator-only balance.
- Removed the developer's 50% co-ownership share from player property purchases and removed the creator purchase-revenue cut. Property purchases now belong to the purchasing player profile; the developer receives no in-game revenue from them.
- Kept the normal player wallet and bank limits and global cash-supply ceiling. Starter credits are granted under the same rules to eligible main profiles; they are not a developer-only benefit.
- The Niharika Royal Crown Estate remains a separate queen-exclusive character property linked to the Kuldeep profile companion, not a Kuldeep-owned player property. The estate's access descriptor accepts only the queen owner role.
- These changes are source-level economy and ownership rules. Existing saved data migration, multiplayer/account synchronization, property UI, and in-engine ownership enforcement still require gameplay validation. No compilation, Android export or gameplay test was run.



## Online save sync and mission travel follow-up — 1 January 2027

- Added `public.game_player_saves` to the connected Supabase project. Row Level Security is enabled; authenticated players can read, insert and update only the row whose `user_id` equals their own authenticated user ID. Anonymous access is revoked.
- Added signed-in save restore and backup in `autoload/GameManager.gd`. A newly signed-in player compares local and cloud save timestamps; the newer snapshot is retained. Later successful local saves are queued for cloud backup. Guest play remains device-local.
- `scripts/AccountGate.gd` now supplies the authenticated session to the save manager and clears cloud access when the player chooses Guest.
- Mission task templates now include island-survival and physical island-extraction task sequences, and vehicle action matching recognises driving, boarding, boating, docking and leaving a vehicle. This expands task generation but does not yet make a standalone Battle Royale mode playable.
- The player guide now documents first-login Level 1 (Trail Scout), existing-save restoration, cloud backup and the current region-travel limitation.
- The Supabase table and its three owner-only RLS policies were checked after migration. Runtime Godot sign-in, restore, upload and offline-reconnect behaviour have not been exercised; no build or gameplay test was run.
- Remaining before claiming full online synchronization: runtime validation on-device, robust conflict handling for simultaneous multi-device sessions, and server-authoritative validation of economy and mission rewards. The current cloud save is a private backup snapshot, not an anti-cheat ledger.
- The requested Call of Duty-style island survival/battle-royale mode is not yet a playable menu mode. Its match timer, island boundary, shrinking safe area, transport/extraction availability and quit/resume rules still need full integration. Do not treat the island task templates as completion of that mode.



## Free exploration and physical regional map routes — 1 January 2027

- Start Game still places the player at the safe Base Camp and creates an active operation immediately. The player is not required to remain at Base Camp or begin the objective there; free exploration is available while the mission marker remains active.
- Replaced instant region-coordinate relocation from the world map with route planning. North/South/East/West set a destination near the neighbouring region boundary; the player must physically walk, run or drive across the boundary. The world region changes through normal movement/chunk generation.
- Return to Base Camp now sets a physical return route instead of moving the player instantly. Arrival clears the active route.
- Updated map control names and accessibility descriptions so the buttons clearly plan routes rather than performing instant travel. Updated the Main handler and player guide with route guidance.
- Runtime pathfinding, map overlay interaction and actual device gameplay have not been validated. The map is still a terminal-based regional route planner with directional choices and spoken/text guidance, not a fully drawn geographic atlas with roads, transit timetables or turn-by-turn GPS-style pathfinding. No build or tests were run.


## Survival economy and interface consistency pass — 1 January 2027

- Kept NIGHTRIFT focused on survival, exploration and operations rather than turning it into a business simulator. Removed the shop and bank from the purchasable property catalogue; retained the field workshop as a survival-support property type.
- Updated the property screen to show full player ownership and removed the stale 50% creator co-ownership claim. This matches the existing purchase logic, which assigns the property to the purchasing profile and pays no creator revenue share.
- Explained the purpose of NIGHTRIFT Credits in the property and bank screens and player documentation: mission and field-task rewards create the earn loop; property and city access are current spending sinks; bank deposits/withdrawals only transfer existing money.
- Replaced outdated “Nihara Credits” labels in city access messages with “NIGHTRIFT Credits” and moved building-task reward amounts to shared economy constants.
- Clarified that vehicle purchasing is not yet confirmed as a connected currency spending flow. No dealership or business income system was invented in this pass.
- This is a source and copy consistency update. No Godot compilation, Android export or in-engine gameplay test was run. The full HUD flow, property persistence and every currency reward still need device validation.

## Mission catalogue family completion pass — 1 January 2027

- Added six dedicated reusable mission task families: companion care, plant and nursery care, cave exploration, storm safety and shelter checks, community assistance, and field engineering.
- Added mission-title and live-scene recognition so generated operations can select these families instead of falling back to a generic task description.
- Connected all six families to the existing physical-site inspection control and added clear family-specific completion feedback.
- Kept mission generation offline, deterministic per scene and reusable; no hand-authored one-file-per-mission expansion was introduced.
- The change extends the existing mission task system and does not replace authored story missions, combat, rescue, driving, swimming or extraction flows.
- Source wiring is complete, but no Godot compilation, Android export or in-engine play test was run. Confirm the relevant companion, plant, cave, storm, community and engineering world objects during the next user-led gameplay pass. Do not mark these object interactions runtime-certified until checked.

- Added eight action-specific variation choices to each of the six new mission families, so companion, plant, cave, storm, community and engineering tasks receive meaningful family-specific instructions instead of generic fallback wording.

## Offline Survivor and ownership separation — 1 January 2027

- Added a shared GameModePolicy.gd so local/guest mode uses only the standalone Survivor experience; free vehicle activities and other modes are forced back to Survivor mode.
- Restored cached profiles are now explicitly marked as offline until a fresh server sign-in succeeds; cloud save access is cleared during this fallback, so offline play cannot act as an online purchase or save authority.
- Limited local Survivor mode to five newly started missions per local calendar day. The allowance is stored in the device save and resets on the next local date. Online-account play is not subject to this local limit.
- Disabled property purchases, bank deposits/withdrawals, city access fees and city purchases in local/guest mode. Local saves therefore cannot create offline property ownership records that appear to compete with online purchases.
- Removed cash rewards from local Survivor missions. Survival score, experience, levels and achievements remain the progression loop; a currency economy is not required for offline survival.
- Online purchases remain an unfinished area and are not described as server-authoritative or cross-device safe. They still need a shared online ownership ledger and duplicate-purchase validation before the buying interface can be considered complete.
- Source changes were committed on main. No Godot compilation, Android export or in-engine verification was run. The five-mission cap, mode restrictions and purchase guards need a user-led gameplay check.


## Final professional-scope and Supabase audit — 1 January 2027

- Reconciled the one existing account whose verified full name exactly matched the Kuldeep player profile. The account now has the Kuldeep character profile, a normal player-facing badge, and its existing administrator permission retained for account and power management. No password was changed.
- The other reserved character profiles remain unclaimed because the remaining existing accounts do not provide a unique, exact identity match. They were not assigned by guesswork. The account service continues to require an exact reserved username when creating a special character account.
- Removed the player-facing Guardian ownership badge. Reserved profile badges now display the neutral label `Player`; internal administrator/account-manager permissions remain access controls, not public player ranks.
- Reworked the Korba river landmark as a public Hasdeo River Landmark. Removed the queen-owner hierarchy, property price and currency metadata, and owner-only entry rule. The exterior remains a single landmark. Its planned 1,000-floor interior is explicitly disabled until floor streaming and navigation are implemented; it is not advertised as 1,000 playable floors.
- Cash, bank transfers, property buying and currency rewards remain retired from the active game loop. Survival and progression use mission completion, experience, survival points, levels and achievements. Players do not need cash to survive.
- Optional/incomplete systems are not release claims: autonomous assistant activity, full 1,000-floor interior streaming, advanced river-island neighbourhoods, full vehicle model/handling coverage, standalone Battle Royale and free-roam wildlife food interactions remain outside the active release scope until implemented and validated.
- Supabase health and performance checks returned no warning findings. The security audit reported two warnings: leaked-password protection is disabled, and the `pg_net` extension is installed in the public schema. These settings were not changed during this pass.
- Source-level checks and database reads were completed. No Godot compilation, Android export or in-engine/device gameplay test was run, so release readiness remains unverified until those checks pass.

## Scope cleanup — 1 January 2027

- Removed the unfinished 1,000-floor Korba river landmark from active city generation and deleted its non-playable landmark builder. It previously displayed a tower silhouette and ownership-style metadata but explicitly had no playable floors or working interior.
- Kept the existing city districts, ordinary buildings, wilderness, mission flow and supported movement systems intact. This cleanup does not claim that the remaining game has been compiled or runtime-tested.

## Scope cleanup — follow-up

- Removed unused procedural city-archetype, building-template and city-mission-hook catalogues from the active world-expansion helper. These descriptors were not consumed by the gameplay world.
- Stopped attaching the unused world-expansion data bundle to every generated adventure. The active vehicle catalogue and `vehicle_for` helper remain because city gameplay calls them directly.
- Kept online team voice and account access intact; they are connected to active team/account flows and were not treated as dead code.


## Active-system cleanup audit and completion focus — 1 January 2027

- Reviewed the current main scene and active world/gameplay wiring before considering further script removal.
- Confirmed that `ProceduralCityLife`, `ProceduralRanger`, `ProceduralRiverbankEcology`, `ProceduralSurfaceHazards` and `ProceduralBuildingFurnisher` are called by the live `WorldCity` implementation; they are not safe deletion candidates.
- Confirmed that `CinematicBeatDirector` is loaded by `WorldCity` and `CeremonyHall` is created by `Main.gd`; these are also active paths.
- Preserved the active vehicle catalogue and its `vehicle_for` selector. No additional core script was deleted in this audit because the inspected candidates have live call sites; deleting them would remove working world or gameplay behaviour.
- The cleanup phase is therefore paused rather than claiming that every file in the repository has been exhaustively proven unused. Remaining completion work should target known release gaps, not broad feature expansion: verify vehicle catalogue-to-model/handling coverage, resolve the release-critical source issues found during the user's compile/play pass, and keep the unique Hasdeo landmark and retired property-purchase screens out of active gameplay.
- No compile, export, workflow, or runtime test was run in this audit.


## Completion baseline — 1 January 2027

- Current `main` repository tree contains 158 tracked files, including 47 GDScript source files. The combined stored size of those GDScript files is approximately 1.36 MB; this is source-code volume, not a measure of finished or playable features.
- The latest cleanup removed unused city/building/world-pack generation code while retaining the active nine-entry vehicle catalogue and selector. The earlier unique river landmark script was also retired from active generation.
- A focused vehicle-path review confirms that the live world builds vehicle models, boards nearby vehicles, applies movement-speed multipliers, supports exit, and retains workshop repair handling. Vehicle functionality is therefore not just catalogue data or decorative naming.
- Important limitation: repository size and source-file counts cannot tell us the exact proportion of playable game content. Some code is supporting infrastructure, some is active gameplay, and some may still need in-device verification. No defensible percentage can be assigned from file size alone.
- Next completion work is to audit the player-facing gameplay loop and its controls against their actual handlers, then fix only confirmed gaps. No compile, export, workflow, or runtime test was run.


## Field supply shop integration and test-preparation audit — 1 January 2027

- Reduced the purchasable catalogue to four supplies with direct uses in existing gameplay: First Aid Kit, Water Bottle, Food Pack and Repair Kit. Removed decorative or preparation-only catalogue entries whose effects did not feed a verified live gameplay interaction.
- Added a screen-reader-labelled city supply shop to the existing field-inventory flow. Purchases are restricted to the city, cost NIGHTRIFT Credits, respect inventory stack limits, save with the profile and return the credits if the save fails.
- Connected first-aid, hydration and food purchases to the live survival health, thirst and hunger values. Repair Kits are consumed only at the existing city Vehicle Workshop when a nearby vehicle is actually damaged; recovered parts crates remain supported.
- Kept the existing mission reward economy and wallet persistence. No new gameplay mode, world region, mission family or unrelated feature was added.
- Source review confirms the purchase button, purchase handler, inventory save path, city restriction, survival-use handlers and workshop repair path are connected. This is a source-level audit only.
- No Godot compile, Android export, automated workflow or in-engine test was run. Currency display, purchase/save/reload, field item use, workshop repairs, river crossings, jungle movement, city streaming, vehicles and representative missions still require the user's device test before the game can be called release-ready.


### First device test checklist

1. Start a fresh or known save and confirm the wallet balance is displayed correctly.
2. Open Field Inventory, then City Supply Shop. Attempt a purchase outside the city and confirm that no credits are deducted.
3. In the city, buy one of each of the four supplies. Confirm the correct price is deducted and the item appears in Field Inventory.
4. Close and reopen the game. Confirm the wallet and item quantities remain unchanged.
5. Lower health, thirst and hunger through normal gameplay. Use the matching supply and confirm the live survival value changes; try each at full capacity and confirm the item is not consumed.
6. Damage a vehicle, bring it to the city Vehicle Workshop, and use one Repair Kit. Confirm a healthy vehicle does not consume a kit.
7. Test the existing jungle route, riverbank and swimming crossings, city district movement, vehicle boarding/exit, and representative mission completion. Check collisions, blocked paths, screen-reader announcements, audio and mobile performance.

The checklist is a manual verification plan, not a report of tests already passed.


## Reusable city shop stock template — 1 January 2027

- Added the shared NIGHTRIFT city stock template `nightrift_city_stock_1000x1000_v1`: 1,000 deterministic stock slots per supported shop and 1,000 city-seed variants.
- Stock is generated lazily by shop type and slot. The game does not allocate one million records or create unnecessary scene objects; only the requested stock slice is materialised.
- Hospital, clinic and pharmacy stock pools focus on first aid and medical supplies. General shops and markets focus on food, water and field essentials. Workshops and warehouses focus on repair supplies. Fire, police, ranger, transport, fuel, water-treatment and emergency-shelter pools are also defined.
- Expanded existing procedural building inventory pools so the visible shelves and interior stock reflect each building's purpose. The existing mission generator and building types remain in place.
- Added Ranger Bow and Rescue Net Launcher to the existing free jungle ranger-equipment cache choices. No weapons were added to city purchase catalogues; existing city shops remain non-weapon suppliers.
- This is a source-level data/template update. The shop stock generator is available for use by the existing shop flow; it does not yet provide per-building purchase checkout, and the existing global City Supply Shop still uses the four previously purchasable items. No engine build or device test was run.


## NIGHTRIFT credit loop and functional shop stock — 1 January 2027

- Confirmed the jungle-side earning path: completed survival runs award NIGHTRIFT Credits through the existing unique mission-run reward handler. Duplicate run IDs cannot pay twice.
- Connected city building side-mission completion to a credit payout: rescue 220, medical 190, collection 140, recovery/evidence/repair 180, and standard building tasks 120 credits before wallet limits. The payout is saved with the profile and the building mission's completed state prevents repeat claims.
- Updated the reusable 1,000-slot city stock pools so generated shelf entries only use the four catalogue items with working purchase/use handlers: First Aid Kit, Water Bottle, Food Pack and Repair Kit. Unwired placeholder goods such as medical kits, batteries, spare tyres and decorative tools are no longer presented as generated stock.
- The current City Field Supply Shop remains the actual checkout for those four functional items. The generated shelves are still display stock; they do not yet have an individual counter, per-building stock depletion or separate checkout. Do not describe every displayed shelf item as independently purchasable.
- NIGHTRIFT Credits are local profile currency in offline play. Online account saves are backed up, but the economy is not protected by a server-authoritative transaction ledger; do not claim cross-device anti-cheat or globally synchronized shop stock.
- Source changes only. No Godot compilation, Android export or in-device purchase/reward test was run.


## Tactical Supply Store interface — 1 January 2027

- Replaced the plain text purchase list with a compact tactical-store layout: credit balance panel, individual item cards, item descriptions, displayed price and current bag quantity.
- Added clearly labelled BUY 1 and BUY 5 actions. The five-item action is disabled when the current credit balance or inventory stack limit cannot cover the purchase.
- Added a direct SUPPLY STORE entry to the in-game Quick Actions drawer, so players can open the store without navigating through the inventory first. Checkout still correctly rejects purchases outside the city.
- Purchase quantity now flows through the existing purchase handler and save/rollback logic; it does not bypass credit or inventory limits.
- This is an original NIGHTRIFT interface using a tactical action-game visual language, not a copied Call of Duty screen or branding.
- Per-building checkout, persistent shop-specific stock depletion, and individual shelf stock purchase remain separate unfinished work. No Godot compilation, Android export or device test was run.

## My Storage and city-only supply purchasing — 1 January 2027

- Replaced the direct Supply Store shortcut in Quick Actions with **MY STORAGE**. Players can open personal storage from the field to review and use supplies already owned.
- Renamed the inventory screen to **MY STORAGE**, clarified stored quantities and use actions, and kept the city supply store entry inside that screen rather than exposing a one-tap purchase shortcut in Quick Actions.
- The existing purchase handler still rejects purchases outside the city without deducting credits. The store screen now explains that the player must travel to the city before purchasing; this is a city-area restriction, not yet a dedicated physical checkout counter inside a particular shop building.
- Added a player-facing reason to buy: dependable First Aid Kits support recovery after encounters, Water Bottles and Food Packs support survival needs, and Repair Kits restore damaged vehicles at the city workshop. Basic gathering remains a free alternative, so purchases are useful preparation rather than mandatory pay-to-progress.
- NIGHTRIFT Credits continue to be earned through completed jungle survival runs and city building missions. The existing purchase flow deducts credits, adds the selected quantity to personal storage and rolls back the deduction if saving fails.
- Flying and teleport powers remain governed by their existing account, profile and mission-context restrictions. This pass does not grant unrestricted travel powers or claim that they can be used as a general shortcut to the store.
- Source files were re-fetched after the changes. No Godot compilation, Android export or device gameplay test was run.

## Physical city shop interiors and checkout counters — 1 January 2027

- Added the shared `nightrift_city_shop_v2` interior kit with eight deterministic floor-plan variants selected from the building/city seed.
- Routed all supported city supply-shop building types (shop, market, restaurant, bakery, pharmacy, clinic, hospital, workshop, warehouse, fuel station, fire, police, ranger lodge, transport, water treatment and emergency shelter) through the shared shop layout generator.
- Each generated shop layout includes a checkout counter, shelves and customer/display tables; medical buildings receive a medical display, and workshops/warehouses receive a parts table.
- Added visible 3D checkout-counter and table props. The counter has a distinct top terminal so it is recognisable as the point of sale.
- Connected proximity to the physical counter to the existing shop checkout screen. The existing credit deduction, inventory stack limits and save rollback remain the purchase authority.
- The layouts are deterministic variations, not sixteen hand-built city maps. Per-building stock depletion and a unique persisted inventory for each shop are not yet implemented.
- The purchase flow is still not a mandatory mission-loadout gate. A mission-aware supply-cost/reward calculation and a no-softlock earning path remain outstanding. Do not describe mandatory purchases or automatic credit sufficiency as complete.
- Source updates only. No Godot compilation, Android export or in-engine/device test was run.

## Expanded usable city shop catalogue — 1 January 2027

- Expanded the global purchasable catalogue from 4 to 31 distinct items across medical, food, water treatment, vehicle repair, camp, shelter, rescue, communication, lighting, navigation, traversal, storage and field research categories.
- Every catalogue item uses an effect already handled by the existing inventory-use flow; a catalogue check found no unsupported item effects.
- Updated city building stock pools so hospitals, clinics, pharmacies, markets, workshops, ranger lodges, emergency services and other locations show more relevant, varied supplies instead of repeatedly cycling only four items.
- The existing shop screen and My Storage are catalogue-driven, so they now display the expanded item list without adding a separate purchase screen.
- Remaining economy work: mission-specific mandatory loadout checks, cost/reward balancing and a no-softlock recovery route are still not implemented. Per-building persistent stock depletion also remains outstanding.
- No Godot compile, Android export or in-engine/device test was run.


## Mission-aware nearby supply generation — 1 January 2027

- Added an offline deterministic mission supply planner to `scripts/NightriftEconomy.gd`. It infers practical supplies from mission family, action, title and briefing, then creates a compact seeded network of nearby shop records with map positions and on-demand stock.
- The nearest generated shop is guaranteed to carry every supported required item for that mission; surrounding shops receive varied stock from their relevant building pools. The network is bounded to 2–8 shops and does not allocate a huge world-wide item array.
- This is a reusable data-generation layer, not yet a fully rendered city-map feature. `Main.gd`/the live city renderer and shop screen still need to consume the returned network, show its shop markers, and use the per-shop stock for purchases. Existing global shop stock is still not persisted separately per physical store.
- No Godot compilation, Android export or in-engine/device test was run.

## Physical shop checkout integration — 2027-01-01

- Connected the generated stock catalogue to the actual city-building interior checkout path.
- Each supported physical shop now creates a deterministic shelf stock list keyed by its building identity; repeated stock entries are combined into one item quantity.
- The first shop visited during a mission adds the mission supply planner's required items when they are not already on its shelves.
- The checkout lists only the current store's stock, shows available quantities, and disables purchase quantities that exceed the shelf stock.
- Purchases now require the player to be inside a supported physical city shop. A successful purchase decrements that shop's stock; leaving and re-entering the same streamed building keeps the in-session stock record.
- When a shop is empty, the checkout shows an out-of-stock message instead of silently switching back to the global catalogue.
- This stock record is currently session-local; it is not yet persisted across app restarts or synchronized between devices. The separate mission-nearby shop network generator is still not rendered as map markers. No Godot compile, export, or device test was run.

## Final source audit and tactical inventory pass — 2027-01-01

### Store, storage and rescue-tool flow
- Replaced the previously over-broad shop list with 56 active items built from six reusable effect templates: 12 medical supplies, 10 hydration items, 10 food/ration items, 10 vehicle-repair supplies, 8 rescue-tool charge packs and 6 original non-lethal rescue tools.
- Every item referenced by the shop stock pools and mission supply rules now resolves to the active shop catalogue.
- All 56 items appear in at least one specialist shop stock pool. Rescue tools are available in matching specialist shops; existing stores receive missing specialist tool stock once without replenishing a tool after it has sold out.
- Unique rescue tools are purchased one at a time, then equipped from the new Field Loadout screen. Each tool has its own safe operating range and restraint strength. Hostile restraint remains mission-authorised; civilians and wildlife are never targets.
- Rescue tool ownership, selection and charges are saved per player profile. Tool pickups, ammo pickups, workshop crafting and use update the saved loadout.
- Legacy items removed from the active shop catalogue are migrated out of old field storage and their recorded catalogue value is returned as NIGHTRIFT Credits.
- Physical shop stock is saved against stable building identities. Purchases first reserve the shelf quantity; failed credit purchases restore the shelf quantity.
- City and endless-district building side-mission stages and completion records are now saved per player profile, so leaving/reloading a building does not reset a hand-off stage or reopen a completed reward.
- One shop per mission run is assigned as the mission-preparation store. Its missing mission essentials are added once and the assignment is saved.
- Added a screen-reader-friendly nearby city shop directory showing up to eight closest supported shops with direction and distance.
- MY STORAGE, FIELD LOADOUT, NEARBY SHOPS and the physical checkout now have separate roles. The checkout shows category, price, owned quantity, current shelf quantity and quantity-specific purchase availability. The 56-item catalogue is not a display-only list: medical, hydration, food, repair, charge-pack and rescue-tool actions are connected to gameplay.

### Mission and vehicle source audit
- Current mission theme catalogue: 270 standard themes plus 25 tactical themes (295 total).
- Lazy deterministic scenario generation: 32 reusable scenario templates (24 wilderness and 8 city) with 2,500 variants per template, for 80,000 scenario variants. These are generated combinations, not 80,000 separately stored mission files.
- The shared task library contains 37 task templates and reports a theoretical 16,384,000 combinations across its task variation pools.
- Mission supply selection now reads the live scene's mission run ID, action, title, objective and briefing text, rather than relying only on generic type fields.
- The city vehicle yard already contains 15 distinct vehicles; the reusable vehicle library contains 9 templates. Added the missing pickup-truck movement-speed mapping found during the audit.
- City shop and vehicle work remain offline-capable; no network dependency was added.

### Verification limits and remaining work
- Static cross-file checks confirmed that all current shop stock-pool item IDs and mission-supply item IDs exist in the active catalogue; all retired legacy catalogue IDs have a refund mapping; all six rescue tools have shop stock sources; and the new HUD signals are connected to Main.
- Static checks are not a substitute for opening the project in Godot. No Godot parse/import, build/export, mobile run, touch test, TalkBack test, save/reload test or mission playthrough was performed in this pass.
- The nearby shop directory currently provides spoken/text direction and distance, not rendered 3D map pins or turn-by-turn path guidance.
- Final release readiness still requires a Godot run on the target Android device to confirm scene loading, UI layout, shop purchase rollback, profile switching, mission progression, vehicle boarding/handling, and screen-reader navigation. Do not mark the game fully runtime-verified until that check is completed.
