# Accessibility and Gameplay Test Guide

This guide is a manual phone test. No automated build or workflow is started by these steps.

## Before testing

- Install the latest game build on the Android phone.
- Keep the game volume at a comfortable level.
- Test the game's built-in reader and Android TalkBack separately first. Do not run both together for the first pass.

## Built-in Screen Reader Mode

1. Start the game and confirm the built-in reader is enabled in the first-time setup.
2. Touch a visible control once. Confirm it announces the selected control.
3. Touch the same control again. Confirm it activates only that control.
4. Swipe with two fingers left and right. Confirm focus moves one control at a time and stays there until another deliberate navigation action.
5. Open Mission Interact. Confirm the choices are announced, but focus is not moved to an option automatically.
6. Move through the choices and activate one with a deliberate double tap.
7. Walk through an ordinary section for at least one minute. Confirm there is no repeating background narration.
8. Approach a tree or river. Confirm only a useful, actionable warning is spoken, and the same warning is not repeated continuously.
9. Use Mission Guide. Confirm it explains the current objective and, where available, the short and alternative routes.
10. Try the four-finger shortcuts: left turns the game reader off; right opens exit confirmation; down opens Quick Actions; up reads Mission Guide.
11. Open Quick Actions and confirm its buttons can be selected and activated without focus jumping.

## Android TalkBack Mode

1. Turn the game's built-in reader off from Profile and Settings.
2. Turn Android TalkBack on.
3. Reopen the game and move through menu controls with TalkBack.
4. Confirm button names and descriptions are read, and that the selected control remains stable.
5. Open and close a menu, then confirm TalkBack can continue navigating the visible controls.

## Normal Gameplay Mode

1. Keep the game's built-in reader off and Android TalkBack off.
2. Confirm the larger joystick moves the ranger smoothly in all directions and stops when released.
3. Confirm Interact opens the mission choices.
4. Confirm Jump appears only when relevant and works with one tap.
5. Confirm Rescue appears only in the river-rescue scene.
6. Confirm Look Around is directly available without opening More.
7. Confirm More, Journal, Settings and Game Menu open and close correctly.
8. Complete a short route and check that movement, jumping, swimming, rescue and mission progression still work.

## Report a problem

Record the step number, what you touched or swiped, what you expected, and what happened instead. A short screen recording with TalkBack speech enabled is helpful when the problem is visual or focus-related.
