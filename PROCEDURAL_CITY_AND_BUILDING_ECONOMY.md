# Procedural City and Building Economy

## Purpose

Buildings are generated from reusable building types and world coordinates. No individual building or inventory list needs to be authored by hand.

## Building generation

- `ProceduralBuildingSystem` creates the reusable exterior and interior layout.
- Building purpose selects the stock family: home, shop, medical, office, garage or school.
- Every building receives a compact inventory record containing item names, quantities, category and total units.
- Inventory is data, not a separate 3D object for every item. This keeps large worlds practical on mobile devices.
- The generated inventory is included in the building dictionary returned to the city system.

Each building receives 5–9 stock entries, plus up to 3 entries for additional floors. Quantity per entry is 1–8 multiplied by the building floor count. Item choices and quantities are generated using the building's seeded random generator.

## Coordinate-based city layout

`ProceduralCityDistrict.building_record(seed, block_x, block_z, quadrant_x, quadrant_z)` calculates one building from its grid coordinates. It returns its position, dimensions, type and generation seed.

The same world seed and coordinates reproduce the same building. Generating a different cell does not depend on how many other cells were generated first.

`ProceduralCityDistrict.build(parent, seed, radius)` creates a deterministic city area. Its default radius of 1 creates 3 × 3 blocks with 4 buildings per block: 36 buildings. A radius of 3 can still generate 196 buildings when a larger static district is explicitly required.

## Scaling to very large worlds

Do not create a million 3D buildings at once. Use the coordinate record function to address any building, and create only the nearby district/chunks needed for the current play area. Keep distant buildings as coordinate-derived records and create their 3D representation when the player approaches. Remove or reuse distant visual nodes when they leave the active area.

Inventory records should remain compact and should be created when a building becomes relevant. Do not create a 3D mesh for every item in stock. A future pickup or shop interaction can instantiate only the selected item or show its inventory entry.

## Current scope and limitations

This change adds deterministic coordinate-based building records and generated stock data. It does not yet add a full city streaming/unloading manager, shop purchase economy, physical item pickups, or a million prebuilt buildings. The existing city scene still creates its configured district when the city is built. Those systems should be added as separate stages rather than loading the entire world into memory.

## Mobile performance rule

Only nearby buildings, their collision records and the currently needed interactive inventory should be active. Distant world content should remain data until needed.

## Low-end phone streaming improvement

Endless-region creation is now queued in `WorldCity.gd`. When the player enters a new region, missing nearby regions are queued instead of all being constructed immediately in the same movement update. The world creates at most one queued region per frame and skips requests that are no longer inside the active radius. This reduces sudden frame-time spikes at region boundaries.

This is a pacing improvement, not a guarantee that every phone will maintain a particular frame rate. A single region can still be expensive, especially a city region with procedural buildings. The active radius remains controlled by `EndlessWorldDirector.ACTIVE_RADIUS`; reducing it further would reduce memory use but could expose unloaded scenery during fast travel, so it has not been changed here.

No imported sketch assets or image-based world objects were introduced. The world remains code-generated.

## Code-built building stock props

`scripts/ProceduralInventoryProps.gd` adds low-poly, code-generated visual forms for common building stock: bottles, food crates and packets, medicine and first-aid boxes, chairs, tables, beds and stretchers, cupboards and books, tyres, batteries, lamps, cloth bundles, and tool or equipment cases.

Generated inventory entries now include a stable `visual_id` alongside the item name and quantity. The prop helper can create a small display for a building that is currently being visited. It is deliberately capped at six displayed entries per call. Do not instantiate stock props for every building in the city: thousands of buildings should retain compact inventory data, while only the active interior creates visible props. This avoids turning the inventory system into thousands of extra mesh nodes on low-memory phones.

The prop helper is a reusable building block; it is not yet connected to a general enter-any-building interaction or a pickup/shop system. The existing Ranger Station interaction remains separate.


## Shared procedural world-object generation

`scripts/ProceduralWorldObjectGenerator.gd` now builds repeated forest and terrain details from a seeded region profile. It can create tree trunks and crowns, bushes, rocks, fallen logs and mushrooms with varied sizes and placements. The biome profile changes the mix for jungle, bamboo grove, autumn forest, night forest, riverside, lakeside, mountain and meadow regions.

Repeated objects are grouped into a small number of `MultiMeshInstance3D` batches instead of creating one scene node for every tree, rock or plant. `WorldCity._build_endless_chunk()` now uses this generator for its common trees and rocks. Existing special scenery such as palms, bamboo, flowers, ruins, crystals, fish and forest food remains in its existing region-specific code.

The building side continues to generate its own purpose-based stock records through `ProceduralBuildingSystem.generate_inventory()`. These records can describe thousands of building contents without requiring every item to exist as a 3D node. The two systems therefore use the same rule: generate compact data for the whole world, and render only repeated scenery in batches or selected interactive objects when needed.

