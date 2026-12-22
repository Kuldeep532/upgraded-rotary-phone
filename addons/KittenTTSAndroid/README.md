# Kitten TTS Android export integration

The Android AAR is produced by the Gradle project in `android_plugin/`.
Copy the resulting debug or release AAR into this addon's matching `bin`
folder before Android export. ONNX Runtime Android is included as an export
dependency.

The Nano model itself remains in the game's existing `assets/tts/` resources.
This addon does not download models or enable story narration by itself.
