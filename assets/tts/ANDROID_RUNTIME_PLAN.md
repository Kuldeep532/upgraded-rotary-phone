# Android Kitten TTS runtime implementation plan

## Project constraints

- Godot project version: 4.3.
- Story narration must be synthesized on-device by Kitten TTS at runtime.
- Android/system TTS is reserved for the screen reader, menus, controls and accessibility tutorials.
- Do not download model files during game startup.
- Keep both downloaded English INT4 models in the repository.
- Do not load Pico and Nano at the same time.

## Model selection

Use Pico as the normal model and Nano as the fallback:

1. Try to load Pico and its own verified resources.
2. If Pico is absent, cannot initialize, or inference fails, stop and release Pico.
3. Load Nano with its own verified resources and retry the current speech request once.
4. If Nano also fails, report narration unavailable without switching to Android system TTS.

Pico's English voices: Eleanor, Edith, Otis and Frank.
Nano's English voices include Serena, Iris, Vincent and Danny, among others. The models do not have identical voice lists. Game scripts therefore send voice roles, not model-specific voice names. The runtime maps each role to a voice supported by the selected model. See model_registry.json.

## Existing model files

- Pico INT4 ONNX: assets/tts/kitten_tts_2_pico/en/kitten_tts_2_pico_en_int4.onnx
- Nano INT4 ONNX: assets/tts/kitten_tts_2_nano/en/kitten_tts_2_nano_en_int4.onnx

The repository already contains the Nano English config, vocabulary, voice pack and G2P assets. The Pico ONNX file is present, but its matching companion files have not yet been added.

Do not copy Nano's config.json, vocab.json, voices_en.npz or G2P directory into Pico just because the two models belong to the same family. Verify the upstream Pico files and compatibility first. Keep each model's resource directory separate until that verification is complete.

## Godot Android plugin

The project uses Godot 4.3. Use the Godot Android Plugin v2 architecture, not the deprecated v1 .gdap format. The v2 plugin is an Android library with a GodotPlugin initializer and an EditorExportPlugin packaging script. The Android export must use Gradle.

Reference implementation and Godot 4.3 instructions:
- https://docs.godotengine.org/en/4.3/tutorials/platform/android/android_plugin.html
- https://github.com/m4gr3d/Godot-Android-Plugin-Template

The Android library should use ONNX Runtime Android 1.20 or newer because the INT4 ONNX models require that generation of ONNX Runtime. Confirm the exact Maven artifact and ABI packaging before pinning a dependency.

## Required plugin contract

Godot singleton name: KittenTTSAndroid

Methods:
- synthesizeTextWithFallback(text, voiceRole, speed, primaryModelId, fallbackModelId)
- stopSpeech()

The plugin must expose completion/failure signals back to Godot. Inference and audio conversion must run off the UI thread. The plugin must queue speech requests so a new scene does not overlap the previous scene's narration.

## Inference pipeline

1. Normalize English text and split long passages at sentence boundaries.
2. Convert text to the phoneme/token sequence expected by the selected model.
3. Load the selected model's matching voice embedding from its voices_en.npz.
4. Run ONNX Runtime with the model's expected inputs:
   - input_ids: int64, shape [1, T]
   - style: float32, shape [1, 256]
   - speed: float32, shape [1]
5. Read the float waveform output at 24,000 Hz.
6. Convert it to playable PCM audio and stream it to Godot/Android audio output.
7. Stop playback and release model resources when narration is stopped or the app is backgrounded.

The model output also includes phoneme durations. Long text must follow the upstream sentence/chunking guidance; do not feed an unbounded story paragraph as one inference request.

## G2P strategy

The official English pipeline uses text normalization, the Misaki/CMU lexicon and a BART grapheme-to-phoneme fallback for unknown words. The existing Nano directory contains these Nano resources. The Pico model card also lists bundled G2P assets, but the matching Pico copies and their checksums still need to be verified.

Do not silently replace the official text front end with a small hand-written dictionary. That would cause names and uncommon words to be pronounced incorrectly. A reduced static phoneme cache may be considered later for fixed story text, but it must retain a safe unknown-word path.

## Size and memory

The ONNX weights alone are about 4.0 MB for Pico and 8.8 MB for Nano. These figures exclude voice packs, G2P resources, ONNX Runtime, plugin code and Android packaging. The total addition to the game is therefore larger. The runtime should hold only one model session at a time and release it before switching to the fallback.

## Verification checklist

- [ ] Add and verify Pico-specific companion files.
- [ ] Build the Godot 4.3 Android Plugin v2 module.
- [ ] Add ONNX Runtime Android dependency and confirm arm64-v8a packaging.
- [ ] Implement the official English preprocessing path.
- [ ] Implement voice-role mapping for both models.
- [ ] Implement asynchronous inference, playback, stop and cleanup.
- [ ] Test Pico on a real Android phone.
- [ ] Force a Pico failure and verify Nano fallback.
- [ ] Verify no startup download and no Android system-TTS narration fallback.
- [ ] Measure actual APK/AAB size, startup time, memory and speech latency.

No Android runtime is considered complete until the real device tests above pass.
