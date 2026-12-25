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

## Android TalkBack Gameplay Mode

1. Turn Android TalkBack on before opening the game.
2. Complete setup. The game's custom reader is used only on setup and menu screens.
3. Start a level. Confirm the game does not intercept gameplay touches or move accessibility focus.
4. Explore the world with the joystick. TalkBack should identify it as "Joystick" and explain that it moves the ranger.
5. Confirm the mission text panel and persistent story text are hidden while exploring.
6. Move through the visible action controls. Confirm TalkBack reads only meaningful names such as Interact, Jump, Rescue and Look Around—not separate left/right movement buttons.
7. Open Interact and verify the mission choices appear only when requested.
8. Choose an option and confirm TalkBack focus remains stable after the scene changes.
9. Walk around for at least two minutes. Confirm there are no repeated focus jumps or duplicate game-reader announcements.
10. Open and close a menu, then confirm TalkBack can continue navigating the visible controls.

## Built-in Reader Setup and Menu Mode

1. With Android TalkBack off, enable the game's built-in reader on the setup or menu screen.
2. Navigate setup and menu controls, confirming focus changes only after deliberate touch or swipe.
3. Start a level and confirm the custom reader stops intercepting touch input so Android TalkBack can own gameplay focus.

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
