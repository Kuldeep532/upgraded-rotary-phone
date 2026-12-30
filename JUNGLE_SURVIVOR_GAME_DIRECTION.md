# Jungle Survivor — Definitive Game Direction

## The identity

**Jungle Survivor is a jungle-first, open-world survival action-adventure.** It is one connected expedition, not separate jungle and city games, and not a Battle Royale.

The player's central role is to explore the wildlands, protect people and wildlife, respond to dangerous incidents, and uncover the mystery behind the signal spreading through the region.

## One world, one mission chain

The world contains connected natural regions: dense jungle, bamboo forest, wetlands, rivers, waterfalls, mountains, caves, islands and remote research areas.

Settlements and city districts remain in the same world as support locations. They exist because the jungle expedition sometimes needs hospitals, rescue teams, transport, emergency supplies, communications, engineering help and safe shelters. They are not a second equal campaign.

The procedural mission schedule follows a clear four-to-one rhythm:
- **4 wildlands operations** focused on jungle, wildlife, rivers, mountains, caves, islands, exploration, survival and hostile outposts.
- **1 settlement-support operation** in a town or city, linked to the same expedition network.
- The next operation returns to the wildlands.

This is a mission-generation balance, not a restriction on free exploration. Players may still visit a city or enter a building whenever the world allows it.

## What the city is for

Every building must serve the expedition or a meaningful side operation. Keep the existing 20 reusable building archetypes and their generated missions.

- Ranger station: briefings, route reports, rest, first aid and field supplies.
- Hospital and rescue centre: patient handover, medical supply delivery and emergency coordination.
- Police station: dispatch records, evidence handover and public-safety support.
- Fire station and workshop: response equipment, repairs and rescue-tool preparation.
- Shops and markets: food, water and emergency supplies.
- School and community centre: shelter support, safe evacuation and essential deliveries.
- Transport hub and rail station: traveller assistance, route support and emergency communications.
- Temple and heritage temple: peaceful care, caretaker support, restoration and protected-record recovery.
- Library and museum: archive protection and recovery of important records.
- Power station: public-route safety reporting and authorised backup-restoration support.
- Homes, apartments and hotels: resident assistance, guest evacuation and emergency radio recovery.

A building without a mission, service, useful resource or story purpose should not be generated as a prominent landmark. Decorative buildings may exist in the distance, but the player should not be sent to an empty building.

## Action and combat identity

Use broad quality principles from Call of Duty and other professional action games: responsive movement, readable controls, clear mission briefings, distinct enemy roles, useful cover, tactical equipment, strong sound cues, meaningful objectives and satisfying mission completion.

Do not copy Call of Duty or Free Fire maps, characters, operators, dialogue, weapon designs, interface artwork or mission sequences.

Combat is one part of the expedition, not the only activity:
- Jungle outpost infiltration and defence.
- Hostile convoy interception and rescue.
- Stolen-supply recovery and evidence collection.
- Hostage and stranded-team rescue.
- Escort and extraction operations.
- Defensive encounters around research stations and ranger facilities.

Use the existing non-graphic, rescue-first rules. Peaceful wildlife, civilians, homes, hospitals and temples are not ordinary combat targets. Missions should reward protecting people, recovering supplies, completing objectives and making sound decisions—not simply defeating enemies.

## Mission structure

Each operation should have a consistent player-facing flow:
1. A short briefing explains why the operation matters.
2. The player receives one primary objective and a clear destination.
3. The route introduces a relevant challenge: terrain, weather, wildlife, a rescue, a locked route, a hostile patrol or a building interaction.
4. The player completes a meaningful action in the world, not just a text choice.
5. The player secures the person, evidence, equipment or location and returns it to the correct handover point.
6. The game confirms the result, records progress and points toward the next operation.

Optional discoveries, wildlife observations, caches and building side missions remain optional. They must never obscure the primary objective.

### Tactical operation set-pieces

- One of every four wildlands operations is a tactical set-piece; the four-to-one wildlands/settlement schedule remains unchanged.
- Tactical operations use a clear briefing, a preparation and approach phase, a real hostile encounter, an objective-security phase and a safe extraction.
- Mission goals vary by operation: rescue detained volunteers, stop an intercepted supply convoy, secure a silent ranger outpost, clear a blocked rescue crossing, or recover essential stolen supplies.
- The player can choose a quiet coordinated approach or a direct ranger response where the mission supports both. The required objective stays fixed; the route and approach are the player's choice.
- The real combat gate is completed through the existing in-world ranger encounter. A dialogue choice alone cannot mark the encounter complete.
- Combat remains non-graphic and defensive: hostile attackers may be restrained, while civilians, companions and wildlife are never targets. A mission is not complete until the safe hand-off/extraction is confirmed.
- These are original Guardian operations, not copied Call of Duty or Free Fire missions, maps, characters, dialogue or interface elements.

## Keep, connect and avoid

**Keep:** all existing jungle biomes, water areas, animals, companions, vehicles, abilities, city districts, building types, interiors, authored story content, team play and accessibility features.

**Connect:** settlement missions to the same expedition story; building missions to the building's real purpose; hostile encounters to a clear mission objective; optional exploration to rewards and discoveries.

**Avoid:** a separate City Campaign, a separate Jungle Campaign, an extra Battle Royale mode, random mode switching, empty buildings, unrelated errands, repetitive collect-only missions, and a main menu that makes players choose between competing world identities.

## Release quality rules

- The normal gameplay interface remains the default.
- The built-in Screen Reader Mode stays optional and off by default; Android TalkBack remains under the player's control.
- Every critical action has a clear label, a visible state and a spoken equivalent where supported.
- Keep controls grouped and predictable; never cover the mission objective with decorative buttons.
- Use one primary objective marker. Secondary activities must be clearly labelled optional.
- Preserve local solo play. Online connection is for invited accounts and team features, not a requirement for basic offline play.
- Keep automatic build and deployment workflows disabled.
- Do not call the game release-ready until the owner completes the Android build and device checks in `RELEASE_TEST_CHECKLIST.md`.

## Current implementation facts

- The building catalogue contains 20 archetypes.
- The mission catalogue contains 262 operation themes: 171 wildlands themes and 91 settlement/city themes.
- The catalogue has 144 field variations, giving 37,728 theoretical theme-and-variation pairings before tactical encounter and scene variations. These are generated combinations, not 37,728 separately authored levels.
- The mission scheduler now selects four wildlands operations for each settlement-support operation.
- Twelve additional wildlands themes have been added to the catalogue.
- Source changes have not been compiled or tested on an Android device. The release checklist remains mandatory.
