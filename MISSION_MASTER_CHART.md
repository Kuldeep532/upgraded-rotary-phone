# NIGHTRIFT — Mission Master Chart

Updated: 1 January 2027 — mission flow continuation

This is the single reference chart for mission-system scope and current verification. It separates implemented source features from work that still needs an actual device/gameplay check.

| Mission area | Current implementation | Completion state | What must still be verified |
|---|---|---|---|
| Mission catalogue | 330 operation themes and 17 tactical encounter templates, as recorded in the player guide | Source content present | Confirm representative mission rotation in-game |
| Reusable scenario generation | 32 scenario templates and a deterministic pool of 80,000 variation slots (60,000 wilderness, 20,000 city) | Source content present | Check variety, wording and repeated missions during long play |
| Automatic task creation | Tasks are generated from each mission's live scene list; no manual task entry is required | Source logic present | Confirm each generated scene produces the expected HUD task |
| Mission-to-task mapping | Every valid scene receives a generated task and scene mapping; supported actions are linked automatically, other scenes use the mission decision/extraction flow | Source logic present | Inspect mapping results across each mission family |
| Physical movement | Walk/run travel, vehicle travel, swimming, flight and authorised teleport are represented by task templates and movement requirements | Partly integrated | Confirm each action is physically performed and cannot be skipped by tapping a mission choice |
| Rescue and evacuation | Rescue, river rescue, evacuation, extraction and hand-off templates are present | Partly integrated | Confirm rescue interaction, passenger accounting and safe hand-off in live gameplay |
| Combat and stealth | Combat, hostile encounters, stealth, chase and interception templates are present | Source content present | Confirm encounter spawn, objective completion and fail/quit behaviour |
| Vehicle and boat operations | Vehicle, motorcycle, race, boat and island extraction templates are present | Partly integrated | Confirm vehicle availability, driving/steering, checkpoints, docking and exit |
| Water and island operations | Supervised swimming, water rescue, island survival and island extraction templates are present | Partly integrated | Confirm safe entry/exit, island stay rules and a real extraction route |
| Exploration and field work | Search, wildlife observation, survey, puzzle, parkour, repair, construction and delivery templates are present | Source content present | Confirm required world objects and interactions spawn for each task |
| Mission rewards | Completed operations and building field tasks can award NIGHTRIFT Credits and progress | Source logic present | Check reward amounts, repeat claims and save persistence |
| Final extraction task | The final extraction stage is appended to the live mission scene list and generated-task list, receives a scene-map entry and audit counts, and requires inspection at the physical extraction site before hand-off | Source logic updated | Confirm the extraction marker appears and the inspect/hand-off sequence completes in-game |
| Mission interface | Operation header, stage progress, objective, route/map, contextual actions and extraction status are described by a shared interface blueprint | Blueprint present | Check mobile layout, screen-reader order and live HUD updates |
| Save and resume | Mission progress is included in the game save flow | Integration present | Test pause, quit, reload and interrupted-operation recovery |
| Island Survival Mode | Island task templates exist | Not a complete standalone mode | A dedicated mode entry, match lifecycle, island lock-in, timer and extraction/quit rules are still required |
| Final gameplay validation | No compilation or in-engine play test was run during this source pass | Not verified | User-led Android build and representative mission playthroughs |

## Gameplay action gate correction

Mission stages now hard-gate only on action identifiers that the gameplay controller actually reports: attack/fire, sprint, flight, teleport, vehicle, swim, rescue, service, delivery, inspect, eat, drink, rest and jump. Walking, climbing, boarding and docking remain movement or contextual interaction requirements; they are not falsely treated as standalone completed actions unless the live scene confirms the required travel or interaction.

This prevents a mission stage from waiting forever for an action name that the gameplay controller never sends. It does not make an unsupported mechanic playable by itself.

## Mission completion rule

A mission choice is not a mission completion shortcut. The player must reach the required location, perform the applicable field action or contextual interaction, follow the next objective and complete any required extraction or hand-off. The final extraction is itself a generated task and requires a real inspection at the extraction site before the hand-off choice is accepted. Optional challenges may be skipped only where the mission marks them optional.

## Verification note

The chart describes source-level implementation and known gaps. No Godot compilation, Android export, live mission run, vehicle physics check or screen-reader gameplay test was performed for this update. Do not interpret a source-present item as runtime-certified.
