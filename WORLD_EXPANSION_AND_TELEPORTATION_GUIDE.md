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
