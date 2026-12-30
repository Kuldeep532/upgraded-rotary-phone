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

`ProceduralCityDistrict.build(parent, seed, radius)` remains the convenience method for creating a complete small district. Its default radius of 3 creates 7 × 7 blocks with 4 buildings per block: 196 buildings.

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
