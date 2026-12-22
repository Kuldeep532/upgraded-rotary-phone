# Kitten TTS 2 Nano — English story narration

The official English Nano model, voice pack and required English G2P files are stored in this folder.

## Voices

Female: Eleanor, Martha, Serena, Iris, Grace and Edith.
Male: Otis, Vincent, Max and Danny.
There is no dedicated child voice. The story audio uses Serena for the narrator and female lines, and Vincent for male lines. If a child line is ever generated, it uses Serena as an ordinary supported voice, not as a child voice.

## Game playback

The game uses Kitten TTS to create voice audio for the authored story scenes. A manual GitHub Actions workflow generates 24 kHz WAV files in `assets/tts/narration/`. The game plays those clips offline in story scenes. This keeps the model's output independent of the phone's system speech service.

The workflow is manual-only. Open the repository's Actions tab, select **Generate Kitten TTS Story Narration**, and choose **Run workflow**. When it finishes, the generated WAV files and voice manifest are committed to `main`.

The player's custom name is spoken as “Ranger” in these pre-generated clips so the same narration can be reused for every local profile.

## Speech service separation

The phone's built-in speech service is used only for screen-reader guidance, menus, controls and navigation. It is not used for story paragraphs.

## Runtime limitation

The model runs during manual narration generation, not directly inside the Android game. The Android game plays the generated Kitten voice recordings offline. A future native Android ONNX integration would be required for live, on-device generation of arbitrary text and randomly generated procedural dialogue.

## Official source and license

Model: https://huggingface.co/KittenML/kitten-tts-2-nano
G2P fallback: https://huggingface.co/PeterReid/graphemes_to_phonemes_en_us
The model and G2P assets are Apache-2.0. Retain upstream notices when redistributing.
