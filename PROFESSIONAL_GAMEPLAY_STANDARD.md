# Professional Gameplay Standard

This document defines the player-facing quality bar for Jungle Survivor. It is an original family adventure, not a Call of Duty clone. It may borrow general action-game patterns such as readable loadouts, tactical equipment, cooldown abilities, role specialisation, objective rewards and configurable controls, but it must retain its own forest setting, characters, story and purpose.

## Mission-based survival identity

- The wildlands are the main campaign. Settlement and city districts are support locations inside the same expedition, not a second equal game. The mission scheduler uses four wildlands operations for every settlement-support operation.

- This is a **mission-based survival adventure**, not a battle-royale game. Do not add shrinking circles, mass player drops, last-player-standing rules, match eliminations, or battle-royale lobby/deployment screens.
- The player enters the world through the existing story, solo operation, team operation or saved exploration flow. A mission briefing explains the location, objective, route, equipment, hazards and team roles before play begins.
- The world is explored on foot, by swimming through approved routes, climbing, vehicles, rescue craft, controlled fictional flight or marked-route teleportation when the mission permits it. Air travel and aircraft activities remain optional world/mission features, never a battle-royale drop.
- Team members join the active shared mission and location. Solo progress and saved exploration remain independent. Mission selection must never erase a saved journey unless the player explicitly chooses a fresh journey.
- Keep action exciting and varied: movement, sprinting, jumping, climbing, swimming, evasive movement, safe landings, web traversal, flight, teleportation, vehicle driving, racing, scanning, equipment use, rescue interactions, defensive restraints and coordinated team actions.
- Actions are objective-led. The player uses them to follow mission instructions, protect people, complete rescue tasks, overcome obstacles and respond to threats. Never turn them into unrestricted harm against civilians, teammates or peaceful wildlife.
- Safety rules are permanent: no player-versus-player injury, civilian targeting, harm to peaceful wildlife or rewards for harassment. Hostile encounters use non-lethal restraint, deterrence, shields, escape and rescue-first outcomes.

## Non-negotiable story and purpose

- Preserve all eight original Canopy Guardian chapters, the two extended story journeys, and Endless Adventure mode.
- Keep the central purpose: protect people, help communities, respect wildlife and choose what is right under pressure.
- Action can be intense, but presentation remains non-graphic. Wildlife is never a target for rewards or attacks. Use distance, cover, warning signals and non-injuring deterrents when an animal becomes dangerous.
- Every major mission should leave the player with a practical lesson about preparation, patience, courage, teamwork, compassion, accountability or learning from mistakes.
- A loss must explain what went wrong and offer a fair way to learn and try again. Do not punish a player with an unwinnable soft lock.

## Professional action-game systems

The following are the target feature set. Existing inventory, weapon, equipment, companion, objective, mission and progression systems should be reused before adding new assets or heavyweight systems.

1. **Role-based loadouts:** save a small number of named equipment presets such as Explorer, Rescue, Ranger Defence and Night Journey. Each preset should show its primary tool, backup tool, utility item and companion support. Keep the list vertical and screen-reader navigable.
2. **Tactical equipment:** limited-use tools should solve different problems—flare or signal marker, rope, first-aid kit, wildlife-safe sound deterrent, scanner and repair kit. Show remaining quantity and a spoken confirmation when used.
3. **Field abilities:** flight, teleport, shields and other advanced powers need clear cooldowns, stamina or energy costs, mission eligibility and landing/arrival checks. No ability should bypass a story choice, a team objective or a lesson the mission is teaching.
4. **Objective-based rewards:** award progress for rescuing people, protecting a convoy, finding supplies, documenting poaching, repairing infrastructure and completing a mission safely. Do not make kills the only path to progression.
5. **Skill progression:** unlock equipment familiarity, navigation, rescue, wildlife knowledge and defensive techniques through use and challenge completion. A level-up must expand options, not make the player invincible.
6. **Mission briefing:** explain the objective, route, equipment, hazards and team roles at the start of each operation. Teach controls through contextual prompts during ordinary play; do not add a separate Training Zone or training mode.
7. **Readable combat flow:** telegraph danger, identify the source and direction, announce cover and escape options, and keep attack, defend, interact and movement controls separated. Never hide a required action behind an unexplained gesture.
8. **Fair difficulty:** vary animal behaviour, weather, visibility, resources, terrain and enemy tactics. Strong wildlife should force observation, distance, environmental awareness and planning. Powers may create an opportunity; the player must still use it wisely.
9. **Consequences with recovery:** mistakes can cost time, supplies, health, trust or mission rating. Critical failure should be clear and recoverable through a restart/checkpoint. Do not create random unavoidable death or an endless punishment loop.
10. **Mobile performance:** prefer procedural effects and reuse existing meshes/audio. Stream nearby world regions, cap active actors and effects, and avoid growing the install size for cosmetic variety.

## Professional field team

The procedural world can assign a small specialist crew to each operation: Aanya (Field Medic), Dev (Wildlife Ranger), Rehan (Rescue Pilot), Mira (Wildlife Scientist), Ishaan (Field Engineer) and Tara (Trail Scout). Their expertise should support the objective without replacing the player's decisions or changing the established roles of Kuldeep, Niharika, Kavyanshu, Kavya or Sahadiya.

