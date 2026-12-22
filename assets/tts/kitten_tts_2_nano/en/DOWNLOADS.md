# Official Kitten TTS 2 Nano English downloads

Download only from the official KittenML Hugging Face repository. These links point to the publisher's files.

## Files required for the English model

Save these files inside `assets/tts/kitten_tts_2_nano/en/`:

1. [config.json](https://huggingface.co/KittenML/kitten-tts-2-nano/resolve/main/config.json)
2. [vocab.json](https://huggingface.co/KittenML/kitten-tts-2-nano/resolve/main/vocab.json)
3. [kitten_tts_2_nano_en_int4.onnx](https://huggingface.co/KittenML/kitten-tts-2-nano/resolve/main/kitten_tts_2_nano_en_int4.onnx)
4. [voices_en.npz](https://huggingface.co/KittenML/kitten-tts-2-nano/resolve/main/voices_en.npz)

The int4 ONNX file is approximately 8.83 MB; the English voice pack is approximately 5.22 MB. The model's int4 format requires ONNX Runtime 1.20 or newer and ONNX opset 21 support.

## English text-to-phoneme support files

The official model configuration points to a `g2p/` directory. Download the following files and preserve these exact paths:

- [g2p/cmu_misaki_us.json](https://huggingface.co/KittenML/kitten-tts-2-nano/resolve/main/g2p/cmu_misaki_us.json)
- [g2p/g2p_bart_en_us/README.md](https://huggingface.co/KittenML/kitten-tts-2-nano/resolve/main/g2p/g2p_bart_en_us/README.md)
- [g2p/g2p_bart_en_us/config.json](https://huggingface.co/KittenML/kitten-tts-2-nano/resolve/main/g2p/g2p_bart_en_us/config.json)
- [g2p/g2p_bart_en_us/generation_config.json](https://huggingface.co/KittenML/kitten-tts-2-nano/resolve/main/g2p/g2p_bart_en_us/generation_config.json)
- [g2p/g2p_bart_en_us/model.safetensors](https://huggingface.co/KittenML/kitten-tts-2-nano/resolve/main/g2p/g2p_bart_en_us/model.safetensors)

The G2P folder is several megabytes. Do not rename these files or flatten the folders.

## Expected folder layout

```text
assets/tts/kitten_tts_2_nano/en/
  config.json
  vocab.json
  kitten_tts_2_nano_en_int4.onnx
  voices_en.npz
  g2p/
    cmu_misaki_us.json
    g2p_bart_en_us/
      README.md
      config.json
      generation_config.json
      model.safetensors
```

Keep the existing `kitten_voice_map.json` in this folder as the game's voice-selection reference. It is a game-authored file, not an upstream Kitten model file.

## What is not completed by downloading these files

These assets are necessary, but they do not by themselves complete Android playback in this Godot game. A native Android integration must still load the ONNX model, run the supported English text-to-phoneme pipeline, select the voice embedding, generate 24 kHz audio and pass the resulting audio to Godot. The official Python package and Flutter SDK are not drop-in Godot Android plugins.

Do not switch story dialogue to Android system TTS. Keep Android system TTS limited to screen-reader guidance, menus and controls until Kitten narration is genuinely connected and verified.

Official repository: https://huggingface.co/KittenML/kitten-tts-2-nano
License: Apache-2.0 (as listed by the publisher).
