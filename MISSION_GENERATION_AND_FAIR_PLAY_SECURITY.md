# Mission Generation and Fair-Play Security

## Procedural mission generation

The endless-world campaign uses compact procedural data rather than storing 10,000 separate scene files.

Current source catalogue:
- 262 mission operation categories: 171 wildlands themes and 91 settlement/city themes, including 12 newly added wildlands operations.
- 144 field variation templates.
- 37,728 theoretical base category-and-template pairings (262 × 144).
- The mission scheduler selects four wildlands operations followed by one settlement-support operation. Each category rotates through the field variation catalogue. The theoretical category-and-variation space is 37,728 pairings before tactical encounter and scene variations; generated combinations are not separately authored levels.
- Three distinct action prompts rotate through the action library for each new mission.
- The tactical encounter rotation now contains 17 operation scenarios, including hostage rescue, night-market robbery response, mountain blockade, river-ferry interception, high-rise rescue under hostile fire, island outpost defence and emergency convoy protection. These scenarios use the existing non-graphic, rescue-first encounter system rather than introducing a separate battle mode.
- Hostile field encounters now have three opponents with different restraint requirements: a lookout, an armoured guard and an outpost captain. Close-range restraint and the non-lethal rescue net reduce restraint progress; the mission's combat objective unlocks only after all three are secured. Wildlife deterrence cannot falsely complete a human-hostile objective.
- Every endless expedition uses this catalogue; it no longer randomly switches to a smaller alternate mission builder.
- Existing region, biome, wildlife, weather, landmark and specialist data are combined at runtime. Nearby world chunks are generated as needed and distant chunks are released.

The 37,728 count is the theoretical number of base category-and-template pairings (262 × 144), not separately authored cinematic stories or unique art sets. The invited online campaign currently releases 10,000 missions over 730 days; the larger catalogue provides more combinations for future expansion. Existing scenes, text patterns and assets are reused to keep the mobile download small.

## City and urban mission expansion

City operations are support assignments within the Jungle Survivor expedition, not a separate campaign. The scheduler deliberately limits them to one operation after every four wildlands operations. Players may still explore cities freely outside the mission schedule.

The catalogue includes 91 settlement/city-oriented categories, including hospital coordination, apartment evacuation, metro and railway incidents, airport operations, night-market emergencies, transit accessibility, wildlife rescue near traffic, power-outage response, ambulance-route clearance, animal-shelter deliveries and public-event crowd support.

## High-pressure mission flow

Every generated mission now receives a setting-matched critical incident scene: 12 city incident patterns or 12 wilderness incident patterns. These add a distinct emergency, a concrete objective and three response choices before the main operation continues. The 25 newest mission types also have their own action prompts rather than relying on the generic city-operation prompts. These are story-and-choice challenges; this change does not claim that every incident has a real-time countdown, fully simulated hazard physics or server-verified objectives.

## Niharika Earth global atlas

The procedural world now carries the world name **Niharika Earth**. `WorldAtlas.gd` maps the streaming world grid to global latitude and longitude, wraps longitude around the globe, and classifies broad continental regions. The initial atlas origin is in the India region. Region discovery announces the continent and approximate coordinates.

This is the global coordinate and region-data foundation, not yet a detailed cartographic world-map screen. Coastlines, country borders, cities, roads and a fully rendered globe/map interface still need a dedicated visual atlas layer. The current continent classification uses broad geographic bounds and is intentionally approximate.

## Two-year campaign release schedule

The server-backed `jungle-campaign` service and `game_campaign_progress` table control the 10,000-expedition campaign for invited online accounts:
- The campaign starts on the account's first authenticated campaign request.
- One first mission is available immediately.
- The server releases the remaining catalogue progressively across 730 days, with roughly 13–14 new missions becoming available per day.
- The player can play for as many hours as they want, but cannot begin missions that the server has not released yet.
- Mission starts must follow the server's next-mission order. The server records one active mission per account and requires at least 90 seconds before accepting a completion record.
- If the app closes during a mission, the active mission can be resumed rather than skipping ahead.
- Guest Mode's original eight-story campaign remains separate. The two-year release schedule applies to the invited online Endless/Advanced Adventure campaign.

