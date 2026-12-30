# Mission Generation and Fair-Play Security

## Procedural mission generation

The endless-world generator creates content from compact templates and deterministic seeds. It does not store millions of mission files or duplicate map assets.

Current source catalogue:
- 125 mission operation categories.
- 50 learning-focused mission variation templates.
- 6,250 base category-and-template pairings before region, biome, weather, wildlife, landmark, specialist, scene and choice variation.
- Mission category and variation template are selected by run sequence, so the same category or template is not selected on the immediately following run in a continuing sequence.
- Three distinct action prompts rotate through the action library for each new mission, reducing back-to-back option repetition.
- World regions are generated from coordinates and a seed; only nearby world chunks are intended to stay active.

The combination count describes possible base pairings, not a promise that every combination has unique art, a fully authored bespoke story, or a separate saved mission file. Generated missions reuse existing scenes, text patterns and world assets to keep the mobile download small.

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
