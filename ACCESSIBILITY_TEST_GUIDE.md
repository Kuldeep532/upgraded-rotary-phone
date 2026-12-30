# Accessibility and Gameplay Test Guide

This is a manual Android phone test. It does not start an automatic build.

## Normal Gameplay Mode

1. Keep the game's Screen Reader Mode off.
2. Use the single joystick on the left to walk. Move it farther from the centre to move faster, and release to stop.
3. Follow the gold mission marker through the forest to the current mission location.
4. Interact becomes useful when you reach the marker. Tap Interact once to open the choices.
5. Tap the option you want once. No extra Select or Confirm button is required.
6. Tap Jump, Rescue or More once when needed.
7. The game pauses while choices are open. There is no forced countdown.

## Game Screen Reader Mode

1. Enable the game's built-in Screen Reader Mode before starting a level. Android TalkBack is a separate service and is not controlled by the game.
2. Use the same single joystick on the left as normal mode. Keep one finger on it and hold while moving from the centre toward the direction you want to travel. Without lifting that finger, slide it to steer left, right, forward or back. Release to stop.
3. There are no separate forward, back, left or right movement buttons. One-finger swipes outside the joystick do not move the player; movement and steering are through the held joystick only.
4. The built-in reader handles touch exploration and action selection outside the joystick area. Touch an action once to hear its name, then double tap the same action within 1.8 seconds to activate it.
5. During a mission decision, swipe to browse the choices and double tap the selected choice. The world remains paused while choices are open.
6. Two-finger swipes browse or repeat spoken guidance. Four-finger shortcuts remain available: left turns the game reader off; right opens exit confirmation; down opens Quick Actions; up reads Mission Guide.
7. Use one screen-reader gesture system at a time during gameplay: Android TalkBack with standard accessible controls, or the game's built-in Game Screen Reader. Their touch gestures can compete if both are active together. The game never enables or disables Android TalkBack.
8. Movement should be about 20 percent slower than normal mode, while remaining responsive.
9. Hold the joystick continuously for smooth movement. Slide the same finger to change direction without lifting it; release to stop. Confirm the avatar does not lag behind the joystick.
10. Test walking off the mountain trail at height: the player should fall to lower ground, hear the fall effect and lose health. Test entering and leaving water: the player should swim and the companion should announce water entry/exit.
11. Test contact with trees and city buildings: collision should play an impact sound and reduce health without an invisible wall preventing all movement.
12. Ordinary movement, narration finishing and scene ambience must not steal focus or cause repeated announcements.
10. In swimming scenes, confirm that the splash is followed by several swimming strokes and a clear exit onto the far bank.

## Physical Mission Locations

- Opening forest chapter: reach the marked trail fork.
- First waterfall chapter scene: follow the winding trail and climb to the mountain lookout.
- River chapter: follow the bank to the marked firm-ground river site. Do not enter moving water to reach the mission marker.
- Storm chapter: reach the marked shelter route.
- Forest recovery chapter: reach the marked work area.
- Final mystery chapter: reach the ranger-station marker.

## Android TalkBack

- TalkBack remains controlled from Android settings. The game never turns it on or off.
- Android TalkBack can be used with the standard accessible controls. The game's built-in reader provides its own touch exploration and spoken guidance.
- Use one reader gesture system at a time during gameplay. If both TalkBack and the game's reader are active, their touch gestures may compete. The game never changes the Android TalkBack setting.

## Report a problem

Note the scene, whether normal mode or Screen Reader Mode was active, the control you touched, what you expected, and what happened. For focus problems, also note whether the touch began on the joystick or on an action control.