This makes the campaign take at least 730 days to unlock all 10,000 missions, even if someone plays for many hours on a day. It does not force someone to play every day; missed missions remain available later, so taking breaks can make completion take longer. The server currently verifies mission order, release date, active session and minimum elapsed time, but it does not yet verify every in-world objective or action. A modified client could still falsely report a completed active mission after the minimum wait; full objective validation remains a separate anti-cheat task.


## Online team completion protections now active

The `jungle-team` Edge Function was updated and deployed as version 12:
- Supabase's JWT gateway check is enabled for the team endpoint, and the handler still verifies the signed-in account.
- A completion request must include the mission seed issued by the server when the team mission started.
- A result cannot be submitted in the first 90 seconds after the server recorded the mission start.
- A player cannot submit the same team result twice.
- The server records each player's completion separately. The team is marked finished only after at least two active members have submitted completion.
- The game sends the server-issued seed and explains when it is waiting for teammates.

These checks reduce trivial forged or accidental completion requests. They are not a complete anti-cheat system: the server still does not simulate or verify every movement, objective, choice, combat event, or mission checkpoint. A modified client could still wait out the minimum time and submit a forged completion. Do not describe this as cheat-proof.

## Security boundaries

### Offline play
Offline story and local progress are stored on the player's device. A player who controls their device can modify local files, alter a modified game build, or reset local data. Client-side checks, hidden values and local checksums cannot provide a zero-cheat guarantee. Offline play should remain available, but offline results must not be treated as trusted competitive rankings or server-verified rewards.

### Online play
For stronger fair play, future online mission rewards and advanced unlocks should depend on server-verified mission sessions:
1. The server creates a unique session, seed and expiry for each team mission.
2. The client reports signed-in player actions and milestone checkpoints; the server validates allowed state transitions, order, timing, team membership and mission-specific requirements.
3. The server calculates or validates score and rewards. The client never decides its own trusted score, power grants, ranking or completion.
4. The server rejects replayed, expired, duplicated or out-of-order events and applies per-account rate limits.
5. Suspicious behavior is flagged for review rather than instantly banning a player based on one unusual event.
6. Only the minimum information needed for the current encounter is sent to each player. This reduces information leaks in multiplayer.

A checkpoint protocol still needs server-side rules for each mission type. Simply sending a client-generated success flag is not proof that the player completed the mission.

## What this game should not copy

Call of Duty's PC kernel-level anti-cheat driver is not an appropriate default for this Android-first project. It requires invasive operating-system privileges and is not a practical or privacy-friendly solution for this game. Use authenticated server checks, limited data disclosure, rate limits, replay protection, anomaly review and secure account permissions instead.

## Security audit notes

The current Supabase security advisor also reports:
- Eight public tables have Row Level Security enabled but no direct table policies. Current game services access them through server-side privileged functions; this arrangement must be reviewed before exposing any direct client table access.
- Leaked-password protection is disabled and should be enabled in Supabase Auth settings.
- The `pg_net` extension is installed in the public schema and should be reviewed separately.

These findings are not proof of cheating, but they are relevant account and data-security work. Keep secret/service-role keys on the server only. Never put them in the Android client.

## Honest guarantee

No online or offline game can honestly promise that cheating is impossible. The practical target is to make abuse difficult, limit what a modified client can gain, detect suspicious results, and protect other players from unfair rewards.


## Reusable building mission catalogue

The city building generator now uses 20 deterministic archetypes. The catalogue includes homes, apartments, shops, hospitals, police and fire stations, schools, workshops, transport hubs, markets, community centres, hotels, temples, heritage temples, meditation halls, libraries, museums, power stations, rescue centres and rail stations. Each archetype selects a matching mission family and compact inventory profile. Temple missions are peaceful care, caretaker assistance, heritage recovery and restoration tasks. Buildings retain stable coordinate-derived IDs so completed side missions can be restored when a streamed district is rebuilt. Full world scale, streaming and real-time building visit rules are documented in `WORLD_GENERATION_ARCHITECTURE.md`.