This is a first integration step, not a claim that every inventory item is already visible or collectible. General building entry, stock pickup/shop interaction, and additional underwater animal behaviour remain separate work. No third-party model pack was copied into the project.

Godot's MultiMesh approach is intended for large numbers of repeated meshes and reduces per-object draw overhead. It does not provide individual per-instance frustum culling, so batches should remain local to a streamed region rather than span the entire endless world. See the [Godot MultiMesh performance guide](https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html).


## City buildings now have playable purposes

Every generated district building now receives a deterministic side-mission record based on its building type. Homes and apartments can contain a resident to evacuate or an emergency radio to recover; hotels provide guest evacuation or first-aid recovery; shops and markets provide food and water supply pickups; hospitals provide medical supply or patient-transfer tasks; police stations provide dispatch-log or radio recovery; fire stations provide equipment recovery; schools provide student evacuation or first-aid pickup; workshops provide repair-tool recovery; transport buildings provide battery recovery; and community centres provide water distribution.

The city no longer creates the extra row of 17 buildings along the central road because those buildings overlapped the district and added no unique mission role. The city now renders only the nearby 3 × 3 block area (36 buildings) and regenerates the district as the player travels. Each block is deterministic, so the same coordinates reproduce the same building and mission. The Ranger Station and Vehicle Workshop remain because they provide distinct services: mission briefing, rest, first aid, supplies and ammunition preparation at the Ranger Station, plus vehicle repair at the workshop.

Every normal generated building now returns its entrance position, dimensions, inventory and side-mission data. The player can approach the entrance, enter the building, inspect its room-specific furniture and stock props, then complete its marked objective. Rescue missions have two steps: make contact with the waiting person, then escort them back to the front entrance and confirm the safe hand-off. Collect, evidence, medical, recovery and repair tasks are completed at their marked object. Rewards and in-progress rescue hand-offs are recorded by stable building identity while the city visit is active, so leaving a streamed block and returning does not reset a completed task.

## Interior detail and mobile memory

Detailed room furniture is no longer created for all 196 buildings during city generation. Distant buildings keep their exterior and compact inventory/mission records. When the player enters one building, its interior is created with a limited stock display and a small type-specific furniture set. The active interior is freed when the player leaves. Home, apartment and hotel interiors include sofa, bed, cupboard and kitchen counter; hospitals include beds and stretchers; shops include shelves and crates; schools include desks and books; workshops and fire stations include tools and emergency equipment. Active interiors have a front service area and a rear mission room joined by a wide central doorway.

The building mission controls are announced by name and have screen-reader descriptions. A building's mission cannot be claimed repeatedly after completion. The central Ranger Station remains a special service hub rather than a generic side-mission building.

These are code-built, low-poly props. No Call of Duty assets, proprietary models, maps or extracted textures have been copied. The design uses familiar tactical-map principles—readable room roles, cover, interior routes, supply points and objectives—without copying protected content.


## City district streaming

The main city scene no longer creates all 196 district buildings at once. It creates a 3 × 3 block window around the player's current block, containing 36 buildings, and shifts that window as the player travels. Old district visuals are released and their collision/entrance records are replaced. The coordinate-based building identity keeps the same type, inventory and side mission when the player returns to a block. Completed tasks and rescue hand-offs are retained in a compact in-memory record for the current city visit.

This is a mobile-friendly first streaming layer. It avoids rendering hundreds of buildings at once, while still allowing the city to extend through deterministic block coordinates. The Ranger Station and Vehicle Workshop remain fixed service locations.

City movement now uses open-street navigation instead of the narrow forest trail bounds. The player can explore the city area, while building walls block direct movement through structures and the entrance area remains accessible. Indoor movement is clamped to the dimensions of the currently active building so the player stays inside its room layout.

The same enterable-building and mission system also applies to city regions generated inside Endless Adventure. Each streamed city region registers its generated buildings with the shared entrance/action system and gives each building a stable region-based identity. When a city region unloads, its building entrances and collision records are removed with it. Completed tasks remain in the current adventure's compact mission-state cache, so a returning region does not reset rewards or rescue/delivery progress.
The main city play area is bounded to a 7 × 7 block district (196 possible building locations). Only 3 × 3 blocks (36 buildings) are rendered around the player at once; moving through the district replaces the active window. This keeps the complete city explorable without keeping all 196 building interiors or exteriors loaded simultaneously.
Active interior furniture now blocks walking paths instead of acting only as decoration. This gives the rooms usable cover and requires the player to navigate around sofas, beds, shelves and cabinets to reach the mission room. The central doorway remains clear. The active interior's furniture collision records are released when the player exits.
The Ranger Station mission board now reports how many unfinished building side missions are present in the currently loaded city area. It continues to display the main field-operation objective separately.
