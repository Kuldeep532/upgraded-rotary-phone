# Playing NIGHTRIFT: Solo, Squad and Offline Guardian

## Your Guardian stays attached to your profile

The Kuldeep character keeps the Niharika Guardian companion. The companion is part of the character identity, not a temporary team slot. The lobby also identifies the Guardian companion when the Kuldeep profile is selected.

Previously downloaded power grants are retained in a per-username local cache. Switching between connected and offline play must not clear that cache. A different account must not inherit another username's cached powers.

## Play alone

1. Sign in while internet is available at least once.
2. Open the main lobby and choose **Start Game**.
3. Choose **Play Solo — Main Campaign**.
4. Continue from the saved checkpoint, or choose a fresh campaign when the game offers that choice.
5. Your saved profile, character and Guardian companion remain on the phone. Story and local survival play do not need an active internet connection after the profile has been cached.

## Play with an online squad

1. Sign in and keep an internet connection.
2. Open **Squad and Team** from the lobby.
3. Create a team, invite connected players you follow, or search for a player's username.
4. Teammates accept the invitation and mark themselves ready.
5. The team leader starts the mission after everyone is ready.
6. Each player keeps their own profile and Guardian companion. The Guardian is not replaced by a teammate.

Online presence, invitations, team readiness and shared team mission records currently depend on the online team service.

## Offline profile restoration

The game saves a local player profile after sign-in. When the saved session cannot refresh because the phone has no internet, the game can restore the cached profile for offline play. When internet returns, the player can sign in again and the online profile and power list can be checked.

The local save already autosaves game progress on this device. This update protects the cached profile and power list; it does **not** yet provide full automatic two-way synchronization of every save field with the server. That requires a dedicated server save endpoint and conflict-safe merge rules.

## Nearby play with hotspot or Bluetooth

The current team feature is the online squad system. A local Bluetooth or phone-hotspot multiplayer transport is not yet implemented. Do not treat the online team screen as an offline local-network feature. A hotspot/LAN mode needs local host discovery and game-state networking; Bluetooth needs a supported Android connection component. These must be added and tested separately before being advertised as playable.

## Ceremony Hall

Ceremony Hall remains part of the profile and social experience. It is not removed by the campaign or lobby changes. Celebration Hall and Ceremony Hall remain separate destinations.

## Current map status

The World Atlas now has an accessible in-game navigation screen for nearby, national, international and world levels, including continent selection. It is still a navigation framework: accurate rendered geography, live player position, discovered-location records, mission markers and safe route/travel integration are not connected yet.

## Verification limits

The code changes in this branch have been reviewed for the intended profile and power-preservation paths, but the game has not been compiled or play-tested on an Android device. Do not merge as a production release until that validation is completed.
