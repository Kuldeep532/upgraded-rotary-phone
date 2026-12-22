# Android Kitten TTS 2 Nano runtime plan

## Fixed project decisions

- Godot project version: 4.3.
- Kitten TTS 2 Nano English INT4 is the only story narration model.
- Pico is not selected, loaded, or used as a fallback.
- Reuse the Nano files already present in `assets/tts/kitten_tts_2_nano/en/`; do not download another model.
- Story narration, character dialogue and announcements must be synthesized on-device at runtime.
- Android/system TTS is reserved for screen-reader guidance, menus, controls and accessibility tutorials.
- Do not generate or depend on pre-recorded narration WAV/MP3 files.
- Do not load any second TTS model.

## Existing Nano assets

- `config.json`
- `vocab.json`
- `kitten_tts_2_nano_en_int4.onnx`
- `voices_en.npz`
- `g2p/cmu_misaki_us.json`
- `g2p/g2p_bart_en_us/config.json`
- `g2p/g2p_bart_en_us/generation_config.json`
- `g2p/g2p_bart_en_us/model.safetensors`

The English Nano model is 17M parameters, uses 24 kHz audio and has ten listed English voices. The INT4 ONNX graph is about 8.8 MB and requires ONNX Runtime 1.20 or newer (ONNX opset 21).

## Voice selection

The game-side roles currently map to:
- Narrator: Eleanor
- Female character: Serena
- Alternate female character: Iris
- Male character: Vincent
- Alternate male character: Danny

Other available Nano voices are Martha, Grace, Edith, Otis and Max. They can be assigned to additional named characters without changing models.

## Android plugin requirements

Use Godot 4.3 Android Plugin v2 (Gradle-based), with an Android library whose initializer extends `GodotPlugin`. The plugin singleton name is `KittenTTSAndroid`.

Required methods:
- `synthesizeText(text, voiceName, speed, modelId)`
- `stopSpeech()`

Required signals:
- `speech_started`
- `speech_finished`
- `speech_failed(message)`

The plugin must reject any model ID other than `nano`. Run inference and audio conversion off the UI thread. Serialize speech requests, prevent overlap, and stop the active request when the game pauses or changes scene.

Godot 4.3 plugin instructions:
https://docs.godotengine.org/en/4.3/tutorials/platform/android/android_plugin.html

## Required synthesis pipeline

1. Normalize common English numbers and percentages; the complete official text-normalization rules remain a follow-up improvement.
2. Split long dialogue into sentence-sized chunks.
3. Convert text to phonemes/tokens using the matching Nano English G2P resources.
4. Use the Nano vocabulary to produce the model's token IDs.
5. Extract the selected speaker embedding from `voices_en.npz`.
6. Run the Nano INT4 ONNX graph with its expected inputs and shapes.
7. Convert the 24 kHz waveform into playable Android audio.
8. Stream playback and release temporary buffers when complete or stopped.

## Confirmed Nano ONNX tensor contract

The official Kitten TTS 2 Nano documentation specifies the ONNX graph inputs and outputs:

- `input_ids`: `[1, T]`, int64 phoneme token IDs.
- `style`: `[1, 256]`, float32 speaker embedding.
- `speed`: `[1]`, float32.
- Outputs: waveform `[N]` float32 and durations `[T]` int64.
- Audio sample rate: 24,000 Hz; each duration frame corresponds to 600 samples.

Each voice in `voices_en.npz` is stored as a float32 `[510, 256]` pack under its lowercase voice key. The runtime must select the correct speaker style row/segment exactly as the official implementation does; do not guess the indexing.

## Important G2P implementation blocker

The official English frontend normalizes text, then uses the Misaki lexicon, CMUdict, and a BART grapheme-to-phoneme fallback for words neither dictionary knows. The official package also downloads spaCy's `en_core_web_sm` on first use. The fallback currently exists in this project as `model.safetensors`; that file is not itself an ONNX graph and cannot be passed directly to ONNX Runtime. The Android implementation currently uses the bundled CMU/Misaki dictionary, expands common whole numbers and percentages, and spells unknown words letter by letter. This is a deliberate functional fallback, but it is not identical to the official BART pronunciation path.

For this game, the authored story and choice text is fixed. The current Android path does not download anything at runtime. It spells unknown words rather than dropping them. A future improvement can preprocess fixed story lines into verified Nano phoneme token IDs or add a compatible BART G2P runtime. Dynamic user-entered narration would need a full compatible G2P path.

Do not silently replace the official pipeline with a tiny hand-written pronunciation dictionary or claim full coverage.

## Current implementation progress

- [x] Add a Godot 4.3 Android Plugin v2 Gradle library module.
- [x] Add ONNX Runtime Android 1.20.0 as the Nano graph runtime.
- [x] Add the Godot export-plugin packaging entry.
- [ ] Build and install the AAR, then enable the Godot plugin (manual-only workflow added).
- [x] Add asynchronous Nano ONNX session loading and report actual graph input/output metadata.
- [x] Copy the bundled Nano ONNX graph from the game resources into app-private storage without a network download.
- [ ] Build the AAR and confirm the Godot Android export includes it.
- [x] Add a stable game-facing TTS backend contract and factory so a different engine can replace Nano without changing gameplay.
- [x] Load the bundled Nano vocabulary and CMU/Misaki pronunciation dictionary.
- [x] Decode the ten voice embedding packs from voices_en.npz in the Android plugin.
- [x] Feed the documented Nano inputs and implement 24 kHz mono playback and stop/cancellation.
- [ ] Add the official BART G2P fallback or verified preprocessed story pronunciations for words outside the bundled lexicon.

The Android plugin now contains an implementation for loading the Nano ONNX graph, reading the ten voice packs and vocabulary, converting English words through the bundled CMU/Misaki dictionary, running inference, and playing 24 kHz audio with stop/cancellation. Unknown words are spelled letter by letter because the official BART G2P fallback is not packaged for Android. A manual-only GitHub Actions workflow builds the debug/release AARs, installs them in the expected folders, and enables the Godot plugin on the selected branch. Neither the workflow nor an Android device test has been run in this work session, so compilation, export and audible synthesis remain unverified.

## Verification required before calling this finished

- [ ] Android plugin builds against Godot 4.3 and ONNX Runtime Android 1.20+.
- [ ] Confirm target Android ABIs and model asset loading from the exported APK/AAB.
- [ ] Confirm the Android plugin compiles and the AAR is committed by the manual-only workflow.
- [ ] Verify pronunciation coverage and add any missing fixed-story names.
- [ ] Confirm inference and playback with each of the ten listed voices on a real Android device.
- [ ] Confirm 24 kHz playback, chunking, cancellation and background cleanup.
- [ ] Confirm no model download or startup network wait.
- [ ] Confirm no Android/system TTS narration fallback.
- [ ] Verify on a real Android device and measure startup time, memory and speech latency.

Do not call the runtime complete until these checks pass on Android.
