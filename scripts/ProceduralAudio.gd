class_name ProceduralAudio
extends Node
## Combines natural recordings with AudioStreamGenerator effects and ambience.
## Procedural bird calls, filtered water and rain, traffic pass-bys, rail movement, airport turbine beds and crowd layers remain active.
## Every important sound is also shown as a written caption by the HUD.

const MIX_RATE := 44100.0
const BASE_MUSIC_PATH := "res://assets/sounds/sunlight_through_the_canopy.mp3"
const PROCEDURAL_SURFACE_COUNT := 8
const PROCEDURAL_PACE_COUNT := 3
const PROCEDURAL_VARIANTS_PER_PAIR := 64
const PROCEDURAL_MOVEMENT_SEQUENCE_COUNT := PROCEDURAL_SURFACE_COUNT * PROCEDURAL_PACE_COUNT * PROCEDURAL_VARIANTS_PER_PAIR

var enabled: bool = true
var volume: float = 0.7
var _menu_music_allowed: bool = true

var _player: AudioStreamPlayer
var _music_player: AudioStreamPlayer
var _ambient_players: Array[AudioStreamPlayer] = []
var _ambient_gains: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _ambient_targets: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _ambient_paths: Array[String] = ["", "", "", "", "", ""]
var _music_target_gain: float = 0.12
var _effect_players: Array[AudioStreamPlayer] = []
var _effect_index: int = 0
var _ambient_path: String = ""
var _pb: AudioStreamGeneratorPlayback
var _voices: Array = []
var _amb: String = "none"
var _noise_target: float = 0.0
var _noise_gain: float = 0.0
var _lp: float = 0.0
var _chirp_t: float = 2.0
var _crowd_t: float = 3.5
var _traffic_t: float = 2.0
var _rail_t: float = 8.0
var _airport_t: float = 11.0
var _amb_context: String = ""
var _recorded_footstep_count: int = 0
var _vehicle_engine_mode: String = ""
var _vehicle_engine_throttle: float = 0.0
var _vehicle_engine_gain: float = 0.0
var _vehicle_engine_phase: float = 0.0
var _vehicle_engine_noise: float = 0.0
var _fire_crackle_active: bool = false
var _fire_crackle_timer: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "BaseForestMusic"
	var base_music := load(BASE_MUSIC_PATH) as AudioStreamMP3
	if base_music != null:
		base_music.loop = true
		_music_player.stream = base_music
	_music_player.volume_db = linear_to_db(maxf(0.0001, volume * 0.24))
	add_child(_music_player)
	if enabled and _menu_music_allowed and _music_player.stream != null:
		_music_player.play()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = MIX_RATE
	gen.buffer_length = 0.12
	_player = AudioStreamPlayer.new()
	_player.stream = gen
	add_child(_player)
	_player.play()
	_pb = _player.get_stream_playback() as AudioStreamGeneratorPlayback
	for i in 6:
		var ambient_player := AudioStreamPlayer.new()
		ambient_player.name = "NaturalAmbience%d" % i
		add_child(ambient_player)
		_ambient_players.append(ambient_player)
	for i in 4:
		var effect_player := AudioStreamPlayer.new()
		effect_player.name = "NaturalEffect%d" % i
		add_child(effect_player)
		_effect_players.append(effect_player)


func set_fire_active(value: bool) -> void:
	_fire_crackle_active = value
	_fire_crackle_timer = 0.0


func set_vehicle_engine(mode: String, throttle: float = 0.0) -> void:
	var selected := mode.to_lower()
	_vehicle_engine_mode = selected if selected in ["car", "truck", "bike", "aircraft"] else ""
	_vehicle_engine_throttle = clampf(throttle, 0.0, 1.0)


func stop_vehicle_engine() -> void:
	_vehicle_engine_mode = ""
	_vehicle_engine_throttle = 0.0


func set_enabled(value: bool) -> void:
	enabled = value
	if _music_player != null:
		if enabled and _menu_music_allowed and _music_player.stream != null and not _music_player.playing:
			_music_player.play()
		elif (not enabled or not _menu_music_allowed) and _music_player.playing:
			_music_player.stop()
	if not enabled:
		for player in _ambient_players:
			player.stop()
		for player in _effect_players:
			player.stop()


func begin_gameplay() -> void:
	_menu_music_allowed = false
	_music_target_gain = 0.0
	if _music_player != null and _music_player.playing:
		_music_player.stop()


func stop_ambience() -> void:
	_amb = "none"
	_noise_target = 0.0
	_noise_gain = 0.0
	for i in _ambient_players.size():
		_ambient_targets[i] = 0.0
		_ambient_gains[i] = 0.0
		_ambient_players[i].stop()
		_ambient_players[i].stream = null
		_ambient_paths[i] = ""


