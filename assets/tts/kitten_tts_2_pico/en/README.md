# Kitten TTS 2 Pico — English

The INT4 ONNX model has been uploaded to this folder:

`kitten_tts_2_pico_en_int4.onnx` (3,969,655 bytes).

## Voice map

See `pico_voice_map.json`. Current English voice choices:
- Eleanor — female, somber narrator
- Edith — female, soft elderly voice
- Otis — male, low/rumbly voice
- Frank — male, gravelly voice

The model outputs 24 kHz audio and supports speed adjustment. Voice cloning is not supported by Pico.

## Important: model file is not the complete runtime

The model file alone cannot generate audio. The official Kitten TTS 2 small-model documentation specifies the matching config, vocabulary, voice pack, and English G2P resources. The English text front end also documents a spaCy English model dependency in the Python package. Those resources and an Android-compatible inference bridge must be provided before the game can synthesize speech.

Required model-side companion files:
- `config.json`
- `vocab.json`
- `voices_en.npz`
- `g2p/cmu_misaki_us.json`
- `g2p/g2p_bart_en_us/config.json`
- `g2p/g2p_bart_en_us/generation_config.json`
- `g2p/g2p_bart_en_us/model.safetensors`

Do not copy the Nano voice pack or Nano G2P files into this folder: Pico must use its matching resources.

## Integration status

- [x] Pico English INT4 ONNX model uploaded.
- [x] Existing Nano model files preserved separately.
- [ ] Matching Pico companion resources added.
- [ ] Android ONNX Runtime bridge integrated.
- [ ] English phoneme/token preprocessing integrated.
- [ ] Runtime audio playback and Android device test completed.

Story narration must use Kitten TTS. Android system TTS is reserved for the screen reader only. Do not treat the current model upload as a completed speech engine.

Official documentation: https://github.com/KittenML/KittenTTS/blob/main/docs/kitten-tts-2-tiny.md
Model card: https://huggingface.co/KittenML/kitten-tts-2-pico
License: Apache-2.0 for model, voice packs and bundled G2P files, per the upstream model card.
