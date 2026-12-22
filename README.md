# Jungle Guardian

A story-led, text-first forest safety game with optional 3D scenes, large controls, local progress, spoken guidance and audio.

## First launch

The first setup asks whether to enable voice and accessibility. Players can enable both, enable accessibility without spoken guidance, or continue without either. The choice is stored on the device and can be changed later from the menu. Ordinary menus and story choices remain available when accessibility is off.

## Audio

The game mixes up to three natural recordings at once. Forest, river, deep river, waterfall, storm, ranger hut and dawn scenes each select their own looping sound layers. Layers continue until the story moves to another scene and fade toward the new scene profile. Story text can add gentle water or crowd atmosphere. Procedural birds, distant water, wind-like textures and clapping remain alongside natural recordings. The current project uses scene/story context to estimate distant versus nearby water; it does not yet track a freely moving player in 3D space.

## Game screen reader

The game screen reader uses the phone's installed text-to-speech engine and available English voice. It does not bundle or download a separate speech model. Turn off Android TalkBack or any other phone screen reader before using the game's swipe controls; the game cannot switch the phone screen reader off automatically. To enable game speech, open the game menu and turn on **Game screen reader**. Enable **Read each scene aloud** to hear scene text and choices automatically. The **Listen** control repeats the current story and choices.

On menus, swipe one finger left or right, or up and down, to move focus through available buttons. The focused button is spoken. Tap to activate it. During gameplay, swipe left or right to move, up to jump, and down to run forward. A three-finger vertical swipe returns to the game menu. Keep the phone screen reader off while using these gestures because it may intercept them.

The screen reader tutorial is available during first-run setup and from the game menu. It explains how to switch between the phone screen reader and the game screen reader.

## Voice model note

The KittenTTS ONNX model and voice profiles are stored under `assets/tts/kitten_tts_2_nano/en`, but the model is not yet running inside Godot. The game must not claim offline KittenTTS playback until its remaining phoneme/configuration files and native Android ONNX Runtime bridge are included and verified.

## Accessibility

Large text, high contrast, spoken scene reading, game screen reader navigation and reduced motion are available through the accessibility settings. Story text and choices remain visible on screen.

Progress and preferences are saved locally on the device.
