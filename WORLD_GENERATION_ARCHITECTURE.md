# Living World Generation and Building Missions

## World scale target

NIGHTRIFT uses a coordinate-generated world, not a finite list of manually authored maps.

- **7 continental regions** are represented by the global atlas data.
- **1,000 city identity seeds** are the initial named-city catalogue target. A city identity is a generated label and regional profile, not a claim that every real-world street or building has been mapped.
- **20 reusable building archetypes** define the initial urban catalogue: homes, apartments, shops, hospitals, police and fire stations, schools, workshops, transport hubs, markets, community centres, hotels, temples, heritage temples, meditation halls, libraries, museums, power stations, rescue centres and rail stations.
- Each streamed city region can create buildings from those archetypes. The world is not capped at 20,000 physical structures; it can generate as many coordinate-addressed structures as the device can stream safely.
- The initial city district keeps a small nearby working set. Distant districts are not kept as fully built 3D scenes.

## No-overlap generation rules

1. Every region and building is derived from a stable world seed and grid coordinates.
2. The same coordinates and seed always produce the same building identity, type and layout.
3. A building ID is its persistent identity. Do not use a display name as an ID because names can repeat.
4. Rebuilding a streamed district must replace the previous district root and its collision entries, not append a second copy.
5. Keep distant building records as compact dictionaries. Create furniture, mission actors and detailed interior props only after the player enters.
6. Keep one active interior at a time. On exit, release its temporary scene nodes and restore the saved exterior position.
7. Store completed mission state by building ID. Reloading a district must restore that state rather than create a second reward.
8. Use bounded nearby-region streaming and release distant scene nodes. Never instantiate the entire world at launch.
9. Procedural variation must use local seeded random generators; do not let one building's generation change the next building's layout.
10. The player-facing result must not expose generation IDs, seeds or internal debug wording.

## Buildings must have a purpose

Jungle Survivor is jungle-first. City districts are support hubs in the same expedition, not a separate equal campaign. The procedural mission scheduler runs four wildlands operations for every settlement-support operation. Free exploration and building entry remain available when the player chooses to visit a city.


Each building archetype has a mission family that matches its function. A building is not considered useful merely because its exterior exists. Building missions should support a wider wildlands operation through rescue, supplies, repairs, communications, evidence handover or safe shelter.

- Homes and apartments: resident assistance, safe evacuation and emergency radio recovery.
- Shops and markets: food, water and emergency supply recovery.
- Hospitals and rescue centres: patient transfer and medical supply delivery.
- Police stations: dispatch records and emergency communications recovery.
- Fire stations and workshops: response equipment and repair tasks.
- Schools: shelter assistance and first-aid supply delivery.
- Transport hubs and rail stations: traveller assistance, battery recovery and route support.
- Community centres and hotels: community supplies and guest evacuation.
- Temples and heritage temples: temple care, caretaker assistance, protected archive recovery and restoration support.
- Meditation halls: community wellness supplies and safe upkeep tasks.
- Libraries and museums: emergency register and preservation record recovery.
- Power stations: emergency backup repair.

## Real-time building visit flow

1. The player approaches a visible entrance.
2. A contextual Enter action appears only when the entrance is close enough.
3. The player enters the interior in the live game world; no separate loading menu or static screenshot is used.
4. The building's own mission and props are created from its saved seed and building record.
5. The player follows the marked objective, performs the task, and carries or escorts the result to the hand-off point.
6. The mission is marked complete against the stable building ID. Re-entering the building shows its completed state and does not pay the reward twice.
7. Exit returns the player to the same exterior position.

Temple visits use the same entry and mission flow as other buildings. Temple-specific exterior architecture and mission records are generated from the reusable temple archetypes. Temple care and heritage missions remain peaceful and do not turn a place of worship into a combat arena.

## Combat and mission balance

Hostile encounters remain separate from ordinary building visits. When a mission explicitly calls for a hostile encounter, the encounter system can create a readable, bounded combat space with clear hostile markers, cover, defensive actions, non-graphic outcomes and a safe completion route. Do not spawn enemies inside peaceful temples, homes, hospitals or civilian areas unless a specific rescue scenario requires a non-graphic evacuation threat; the objective must remain protecting people and safely resolving the incident.

## Mobile performance

- Keep the active scene limited to nearby streamed regions.
- Reuse meshes and materials for repeated architecture.
- Keep detailed interior furniture and mission characters lazy-loaded.
- Prefer deterministic data records over one permanent node per building.
- Keep a small number of active actors and combat effects.
- Release temporary interior nodes on exit and distant chunk nodes when outside the active radius.
- Manual Android device testing is required for memory, frame rate, entry/exit, collision and save continuity. No automated GitHub build or deployment workflow is introduced.

## Current implementation boundary

The reusable building catalogue now includes 20 archetypes, including temple, heritage temple, and meditation hall. Each archetype has a purpose-specific mission pool and compact inventory profile. Temple exteriors receive an original architectural silhouette, and the existing live building-entry flow can load the building's mission interior.

This does **not** claim that every generated building has been individually inspected, that every real-world city has been mapped, or that every interior has bespoke art. The world remains procedural and bounded by the device's active streaming budget. Combat, temple interactions, visual layout and accessibility still require manual in-game verification before release.
