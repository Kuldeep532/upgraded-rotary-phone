# World Expansion, Player Profile and Teleportation

## Profile access

- Guest players can open Profile, but see only Settings, Privacy Policy and Terms and Conditions. Login is inside Settings.
- Invited online players see their account name and character details, Edit Profile, editable introduction, achievements, companion details, Followers, Following, Settings, Privacy Policy, Terms and Conditions and Contact.
- Followers and Following are separate tabs. Following lists accounts the player follows; Followers lists accounts following the player.
- Adding a connection is a follow action. A follow is not automatically mutual.

## Player ceremony flow

The ceremony is an optional in-game social feature, not a legal or real-world marriage.

1. Both players sign in with invited accounts.
2. Each player adds the other through Profile > Player Connections.
3. One player opens Ceremony Hall and enters the other player's exact username.
4. Send Wedding Proposal.
5. The receiving player opens the invitation and accepts or declines.
6. Once accepted, either player can schedule/start the ceremony.
7. The couple completes the seven ceremony stages together.
8. The ceremony is marked complete and invited players can send blessings.

The ceremony is deliberately kept separate from ordinary profile information and does not affect solo progression, powers or access to the main story.

## World and city progression

The game still begins in the forest. The existing procedural world already includes a city setting and a compact procedural skyline. City missions should unlock after the opening forest journey, rather than replacing the jungle start.

Planned named regions for the world atlas (real-world inspiration, not claims that every named place is already a playable, geographically accurate map):

### Chhattisgarh forest regions
- Achanakmar Wildlife Sanctuary
- Barnawapara Wildlife Sanctuary
- Udanti-Sitanadi Tiger Reserve
- Indravati National Park
- Kanger Valley National Park
- Guru Ghasidas National Park
- Tamor Pingla Wildlife Sanctuary
- Semarsot Wildlife Sanctuary
- Badalkhol Wildlife Sanctuary
- Bhoramdev Wildlife Sanctuary

### Other Indian forest regions
- Jim Corbett National Park
- Kaziranga National Park
- Sundarbans National Park
- Kanha National Park
- Bandhavgarh National Park
- Ranthambore National Park
- Gir National Park
- Periyar National Park
- Silent Valley National Park
- Nagarhole National Park
- Bandipur National Park
- Similipal National Park
- Great Himalayan National Park
- Dudhwa National Park
- Namdapha National Park

### City hubs
- Korba
- Raipur
- Bilaspur
- Jagdalpur
- Bhopal
- Nagpur
- Mumbai
- Delhi
- Bengaluru
- Kolkata
- Hyderabad
- Chennai

City names are region labels for future procedural hubs; they are not a claim that all cities have fully authored playable districts yet. A city hub needs roads, blocks, interiors or accessible public spaces, traffic, residents, rescue services, safe zones and city-specific missions.

## Teleportation rules

Teleportation must not become unrestricted fast travel. It should be an earned, deliberate ability with a destination list:

- Only discovered and unlocked destinations appear as selectable cards.
- The first card is the current marked rescue beacon / safe crossing.
- Each successful exploration milestone reveals the next destination card.
- Locked cards announce the exact unlock requirement.
- A destination must be in the same discovered region or connected by a known guardian beacon route.
- No teleport into unknown terrain, inside buildings, into water, into hostile zones, or beyond active team objectives.
- A destination requires sufficient guardian energy and has a cooldown.
- The player hears the destination name, region, safety status and energy cost before confirming.
- Teleport Back remains a separate return-to-origin action.
- The game never silently chooses an unknown destination.

The current Guardian Teleport implementation is still a marked-crossing / safe mission landing ability, not a full destination-card travel system. The destination catalogue and UI must be connected to the world travel controller before this feature can be called complete.

## Temple

A peaceful temple should be a discoverable safe hub, not a combat arena. It should include a quiet courtyard, shrine, bell, diya lighting, seating for reflection, and optional devotional ambience. No forced prayer, no mandatory text, and no interruption of the player's mission. Temple visits can unlock a calm/rest checkpoint and a small exploration achievement.

## Release honesty

