# Kitten TTS Android plugin

This is the Godot 4.3 Android Plugin v2 source module for the game's bundled
Kitten TTS 2 Nano English INT4 model.

The plugin is intentionally pinned to Nano and ONNX Runtime Android 1.20.0.
Pico and network model downloads are not part of this project.

## Current implementation stage

This folder establishes the Android library, Godot 4.3 integration dependency,
and ONNX Runtime dependency. It is not yet a working speech synthesizer.
The inference adapter, model-file handoff from Godot's exported resources,
voice embedding reader, official text normalization/G2P fallback, and audio
playback still need to be implemented and tested.

Do not enable story narration or report the plugin as ready until those pieces
are implemented and verified on an Android device.
