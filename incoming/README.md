# Upload the game ZIP here

Upload only the complete game project as one ZIP file, for example `game-upload.zip`, then commit it to the `main` branch.

Uploading or committing the ZIP does not start the workflow. To process it manually:
1. Open the Actions tab.
2. Choose “Prepare game upload”.
3. Press “Run workflow”.
4. Enter the exact ZIP path, such as `incoming/game-upload.zip`.

The workflow extracts the project and preserves its folder structure. It does not ask for audio or video ZIP files, and it does not run a game build. Any images already included in the game ZIP are kept with the project. The uploaded ZIP is removed after successful preparation.

The current game creates its sound effects and ambience in code, so separate audio files are not required for this version.