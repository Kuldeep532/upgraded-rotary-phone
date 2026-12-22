# Kitten TTS 2 Pico — English model

This folder is reserved for the small English Kitten TTS 2 Pico ONNX model. Existing Kitten TTS 2 Nano files are kept separately and must not be deleted or overwritten.

## Download this one model file

Download the **INT4 ONNX** file only:

https://huggingface.co/KittenML/kitten-tts-2-pico/resolve/main/kitten_tts_2_pico_en_int4.onnx

Save it in this exact folder with this exact filename:

`assets/tts/kitten_tts_2_pico/en/kitten_tts_2_pico_en_int4.onnx`

Do not download the INT8, Safetensors, Hindi, or other language model files for the current English-only game build.

## Important

The model file is approximately 3.97 MB. This is the model weight file only, not the complete speech-generation runtime. Kitten TTS 2 Pico also uses its matching English voice pack and text-processing resources. The Android/Godot inference bridge must be integrated and verified separately before this model can generate in-game audio.

The current task stages the model alongside the existing Nano assets. It does not remove, replace, or modify the old Nano voice model, and it does not enable phone TTS for story narration.

## Source and license

Model: https://huggingface.co/KittenML/kitten-tts-2-pico
License: Apache-2.0 (check the upstream model card for the exact terms and included resource licenses).
