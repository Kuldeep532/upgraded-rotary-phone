# Kitten TTS 2 Nano — English assets

This folder is reserved for offline English story narration. The phone's built-in speech service remains reserved for screen-reader guidance, menus, controls and accessibility instructions.

## Official English voice choices

The English model provides ten supported voices:

- Female: Eleanor, Martha, Serena, Iris, Grace, Edith.
- Male: Otis, Vincent, Max, Danny.
- A dedicated child voice is not included. Child characters must use an existing supported male or female voice; the selected voice must not be described as a child voice.

The game's default voice map is stored in `kitten_voice_map.json`.

## Important: assets currently missing

The current GitHub folder contains this README only. The model, voice pack and supporting files must be downloaded from the official model repository before they can be used.

Open `DOWNLOADS.md` in this folder for the exact official download links and required folder structure.

## Android / Godot integration status

The official model is an ONNX model. Its model files alone do not provide a ready-made Godot Android speech engine. The game still needs a compatible Android ONNX Runtime integration and the English text-to-phoneme processing pipeline. Do not enable story narration through the phone's system TTS as a substitute.

Until that Android integration is implemented and tested, Kitten story narration is not active.

Official model: https://huggingface.co/KittenML/kitten-tts-2-nano

License shown by the model publisher: Apache-2.0. Keep the upstream license and notices with redistributed assets.
