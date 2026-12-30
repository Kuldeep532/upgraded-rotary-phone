# The Wildlands — World Map Design

The generated concept image is the visual direction reference for The Wildlands map.

## World map structure
- Seven continent regions: Asia, Europe, Africa, North America, South America, Oceania and Antarctica.
- Ocean regions and global latitude/longitude coordinates.
- India is the initial discovery region.
- Region selection should open a readable detail panel with location, biome, weather, wildlife, water and mission information.
- The map should support both a visual globe/map view and a screen-reader-friendly ordered list of continents and discovered regions.
- Pins must have text labels and accessible descriptions; no information should depend on color alone.
- The map should remain optional and should not replace the existing three main menu choices.

## Implementation status
The WorldAtlas script supplies a global coordinate foundation and approximate continent classification. The in-game World Atlas navigation screen now exposes nearby, national, international and world levels, with continent selection and screen-reader-friendly controls. The generated concept image is not a runtime map asset. Detailed coastlines, country boundaries, city data, roads, live player location, discovered destination markers, route previews and rendered map artwork remain to be implemented. The current UI must not imply that these missing geographic systems are already live.


## Hierarchical map navigation — agreed interaction

The map is entered from a distinct in-world map terminal or safe Guardian Base location. It must not cover the gameplay view with permanent navigation buttons.

Map levels are separate views, not one overloaded screen:
1. **Nearby Area Map** — shows only the current region and its nearby discovered places. To see another region, travel there and open that region's map.
2. **National Map** — shows discovered destinations within the current country (India is the initial national map).
3. **International Map** — opens a continent chooser, then the discovered regions within the selected continent.
4. **World Map** — a global overview; selecting a continent opens its own map.

A player first sees the local map when opening the map terminal. National, international and world views are secondary levels reached through clearly named map navigation. Each level has a focused map canvas and a compact location list; controls sit in a dedicated map-terminal panel or side rail and never obscure the world view.

The map must show the player's current position, safe Guardian Base, discovered safe landing places, mission destinations and locked destinations with plain-language unlock requirements. Local map contents are filtered to the current region. The map is not a teleport shortcut: choosing a location opens its details and travel options; travel requires a separate confirmation and safety check.

Accessibility requirements:
- Every map marker has a spoken name and description.
- Provide a searchable ordered list as an equal alternative to visual map selection.
- Keep Back navigation consistent and announce the current map level and selected region.
- Never use color alone for discovered, locked, unsafe or selected states.

## Story and combat direction

Keep one continuous main adventure narrative rather than eight disconnected story campaigns. The narrative should be delivered through the evolving world, mission briefings, discoveries, recurring characters and major milestones. Procedural missions remain independently playable and do not require linear chapter completion.

Combat remains part of the survival adventure: hostile encounters, defensive actions, rescue under pressure, weapons and non-lethal alternatives can coexist. Do not add Battle Royale rules, shrinking safe zones, last-player-standing rounds or forced player-versus-player elimination.
