# Jungle Guardian

A story-led, text-first forest safety game with optional 3D scenes, large controls, local progress, spoken guidance and audio.

## First launch

The first setup asks whether to enable voice and accessibility. Players can enable both, enable accessibility without spoken guidance, or continue without either. The choice is stored on the device and can be changed later from the menu. Ordinary menus and story choices remain available when accessibility is off.

## Extended six-journey campaign

The six original journeys remain in place and now continue into additional story chapters. Each journey has a planning target of about 2 hours 30 minutes, for a 15-hour campaign target. The extra chapters add forest walks, river observation, wildlife respect, environmental care, communication, teamwork, accessible planning, weather awareness, and community problem-solving. Every journey returns to both forest and river settings.

Challenges are judgement and learning challenges, not dangerous stunts or combat. Unsafe options lead to a calm explanation and a safer lesson; they do not cause harm to characters. Story dialogue is written in short, clear sentences so it can be read aloud comfortably. Players may leave a journey whenever they wish. Completed journey results and preferences are saved locally; the current build does not yet restore the exact scene after leaving a journey.

## Audio

The game mixes up to three natural recordings at once. Forest, river, deep river, waterfall, storm, ranger hut and dawn scenes each select their own looping sound layers. Layers continue until the story moves to another scene and fade toward the new scene profile. Story text can add gentle water or crowd atmosphere. Procedural birds, distant water, wind-like textures and clapping remain alongside natural recordings. The current project uses scene/story context to estimate distant versus nearby water; it does not yet track a freely moving player in 3D space.

## Game screen reader

The game screen reader uses the phone's installed text-to-speech engine and available English voice. It does not bundle or download a separate speech model. Turn off Android TalkBack or any other phone screen reader before using the game's swipe controls; the game cannot switch the phone screen reader off automatically. To enable game speech, open the game menu and turn on **Game screen reader**. Enable **Read each scene aloud** to hear scene text and choices automatically. The **Listen** control repeats the current story and choices.

On menus, swipe one finger left or right, or up and down, to move focus through available controls. The focused control is spoken, and gentle focus and click tones provide optional sound feedback. Tap to activate a control. During gameplay, swipe left or right to move sideways, up to move forward, and down to move back. Up and down never trigger a jump. When a river is beside the ranger, the game announces its direction; swipe in that direction to jump across. When a cliff blocks the route, follow the spoken direction to reach the stairs. A three-finger vertical swipe returns to the game menu.

When game speech is enabled for the first time, a phone-screen-reader notice and a separate controls tutorial appear. The player can read it or close it; it will not appear again automatically after it has been closed. Both tutorials can be reopened from accessibility settings. A separate gameplay gesture lesson appears before each story starts and can be closed to begin playing immediately. It can also be reopened from settings. Completing a story ends normally without an extra tutorial. These tutorials appear only when game accessibility speech is enabled; normal mode stays unchanged.

## Live story narration

The intended story narration engine is the bundled Kitten TTS 2 Nano English model, using its ten included voices. The game-side narration bridge selects a voice by narrator or character role and does not use Android/system TTS as a story-narration fallback. Android/system TTS is reserved for screen-reader guidance, menus, controls and tutorials. The Android inference plugin and complete pronunciation pipeline are not yet integrated, so Nano story narration must not be considered available until the Android plugin is built and verified on a device. The existing Nano model files are reused; the game must not download another model.

## Accessibility

Large text, high contrast, spoken scene reading, game screen reader navigation and reduced motion are available through the accessibility settings. Story text and choices remain visible on screen.

Progress and preferences are saved locally on the device.
