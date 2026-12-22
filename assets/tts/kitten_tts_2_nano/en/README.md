# Offline voice model files

Place the English KittenTTS 2 Nano files in this folder:

- `kitten_tts_2_nano_en_int4.onnx` — the INT4 English model (about 8.83 MB).
- `voices_en.npz` — the English voice profiles, including male and female voices.
- `config.json`, `vocab.json`, and the required `g2p/` language data from the same official model repository.

Use the official model repository:
https://huggingface.co/KittenML/kitten-tts-2-nano

Choose the INT4 ONNX file, not the INT8 or PyTorch weights. Keep each uploaded file below GitHub's 25 MB per-file limit. Do not rename the files.

Voice mapping for the game:
- Female guide and female characters: Serena (primary) or Iris (alternate).
- Male guide and male characters: Vincent (primary) or Danny (alternate).
- There is no dedicated child voice in the English Nano voice pack. Child dialogue must use one of the two supported character voice groups; do not label it as a child voice.

Integration status:
- The model and voice pack are present, but they are not connected to Godot playback yet.
- The current repository is missing the model's config, vocabulary and G2P language data.
- A native Android ONNX Runtime and text/phoneme processing bridge is still required before story narration can use Kitten TTS offline.
- The phone's speech service is reserved for game screen-reader guidance, not story narration.


The model files are stored here, but they are not yet connected to Godot playback. The current game uses Godot's device-provided English TTS voices and selects a voice whose ID indicates the selected avatar's gender when the device exposes that information. A native Android ONNX Runtime and text/phoneme processing bridge is still required before KittenTTS can generate speech offline inside the Android game.

Check the model's current license and notices before redistribution. The model card currently identifies the weights as Apache-2.0; retain the upstream notices with the model files.
