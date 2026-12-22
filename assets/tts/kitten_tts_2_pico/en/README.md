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

## Required companion files

The ONNX file is only the neural model; it cannot convert raw text into speech by itself. The matching Pico repository must also provide:

- `config.json`
- `vocab.json`
- `voices_en.npz`
- `g2p/cmu_misaki_us.json`
- `g2p/g2p_bart_en_us/config.json`
- `g2p/g2p_bart_en_us/generation_config.json`
- `g2p/g2p_bart_en_us/model.safetensors`

Do not copy the Nano voice pack or Nano G2P files into this folder. Pico must use its own matching resources.

## Android runtime requirements

The official model documentation defines the ONNX inputs as:

- `input_ids`: integer token IDs, shape `[1, T]`
- `style`: float voice-style data, shape `[1, 256]`
- `speed`: float speed value, shape `[1]`

The outputs are a float waveform and phoneme durations. The waveform sample rate is 24,000 Hz. The voice pack stores one 510-by-256 style array for each English voice.

The INT4 model uses ONNX opset 21 features and requires ONNX Runtime 1.20 or newer. Android integration must use a compatible ONNX Runtime Android package and the project's supported Android CPU architecture.

English text preparation is also required before inference. The official pipeline normalizes text, uses the Misaki lexicon and CMU dictionary, and uses the bundled BART grapheme-to-phoneme model for unknown words. Long text must be split into sentence-aware chunks of at most 350 phonemes, with 0.15 seconds of silence between chunks.

## Game connection status

- [x] Pico English INT4 ONNX model uploaded.
- [x] Existing Nano model files preserved separately.
- [x] GDScript bridge contract added for the future Android plugin.
- [x] Story narration requests are connected to that bridge.
- [ ] Matching Pico companion resources added.
- [ ] Android ONNX Runtime plugin implemented and packaged.
- [ ] English text-to-phoneme preprocessing integrated.
- [ ] Synthesized audio playback integrated.
- [ ] Android device test completed.

The current GDScript bridge looks for an Android plugin named `KittenTTSAndroid` with `synthesizeText(text, voice, speed)` and `stopSpeech()` methods. That native plugin does not exist yet, so this connection is a foundation only: **story narration is not operational yet**. There is deliberately no Android system-TTS fallback for story narration. Android system TTS remains reserved for the screen reader and accessibility tutorial.

The model file itself is about 4 MB, but the complete offline speech engine will be larger once its companion resources and Android runtime are included. An under-8-MB total app addition is not currently established.

## Official references

- Model documentation: https://github.com/KittenML/KittenTTS/blob/main/docs/kitten-tts-2-tiny.md
- Model card and license: https://huggingface.co/KittenML/kitten-tts-2-pico

The Pico model, voice packs and bundled G2P files are listed under Apache-2.0 by the upstream model card. Confirm all dependency licenses before packaging the complete Android runtime.
