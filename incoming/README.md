# Upload the two ZIP files here

1. Upload the complete game project as a ZIP, for example `game-upload.zip`.
2. Upload the sound files as a separate ZIP, for example `audio-upload.zip`.

Commit both ZIP files to the `main` branch. Uploading or committing files will not start anything automatically. When both files are present, open Actions, choose “Prepare game and audio uploads”, press Run workflow, and enter the two exact ZIP paths shown in this folder.

The workflow extracts the game project, places supported sound files in `assets/sounds/`, and converts them to OGG Vorbis. Images are optional and are kept only if they are included in the game ZIP. Video files are not processed or required. The two uploaded ZIP files are removed after successful preparation.