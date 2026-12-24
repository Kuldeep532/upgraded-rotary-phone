# Kitten Nano Android plugin

This is the Android bridge for the already bundled Kitten TTS 2 Nano English INT4 model.

## What it contains

- ONNX Runtime Android 1.20.0.
- Local loading of the Nano ONNX model.
- Loading of the existing ten-voice NPZ pack.
- Nano vocabulary and bundled CMU/Misaki English pronunciation dictionary.
- ONNX inference and 24 kHz mono Android audio playback.
- Stop/cancel support and sentence-level speech queueing.

The English frontend uses the bundled CMU/Misaki lexicon. If a word is not present, the current Android bridge spells it letter by letter. The official BART G2P fallback is not included as an Android runtime model, so this is not equivalent to the complete official Python frontend. Numbers are expanded locally for ordinary whole numbers and percentages.

## Build the Android library

A manual-only GitHub Actions workflow is available:

1. Open the repository's Actions page.
2. Select **Build Nano Android plugin (manual only)**.
3. Select the `main` branch, then choose **Run workflow**.
4. Wait for the build to finish.

When manually started, the workflow builds both AAR files, commits them into the expected plugin folders on the selected branch, and enables the Godot Android plugin. It does not run automatically when files are changed. It also provides an artifact copy for seven days.

This workflow is not triggered by pushes or commits. It runs only when manually started.
## Export and device verification

The Godot Android export plugin must be enabled only after both AAR files are present. Export an Android build and test on a real device. A successful Gradle library build alone does not prove the model runs correctly on a phone.
