# NIGHTRIFT — Game Development Completion Status

**Current stage:** Feature development complete; awaiting the first user-led test pass.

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
