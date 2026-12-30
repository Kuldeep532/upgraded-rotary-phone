# Cinematic scene audio

The game uses the sound recordings already stored in `assets/sounds`, mixed with the procedural audio generator. Scene ambience changes automatically when the story moves to a new setting. Up to six ambience channels allow the outgoing sound bed to fade while the next scene fades in.

## Scene sound profiles

- Jungle: layered forest ambience, wildlife and soft wind. Nearby water is added when the scene text describes a stream or river.
- Bamboo grove: forest atmosphere with more noticeable wind through the trees.
- Autumn forest: forest wildlife with a softer, breezy wind layer.
- Forest night: quieter forest ambience and low wind.
- Meadow: open-air nature ambience with a light breeze.
- Mountain and sunset ridge: exposed hillside wind with distant forest ambience.
- Dawn: birds and forest ambience, gentle river and soft wind.
- River: gentle flowing-water recording with a second quiet water texture.
- Lakeside: gentle water, soft wave ambience with birds and light wind.
- Crystal lake: calm water textures and a very soft wave layer.
- Deep river: stronger flowing river recordings and wind.
- Waterfall: stronger river flow, a second water texture and distant forest ambience.
- Storm: heavy rain, gusting tree wind and lightning/thunder events.
- Ranger hut: quieter rain and wind, with forest ambience underneath.
- Forest-edge city: distant pedestrian ambience, soft hillside wind and a light nature bed. This keeps the city alive without making it feel like a loud traffic-heavy downtown.

## Existing recordings used

- `soundreality-forest-ambience-540695.mp3`
- `soundreality-nature-forest-sound-537925.mp3`
- `jarasnat-wind-blowing-trees-290546.mp3`
- `soundsforyou-wind-in-trees-117477.mp3`
- `loswin23-flowing-river-623417.mp3`
- `loswin23-gently-flowing-river-643094.mp3`
- `freesound_community-flowing-water-67421.mp3`
- `nickype-river-flow_nature-sound-151039.mp3`
- `ribhavagrawal-heavy-rain-233883.mp3`
- `u_39xav15uou-lightning-237994.mp3`
- `mixkit-sea-waves-loop-1196.wav`
- `mixkit-sea-waves-with-birds-loop-1185.wav`
- `mixkit-footsteps-in-the-forest-ground-1230.wav`
- `mixkit-jump-into-the-water-1180.wav`
- `mixkit-street-ambience-with-walking-people-375.wav`
- `mixkit-game-level-completed-2059.wav`
- `sunlight_through_the_canopy.mp3`

## Event sounds

- Ranger movement: forest footsteps.
- River crossing and rescue entry: water splash.
- Storm lightning: lightning strike and low thunder body.
- Story start: a gentle two-note mission alert.
- Story completion: a warm rescue-completion phrase and the existing completion sound.
- Guardian powers: each of the eight exclusive powers has its own original procedural sound signature: portal shimmer, protective pulse, softened time veil, living-vine creak, companion-link duet, rising flight rush, three-tone rescue beacon and a combined guardian chord.
- Power failure: a low, brief warning cue rather than a startling alarm.
- Accessibility and interface cues remain available separately from the cinematic ambience.

The master sound setting and volume control apply to the music, ambience and effects. Procedural power sounds are synthesized in-game and do not copy movie or game recordings. The screen-reader narration remains a separate feature.


## Recorded firearm effects — CC0

These three short recordings are used only when the player deliberately fires at a hostile bandit. They are not played during ordinary exploration.

- `cc0_pistol_9mm.mp3` — ranger sidearm report.
- `cc0_rifle_556.mp3` — ranger carbine report.
- `cc0_shotgun_12ga.mp3` — ranger shotgun report.

Source collection: [The Free Firearm Sound Library](https://opengameart.org/content/the-free-firearm-sound-library).
Recordists: Ben Jaszczak, Brian Nelson, Kevin Heras and Matthew Nanney.
Licence: CC0 1.0 Universal. The source mirror's credits record redistribution permission for these three files.


## Compact adaptive sound system

The gameplay sound layer prioritises procedural variation over adding more recordings. Existing recordings remain in place; the audio work on the current branch adds no new audio files.

The generator can build these reusable sound families from the existing audio engine and short source textures:

1. Forest and canopy ambience.
2. Wind and weather movement.
3. River, waterfall and shoreline water.
4. Footsteps and surface movement.
5. Wildlife calls with varied pitch and timing.
6. Non-verbal crowd murmur with random overlapping voices (no repeated spoken sentence).
7. City traffic pass-bys and distant horns.
8. Airport turbine wash and occasional terminal chime.
9. Rail and metro movement.
10. Light vehicle engine for cars and jeeps.
11. Low diesel engine for trucks, buses and heavy vehicles.
12. Motorcycle, boat and aircraft engine textures.

Vehicle speed is supplied by gameplay movement and changes the generated engine frequency continuously. Engine type chooses a different base register and harmonic balance, so a truck does not need a separate recording for every speed. Crowd and airport details are generated with changing timing and pitch rather than looping a recognisable word or announcement. These are ambience textures, not intelligible crowd dialogue or real airport public-address speech.

The 12 families are logical sound profiles, not 12 additional audio files. Keep the existing master sound and volume controls in charge of all layers.

## Asset licensing

Keep each original source's licence, subscription proof, attribution requirements and permitted distribution scope with the project records. This file records which assets the game references; it is not a substitute for the original licence terms.
