# Jungle Guardian

A story-led, text-first forest safety game with optional 3D scenes, large controls, local progress, spoken guidance and audio.

## First launch

The first setup asks whether to enable voice and accessibility. Players can enable both, enable accessibility without spoken guidance, or continue without either. The choice is stored on the device and can be changed later from the menu. Ordinary menus and story choices remain available when accessibility is off.

## Healthy play-time limit

The safety break is enabled by default and has no in-game off switch. After 45 minutes of active gameplay, the game gives a spoken and on-screen reminder. At 60 minutes, gameplay pauses and a two-hour break screen appears. A player may complete at most three 60-minute play sessions in a rolling 24-hour period. After the third session, the game remains unavailable until the 24-hour window ends. Menus and time away from active gameplay do not count toward a session. The saved journey remains available after a break. The game saves the current story, scene, choices already made, score, learning tips and elapsed story time, then offers a clear Resume saved journey action. The story resumes at the last saved scene instead of restarting from the beginning.

The break deadline, session count and journey checkpoint are stored in the game's local save file. Resetting story progress does not reset the break. However, Android's Clear Data or uninstalling the app can erase local storage, so this offline build cannot guarantee that the block survives those actions. A tamper-resistant block that survives Clear Data would need a trusted external account or service, which this project does not currently use.
## Expanded campaign

The six journeys now each have seven additional story scenes, bringing new nature observation, wildlife care, water science, route-finding, visitor communication, rescue preparation, weather learning, environmental restoration, evidence checking and a continuing Northwatch mystery. Forest and river settings recur throughout the journeys. Each journey has a planning target of 3 hours 20 minutes, for a 20-hour campaign target. This is a pacing target, not a verified playtime measurement; actual duration depends on how long players explore and engage with the activities.

## Audio

The game mixes up to three natural recordings at once. Forest, river, deep river, waterfall, storm, ranger hut and dawn scenes each select their own looping sound layers. Layers continue until the story moves to another scene and fade toward the new scene profile. Story text can add gentle water or crowd atmosphere. Procedural birds, distant water, wind-like textures and clapping remain alongside natural recordings. The current project uses scene/story context to estimate distant versus nearby water; it does not yet track a freely moving player in 3D space.

## Game screen reader

The game screen reader uses the phone's installed text-to-speech engine and available English voice. It does not bundle or download a separate speech model. Turn off Android TalkBack or any other phone screen reader before using the game's swipe controls; the game cannot switch the phone screen reader off automatically. To enable game speech, open the game menu and turn on **Game screen reader**. Enable **Read each scene aloud** to hear scene text and choices automatically. Story text, choices, menus and controls are read by the game screen reader. Character dialogue uses only the pre-generated Kitten TTS Nano audio clips; there are no separate Listen or Play controls.

On menus, swipe one finger left or right, or up and down, to move focus through available controls. The focused control is spoken, and gentle focus and click tones provide optional sound feedback. Tap to activate a control. During gameplay, swipe left or right to move sideways, up to move forward, and down to move back. Up and down never trigger a jump. When a river is beside the ranger, the game announces its direction; swipe in that direction to jump across. When a cliff blocks the route, follow the spoken direction to reach the stairs. A three-finger vertical swipe returns to the game menu.

When game speech is enabled for the first time, a phone-screen-reader notice and a separate controls tutorial appear. The player can read it or close it; it will not appear again automatically after it has been closed. Both tutorials can be reopened from accessibility settings. A separate gameplay gesture lesson appears before each story starts and can be closed to begin playing immediately. It can also be reopened from settings. Completing a story ends normally without an extra tutorial. These tutorials appear only when game accessibility speech is enabled; normal mode stays unchanged.

## Live story narration

The intended story narration engine is the bundled Kitten TTS 2 Nano English model, using its ten included voices. The game-side narration bridge selects a voice by narrator or character role and does not use Android/system TTS as a story-narration fallback. Android/system TTS is reserved for screen-reader guidance, menus, controls and tutorials. The manual audio-generation workflow reuses the existing Nano model files and must not download another model. Audio generation and Android playback still require a successful workflow run and device verification.

## Accessibility

Large text, high contrast, spoken scene reading, game screen reader navigation and reduced motion are available through the accessibility settings. Story text and choices remain visible on screen.

Progress and preferences are saved locally on the device.


## Gameplay continuity update

The healthy-play reminder now appears at 45 minutes and the mandatory two-hour break begins at 60 minutes. The six authored story scripts and the existing pre-generated character-dialogue audio are intentionally unchanged. The saved-journey system stores the generated scene sequence as well as the player's current scene, so the random supplementary adventure does not get regenerated when a journey is resumed.

### Guardian journal and achievements
- Completed journeys are recorded locally with their title, safety mastery, stars, completion time and gentle-tip count.
- Four persistent achievements recognise the first completed journey, a three-star result, three completed campaign stories and completion of all campaign stories.
- The menu includes an accessible Guardian Journal screen, and newly earned achievements appear on the completion screen.
- Journal history is limited to the latest 100 entries. Progress remains on the device; no account or network connection is required.

### Replayable adventures
- After completing a campaign story, players can immediately launch an Endless Forest Adventure instead of waiting for another chapter.
- Endless adventures use the existing procedural encounter generator. Routes, animal encounters, wildlife clues and bird encounters are selected again for each fresh run.
- Today’s Forest Challenge uses a date-based seed from the device, so the challenge remains consistent for that local calendar date and changes on a new date.
- These repeatable modes do not replace or rewrite the six authored campaign stories. Their narration and dialogue assets remain untouched.
- Accessibility-only tutorials and controls are hidden from the main menu when accessibility mode is off. The ordinary player interface does not display screen-reader tutorial content in that state.
- The current procedural generator is an offline, rule-based system. It does not independently invent or publish new game code or story content in the background; future challenge packs should be generated and reviewed before being included in an update.
