# Jungle Survival — Release Test Checklist

This is a one-pass release verification plan for the Android build. GitHub Actions remain manual-only; no build or test starts on every push.

## Before the device test

- Use the current `main` branch.
- Use Godot 4.8 stable with matching Android export templates.
- Use Java 17 and Android SDK platform 36 / build tools 36.
- Build the Kitten TTS Android plugin before exporting the game.
- Export a debug APK for device testing. A production AAB must be signed with the owner's private release key; never commit the keystore or its passwords.
- Keep the same application ID, `com.kuldeep.jungleguardian`, for every update.

## One-pass startup and account checks

1. Install the APK cleanly and launch it. Confirm that the main screen opens without a blank screen or crash.
2. Start as Guest with internet disabled. Confirm the basic story and local save work.
3. Open Profile and sign in with a valid invited account. Confirm the signed-in username and profile are shown.
4. Try an incorrect password. Confirm a clear, non-technical message appears and Guest play remains available.
5. Sign out, then sign in again. Confirm the saved session is restored after closing and reopening the app.
6. Request a password reset for an account with a recovery email. Open the reset link on the same device, set a new password, and sign in with it.
7. Test an expired or revoked session. Confirm the app returns to Guest mode without blocking offline play.
8. Confirm that public account registration is unavailable and only an authorised administrator can create invited accounts.

## Private character and permissions

1. Sign in with the authorised Kuldeep administrator account. Confirm the private Protector companion is present in solo play and remains assigned to this profile.
2. Sign in with a different invited account. Confirm that the private Protector companion, private Aegis link and owner-only controls are unavailable.
3. Sign in with each invited family profile and confirm only its assigned character abilities appear.
4. Try to request or assign a power without permission. Confirm the server rejects the request and the game does not grant the power locally.
5. Disconnect the internet after a profile's powers have been verified. Confirm only that same profile's previously verified offline entitlements remain available.

## Gameplay, accessibility and audio

1. Complete one opening story mission, one rescue mission, one water/swimming mission and one hostile encounter. In a hostile mission, confirm the lookout, armoured guard and outpost captain can each be safely restrained, and the mission decision unlocks only after all three are secured.
2. In a city mission, approach the Ranger Station and confirm the entry control appears without blocking the doorway. Enter the room, walk around the desk, bed and storage furniture, then use Leave Ranger Station and confirm the exact outdoor entry position is restored.
3. Inside the station, approach each facility and verify that only its matching accessible service control appears: mission board reads the current objective, bed rest consumes one food and one water and restores up to 30 health, first aid restores up to 35 health once per field operation, and the supply locker grants one food and one water once per field operation. Confirm the screen reader announces the exact service and that re-entering the station cannot duplicate used first-aid or locker stock.
4. Collect a recovered supply crate and a ranger weapon, then enter the station and approach the workbench. Confirm it consumes exactly one recovered crate and adds 12 rounds to the selected weapon. Confirm crafting is refused without a weapon or without a crate, and refused attempts do not consume supplies.
5. In the city, drive a vehicle into a tree, building or other solid obstacle. Confirm the vehicle condition decreases by 20 percentage points per impact, the player's health is not reduced by that vehicle impact, and driving speed decreases as condition falls. Bring the damaged vehicle to the Vehicle Workshop, exit it, and confirm the single service control repairs the nearest vehicle to 100 percent using exactly one recovered supply crate. Confirm a fully repaired vehicle uses no crate and that the service control does not appear away from the workshop.
6. Verify movement, jump, contextual actions, rescue, inventory, vehicles, flight and marked-route teleport where available.
7. Confirm teleport return restores the saved origin and does not skip mission objectives.
8. Test normal touch mode and built-in Screen Reader mode separately. Both modes must use the same single joystick; no separate directional movement buttons may appear in Screen Reader mode. Holding and sliding one finger must move and steer continuously; releasing must stop the player. Confirm joystick movement works while the built-in reader is enabled and one-finger swipes do not move the player. Check action focus, double-tap activation, two-finger navigation, four-finger shortcuts and that focus is not moved unexpectedly.
9. Test Android TalkBack separately. Confirm the game never turns TalkBack on or off. Verify that joystick touch input is not swallowed by the built-in gesture reader. Test mountain falls, water entry/exit, river drift, prolonged-swimming health loss, and collision feedback from trees, buildings, parked vehicles and wildlife. Confirm collisions do not create invisible walls and that the player can steer away.
10. Test audio on/off, individual sound settings, narration, spoken alerts, and push-to-talk permission only when a player chooses it.
11. Test back navigation and exit confirmation from menus and gameplay.

## Procedural city and building system

1. Generate a city and confirm the shared building catalogue produces homes, apartments, shops, hospitals, police stations, fire stations, schools, workshops, transport buildings, market halls, community centres and hotels.
2. Confirm every generated building has a floor, walls, roof, entrance opening, windows, facade trim, exterior lighting and nearby details.
3. Confirm interiors receive purpose-matched furnishings: medical beds and counters, shop shelving and checkout counters, workshop equipment, school desks, and office or home furniture.
4. Visit multiple city districts and endless city regions. Confirm they all use the same building system and vary their layouts, colours, dimensions and building types.
5. Re-enter or regenerate the same seeded region and confirm its building layout and type selection remain consistent.
6. Walk around generated buildings and confirm collision boundaries keep the player outside solid walls without blocking the open visual entrance. Do not expect general building entry or service interactions unless that building has a separately enabled entrance.
7. Travel between regions and confirm distant city chunks are released while nearby chunks remain available. Check frame rate and memory use on the target Android phone with a dense city loaded.

## Offline, online and recovery checks

1. Complete a mission offline, close the game, reopen it and confirm the local checkpoint is restored.
2. Reconnect to the internet and verify invited-account login and team roster.
3. Create a team, invite an invited player, mark all players ready, start a mission and leave the team.
4. Test network loss during login and during a team session. Confirm the game explains the issue and does not lose local progress.
5. Deny optional microphone and location permissions. Confirm solo play remains usable.
6. Confirm the healthy-play break reminder and pause behave as configured.

## Release gate

Do not call the build production-ready until all of the following are true:

- The manual Android export completes with no script/import errors.
- The APK installs, launches and passes the device checks above.
- Login, session refresh, password recovery and administrator actions are verified against the live account service using test accounts.
- Online team flows are verified with at least two invited test accounts.
- The production AAB is signed with the owner's private release key and can be installed from a Play internal-testing track or the intended private distribution route.
- The privacy policy, permissions, app listing and any third-party asset attributions are reviewed.
- The release key and passwords are backed up privately and are not present in the repository.
