# Jungle Guardian

A story-led, text-first forest safety game with optional 3D scenes, large controls, local progress, spoken guidance and audio.

## First launch

The first setup asks whether to enable voice and accessibility. Players can enable both, enable accessibility without spoken guidance, or continue without either. The choice is stored on the device and can be changed later from the menu. Ordinary menus and story choices remain available when accessibility is off.

## Audio

The game mixes up to three natural recordings at once. Forest, river, deep river, waterfall, storm, ranger hut and dawn scenes each select their own looping sound layers. Layers continue until the story moves to another scene and fade toward the new scene profile. Story text can add gentle water or crowd atmosphere. Procedural birds, distant water, wind-like textures and clapping remain alongside natural recordings. The current project uses scene/story context to estimate distant versus nearby water; it does not yet track a freely moving player in 3D space.

## Voice

The current spoken-guidance path uses the device's English text-to-speech voices and attempts to match the selected ranger's gender. The KittenTTS ONNX model and voice profiles are stored under `assets/tts/kitten_tts_2_nano/en`, but the model is not yet running inside Godot. Connecting those weights requires the remaining phoneme/configuration files and a native Android ONNX Runtime bridge. The game must not claim offline KittenTTS playback until that bridge is included and verified.

## Accessibility

Large text, high contrast, optional spoken scene reading and reduced motion are gated by the first-run accessibility choice. Story text and choices remain visible on screen, and the main menu remains usable regardless of that choice.

Progress and preferences are saved locally on the device.