The profile navigation and follower tabs have been revised in source. The existing city scene generator is present. A complete destination-card teleport interface, fully explorable named city districts and the temple hub are not yet implemented; these need further code integration and device verification. No compile or Android test is claimed here.

## World Deployment and Travel System — next implementation target

The next gameplay flow is a tactical deployment experience inspired by the broad mission-selection feel of modern action-adventure games. It must use original layouts, wording, audio and assets; it must not copy another game's interface or presentation.

### Opening location: Guardian Base

- Starting a new game should place the player at a distinctive, safe Guardian Base rather than directly inside an active mission.
- The base is a real 3D location in the game world, not a menu background.
- It should include a visible landing area, a world-map terminal or beacon, a flight take-off point and clear paths to optional exploration.
- The base is the return point for non-mission travel. Starting or resuming an active story mission must preserve its current mission state.

### Deployment choices

From the base, the player can:
1. Open World Map and choose a discovered destination.
2. Take off and fly toward a visible destination when flight is available to the selected profile.
3. Open Mission Board and choose an available mission. Locked missions remain visible with their exact unlock requirements.

The player should be able to choose a forest/jungle operation or a city operation before deployment. The jungle opening and existing story order must remain intact; this new flow must not replace or rewrite the opening story.

### World Map and destination list

- The World Map opens from a clearly named TELEPORT / WORLD MAP action.
- Provide both a visual map and an ordered, searchable destination list. The list is the complete accessible alternative to map navigation.
- Search should match destination, city, region and landmark names.
- Selecting a destination opens a detail view with its region, environment, availability, discovery state and travel method.
- A destination is selectable only when it is discovered and unlocked. Locked destinations remain visible and state the requirement in plain language.
- Do not label a procedural city hub as a geographically accurate real-world city. Named city hubs are themed playable districts until their individual layouts and local details have been authored.
- Initial named hub catalogue: Korba, Raipur, Bilaspur, Jagdalpur, Bhopal, Nagpur, Mumbai, Delhi, Bengaluru, Kolkata, Hyderabad and Chennai.
- Forest catalogue should include the existing Chhattisgarh and Indian forest regions already listed in this guide. Additional named locations can appear as future unlocks.

### Teleportation and flight safety

- Destination teleportation is a separate travel mode from the existing mission-rescue teleport.
- Keep the existing rescue teleport and Teleport Back behavior for mission-critical crossings.
- World travel must never silently select a destination, place the player inside geometry, in water, inside a building, or inside an active hostile encounter.
- Show a confirmation step before travel and announce the selected destination and landing area.
- Save the current safe-base return point before travel. Do not overwrite a mission's own return point.
- Do not permit world travel during an active team objective unless the team leader ends or changes the shared operation.
- Flight is an optional physical travel route, not a requirement. It should use the existing flight ability and land at a safe, authored landing area.
- If a location is locked, undiscovered, unavailable or unsafe, explain why and keep the player in the current location.

### Mission progression and clarity

- The Mission Board should separate Jungle, City, Special Operations and Exploration.
- Show a short objective, location, difficulty, reward and unlock condition for each mission.
- Keep advanced city operations locked until their prerequisite missions are complete. Completing a prerequisite should unlock the next operation and announce it once.
- Do not show every mission as immediately selectable. The list should communicate the next sensible step and prevent players from being overwhelmed.
- Travel destinations and mission availability are separate: discovering a city does not automatically unlock every mission in that city.

### Accessibility and usability

- All destinations must be available as ordinary focusable controls with meaningful spoken names and descriptions.
- Search must have a clear label and a dedicated clear-search action.
- Announce the number of matching destinations, locked status and unlock requirements.
- Provide a consistent Back action and preserve the selected destination when returning from its details.
- The visual map must never be the only way to choose a location. No destination information may depend on color alone.
- Keep the interface readable on mobile screens and compatible with Android TalkBack and the game's built-in screen reader.

### Implementation status

This section records the agreed design target. The existing project has a procedural city scene, a global coordinate atlas and mission-specific rescue teleport. It does not yet contain the complete Guardian Base, searchable destination map, city-by-city authored districts, deployment confirmation flow or destination travel controller. Those items must be implemented and verified in the game before the feature is described as complete. No compilation or device test is claimed by this design update.
