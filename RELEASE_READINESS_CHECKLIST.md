# Jungle Survivor Release Readiness

## Work included in the current building update

- The reusable building catalogue contains 20 archetypes.
- Temple, heritage temple and meditation hall exteriors use a dedicated temple silhouette.
- Temple and meditation interiors now receive purpose-specific furnishings: prayer mats, lamps, a bell, flower offerings and a water pot.
- Libraries, museums, power stations, rescue centres, community centres and rail stations now receive matching interior furniture sets instead of falling through to the generic room layout.
- Existing real-time entry, objective interaction and hand-off flow is reused. Peaceful temple visits do not become combat encounters.
- Temple inventory items now have distinct low-cost 3D props.
- Building detail remains limited to the active interior rather than instantiating every interior at once.

## Source-level stability work completed

- Local saves now keep a previous known-good backup and attempt recovery from it when the primary save is unreadable.
- Completed mission run identifiers are saved locally so a restored checkpoint cannot award the same story or survival completion twice.
- Mission checkpoints now preserve generated extraction scenes and the extraction/action state, avoiding a restart loop or a lost required action after restoring a saved journey.
- These protections have been reviewed in source only. They still require manual Android interruption, resume, save-recovery and reward checks.

## Release gates still requiring device verification

These items must not be described as complete until verified in the actual Android game:

1. Enter and exit each building type repeatedly; confirm the player returns to the correct exterior position.
2. Complete rescue and item-delivery missions, leave and re-enter, and confirm the mission state and reward are not duplicated.
3. Check collisions around furniture, mission props, entrances and hand-off points.
4. Check that multi-floor exteriors do not imply inaccessible upper-floor gameplay. Upper-floor navigation is not confirmed by the current single-room interior flow.
5. Test jungle regions, rivers, waterfalls, swimming, wildlife encounters, combat, vehicles and region transitions on the target phone.
6. Check HUD button placement, normal-mode navigation, TalkBack compatibility and optional in-game Screen Reader Mode.
7. Confirm mission destination titles appear as readable 3D world-space labels above the physical gold marker, with no persistent objective paragraph covering gameplay; spoken guidance must remain available.
8. Confirm 3D story scenes start by default for new players, can be skipped, and respect a player's saved visual/accessibility preference.
9. Audit every player-facing string across the complete repository and remove or replace any Hindi text as requested. A partial search is not proof of a complete audit.
10. Confirm save continuity, no duplicate mission rewards, no soft locks and acceptable memory/frame rate during long play.
11. Run the user's manual Android build and playtest before publishing. No build or device test is performed by this change.

## Campaign identity and mission balance

1. Start the solo journey and confirm the main identity is Jungle Survivor, with the wildlands as the primary campaign.
2. Generate five consecutive procedural operations and confirm the order is four wildlands operations followed by one settlement-support operation.
3. Confirm one of every four wildlands operations becomes a tactical set-piece, without changing the four-to-one world schedule.
4. Check that tactical mission types rotate between rescue, convoy interception, outpost security, blockade clearance and stolen-supply recovery; do not show the same generic cargo objective for every type.
5. Confirm the tactical encounter requires the real in-world hostile encounter action, that civilians and wildlife cannot be targeted, and that the mission only closes after safe extraction.
6. Confirm every tactical catalogue type, including non-hostage rescue and checkpoint clearance, routes into the tactical encounter builder rather than a generic exploration mission.
7. Confirm peaceful wildlife, puppy, companion, drone and civilian rescue missions do not spawn hostile attackers; only explicitly hostile rescue operations enter tactical encounters.
8. Confirm the next operation returns to the wildlands after a city/settlement assignment.
9. Visit a city freely outside a scheduled city mission and confirm exploration remains available.
10. Confirm all 20 building archetypes remain in the catalogue, including temples, heritage temples, meditation halls, libraries, museums, power stations, rescue centres and rail stations.
11. Confirm city buildings support their intended missions and do not appear as empty, mandatory destinations.

## Release status

**Not yet certified release-ready.** Source changes can be reviewed in the pull request, but a release decision requires the device checks above. No automatic build or deployment workflow is introduced.
