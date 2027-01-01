# NIGHTRIFT — Mission Master Chart

Updated: 1 January 2027 — mission flow continuation

This is the single reference chart for mission-system scope and current verification. It separates implemented source features from work that still needs an actual device/gameplay check.

| Mission area | Current implementation | Completion state | What must still be verified |
|---|---|---|---|
| Mission catalogue | 330 operation themes and 17 tactical encounter templates, as recorded in the player guide | Source content present | Confirm representative mission rotation in-game |
| Reusable scenario generation | 32 scenario templates and a deterministic pool of 80,000 variation slots (60,000 wilderness, 20,000 city) | Source content present | Check variety, wording and repeated missions during long play |
| Automatic task creation | Tasks are regenerated from the live mission scene list; incomplete briefings, objectives, scene IDs, start routes and missing/invalid choice routes are repaired before task creation | Source logic updated | Confirm representative generated tasks and repaired fallback routes in-game |
| Mission-to-task mapping | Every normalized scene receives one generated task and one scene-map entry; supported gameplay actions are bound automatically and other stages use the physical-site decision/extraction flow | Source logic updated | Inspect mapping results across each mission family and verify action names against live controls |
| Physical movement | Walk/run travel, vehicle travel, swimming, flight and authorised teleport are represented by task templates and movement requirements | Partly integrated | Confirm each action is physically performed and cannot be skipped by tapping a mission choice |
| Rescue and evacuation | Rescue, river rescue, evacuation, extraction and hand-off templates are present | Partly integrated | Confirm rescue interaction, passenger accounting and safe hand-off in live gameplay |
| Combat and stealth | Combat, hostile encounters, stealth, chase and interception templates are present | Source content present | Confirm encounter spawn, objective completion and fail/quit behaviour |
| Vehicle and boat operations | Vehicle, motorcycle, race, boat and island extraction templates are present | Partly integrated | Confirm vehicle availability, driving/steering, checkpoints, docking and exit |
| Water and island operations | Supervised swimming, water rescue, island survival and island extraction templates are present | Partly integrated | Confirm safe entry/exit, island stay rules and a real extraction route |
| Exploration and field work | Search, wildlife observation, survey, puzzle, parkour, repair, construction and delivery templates are present | Source content present | Confirm required world objects and interactions spawn for each task |
| Mission rewards | Completed operations and building field tasks can award NIGHTRIFT Credits and progress | Source logic present | Check reward amounts, repeat claims and save persistence |
| Final extraction task | The final extraction stage is appended to the live mission scene list and generated-task list, receives a scene-map entry and audit counts, and requires inspection at the physical extraction site before hand-off | Source logic updated | Confirm the extraction marker appears and the inspect/hand-off sequence completes in-game |
| Mission interface | Operation header, stage progress, objective, route/map, contextual actions and extraction status are described by a shared interface blueprint | Blueprint present | Check mobile layout, screen-reader order and live HUD updates |
| Save and resume | Restored mission scenes pass through the same scene-repair and task-regeneration path as new missions | Source logic updated | Test pause, quit, reload and interrupted-operation recovery |
| Island Survival Mode | Island task templates exist | Not a complete standalone mode | A dedicated mode entry, match lifecycle, island lock-in, timer and extraction/quit rules are still required |
| Final gameplay validation | No compilation or in-engine play test was run during this source pass | Not verified | User-led Android build and representative mission playthroughs |

## Gameplay action gate correction

Mission stages now hard-gate only on action identifiers that the gameplay controller actually reports: attack/fire, sprint, flight, teleport, vehicle, swim, rescue, service, delivery, inspect, eat, drink, rest and jump. Walking, climbing, boarding and docking remain movement or contextual interaction requirements; they are not falsely treated as standalone completed actions unless the live scene confirms the required travel or interaction.

This prevents a mission stage from waiting forever for an action name that the gameplay controller never sends. It does not make an unsupported mechanic playable by itself.

## Mission completion rule

A mission choice is not a mission completion shortcut. The player must reach the required location, perform the applicable field action or contextual interaction, follow the next objective and complete any required extraction or hand-off. The final extraction is itself a generated task and requires a real inspection at the extraction site before the hand-off choice is accepted. Optional challenges may be skipped only where the mission marks them optional.

## Verification note

The chart describes source-level implementation and known gaps. No Godot compilation, Android export, live mission run, vehicle physics check or screen-reader gameplay test was performed for this update. Do not interpret a source-present item as runtime-certified.


## Mission scene completion pass — 1 January 2027

The mission task library now normalizes each generated operation before building its task list. It repairs missing or duplicate scene IDs, missing briefing/objective text, missing or invalid choice routes, and an invalid start-scene reference. A repaired stage receives a safe sequential continuation choice rather than leaving the operation stranded. The task-generation audit now carries the scene-repair record so source-level coverage can be inspected alongside the generated task count.

Checkpoint restoration also regenerates tasks through the same normalization path, so a saved operation is not dependent on an older incomplete task map. Existing authored routes and valid choices are retained; repaired fallback choices still require the player to reach the mission site and use the normal mission interaction flow.

This is a source-level completion improvement only. No Godot compile, Android build or live gameplay test was run.


## Mission route continuity pass — 1 January 2027

Every normalized non-final mission stage now receives a sequential continuation route when its authored choices do not include the next stage. Existing valid branches are preserved; the continuation route is added as a safe fallback so later stages cannot become unreachable solely because a generated choice list omitted its forward link. The repair audit records the number of sequential links and whether every non-final stage has a forward route.

This is source-level route coverage, not a claim that every mission has been executed in Godot. Runtime movement, action completion, physical extraction and Android play still require the user's manual gameplay verification.


## Supply pickup task connection — 1 January 2027

Supply collection is now a first-class generated mission action. Mission task generation recognizes explicit supply-crate collection objectives and pickup action aliases, binds them to the live Collect control, and records them as action-bound tasks rather than leaving them as generic mission-flow stages. The mission controller also gives a clear completion message after a successful pickup action. Delivery remains a separate task: collecting cargo does not complete the later destination hand-off.

This is a source-level task/action connection. It does not certify that every authored supply objective has a matching crate placed in every generated world; in-engine mission play remains necessary for that check.

## Reusable field-mission family integration — 1 January 2027

The shared mission task library now has dedicated reusable task templates for six previously broad or under-specified families: companion care, plant and nursery care, cave exploration, storm safety, community assistance and field engineering. Mission titles and live scene briefings can resolve into these families, and generated tasks retain the same per-scene variation profile and automatic scene-to-task mapping as the existing catalogue.

These six families are connected to the existing physical-site inspection action. The live inspection handler accepts each family, and the mission controller supplies a family-specific completion announcement. This uses the existing world interaction and mission marker rather than inventing new controls or claiming unsupported mechanics.

Source-level wiring is complete. It has not been compiled or exercised in Godot; actual world props, companion responses, plant interactions, cave routes, storm shelters and engineering objects still need representative in-game verification. No Android build or screen-reader gameplay test was run.
