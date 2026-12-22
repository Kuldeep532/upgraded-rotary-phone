# Story voice engine replacement guide

## Stable game-facing contract

The game talks only to `TTSBackend`:

- `speak(text, voice_role, speed)`
- `stop()`
- `is_available()`
- Signals: `runtime_unavailable`, `model_ready`, `model_failed`, `speech_started`, `speech_finished`, `speech_failed(message)`

Story, mission, accessibility and HUD scripts must not call an Android TTS library or a model directly.

## Select another engine

Change only `ACTIVE_BACKEND_SCRIPT` in `scripts/tts/TTSConfig.gd` to a script that extends `TTSBackend`. The selected script is created by `TTSBackendFactory` and attached by `Main.gd`.

The replacement must preserve the signals and methods above. Keep story narration separate from the phone's system screen-reader guidance. Do not add a silent system-TTS fallback for story narration.

## Current Nano state

The selected engine is `scripts/KittenTTSRuntime.gd`, backed by the existing Kitten TTS 2 Nano English INT4 model. The Android plugin can load and inspect the ONNX graph, but its speech method still reports that synthesis is not connected. The game must not describe this as working narration.

The Nano engine still needs the official text-to-phoneme path, voice embedding decoding, correct ONNX tensor feeding, audio output, queueing and cancellation, AAR packaging, and a real Android device check. The current abstraction makes a future engine replacement independent of gameplay; it does not make Nano synthesis complete by itself.

## Project constraints

- Keep the already bundled Nano model; do not download another model.
- Do not add pre-recorded narration audio.
- Do not use Pico as a fallback.
- Keep Android system TTS for screen-reader and accessibility guidance only.
- Do not trigger automated builds or workflows without an explicit request.
