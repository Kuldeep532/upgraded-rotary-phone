# Kitten TTS 2 Pico — English primary model

The INT4 ONNX model has been uploaded to this folder:

kitten_tts_2_pico_en_int4.onnx (3,969,655 bytes).

## Voice map

See pico_voice_map.json. Current English voice choices:
- Eleanor — female, somber narrator
- Edith — elderly grandmother soft female
- Otis — rumbling blues musician male
- Frank — grizzled war veteran male

The model outputs 24 kHz audio and supports speech-speed adjustment. Voice cloning is not supported by Pico.

## Model selection

Pico is the normal first-choice model. The previously downloaded Kitten TTS 2 Nano English INT4 model is preserved as a fallback. The game sends voice roles to the runtime; the runtime selects a voice name supported by the model currently active.

Only one model must be loaded at a time. If Pico cannot initialize or fails during synthesis, the Android runtime should release Pico and then load Nano. Do not keep both model sessions in memory together.

See model_registry.json for model locations, voice-role mapping and fallback rules.

## Required Pico companion files

The ONNX file is only the neural model; it cannot convert raw text into speech by itself. The matching Pico repository must also provide:

- config.json
- vocab.json
- voices_en.npz
- g2p/cmu_misaki_us.json
- g2p/g2p_bart_en_us/config.json
- g2p/g2p_bart_en_us/generation_config.json
- g2p/g2p_bart_en_us/model.safetensors

Do not copy Nano's voice pack or Nano G2P files into this folder until the upstream Pico file checksums and compatibility are verified. Keep each model's resources separate for now.

## Android runtime requirements

The model inputs are:
- input_ids: int64, shape [1, T]
- style: float32, shape [1, 256]
- speed: float32, shape [1]

The outputs are a float waveform and phoneme durations. The waveform sample rate is 24,000 Hz. The voice pack stores a 510-by-256 style array for each English voice.

The INT4 model requires ONNX Runtime 1.20 or newer. Android integration must use a compatible ONNX Runtime Android package and the project's supported Android CPU architecture.

English text preparation is also required before inference. The official pipeline normalizes text, uses the Misaki lexicon and CMU dictionary, and uses the bundled BART grapheme-to-phoneme model for unknown words. Long text must be split into sentence-aware chunks of at most 350 phonemes, with 0.15 seconds of silence between chunks.

## Game connection status

- [x] Pico English INT4 ONNX model uploaded.
- [x] Existing Nano English model assets preserved.
- [x] Voice-role mapping and Pico-to-Nano fallback policy added.
- [x] GDScript bridge contract connected to story narration requests.
- [ ] Matching Pico companion resources added and verified.
- [ ] Android ONNX Runtime plugin implemented and packaged.
- [ ] English text-to-phoneme preprocessing integrated.
- [ ] Synthesized audio playback integrated.
- [ ] Android device test completed.

The GDScript bridge now requests Pico first and Nano as fallback through a future Android plugin named KittenTTSAndroid. The native plugin does not exist yet, so **story narration is not operational yet**. There is deliberately no Android system-TTS fallback for story narration. Android system TTS remains reserved for the screen reader and accessibility tutorial.

The model files alone are about 4.0 MB for Pico and 8.8 MB for Nano. The complete offline speech engine will be larger after voice packs, G2P resources, ONNX Runtime and Android plugin packaging are included. An under-8-MB total app addition is not established.

## Official references

- Pico model card: https://huggingface.co/KittenML/kitten-tts-2-pico
- Nano model card: https://huggingface.co/KittenML/kitten-tts-2-nano
- Model architecture and ONNX input details: https://github.com/KittenML/KittenTTS/blob/main/docs/kitten-tts-2-tiny.md

The Pico and Nano models, voice packs and bundled G2P files are listed under Apache-2.0 by their upstream model cards. Confirm all dependency licenses before packaging the complete Android runtime.
