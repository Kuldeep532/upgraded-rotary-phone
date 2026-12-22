# Kitten TTS 2 Nano — English game narration

This is the only Kitten TTS model selected for Jungle Guardian. The game uses the already-present Nano English INT4 model and its matching companion files. Pico is not selected or loaded.

## Available English voices

The bundled Nano configuration lists these ten voices:

- Eleanor — female
- Martha — female
- Serena — female
- Iris — female
- Grace — female
- Edith — female
- Otis — male
- Vincent — male
- Max — male
- Danny — male

The game currently maps narrator and character roles to Eleanor, Serena, Iris, Vincent and Danny. The remaining voices are available in the model pack for later character-specific assignments. No voice is described as a child voice.

## Model files already in this folder

- `config.json`
- `vocab.json`
- `kitten_tts_2_nano_en_int4.onnx`
- `voices_en.npz`
- `g2p/cmu_misaki_us.json`
- `g2p/g2p_bart_en_us/config.json`
- `g2p/g2p_bart_en_us/generation_config.json`
- `g2p/g2p_bart_en_us/model.safetensors`

These are the existing project files. Do not download another model or replace these files.

## Runtime requirements

- Nano INT4 is the only model to initialize.
- ONNX Runtime must be version 1.20 or newer for this INT4 graph.
- Audio is generated on-device at 24,000 Hz while the game is running.
- Long dialogue must be split into sentence-sized requests.
- Inference and audio conversion must run away from the Android UI thread.
- Stop requests must cancel queued speech and playback.
- No story narration may fall back to Android/system TTS.
- Android/system TTS is reserved for screen-reader guidance, menus, controls and accessibility tutorials.
- The game must not download models or wait for model downloads at startup.

## Current integration status

The Nano assets and game-side voice-role selection are present. The Godot Android plugin still needs its complete Nano text front-end, ONNX inference, voice embedding extraction, audio playback and device verification. In particular, the official G2P fallback model is currently stored as Safetensors and cannot be assumed to run directly through ONNX Runtime. Do not mark story narration as working until this full path is implemented and tested on Android.

Official model: https://huggingface.co/KittenML/kitten-tts-2-nano
Publisher-listed model and bundled G2P license: Apache-2.0.
