# NIGHTRIFT — Release Asset Selection

This note records asset choices for the existing release work. It does not start a new feature branch or change the story.

## Existing assets already in this repository

| Asset | Repository size | Current use / status |
|---|---:|---|
| `assets/Sketch/GravelRallyTrees/scene.bin` | 31.22 MB | Already loaded by `scripts/WorldCity.gd`; seasonal tree variants are used by world generation. |
| `assets/Sketch/low_poly_terrain_pack____750_modular_assets.zip` | 16.60 MB | Archive present. Do not extract into release scenes until its included licence and model formats have been reviewed. |
| `assets/Sketch/low-poly-big-old-tree-3d-model-free.zip` | 11.08 MB | Archive present. Source listing is CC Attribution; preserve attribution and inspect the archive's exact licence before use. |
| `assets/Sketch/20_NPC_Characters_Pack_-_Lowpoly.usdz` | 9.61 MB | USDZ archive/model. Do not assume Godot 4.8 imports it directly; convert to GLB/glTF and verify rig/materials before gameplay use. |

## Recommended additional packs

These are selected for the current jungle, riverbank, wildlife and rescue environments. The sizes below are the published total model sizes, not a claim that the assets have already been downloaded into this repository.

### 1. Jungle and Rainforest Animals — priority for wildlife missions

- Pack: https://3dassets.dev/packs/rainforest-and-jungle-fauna
- Published contents: 40 GLB models, 9.8 MB total.
- Licence: CC0 1.0 Universal.
- Useful for: animal sightings, habitat observation, wildlife rescue scenes and more varied forest encounters.
- Integration note: models are static scenery/creatures; animations, navigation, hit reactions and mission interaction still need gameplay code.

### 2. Swamp and Mangrove — priority for river and wetland scenes

- Pack: https://3dassets.dev/packs/swamp-and-mangrove
- Published contents: 76 GLB models, 7.3 MB total.
- Licence: CC0 1.0 Universal.
- Useful for: muddy banks, roots, wetland plants, mangrove clusters and river-side visual variety.
- Integration note: the pack explicitly does not provide animated water or plant simulation. Keep the game's existing water shader, current foam, waterfall mist and swim-stroke ripples.

### 3. Enchanted Wilds — optional visual upgrade

- Pack: https://ritzman99.itch.io/enchanted-wilds-free-forest
- Published contents: 12 textured GLB props, 16 MB.
- Licence: finished-game use and modification are allowed; standalone asset redistribution/resale is not allowed. Credit is optional.
- Compatibility note: the supplied example is reported as verified in Godot 4.6.3 Compatibility; this is not proof of Godot 4.8 Android performance.
- Do not copy its standalone model archive into this public repository unless the asset owner confirms that this distribution method is allowed. Prefer packaging it only as part of a permitted finished-game build.

## Important release boundary

- Asset packs improve appearance and provide scene props. They do not automatically implement running, driving, swimming, rescuing, repairing, delivery, construction, enemy behaviour, vehicle physics, collisions, navigation, animation or mission completion.
- Keep mission completion tied to actual player actions and checkpoints. A model appearing in a scene must never count as completing its mission.
- The existing river shader and procedural water effects remain the fallback; no external water pack is required for the current river logic.
- Before adding any downloaded model to the public repository, keep its original licence/attribution file and confirm that redistribution in a public source repository is allowed.
- Keep mobile performance in mind: use only the models needed by a scene, reuse instances, and avoid loading every model in every region.

## Status

This is an asset shortlist and licence-aware integration record. The two CC0 packs above have been identified but are **not yet imported into the project**. No external binary assets were silently copied or claimed as installed. Godot import, Android performance and runtime behaviour still require a manual check in the Godot 4.8 project.


## Direct download list and final character decision

### Download links (GLB / JSON manifest)

1. **Jungle and Rainforest Animals**
   - Full model manifest (individual GLB links and sizes): https://3dassets.dev/api/v1/packs/rainforest-and-jungle-fauna
   - One-file starter scene: https://cdn.3dassets.dev/assets/21700/v1/model.glb
   - Pack page and individual downloads: https://3dassets.dev/packs/rainforest-and-jungle-fauna
   - Published total: 40 models, 9.8 MB; CC0 1.0.

2. **Swamp and Mangrove**
   - Full model manifest (individual GLB links and sizes): https://3dassets.dev/api/v1/packs/swamp-and-mangrove
   - One-file starter scene: https://cdn.3dassets.dev/assets/22670/v1/model.glb
   - Pack page and individual downloads: https://3dassets.dev/packs/swamp-and-mangrove
   - Published total: 76 models, 7.3 MB; CC0 1.0.

3. **Optional forest props — do not include in the first release**
   - Enchanted Wilds: https://ritzman99.itch.io/enchanted-wilds-free-forest
   - Published pack size: 16 MB. Finished-game use is permitted; do not redistribute the standalone asset pack in the public repository.

### Character decision: keep human characters procedural

The project already has `scripts/ProceduralRanger.gd`, which builds human characters from Godot meshes and materials at runtime. It includes character-specific appearance, clothes, face, hair and equipment for the existing named cast and generic civilian/rescue roles. `scripts/WorldCity.gd` creates the player, companion/guardian actors, rescue victims and mission cast from this procedural character system.

**Release decision: do not add another human character pack.** Replacing or mixing in a new model pack now would add import, rig, animation, material, size and identity-matching work, and risks changing established characters. Keep existing named characters and procedural humans; improve them through code.

### Keep the game under the 200 MB target

- Do not download all packs by default. Fetch only selected GLBs from each manifest.
- Start with a small set of wildlife models that are actually used in current wildlife/rescue missions; reuse each model instance/scene where possible.
- For wetland scenery, select only a few bank/root/plant pieces. Keep the current procedural river, water shader, foam, mist and swimming effects; do not add a second water system.
- Avoid the 16 MB optional forest pack for the first release.
- Do not import the complete 750-piece terrain archive until its contents are audited and the release build size is measured.
- GLB is the preferred model format for Godot 4.8. Godot officially supports glTF 2.0 in both .gltf and .glb formats; GLB embeds mesh and textures in one file.
- Keep total release size below 200 MB by checking the exported Android package, not by adding up compressed repository file sizes alone.

### Implementation status

The direct manifests and starter-scene downloads are documented here. They are not yet downloaded or imported into the repository. Human characters do not need a new pack. Asset appearance alone does not supply animation, collision, AI, navigation or mission behaviour.