## Beyond missions

Regions may host optional world activities such as wildlife migration observations, hidden supply caches, weather changes, lost ranger reports, quiet sanctuary discoveries, radio echoes, community camp support and river-marker updates. These are separate from the main mission, can be skipped, and update the player's Achievements when completed. Discoveries reward exploration, not combat. Progress remains saved offline.

## Character rules

- **Kuldeep:** receives controlled Guardian Flight, marked-route Guardian Teleport and Guardian Firecraft. His abilities are advanced tools, not automatic wins.
- **Kavyanshu:** receives the same mission-gated Flight, Teleport and safe Firecraft set, with Daisy remaining his companion.
- **Kavya:** receives the complete advanced hero movement and defensive ability framework, including controlled flight, marked-route teleportation, web movement, awareness, shields and rescue abilities. Her flight and teleport are available in eligible missions. She does not receive Guardian Firecraft, Kuldeep’s private Guardian Aegis bond or Kuldeep’s signature Nexus bond. Arrow remains her companion.
- **Niharika:** remains Kuldeep's exclusive protector and field partner. Her Guardian Aegis is her signature defensive ability. Guardian Firecraft is a shared camp/rescue signal ability for the authorised Kuldeep and Kavyanshu profiles; Niharika may assist Kuldeep as his protector. It is not an attack.
- **Kavyanshu:** retains his distinct specialist hero abilities and Rescue Teleport. Daisy remains his companion and early-warning partner.
- **Kavya:** is an advanced rescue hero with the full movement and defensive framework, including flight and teleportation. Keep her powers balanced by the same stamina, cooldown, safe-landing and mission rules as the other heroes. Do not grant her Guardian Firecraft or Kuldeep-exclusive companion bonds.
- **Sahadiya:** remains a no-superpower solo survivor who relies on preparation, equipment, vehicles, cover and sound decisions.
- **Arrow:** remains Kavya's companion and gives safe-route guidance. Do not transfer ownership or companion identity.

## Power balance rules

- Flight is controlled traversal: it must respect ceiling clearance, weather, stamina/energy, destination safety and landing space. It cannot carry the player through every obstacle.
- Teleport appears only for an approved rescue crossing or blocked route. It targets the safe mission landing point and saves the exact origin. A separate Teleport Back action returns to the saved origin. Safe Route Return is available as a recovery path and never removes health, supplies or score.
- Flight appears only for an elevated mission route and lands at the marked safe platform. Never teleport through a locked story gate, into a hazard, or away from a shared team objective.
- The endless mission cycle must regularly include broken-bridge teleport rescue, high-canopy flight rescue and signal-fire rescue coordination for eligible profiles, while Kavya can use her advanced movement and rescue abilities under the same safe-route rules.
- Guardian Firecraft is a short-lived visual signal fire for a dry, sheltered camp/rescue context. It must not damage people, animals, trees or structures and must be unavailable in dangerous wet/storm locations.
- Powers have meaningful cooldowns. Repeated use should require timing and judgement, not button mashing.
- Strong animals may resist deterrents, change direction, guard territory or force a retreat. Players should win through observation and planning, not by pressing the strongest power repeatedly.

## Accessibility and player-facing language

- Support Android TalkBack and the built-in spoken guide without stealing focus.
- Keep all controls labelled with action and state. Movement should be distinguishable from actions; screen-reader users should have predictable single-tap focus and double-tap activation.
- Keep the main menu to the established three clear choices: Start Game, Play with Team, and Profile & Settings. Start Game enters the available solo journey; Play with Team opens the invited online team flow. Do not add a jungle-versus-city mode picker or copy protected game art or branding.
- Keep Mission Guide visible during play. It must state the objective, facing-relative direction, approximate distance, nearby hazards and the next action. After repeated blocked movement, speak a route correction and safely return the player to the mission beacon.
- Offer high contrast, scalable text, reduced motion, independent sound/voice controls, subtitle and narration settings, and left/right audio balance where supported.
- Keep critical mission information available in text as well as audio. Never rely on stereo direction alone.
- Replace internal wording such as “developer”, “debug”, “placeholder”, “not implemented” or raw failure details with a short explanation and a next step that makes sense to a player.
- Examples: “Your ability is recharging. Wait a moment.” “This crossing is not marked for teleport. Follow the trail beacon.” “The storm is too strong to fly safely. Find shelter.”

## Completion and release gate

A feature is not complete because its button exists. Before calling the game complete, each feature must be verified in the actual Android build for:

- correct character ownership and account entitlement;
- correct solo and team restrictions;
- cooldown, cost, success and failure behaviour;
- TalkBack focus, spoken label and activation;
- touch target size and no overlapping controls;
- safe recovery from blocked movement, rivers, cliffs and interrupted animations;
- offline behaviour and saved progress;
- no developer-facing text in player screens;
- acceptable frame rate and memory use on the target phone.

Manual build and device testing remain user-controlled. Do not add automatic GitHub Actions builds or deploy workflows.
