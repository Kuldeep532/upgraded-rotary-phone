# Accessibility and Gameplay Test Guide

This is a manual Android phone test. It does not start an automatic build.

## Normal Gameplay Mode

1. Keep the game's Screen Reader Mode off.
2. Use the left joystick to walk continuously. Release it to stop.
3. Follow the gold mission marker through the forest to the current mission location.
4. Interact becomes useful only when you reach the marker. Tap Interact once to open the choices.
5. Tap the option you want once. No extra Select or Confirm button is required.
6. Tap Jump, Rescue or More once when needed.
7. The game pauses while choices are open. There is no forced countdown.

## Game Screen Reader Mode

1. Enable the game's built-in Screen Reader Mode before starting a level. Android TalkBack is a separate service and is not controlled by the game.
2. During gameplay, use the upper 62 percent of the screen as the swipe area. Drag there to walk and use two-finger swipes there to browse controls.
3. The lower control strip is for buttons, not swipes. Touching or dragging across a button must never be counted as a swipe.
4. Direction buttons are single-tap walking controls.
5. Touch Interact, Jump, Rescue, More or a mission choice once to hear its name. Double tap the same control to activate it.
6. The double-tap window is 1.8 seconds. A first tap only focuses and announces the control; it must not accidentally activate it.
7. Use one screen-reader gesture system at a time during gameplay: Android TalkBack with the standard accessible controls, or the game's built-in Game Screen Reader. Their touch gestures can compete if both are active together. The game never enables or disables Android TalkBack.
7. Follow the spoken directions to the glowing gold mission marker. Interact must not open choices before the player reaches the marked location.
8. Movement should be about 20 percent slower than normal mode, while remaining responsive.
9. The game pauses while mission choices are open. The choices must remain available until the player deliberately selects one.
10. Ordinary movement, narration finishing and scene ambience must not steal focus or cause repeated announcements.
11. Try four-finger shortcuts in the upper swipe area: left turns the game reader off; right opens exit confirmation; down opens Quick Actions; up reads Mission Guide.
12. In swimming scenes, confirm that the splash is followed by several swimming strokes and a clear exit onto the far bank.

## Physical Mission Locations

- Opening forest chapter: reach the marked trail fork.
- First waterfall chapter scene: follow the winding trail and climb to the mountain lookout.
- River chapter: follow the bank to the marked firm-ground river site. Do not enter moving water to reach the mission marker.
- Storm chapter: reach the marked shelter route.
- Forest recovery chapter: reach the marked work area.
- Final mystery chapter: reach the ranger-station marker.

## Android TalkBack

- TalkBack remains controlled from Android settings. The game never turns it on or off.
- Android TalkBack can be used with the standard accessible controls. The game's built-in reader provides its own fast gameplay gesture scheme.
- Use one reader gesture system at a time during gameplay. If both TalkBack and the game's reader are active, their touch gestures may compete. The game never changes the Android TalkBack setting.

## Report a problem

Note the scene, whether normal mode or Screen Reader Mode was active, the control you touched, what you expected, and what happened. For focus problems, also note whether the touch began in the upper swipe area or on a button.