func set_ambience(kind: String, scene_text: String = "") -> void:
	_amb = kind
	_amb_context = scene_text.to_lower()
	var layers: Array = []
	var text_key := scene_text.to_lower()
	match kind:
		"desert":
			layers = [["res://assets/sounds/jarasnat-wind-blowing-trees-290546.mp3", 0.18], ["res://assets/sounds/soundsforyou-wind-in-trees-117477.mp3", 0.12]]
		"jungle":
			layers = [["res://assets/sounds/soundreality-forest-ambience-540695.mp3", 0.58], ["res://assets/sounds/soundreality-nature-forest-sound-537925.mp3", 0.28], ["res://assets/sounds/jarasnat-wind-blowing-trees-290546.mp3", 0.12]]
			if text_key.contains("river") or text_key.contains("stream") or text_key.contains("water"):
				layers.append(["res://assets/sounds/loswin23-gently-flowing-river-643094.mp3", 0.16])
		"bamboo_grove":
			layers = [["res://assets/sounds/soundreality-forest-ambience-540695.mp3", 0.42], ["res://assets/sounds/soundsforyou-wind-in-trees-117477.mp3", 0.30], ["res://assets/sounds/soundreality-nature-forest-sound-537925.mp3", 0.18]]
		"autumn_forest":
			layers = [["res://assets/sounds/soundreality-forest-ambience-540695.mp3", 0.46], ["res://assets/sounds/jarasnat-wind-blowing-trees-290546.mp3", 0.22], ["res://assets/sounds/soundreality-nature-forest-sound-537925.mp3", 0.16]]
		"forest_night":
			layers = [["res://assets/sounds/soundreality-forest-ambience-540695.mp3", 0.28], ["res://assets/sounds/soundsforyou-wind-in-trees-117477.mp3", 0.12]]
		"meadow":
			layers = [["res://assets/sounds/soundreality-nature-forest-sound-537925.mp3", 0.34], ["res://assets/sounds/soundsforyou-wind-in-trees-117477.mp3", 0.12]]
		"mountain", "sunset_ridge":
			layers = [["res://assets/sounds/soundsforyou-wind-in-trees-117477.mp3", 0.34], ["res://assets/sounds/soundreality-forest-ambience-540695.mp3", 0.16]]
		"river":
			layers = [["res://assets/sounds/loswin23-gently-flowing-river-643094.mp3", 0.56], ["res://assets/sounds/freesound_community-flowing-water-67421.mp3", 0.22], ["res://assets/sounds/soundsforyou-wind-in-trees-117477.mp3", 0.08]]
		"lakeside":
			layers = [["res://assets/sounds/loswin23-gently-flowing-river-643094.mp3", 0.34], ["res://assets/sounds/mixkit-sea-waves-with-birds-loop-1185.wav", 0.24], ["res://assets/sounds/soundsforyou-wind-in-trees-117477.mp3", 0.08]]
		"crystal_lake":
			layers = [["res://assets/sounds/loswin23-gently-flowing-river-643094.mp3", 0.36], ["res://assets/sounds/freesound_community-flowing-water-67421.mp3", 0.18], ["res://assets/sounds/mixkit-sea-waves-loop-1196.wav", 0.12]]
		"deep_river":
			layers = [["res://assets/sounds/loswin23-flowing-river-623417.mp3", 0.68], ["res://assets/sounds/nickype-river-flow_nature-sound-151039.mp3", 0.30], ["res://assets/sounds/jarasnat-wind-blowing-trees-290546.mp3", 0.12]]
		"waterfall":
			layers = [["res://assets/sounds/loswin23-flowing-river-623417.mp3", 0.72], ["res://assets/sounds/freesound_community-flowing-water-67421.mp3", 0.34], ["res://assets/sounds/soundreality-nature-forest-sound-537925.mp3", 0.12]]
		"forest_city", "city", "city_edge", "urban":
			# City voices and traffic are generated dynamically below; avoid a recognisable looping crowd recording.
			layers = [["res://assets/sounds/soundsforyou-wind-in-trees-117477.mp3", 0.13], ["res://assets/sounds/soundreality-nature-forest-sound-537925.mp3", 0.06]]
		"airport":
			# Airport crowd, terminal announcements and distant turbine wash are synthesised dynamically.
			layers = [["res://assets/sounds/soundsforyou-wind-in-trees-117477.mp3", 0.05]]
		"storm":
			layers = [["res://assets/sounds/ribhavagrawal-heavy-rain-233883.mp3", 0.62], ["res://assets/sounds/jarasnat-wind-blowing-trees-290546.mp3", 0.30], ["res://assets/sounds/soundreality-forest-ambience-540695.mp3", 0.08]]
		"hut":
			layers = [["res://assets/sounds/ribhavagrawal-heavy-rain-233883.mp3", 0.22], ["res://assets/sounds/soundsforyou-wind-in-trees-117477.mp3", 0.08], ["res://assets/sounds/soundreality-forest-ambience-540695.mp3", 0.10]]
		"dawn":
			layers = [["res://assets/sounds/soundreality-nature-forest-sound-537925.mp3", 0.40], ["res://assets/sounds/loswin23-gently-flowing-river-643094.mp3", 0.16], ["res://assets/sounds/soundsforyou-wind-in-trees-117477.mp3", 0.10]]
		_:
			layers = [["res://assets/sounds/soundreality-forest-ambience-540695.mp3", 0.24]]
	if (text_key.contains("crowd") or text_key.contains("applaud") or text_key.contains("rescue team")) and kind not in ["city", "urban", "forest_city", "city_edge", "airport"]:
		# Contextual crowd texture is synthesised later; no repeated recorded voices.
		_noise_target = maxf(_noise_target, 0.035)
	# Fade old layers out while new layers fade in; six channels allow a short overlap.
	for i in _ambient_targets.size():
		_ambient_targets[i] = 0.0
	for layer in layers:
		var path := String(layer[0])
		var gain := float(layer[1])
		if not ResourceLoader.exists(path):
			continue
		var slot := _ambient_paths.find(path)
		if slot < 0:
			slot = -1
			for i in _ambient_players.size():
				if _ambient_targets[i] <= 0.0 and _ambient_gains[i] < 0.025:
					slot = i
					break
			if slot < 0:
				var quietest := 999.0
				for i in _ambient_players.size():
					if _ambient_gains[i] < quietest:
						quietest = _ambient_gains[i]
						slot = i
				_ambient_players[slot].stop()
				_ambient_gains[slot] = 0.0
				var stream: AudioStream = load(path) as AudioStream
				if stream is AudioStreamMP3:
					(stream as AudioStreamMP3).loop = true
				elif stream is AudioStreamWAV:
					(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
				_ambient_players[slot].stream = stream
				_ambient_paths[slot] = path
		if _ambient_players[slot].stream != null and enabled and not _ambient_players[slot].playing:
			_ambient_players[slot].play()
		_ambient_targets[slot] = gain
	_music_target_gain = 0.0
	_noise_target = 0.12 if kind in ["river", "deep_river", "waterfall"] else (0.09 if kind == "storm" else 0.025)
	if kind == "jungle" and (text_key.contains("stream") or text_key.contains("river") or text_key.contains("water")):
		_noise_target = 0.055
	_chirp_t = _rng.randf_range(2.0, 4.0)

func play_wildlife_call(species: String, distance: float = 0.0) -> void:
	if not enabled:
		return
	var name := species.to_lower()
	var attenuation := clampf(1.0 - distance / 17.0, 0.12, 1.0)
	var gain := 0.24 * attenuation
	# Calls are short, varied phrases rather than one repeated synthetic beep.
	if name.contains("parakeet") or name.contains("parrot"):
		_bird_phrase([1180.0, 1640.0, 1320.0, 1880.0], gain, 0.92)
	elif name.contains("peafowl") or name.contains("peacock"):
		_bird_phrase([720.0, 980.0, 760.0], gain * 0.9, 1.12)
	elif name.contains("hornbill"):
		_bird_phrase([560.0, 740.0, 610.0], gain * 0.82, 0.78)
	elif name.contains("kingfisher"):
		_bird_phrase([2050.0, 2480.0, 2180.0], gain * 0.78, 0.58)
	elif name.contains("bulbul") or name.contains("flycatcher") or name.contains("roller"):
		_bird_phrase([1450.0, 1920.0, 1720.0, 2240.0], gain * 0.82, 0.7)
	elif name.contains("owl"):
		_voice(420.0, 0.42, gain, 0.0, 9)
		_voice(350.0, 0.38, gain * 0.72, 0.52, 9)
	elif name.contains("dinosaur") or name.contains("tyrannosaur") or name.contains("t_rex") or name.contains("dino") or name.contains("saurus") or name.contains("saur"):
		_voice(42.0, 1.7, gain * 0.95, 0.0, 2)
		_voice(68.0, 1.25, gain * 0.82, 0.12, 3)
		_voice(112.0, 0.82, gain * 0.56, 0.28, 4)
		_voice(190.0, 0.44, gain * 0.28, 0.5, 5)
		_voice(54.0, 1.1, gain * 0.62, 0.72, 2)
	elif name.contains("lion"):
		_voice(82.0, 1.15, gain * 0.82, 0.0, 6)
		_voice(118.0, 0.9, gain * 0.58, 0.12, 6)
		_voice(240.0, 0.58, gain * 0.26, 0.28, 6)
	elif name.contains("tiger"):
		_voice(68.0, 0.82, gain * 0.78, 0.0, 7)
		_voice(155.0, 0.5, gain * 0.5, 0.14, 7)
		_voice(420.0, 0.24, gain * 0.28, 0.72, 8)
	elif name.contains("bear"):
		_voice(105.0, 0.42, gain * 0.82, 0.0, 8)
		_voice(145.0, 0.3, gain * 0.5, 0.38, 8)
	elif name.contains("crocodile") or name.contains("alligator"):
		_voice(72.0, 0.42, gain * 0.82, 0.0, 3)
		_voice(118.0, 0.22, gain * 0.56, 0.24, 4)
	elif name.contains("boar") or name.contains("pig"):
		_voice(138.0, 0.24, gain * 0.76, 0.0, 8)
		_voice(205.0, 0.16, gain * 0.52, 0.2, 9)
	elif name.contains("wolf") or name.contains("jackal") or name.contains("hyena"):
		_voice(210.0, 0.6, gain * 0.72, 0.0, 7)
		_voice(330.0, 0.36, gain * 0.44, 0.22, 8)
	elif name.contains("frog") or name.contains("toad"):
		_voice(280.0, 0.24, gain, 0.0, 10)
		_voice(310.0, 0.22, gain * 0.72, 0.32, 10)
	elif name.contains("deer") or name.contains("antelope") or name.contains("blackbuck"):
		_voice(620.0, 0.16, gain * 0.65, 0.0, 9)
	elif name.contains("elephant"):
		_voice(260.0, 0.75, gain * 0.82, 0.0, 8)
		_voice(520.0, 0.3, gain * 0.35, 0.35, 8)
	elif name.contains("monkey") or name.contains("langur") or name.contains("macaque"):
		_voice(680.0, 0.24, gain, 0.0, 10)
		_voice(880.0, 0.18, gain * 0.72, 0.28, 10)
	elif name.contains("fox") or name.contains("dhole") or name.contains("otter") or name.contains("civet") or name.contains("mongoose"):
		_voice(310.0, 0.24, gain * 0.72, 0.0, 7)
		_voice(470.0, 0.18, gain * 0.48, 0.19, 8)
		_voice(245.0, 0.28, gain * 0.36, 0.42, 7)
	elif name.contains("leopard") or name.contains("fishing cat") or name.contains("rusty-spotted cat"):
		_voice(92.0, 0.48, gain * 0.72, 0.0, 6)
		_voice(185.0, 0.25, gain * 0.52, 0.16, 7)
		_voice(340.0, 0.16, gain * 0.24, 0.38, 8)
	elif name.contains("bison") or name.contains("gaur") or name.contains("tahr") or name.contains("nilgai") or name.contains("blackbuck"):
		_voice(88.0, 0.62, gain * 0.7, 0.0, 6)
		_voice(142.0, 0.32, gain * 0.46, 0.22, 3)
	elif name.contains("stag") or name.contains("barasingha") or name.contains("musk deer") or name.contains("swamp deer"):
		_voice(560.0, 0.20, gain * 0.6, 0.0, 9)
		_voice(720.0, 0.13, gain * 0.36, 0.23, 9)
	elif name.contains("turtle") or name.contains("tortoise"):
		_voice(190.0, 0.12, gain * 0.26, 0.0, 3)
	elif name.contains("lizard") or name.contains("monitor"):
		_voice(260.0, 0.11, gain * 0.34, 0.0, 4)
		_voice(390.0, 0.08, gain * 0.18, 0.12, 4)
	elif name.contains("eagle") or name.contains("kite") or name.contains("shikra") or name.contains("griffon") or name.contains("raptor"):
		_bird_phrase([880.0, 1160.0, 940.0], gain * 0.68, 0.9)
	elif name.contains("crane") or name.contains("stork") or name.contains("heron") or name.contains("cormorant") or name.contains("skimmer"):
		_bird_phrase([620.0, 840.0, 690.0], gain * 0.62, 1.08)
	elif name.contains("moth") or name.contains("butterfly") or name.contains("dragonfly") or name.contains("firefly"):
		_voice(1500.0, 0.045, gain * 0.16, 0.0, 5)
		_voice(1820.0, 0.035, gain * 0.12, 0.16, 5)
	else:
		_bird_phrase([1540.0, 2120.0, 1760.0], gain * 0.72, 0.64)


func _bird_phrase(pitches: Array, gain: float, phrase_scale: float = 1.0) -> void:
	var delay := 0.0
	for index in range(pitches.size()):
		var pitch := float(pitches[index]) * _rng.randf_range(0.94, 1.06)
		var duration := _rng.randf_range(0.075, 0.15) * phrase_scale
		var note_gain := gain * _rng.randf_range(0.58, 0.92)
		_voice(pitch, duration, note_gain, delay, 5)
		delay += duration + _rng.randf_range(0.045, 0.13)
	# A quieter answering chirp gives the call a little depth without filling the mix.
	if pitches.size() >= 3 and _rng.randf() < 0.72:
		var answer := float(pitches[0]) * _rng.randf_range(1.12, 1.28)
		_voice(answer, 0.09 * phrase_scale, gain * 0.28, delay + 0.12, 5)


func _play_natural(path: String, gain: float = 1.0) -> void:
	if not enabled or not ResourceLoader.exists(path):
		return
	var stream := load(path) as AudioStream
	if stream == null:
		return
	var player: AudioStreamPlayer = _effect_players[_effect_index]
	_effect_index = (_effect_index + 1) % _effect_players.size()
	player.stop()
	player.stream = stream
	player.volume_db = linear_to_db(maxf(0.0001, volume * gain))
	player.play()


func play_cue(cue_name: String) -> void:
	if not enabled:
		return
	match cue_name:
		"snake_hiss":
			_voice(680.0, 0.42, 0.13, 0.0, 4)
			_voice(1240.0, 0.28, 0.08, 0.04, 4)
		"snake_bite":
			_voice(1450.0, 0.035, 0.22, 0.0, 4)
			_voice(210.0, 0.16, 0.25, 0.018, 2)
			_voice(92.0, 0.24, 0.16, 0.045, 2)
		"scorpion_sting":
			_voice(1180.0, 0.045, 0.18, 0.0, 5)
			_voice(320.0, 0.12, 0.16, 0.025, 4)
			_voice(150.0, 0.18, 0.12, 0.06, 2)
		"nagini_arrive":
			_voice(196.0, 0.34, 0.12, 0.0, 2)
			_voice(392.0, 0.28, 0.12, 0.06, 5)
			_voice(587.0, 0.32, 0.10, 0.12, 5)
			_voice(784.0, 0.38, 0.08, 0.18, 5)
		"wildlife_attack":
			_voice(105.0, 0.15, 0.18, 0.0, 2)
			_voice(260.0, 0.08, 0.12, 0.035, 4)
		"well_fall":
			_voice(72.0, 0.42, 0.24, 0.0, 2)
			_voice(138.0, 0.28, 0.16, 0.06, 3)
			_voice(320.0, 0.14, 0.08, 0.18, 4)
		"desert_wind":
			_voice(82.0, 1.1, 0.055, 0.0, 4)
			_voice(164.0, 0.8, 0.025, 0.08, 4)
		"web_swing":
			# Original synthetic web-line snap and airy movement; not a film recording.
			_voice(1480.0, 0.045, 0.22, 0.0, 5)
			_voice(920.0, 0.16, 0.18, 0.035, 4)
			_voice(260.0, 0.32, 0.16, 0.08, 2)
		"web_shot":
			_voice(1760.0, 0.035, 0.2, 0.0, 5)
			_voice(1120.0, 0.085, 0.18, 0.025, 4)
			_voice(420.0, 0.14, 0.16, 0.06, 3)
		"fairy_magic":
			_voice(880.0, 0.18, 0.12, 0.0, 5)
			_voice(1320.0, 0.22, 0.1, 0.045, 5)
			_voice(1760.0, 0.28, 0.08, 0.09, 5)
		"verdant_rift":
			# Portal opening: a soft rising shimmer followed by a short airy release.
			_voice(310.0, 0.34, 0.20, 0.0, 2)
			_voice(520.0, 0.28, 0.16, 0.035, 5)
			_voice(780.0, 0.22, 0.13, 0.075, 5)
			_voice(1180.0, 0.16, 0.09, 0.12, 5)
			_voice(190.0, 0.20, 0.12, 0.18, 4)
		"guardian_pulse":
			# A rounded outward pulse with a bright, readable edge.
			_voice(92.0, 0.42, 0.24, 0.0, 2)
			_voice(184.0, 0.34, 0.18, 0.025, 2)
			_voice(620.0, 0.22, 0.14, 0.055, 5)
			_voice(930.0, 0.18, 0.08, 0.09, 5)
		"chrono_veil":
			# Time veil: descending, softened tones rather than a harsh alarm.
			_voice(1040.0, 0.30, 0.13, 0.0, 5)
			_voice(780.0, 0.34, 0.12, 0.08, 5)
			_voice(520.0, 0.38, 0.10, 0.16, 5)
			_voice(260.0, 0.42, 0.09, 0.24, 2)
		"nature_bind":
			# Living vines: gentle woody creak and leaf-like noise texture.
			_voice(145.0, 0.32, 0.18, 0.0, 3)
			_voice(225.0, 0.24, 0.13, 0.06, 3)
			_voice(680.0, 0.10, 0.08, 0.12, 4)
			_voice(920.0, 0.08, 0.06, 0.20, 4)
		"aegis_link":
			# Two warm tones answer one another to represent the companion bond.
			_voice(392.0, 0.48, 0.16, 0.0, 1)
			_voice(587.0, 0.52, 0.14, 0.16, 1)
			_voice(784.0, 0.42, 0.10, 0.32, 5)
			_voice(196.0, 0.55, 0.09, 0.0, 1)
		"skybreak_flight":
			# Air rush with a smooth upward lift; no sudden high-volume burst.
			_voice(110.0, 0.52, 0.16, 0.0, 4)
			_voice(260.0, 0.42, 0.12, 0.035, 4)
			_voice(440.0, 0.34, 0.13, 0.08, 5)
			_voice(660.0, 0.28, 0.10, 0.13, 5)
			_voice(880.0, 0.22, 0.07, 0.18, 5)
		"flight_launch":
			# A recorded game jump transient layered with a restrained airy rise.
			_play_natural("res://assets/sounds/mixkit-player-jumping-in-a-video-game-2043.wav", 0.38)
			_voice(180.0, 0.22, 0.11, 0.0, 3)
			_voice(360.0, 0.28, 0.08, 0.05, 4)
		"soft_landing":
			# A soft double-contact landing, designed to remain clear without a sharp thud.
			_voice(92.0, 0.11, 0.16, 0.0, 2)
			_voice(196.0, 0.09, 0.10, 0.055, 3)
			_notes([[523.0, 0.07], [659.0, 0.11]], 0.12)
		"teleport_arrive":
			# A gentle arrival signature distinct from the rising portal-opening sound.
			_notes([[392.0, 0.08], [587.0, 0.10], [784.0, 0.18]], 0.2)
			_voice(130.0, 0.12, 0.09, 0.0, 2)
		"fire_ignite":
			# Controlled campfire ignition: a soft crackle and warm, brief resonance.
			_voice(125.0, 0.13, 0.12, 0.0, 7)
			_voice(185.0, 0.10, 0.10, 0.035, 7)
			_voice(440.0, 0.18, 0.07, 0.07, 5)
		"kavya_flame":
			# Fictional flame burst: a restrained airy ignition and warm energy tail.
			_voice(92.0, 0.16, 0.16, 0.0, 2)
			_voice(210.0, 0.12, 0.12, 0.025, 8)
			_voice(480.0, 0.18, 0.09, 0.055, 5)
			_voice(760.0, 0.10, 0.06, 0.11, 5)
		"rescue_beacon":
			# Three evenly spaced locator tones are easy to distinguish from warnings.
			_voice(660.0, 0.12, 0.16, 0.0, 5)
			_voice(880.0, 0.12, 0.16, 0.22, 5)
			_voice(1100.0, 0.24, 0.17, 0.44, 5)
		"nexus_surge":
			# A broad, warm chord layers Kuldeep's and Niharika's guardian energy.
			_voice(98.0, 0.62, 0.18, 0.0, 2)
			_voice(392.0, 0.48, 0.15, 0.0, 1)
			_voice(494.0, 0.52, 0.13, 0.08, 1)
			_voice(587.0, 0.58, 0.12, 0.16, 1)
			_voice(784.0, 0.46, 0.09, 0.24, 5)
		"rescue_success":
			# A reassuring completion cue, distinct from the generic menu success sound.
			_notes([[440.0, 0.10], [554.0, 0.12], [659.0, 0.18], [880.0, 0.28]], 0.34)
		"mission_alert":
			# Two low-mid notes signal a new objective without a startling siren.
			_notes([[294.0, 0.14], [392.0, 0.20]], 0.28)
		"vehicle_engine":
			_voice(58.0, 0.9, 0.28, 0.0, 2)
			_voice(86.0, 0.7, 0.2, 0.08, 3)
			_voice(132.0, 0.5, 0.13, 0.2, 4)
		"vehicle_engine_diesel":
			_voice(42.0, 1.1, 0.32, 0.0, 2)
			_voice(66.0, 0.9, 0.22, 0.1, 3)
			_voice(98.0, 0.6, 0.12, 0.24, 4)
		"vehicle_engine_truck":
			_voice(34.0, 1.25, 0.34, 0.0, 6)
			_voice(52.0, 1.0, 0.24, 0.09, 3)
			_voice(78.0, 0.72, 0.14, 0.22, 2)
			_voice(118.0, 0.42, 0.07, 0.38, 4)
		"vehicle_engine_bike":
			_voice(112.0, 0.65, 0.25, 0.0, 5)
			_voice(168.0, 0.42, 0.16, 0.1, 5)
			_voice(224.0, 0.28, 0.1, 0.2, 4)
		"vehicle_engine_boat":
			_voice(46.0, 1.3, 0.26, 0.0, 3)
			_voice(72.0, 0.9, 0.18, 0.12, 4)
			_voice(118.0, 0.55, 0.1, 0.24, 5)
		"vehicle_engine_heavy":
			_voice(34.0, 1.35, 0.34, 0.0, 2)
			_voice(58.0, 1.0, 0.24, 0.1, 3)
			_voice(86.0, 0.72, 0.15, 0.2, 4)
		"vehicle_aircraft":
			_voice(52.0, 2.4, 0.24, 0.0, 2)
			_voice(74.0, 2.0, 0.16, 0.1, 3)
			_voice(108.0, 1.7, 0.1, 0.22, 4)
			_voice(236.0, 1.8, 0.045, 0.04, 5)
			_voice(472.0, 1.4, 0.028, 0.11, 5)
			_voice(940.0, 0.75, 0.012, 0.2, 4)
		"thunder":
			_play_natural("res://assets/sounds/u_39xav15uou-lightning-237994.mp3", 0.75)
			_voices.append({"f": 48.0, "dur": 2.2, "vol": 0.55, "delay": 0.0, "t": 0.0, "ph": 0.0, "kind": 2, "n": 0.0})
		"jump", "splash":
			_play_natural("res://assets/sounds/mixkit-jump-into-the-water-1180.wav", 0.85)
		"dinosaur_roar":
			play_wildlife_call("dinosaur", 0.0)
		"fight_swing":
			_voice(310.0, 0.11, 0.24, 0.0, 4)
			_voice(520.0, 0.075, 0.13, 0.035, 5)
			_voice(760.0, 0.045, 0.07, 0.065, 5)
		"fight_impact":
			_voice(68.0, 0.22, 0.42, 0.0, 2)
			_voice(104.0, 0.16, 0.26, 0.025, 3)
			_voice(205.0, 0.09, 0.12, 0.07, 4)
		"combat_swing":
			_play_natural("res://assets/sounds/punch.ogg", 0.58)
		"combat_hit":
			_play_natural("res://assets/sounds/armor-hit.ogg", 0.55)
		"combat_block":
			_play_natural("res://assets/sounds/shield-block.ogg", 0.58)
		"combat_enemy_down":
			_play_natural("res://assets/sounds/body-fall.ogg", 0.46)
		"guardian_shot":
			# Fictional energy launcher: a soft, clearly synthetic pulse.
			_voice(980.0, 0.045, 0.22, 0.0, 5)
			_voice(620.0, 0.12, 0.34, 0.025, 4)
			_voice(180.0, 0.09, 0.2, 0.045, 2)
		"gunshot_realistic":
			# Realistic-style transient built from procedural noise, not a firearm recording.
			_voice(1180.0, 0.035, 0.52, 0.0, 4)
			_voice(720.0, 0.052, 0.34, 0.006, 4)
			_voice(92.0, 0.19, 0.46, 0.0, 2)
			_voice(165.0, 0.12, 0.24, 0.025, 2)
			_voice(540.0, 0.075, 0.12, 0.045, 5)
		"firearm_pistol":
			_play_natural("res://assets/sounds/cc0_pistol_9mm.mp3", 0.58)
		"firearm_rifle":
			_play_natural("res://assets/sounds/cc0_rifle_556.mp3", 0.54)
		"firearm_shotgun":
			_play_natural("res://assets/sounds/cc0_shotgun_12ga.mp3", 0.52)
		"guardian_shot_resonance":
			_voice(540.0, 0.1, 0.28, 0.0, 5)
			_voice(860.0, 0.16, 0.22, 0.045, 5)
			_voice(260.0, 0.13, 0.2, 0.09, 2)
		"guardian_shot_arc":
			_voice(1180.0, 0.08, 0.24, 0.0, 5)
			_voice(1420.0, 0.11, 0.18, 0.04, 5)
			_voice(340.0, 0.16, 0.2, 0.08, 3)
		"guardian_hit":
			_voice(92.0, 0.2, 0.34, 0.0, 2)
			_voice(240.0, 0.12, 0.18, 0.035, 4)
		"guardian_damage":
			_voice(74.0, 0.18, 0.28, 0.0, 2)
			_voice(155.0, 0.12, 0.16, 0.04, 3)
		"daisy_bark":
			_voice(360.0, 0.12, 0.22, 0.0, 7)
			_voice(520.0, 0.08, 0.16, 0.04, 7)
			_voice(290.0, 0.1, 0.14, 0.12, 7)
		"footstep":
			play_footstep("dirt")

		"crowd":
			# Generate a changing, non-verbal crowd bed; do not loop one recognisable spoken phrase.
			for i in 18:
				var base := _rng.randf_range(105.0, 245.0)
				_voice(base, _rng.randf_range(1.8, 3.2), _rng.randf_range(0.025, 0.055), _rng.randf_range(0.0, 0.45), 3)
		"clap":
			for i in 18:
				_voice(_rng.randf_range(900.0, 2400.0), _rng.randf_range(0.025, 0.07), _rng.randf_range(0.035, 0.09), _rng.randf_range(0.0, 0.75), 4)
		"success":
			_play_natural("res://assets/sounds/mixkit-game-level-completed-2059.wav", 0.7)
			_notes([[523.0, 0.12], [659.0, 0.12], [784.0, 0.12], [1047.0, 0.35]])
		"focus":
			# A very short, quiet piano-like tick for navigation focus.
			_notes([[880.0, 0.035]], 0.12)
		"click":
			_notes([[620.0, 0.035], [820.0, 0.045]], 0.16)
		"choice":
			_notes([[440.0, 0.07], [554.0, 0.09]], 0.30)
		"open":
			_notes([[392.0, 0.09], [587.0, 0.12]], 0.26)
		"door_open":
			# Procedural wooden latch, hinge creak and a soft door movement tail.
			_voice(118.0, 0.22, 0.19, 0.0, 3)
			_voice(245.0, 0.34, 0.12, 0.045, 8)
			_voice(620.0, 0.08, 0.07, 0.24, 4)
		"door_close":
			# A restrained wooden thump with a short latch click.
			_voice(74.0, 0.16, 0.22, 0.0, 2)
			_voice(155.0, 0.10, 0.12, 0.025, 3)
			_voice(720.0, 0.035, 0.08, 0.10, 5)
		"gate_open":
			_voice(92.0, 0.28, 0.16, 0.0, 3)
			_voice(185.0, 0.22, 0.12, 0.06, 4)
			_voice(440.0, 0.07, 0.08, 0.22, 5)
		"gate_close":
			_voice(68.0, 0.20, 0.20, 0.0, 2)
			_voice(138.0, 0.13, 0.12, 0.04, 3)
			_voice(520.0, 0.04, 0.07, 0.12, 5)
		"menu_open":
			_notes([[392.0, 0.07], [523.0, 0.09]], 0.22)
		"menu_back":
			_notes([[523.0, 0.07], [392.0, 0.09]], 0.20)
		"movement_step":
			# Soft low-mid wood-and-earth cue; deliberately quieter than mission audio.
			_voice(_rng.randf_range(74.0, 88.0), 0.055, 0.12, 0.0, 4)
			_voice(_rng.randf_range(150.0, 180.0), 0.028, 0.045, 0.006, 4)
		"action_ready":
			_notes([[587.0, 0.045], [784.0, 0.065]], 0.20)
		"warning_soft":
			# A calm, two-note warning without a siren or sudden bass burst.
			_notes([[330.0, 0.10], [277.0, 0.16]], 0.22)
		"power_ready":
			_notes([[440.0, 0.08], [659.0, 0.10], [880.0, 0.14]], 0.22)
		"power_activate":
			_notes([[392.0, 0.08], [587.0, 0.09], [784.0, 0.16]], 0.24)
		"heal":
			_notes([[523.0, 0.10], [659.0, 0.14]], 0.20)
		"discovery":
			_notes([[659.0, 0.08], [784.0, 0.1], [988.0, 0.18]], 0.24)
		"warning":
			_notes([[220.0, 0.16], [196.0, 0.22]], 0.34)
		"water":
			_voice(520.0, 0.6, 0.12, 0.0, 1)
		"good":
			_notes([[523.0, 0.1], [659.0, 0.1], [784.0, 0.18]])
		"tip":
			_notes([[330.0, 0.14], [294.0, 0.2]], 0.4)
		"city_market":
			# Six quiet synthetic layers suggest a lively market without recorded crowd loops.
			_voice(118.0, 0.42, 0.035, 0.0, 7)
			_voice(176.0, 0.36, 0.028, 0.07, 7)
			_voice(264.0, 0.30, 0.025, 0.14, 6)
			_voice(352.0, 0.24, 0.022, 0.21, 6)
			_voice(528.0, 0.18, 0.018, 0.28, 5)
			_voice(704.0, 0.14, 0.014, 0.35, 5)
		"city_engine":
			_voice(62.0, 0.48, 0.12, 0.0, 3)
			_voice(94.0, 0.36, 0.09, 0.04, 3)
			_voice(148.0, 0.24, 0.06, 0.09, 4)
		"city_horn":
			_notes([[392.0, 0.16], [349.0, 0.20]], 0.12)
		"shop_purchase":
			_notes([[659.0, 0.05], [784.0, 0.07], [988.0, 0.10]], 0.18)
		"calm":
			_voice(220.0, 3.0, 0.22, 0.0, 1)
			_voice(277.0, 3.0, 0.16, 0.2, 1)
			_voice(330.0, 3.0, 0.14, 0.4, 1)


func play_footstep(surface: String = "dirt") -> void:
	if not enabled:
		return
	var profile := surface.to_lower()
	var gain := 0.24
	var low := 72.0
	var grit := 0.0
	match profile:
		"mud", "muddy", "wet_soil", "slick_mud":
			gain = 0.32
			low = 58.0
			grit = 0.22
		"slick_ice":
			gain = 0.26
			low = 190.0
			grit = 0.05
		"stone", "paved", "rock", "slick_rock":
			gain = 0.30
			low = 145.0
			grit = 0.10
		"gravel", "pebbles":
			gain = 0.30
			low = 92.0
			grit = 0.42
		"wood", "bridge":
			gain = 0.28
			low = 112.0
			grit = 0.08
		"water", "shallow_water":
			_voice(210.0, 0.11, 0.22, 0.0, 4)
			_voice(680.0, 0.055, 0.12, 0.008, 4)
			_voice(1180.0, 0.035, 0.06, 0.018, 4)
			return
		"grass", "leaves":
			gain = 0.22
			low = 82.0
			grit = 0.30
		_: # compacted forest earth
			gain = 0.25
			low = 76.0
	_voice(low, 0.075, gain, 0.0, 4)
	_voice(low * 1.8, 0.035, gain * 0.22, 0.006, 4)
	if grit > 0.0:
		_voice(420.0 + grit * 280.0, 0.045, gain * grit, 0.012, 4)


func get_procedural_movement_sequence_count() -> int:
	# Eight surfaces x three movement paces x sixty-four timbral variations.
	return PROCEDURAL_MOVEMENT_SEQUENCE_COUNT


func play_movement_step(surface: String = "dirt", pace: String = "walk") -> void:
	if not enabled:
		return
	var profile := surface.to_lower()
	var movement := pace.to_lower()
	if movement not in ["walk", "run", "sprint"]:
		movement = "walk"
	var base_frequency := 76.0
	var texture_gain := 0.20
	var surface_grit := 0.18
	match profile:
		"mud", "muddy", "wet_soil", "slick_mud":
			base_frequency = 56.0
			texture_gain = 0.25
			surface_grit = 0.34
		"slick_ice":
			base_frequency = 205.0
			texture_gain = 0.16
			surface_grit = 0.04
		"stone", "paved", "rock", "slick_rock":
			base_frequency = 142.0
			texture_gain = 0.24
			surface_grit = 0.12
		"gravel", "pebbles":
			base_frequency = 94.0
			texture_gain = 0.25
			surface_grit = 0.48
		"wood", "bridge":
			base_frequency = 112.0
			texture_gain = 0.23
			surface_grit = 0.10
		"water", "shallow_water":
			base_frequency = 188.0
			texture_gain = 0.18
			surface_grit = 0.62
		"grass", "leaves":
			base_frequency = 82.0
			texture_gain = 0.19
			surface_grit = 0.42
		"snow":
			base_frequency = 68.0
			texture_gain = 0.18
			surface_grit = 0.28
	var variant := _rng.randi_range(0, PROCEDURAL_VARIANTS_PER_PAIR - 1)
	var pitch_variation := 0.88 + float((variant * 7) % 23) * 0.011
	var timing_variation := float((variant * 5) % 9) * 0.0025
	var pace_gain := 1.0
	var pace_duration := 0.075
	var extra_layers := 0
	match movement:
		"run":
			pace_gain = 0.92
			pace_duration = 0.052
			extra_layers = 1
		"sprint":
			pace_gain = 0.86
			pace_duration = 0.038
			extra_layers = 2
	var frequency := base_frequency * pitch_variation
	_voice(frequency, pace_duration, texture_gain * pace_gain, 0.0, 4)
	_recorded_footstep_count += 1
	if _recorded_footstep_count % 3 == 0 and movement == "walk":
		if profile in ["dirt", "grass", "leaves", "mud", "muddy", "slick_mud"]:
			_play_natural("res://assets/sounds/mixkit-footsteps-in-the-forest-ground-1230.wav", 0.14)
	_voice(frequency * (1.55 + float(variant % 5) * 0.035), pace_duration * 0.62, texture_gain * 0.24, timing_variation, 8)
	_voice(360.0 + float(variant % 17) * 19.0, pace_duration * 0.48, texture_gain * surface_grit, timing_variation + 0.008, 4)
	if profile in ["water", "shallow_water"]:
		_voice(680.0 + float(variant % 11) * 24.0, pace_duration * 0.55, 0.055, 0.012, 10)
	for layer in range(extra_layers):
		var layer_pitch := frequency * (1.9 + float(layer) * 0.38)
		_voice(layer_pitch, pace_duration * 0.42, texture_gain * 0.13, 0.016 + float(layer) * 0.008, 8)


func _notes(list: Array, vol: float = 0.6) -> void:
	var d := 0.0
	for n in list:
		var nn: Array = n
		_voice(float(nn[0]), float(nn[1]), vol, d, 0)
		d += float(nn[1]) + 0.02


func _voice(f: float, dur: float, vol: float, delay: float, kind: int) -> void:
	if _voices.size() > 40:
		return
	_voices.append({"f": f, "dur": dur, "vol": vol, "delay": delay, "t": 0.0, "ph": 0.0, "kind": kind, "n": 0.0})


func _process(delta: float) -> void:
	if enabled and _fire_crackle_active:
		_fire_crackle_timer -= delta
		if _fire_crackle_timer <= 0.0:
			_fire_crackle_timer = _rng.randf_range(0.18, 0.62)
			var pop_frequency := _rng.randf_range(420.0, 1480.0)
			_voice(pop_frequency, _rng.randf_range(0.018, 0.055), _rng.randf_range(0.025, 0.065), 0.0, 7)
			if _rng.randf() < 0.34:
				_voice(_rng.randf_range(95.0, 210.0), _rng.randf_range(0.045, 0.09), 0.045, 0.025, 2)
	if _music_player != null:
		var music_gain := volume * _music_target_gain
		_music_player.volume_db = -80.0 if music_gain <= 0.001 else linear_to_db(music_gain)
		if enabled and _menu_music_allowed and _music_player.stream != null and not _music_player.playing:
			_music_player.play()
		elif (not enabled or not _menu_music_allowed) and _music_player.playing:
			_music_player.stop()
	for i in _ambient_players.size():
		var ambient_player: AudioStreamPlayer = _ambient_players[i]
		_ambient_gains[i] = lerpf(_ambient_gains[i], _ambient_targets[i] if enabled else 0.0, minf(1.0, delta * 8.0))
		ambient_player.volume_db = linear_to_db(maxf(0.0001, volume * _ambient_gains[i]))
		if not enabled and ambient_player.playing:
			ambient_player.stop()
		elif enabled and _ambient_targets[i] > 0.002 and ambient_player.stream != null and not ambient_player.playing:
			ambient_player.play()
		if _ambient_targets[i] <= 0.0 and _ambient_gains[i] < 0.002 and ambient_player.playing:
			ambient_player.stop()
	if _pb == null:
		return
	var frames: int = _pb.get_frames_available()
	if frames <= 0:
		return
	if enabled and (_amb == "jungle" or _amb == "dawn" or _amb == "waterfall" or _amb == "river" or _amb == "deep_river"):
		_chirp_t -= delta
		if _chirp_t <= 0.0:
			_chirp_t = _rng.randf_range(3.0, 7.0)
			_notes([[2400.0, 0.05], [3000.0, 0.06], [2600.0, 0.05]], 0.1)
	if enabled and _amb in ["city", "urban", "forest_city", "city_edge", "airport"]:
		_crowd_t -= delta
		if _crowd_t <= 0.0:
			_crowd_t = _rng.randf_range(4.5, 8.0)
			# Randomly varied, overlapping non-verbal syllable textures avoid a repeating recorded sentence.
			for voice_index in _rng.randi_range(4, 9):
				var base_voice := _rng.randf_range(105.0, 285.0)
				_voice(base_voice, _rng.randf_range(0.28, 0.82), _rng.randf_range(0.010, 0.021), _rng.randf_range(0.0, 0.48), 3)
		# Procedural traffic pass-bys and occasional distant horns.
		_traffic_t -= delta
		if _traffic_t <= 0.0:
			_traffic_t = _rng.randf_range(3.2, 6.2)
			_voice(_rng.randf_range(62.0, 104.0), _rng.randf_range(0.85, 1.45), 0.035, 0.0, 6)
			_voice(_rng.randf_range(180.0, 260.0), 0.52, 0.012, 0.12, 2)
			if _rng.randf() < 0.28:
				_voice(430.0, 0.20, 0.012, 0.0, 9)
				_voice(520.0, 0.20, 0.012, 0.22, 9)
		# Train and metro beds are generated only when the mission is at a station or rail area.
		if _amb_context.contains("train") or _amb_context.contains("railway") or _amb_context.contains("metro") or _amb_context.contains("platform"):
			_rail_t -= delta
			if _rail_t <= 0.0:
				_rail_t = _rng.randf_range(10.0, 17.0)
				_voice(48.0, 2.3, 0.052, 0.0, 6)
				_voice(760.0, 0.12, 0.022, 0.18, 8)
				_voice(820.0, 0.12, 0.022, 0.42, 8)
				_voice(880.0, 0.12, 0.022, 0.66, 8)
				_voice(440.0, 0.85, 0.012, 1.0, 5)
		# Airport scenes receive a broad, distant turbine/aircraft wash and terminal cue.
		if _amb == "airport" or _amb_context.contains("airport") or _amb_context.contains("aircraft") or _amb_context.contains("runway") or _amb_context.contains("terminal") or _amb_context.contains("flight"):
			_airport_t -= delta
			if _airport_t <= 0.0:
				_airport_t = _rng.randf_range(13.0, 21.0)
				_voice(_rng.randf_range(42.0, 64.0), _rng.randf_range(2.4, 3.8), 0.052, 0.0, 6)
				_voice(_rng.randf_range(92.0, 142.0), _rng.randf_range(1.8, 2.8), 0.026, 0.15, 2)
				# Short, varied terminal chime; it is deliberately not speech or a repeated word.
				var chime := _rng.randf_range(720.0, 1040.0)
				_voice(chime, 0.10, 0.012, 0.0, 9)
				_voice(chime * _rng.randf_range(1.12, 1.28), 0.12, 0.010, 0.16, 9)
	var dt := 1.0 / MIX_RATE
	var buf := PackedFloat32Array()
	buf.resize(frames)
	for v in _voices:
		var d: float = v["delay"]
		var t: float = v["t"]
		var ph: float = v["ph"]
		var f: float = v["f"]
		var dur: float = v["dur"]
		var vol: float = v["vol"]
		var kind: int = v["kind"]
		var nz: float = v["n"]
		var w := TAU * f / MIX_RATE
		for i in frames:
			if d > 0.0:
				d -= dt
				continue
			if t >= dur:
				break
			var s := 0.0
			if kind == 1:
				s = sin(ph) * sin(PI * t / dur)
			elif kind == 3:
				nz = lerpf(nz, _rng.randf_range(-1.0, 1.0), 0.035)
				var syllable := sin(ph) * 0.55 + sin(ph * 2.7) * 0.2 + nz * 0.35
				s = syllable * (0.65 + 0.35 * sin(TAU * t * 2.1)) * minf(t / 0.12, 1.0) * minf((dur - t) / 0.2, 1.0)
			elif kind == 4:
				nz = lerpf(nz, _rng.randf_range(-1.0, 1.0), 0.55)
				s = nz * exp(-t * 34.0) * minf(t / 0.002, 1.0)
			elif kind == 2:
				nz = lerpf(nz, _rng.randf_range(-1.0, 1.0), 0.04)
				s = (sin(ph) * 0.6 + nz * 1.6) * exp(-t * 1.5) * minf(t / 0.05, 1.0)
			elif kind == 5:
				s = (sin(ph + sin(t * 38.0) * 0.7) + sin(ph * 2.03) * 0.24) * (0.72 + 0.28 * sin(TAU * t * 8.0)) * minf(t / 0.012, 1.0) * minf((dur - t) / 0.025, 1.0)
				ph += sin(TAU * t * 3.2) * 210.0 * TAU / MIX_RATE
			elif kind == 6:
				nz = lerpf(nz, _rng.randf_range(-1.0, 1.0), 0.12)
				var roar_envelope := minf(t / 0.16, 1.0) * minf((dur - t) / 0.22, 1.0)
				s = (sin(ph) * 0.72 + sin(ph * 2.0) * 0.34 + nz * 0.62) * roar_envelope * (0.72 + 0.28 * sin(TAU * t * 4.0))
			elif kind == 7:
				nz = lerpf(nz, _rng.randf_range(-1.0, 1.0), 0.2)
				var growl_envelope := minf(t / 0.08, 1.0) * minf((dur - t) / 0.12, 1.0)
				s = (sin(ph) * 0.48 + nz * 0.9 + sin(ph * 3.0) * 0.18) * growl_envelope * (0.58 + 0.42 * sin(TAU * t * 17.0))
			elif kind == 8:
				nz = lerpf(nz, _rng.randf_range(-1.0, 1.0), 0.32)
				s = (sin(ph) * 0.52 + nz * 0.55) * exp(-t * 3.8) * minf(t / 0.025, 1.0)
			elif kind == 9:
				s = (sin(ph) + sin(ph * 1.5) * 0.18) * minf(t / 0.02, 1.0) * minf((dur - t) / 0.04, 1.0)
			elif kind == 10:
				nz = lerpf(nz, _rng.randf_range(-1.0, 1.0), 0.14)
				s = (sin(ph) * 0.5 + nz * 0.5) * (0.6 + 0.4 * sin(TAU * t * 6.0)) * minf(t / 0.02, 1.0) * minf((dur - t) / 0.04, 1.0)
			else:
				s = sin(ph) * minf(minf(t / 0.008, 1.0), (dur - t) / 0.03)
			buf[i] += s * vol
			ph += w
			t += dt
		v["delay"] = d
		v["t"] = t
		v["ph"] = ph
		v["n"] = nz
	_voices = _voices.filter(func(x): return float(x["t"]) < float(x["dur"]))
	_noise_gain = lerpf(_noise_gain, _noise_target if enabled else 0.0, 0.03)
	if _noise_gain > 0.002:
		var filter_rate := 0.012
		if _amb in ["river", "deep_river", "waterfall"]:
			filter_rate = 0.08
		elif _amb == "storm":
			filter_rate = 0.035
		for i in frames:
			var raw_noise := _rng.randf_range(-1.0, 1.0)
			_lp = lerpf(_lp, raw_noise, filter_rate)
			var texture := _lp
			if _amb == "storm":
				texture = _lp * 0.7 + raw_noise * 0.3
			elif _amb == "waterfall" or _amb == "river":
				texture = _lp * 1.4
			buf[i] += texture * _noise_gain
	_vehicle_engine_gain = lerpf(_vehicle_engine_gain, 0.19 if enabled and not _vehicle_engine_mode.is_empty() else 0.0, minf(1.0, delta * 3.5))
	if _vehicle_engine_gain > 0.001:
		var throttle := _vehicle_engine_throttle
		var base_hz := 42.0
		if _vehicle_engine_mode == "truck":
			base_hz = 31.0
		elif _vehicle_engine_mode == "bike":
			base_hz = 78.0
		elif _vehicle_engine_mode == "aircraft":
			base_hz = 58.0
		var throttle_rise := 26.0 if _vehicle_engine_mode == "truck" else (34.0 if _vehicle_engine_mode == "car" else (58.0 if _vehicle_engine_mode == "bike" else 22.0))
		var engine_hz := base_hz + throttle * throttle_rise
		var phase_step := TAU * engine_hz / MIX_RATE
		for i in frames:
			var fundamental := sin(_vehicle_engine_phase)
			var second_harmonic := sin(_vehicle_engine_phase * 2.0 + 0.24) * 0.34
			var third_harmonic := sin(_vehicle_engine_phase * 3.0 + 0.52) * 0.13
			var pulse := 0.78 + 0.22 * sin(_vehicle_engine_phase * (4.0 if _vehicle_engine_mode == "aircraft" else 0.5))
			_vehicle_engine_noise = lerpf(_vehicle_engine_noise, _rng.randf_range(-1.0, 1.0), 0.045 if _vehicle_engine_mode != "aircraft" else 0.018)
			var roughness := _vehicle_engine_noise * (0.055 + throttle * 0.045) if _vehicle_engine_mode == "truck" else _vehicle_engine_noise * (0.045 + throttle * 0.035)
			var engine_sample := (fundamental * 0.58 + second_harmonic + third_harmonic + roughness) * pulse
			if _vehicle_engine_mode == "aircraft":
				engine_sample += sin(_vehicle_engine_phase * 0.5) * 0.12
			buf[i] += engine_sample * _vehicle_engine_gain
			_vehicle_engine_phase = fposmod(_vehicle_engine_phase + phase_step, TAU)

	for i in frames:
		var s2 := clampf(buf[i] * volume, -1.0, 1.0)
		_pb.push_frame(Vector2(s2, s2))
