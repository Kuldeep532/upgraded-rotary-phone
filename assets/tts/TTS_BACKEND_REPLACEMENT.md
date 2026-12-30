# Story TTS Backend Replacement Notes

The story voice interface is defined by `scripts/tts/TTSBackend.gd`. Keep the backend signals and public methods stable when replacing the optional offline Kitten TTS engine.

## Current behaviour

- English story narration first attempts the offline Kitten TTS Android plugin.
- If Kitten is unavailable, cannot load its model, or cannot synthesize a line, `Main.gd` falls back to the Android system speech service through the HUD.
- Hindi story narration uses the installed Hindi Android system voice because the bundled Kitten frontend is English-only.
- Screen-reader guidance and menus continue to use the Android system speech service.
- The fallback is present in source code, but actual speech quality and availability must be confirmed on the target Android phone.

## Remaining Kitten limitation

The Kitten plugin and model are included in the repository, but source presence alone does not prove that speech synthesis works on-device. The Android plugin's synthesis path must be verified with a real build and device test. Until that passes, describe Kitten as an optional preferred English voice with system speech fallback, not as a guaranteed working voice.

## Replacement requirements

- Preserve the `TTSBackend` signals and methods.
- Keep speech asynchronous and avoid blocking gameplay.
- Preserve stop/cancel behaviour when narration is disabled or another line starts.
- Keep the Android system voice fallback for English and Hindi narration.
- Do not add a second competing speech service or a large downloaded model to the game package.
- Do not claim a voice is working until it has been heard on a real Android device.
