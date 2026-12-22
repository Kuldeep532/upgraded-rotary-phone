# Scene audio

The game mixes three continuous natural-audio layers with procedural ambience. These layers loop for as long as their story scene remains active, then transition to the next scene profile. Scene changes fade the natural layers toward the next profile.

## Scene profiles

- Dense forest / jungle: rainforest ambience, forest wildlife, wind through trees. If the scene text mentions a nearby stream or river, a gentle water recording is added.
- River: gentle flowing river, a second water texture, and light tree wind.
- Deep river: stronger flowing water, a second river recording, and wind.
- Waterfall: strong river flow, extra flowing-water texture, and forest ambience.
- Storm: heavy rain, lighter rain texture, and wind through trees.
- Ranger hut: lighter rain, distant heavy rain, and soft wind.
- Dawn: forest wildlife, distant gentle river, and wind. A crowd scene replaces the wind layer with a looping crowd atmosphere.

## Natural recordings used

- soundreality-forest-ambience-540695.mp3
- soundreality-nature-forest-sound-537925.mp3
- jarasnat-wind-blowing-trees-290546.mp3
- soundsforyou-wind-in-trees-117477.mp3
- loswin23-flowing-river-623417.mp3
- loswin23-gently-flowing-river-643094.mp3
- freesound_community-flowing-water-67421.mp3
- nickype-river-flow_nature-sound-151039.mp3
- ribhavagrawal-heavy-rain-233883.mp3
- mixkit-light-rain-atmosphere-2474.wav
- mixkit-street-ambience-with-walking-people-375.wav
- u_39xav15uou-lightning-237994.mp3
- mixkit-jump-into-the-water-1180.wav
- mixkit-game-level-completed-2059.wav

## Procedural sound

Code-generated sound remains active for distant water texture, bird calls, thunder body, gentle feedback cues, crowd-like layers, and clapping. River intensity is selected from the current story setting and scene text. It is a scene-context estimate; the current game does not yet have free player movement or true 3D distance tracking.

One-shot events such as a jump splash, lightning strike, or completion cue play once. Continuous ambience loops until the story changes scene. The master sound switch and volume apply to both natural and procedural audio.

Audio file licenses and attribution requirements must be retained according to each original source.
