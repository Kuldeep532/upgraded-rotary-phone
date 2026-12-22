class_name ProceduralAudio
extends Node
## Combines natural recordings with AudioStreamGenerator effects and ambience.
## Procedural bird calls, filtered water and rain, soft cues and crowd/clap layers remain active.
## Every important sound is also shown as a written caption by the HUD.

const MIX_RATE := 22050.0

var enabled: bool = true
var volume: float = 0.7

var _player: AudioStreamPlayer
var _ambient_player: AudioStreamPlayer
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
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = MIX_RATE
	gen.buffer_length = 0.12
	_player = AudioStreamPlayer.new()
	_player.stream = gen
	add_child(_player)
	_player.play()
	_pb = _player.get_stream_playback() as AudioStreamGeneratorPlayback
	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.name = "NaturalAmbience"
	add_child(_ambient_player)
	for i in 4:
		var effect_player := AudioStreamPlayer.new()
		effect_player.name = "NaturalEffect%d" % i
		add_child(effect_player)
		_effect_players.append(effect_player)


func set_enabled(value: bool) -> void:
	enabled = value
	if not enabled:
		if _ambient_player != null:
			_ambient_player.stop()
		for player in _effect_players:
			player.stop()


func set_ambience(kind: String) -> void:
	_amb = kind
	match kind:
		"waterfall":
			_noise_target = 0.16
		"river", "deep_river":
			_noise_target = 0.08
		"storm":
			_noise_target = 0.12
		"hut":
			_noise_target = 0.06
		_:
			_noise_target = 0.0
	var path := ""
	match kind:
		"jungle", "dawn":
			path = "res://assets/sounds/soundreality-forest-ambience-540695.mp3"
		"river", "deep_river", "waterfall":
			path = "res://assets/sounds/loswin23-flowing-river-623417.mp3"
		"storm", "hut":
			path = "res://assets/sounds/ribhavagrawal-heavy-rain-233883.mp3"
	if path != _ambient_path:
		_ambient_path = path
		_ambient_player.stop()
		if path != "" and ResourceLoader.exists(path):
			var stream := load(path) as AudioStreamMP3
			if stream != null:
				stream.loop = true
				_ambient_player.stream = stream
				_ambient_player.volume_db = linear_to_db(maxf(0.0001, volume * 0.45))
				if enabled:
					_ambient_player.play()
			else:
				_ambient_player.stream = null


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
		"thunder":
			_play_natural("res://assets/sounds/u_39xav15uou-lightning-237994.mp3", 0.75)
			_voices.append({"f": 48.0, "dur": 2.2, "vol": 0.55, "delay": 0.0, "t": 0.0, "ph": 0.0, "kind": 2, "n": 0.0})
		"jump":
			_play_natural("res://assets/sounds/mixkit-jump-into-the-water-1180.wav", 0.85)
		"crowd":
			_play_natural("res://assets/sounds/mixkit-street-ambience-with-walking-people-375.wav", 0.65)
			for i in 12:
				var base := _rng.randf_range(105.0, 245.0)
				_voice(base, _rng.randf_range(1.8, 3.2), _rng.randf_range(0.025, 0.055), _rng.randf_range(0.0, 0.45), 3)
		"clap":
			for i in 18:
				_voice(_rng.randf_range(900.0, 2400.0), _rng.randf_range(0.025, 0.07), _rng.randf_range(0.035, 0.09), _rng.randf_range(0.0, 0.75), 4)
		"success":
			_play_natural("res://assets/sounds/mixkit-game-level-completed-2059.wav", 0.7)
			_notes([[523.0, 0.12], [659.0, 0.12], [784.0, 0.12], [1047.0, 0.35]])
		"choice":
			_notes([[440.0, 0.07], [554.0, 0.09]], 0.38)
		"open":
			_notes([[392.0, 0.09], [587.0, 0.12]], 0.32)
		"discovery":
			_notes([[659.0, 0.08], [784.0, 0.1], [988.0, 0.18]], 0.28)
		"warning":
			_notes([[220.0, 0.16], [196.0, 0.22]], 0.34)
		"water":
			_voice(520.0, 0.6, 0.12, 0.0, 1)
		"good":
			_notes([[523.0, 0.1], [659.0, 0.1], [784.0, 0.18]])
		"tip":
			_notes([[330.0, 0.14], [294.0, 0.2]], 0.4)
		"calm":
			_voice(220.0, 3.0, 0.22, 0.0, 1)
			_voice(277.0, 3.0, 0.16, 0.2, 1)
			_voice(330.0, 3.0, 0.14, 0.4, 1)


func _notes(list: Array, vol: float = 0.6) -> void:
	var d := 0.0
	for n in list:
		var nn: Array = n
		_voice(float(nn[0]), float(nn[1]), vol, d, 0)
		d += float(nn[1]) + 0.02


func _voice(f: float, dur: float, vol: float, delay: float, kind: int) -> void:
	if _voices.size() > 24:
		return
	_voices.append({"f": f, "dur": dur, "vol": vol, "delay": delay, "t": 0.0, "ph": 0.0, "kind": kind, "n": 0.0})


func _process(delta: float) -> void:
	if _ambient_player != null:
		_ambient_player.volume_db = linear_to_db(maxf(0.0001, volume * 0.45))
		if not enabled and _ambient_player.playing:
			_ambient_player.stop()
		elif enabled and _ambient_player.stream != null and not _ambient_player.playing:
			_ambient_player.play()
	if _pb == null:
		return
	var frames: int = _pb.get_frames_available()
	if frames <= 0:
		return
	if enabled and (_amb == "jungle" or _amb == "dawn" or _amb == "waterfall"):
		_chirp_t -= delta
		if _chirp_t <= 0.0:
			_chirp_t = _rng.randf_range(3.0, 7.0)
			_notes([[2400.0, 0.05], [3000.0, 0.06], [2600.0, 0.05]], 0.1)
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
		var filter_rate := 0.08 if _amb == "river" or _amb == "waterfall" else (0.035 if _amb == "storm" else 0.012)
		for i in frames:
			var raw_noise := _rng.randf_range(-1.0, 1.0)
			_lp = lerpf(_lp, raw_noise, filter_rate)
			var texture := _lp
			if _amb == "storm":
				texture = _lp * 0.7 + raw_noise * 0.3
			elif _amb == "waterfall" or _amb == "river":
				texture = _lp * 1.4
			buf[i] += texture * _noise_gain
	for i in frames:
		var s2 := clampf(buf[i] * volume, -1.0, 1.0)
		_pb.push_frame(Vector2(s2, s2))
